// Owned loopback Anvil lifecycle for a fixed integration suite, not a benchmark.
import { spawn, execFileSync } from "node:child_process";
import { createServer } from "node:net";
import { appendFileSync } from "node:fs";
import { createPublicClient, custom, defineChain, parseTransaction, recoverTransactionAddress } from "viem";
import { roles, MNEMONIC, stopAnvil } from "./paper-fixture-preflight.mjs";
import { registerOwnedIntegrationIO, INTEGRATION_ORIGIN } from "./scope-phase3-integration-capability.mjs";

const check = (ok, msg) => { if (!ok) throw new Error(msg); };
const json = x => JSON.stringify(x, (_, v) => typeof v === "bigint" ? String(v) : v);
const pause = ms => new Promise(resolve => setTimeout(resolve, ms));
async function port() {
  const server = createServer();
  await new Promise((resolve, reject) => { server.once("error", reject); server.listen(0, "127.0.0.1", resolve); });
  const result = server.address().port;
  await new Promise((resolve, reject) => server.close(e => e ? reject(e) : resolve()));
  return result;
}
// Exposed for transport-only offline tests. Actual launch always uses native fetch.
export function createOwnedRPCRecorder({endpoint,child,append,timingController=null,allowedSigners,getSpawnError=()=>null,fetchImpl=fetch}) {
  const u=new URL(endpoint);
  check(u.protocol==='http:' && u.hostname==='127.0.0.1' && u.port && u.pathname==='/' && !u.username && !u.password && !u.search && !u.hash,'owned loopback RPC endpoint required');
  return async (method, params = [], options = {}) => {
    const timeline=timingController?.current, start=timeline?.now();
    check(!getSpawnError() && child.exitCode === null, "owned Anvil process unavailable");
    check(/^(eth_|web3_|net_|anvil_nodeInfo$|anvil_reset$|anvil_setBalance$|evm_snapshot$|evm_revert$|evm_setNextBlockTimestamp$|debug_traceTransaction$)/.test(method), "integration RPC not allowed");
    if (method === "anvil_reset") check(params.length === 0, "public fork/reset forbidden");
    if (method === "eth_sendRawTransaction") {
      const tx = parseTransaction(params[0]);
      check(tx.chainId === 31337 && allowedSigners.includes((await recoverTransactionAddress({ serializedTransaction: params[0] })).toLowerCase()), "non-test transaction rejected");
    }
    const validationEnd=timeline?.now(), requestStart=timeline?.now();
    let body;
    try {
      const response = await fetchImpl(endpoint, { method: "POST", redirect: "error",
        signal:options.signal ?? AbortSignal.timeout(timeline ? 1000 : 30000),
        headers: { "content-type": "application/json" }, body: json({ jsonrpc: "2.0", id: 1, method, params }) });
      body = await response.json();
      if(body.error)throw Error(`${method}: ${json(body.error)}`);
      return body.result;
    } catch(error){body??={};body.error??={message:error.message};throw error;}
    finally {
      const end=timeline?.now();
      const rpcTiming=timeline?{start_ns:String(start),validation_end_ns:String(validationEnd),request_start_ns:String(requestStart),end_ns:String(end)}:null;
      if(timeline)timeline.rpc.push({method,...rpcTiming});
      append({ method, params, result:body?.result, error:body?.error??null,...(rpcTiming?{rpc_timing:rpcTiming}:{}) });
    }
  };
}
export async function startOwnedIntegrationAnvil({ append, logPath, recording = null, timingController = null }) {
  const local = roles();
  const allowedSigners = [local.owner.address, local.agent.address].map(x => x.toLowerCase());
  const listenPort = await port(), endpoint = `http://127.0.0.1:${listenPort}`;
  const args = ["--host", "127.0.0.1", "--port", String(listenPort), "--chain-id", "31337", "--hardfork", "cancun",
    "--timestamp", "1700000000", "--mnemonic", MNEMONIC, "--steps-tracing", "--silent"];
  const child = spawn("anvil", args, { stdio: ["ignore", "pipe", "pipe"] });
  child.stdout.on("data", bytes => recording ? recording.log(logPath,bytes) : appendFileSync(logPath, bytes));
  child.stderr.on("data", bytes => recording ? recording.log(logPath,bytes) : appendFileSync(logPath, bytes));
  let spawnError;
  child.on("error", error => { spawnError = error; });
  const request=createOwnedRPCRecorder({endpoint,child,append,timingController,allowedSigners,getSpawnError:()=>spawnError});
  try {
    let ready = false;
    for (let n = 0; n < 100; n++) {
      if (spawnError) throw spawnError;
      check(child.exitCode === null, "Anvil startup failed");
      try { if (await request("eth_chainId") === "0x7a69") { ready = true; break; } }
      catch (error) { if (n === 99) throw error; }
      await pause(100);
    }
    check(ready, "Anvil startup timeout");
    const listeners = execFileSync("ss", ["-ltnp"], { encoding: "utf8" }).split("\n").filter(line => line.includes(`:${listenPort} `));
    check(listeners.length === 1 && listeners[0].includes(`127.0.0.1:${listenPort}`)
      && listeners[0].includes(`pid=${child.pid},`), "owned listener is not verified loopback-only");
    const chain = defineChain({ id: 31337, name: "Owned V2 integration only", nativeCurrency: { name: "Test Ether", symbol: "ETH", decimals: 18 },
      rpcUrls: { default: { http: [endpoint] } } });
    const publicClient = createPublicClient({ chain, transport: custom({ request: ({ method, params }) => request(method, params ?? []) }, { retryCount: 0 }),
      cacheTime: 0, pollingInterval: 4000 });
    const info = await request("anvil_nodeInfo");
    append({ lifecycle: "OWNED_LOCAL_ANVIL_STARTED", endpoint, pid: child.pid, args, listeners, nodeInfo: info });
    const io = registerOwnedIntegrationIO({ origin: INTEGRATION_ORIGIN, inMemory: false, endpoint, publicClient, request,
      clock: () => process.hrtime.bigint() });
    return { io, args, nodeInfo: info, async close() {
      await stopAnvil(child);
      append({ lifecycle: "OWNED_LOCAL_ANVIL_STOPPED", pid: child.pid, exitCode: child.exitCode, signalCode: child.signalCode });
    } };
  } catch (error) {
    await stopAnvil(child);
    throw error;
  }
}
