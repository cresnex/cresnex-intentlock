import assert from "node:assert/strict";
import test from "node:test";
import { hashCallsV2, hashPolicyV2, parsePackageV2, stringifyPackageV2, type SignedIntentPackageV2 } from "./intentV2.ts";
const a = "0x0000000000000000000000000000000000000001" as const;
function fixture() {
  const calls = [{ target: a, value: 0n, data: "0x" as const, operation: 0 as const }];
  const policy = {module: 0 as const, assets: [{token:a,recipient:a,maxSpend:1n,minReceive:0n,minFinalBalance:0n}],allowances:[{token:a,spender:a,maxFinalAllowance:0n}],nativeConstraint:{maxSpend:0n,minFinalBalance:0n},moduleData:"0x" as const};
  return JSON.parse(stringifyPackageV2({schemaVersion:2,moduleName:"Token transfer",manifest:{version:2,account:a,owner:a,agent:a,chainId:31337n,callsHash:hashCallsV2(calls),policyHash:hashPolicyV2(policy),nonce:9007199254740993n,validAfter:1,validUntil:2,allowBatch:false,evidenceMode:1},calls,policy,ownerSignature:`0x${"11".repeat(65)}`} as SignedIntentPackageV2));
}
test("strict import preserves exported false and exact large decimal bigint",()=>{const p=parsePackageV2(JSON.stringify(fixture()));assert.equal(p.manifest.allowBatch,false);assert.equal(p.manifest.nonce,9007199254740993n);});
const cases: [string, (p: ReturnType<typeof fixture>) => void][] = [
  ["oversized decimal",p=>{p.manifest.nonce="1".repeat(1000);}], ["invalid label type",p=>{p.moduleName={};}],
  ["string false",p=>{p.manifest.allowBatch="false";}], ["string true",p=>{p.manifest.allowBatch="true";}], ["numeric boolean",p=>{p.manifest.allowBatch=0;}],
  ["unsafe JSON nonce",p=>{p.manifest.nonce=9007199254740993;}], ["safe numeric nonce (string required)",p=>{p.manifest.nonce=1;}],
  ["negative nonce",p=>{p.manifest.nonce="-1";}], ["hex nonce",p=>{p.manifest.nonce="0x10";}], ["exponent nonce",p=>{p.manifest.nonce="1e3";}], ["empty nonce",p=>{p.manifest.nonce="";}], ["whitespace nonce",p=>{p.manifest.nonce=" 1";}], ["uint256 overflow",p=>{p.manifest.nonce=(1n<<256n).toString();}],
  ["invalid address",p=>{p.manifest.agent="0x123";}], ["zero owner",p=>{p.manifest.owner=`0x${"0".repeat(40)}`;}],
  ["zero chain",p=>{p.manifest.chainId="0";}], ["unsafe chain",p=>{p.manifest.chainId="9007199254740993";}], ["numeric chain",p=>{p.manifest.chainId=31337;}],
  ["negative value",p=>{p.calls[0].value="-1";}], ["fraction value",p=>{p.calls[0].value="0.5";}], ["boolean value",p=>{p.calls[0].value=true;}], ["numeric value",p=>{p.calls[0].value=0;}], ["overflow value",p=>{p.calls[0].value=(1n<<256n).toString();}],
  ["odd calldata",p=>{p.calls[0].data="0x1";}], ["string operation",p=>{p.calls[0].operation="0";}], ["boolean operation",p=>{p.calls[0].operation=false;}], ["string module",p=>{p.policy.module="0";}], ["fraction module",p=>{p.policy.module=0.5;}],
  ["string timestamp",p=>{p.manifest.validUntil="2";}], ["fraction timestamp",p=>{p.manifest.validUntil=2.5;}], ["overflow timestamp",p=>{p.manifest.validUntil=2**48;}],
  ["unsafe asset amount",p=>{p.policy.assets[0].maxSpend=9007199254740993;}], ["unsafe allowance",p=>{p.policy.allowances[0].maxFinalAllowance=9007199254740993;}], ["null call",p=>{p.calls[0]=null;}], ["null asset",p=>{p.policy.assets[0]=null;}],
];
for(const [name,mutate] of cases)test(`strict import rejects ${name}`,()=>{const p=fixture();mutate(p);assert.throws(()=>parsePackageV2(JSON.stringify(p)));});
for(const value of [null,[],1,"string"])test(`strict import rejects root ${JSON.stringify(value)}`,()=>assert.throws(()=>parsePackageV2(JSON.stringify(value)),/must be an object/));
