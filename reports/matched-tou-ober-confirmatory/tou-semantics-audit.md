# TOU source-semantics check

Pinned original artifact commit: `6b04ebfa37e3932d82ba9977769feb9643886313`.
Original source: `constraintPackage/moneyFlowInfer.py`, SHA-256 `4ac511c8adbfd648758fa6f0a524a6e98d00d402daa5ea6034b237b7bfb0f232`.

The original implementation collects `transferAmount` values under a `targetFunc + "+" + targetFuncType` key. Its inference stage creates the amount range only when the training list has at least two entries and the maximum differs from the minimum (source lines 426–432). Its validation stage flags a transfer when `transferAmount > maxValue` (lines 583–595). The original code associates the outgoing upper-bound label with `+invest` or `+withdraw` target-function types.

The frozen local profiles `[40,75,100]` and `[40,80,120]` each have three varied observations, so they meet that inference gate and yield maxima 100 and 120. The research token fixture rejects an individual outgoing transfer when its amount exceeds the corresponding maximum. It does not sum a batch.

The local comparator maps an account's outgoing ERC-20 transfers to one synthetic monitored outflow context. It does not reconstruct the original function/type grouping, victim-contract instrumentation, transaction parser, or historical dataset. Its enforcement is a mock-token runtime hook. Therefore these results are an adapted evaluation of the TOU maximum predicate, not faithful execution of the Trace2Inv runtime or benchmark.

The mock fixture exposes an unrestricted `configureTOU` setter. The frozen test sets it before execution and does not include configuration attacks; deployable TOU enforcement is not established.
