# Deterministic Phase 1 demonstration

This executes actual Solidity in Foundry's local test EVM. It starts no RPC node, asks for no wallet key, sends no network transaction and deploys nothing to a network. Test-only constructors are local fixture setup. The decisions are made by the contracts, not by the SDK.

From this isolated development directory:

```bash
cd contracts
forge_bin="${INTENTLOCK_FORGE_BIN:-$HOME/.foundry/bin/forge}"
"$forge_bin" test --match-contract Phase1DemoTest --match-test testPhase1DemoV2 -vvvv
```

The single deterministic V2 demonstration performs these stages sequentially:

| Stage | Expected and observed result |
|---|---|
| Valid signed transfer, nonce 1 | ALLOW; true return, nonce consumed, recipient receives 100000000 input-token units |
| Invalid owner signature, nonce 2 | BLOCK; InvalidOwnerSignature revert; nonce remains unused |
| Authenticated swap with insufficient received output, nonce 3 | Inner ROLLBACK; false return, nonce consumed, token movement/mint/approval restored, stored violation and strike 1 |
| Repeat violations, nonces 4 and 5 | Three strikes, QUARANTINE; all three stored evidence records remain readable |
| New valid intent, nonce 6 | AgentQuarantinedError; new nonce unused and no further transfer |

These are observed assertions, not screenshots or mocked SDK verdicts. The verbose trace shows the attempted input transfer/output mint and the failed minimum-output check inside the reverted self-call. Successful outer containment leaves evidence and strikes intact.

Actual evidence: phase1-evidence/phase1-demo.log, test source contracts/test/phase1/Phase1Demo.t.sol.

The same demonstration on the experimental SCOPE v1.2 account:

```bash
"$forge_bin" test --match-contract Phase1DemoTest --match-test testPhase1DemoCandidate -vvvv
```

Both demonstrations passed. A third test emits an actual Solidity hashing/signature vector used by SDK compatibility assertions:

```bash
"$forge_bin" test --match-contract Phase1DemoTest --match-test testSdkCanonicalVector -vv
```

The combined recorded run completed 3 selected tests, 0 failures. Each ordinary `forge test` run isolates its state; repeating the command does not reuse mined nonces or prior quarantine state.

The full post-demo suite passed 691 tests, 0 failed, 2 optional opcode skips. Full-suite counts include inherited tests, not 691 unique attack classes. Current matched gas results were re-executed separately and match the earlier package exactly; they are not demo gas measurements.
