# Current acceptance qualification

This record is reconciled through F05. Historical sections retain their original stimuli and are supplemented by the explicit assertion mapping below. Where an earlier description differs, the correction mapping and current source are authoritative. All twelve execution witnesses are applicable to the current source; independent finding closure remains pending.

# S2 Test-Union Acceptance — Host Engine, Retained Cache, KV and Resource Authority

**Feature**: `004-upstream-173-battery-parity`  
**Slice**: S2 (T028–T035)  
**Execution evidence**: `evidence/S2/targeted-execution.md`, `evidence/S2/gate-results.json`, `evidence/S2/logs/`  
**Source manifests**: `evidence/S2/F03-F05/source-manifest-after.json`; per-gate execution identities in F03-F05/final-gate-evidence.json  
**Result**: PASS for the S2-owned host predicates listed below. Later-slice predicates remain OPEN with their actual owners.

## 1. Method and scope

This record maps the S2-owned positive, negative and boundary predicates to the assertions that execute them. It does not use test counts, binary names or historical pass evidence as proof of an assertion. Both conflict sides of `engine_disk_test.cpp` are retained, and no historical test registration was removed.

The following files carry the changed assertions or their required API migration:

- `runtime/engine/Cache.hpp`, `KvTier.hpp`, `Engine.hpp`, `Engine.cpp`
- `dev/tests/engine/TestEngine.hpp`, `TestExecutor.hpp`
- `dev/tests/engine/engine_commands_test.cpp`, `engine_disk_test.cpp`, `engine_cache_test.cpp`, `engine_writer_test.cpp`
- `dev/tests/engine/engine_memory_test.cpp`, `engine_memory_rules_test.cpp`, `kv_page_tier_host_test.cpp`

All twelve approved binaries executed with exit code 0. `engine` executed 506 tests, `memory-ledger` 88, `weight-residency` 7; the remaining binaries report their full-suite pass banners in the logs. No run was filtered to zero tests and no test was newly skipped.

## 2. Coverage-row disposition (S2-owned predicates only)

