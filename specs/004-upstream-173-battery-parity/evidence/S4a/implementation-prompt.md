# S4A-IMPLEMENT-006 — Metal/ANE retirement, writer authority and transactional Qwen state

Implement the entire authorized S4a slice of `004-upstream-173-battery-parity`, T052–T057.

T051 has been authorized by the external reviewer. S2 and S3 are accepted. T058–T061 remain reviewer-owned.

## 1. Mandatory boundary and prerequisite handling

Read the complete supplied instructions BEFORE executing any command.

ALL Git operations, including read-only and indirect operations, are forbidden to the agent.

The operator already executed the actual mandatory Spec Kit prerequisite. Consume `evidence/S4a/operator-prerequisites.json`, verify its successful result and checklist applicability.

Do not execute the prerequisite shell script again. Do not execute the generic Implement template's `git rev-parse --git-dir` or any repository-discovery command. The operator's recorded repository identity substitutes for that discovery.

Complete the mandatory extension-hook and checklist checks without violating the Git boundary. Report any incompatible hook as a concrete HOLD.

No worktrees, subagents, configuration changes, ignore-file edits or S4b implementation.

Only the exact Git-free Make commands recorded in `evidence/S4a/gate-commands.json` are authorized. Do not invoke generic Make targets, preflight, Git-dependent checks or a full project build.

The external reviewer inspected the actual production sources, historical tests, original build recipes and all ten successful link witnesses. The evidence is verified. Do not restart primary investigation.

After the mandatory checks, the first substantive action is the exact edit below.

## 2. First executable edit

The operator stored the actual successful final link prototype under `evidence/S4a/prototype/`.

Apply its six files verbatim. Verify every original and replacement identity before writing anything.

```sh
python3 -I - <<'PY'
from pathlib import Path
import hashlib
import json

e = Path("specs/004-upstream-173-battery-parity/evidence/S4a")
inputs = json.loads((e / "source-inputs.json").read_bytes())

def sha(data):
    return hashlib.sha256(data).hexdigest()

baseline = inputs["source_manifest"]
prototype = inputs["prototype_manifest"]
paths = inputs["firstEditPaths"]

assert len(paths) == 6
assert set(paths) <= set(inputs["scope"])

for p, h in baseline.items():
    assert sha(Path(p).read_bytes()) == h, p

replacements = {}

for name in paths:
    data = (e / "prototype" / name).read_bytes()
    assert sha(data) == prototype[name], name
    assert b"<<<<<<< HEAD\n" not in data, name
    replacements[name] = data

for name, data in replacements.items():
    Path(name).write_bytes(data)

for p, h in prototype.items():
    assert sha(Path(p).read_bytes()) == h, p

print("PASS: exact verified six-path prototype applied")
PY
```

The prototype establishes complete compile/link feasibility, not final functional acceptance.

Its Qwen test adapter already implements the new `prefillRowClasses()` API with `{1}`: one class is the truthful description of that deterministic fixture's single prefill path.

Do not undo that migration.

## 3. T052 — R-E4 backend retirement

Preserve the target Metal submission sequence and dispatch accounting:

```cpp
ticketState->sequence = asyncState->beginSubmission();
```

and:

```cpp
asyncState->commitSubmission(
    ticketState->sequence, command, dispatchCount,
    completion, commitEncoded);
```

The prototype retains the Battery notification seat immediately before final handler registration, after `rest()` and second-part preparation have determined whether `ticketState->completion` still exists.

Do not move this arm earlier.

### 3.1 Actual source hazards

Verified in MetalBackend.mm:

