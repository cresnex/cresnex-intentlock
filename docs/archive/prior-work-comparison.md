# Prior-work comparison

Evidence labels: **MEASURED** = newly observed gas/measurement; **TESTED** = executed finite automated checks; **FORMALLY PROVED** = solver-verified with reviewed assumptions (none here); **INFERRED** = source/logic analysis; **NOT VERIFIED** = not executed, unavailable, or outside the tested model. Paper-reported results are not locally MEASURED.


Inspected local sources: 16-entry `docs/research/final-paper/references/literature-matrix.csv`; baseline code under contracts/src/baselines; corpus metadata/definitions; historical pilot journal; development and receipt tables. Eight selected primary sources below were opened during this audit. Other entries remain inherited bibliography, not independently revalidated publications. No published system was reimplemented or benchmarked locally here.

## Published methods and standards
| Method / primary permanent source | Security model and implemented guarantees | Original benchmark / overhead endpoint | Local experimental match |
|---|---|---|---|
| [EIP-712](https://eips.ethereum.org/EIPS/eip-712) | Typed structured signing and domain separation; explicitly excludes application replay protection | Standard, no comparable gas benchmark | NOT APPLICABLE; conceptual authorization dependency |
| [ERC-4337](https://eips.ethereum.org/EIPS/eip-4337) | UserOperations, EntryPoint and account-defined validation; guarantees depend on account implementation | Standard and bundler/account architecture; no single portable overhead | NOT MATCHED; IntentLock ERC-4337 conformance not established |
| [Sereum, NDSS 2019](https://www.ndss-symposium.org/ndss-paper/sereum-protecting-existing-smart-contracts-against-re-entrancy-attacks/) / DOI 10.14722/ndss.2019.23413 | EVM runtime monitoring against reentrancy for existing contracts | Ethereum transaction reexecution; paper reports 9.6% runtime overhead (introduction), not account-call gas | NOT MATCHED; VM integration and attack model differ; locally NOT VERIFIED |
| [SODA, NDSS 2020 PDF](https://www.ndss-symposium.org/wp-content/uploads/2020/02/24449-paper.pdf) / DOI 10.14722/ndss.2020.24449 | Instrumented-EVM information collection and online detection applications | Eight detection apps across Ethereum/Expanse/Wanchain; paper reports 0.4% / 25.5% historical-block processing overhead without / with apps, not account gas | NOT MATCHED; detection does not imply signed post-state rollback. Use the actual paper, not the inconsistent SPA wording currently on its landing-page abstract |
| [ContractGuard author preprint](https://arxiv.org/abs/1911.10472) / publication DOI 10.1109/TSC.2019.2949561 | Embedded intrusion detection using context-tagged acyclic-path profiles | Paper reports mean deployment overhead 36.14% and runtime overhead 28.27% on real-life contracts | NOT MATCHED; different instrumentation, contracts, baseline and guarantees; paper-reported numbers NOT VERIFIED locally |
| [Solythesis, PLDI 2020](https://www.cs.toronto.edu/~fanl/papers/solythesis-pldi20.pdf) / DOI 10.1145/3385412.3385982 | Source instrumentation enforcing specified invariants with delta update/check | Paper reports mean CPU overhead 0.1% over 23 contracts (abstract), but average gas overhead 77.8% (§7) | NOT MATCHED; CPU overhead must not be presented as gas saving; different contracts/specifications and historical runtime |
| [Securify, CCS 2018](https://www.sri.inf.ethz.ch/publications/tsankov18securify) / DOI 10.1145/3243734.3243780 | Static semantic dependencies and compliance/violation patterns | Analyzer correctness/coverage and analysis cost; no runtime-account gas endpoint reproduced | NOT MATCHED; complementary static analysis, not runtime quarantine |
| [SmartOracle v1, 2024](https://arxiv.org/abs/2406.10054v1) / DOI 10.48550/arXiv.2406.10054 | Likely invariants mined from historical transactions, then abnormal-transaction detection | Invariant detection/precision and incident transactions; no comparable gas number extracted | NOT MATCHED; cited version is a preprint; inferred likely invariants differ from owner-signed constraints |

All numeric publication values above are **paper-reported / NOT VERIFIED locally**, not results of this audit. No percentage is normalized across unlike security models. The sources support the methodology distinctions, not IntentLock superiority.

## In-repository baselines
| Local implementation | Guaranteed/bound inputs | Missing guarantees | Current measurement |
|---|---|---|---|
| SignatureOnlyAccount (A) | Chain, account, submitting agent, nonce, expiry; nonReentrant call | Target/value/calldata and policy/outcome not signed; no strike/quarantine; target revert undoes nonce | MEASURED seven common single-call scenarios; 11 not applicable. Deliberate recipient-mutation harm control passes |
| SpendLimitGuardAccount (historical B) | Token and maximum plus authorization; fixed transfer API | Recipient and measured post-state not bound | Baseline suite TESTED; no new matched gas rows in this audit |
| PathAndSpendGuardAccount (historical C) | Target, selector, maximum plus authorization | Recipient and measured post-state not bound | Baseline suite TESTED; no new matched gas rows in this audit |
| V2 / v1 / v1.1 / candidate | Full ordered calls and policy plus measured outcomes, isolated rollback and persistent violation containment | Asset model/owner policy/resource limits remain explicit | MEASURED and TESTED 18 matched scenarios per account arm; no full-transaction receipts |

The A–E names in this audit's performance request differ from the old corpus A–E baseline identifiers. `gas-comparison.csv` uses explicit implementation names to avoid confusing historical SpendLimit/PathAndSpend baselines with SCOPE variants. Historical SemanticGuardAccount is MISSING, never synthesized as a comparator.

## Historical versus reproduced evidence
- **TESTED now:** corrected baseline 543/0/1; expanded full suite 676/0/2; baseline research 177/0/1; expanded research 281/0/2.
- **MEASURED now:** warm ordinary-target-failure V2 184881 vs v1.1 177179 (4.1659%); new cold successful swap numbers are a separate workload/boundary.
- **NOT VERIFIED as current execution:** six historical pilot rows flagged rollbackVerified (four policy-stage, two traced postcondition-stage); new chain/receipt replay was not performed. See audit-evidence/historical-pilot-inspection.json.
- **NOT VERIFIED as execution:** 1000 preregistered corpus definitions. The corpus metadata expressly says UNEXECUTED; count is not an attack-rejection rate or gas sample count.
- **NOT VERIFIED as current receipts/latency:** archived supplementary receipt/latency tables were inspected but not replayed or mixed with new frame gas. Frozen evidence and approvals do not authorize new deployments.

The substantiated contribution is a tested, source-bound, workload-specific pure-validator optimization and explicit security/measurement boundaries. A claim of overall superiority over published methods requires new neutral matched implementations and experiments with comparable guarantees.