| Coverage row | S2 predicate closed | Positive / negative / boundary witness | Disposition |
|---|---|---|---|
| `FR-B04-01` | Retained base keeps Cache/StateCache, KV pool/tier/backing, SlotFiles/readers, WriteBehind intent and resource authority; no disposable model/weight residency added. | `engine-cache`, `cache-property`, `kv-page-cache`, `kv-page-tier-host`, `engine`, `memory-governor`, `memory-ledger`, `weight-residency` all pass; `KvPageTier` keeps one explicit production instantiation. | CLOSED for host retained-graph inventory. ModelResidency/RuntimeModel ownership remains S4b. |
| `FR-B07-01`, `FR-B07-02` | Request/Engine drain and retained-IO drain are independent; `Engine::idle()` is not retained-IO proof. | `disk/testEngineDrainCannotSeeRetainedIo`, `commands/testRequestDrainRefusesHeldRequestsAndAParkedTicket`, `commands/testRequestDrainRefusesAnUnansweredMaskWait`, `commands/testRequestDrainRefusesACompletionRecordUntilTheSweep`, `disk/testRequestDrainRefusesARunningOrCancelledRestore`, `kv-page-tier-host` retained-IO counts. | CLOSED for host witnesses. |
| `FR-B07-03` | Release refuses while the writer/authority or request side still owns work. | `engine-writer::run` modes 0–3 (`releaseWeights`/`flushRestorePoints` refused during writer interval), `writer-authority` lease checks. | CLOSED for host-authority predicates; native destroy path remains S3/S4b. |
| `FR-B07-04` | No sleep-based proof; no expensive destruction under lifecycle/admission locks in the exercised paths. | Deterministic tick/lease ordering in `engine-writer`, `writer-authority`, `domain-governor-scope`, `engine` tests; source review remains T036. | Host predicate preserved; source-level review is T036. |
| `FR-B08-01`, `FR-B08-02` | Move-only `ResourceDomainLease`; narrow backend authority interface; no mutex-only serialization. | `writer-authority` owner/worker/parked/owner and refusal assertions; `domain-governor-scope`. | CLOSED for host authority. |
| `FR-B08-03`, `FR-B08-04` | Independent witnesses: admission closed, request work drained, retained IO quiescent, callbacks/descendants retired. | `engine` drain/callback tests; `disk/testNotifierRetirementIsOwedByARetainedTransfer`, `disk/testNotifierRebindKeepsTheRecipientItsHolderOwes`; `writer-authority`. | Host witnesses closed. Metal/ANE descendant retirement is S4a/S4b. |
| `FR-B08-05`, `FR-B08-07` | One serial owner; completion parks authority; owner-only reclaim; wake alone does not free the worker slot. | `engine-writer::run` four failure modes and `noLease`, `writer-authority`, `domain-governor-scope`. | CLOSED for host authority. |
| `FR-B08-06`, `FR-B08-08` | Cold/warm token domains and stale candidate disposal. | Not exercised by S2; no production candidate path in this slice's closure. | OPEN — S4b (T065/T068). |
| `FR-B15-01`, `FR-B15-03`, `FR-B15-06` | Host retained-state reuse is actual, not structural; matching boundary and acquired source are reported. | `disk/testRepeatedDiskHitPromotesToMemory`, `disk/testFailedDiskRestoreKeepsShallowerState`, `disk/testKeptHeadsAreWrittenBehind`, `engine-cache/testResumePointAndWantedChainsAreCertainReuse`, `cache-property`. | Host retained reuse/refusal closed. End-to-end warm recovery is S4b. |
| `FR-B16-01`, `FR-B16-05`, `FR-B16-06` | Immutable retryable source survives a destination failure; cold fallback does not discard it; no partial destination publication. | `disk/testFailedDiskRestoreKeepsShallowerState`, `disk/testFailedChainRestoresFallThroughToAColdStart`, `disk/testCancelledRestoreAfterItsReadLandedPublishesNothing`, `disk/testFailedPendingOffloadFallsBackCold`. | CLOSED for host restore/offload paths. Qwen transactional publication is S4a. |
| `FR-B17-01` | Pending offload is not a reusable `CompositeStateLease` and is not published while writing. | `engine-cache/testTieredWriteReuseAndFailure` pending block: `!state`, `stateOffloadPending`, `resumeBoundary()==0`, `!lostState`. | CLOSED. |
| `FR-B17-02` | Pending entry remains owned for transfer, disk quota and retained-write accounting. | Same test: `entries==1`, `diskBytes==100`, `offloads==1`, write slot still held. | CLOSED. |
| `FR-B17-03` | Failed write discards the publication, preserves KV boundary, reports `lostState`, permits cold fallback and leaves the source path retryable. | `engine-cache/testTieredWriteReuseAndFailure` failure branch plus `disk/testFailedPendingOffloadFallsBackCold` (boundary 128, restored 0, `StateSource::None`, `lostState=true`, one terminal outcome). | CLOSED. |
| `FR-B17-04` | Publication occurs only through normal completion; a pending object is not handed out. | `disk/testDiskPublicationLifecycle`, `disk/testDiskPublicationFailure`, `disk/testFailedWriteUnderALookup`, strengthened pending test. | CLOSED. |
| `FR-B17-05` | Due time, ordering, accounting and clean-stop behavior. | F02 observes actual persistence.nextWakeup, unchanged accounting and retained IO under exclusion, due-tick issuance, and trace/write-order equality with reference. Original kept-head/replay-point/clean-stop tests retained. | Executed; independent finding closure pending. |
| `FR-B21-01`–`FR-B21-03` | Assertion-level union and changed-contract rationale. | Original section 3 plus F03-F05/assertion-reconciliation.md maps changed historical predicates, their replacements, registrations and actual gates. | Evidence reconciled; independent closure pending. |
| `FR-B21-06` | Stable source identities and actual exits, no unauthorized skips. | F03-F05/final-gate-evidence.json binds each successful execution to its historical execution manifest and current applicability. | PASS for execution. |
| `FR-E02-03` | Engine mask delivery forwards both words and forced tokens and does not defer a stale response. | `commands/testDeferredWriterMasksKeepTheirWaitAndBothVectors`, `commands/testDeferredWriterMaskCannotSatisfyASupersededWait`, `engine_commands_test` migrated mask calls, `engine_writer_test` 3-argument mask call, `TestExecutor::maskObserver`. | CLOSED for Engine/deferred delivery. `FR-E02-01`/`FR-E02-02` native admission remain S3. |
| `FR-E03-01` | Owning vectors and FIFO across multiple requests. | Original deferred test plus testDeferredWriterMasksReplayInArrivalOrder: both arrival orders, exact tuples after caller mutation, cancelled-first skip. | Executed; independent finding closure pending. |
| `FR-E03-02` | Both vectors reach the actual live wait. | Original model observer, consumed-wait test and F01 production-predicate sequence mismatch assertion. | Executed; independent finding closure pending. |
| `FR-E03-03` | No stale, cancelled, expired or superseded delivery; exactly one terminal. | Original five modes, F01 unequal identity, F05 cancelled-first and exact two terminal events; missing-request guard has explicit source disposition. | Independent closure pending; absent-entry branch not claimed executed. |
| `FR-U01-02` (memory-wall/SSD accounting predicates) | Memory-wall decode progress and SSD cache quota/accounting remain at the target boundaries. | `engine_requests_test.cpp::testReplyCheckpointsAreNotWrittenAtTheWall` (preserved), `engine_cache_test.cpp::testDiskQuotaKeepsTheOnlyCopyAQueuedRequestRestores` (preserved), `engine` 506/0, `engine-cache`. | CLOSED for these predicates. Quoted control-token evidence remains S5. |
| `FR-U02-02` (mask/forced-token subset) | Full mask data, including forced tokens, survives Engine delivery. | Deferred tests and migrated mask calls above. | Engine subset closed. Int8 cached-state recovery remains S4b/T071. |
| `FR-U03-02` (shared-head host subset) | Ordinary shared-head state keeps its host reuse/persistence semantics. | `testResumePointAndWantedChainsAreCertainReuse` (normal Host two-page observation preserved), `testKeptHeadsAreWrittenBehind`, `engine-cache`/`cache-property`. | Host subset closed. ANE/concurrency/public path remain S4b/S5. |
| `FR-U04-02` (checkpoint/reply host subset) | Disposable checkpoints retire and reply states retain opportunistic promotion/reuse. | `testAHeadsKeptCheckpointIsNotWrittenBehind`, `testReplyStateLeavesTheReplayPointWrittenBehind`, `engine-cache` checkpoint/reply tests, `cache-property`. | Host subset closed. Model-level Inkling evidence remains S4b/S5. |
| `FR-U07-01`, `FR-U07-02` (host subset) | Window-tail pins and ordinary reclamation follow upstream policy; no premature exhaustion. | `engine-cache` window-tail/eviction tests, `cache-property` windowed seeds, `kv-page-cache`, `engine` spill/window tests. | Host subset closed. Physical long-context validation remains S6. |

