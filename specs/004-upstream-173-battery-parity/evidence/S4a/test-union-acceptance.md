# S4a assertion reconciliation

The comparator is `registration-baseline/`, as authorized by T051. The ten
translation units listed in `registration-owners.json` keep their baseline
registrations. The test sources for handoff, ANE program faults, weight-image
writer, writer authority, state codec, model execution plans and SlotFile are
byte-identical to that baseline. The SlotFile baseline already includes the
prototype's payload-sized acquisition migration. ANE FFN changes add a fixture
and keep every existing line. For the Metal and Qwen files, the changed
historical stimuli are listed below; the original assertions and registrations
are retained.

| Coverage | Registered fixture and stimulus | Reconciled assertions |
|---|---|---|
| B07, B08 | `metal-backend`: `terminalCommandRecovers` and its failed and next-command variants. The real Metal handler is intercepted after the GPU reaches terminal status. | Concurrent watchdog checks publish one result and one notification; consuming that result releases ticket accounting and the next sequence keeps its own deadline. While the real driver handler remains parked, both driver-owned seats stay owed independently of the notification. Returning the delayed handler retires its own debt without a second notification. |
| B07, B08 | `metal-backend`: `unbuiltSecondPartLeavesTheFirstAlone`. A commit replacement appends a shared-event wait to the actual first-part buffer, leaving the public first-part `Command` event-free. `rest()` samples retirement and signals the gate. | One committed leading buffer and handler are owed when the final notification count is still zero. Both original reasons for refusing the second part leave the first result intact, deliver no notification and permit a healthy subsequent command. |
| B07, B08 | `metal-backend`: `encodingFailureAfterACommit`. Keep the encoder/command-buffer refusal injections; park accepted leading work both on a real GPU event and separately in the actual held queue behind a parked host step. | Early buffer refusals leave neither an in-flight command nor driver debt. After leading acceptance, the unhealthy backend still owes the leading driver and host operation, with zero timing debt for the report that cannot run. After actual completion, both retire without inventing a report or notification. Preserve the original command health, reason and buffer value checks. |
| B07, B08 | `metal-backend`: `resourceDomainAuthority` calls `runnerTailBlocksAuthority`. A held host step delays actual commit of the final GPU buffer; a commit replacement calls the original and parks the runner afterward. | A held buffer still owes GPU and driver seats. After work and the actual GPU handlers return, the sole runner seat blocks the real `backend.callbacksRetired()` witness. The three other witnesses remain independent. Actual runner retirement permits quiescence; original stale-proof, foreign-proof, former-owner and foreign-worker refusals and Owner → Worker → Parked → Owner transfer remain registered. The submission assertions still require exactly one new command in each interval, relative to the pre-transfer count that now also includes the runner probe. |
| B07, B08 | `metal-backend`: baseline callback receipt fixtures park the user notification, then and timing closures, and exercise abandonment and skipped or failed work. | Preserve category-specific assertions and observe retirement after each real closure returns. The aggregate adds an independent witness against false zero during transfers. Held entries own their receipts; proven discard releases only that entry; a commit attempt and watchdog completion cannot prove a discard. |
| B07, B08, U03 | `handoff` behavior, deadline and outstanding checks; `ane-ffn` kernels/split/faults/program; `ane-program-faults` construction/evaluation. | The target optional `Ran` still represents outcome/timing. A real accepted ANE program evaluation survives injected ready-notification refusal; its actual result is forwarded to retire one debt and duplicate reporting does not retire another. Existing split shapes, event ordering, GPU-only fallback, deadline and service queue checks remain. Posted service work retires after releasing its captures, including delayed program destruction. |
| B08, B11 | `weight-images-writer` and `writer-authority`, with the original production writer and external writer callback. | Preserve planned fill bytes, content, admission and refusal, cancellation, failure and reuse; no worker/owner overlap or restore while writer authority is held. Candidate cancellation, ordered stale reaping, and lifecycle publication remain S4b-owned (T065–T066). |
| B15, B16, U02 | `qwen-state-storage`: `testDiskRestore`, `testExactCachedStatesRestoreEveryByte`, direct disk snapshot, persist and reservation fixtures; `state-codec-metal`. | The payload is the serialized cached cell and window. Compressed state is compared against StateCodecReference, and the exact FP32 and BF16 tests compare arbitrary bit patterns. Preserve auxiliary/convolution bytes, skipped draft's original window for promotion, repeated finish, cancellation of completed IO, and successful snapshot. Completed IO may change the cached span; bytes beyond it, active state and published lengths remain untouched. Logical refusal checks target tokens, staged-image boundary and actual draft capacity before an IO or metadata change; a refused ticket is ready, unsuccessful, cancellable and has no snapshot. A thrown structural application error propagates and leaves prior lengths and no promotion. The original disk source still restores. |
| B15, B16 | `qwen-state-storage`: the six historical marker fixtures listed in the implementation prompt. The original small GDN geometry explicitly sets `cachedCodes=false` so arbitrary marker bits have the original representation. | The byte markers, matching KV prefix, exact restored boundary, pending/offload refusal and retry predicates remain. The Engine corruption stimulus now corrupts the digest-covered byte in `next(failedSlot).stateBase`, the cached landing, rather than an unrelated active buffer. |
| B15, B16 | `testQwenDiskRestoreTransactionThroughEngine`: actual Engine admission and SlotFile IO with a deterministic `RuntimeModel` adapter. | Digest and destination-local logical refusals are separate stimuli. Both fall back without a warm Started event or successful-restore callback; the original immutable disk source stays reusable. Later warm admission reports the exact prefix boundary and submits only the suffix. The adapter uses the same predicate as production; it does not execute a full model. |
| B15, B16 | `slot-file`: payload-sized acquisition, quota/refusal, truncated-slot and descriptor, punch and shared-budget cases. | Preserve positive payload/descriptor and negative insufficient-backing behavior. Persist hashes cached spans, and offload hashes the result of `stage(staged)`; delayed or unsuccessful writes cannot publish reusable state under the accepted S2 Cache/WriteBehind rules. |
| B21, U06 | `model-execution-plans`: unchanged `checkDraftGateScratch` for Qwen3.8, Qwen3.6 MoE, Qwen3.5-122B MoE and Qwen4Exp. | Preserve Apple GPU families 9/10/11, cores 8/10/12/14/16/18/20/30/32/40/60/80, every runtime width and active lane count. The retained arena must cover the original GateUp plan including one lane × 16 draft rows. This geometry check is distinct from actual narrow-M5 startup, which remains with S4b. |
| E02, E03, U08 | Accepted prior slice witnesses in [S2](../S2/test-union-acceptance.md) and [S3](../S3/test-union-acceptance.md). | S4a does not alter the native forwarded/deferred mask payload or S2 request lifetime, cancellation and replay of forced tokens. Public telemetry/serving remains S5-owned; cross-slice and physical outcomes remain S6-owned. |

