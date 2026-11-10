// Offline revalidation only: reads immutable records, never opens a chain transport.
import {readFileSync,writeFileSync} from 'node:fs';
import {resolve} from 'node:path';
import {keccak256,formatTransaction,formatBlock,formatTransactionReceipt} from 'viem';
import {isDeepStrictEqual as eq} from 'node:util';
import {packetGate,verifyOutcome,verifyReset,verifyRuntime} from './scope11-experiment.mjs';
import {validateTiming,LATENCY_PROFILE} from './scope-phase3-latency.mjs';
import {validateSetupEvidence} from './scope11-setup-receipts.mjs';
import {validateSignedFees,validateFeeObservation,SELECTED_FEES} from './scope-phase3-fixed-fees.mjs';
const ROOT=resolve(new URL('../..',import.meta.url).pathname),D='docs/research/scope11-small-validation-20261029',load=n=>JSON.parse(readFileSync(resolve(ROOT,n),'utf8')),check=(b,m)=>{if(!b)throw Error(m);};
const f=load(`${D}/execution-freeze-001/MANIFEST.json`),r=load(`${D}/run-001/RESULTS.json`),p=f.proposal;
check(r.status==='COMPLETE'&&r.rows.length===12&&eq(r.rows.map(x=>x.id),f.order),'incomplete or wrong research slots');
let setupCount=0,setupQueries=0,selectedQueries=0,selectedNulls=0,minGap=null;const lifecycles=[];
for(const row of r.rows){
 const stem=`${row.index+1}-${row.arm.replace('.','_')}`,rpc=readFileSync(resolve(ROOT,`${D}/run-001/${stem}-rpc.jsonl`),'utf8').trim().split('\n').map(JSON.parse),sends=rpc.filter(x=>x.method==='eth_sendRawTransaction');check(sends.length===8,'unexpected transaction count');const pair=p.pairs.find(x=>x.id===row.validation_slot.scenario);
 const pre=load(`${D}/run-001/${stem}-preflight.json`),reset=load(`${D}/run-001/${stem}-reset.json`);check(pre.setups.length===7,'incomplete setup');
 for(let i=0;i<8;i++)await packetGate(sends[i].params[0],i,p,row.arm,pair);
 for(const s of pre.setups){validateSetupEvidence(s.setup_observation);check(s.receipt.status==='success','failed setup');setupCount++;setupQueries+=s.setup_observation.setup_timing.polls.length;}
 check(sends[7].params[0]===f.packets[row.index].serialized&&keccak256(sends[7].params[0])===row.hash,'frozen raw selected bytes mismatch');
 const find=(method,hash)=>{const x=rpc.find(x=>x.method===method&&x.params[0]===hash&&x.result!==null);check(x,'missing RPC evidence '+method);return x.result;};
 const tx=formatTransaction(find('eth_getTransactionByHash',row.hash)),receipt=formatTransactionReceipt(find('eth_getTransactionReceipt',row.hash)),block=formatBlock(find('eth_getBlockByHash',row.block.hash));
 const signed=validateSignedFees(row.raw_selected,SELECTED_FEES,{nonce:0,to:p.account,data:pair.transaction.data});
 validateFeeObservation({config:SELECTED_FEES,signed,transaction:tx,receipt,block,expected:{nonce:0,to:p.account,data:pair.transaction.data,from:p.agent,baseFeePerGas:'0'}});
 verifyOutcome(row.after,p,pair,receipt,row.before);verifyReset(row.before,reset.reset,reset.resetOK);verifyRuntime(row.hashes,p.arms[row.arm].expected_runtime_hashes);validateTiming(row.timing,row.hash,LATENCY_PROFILE);
 const timeline=row.timing.timeline;selectedQueries+=timeline.polls.length;selectedNulls+=timeline.polls.filter(q=>!q.available).length;
 for(let i=1;i<timeline.polls.length;i++){const gap=BigInt(timeline.polls[i].start_ns)-BigInt(timeline.polls[i-1].end_ns);check(gap>=25000000n,'early query');if(minGap===null||gap<minGap)minGap=gap;}
 const starts=rpc.filter(x=>x.lifecycle==='START'),stops=rpc.filter(x=>x.lifecycle==='STOP');check(starts.length===1&&stops.length===1&&stops[0].exitCode===0&&stops[0].pid===starts[0].pid,'unclean process lifecycle');lifecycles.push({id:row.id,pid:starts[0].pid,endpoint:starts[0].endpoint,exitCode:stops[0].exitCode});
 check(!rpc.some(x=>['eth_sendTransaction','anvil_reset'].includes(x.method)),'unapproved transaction or fork method');
}
const result={status:'PASS',main_experiment_credit:0,selected_transactions:12,successful_legitimate_receipts:8,expected_structural_revert_receipts:4,setup_transactions:setupCount,setup_receipt_queries:setupQueries,selected_receipt_queries:selectedQueries,selected_null_receipts:selectedNulls,min_selected_query_gap_ns:String(minGap),rebroadcasts:0,rpc_errors:0,exclusions:0,timeouts:0,lifecycles,complete_PEC:null,whole_program_NE:null,precise_mining_latency:null};
writeFileSync(resolve(ROOT,`${D}/INDEPENDENT-AUDIT.json`),JSON.stringify(result,null,2)+'\n',{flag:'wx'});console.log(JSON.stringify(result,null,2));