## 3. Assertion-level mapping for the changed stimuli

| Original side / historical predicate | Target contract | Replacement or added assertion | Test and registration | Execution witness |
|---|---|---|---|---|
| Deferred writer masks stored only `(requestId, words)` and replayed with two arguments. | Own both vectors; fence by live wait; preserve arrival order; one terminal outcome. | `DeferredMaskRecord` owns `maskWords` and `forcedTokens`; `maskWaitSequence` equality; deadline and mask-time checks before replay. Mode 0 requires one observed tuple with both original vectors after caller mutation. Modes 1/2 require `mask_timeout`/`deadline_exceeded`; modes 3/4 require Cancelled; all require one terminal. | `commands/testDeferredWriterMasksKeepTheirWaitAndBothVectors`; `commandsTests()` | `engine: 506 passed, 0 failed` |
| A duplicate mask response for the same wait. | A consumed wait must not be delivered twice. | Second deferred record is skipped after the first delivery clears `maskRequestedMilliseconds`; no second observer entry. | Mode 0 of the same test | Same binary run |
| A newer mask wait after an old one is consumed. | A queued response for an old wait cannot satisfy a newer wait. | Old wait is consumed through the ordinary path; the queued response stays undelivered while request reaches its next wait; the actual new response is the only second observer entry; exactly one completion. | `commands/testDeferredWriterMaskCannotSatisfyASupersededWait`; `commandsTests()` | Same binary run |
| Historical three-argument mask calls (`provideMask(203, mask)`). | Delivery carries words and forced tokens. | Calls migrated to `provideMask(203, mask, {})` and `provideMask(1, {}, {})`. | `commands/testRequestDrainRefusesAnUnansweredMaskWait`; `engine-writer::run` | `engine`, `engine-writer` |
| Historical event sink `started(uint64_t, uint32_t, uint32_t)` and `maskRequested(uint64_t, span)`. | Actual upstream sink takes `StartFound` and `ModelMaskRequest`. | Overrides migrated without changing bodies or namespace qualification. | `engine-writer::Events` | `engine writer: PASS` |
| Pending offload was only asserted as “not reusable”; failure lifetime was not observed at the Engine. | Pending ownership/quota, successful publication, failed publication with preserved KV boundary, `lostState`, cold fallback, one terminal. | Strengthened `testTieredWriteReuseAndFailure` pending block and failure lookup; new `testFailedPendingOffloadFallsBackCold` observes no start/read before failure, then `matchedPromptTokens==0`, `prefixTokens==128`, `StateSource::None`, `lostState=true`, one completion, no remaining entry. | `cache/testTieredWriteReuseAndFailure`, `disk/testFailedPendingOffloadFallsBackCold`; `cacheTests()`/`diskTests()` | `engine-cache`, `engine: 506 passed, 0 failed` |
| Failed disk restore reported only fallback tokens. | Source attribution must distinguish restored/discovered boundaries and acquired source. | First restore: 32/64, Memory, no loss. Retry: 64/64, Disk, no loss. | `disk/testFailedDiskRestoreKeepsShallowerState`; `diskTests()` | `engine: 506 passed, 0 failed` |
| Failed chain restores were asserted only as `starts == {0}`. | Cold fallback must not fabricate `lostState` for a destination-local failure. | `matchedPromptTokens==0`, `prefixTokens==64`, `StateSource::None`, `lostState==false`. | `disk/testFailedChainRestoresFallThroughToAColdStart`; `diskTests()` | Same binary run |
| Repeated disk hit promotion asserted counts. | First Disk attribution remains Disk; later Memory reuse remains Memory. | Existing `startsFound[0] == Disk`, later `Memory`, all 64/64 and no loss; preserved. | `disk/testRepeatedDiskHitPromotesToMemory` | Same binary run |
| Historical normal Host claim offered two pages. | Target refused-start rights differ, but ordinary Host keeps its historical page observation. | Added `offered({Host}, {pages=1}).second == 2` beside the state-count predicate. | `cache/testResumePointAndWantedChainsAreCertainReuse` | `engine-cache` |
| Kept heads were written behind under owner authority only. | Due WriteBehind work is deferred under writer authority without retiming/reordering; clean-stop flush refused; work runs at its original due time. | Controlled-writer block preserves the original two-iteration test and asserts unchanged waiting/durable/demotions, refused `flushRestorePoints`, no wakeup, then durable==2 after retirement. | `disk/testKeptHeadsAreWrittenBehind`; `diskTests()` | `engine: 506 passed, 0 failed` |
| Historical host-tier slot acquisition used the obsolete one-argument API. | Full/Slim slot quota uses `slotBytes(PageForm)` and `acquireSlot(PageForm, Draw)`. | Call migrated to `acquireSlot(kv::PageForm::Full, cached)`; no parameterless `slotBytes()` restored. | `kv-page-tier-host` retained-IO and round-trip tests | `kv page tier host tests passed` |
| Memory test translation units still used the four-argument Engine constructor. | Single production Engine constructor takes retained `WriteBehind`. | Added retained persistence objects and passed them; no production overload or stub added. | `engine_memory_test.cpp`, `engine_memory_rules_test.cpp` suites | `engine: 506 passed, 0 failed` |