## Production caller mapping

- `Runtime::beginRestore` binds the requested boundary, `entry.restoredTokens`
  and `kDraftCacheStride` into the shared Qwen predicate.
  `QwenStateStorage::beginRestore` validates effective lengths, including
  normalized skipped-draft lengths, before either resident restore or read.
  `Runtime::finishRestore` applies validated state to the request.
- `FileRestore::finish` verifies SHA-256 over copied cached-span descriptors
  before decode and length publication. Its terminal mutex orders cancellation
  and publication. A logical refusal is a failed ticket; structural and backend
  exceptions remain errors. `Engine::pollRestores` handles false as a
  destination-local refusal, excludes that block on retry and releases the lane
  before lookup. The cache's immutable source is not invalidated.
- `Runtime::descendants` reads `backend.callbackRetirement()`, ANE `agentJobs()`
  and `ane::serviceQueueWork()`. Engine and domain authority retain the existing
  witness interfaces. Physical release/recovery and full startup are out of this
  assertion union.

## Baseline assertion anchors

- Writer retention: `weight_images_writer_test.cpp:53–116` drives the actual
  external image writer. It verifies admission before launch, notifier outside
  the writer claim scope, restore/release refusal while the writer is active,
  join before finish, prepare refusal under budget pressure, cancellation when
  copying the notifier fails, a typed body allocation failure, and successful
  image restore on retry. `writer_authority_test.cpp:25–112` separately
  observes foreign-owner and foreign-token refusal, capture lifetime through
  join, single reclaim, writer failure retention and unstarted-writer recovery.
