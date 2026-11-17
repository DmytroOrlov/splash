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