## 4. Preserved historical registrations and predicates

The following historical positive/negative/boundary assertions remain present and execute in the full binaries:

- `engine_requests_test.cpp::testReplyCheckpointsAreNotWrittenAtTheWall` — memory-wall progress and checkpoint boundary.
- `engine_cache_test.cpp::testDiskQuotaKeepsTheOnlyCopyAQueuedRequestRestores` — SSD quota keeps the only copy a queued request restores.
- `engine_disk_test.cpp` both conflict sides: `testKeptHeadsAreWrittenBehind`, `testAHeadsKeptCheckpointIsNotWrittenBehind`, the upstream disk/offload tests appended from the second side, and their registrations.
- `testRepeatedDiskHitPromotesToMemory`, `testFailedDiskRestoreKeepsShallowerState`, `testFailedChainRestoresFallThroughToAColdStart`, `testDiskKvPrefixIsRestoredBeforeTheLaneRuns`, `testDiskPublicationLifecycle`, `testDiskPublicationFailure`, `testFailedWriteUnderALookup`, `testStateWithoutACacheSlotGoesToDisk`, `testStateAlreadyOnDiskIsDeduplicated`, `testFailedFinalStateKeepsTheDiskCheckpoint`, `testDiskCheckpointStaysUntilItsSuccessorIsPublished`, `testGrowthWaitsForTheStateWriteInFlight`, `testWaitingLaneAlwaysNamesAWakeup`.
- `testEngineDrainCannotSeeRetainedIo`, `testRequestDrainRefusesARunningOrCancelledRestore`, `testCancelledRestoreAfterItsReadLandedPublishesNothing`, `testNotifierRetirementIsOwedByARetainedTransfer`, `testNotifierRebindKeepsTheRecipientItsHolderOwes`.
- `engine-cache` lifecycle, promotion, checkpoint, reply-state, window-tail, quota and ordinary-reclaim tests; `cache-property` plain/windowed seeds.
- `memory-ledger` 88 tests, `weight-residency` 7 tests, `memory-governor`, `writer-authority`, `domain-governor-scope`, `memory-snapshot-publication`.
- `engine-writer::run(0..3)` and `noLease()`.

