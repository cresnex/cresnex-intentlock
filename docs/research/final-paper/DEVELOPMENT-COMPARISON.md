# All historical development gas diagnostics

External account-call gas; not whole test-function gas, transaction receipt gas or complete PEC. All 22 cases are retained. Positive V1-minus-V2 is a regression. Positive saving is V2 minus V1.1. Source: accepted REPORT-v1.md, bound in the CSV.

| Case | V2 | V1 | V1.1 | V1 minus V2 | Saving vs V2 | Saving % |
| --- | --- | --- | --- | --- | --- | --- |
| residual-allowance | 386649 | 384358 | 379256 | -2291 | 7393 | 1.9121 |
| swap-2-early-fallback | 198482 | 198730 | 197311 | +248 | 1171 | 0.5900 |
| swap-4-early | 221728 | 221615 | 220557 | -113 | 1171 | 0.5281 |
| swap-4-late | 224062 | 223223 | 220817 | -839 | 3245 | 1.4483 |
| swap-8-early | 260230 | 260117 | 259059 | -113 | 1171 | 0.4500 |
| swap-8-late | 267232 | 264941 | 259839 | -2291 | 7393 | 2.7665 |
| swap-8-late-reverse-order | 267232 | 264941 | 259839 | -2291 | 7393 | 2.7665 |
| transfer-fallback | 104876 | 104876 | 104876 | +0 | 0 | 0.0000 |
| wrong-chain | 12865 | 12865 | 12865 | +0 | 0 | 0.0000 |
| shape-missing-input | 35146 | 37481 | 32074 | +2335 | 3072 | 8.7407 |
| cross-transaction-policy-change | 39700 | 37395 | 32078 | -2305 | 7622 | 19.1990 |
| ordered-call-substitution | 44508 | 42217 | 37115 | -2291 | 7393 | 16.6105 |
| shape-missing-output-recipient | 39700 | 37395 | 32078 | -2305 | 7622 | 19.1990 |
| overspend-rollback | 381220 | 378929 | 373827 | -2291 | 7393 | 1.9393 |
| policy-substitution | 58390 | 56099 | 50997 | -2291 | 7393 | 12.6614 |
| postcondition-rollback | 384535 | 382244 | 377142 | -2291 | 7393 | 1.9226 |
| quarantine-threshold-and-denial | 10413 | 10413 | 10413 | +0 | 0 | 0.0000 |
| nonce-replay | 15222 | 15222 | 15222 | +0 | 0 | 0.0000 |
| ordinary-target-failure | 195416 | 193125 | 188023 | -2291 | 7393 | 3.7832 |
| unauthorized-agent | 10378 | 10378 | 10378 | +0 | 0 | 0.0000 |
| invalid-owner-signature | 63407 | 61116 | 56014 | -2291 | 7393 | 11.6596 |
| wrong-recipient-rollback | 386361 | 384070 | 378968 | -2291 | 7393 | 1.9135 |