- `CallbackSeat` near line 468 owns a counter obligation.
- `BackendAsyncState` near line 530 currently counts only notification, host work, then and timing closures.
- `HostSteps::commitAfter` near line 763 commits immediately or appends a held buffer.
- `HostSteps::stepReturned` near line 770 actually commits held buffers.
- `HostStepRunner::run` releases `workSeat` before `stepReturned`, spin release and watchdog progress.
- `CommandTicket::State::finish` sets completed before invoking the user notification.
- `commandAbandoned()` can invoke logical completion for terminal GPU work whose actual driver handler has not arrived.
- `finishCommand` does timing/report work before the existing completion-once check in `finish`.
- `encodeHostStep` and `joinHostStep` have direct handoff paths.
- `commitEncoded` has a direct `[buffer commit]` path.
- Event-signal leading buffers have an error-signal completion handler.
- A first part can be committed while the second part is being constructed.
- Failed second-part preparation clears `ticketState->completion`.
- Encoding failure can retain abandoned leading commands even though no final completion handler will run.

These are independent intervals. A notification seat is not a driver-handler receipt.

### 3.2 Receipt and counter design

Extend the existing `metal::CallbackRetirement` with separate counters for:

- handed-off/held GPU buffers;
- actual driver handlers;
- complete host runner operations.

Keep the four original fields and their meanings. Existing tests asserting `gpuCallbacks == 1`, `hostWork == 0`, etc., remain valid.

Add one aggregate owed-obligation counter to BackendAsyncState and its passive receipt. Include it in `retired()`.

Extend CallbackSeat so each arm acquires both its category counter and aggregate obligation. Arm the aggregate before exposing the category; release the category before releasing the aggregate.

Move construction and move assignment transfer both counter pointers. Release remains idempotent. Update every existing seat call site, including instrumentation profiling.

The aggregate counter prevents a false all-zero receipt caused by separately sampled category counters during an obligation transfer.

Do not infer retirement from `activeSequence`, ticket completion, `commandInFlight()` or backend health.

### 3.3 One tracked handoff mechanism

Introduce a backend-owned shared driver receipt containing:

```cpp
std::shared_ptr<BackendAsyncState> backend;
CallbackSeat bufferSeat;
CallbackSeat driverSeat;
std::function<void(id<MTLCommandBuffer>)> body;
```

Keep the backend owner alive longer than its seats.

For every buffer accepted for actual commit or held commit:

1. Arm the buffer and driver obligations.
2. Register a completion handler before handoff.
3. Retain the obligation through the immediate commit or held queue.
4. Release the buffer obligation only after actual driver completion is observed.
5. Execute the original handler body, if any.
6. Retire the driver obligation only at the handler tail, after body/captured work can no longer access the resource domain.

A watchdog call to logical completion must not release either driver-owned obligation.

Use a single tracked handler per handed-off buffer, folding the existing special handler body into it:

- Empty body for ordinary leading, beside, awake and first-part buffers.
- Original error-signal behavior for the EventStep signal buffer.
- Original `finishCommand` behavior for the final buffer.

This preserves the existing completion-handler interception tests: a test delaying the final handler must delay its actual logical-completion invocation, not an unrelated extra handler.

Retain the notification seat independently.

Every handoff path must use this mechanism: `encodeHostStep`, `joinHostStep`, `commitEncoded`, leading signal, first-part-ahead, final submission.

No direct untracked commit may remain in these paths.

### 3.4 Held versus dropped

The actual HostSteps held queue is the ownership boundary, not merely `leadingCommands`.

Retain the driver receipt in its held entry until actual commit or proven disposal.

Track whether a receipt is unaccepted, held, handed to Metal or terminal.

A C++ allocation failure before held insertion is a provably unaccepted buffer. Its obligations can retire. Do not leave a false leading-buffer witness for it.

A held buffer is still owed. A watchdog or abandoned encoding is not proof that it was dropped.

If a held entry is definitely discarded without commit, retire exactly that entry's obligations and clear its retained callback body.

Once Metal commit has been attempted, do not treat an ambiguous failure as proof of non-invocation.

Preserve original commit ordering and pipelined encoding.

The existing `leading.push_back` operations precede actual handoff. Keep their allocation before irreversible submission and roll back a new leading entry on a provably unaccepted handoff. Do not let the abandonment path mistake a merely constructed buffer for committed work.

### 3.5 Host runner tail

The host work closure returning does not end HostStepRunner's operation.

