# Full preserved development-gas comparison

Historical measured Foundry external account-call gas: fixed 5M forwarded gas, cold account/storage controls. Not transaction receipts, whole-test gas or certified PEC. No new gas measurements were collected in this preparation. Each case retains the exact accepted input/state/runtime hashes in the JSON.

| Case | V2 | V1 | V1.1 | V1 saving vs V2 | V1.1 saving vs V1 | V1.1 saving vs V2 (%) |
|---|---:|---:|---:|---:|---:|---:|
| residual-allowance | 386,649 | 384,358 | 379,256 | +2,291 | +5,102 | +7,393 (+1.9121%) |
| swap-2-early-fallback | 198,482 | 198,730 | 197,311 | -248 | +1,419 | +1,171 (+0.5900%) |
| swap-4-early | 221,728 | 221,615 | 220,557 | +113 | +1,058 | +1,171 (+0.5281%) |
| swap-4-late | 224,062 | 223,223 | 220,817 | +839 | +2,406 | +3,245 (+1.4483%) |
| swap-8-early | 260,230 | 260,117 | 259,059 | +113 | +1,058 | +1,171 (+0.4500%) |
| swap-8-late | 267,232 | 264,941 | 259,839 | +2,291 | +5,102 | +7,393 (+2.7665%) |
| swap-8-late-reverse-order | 267,232 | 264,941 | 259,839 | +2,291 | +5,102 | +7,393 (+2.7665%) |
| transfer-fallback | 104,876 | 104,876 | 104,876 | +0 | +0 | +0 (+0.0000%) |
| wrong-chain | 12,865 | 12,865 | 12,865 | +0 | +0 | +0 (+0.0000%) |
| shape-missing-input | 35,146 | 37,481 | 32,074 | -2,335 | +5,407 | +3,072 (+8.7407%) |
| cross-transaction-policy-change | 39,700 | 37,395 | 32,078 | +2,305 | +5,317 | +7,622 (+19.1990%) |
| ordered-call-substitution | 44,508 | 42,217 | 37,115 | +2,291 | +5,102 | +7,393 (+16.6105%) |
| shape-missing-output-recipient | 39,700 | 37,395 | 32,078 | +2,305 | +5,317 | +7,622 (+19.1990%) |
| overspend-rollback | 381,220 | 378,929 | 373,827 | +2,291 | +5,102 | +7,393 (+1.9393%) |
| policy-substitution | 58,390 | 56,099 | 50,997 | +2,291 | +5,102 | +7,393 (+12.6614%) |
| postcondition-rollback | 384,535 | 382,244 | 377,142 | +2,291 | +5,102 | +7,393 (+1.9226%) |
| quarantine-threshold-and-denial | 10,413 | 10,413 | 10,413 | +0 | +0 | +0 (+0.0000%) |
| nonce-replay | 15,222 | 15,222 | 15,222 | +0 | +0 | +0 (+0.0000%) |
| ordinary-target-failure | 195,416 | 193,125 | 188,023 | +2,291 | +5,102 | +7,393 (+3.7832%) |
| unauthorized-agent | 10,378 | 10,378 | 10,378 | +0 | +0 | +0 (+0.0000%) |
| invalid-owner-signature | 63,407 | 61,116 | 56,014 | +2,291 | +5,102 | +7,393 (+11.6596%) |
| wrong-recipient-rollback | 386,361 | 384,070 | 378,968 | +2,291 | +5,102 | +7,393 (+1.9135%) |

Positive means saved gas. V1 regressions of -248 and -2,335 are deliberately retained. No measured V1.1 case worsens against V1 or V2; five cases remain unchanged. This is an observation over these 22 cases only, not a universal performance guarantee. Multi-operation rows cover only the final observed call. All cases preserve matching tested decisions and protected state, not a whole-program security audit.

The Transfer control is unchanged. The eight-constraint late-witness Swap saves 7,393 call gas versus V2 (about 2.77%), not a completed >=10% receipt-gas endpoint. Complete PEC and whole-program NE remain N/A.
