"""Regenerate the literal SDK ABI from the isolated project's compiled V2 artifact."""
from pathlib import Path
import json
sdk = Path(__file__).resolve().parents[1]
artifact = sdk.parent / 'contracts/out/CresnexIntentLockAccountV2.sol/CresnexIntentLockAccountV2.json'
functions = {'owner','agents','usedNonces','paused','quarantineThreshold','hashCalls','hashPolicy','hashIntent','executeIntent','violations'}
abi = json.loads(artifact.read_text())['abi']
selected = [x for x in abi if x['type'] in ['error','event'] or (x['type']=='function' and x['name'] in functions)]
text = '// Generated from the compiled V2 artifact; do not hand-edit tuple layouts.\nimport type { Abi } from "viem";\nexport const intentLockAbi = ' + json.dumps(selected,indent=2) + ' as const satisfies Abi;\n'
(sdk/'src/abi.ts').write_text(text)
print('Generated',len(selected),'ABI entries. Rebuild, typecheck and rerun Solidity vector tests before use.')
