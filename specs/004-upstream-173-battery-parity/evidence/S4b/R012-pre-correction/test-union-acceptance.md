# S4b test union and acceptance

The local disposition is **HOLD**. [Targeted execution](targeted-execution.md) identifies applicable
results, build artifacts and existing gate failures. [S4a acceptance](../S4a/test-union-acceptance.md)
continues to cover the earlier callback, writer authority and transactional restore predicates.

| Coverage | S4b assertion | Registration and evidence |
|---|---|---|
| B00, B04, B15, B22 | Same native loop and one ReadyEvent across two populated cycles. Exact retained graph, Cache, KV pool and backing, state storage, WriteBehind and authority. Disposable strata moved out and destroyed in borrower order. Native prefill deltas prove suffix-only work. | `testRealColdAndWarmAdoption` in [runtime-bootstrap](1795771576725841000-runtime-bootstrap.log) and the [two-cycle witness](warm-recovery-proof.md) |
| B04, B05, B15 | Candidate uses its own model and plans with retained storage. Accepted measured tables survive a persistence callback that drops the writes. Warm preparation runs with zero free Full pages and headroom below one aligned extent. Representation and tier-intent mismatches refuse before adoption. | `testPrivateRecoveryResidencyAgainstRetainedGraph` in [runtime-resources](1795770246670563000-runtime-resources.log) |
| B05, B15, B22 | Cold startup adopts disk-backed KV and composite state, retains zero active or prefix-owned RAM pages through preparation, publishes no startup progress or internal request, and restores an actual disk prefix with one token of executed prefill. Separate absent and parseable stale inputs each take their appropriate real width-one measurement path. | `testColdStartupKeepsPersistedRestorePoint` in [runtime-bootstrap](1795771576725841000-runtime-bootstrap.log) |
| B05, B15 | Prefix ownership, active ownership, absent backing and an oversized runway independently refuse before acquisition. An explicit hold can reallocate Full extents, and both holds release all their references. | `testExclusiveRunway` in [elastic-kv-pool](1795733266215387000-elastic-kv-pool.log) |
| B08, B10, B11, B13, B14 | Candidate graph token, slot wake, stale reaping, real pre-Engine cancellation, rollback and terminal shutdown. | The complete lifecycle registrations in [runtime-bootstrap](1795771576725841000-runtime-bootstrap.log) |
| B05, B09, B12, B14 | Cold and warm adoption, over-ceiling refusal, Battery between phases, final admission, model-less configured lanes and observer teardown. | [runtime-bootstrap](1795771576725841000-runtime-bootstrap.log) and [native-main](1795770245448025000-native-main.log) |
| B08, B15, U03 | Submitted dependent waits leave Metal while accepted report debt remains. Logical ticket completion leaves a blocked physical callback outstanding. Actual ANE partial submission keeps the split until delayed report retirement. | `partialQueueFailureReleasesSubmittedWaits`, `preparationWaitsForActualCallback` in [handoff](shader-correction-handoff.log) and `partialQueueFailure` in [ane-ffn-faults](1795770354120548000-ane-ffn-faults.log) |
| U02, U03 | Streamed and loaded-whole placement survive opposite fresh planner choices under changed SSD room. Cap and floor stay fixed. A verified replacement ANE split imports its exact pause deadline, breaker and pending probe; the terminal stopped result is captured. | `testAStoreKeepsTheFloorOfTheRunsSpill` in [runtime-resources](1795770246670563000-runtime-resources.log) and `loses` in [ane-ffn-faults](1795770354120548000-ane-ffn-faults.log) |
| U02 | Real compatible coded-state reuse and negative representation check. Existing state storage assertions are registered in the approved suite. | [runtime-bootstrap](1795771576725841000-runtime-bootstrap.log), [runtime-resources](1795770246670563000-runtime-resources.log) and [qwen-state-storage](1795733406631061000-qwen-state-storage.log) |
| U06 | Synthetic one-lane cold-first startup with a persisted prefix. The narrow-M5 installed-model outcome remains open. | `testColdStartupKeepsPersistedRestorePoint` in [runtime-bootstrap](1795771576725841000-runtime-bootstrap.log) |
| U08, E01 | Native restored boundary and StateSource accompany effective Engine capacity. Earlier wire, forced-token routing and deferred-writer assertions remain in their accepted evidence. | [runtime-bootstrap](1795771576725841000-runtime-bootstrap.log) |