Keep `workSeat` and its original meaning. Introduce a separate runner obligation from queued acceptance until the complete runner iteration exits, including:

- step-return recording;
- held-buffer commits;
- release-counter update;
- watchdog progress;
- then callback;
- retirement of queue-local domain-borrowing state.

Retain the obligation in `HostStepRunner::Queued` with lifetime extending beyond the work and then seats.

Fix the existing fallible boundary where `encodeHostStep` commits/holds a buffer before `HostStepRunner::add` allocates a queue entry.

Prepare queue storage before irreversible handoff. A concrete implementation is a local preallocated `std::list<Queued>` entry, followed by a non-allocating splice into the runner queue once the handoff is accepted. Preserve runner mutex ordering and never expose an unaccepted step as executable.

If the handoff was definitely refused, release the unqueued step's work/timing/runner obligations. If already accepted, its runner must remain queued and drain.

No gap between a released work seat and outstanding runner tail.

### 3.6 Completion once and abandoned timing

Elect one logical `finishCommand` invocation before its timing/report work, not only at `finish()`'s terminal publication.

A late driver handler that follows watchdog recovery must still retire its own driver obligation, even when logical completion was already consumed.

Preserve exactly-once notification and the existing next-sequence watchdog behavior.

Move the notification closure out under the terminal lock rather than making a potentially throwing copy after publishing completed.

Retire the notification seat after invocation returns or after the code establishes that invocation is impossible.

For an encoding failure with no accepted final handler, explicitly retire the timing-report obligations that cannot run. Retain actual leading driver and runner obligations.

Never indiscriminately clear callback counters in the catch path.

Keep the existing retained-allocation and abandoned-command lifetime guarantees.

## 4. T053 — ANE and writer authority

Preserve the actual Runtime descendant receipt:

```cpp
receipt.gpu = impl_->backend.callbackRetirement();
if (impl_->aneFfn)
    receipt.agentJobs = impl_->aneFfn->agentJobs();
receipt.serviceWork = ane::serviceQueueWork();
```

The strengthened backend receipt therefore reaches the existing Engine and ResourceDomainLease callback witness without changing S2/S3 ownership.

Preserve Handoff's outstanding evaluations separately from the target optional `Handoff::Ran` timing result.

In `Program.mm`, preserve the service obligation from posting through actual queue-body completion, including operations that outlive a timed-out caller and delayed program destruction.

Review the actual start/notification exception path in `Handoff::queue`: its current catch erases the outstanding ID. Do not erase an accepted evaluation merely because later notification registration failed. Distinguish refusal before launch from an evaluation that can still report. Preserve actual failure result and outstanding retirement semantics.

The WeightImages prototype removes the duplicate `Writing` declaration and retains external writer ownership.

Preserve:

- planned fills and declared-byte/content identity;
- external writer admission/refusal;
- launch, join, reclaim and failure ordering;
- restore refusal while the writer interval is active;
- move-only authority;
- no overlap between Owner, Worker and Parked intervals.

Do not add an early worker claim to bypass an owed callback.

The already accepted S2 authority implementation remains unchanged. Exercise the real backend callback witness from the existing metal-backend authority fixture.

## 5. T054 — Qwen transactional restore

The first edit establishes the correct target cached-state destination:

```cpp
auto spans = stateSpans(
    next(index).stateBase,
    layout_.target.cachedCellBytes(),
    window(index));
auto restoreSpans = spans;
```

Keep the copy before moving descriptors into asynchronous read.

Retain FileRestore's SHA-256 check and terminal finish/cancel mutex. No publication before successful digest verification.

The exact payload is cached recurrent representation plus convolution/auxiliary bytes plus window. It is not the historical running-state byte layout.

Preserve:

```cpp
if (layout_.target.cachedCellBytes())
    code(false, current(index), landing(index));
restoreLengths(index, lengths, restoreDraftState);
committed();
```

and promotion through `promoteRead(index, lengths)`.

### 5.1 Fix the remaining real logical-publication hazard