- SlotFile preservation: `testTruncatedCompletedSlotIsRejected`,
  `testShortPayloadEndsTheFile`, `testSlotsCountTheirPayloads`,
  `testAFailedPunchLeavesItsBlocksCounted`,
  `testAFailedPunchOfAHoleLeavesItsBlocksCounted` and
  `testCommitmentsDrawWithinTheActiveLimit` remain in the original `main`.
  The same entry point checks cross-span byte roundtrip, a shared quota
  refusing a fractional additional slot, unreadable unwritten slots, cancelled
  reads leaving destination bytes unchanged and cancelled writes retrying.
- Qwen integrity and retry: only the deliberate on-file `pwrite` in
  `testCorruptQwenDiskPayloadFallsBackCold` proves a bad source payload.
  Corrupting a destination landing or refusing an incompatible destination
  gives no such proof. The Engine fixture verifies the original source pointer
  remains discoverable, the failed lane ends before retry, and the later full
  restore of that source executes no preserved-prefix prefill rows.
- U06: `model_execution_plan_test.cpp:193–216` is the unchanged scratch
  assertion and `:769–772` are its four original calls. The GateUp plan uses
  `lanes * model::kDraftRows`, including the original one-lane 16-row pair.

## External-review corrections

| Finding | Original predicate and replacement | Registered witness |
|---|---|---|
| S4a-F01 | After the unique logical completion election, failure to construct timing or result data must still publish a terminal error. `CommandTicket::State::finishCommand` calls `finishCommandResult` once and, on exception, abandons remaining timing obligations and publishes a preallocated failure. Best-effort health diagnostics cannot prevent publication. The older throwing-`timed` callback assertion still requires a successful GPU result and an unhealthy backend. | `metal_backend_test.mm::completionProcessingFailure` uses a one-shot `GPUEndTime` `std::bad_alloc` after actual GPU completion. Both driver and watchdog paths consume the fault, publish the same failure, notify once, and refuse subsequent work. The watchdog leaves the actual driver debt owed until the late handler returns. `throwingHostStepFailsItsCommand` remains registered unchanged. |
| S4a-F02 | The historical Battery `ane_ffn_test.mm::refusals()` explicitly tried adding layer 0 twice and required rejection. The target replacement adds layer 0 again **before joining** the first step, requires the pending-step diagnostic, and checks that no dispatch was encoded by the refusal. After `join`, the target may legitimately repeat the layer to encode its next pipelined step, so rejecting every repeated layer would break the upstream contract. | `ane_ffn_test.mm::refusals` and the existing `pipelined` fixtures run in `ane-ffn split`. The latter retain legal two-step MLX/GGUF execution and result checks. |

Execution disposition is recorded in [targeted-execution.md](targeted-execution.md).
Independent source and slice review are separate reviewer-owned steps.

## Final independent disposition

ACCEPT. S4a-F01 and S4a-F02 CLOSED. All 24 applicable execution witnesses remain valid. See source-review.md, slice-review.md and slice-close-hold.md. Actual narrow-M5 startup and physical recovery retain their later owners T071 and T092.
