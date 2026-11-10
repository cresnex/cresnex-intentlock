// Six-action SCOPE 1.1 evaluation: owned, disposable loopback process only.
import {spawn,execFileSync} from 'node:child_process';
import {createServer} from 'node:net';
import {createPublicClient,custom,defineChain} from 'viem';
import {MNEMONIC,roles,stopAnvil} from './paper-fixture-preflight.mjs';
import {createOwnedRPCRecorder} from './scope-phase3-owned-anvil.mjs';
export function validateNodeInfo(nodeInfo){ if(!nodeInfo.forkConfig||nodeInfo.forkConfig.forkUrl!==null||nodeInfo.forkConfig.forkBlockNumber!==null||nodeInfo.hardFork!=='Cancun'||nodeInfo.environment?.chainId!==31337||BigInt(nodeInfo.environment?.baseFee??'-1')!==0n||BigInt(nodeInfo.environment?.gasLimit??'-1')!==30000000n)throw Error('fork/chain configuration forbidden'); return true; }
export async function startScope11Anvil({recording,logPath,controller,authorize}) {
 const server=createServer();await new Promise((r,j)=>{server.once('error',j);server.listen(0,'127.0.0.1',r);});
 const port=server.address().port;await new Promise((r,j)=>server.close(e=>e?j(e):r()));
 const endpoint=`http://127.0.0.1:${port}/`;
 const args=['--host','127.0.0.1','--port',String(port),'--chain-id','31337','--hardfork','cancun','--timestamp','1700000000','--base-fee','0','--gas-limit','30000000','--mnemonic',MNEMONIC,'--steps-tracing','--silent'];
 const child=spawn('anvil',args,{stdio:['ignore','pipe','pipe']});let spawnError;
 child.on('error',e=>spawnError=e);for(const stream of [child.stdout,child.stderr])stream.on('data',b=>recording.log(logPath,b));
 const raw=createOwnedRPCRecorder({endpoint,child,append:x=>recording.record(x),timingController:controller,allowedSigners:[roles().owner.address,roles().agent.address].map(x=>x.toLowerCase()),getSpawnError:()=>spawnError});
 const request=async(method,params=[],options={})=>{if(method==='eth_sendRawTransaction')await authorize(params[0]);return raw(method,params,options);};
 try {
  let ready=false;for(let i=0;i<100;i++){if(spawnError)throw spawnError;try{if(await request('eth_chainId')==='0x7a69'){ready=true;break;}}catch(e){if(i===99)throw e;}await new Promise(r=>setTimeout(r,100));}
  if(!ready)throw Error('startup timeout');
  const listeners=execFileSync('ss',['-ltnp'],{encoding:'utf8'}).split('\n').filter(x=>x.includes(`:${port} `));
  if(listeners.length!==1||!listeners[0].includes(`127.0.0.1:${port}`)||!listeners[0].includes(`pid=${child.pid},`))throw Error('listener isolation mismatch');
  const nodeInfo=await request('anvil_nodeInfo');validateNodeInfo(nodeInfo);
  const version=await request('web3_clientVersion');if(!version.toLowerCase().includes('anvil')||!version.includes('1.7.1'))throw Error('client identity mismatch');
  const client=createPublicClient({chain:defineChain({id:31337,name:'Scope11 disposable',nativeCurrency:{name:'Test',symbol:'ETH',decimals:18},rpcUrls:{default:{http:[endpoint]}}}),cacheTime:0,transport:custom({request:({method,params})=>request(method,params??[])},{retryCount:0})});
  recording.record({lifecycle:'START',pid:child.pid,endpoint,args,listeners,nodeInfo});
  return {client,request,nodeInfo,endpoint,args,pid:child.pid,close:async()=>{await stopAnvil(child);recording.record({lifecycle:'STOP',pid:child.pid,exitCode:child.exitCode,signal:child.signalCode});}};
 }catch(e){await stopAnvil(child);throw e;}
}