Runtime.cpp `Runtime::beginRestore` currently calls QwenStateStorage with a callback to `finishRestore`.

`finishRestore` then checks:

- restored boundary versus `entry.restoredTokens`, which controls image activation;
- actual target tokens versus requested boundary;
- complete draft window when restoring draft;
- zero draft length when skipping draft.

But QwenStateStorage has already published destination lengths before that callback.

Move these fallible logical checks before any destination publication or request-local mutation.

Use the following concrete interface direction:

1. Factor a pure shared predicate in the S4a-owned Qwen/Runtime interface, taking actual effective `QwenLogicalLengths`, requested boundary, staged-image boundary, restoreDraft flag and required draft capacity.
2. Extend `QwenStateStorage::beginRestore` with an optional final validation callback receiving the effective lengths.
3. Normalize skipped-draft lengths exactly as `restoreLengths` does.
4. Invoke validation before resident restore or disk read/publication.
5. On destination-local validation refusal, return an already-ready unsuccessful `StateRestore`.
6. In production `Runtime::beginRestore`, bind the real `entry.restoredTokens`, requested boundary and actual `kDraftCacheStride` into the shared predicate.
7. Make `finishRestore` the application-only stage after successful validation, with no fallible image/draft boundary check after lengths publication.

The existing `StateRestore` interface requires:

```cpp
bool ready() const noexcept;
bool finish();
void cancel() noexcept;
std::shared_ptr<const CompositeState> snapshot();
```

The rejected destination ticket must return ready=true, finish=false, snapshot=null and support idempotent cancel.

Do not return nullptr for a refusal: Engine interprets that as synchronous success.

Verified actual `Engine::pollRestores` behavior at approximately line 1577:

- finish=false enters the unsuccessful-restore path;
- the immutable state block is retained;
- the request excludes the failed block on its next lookup;
- the lane is vacated before retry;
- promotion and completeAdmission occur only after successful restore.

No Engine change is required.

Do not increment `draftStateRestoreSkipped`, release image rows, reset draft plan or mutate request-local publication state until the validated commit.

Keep structural programming errors and genuine backend-health failures distinct from a recoverable destination-local refusal. Do not broadly swallow MetalBackendError or unrelated exceptions.

Preserve prior destination metadata on any fallible commit path. The real Runtime apply callback must not perform fallible work after its first publication mutation. A destination-local failure must not become a successful promotion.

### 5.2 Exact versus compressed state

`GdnStateLayout::cachedCodes` defaults to true.

The historical Battery marker tests compare exact recurrent bytes. Their target layout must explicitly select exact representation rather than silently applying compressed quantization to arbitrary marker bit patterns.

For the six historical graph/offload/restore/corruption/quota fixtures using the original small target geometry:

```cpp
{1, 3, 128, 1, 128, 128}
```

use its exact cached layout:

```cpp
{1, 3, 128, 1, 128, 128,
 ops::GdnStateFormat::Float32, 0, false}
```

The owners are:

- testRetainableQwenMatchingPrefixGraph
- testQwenCacheOffloadWarmLookup
- testQwenAsyncOffloadFailureDoesNotPublishWarmState
- testQwenDiskRestoreTransactionThroughEngine
- testCorruptQwenDiskPayloadFallsBackCold
- testQwenQuotaRefusalDoesNotPublishAndRetries

Preserve their original exact marker predicates.

Do not globally change the default or convert upstream compressed fixtures to exact.

Keep `testDiskRestore` using the target compressed representation and StateCodecReference-derived restored image.

Keep `testExactCachedStatesRestoreEveryByte` covering both FP32 and BF16, including arbitrary bit patterns.

Preserve compressed cached-size accounting, exact serialized representation, auxiliary-only states, convolution offsets and the verified original window when execution skips draft.

Preserve the target landing geometry: unlike the historical running destination, the inactive parity serves as the cached read landing. Distinguish its authorized cached-span writes from unauthorized active-state publication or writes beyond the landing.

### 5.3 Offload and persist

Keep the target staging producer:

