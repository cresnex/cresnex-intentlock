import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { decodeFunctionData, recoverTypedDataAddress } from "viem";
import { bindCase, fixtureDescription, digest } from "./scope-phase3-bind.mjs";
import { intentTypesV2 } from "../lib/intentV2.ts";

const abi = JSON.parse(readFileSync(new URL("../../contracts/out/CresnexIntentLockAccountV2.sol/CresnexIntentLockAccountV2.json", import.meta.url))).abi;
function caseFixture(moduleName = "Transfer", k = 8) {
  const f = fixtureDescription();
  const c = { id: "SYNTHETIC-ABI-TEST", fixture_id: f.fixture_hash, nonce: "777", timestamp: 1700001000,
    module: moduleName, module_maximum: "200", assets: Array.from({ length: k }, () => ({ token: f.tokens[0],
      recipient: "0x000000000000000000000000000000000000abcd", maxSpend: "200", minReceive: "0", minFinalBalance: "0" })),
    calls: Array.from({ length: moduleName === "Transfer" ? 1 : 2 }, () => ({ token: f.tokens[0],
      recipient: "0x000000000000000000000000000000000000abcd", amount: "10", value: "0", operation: 0 })) };
  c.semantics_hash = digest(c);
  return [c, f];
}
test("predicted fixture is deterministic, public-only and not deployed", () => {
  assert.deepEqual(fixtureDescription(), fixtureDescription());
  assert.equal(fixtureDescription().tokens.length, 8);
  assert.equal(fixtureDescription().origin, "PREDICTED_FIXTURE_NOT_DEPLOYED");
  assert.ok(!JSON.stringify(fixtureDescription()).includes("privateKey"));
});
test("canonical signed Transfer preserves eight duplicate signed constraints", async () => {
  const [c, f] = caseFixture();
  const bound = await bindCase(c, f, abi);
  const decoded = decodeFunctionData({ abi, data: bound.packet.data });
  assert.equal(decoded.functionName, "executeIntent");
  assert.equal(decoded.args[2].assets.length, 8);
  assert.equal(bound.packet_hash, digest(bound.packet));
  assert.equal(bound.PEC_complete, null); assert.equal(bound.NE_whole_program_predicates, null);
  const owner = await recoverTypedDataAddress({ domain: { name: "Cresnex IntentLock", version: "2", chainId: 31337, verifyingContract: f.account },
    types: intentTypesV2, primaryType: "IntentManifest", message: decoded.args[0], signature: decoded.args[3] });
  assert.equal(owner.toLowerCase(), f.owner);
});
test("Batch preserves both target calls and allowBatch commitment", async () => {
  const [c, f] = caseFixture("Batch", 4), bound = await bindCase(c, f, abi);
  const decoded = decodeFunctionData({ abi, data: bound.packet.data });
  assert.equal(decoded.args[1].length, 2);
  assert.equal(decoded.args[0].allowBatch, true);
  assert.equal(decoded.args[2].moduleData, "0x");
});
test("input integrity and semantic mutations fail before signing", async () => {
  const [c, f] = caseFixture();
  c.calls[0].amount = "11";
  await assert.rejects(bindCase(c, f, abi), /integrity/);
  c.calls[0].value = "1";
  c.semantics_hash = digest(Object.fromEntries(Object.entries(c).filter(([k]) => k !== "semantics_hash")));
  await assert.rejects(bindCase(c, f, abi), /semantics/);
});
test("repeated offline binding is byte-identical across paired arms", async () => {
  const [c, f] = caseFixture();
  assert.deepEqual(await bindCase(c, f, abi), await bindCase(c, f, abi));
});
