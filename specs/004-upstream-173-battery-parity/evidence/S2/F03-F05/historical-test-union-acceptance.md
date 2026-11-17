# S2 Test-Union Acceptance — Host Engine, Retained Cache, KV and Resource Authority

**Feature**: `004-upstream-173-battery-parity`  
**Slice**: S2 (T028–T035)  
**Execution evidence**: `evidence/S2/targeted-execution.md`, `evidence/S2/gate-results.json`, `evidence/S2/logs/`  
**Source manifests**: `evidence/S2/source-manifest-before.json`, `evidence/S2/source-manifest-after.json`  
**Result**: PASS for the S2-owned host predicates listed below. Later-slice predicates remain OPEN with their actual owners.

## 1. Method and scope

This record maps the S2-owned positive, negative and boundary predicates to the assertions that execute them. It does not use test counts, binary names or historical pass evidence as proof of an assertion. Both conflict sides of `engine_disk_test.cpp` are retained, and no historical test registration was removed.

The following files carry the changed assertions or their required API migration:

- `runtime/engine/Cache.hpp`, `KvTier.hpp`, `Engine.hpp`, `Engine.cpp`
- `dev/tests/engine/TestEngine.hpp`, `TestExecutor.hpp`
- `dev/tests/engine/engine_commands_test.cpp`, `engine_disk_test.cpp`, `engine_cache_test.cpp`, `engine_writer_test.cpp`
- `dev/tests/engine/engine_memory_test.cpp`, `engine_memory_rules_test.cpp`, `kv_page_tier_host_test.cpp`

All twelve approved binaries executed with exit code 0. `engine` executed 505 tests, `memory-ledger` 88, `weight-residency` 7; the remaining binaries report their full-suite pass banners in the logs. No run was filtered to zero tests and no test was newly skipped.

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
| `FR-B17-05` | Due times, order, budget, counters, clean-stop flush and deferral under writer authority are preserved. | `disk/testKeptHeadsAreWrittenBehind` original loop plus controlled-writer block; `disk/testReplayPointsAreWrittenBehind`, `disk/testFinishedConversationsLeaveAtOnce`, `engine-writer`. | CLOSED for host WriteBehind predicates. |
| `FR-B21-01`–`FR-B21-03` | Assertion-level union, surviving predicates, changed-contract rationale and replacement assertions. | This record plus the preserved-test inventory in §4; `engine` 505/0 and every gate log. | CLOSED for S2 scope; reviews remain T036–T039. |
| `FR-B21-06` | Stable source manifest, actual exit codes, no pipeline masking, no filtered zero-test run. | `source-manifest-before.json == source-manifest-after.json`; 24 gate log files; all 12 compile/run exits 0. | CLOSED. |
| `FR-E02-03` | Engine mask delivery forwards both words and forced tokens and does not defer a stale response. | `commands/testDeferredWriterMasksKeepTheirWaitAndBothVectors`, `commands/testDeferredWriterMaskCannotSatisfyASupersededWait`, `engine_commands_test` migrated mask calls, `engine_writer_test` 3-argument mask call, `TestExecutor::maskObserver`. | CLOSED for Engine/deferred delivery. `FR-E02-01`/`FR-E02-02` native admission remain S3. |
| `FR-E03-01` | Deferred record owns both vectors and preserves writer-interval arrival order. | Mode 0 of the deferred test observes exact words and forced tokens after mutation of the caller's vectors. | CLOSED. |
| `FR-E03-02` | Replay passes both vectors to the model and consumes the actual wait. | Modes 0 and 4 plus observer equality; superseded-wait test. | CLOSED. |
| `FR-E03-03` | Cancelled, expired, consumed, removed or superseded waits receive no delivery and exactly one terminal outcome. | Modes 1–4, cancelled modes 3/4, superseded-wait test, one-terminal predicates. | CLOSED. |
| `FR-U01-02` (memory-wall/SSD accounting predicates) | Memory-wall decode progress and SSD cache quota/accounting remain at the target boundaries. | `engine_requests_test.cpp::testReplyCheckpointsAreNotWrittenAtTheWall` (preserved), `engine_cache_test.cpp::testDiskQuotaKeepsTheOnlyCopyAQueuedRequestRestores` (preserved), `engine` 505/0, `engine-cache`. | CLOSED for these predicates. Quoted control-token evidence remains S5. |
| `FR-U02-02` (mask/forced-token subset) | Full mask data, including forced tokens, survives Engine delivery. | Deferred tests and migrated mask calls above. | Engine subset closed. Int8 cached-state recovery remains S4b/T071. |
| `FR-U03-02` (shared-head host subset) | Ordinary shared-head state keeps its host reuse/persistence semantics. | `testResumePointAndWantedChainsAreCertainReuse` (normal Host two-page observation preserved), `testKeptHeadsAreWrittenBehind`, `engine-cache`/`cache-property`. | Host subset closed. ANE/concurrency/public path remain S4b/S5. |
| `FR-U04-02` (checkpoint/reply host subset) | Disposable checkpoints retire and reply states retain opportunistic promotion/reuse. | `testAHeadsKeptCheckpointIsNotWrittenBehind`, `testReplyStateLeavesTheReplayPointWrittenBehind`, `engine-cache` checkpoint/reply tests, `cache-property`. | Host subset closed. Model-level Inkling evidence remains S4b/S5. |
| `FR-U07-01`, `FR-U07-02` (host subset) | Window-tail pins and ordinary reclamation follow upstream policy; no premature exhaustion. | `engine-cache` window-tail/eviction tests, `cache-property` windowed seeds, `kv-page-cache`, `engine` spill/window tests. | Host subset closed. Physical long-context validation remains S6. |