```cpp
stage(staged);
const PayloadDigest digest = payloadSha256(staged);
```

Keep payload-sized slot acquisition.

For persist, hash the actual cached-cell spans plus window, not the running representation.

Do not publish a reusable disk state before successful write retirement. Preserve accepted S2 WriteBehind behavior.

Retain immutable source identity on destination-local failure and retry.

## 6. T055 — decisive test additions

Preserve every historical assertion, registration and fixture stimulus. Use `registration-baseline/` as the exact preimplementation registration/source baseline.

Do not replace real Metal, ANE, Qwen or SlotFile operations with fake successful counters.

### Metal tests

Use the existing real MethodReplacement fixtures in `metal_backend_test.mm`.

A. Strengthen `terminalCommandRecovers`.

After watchdog recovery has completed the ticket and notified exactly once, but before `releaseCompletionNotification`:

- require actual driver debt remains;
- require callbacksRetired is false;
- consume the ticket as the historical test already does;
- still require no retirement while the driver handler remains parked.

After the real callback returns, require its obligation retires exactly once.

Preserve the existing failure and next-command watchdog assertions.

B. Strengthen `unbuiltSecondPartLeavesTheFirstAlone`.

While `rest()` is running after the first part was handed off, park the leading GPU buffer with the existing shared-event gate.

Require a buffer/driver obligation exists even though the final notification seat is not yet armed.

Release the buffer and preserve the original second-part refusal, first-part output, no notification and next healthy command.

C. Strengthen `encodingFailureAfterACommit`.

Use the existing `encoderUntilExhausted` and `limitedCommandBuffer` injections.

Require:

- before any accepted buffer, failed construction creates no lasting driver debt;
- after accepted leading work, the backend cannot certify retirement while that work is held;
- actual leading completion retires its obligation;
- failure does not leave timing-report debt for a report that cannot run;
- no notification is invented.

Keep every original health, command-in-flight and value predicate.

D. Held buffer and host runner tail.

Use an existing host EventStep with parked work to cause the final buffer to be held.

Prove that a held buffer remains counted before its actual commit. Then use a deterministic MethodReplacement of `commit` that calls the actual commit and parks the runner after the held buffer has been handed on.

Release the host work, allow real GPU completion, and while the runner is parked in its tail require:

- the original work closure has returned;
- there is no pending then/timed closure in this fixture;
- the independent runner obligation remains;
- callbacksRetired is false.

Release the tail and require retirement.

Use promises/condition variables and scope-safe release guards. No sleep-based assertion of a race winner.

E. Authority consequence.

In the real `resourceDomainAuthority` fixture, supply the existing independent admission/request/retained-IO witnesses and use `backend.callbacksRetired()` for the callback witness.

While only the driver or runner obligation remains, require `obtainQuiescence()` refuses.

After actual retirement, require successful quiescence and preserve the real Owner→Worker→Parked→Owner transfer, including former-owner and foreign-worker refusals.

Do not modify ResourceDomainLease to make the test pass.

### Qwen tests

Exercise the actual shared production validation predicate and QwenStateStorage validation interface, not a second test-only implementation.

Extend `testDiskRestore` with otherwise-valid state and deliberately incompatible destination boundary/image staging predicates.

Require:

- ready unsuccessful ticket;
- zero committed callbacks;
- unchanged published metadata;
- no successful snapshot/promotion;
- unchanged immutable disk source;
- subsequent normal restore of the same source succeeds.

Use both restoreDraft and skip-draft cases. Exercise actual target-token/draft-window mismatch checks.

Keep the existing completed-IO cancellation, repeated finish, corruption, promotion and window preservation cases.

Extend the Engine-backed fixture so a destination-local logical refusal reaches the actual Engine retry path. Require no warm Started event or partial admission before successful commit, retain the original state block and observe successful later reuse.

The deterministic RuntimeModel test adapter may call the shared production predicate, but do not describe that as a full real-model Runtime execution. Record the production caller source mapping separately.

Preserve all original suffix-only warm prefill observations, exact restored boundary and actual SlotFile IO.

