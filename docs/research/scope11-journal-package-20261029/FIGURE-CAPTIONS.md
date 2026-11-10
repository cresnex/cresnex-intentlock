# Figure data and prospective captions

The data files are exact extractions of accepted observations, not additional research measurements. No rendered scientific figures or inferred error bars were generated. Matplotlib was unavailable in the inspected environment; no plotting dependency was installed. A journal production step can render these files using standard scientific plotting tools after the target format is chosen.

## Figure 1 — actual receipt gas, separated cohorts

Source: `figures/receipt-gas.csv` or `figure-data.json::receipt_gas`.

Use two explicitly separated panels. Panel A: grouped Original V2 / SCOPE V1.1 bars for k2 early and k8 late **legitimate** contexts. Panel B: a separate grouped pair for **structural missing-input rejection**. Label gas units and annotate the integer gas differences and V2-denominator percentages. Set each bar-panel axis baseline to zero. Do not sum or average the two cohorts, hide rejections or depict n>1. Each context has one matched pair; do not add a fabricated confidence interval or standard deviation.

Caption: “Whole-transaction receipt gas from three selected local-Anvil matched contexts. V1.1 saves 1,171 and 7,393 gas in two legitimate contexts and 3,072 gas in a separate structural-rejection context. One pair per context; these observations are exploratory and are not certified policy-only PEC or a representative performance estimate.”

## Figure 2 — all six local timing observations

Source: `figures/latency.csv`, `tables/trial-latency.csv` or `figure-data.json::latency`.

Use three labeled facets: submission ms, receipt-observation ms and total-processing ms. Display paired points for both implementations by context, retaining legitimate/rejection labels. Preserve execution order in annotations. Do not add error bars, infer block-inclusion time, merge timing boundaries or omit the higher V1.1 total times. Raw ns fields retain full precision; rounding in the display is cosmetic.

Caption: “Single local monotonic observations with separately declared boundaries. Total processing includes preparation/signing, guards, fee checks and protected-state verification; receipt observation reflects RPC availability and 25 ms polling. V1.1 total time is higher in two contexts. No causal or statistically supported latency improvement follows.”

## Figure 3 — architecture and optimization boundary

Source: Mermaid diagram in `JOURNAL-DRAFT.md` and frozen source anchors.

Show the alternative membership-helper implementations as a comparison, not two sequential production stages. Surrounding authorization, call binding, financial postconditions, isolation, evidence and containment are common. Caption must say that the mathematical argument addresses the pure helper under specified ABI/build/control-flow assumptions; the diagram is not a proof of all account behaviors.