## Assertion dispositions

| Original witness | Completion disposition |
|---|---|
| Upstream startup work, table recall and stale checks | Shared startup retains the upstream bounded sequence and audits. The absent and shaped-stale disk fixtures assert the measurement and stale-detection diagnostics independently. D01 confines internal work to exclusive private scratch. |
| Battery suffix-only prefill, retained graph identity and lifecycle fence | Existing public request counts, single ReadyEvent, native capacity, StateSource, discovered prefix and executed prefill counters remain. Both restored and discovered boundaries are now checked independently, and the real checkpoint owner survives suspension. |
| Upstream adaptive history-cost oracle | The original measured, forced and constrained cycle assertions remain. An additional instrumented reconstruction asserts measured and unmeasured dispositions, an eligible sample and a positive context fit with unchanged base tables. This is linked evidence. |
| Upstream ANE verification and pause/probe assertions | The originally executed real-split fixture remains, including numerical verification and pending-probe behavior. The installed Bootstrap fixture now additionally checks the reconstructed split, retained graph and staged RuntimeModel and Engine around the owner fence. |
| Upstream tail pins and Battery engine replacement | Reference the accepted S2 `testStateTailsPinBoundedWindows` and `testRetainedCheckpointSurvivesEngineReplacement` assertions for Full/Slim tail eligibility, ordinary reclaim and surviving checkpoints. S4b adds a real retained checkpoint identity and both native boundaries across the actual two-phase owner handoff. |
| Shared-head reuse, reply-state promotion and checkpoints | Preserve the accepted S2 `testResumePointAndWantedChainsAreCertainReuse`, `testKeptHeadsAreWrittenBehind`, `testAHeadsKeptCheckpointIsNotWrittenBehind` and `testReplyStateLeavesTheReplayPointWrittenBehind` witnesses. No S4b change modifies their Cache or Engine dependencies. [S2 acceptance](../S2/test-union-acceptance.md) |

## S4b predicates still open (historical pre-D06 list)

- The added adaptive relearning predicate is compiled into the instrumented oracle. Installed-model execution is now authorized for these local predicates, but the available prepared installation cannot exercise the linked adaptive assertion on this host. The compiled assertion supplies no executed adaptive-fit witness.
- Full owner publication for a real runnable or paused split, and an observed NoGain adoption, still lack an executed Bootstrap witness. The real ANE fault suite verifies numerical reconstruction and preservation of the deadline and pending probe.
- The host window-tail and checkpoint witnesses remain applicable by reference. The new Bootstrap witness is for real shared-head checkpoint ownership. No new physical long-window reclamation outcome is asserted under S4b.

## Remaining slice owners

- T072–T075 remain with independent reviewers. No S4b acceptance is claimed.
- S5 public serving remains open under T084, including U01 quoted control tokens, U04 Inkling-2-Mini draft and state behavior, U05 images, and the public E01–E03 integration.
- S6 convergence and physical installed-model outcomes remain open under T090/T092. The installed-model oracle is a link result here. Physical workload evidence for long reply and window-tail reclamation, with the required hardware and installed models, belongs to S6.

## Installed-model witness prerequisite

The bounded installed-model pass found no eligible prepared model. All 20 deterministic suite results remain applicable. T067, T068 and T071 remain open. [Inventory, input identities and exact commands](installed-model-witnesses-011.md)

## Current D06 disposition

D06 transfers only execution of `reconstructed_history_cost=PASS` and `installed_ane_recovery=verified_split_adopted` to mandatory S6/T092; both remain OPEN until observed. All implementation, registrations, deterministic gates, both independent reviews and all other local predicates (including NoGain adoption) remain S4b-owned. G4/G5 cannot close without both actual witnesses. The historical OPEN list above is not rewritten as PASS. NoGain adoption remains local; see the focused regression and actual receipt `D06-nogain-execution.json`. T067/T068/T071 and T072–T075 remain unchecked pending evidence review. No S5 authorization.
