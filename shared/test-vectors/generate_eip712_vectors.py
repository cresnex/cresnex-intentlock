#!/usr/bin/env python3
"""Independent, dependency-free Ethereum Keccak/EIP-712 reference generator.

This intentionally does not import or execute repository Solidity or TypeScript.
It implements the small ABI/EIP-712 subset used by IntentLock V1 and V2.
"""

import json
from pathlib import Path

MASK = (1 << 64) - 1
ROT = (
    (0, 36, 3, 41, 18),
    (1, 44, 10, 45, 2),
    (62, 6, 43, 15, 61),
    (28, 55, 25, 21, 56),
    (27, 20, 39, 8, 14),
)
RC = (
    0x0000000000000001, 0x0000000000008082, 0x800000000000808A, 0x8000000080008000,
    0x000000000000808B, 0x0000000080000001, 0x8000000080008081, 0x8000000000008009,
    0x000000000000008A, 0x0000000000000088, 0x0000000080008009, 0x000000008000000A,
    0x000000008000808B, 0x800000000000008B, 0x8000000000008089, 0x8000000000008003,
    0x8000000000008002, 0x8000000000000080, 0x000000000000800A, 0x800000008000000A,
    0x8000000080008081, 0x8000000000008080, 0x0000000080000001, 0x8000000080008008,
)


def rol(value, shift):
    return value if shift == 0 else ((value << shift) | (value >> (64 - shift))) & MASK


def permute(a):
    for rc in RC:
        c = [a[x] ^ a[x + 5] ^ a[x + 10] ^ a[x + 15] ^ a[x + 20] for x in range(5)]
        d = [c[(x - 1) % 5] ^ rol(c[(x + 1) % 5], 1) for x in range(5)]
        for y in range(5):
            for x in range(5):
                a[x + 5 * y] ^= d[x]
        b = [0] * 25
        for y in range(5):
            for x in range(5):
                b[y % 5 + 5 * ((2 * x + 3 * y) % 5)] = rol(a[x + 5 * y], ROT[x][y])
        for y in range(5):
            for x in range(5):
                a[x + 5 * y] = b[x + 5 * y] ^ ((~b[(x + 1) % 5 + 5 * y]) & b[(x + 2) % 5 + 5 * y])
        a[0] ^= rc


