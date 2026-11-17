# Per-slice dependency register



These are recorded as blocking dependencies. None is a waiver, an accepted exception, or a completed investigation.

| ID | Dependency | Blocks | Owner |
|---|---|---|---|
| R-G0 / G0 | Inventory/dispositions recorded in T006 evidence; no claim of compatible current merge | Closed at inventory level; implementation still gated | External reviewer + operator |
| G1 | Coverage and citation delta audit recorded in T007 evidence | Closed at requirements level | External reviewer |
| G2 | Analyze passes with zero unresolved material findings | All implementation | External reviewer |
| R-S4 | S4a/S4b boundaries accepted; actual independently runnable production-object gates remain to be verified | S4a/S4b authorization | External reviewer |
| Link closure | Verify actual per-binary production-object, original flags, generated-input and shader closure at S4a authorization; full archive and native integration at S4b | S4a authorization and S4a/S4b targeted execution | External reviewer |
| R-ANE / PR-04 | Accepted same-generation resolved profile and calibration design; exact cold-first workload bindings, live admission, profile reconstruction, verification and cancellation evidence | S4b authorization and T067 | External reviewer |
| R-A1 | Confirmation that no same-tree consumer assumes old StartEvent byte offsets | S1 | External reviewer |
| R-C1 | Exact live-Engine access and ordering for `refreshCommandLimits()` | S3 | External reviewer |
| R-C2 | Exact StartEvent callback branch and published-capacity source | S3 | External reviewer |
| R-C3 | Model-less `readyEventFor` lane validation against recovered execution configuration | S3/S4b | External reviewer |
| R-D1 | `FileRestore` span-copy and hash integration points | S4a | External reviewer |
| R-E1 | Exact `RuntimeModel::setAneFfn` binding update and exception-safe installation | S4a/S4b | External reviewer |
| R-E4 | Notification seat plus independent backend buffer/driver-handler and host-runner retirement proof, including partial submission | S4a | External reviewer |
| R-F2 | Target persistent-namespace formula and retained-graph mapping | S4a/S4b | External reviewer |
| R-F3 | Stale-candidate reaping and worker-slot release API | S3/S4b | External reviewer |
| R-G | Exact Python fixture/constructor and launcher/CLI/Swift inventory | S5 | External reviewer |
| R-G3 | Swift test availability and documented skips on the operator host | S5 | External reviewer + operator |
| R-AS | Per-slice assertion dispositions and the re-derived 36-case reconciliation | Every slice, S6, Convergence | External reviewer |
| R-P | Physical configuration availability and representative mechanism coverage | S6, final acceptance | Operator |
| R-T1 | Exact Git-safe execution command matrix | Every execution | External reviewer + operator |
| R-T2 | Review invocation mechanism (resolved: separate independent sessions; execution still mandatory per slice) | Every slice gate | External reviewer |
| R-T3 | Source-stability manifest and archive procedure | Every gate, S6 | External reviewer |
| R-T4 | Operator-run full repository gate sequence and sanitizer/hardware checks | S6 | Operator |
| Status boundary | `Status.cpp` includes `RuntimeResources.hpp`; the shared declaration boundary must be reconciled before the dependent status path compiles | S3 | External reviewer |

**No implementation task is executable while any dependency in this table that blocks its slice remains open.** The S4 link closure and recovery-calibration design are explicitly not claimed complete. No implementation agent may research or invent them.

---

Exact evidence is established at each owning authorization.

## Final software disposition

All prior owning slice dependencies have accepted local evidence. R-AS, R-T1, R-T3 and R-T4 ACCEPT by R017/R018 and R021; R-T2 resolved by separate independent sessions. R-P remains DEFERRED OPEN under D07 and blocks full physical acceptance only. No outstanding pre-authorization dependency blocks software delivery. The original register above remains historical.
