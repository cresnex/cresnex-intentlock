"""Create a content-addressed read-only candidate package. No measurements or network."""
from pathlib import Path
import json,hashlib,shutil,subprocess,os,stat
R=Path(__file__).resolve().parents[3];D=Path(__file__).resolve().parent;F=D/'freeze-001'
def h(p):
 s=hashlib.sha256()
 with Path(p).open('rb') as f:
  for chunk in iter(lambda:f.read(1024*1024),b''):s.update(chunk)
 return s.hexdigest()
def canon(v):return json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False).encode()
def command(*args,cwd=R):return subprocess.check_output(list(args),cwd=cwd,text=True).strip()
# Effective config is filtered; RPC URLs/credentials and unrelated environment are never archived.
cfg=json.loads(command('forge','config','--json',cwd=R/'contracts'))
keys=['src','test','script','libs','remappings','solc','auto_detect_solc','optimizer','optimizer_runs','via_ir','evm_version','ffi','fuzz','invariant','gas_limit','block_gas_limit','chain_id','sender','tx_origin','block_timestamp','block_number','block_base_fee_per_gas','gas_price','memory_limit','code_size_limit','extra_output']
effective={k:cfg.get(k) for k in keys};effective['fuzz_seed_cli']=json.loads((D/'confirmation-config.json').read_text())['fuzz_seed'];effective['trace_capture_enabled']=False
assert cfg['optimizer'] is True and cfg['optimizer_runs']==200 and cfg['via_ir'] is True and cfg['evm_version']=='cancun';assert cfg['fuzz']['runs']==256 and cfg['invariant']['runs']==128 and cfg['invariant']['depth']==32;assert cfg['ffi'] is False
(F/'configuration/effective-foundry-config.json').write_text(json.dumps(effective,indent=2)+'\n')
tools={}
for name in ['forge','cast','anvil','node','npm']:
 path=Path(shutil.which(name));tools[name]={'version':command(name,'--version'),'executable_origin':str(path),'executable_sha256':h(path)}
solc=Path(os.environ['FOUNDRY_SOLC']);tools['solc']={'version':command(str(solc),'--version'),'executable_origin':str(solc),'executable_sha256':h(solc)}
lock=json.loads((R/'scripts/paper/toolchain-lock.json').read_text());deps={}
for name,expected in lock['dependencies'].items():
 path=R/'contracts/lib'/name;actual=command('git','rev-parse','HEAD',cwd=path);assert actual==expected;subprocess.run(['git','diff','--quiet','HEAD'],cwd=path,check=True);deps[name]={'commit':actual,'matches_pinned_commit':True,'tracked_tree_clean':True}
review=json.loads((D/'runtime-review-validation.json').read_text());assert review['status']=='PASS'
provenance={'tools':tools,'dependencies':deps,'baseline_git_head':command('git','rev-parse','HEAD'),'branch':command('git','branch','--show-current'),'candidate_git_committed':False,'source_identity':'Frozen file SHA-256 hashes; baseline Git HEAD is not a V1.1 commit.','runtime_predictions':'Derived offline from matching compiler context, with exact accepted creation/deployed templates; not yet verified on Anvil.','runtime_context_review':review,'compiler_IR_diagnostic_bytecode_matches':True,'execution_authorized':False,'anvil_launched':False,'new_research_transactions':0,'toolchain_binaries_included':False}
(F/'configuration/provenance.json').write_text(json.dumps(provenance,indent=2)+'\n')
(F/'README.md').write_text('''# SCOPE V1.1 candidate freeze\n\nThis package is a source/test/config/result freeze, not execution approval. MANIFEST.json carries its content-addressed freeze ID. Source files and accepted V2/V1/V1.1 artifacts, complete development comparisons, confirmation results, compiler review and a proposed six-action Anvil plan are included.\n\nComplete PEC and whole-program NE remain N/A. The proposal is exploratory Swap evaluation and does not replace the frozen Transfer primary endpoint. No Anvil chain or research transactions were executed.\n\nFiles are read-only as an accidental-write guard; an owner can change permissions, so SHA-256 verification remains mandatory. Copy source into a writable checkout and use fresh external artifact/cache paths for reproduction. Installed pinned toolchain binaries are identified by SHA/version, not bundled. Resolve exact frozen remappings and dependency contents; do not let auto-discovery or an upgrade silently change compiler settings.\n\nThe source snapshot covers the compiled Solidity/test dependency closure, original and accepted candidate code, pinned configs and proposal helper imports. Proposal generation is a workspace-bound preparation tool; materialized payloads and signatures are frozen for direct review. Predicted code hashes require actual runtime checks before any selected execution.\n''')
assert command('git','branch','--show-current')=='research/scope'
for p,value in json.loads((D/'protected-before.json').read_text()).items():assert h(R/p)==value,p
assert command('git','for-each-ref','--format=%(refname) %(objectname)')+'\n'==(D/'refs-before.txt').read_text()
files={str(p.relative_to(F)):{'sha256':h(p),'bytes':p.stat().st_size} for p in sorted(F.rglob('*')) if p.is_file() and p.name!='MANIFEST.json'}
workspace={str(p.relative_to(F/'source')):h(p) for p in (F/'source').rglob('*') if p.is_file()}
body={'schema':'scope-v1.1-research-candidate-freeze-v1','implementation':'SCOPE V1.1','status':'FROZEN_PREPARATION_ONLY','branch':'research/scope','baseline_git_head':provenance['baseline_git_head'],'candidate_git_committed':False,'file_hash_algorithm':'SHA-256','files':files,'workspace_source_bindings':workspace,'confirmation':{'passes':520,'optional_recorder_skipped':1,'fuzz_seed':effective['fuzz_seed_cli'],'threads':1,'memory_max':'4G','swap_max':0},'measurement_proposal_hash':json.loads((F/'proposal/measurement-proposal-v1.json').read_text())['proposal_hash'],'research_execution_authorized':False,'anvil_execution_authorized':False,'complete_PEC':None,'whole_program_NE':None,'immutability':'Content-addressed manifest plus read-only file permissions; verify before use, create a successor package for changes.'}
freeze_id=hashlib.sha256(canon(body)).hexdigest();manifest={**body,'freeze_id':freeze_id};(F/'MANIFEST.json').write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+'\n')
(D/'SEAL.json').write_text(json.dumps({'freeze_id':freeze_id,'manifest_sha256':h(F/'MANIFEST.json'),'manifest':'freeze-001/MANIFEST.json','frozen_files':len(files),'execution_authorized':False},indent=2)+'\n')
for p in F.rglob('*'):
 if p.is_file():p.chmod(0o444)
for p in sorted([p for p in F.rglob('*') if p.is_dir()],key=lambda x:len(x.parts),reverse=True):p.chmod(0o555)
F.chmod(0o555)
print(json.dumps({'freeze_id':freeze_id,'files':len(files),'read_only':True,'execution_authorized':False},indent=2))