No historical registration was deleted. The only API-level replacements are the verified target contracts: `slotBytes(kv::PageForm)` (obsolete parameterless call removed), the retained-persistence Engine constructor, and the actual event-sink signatures.

## 5. Positive, negative and boundary stimuli

| Class | Stimuli |
|---|---|
| Positive | Initial and active-batch mask waits; deferred replay of both vectors; successful pending write publication; successful disk retry; repeated disk hit promotion; shared-head reuse; kept-head/replay-point WriteBehind; controlled-writer work after retirement; authority Owner → Worker → Parked → Owner. |
| Negative | Duplicate deferred response; cancelled request during writer interval; expired deferred mask; expired request deadline; superseded wait; pending offload not acquirable; failed write not published; destination-local restore failure not invalidating source; clean-stop flush refused under writer authority; no retained write issuance under writer authority; no wakeup escape. |
| Boundary | Mask timeout at `kMaskWaitMilliseconds`; request deadline exactly at `now`; original KV boundary 128 with zero restored boundary; 32/64 restored/discovered split; 64/64 disk retry; durable==0 before due time; exact due-time execution after retirement; window-tail pin/reclaim boundaries; Full/Slim slot forms; the full `memory-ledger` suite; four writer failure modes. |

## 6. Controlled writer fixture limitation

`test::ControlledWriterInterval` is a test-only `model::WeightMemory` whose `writerIntervalActive()` flag is set by the test. It does not allocate, submit, retire or observe any GPU/ANE work, and it does not change production admission. Its assertions prove only that the Engine's defensive deferral path does not deliver masks, issue retained writes, retime due work or allow clean-stop flushing while that flag is set. It is not evidence of real Metal execution, real concurrent writer ownership, lifecycle adoption or descendant retirement. Those remain S4a/S4b/S6 obligations.

## 7. Outcome and open predicates

S2-owned host predicates for the cache/KV union, ordinary eviction, quota, memory-wall accounting, retained IO, deferred-mask ownership/replay, pending offload, source attribution, WriteBehind deferral and host authority are covered by the assertions above and the twelve passing gates.

