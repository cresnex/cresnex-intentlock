# Statistical-analysis plan — reviewed descriptive mode

**Prespecified for a future approved run; no repeated data collected or analyzed here.** This addendum reviews, rather than edits, the old sealed protocol’s nominal-bootstrap suggestion. Default reviewed mode is **DESCRIPTIVE_ONLY_NO_INFERENTIAL_SIGNIFICANCE**. It prevents repeated deterministic states from becoming artificial sample size.

## Units and estimands

Experimental context: one of three fixed signed Swap policies/call packages. Execution pair: both implementations on equivalent fresh fixtures for one scheduled repetition. Time block: one pair per each of the three contexts. There are three contexts, 90 proposed pairs, 180 proposed selected observations, 30 sequential blocks and **no demonstrated population of independent workload draws**. Adjacent/serial blocks may share host drift. Do not set independent n=90/180 for general performance claims.

For each legitimate context separately, report `D_r=G_A,r−G_B,r` and `R=1−sum G_B/sum G_A`. The rejection-context version is a separate secondary endpoint. Percentages use the paired Original V2 denominator; retain rational/integer arithmetic before cosmetic rounding. Do not average percentages across heterogeneous contexts or combine legitimate and rejection outcomes.

For gas, show all 30 pairs, min/max, median, distinct value count, counts of positive/zero/negative D, and per-arm deviations from a reproducible exact context. For deterministic equal repeats, range/IQR may be zero: report that fact without calling it a narrow population confidence interval. Data disagreement is investigated against signed bytes, warmness/state, runtime/build and environment; do not replace it with the accepted pilot value.

For each of submission, receipt observation and total processing separately, show per-arm n, median, Q1/Q3, min/max, all paired differences and their median. Define sample quantiles by linear interpolation at zero-based `(n−1)q`; do not silently switch percentile algorithms. Display block/time order and AB/BA/position breakdowns as **descriptive diagnostics**, retaining empty or small strata. Do not select a favorable boundary or subset after collection.

## Meaningful uncertainty

Receipt-gas determinism across identical states does not justify a workload-population CI, t-test, p-value, effect-size standard error based on 30 duplicates, or declaration of significance. There is no gas sampling distribution over distinct workloads here. Generalization requires additional prospectively sampled/controlled distinct contexts and an appropriate design.

Latency has meaningful empirical variability, but independent/exchangeable blocks and a target time/environment population have not been established. Therefore the default outputs are finite-run distributions, paired differences, ranges/IQR and order plots, **not inferential CIs or significance tests**. IQR/range are observed spread, not uncertainty about a population parameter.

Retain per-query monotonic starts/ends, last-absent/first-present receipt observations and timer metadata as measurement-observation limitations. The visibility bracket in existing timelines reflects RPC availability under provider-consistency assumptions; it is not a statistical CI or precise block-inclusion interval. Nanosecond-format timestamps do not establish nanosecond measurement accuracy. Prospectively record timer API/resolution and host configuration, not invented retrospective values.

The previous protocol’s 10,000 paired block-bootstrap resamples can remain a *proposed sensitivity calculation*, not an approved inferential default. Before any confidence interpretation, freeze a defensible sampling population, block dependence/session model and independently reviewed resampling assumptions. Preserve whole paired blocks/arms and all scenario records; never bootstrap A and B independently. A zero-width bootstrap interval for deterministic duplicates is not evidence of general certainty. Do not decide whether to present a CI merely because an observed interval looks favorable; any analysis-mode amendment is prospective and requires review. No current six-action intervals are calculated.

## Reliability, rates and missingness

Always report planned/enrolled/submitted/receipt-observed/state-verified counts, complete pairs, incomplete pairs, setup failures, not-started slots and reasons. Show all valid observations, including those from a stopped run. Complete-pair summaries are explicitly conditional when missingness exists; a partially completed run cannot meet the 90-pair completion gate.

LCR may be reported descriptively over the 120 planned applicable legitimate attempts if actually enrolled and resolved; do not mix structural rejection or quarantine-denial controls into its denominator or extrapolate a general benign population rate. ARR/RC are N/A for the three repeatability contexts. Their future security cohorts must predefine applicability and enrollments; unresolved applicable outcomes stay in denominators with worst/best verification bounds, not evaluable-only success rates. Exclude only truly inapplicable N/A cases; zero applicable N gives N/A.

## Primary paper endpoint is unchanged

The frozen `transfer-high-k8` confirmatory design remains separate: 200 distinct controlled contexts in 20 paired clusters, ratio-of-sums reduction and a predefined one-sided nominal 95% lower bound (5th percentile of 10,000 paired cluster resamples with the documented interpolation and seed stream). Both effect and lower bound must meet 10% with all security gates. This repeated Swap review neither replaces that endpoint nor claims its sample size/power/threshold has been met. A new scientific endpoint must be prospectively approved; the three exploratory savings are not such an amendment.

Complete PEC, whole-program NE and precise mining latency remain N/A. Supplementary helper entries, comparisons, polling counts, whole-transaction fees and within-policy Jaccard must retain their units and may not stand in for primary parameters.