def keccak256(payload):
    rate = 136
    padded = bytearray(payload)
    padded.append(0x01)
    padded.extend(b"\x00" * ((rate - (len(padded) % rate)) % rate))
    padded[-1] |= 0x80
    state = [0] * 25
    for start in range(0, len(padded), rate):
        block = padded[start:start + rate]
        for i in range(rate // 8):
            state[i] ^= int.from_bytes(block[i * 8:i * 8 + 8], "little")
        permute(state)
    return b"".join(x.to_bytes(8, "little") for x in state)[:32]


def word(value):
    if isinstance(value, str) and value.startswith("0x"):
        raw = bytes.fromhex(value[2:])
        if len(raw) == 32:
            return raw
        return raw.rjust(32, b"\x00")
    if isinstance(value, bytes):
        return value.rjust(32, b"\x00")
    return int(value).to_bytes(32, "big")


def hx(data):
    return "0x" + data.hex()


def H(data):
    return keccak256(data)


def array_hash(hashes):
    # Solidity abi.encode(length, bytes32[]) includes the dynamic-array offset.
    return H(word(len(hashes)) + word(64) + word(len(hashes)) + b"".join(hashes))


def v1_call_hash(call):
    typehash = H(b"ExecutionCall(address target,uint256 value,bytes data)")
    data = bytes.fromhex(call["data"][2:])
    return H(typehash + word(call["target"]) + word(int(call["value"])) + H(data))


def v2_call_hash(call):
    typehash = H(b"ExecutionCall(address target,uint256 value,bytes data,uint8 operation)")
    data = bytes.fromhex(call["data"][2:])
    return H(typehash + word(call["target"]) + word(int(call["value"])) + H(data) + word(call["operation"]))


def domain_separator(version, chain_id, account):
    domain_type = H(b"EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)")
    return H(domain_type + H(b"Cresnex IntentLock") + H(str(version).encode()) + word(chain_id) + word(account))


def digest(domain, struct_hash):
    return H(b"\x19\x01" + domain + struct_hash)


def v1_struct_hash(manifest):
    typehash = H(b"IntentManifest(address account,address agent,uint256 chainId,bytes32 callsHash,address inputToken,uint256 maxInputAmount,address outputToken,uint256 minOutputAmount,address recipient,address approvalToken,address approvalSpender,uint256 maxFinalAllowance,uint256 nonce,uint48 validAfter,uint48 validUntil,bool allowBatch)")
    fields = ["account", "agent", "chainId", "callsHash", "inputToken", "maxInputAmount", "outputToken", "minOutputAmount", "recipient", "approvalToken", "approvalSpender", "maxFinalAllowance", "nonce", "validAfter", "validUntil", "allowBatch"]
    return H(typehash + b"".join(word(manifest[k]) for k in fields))


def v2_policy_hash(policy):
    asset_type = H(b"AssetConstraint(address token,uint256 maxSpend,address recipient,uint256 minReceive,uint256 minFinalBalance)")
    allowance_type = H(b"AllowanceConstraint(address token,address spender,uint256 maxFinalAllowance)")
    assets = [H(asset_type + word(a["token"]) + word(a["maxSpend"]) + word(a["recipient"]) + word(a["minReceive"]) + word(a["minFinalBalance"])) for a in policy["assets"]]
    allowances = [H(allowance_type + word(a["token"]) + word(a["spender"]) + word(a["maxFinalAllowance"])) for a in policy["allowances"]]
    module_data = bytes.fromhex(policy["moduleData"][2:])
    policy_type = H(b"Policy(uint8 module,bytes32 assetsHash,bytes32 allowancesHash,uint256 maxNativeSpend,uint256 minFinalNativeBalance,bytes32 moduleDataHash)")
    return H(policy_type + word(policy["module"]) + array_hash(assets) + array_hash(allowances) + word(policy["nativeConstraint"]["maxSpend"]) + word(policy["nativeConstraint"]["minFinalBalance"]) + H(module_data))


def v2_struct_hash(manifest):
    typehash = H(b"IntentManifest(uint16 version,address account,address owner,address agent,uint256 chainId,bytes32 callsHash,bytes32 policyHash,uint256 nonce,uint48 validAfter,uint48 validUntil,bool allowBatch,uint8 evidenceMode)")
    fields = ["version", "account", "owner", "agent", "chainId", "callsHash", "policyHash", "nonce", "validAfter", "validUntil", "allowBatch", "evidenceMode"]
    return H(typehash + b"".join(word(manifest[k]) for k in fields))


def expected(call_hashes, calls_hash, struct_hash, version, chain_id, account):
    domain = domain_separator(version, chain_id, account)
    return {
        "callStructHashes": [hx(x) for x in call_hashes],
        "callsHash": hx(calls_hash),
        "intentStructHash": hx(struct_hash),
        "domainSeparator": hx(domain),
        "digest": hx(digest(domain, struct_hash)),
    }


def build():
    account = "0x000000000000000000000000000000000000a001"
    owner = "0x000000000000000000000000000000000000a002"
    agent = "0x000000000000000000000000000000000000a003"
    token_in = "0x000000000000000000000000000000000000a004"
    token_out = "0x000000000000000000000000000000000000a005"
    recipient = "0x000000000000000000000000000000000000a006"
    spender = "0x000000000000000000000000000000000000a007"
    chain_id = 31337
    base_calls = [
        {"target": "0x000000000000000000000000000000000000a101", "value": "7", "data": "0x1234"},
        {"target": "0x000000000000000000000000000000000000a102", "value": "0", "data": "0xdeadbeef"},
    ]
    v2_calls = [{**c, "operation": 0} for c in base_calls]
    policy = {"module": 3, "assets": [], "allowances": [], "nativeConstraint": {"maxSpend": "123", "minFinalBalance": "4"}, "moduleData": "0x"}

    out = {"metadata": {
        "description": "Fixed cross-schema EIP-712 golden vectors for the currently implemented IntentLock V1 and V2 schemas; V3 inherits V2.",
        "generator": "shared/test-vectors/generate_eip712_vectors.py",
        "command": "python3 shared/test-vectors/generate_eip712_vectors.py",
        "reference": "Standalone Python 3 implementation using the Keccak-f[1600] permutation and manual ABI/EIP-712 encoding; no repository source, SDK, web code, or external crypto package is imported.",
        "python": "3.14.10 CPython; standard library only (exact version used for this fixture)",
    }, "chainId": str(chain_id), "account": account}

    def v1_case(calls, boundary=False):
        call_hashes = [v1_call_hash(c) for c in calls]
        ch = array_hash(call_hashes)
        m = {"account": account, "agent": agent, "chainId": str(chain_id), "callsHash": hx(ch), "inputToken": token_in,
             "maxInputAmount": str((1 << 256) - 1 if boundary else 100), "outputToken": token_out,
             "minOutputAmount": str((1 << 256) - 2 if boundary else 5), "recipient": recipient, "approvalToken": token_in,
             "approvalSpender": spender, "maxFinalAllowance": str((1 << 256) - 1 if boundary else 0),
             "nonce": str((1 << 256) - 1 if boundary else 42), "validAfter": str((1 << 48) - 2 if boundary else 1000),
             "validUntil": str((1 << 48) - 1 if boundary else 2000), "allowBatch": len(calls) > 1}
        return {"calls": calls, "manifest": m, "expected": expected(call_hashes, ch, v1_struct_hash(m), 1, chain_id, account)}

    def v2_case(calls, boundary=False):
        call_hashes = [v2_call_hash(c) for c in calls]
        ch = array_hash(call_hashes)
        p = {**policy}
        ph = v2_policy_hash(p)
        m = {"version": 2, "account": account, "owner": owner, "agent": agent, "chainId": str(chain_id), "callsHash": hx(ch),
             "policyHash": hx(ph), "nonce": str((1 << 256) - 1 if boundary else 42),
             "validAfter": str((1 << 48) - 2 if boundary else 1000), "validUntil": str((1 << 48) - 1 if boundary else 2000),
             "allowBatch": len(calls) > 1, "evidenceMode": 1}
        result = expected(call_hashes, ch, v2_struct_hash(m), 2, chain_id, account)
        result["policyHash"] = hx(ph)
        return {"calls": calls, "policy": p, "manifest": m, "expected": result}

    out["v1"] = {"single": v1_case(base_calls[:1]), "multi": v1_case(base_calls), "boundary": v1_case([base_calls[0] | {"value": str((1 << 256) - 1)}], True)}
    out["v2"] = {"single": v2_case(v2_calls[:1]), "multi": v2_case(v2_calls), "boundary": v2_case([v2_calls[0] | {"value": str((1 << 256) - 1)}], True)}
    out["v3"] = {"inherits": "v2", "single": out["v2"]["single"]["expected"], "multi": out["v2"]["multi"]["expected"], "boundary": out["v2"]["boundary"]["expected"]}

    for schema, fn, version in [("v1", v1_call_hash, 1), ("v2", v2_call_hash, 2)]:
        one = out[schema]["single"]
        m = dict(out[schema]["multi"]["manifest"])
        reverse = list(reversed(out[schema]["multi"]["calls"]))
        hashes = [fn(c) for c in reverse]
        ch = array_hash(hashes)
        m["callsHash"] = hx(ch)
        if schema == "v2":
            sh = v2_struct_hash(m)
        else:
            sh = v1_struct_hash(m)
        out[schema]["negative"] = {
            "emptyCallsHash": hx(array_hash([])),
            "reorderedCallsHash": hx(ch),
            "reorderedDigest": hx(digest(domain_separator(version, chain_id, account), sh)),
            "differentChainDomainSeparator": hx(domain_separator(version, chain_id + 1, account)),
            "differentAccountDomainSeparator": hx(domain_separator(version, chain_id, "0x000000000000000000000000000000000000a009")),
            "wrongVersionDigest": hx(digest(domain_separator(3 - version, chain_id, account), one["expected"] and (v1_struct_hash(one["manifest"]) if schema == "v1" else v2_struct_hash(one["manifest"])))),
        }
    return out


if __name__ == "__main__":
    result = build()
    destination = Path(__file__).with_name("eip712-vectors.json")
    destination.write_text(json.dumps(result, indent=2) + "\n")
    print(f"wrote {destination}")