### ANE, writer and SlotFile

Preserve the target optional Handoff::Ran timing checks and Battery outstanding-job predicate.

Exercise a real accepted evaluation that remains owed until its actual report, including failure/retirement conditions. Preserve serviceQueueWork drain, bounded deadline and target split-shape checks.

Run every ane-ffn mode: kernels, split, faults, program.

Retain the writer authority and WeightImages allocation, cancellation, failure and retry assertions.

Retain SlotFile quota, payload, truncated-slot, descriptor, punch refusal and shared-budget predicates after the payload-sized acquire migration.

### U06

Do not edit the existing `model_execution_plan_test.cpp` merely to simplify execution.

Preserve its registered `checkDraftGateScratch` for all four loaded-model configurations.

The actual check iterates Apple GPU families 9, 10, 11, core counts 8/10/12/14/16/18/20/30/32/40/60/80, every runtime lane width and every active lane count.

Preserve:

```cpp
held >= plans.draftLinear()
    .plan(up, lanes * model::kDraftRows,
          ops::LinearEpilogue::GateUp, &up)
    .gateScratchBytes()
```

This includes the actual one-lane 16-row pair, not a larger-device substitute.

Do not claim real narrow-M5 startup execution from a geometry-only check. Preserve the later startup owner.

## 7. T056 — actual fresh gate execution

Use the approved `gate-commands.json`.

The base command builds the ordinary production archive, two instrumented objects and five shader targets in the fresh `build/slice-s4a` directory.

Its actual preauthorization closure includes 112 production objects and excludes precisely Bootstrap.mm and RuntimeResources.mm.

Then execute each of the ten recorded link commands and all thirteen recorded run commands.

Use Python subprocess with argument arrays and explicit environment.

Sanitize inherited `MAKEFLAGS`, `MFLAGS`, `GNUMAKEFLAGS`, `MAKEOVERRIDES`, `MAKEFILES`.

Remove any inherited MTL_SHADER_VALIDATION setting and apply only the environment recorded for each individual run.

Capture each command's actual exit, stdout/stderr log, timestamp, source identity and output identities.

Check every expected archive object, shader and binary exists. A successful Make exit without a required output is not PASS.

Use real full test execution. The Metal backend TestRegistry must run without filters. All four ane-ffn modes must run.

No stale artifacts, filtered zero-test runs, warning suppression or masked exit codes.

Record:

- `source-manifest-before.json`
- `source-manifest-after.json`
- `gate-results.json`
- `final-gate-applicability.json`
- `logs/`

If a gate fails, retain its original failed record and correct the concrete authorized defect.

After a correction, rebuild affected dependencies through the approved ordinary recipes. Rerun only execution witnesses whose actual source closure changed. Preserve sufficient prior evidence for unaffected gates.

The successful prototype links do not substitute for these fresh final links.

## 8. T057 — assertion union and acceptance

Create:

- `targeted-execution.md`
- `test-union-acceptance.md`

Map historical predicates, actual current assertions, fixture stimuli, registration witnesses and execution evidence.

Cover S4a-owned B07, B08, B11, B15, B16, B21, E02, E03, U02, U03, U06 and U08 predicates.

Explicitly distinguish:

- notification retirement from actual driver retirement;
- handed-off, held and proven discarded buffers;
- watchdog logical completion from late driver completion;
- work-return from complete runner-tail retirement;
- ANE outcome reporting from actual descendant retirement;
- exact versus compressed cached representation;
- digest integrity from logical destination validity;
- unsuccessful restore from structural/backend failure;
- destination-local failure from immutable-source invalidation.

Preserve all later S4b/S5/S6 owners. No physical recovery or full startup claim from S4a.

Mark T052–T057 complete only when all applicable source, assertion and gate obligations are satisfied.

T058–T061 remain unchecked.

Complete mandatory post-Implement hook checks.

Return the exact source delta, every actual gate result, assertion reconciliation and remaining HOLD, if any.

Stop for the external source review and separate independent slice review.