The following remain OPEN with their actual owners and are not claimed by this record:

- Native admission B06 and E02-01/E02-02 — S3 (T041/T044/T046).
- Transactional Qwen publication and Metal/ANE retirement/writer handoff — S4a (T052–T057).
- ModelResidency, RuntimeResources, recovery calibration, adoption and lifecycle — S4b (T062–T071).
- Python lifecycle freshness, public mask/telemetry path and Swift — S5 (T077–T084).
- Physical Apple Silicon validation, full test union and Convergence — S6/G4/G5.
- S2 independent source review, slice review, findings correction and close HOLD — T036–T039, reviewer-owned.

---

# S2 — Assertion-level reconciliation supplement

This supplements the original §3/§4 mapping. It records the changed
historical predicates inspected against both original source versions,
not merely a test-name inventory.

All test names below remain registered in their original full binary.

| Original side / test | Original predicate or stimulus | Current replacement and rationale | Gate |
|---|---|---|---|
| Battery / testTieredWriteReuseAndFailure | Pending write cannot yield a lease; KV 128; no lost state while pending | Same, plus resumeBoundary=0, one entry, 100 disk bytes, one offload and held write slot | engine-cache |
| Upstream / testTieredWriteReuseAndFailure | In-flight disk copy obtainable | Refusal until completion is mandatory under Battery; completed write still yields nonresident disk lease; failed write preserves KV and reports lost state | engine-cache |
| Upstream / testDiskPublicationLifecycle | In-flight lease with resume boundary 128, nonresident, no loss | Owed transfer, no lease, KV 128, no loss; landed lookup separately requires resume 128, disk lease and no loss; completion consumed once | engine-cache |
| Upstream / testFailedWriteUnderALookup | In-flight lease pinned after failed publication: entries=1, pinned=1, diskBytes=0, offloadFailures=1 | Pending lease refused; failed publication leaves entries=0, diskBytes=0, offloadFailures=1, lostState; separate successfully landed lease is discarded and held condemned with entries=1, pinned=1, invalidations=1, diskBytes=100, no reusable lease; replacement publication survives reader retirement with pinned=0 and correct RAM/disk quota | engine-cache |
| Battery / testAFullTemporaryQuotaStillDemotesByReplacingItsOldestCopy | usedBytes + slotBytes() exceeds limit, two disk blocks, no resident state | Same predicate with slotBytes(PageForm::Full), as required by target page-form accounting | engine-cache |
| Upstream / testCacheLookupAndOneTokenReplay | 32-token prompt has KV=0 and resume=0 | Preserved, extended to 31/32/33 tokens: 0/0, 0/0, 32/32 | engine-cache |
| Battery / testResumePointAndWantedChainsAreCertainReuse | InService gets 3 state buffers; Start gets 2 | Target Start and Host-for-refused-start rights offer 3, like InService. Ordinary Host still offers 1 state buffer and 2 pages; Growth still offers 1 and 2. Post-wanted-chain-removal Growth=1 retained. No change to ordinary Host/Growth rights | engine-cache |
| Battery / testALaneSuspendedBetweenPassesAbandonsItsCommand | Superseding arrival and resumed lanes rerun; pass index zero; five further passes; all five complete | Upstream arrival runs alone in pass zero; separate rerun of resumed lanes starts at zero; five further passes, suspension/cancellation counts and all five successful completions retained | engine |
| Battery / testDecodePreemptionReplaysCommittedHistoryWithoutRepeatingOutput | Prompt length 24, progress {0,24}, exact replay history, usage {24,4} | Prompt derived from pageTokens-targetVerifyRows; progress {0,prompt}, history prompt+generated token, usage {prompt,4}; four output tokens each, exact replay, three starts, no masks/hits, three cold misses and no leaked ownership retained | engine |
| Battery / testPreemptedDecodeRestoresItsResidentCompositeState | History 89, restored 64, replay 25, one suspension/resumption | Target 16-row verification runway produces history 81 and replay 17; restored 64, exact suffix and one suspension/resumption retained | engine |
| Battery / testPreemptedDecodeReplayBoundaryIgnoresTheGenerationPrompt | History/replayEnd 89, two boundaries beginning at 64, restored 32 | History/replayEnd 81 under target verify runway; restored 32, two boundaries, first 64, completions retained | engine |
| Battery / testRestoredHistoryCheckpointStaysDisposable | Two resumptions, restored 32+64, history 89, two completions, one checkpoint entry | History 81 under target verify runway; every other predicate retained, including disposable checkpoint classification | engine |
| Upstream / testReplayPointAdmittedInMarginBand | snapshot().hostHeadroomBytes below margin; one publication, no failure, given==stateBytes | Explicit publishSnapshot() observes current governor state; all other predicates retained | engine |
| Upstream / testInvalidConfigIsRefused | Invalid Engine config rejected by four-argument constructor | Same rejection/error with retained-persistence constructor; no compatibility overload | engine |
| Battery / testALoneStartTakesMemorysBound | Resident bounded request, output limit and usage 56 | Target verify runway gives 48; resident/spill/bounded/length counters, bounded ID and completion predicates unchanged | engine |
| Battery / testAResumeKeepsMemorysBound | Start and resumed request retain output limit 56 and usage 56 | Target bound 48 at both start and resume; one resumption, two completions, no failures, bounded ID retained | engine |
| Battery / testRequestsHoldTheirBlocks | Held copy counts 2/0/1 plus reclaim ordering | Page-form byte accounting: 200/0/100 for 100-byte fake slots; hold/refusal/redundant and eviction predicates retained | kv-page-cache |
| Battery / testWritersAndTheContentOfABlock | Held copies 1 then 2; redundant candidate and rewrite=1 | Held bytes 100 then 200; same redundant candidate, rewrite and KV-copy predicates | kv-page-cache |
| Battery / old Engine and sink API callers | Retained request/drain and writer stimuli | Three-argument provideMask, StartFound/ModelMaskRequest sink and external WriteBehind constructor; original stimuli and terminal checks retained | engine / engine-writer |
| Upstream / memory-wall and only-copy quota witnesses | Reply checkpoint not written at wall; queued request's sole copy not removed | Original testReplyCheckpointsAreNotWrittenAtTheWall and testDiskQuotaKeepsTheOnlyCopyAQueuedRequestRestores retained without replacing their stimuli | engine / engine-cache |

