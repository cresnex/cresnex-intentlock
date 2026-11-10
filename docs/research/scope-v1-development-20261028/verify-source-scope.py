"""Read-only source-scope check; preserve Solidity string literals while comparing tokens."""
from pathlib import Path
import re,json,hashlib
ROOT=Path(__file__).resolve().parents[3]
def read(p): return (ROOT/p).read_text()
def tokens(s):
    pattern=r'//[^\n]*|/\*[\s\S]*?\*/|"(?:\\.|[^"\\])*"|\x27(?:\\.|[^\x27\\])*\x27|[A-Za-z_$][\w$]*|0[xX][0-9a-fA-F]+|\d+|[^\s]'
    return [t for t in re.findall(pattern,s) if not t.startswith(('//','/*'))]
account_original='contracts/src/CresnexIntentLockAccountV2.sol';account_candidate='contracts/research/scope-v1/CresnexIntentLockAccountScopeV1.sol'
a=read(account_candidate).replace('CresnexIntentLockAccountScopeV1','CresnexIntentLockAccountV2').replace('ScopeV1PolicyValidator','Phase4PolicyValidator').replace('"../../src/IntentTypesV2.sol"','"./IntentTypesV2.sol"').replace('"../../src/interfaces/ICresnexIntentLockV2.sol"','"./interfaces/ICresnexIntentLockV2.sol"').replace('"./Phase4PolicyValidator.sol"','"./policies/Phase4PolicyValidator.sol"')
assert tokens(a)==tokens(read(account_original)), 'account enforcement changed'
validator_original='contracts/src/policies/Phase4PolicyValidator.sol';validator_candidate='contracts/research/scope-v1/ScopeV1PolicyValidator.sol'
old=read(validator_original);v=read(validator_candidate).replace('ScopeV1PolicyValidator','Phase4PolicyValidator').replace('"../../src/IntentTypesV2.sol"','"../IntentTypesV2.sol"').replace('"../../src/interfaces/ICresnexIntentLockV2.sol"','"../interfaces/ICresnexIntentLockV2.sol"')
start=v.index('    function _hasSwapShapeAssets(');end=v.index('{',start)+1;depth=1
while depth:
    if v[end]=='{': depth+=1
    elif v[end]=='}': depth-=1
    end+=1
v=v[:start]+v[end:]
marker='        } else if (policy.module == IntentTypesV2.PolicyModule.'
a=v.index(marker+'Swap)');b=v.index(marker+'Approval)',a);x=old.index(marker+'Swap)');y=old.index(marker+'Approval)',x)
v=v[:a]+old[x:y]+v[b:]
assert tokens(v)==tokens(old), 'validator changed outside Swap shape branch/new helper'
paths=[account_original,account_candidate,validator_original,validator_candidate]
print(json.dumps({'status':'PASS','account_body_equal_after_only_wiring_and_name_normalization':True,'validator_equal_outside_swap_shape_and_private_helper':True,'comparison':'Solidity token stream including exact string literals; comments/whitespace ignored','files_sha256':{p:hashlib.sha256((ROOT/p).read_bytes()).hexdigest() for p in paths}},indent=2))