## 3. Assertion-level mapping for the changed stimuli

| Original side / historical predicate | Target contract | Replacement or added assertion | Test and registration | Execution witness |
|---|---|---|---|---|
| Deferred writer masks stored only `(requestId, words)` and replayed with two arguments. | Own both vectors; fence by live wait; preserve arrival order; one terminal outcome. | `DeferredMaskRecord` owns `maskWords` and `forcedTokens`; `maskWaitSequence` equality; deadline and mask-time checks before replay. Mode 0 requires one observed tuple with both original vectors after caller mutation. Modes 1/2 require `mask_timeout`/`deadline_exceeded`; modes 3/4 require Cancelled; all require one terminal. | `commands/testDeferredWriterMasksKeepTheirWaitAndBothVectors`; `commandsTests()` | `engine: 505 passed, 0 failed` |
| A duplicate mask response for the same wait. | A consumed wait must not be delivered twice. | Second deferred record is skipped after the first delivery clears `maskRequestedMilliseconds`; no second observer entry. | Mode 0 of the same test | Same binary run |
| A newer mask wait after an old one is consumed. | A queued response for an old wait cannot satisfy a newer wait. | Old wait is consumed through the ordinary path; the queued response stays undelivered while request reaches its next wait; the actual new response is the only second observer entry; exactly one completion. | `commands/testDeferredWriterMaskCannotSatisfyASupersededWait`; `commandsTests()` | Same binary run |
| Historical three-argument mask calls (`provideMask(203, mask)`). | Delivery carries words and forced tokens. | Calls migrated to `provideMask(203, mask, {})` and `provideMask(1, {}, {})`. | `commands/testRequestDrainRefusesAnUnansweredMaskWait`; `engine-writer::run` | `engine`, `engine-writer` |
| Historical event sink `started(uint64_t, uint32_t, uint32_t)` and `maskRequested(uint64_t, span)`. | Actual upstream sink takes `StartFound` and `ModelMaskRequest`. | Overrides migrated without changing bodies or namespace qualification. | `engine-writer::Events` | `engine writer: PASS` |
| Pending offload was only asserted as “not reusable”; failure lifetime was not observed at the Engine. | Pending ownership/quota, successful publication, failed publication with preserved KV boundary, `lostState`, cold fallback, one terminal. | Strengthened `testTieredWriteReuseAndFailure` pending block and failure lookup; new `testFailedPendingOffloadFallsBackCold` observes no start/read before failure, then `matchedPromptTokens==0`, `prefixTokens==128`, `StateSource::None`, `lostState=true`, one completion, no remaining entry. | `cache/testTieredWriteReuseAndFailure`, `disk/testFailedPendingOffloadFallsBackCold`; `cacheTests()`/`diskTests()` | `engine-cache`, `engine: 505 passed, 0 failed` |
| Failed disk restore reported only fallback tokens. | Source attribution must distinguish restored/discovered boundaries and acquired source. | First restore: 32/64, Memory, no loss. Retry: 64/64, Disk, no loss. | `disk/testFailedDiskRestoreKeepsShallowerState`; `diskTests()` | `engine: 505 passed, 0 failed` |
| Failed chain restores were asserted only as `starts == {0}`. | Cold fallback must not fabricate `lostState` for a destination-local failure. | `matchedPromptTokens==0`, `prefixTokens==64`, `StateSource::None`, `lostState==false`. | `disk/testFailedChainRestoresFallThroughToAColdStart`; `diskTests()` | Same binary run |
| Repeated disk hit promotion asserted counts. | First Disk attribution remains Disk; later Memory reuse remains Memory. | Existing `startsFound[0] == Disk`, later `Memory`, all 64/64 and no loss; preserved. | `disk/testRepeatedDiskHitPromotesToMemory` | Same binary run |
| Historical normal Host claim offered two pages. | Target refused-start rights differ, but ordinary Host keeps its historical page observation. | Added `offered({Host}, {pages=1}).second == 2` beside the state-count predicate. | `cache/testResumePointAndWantedChainsAreCertainReuse` | `engine-cache` |
| Kept heads were written behind under owner authority only. | Due WriteBehind work is deferred under writer authority without retiming/reordering; clean-stop flush refused; work runs at its original due time. | Controlled-writer block preserves the original two-iteration test and asserts unchanged waiting/durable/demotions, refused `flushRestorePoints`, no wakeup, then durable==2 after retirement. | `disk/testKeptHeadsAreWrittenBehind`; `diskTests()` | `engine: 505 passed, 0 failed` |
| Historical host-tier slot acquisition used the obsolete one-argument API. | Full/Slim slot quota uses `slotBytes(PageForm)` and `acquireSlot(PageForm, Draw)`. | Call migrated to `acquireSlot(kv::PageForm::Full, cached)`; no parameterless `slotBytes()` restored. | `kv-page-tier-host` retained-IO and round-trip tests | `kv page tier host tests passed` |
| Memory test translation units still used the four-argument Engine constructor. | Single production Engine constructor takes retained `WriteBehind`. | Added retained persistence objects and passed them; no production overload or stub added. | `engine_memory_test.cpp`, `engine_memory_rules_test.cpp` suites | `engine: 505 passed, 0 failed` |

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