## Correction predicates

| Finding | Actual production or test assertion | Registration |
|---|---|---|
| F01 | deferredMaskReplayEligible accepts equal live sequence; refuses unequal sequence with all other inputs identical; refuses consumed wait. Actual Engine replay calls this same predicate. Existing end-to-end old/new wait observations remain. | commandsTests: testDeferredWriterMaskCannotSatisfyASupersededWait |
| F02 | persistence.nextWakeup() observes actual deadline; no work before due; unchanged observations and retained IO during exclusion; clean-stop flush refused; work starts at original due tick; full progression trace and page/write-class sequence equal reference; durable=2, waiting/unneeded/refused=0 | diskTests: testKeptHeadsAreWrittenBehind |
| F05 | Two independent initial mask waits exist; ascending and descending response arrival orders both delivered exactly in observed order; caller vector mutation cannot change either queued response; cancelling first queued request skips only that response; no delivery under writer interval; exactly one cancelled terminal per request and no duplicate delivery | commandsTests: testDeferredWriterMasksReplayInArrivalOrder |

All correction witnesses use existing host fixtures. They do not
establish real GPU/ANE writer ownership.

The missing-request branch has a separate explicit source-level
disposition in removed-request-disposition.md.

Unchanged historical predicates retain their original source witnesses
and full-gate execution. Cross-slice obligations retain their original
owners. No end-to-end public-serving or lifecycle closure is claimed.


Final gate ledger: `F03-F05/final-gate-evidence.json`.

## Final disposition

S2 accepted. All five findings CLOSED through the actual independent ACCEPT in `slice-close-hold.md`. Historical dispositions and execution identities are retained above.

Operator procedural disposition: `operator-review-disposition.md`.

Recorded: 2026-11-26T16:23:00.418456+00:00
