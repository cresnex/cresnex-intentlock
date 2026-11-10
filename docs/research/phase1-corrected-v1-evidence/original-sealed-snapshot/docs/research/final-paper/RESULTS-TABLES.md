# Observed results

Receipt gas is supplementary; full PEC/NE are N/A. No studies are pooled.

| Context | V2 receipt gas | V1.1 receipt gas | Saving (gas) | Saving (%) |
| --- | --- | --- | --- | --- |
| swap-k2-early | 222,366 | 221,195 | 1,171 | 0.5266 |
| swap-k8-late | 300,276 | 292,883 | 7,393 | 2.4621 |
| reject-missing-input-k8 | 80,878 | 77,806 | 3,072 | 3.7983 |

## Counterbalanced validation

| Block/context | V2 gas | V1.1 gas | V2 total (ms) | V1.1 total (ms) | V1.1 minus V2 (ms) |
| --- | --- | --- | --- | --- | --- |
| block-01 / reject-missing-input-k8 | 80878 | 77806 | 556.567 | 671.147 | +114.580 |
| block-01 / swap-k2-early | 222366 | 221195 | 510.742 | 546.698 | +35.955 |
| block-01 / swap-k8-late | 300276 | 292883 | 502.543 | 616.277 | +113.734 |
| block-11 / swap-k2-early | 222366 | 221195 | 462.199 | 516.786 | +54.587 |
| block-11 / swap-k8-late | 300276 | 292883 | 526.042 | 501.235 | -24.807 |
| block-11 / reject-missing-input-k8 | 80878 | 77806 | 504.334 | 458.662 | -45.672 |

## Exploratory latency

| Study/context | Arm | Submission (ms) | Receipt observation (ms) | Total (ms) |
| --- | --- | --- | --- | --- |
| exploratory / swap-k2-early | V2 | 8.363 | 40.214 | 462.310 |
| exploratory / swap-k2-early | V1.1 | 7.921 | 39.479 | 387.223 |
| exploratory / swap-k8-late | V1.1 | 8.556 | 46.620 | 523.721 |
| exploratory / swap-k8-late | V2 | 8.621 | 43.882 | 378.223 |
| exploratory / reject-missing-input-k8 | V2 | 8.161 | 34.154 | 397.602 |
| exploratory / reject-missing-input-k8 | V1.1 | 8.168 | 33.037 | 436.822 |
