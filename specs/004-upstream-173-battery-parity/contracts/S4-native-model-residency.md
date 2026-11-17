# S4 Planning Contract — Native Model and Residency Integration

**Feature**: `004-upstream-173-battery-parity`

**Status**: Draft planning contract. Not implemented, not accepted.

**Dependencies**: S2 and S3. S4 is an integration group, not a claim that all integrated native work fits one low-capacity agent invocation.

## 1. Scope

- Metal/ANE execution authority and callback retirement.
- Weight-image writer ownership.
- Transactional Qwen state storage.
- ModelResidency and RuntimeResources lifetime.
- RuntimeModel integration.
- Bootstrap and recovery candidates.
- Native startup and option parsing.
- Affected native model, Metal, resource, Bootstrap and native-main tests.

Existing tests such as `runtime-bootstrap`, `runtime-resources`, `qwen-state-storage` and writer-authority tests link `build/engine/libsplash.a`. They cannot establish executable acceptance until the necessary native translation units and shared headers are compatible.

## 2. Verified observations

| ID | Observation |
|---|---|
| O1 | Required lifetime: process/control generation → retained RuntimeResources graph → disposable ModelResidency / RuntimeModel / Engine. |
| O2 | Destruction order: Engine → RuntimeModel → ModelResidency; cold candidate-owned graph last. |
| O3 | Warm recovery borrows the original retained graph; it must not construct a replacement Cache, KV pool or WriteBehind graph. |
| O4 | Target `BackendAsyncState::beginSubmission()` takes no dispatch count; `commitSubmission(ticketState->sequence, command, dispatchCount, completion, commitEncoded)` carries it. |
| O5 | Battery adds `gpuSeat.arm(&asyncState->gpuCallbacksOwed)` when a completion exists. |
| O6 | Target late ANE API: `bool aneFfnPending() const noexcept;` and `void finishAneFfn(double prefillMilliseconds, model::RuntimeModel &runtime);`. |
| O7 | Target `finishAneFfn` uses `aneFfnPending_`, measured GPU prefill timing, split outcome update and `runtime.setAneFfn(...)`. |
| O8 | Battery `ModelResidency::Storage` owns loaded model, execution plans, ANE split and `ReleasableMemory`. |
| O9 | Active merge still refers to old `RuntimeResources` model, operator, split and releasable-memory members. |
| O10 | Target restore destination is `stateSpans(next(index).stateBase, layout_.target.cachedCellBytes(), window(index))`. |
| O11 | Historical Battery restore destination uses `current(index)`. |
| O12 | Target commit: decode cached landing into running state when `cachedCellBytes()` is nonzero; `restoreLengths(...)`; `committed()`. Target promotion uses `promoteRead(index, lengths)`. |
| O13 | Target persistent namespace includes model-layout digest, KV format/layout, indexed/windowed geometry, slot format, GDN cached int8/exact representation, state-codec block format, auxiliary state, draft layout/sliding window, RoPE scaling. |
| O14 | Target metadata helper `readyEventFor(model, engine, limits, lanes)` requires four arguments; active `startModelLess()` passes three. |
| O15 | `runtime/main.mm` configures `config.resources.lanes` from native arguments before expensive residency creation. |

## 3. Proposed contract

### 3.1 Retained/disposable split

The retained graph owns backend, memory governor, Cache/StateCache, KV pool/tier/backing, StateStorage/SlotFiles, SSD readers/directory state and pending WriteBehind intent. It must not own model/weight images, streamed expert stores, execution bindings or ANE residency.

The disposable residency owns those expensive resources. RuntimeModel and Engine borrow it while serving.

**Ordering**:

```text
normal suspension:   Engine → RuntimeModel → ModelResidency
cold candidate:      Engine → RuntimeModel → ModelResidency → candidate-owned graph
warm recovery:       borrow retained graph; rebuild only disposable residency
```

No live component may borrow from destroyed or half-published resources.

### 3.2 Metal submission and callback seat

Preserve the target submission sequence, pipelined encoding and aggregate dispatch accounting:

```text
beginSubmission()                       // no dispatch count
commitSubmission(sequence, command, dispatchCount, completion, commitEncoded)
```

Attach the Battery callback seat to the target `commitSubmission` sequence:

```text
if (ticketState->completion)
    ticketState->gpuSeat.arm(&asyncState->gpuCallbacksOwed);
```

Do not restore `beginSubmission(dispatches.size())`.

Retire the user-notification seat only after its callback returns or invocation is proven impossible. Independently account for handed-off GPU buffers, actual driver-handler retirement and host-runner tail, including partial, held, dropped and abandoned commands. Watchdog terminal delivery does not establish physical retirement.

The worker cannot acquire authority while a driver callback or host-step descendant remains owed.

### 3.3 ANE late initialization

Keep late ANE setup state with the disposable residency that owns it. Preserve stable addresses and dependency-safe destruction of model images, execution plans, ANE programs and idle-release bindings.

Complete late setup only within the candidate's own authority interval. Never use the startup runway warmup on a populated retained graph. Complete late setup against:

- the private RuntimeModel; and
- the matching Engine.

Then refresh that Engine's command limits before inference publication.

Preserve the initial measured GPU prefill timing and target split-outcome path; retain the accepted decision across compatible warm reconstruction and verify the newly created split. Cold-first establishes the measurement with the shared upstream startup preparation under the D01 private-graph fence below.

Retain ANE handoff and governor mutation authority, including exception and cancellation paths. Preserve stable addresses for model images, execution plans, ANE programs and idle-release bindings.

**Verified binding direction**: retain the heap-stable ModelResidency::Storage.
Store the split, its pending setup state and residency-specific outcome with
that residency. Construct ReleasableMemory callbacks capturing Storage,
not the current raw split pointer. A late-installed split must participate
in ordinary idle release and restore without replacing ReleasableMemory.

Use the existing RuntimeModel::setAneFfn API to update the runtime's split
and command limits, then Engine::refreshCommandLimits on the corresponding
private Engine. Keep worker cancellation active throughout private setup.
Do not publish a pending split or stale outcome as ready.

**Binding recovery calibration constraint (D01/D02)**: the following narrowly scoped operator-approved design supersedes the earlier request-free first-load restriction and adaptive-history continuity. No fabricated timing, disabled upstream capability or warm scratch eviction.

Warm recovery is same-generation reconstruction, not a second startup. Under Owner authority after drain retain a CPU-only resolved execution profile and compact accepted calibration record. Keep original option intent separately from actual expert mode/cap/floor, streamed-table/PLE placement and bytes, spill and retained geometry, lanes, row/step classes, verify settings, activation mode, and model/device/build/layout compatibility. Supply the resolved profile before store and arena planning; do not perform a fresh automatic plan followed by a mismatch refusal. Apply live governor, disk, host and driver admission; compare actual layouts and geometry. Retain accepted StepCosts base tables and measured/unmeasured width dispositions independently of persistence success; preserve compatibility keys and initial-start recall/stale/remember/forget semantics. CostLine, StepCosts context fits, VerifyBudget and lookup acceptance statistics may restart from upstream initial values and relearn from eligible real serving cycles; preserve cost-selection mode and learning eligibility. Keep ANE accepted outcome (including NoGain), both shares and row thresholds, breaker parameters, pause deadline, pending probe and terminal-stop decisions. Recreate and verify the actual runnable split on private FFN/hidden buffers via upstream preparation with chunk timing off, bind and refresh the matching Engine; never publish pending or stale split state or revive a stopped split. Stale or rejected candidates cannot replace the accepted record. Warm preparation has no KV calibration scratch, extra extent, required free Full pages, capacity reduction, or eviction to fund calibration. If the original profile still fits, reconstruct it.

Cold-first AC has no accepted generation record. Reuse the existing bounded upstream `requireWarmup` sequence, including its actual memory audit and cleanup, recall/stale checks, optional-width outcomes, measured prefill/decode and late ANE minimum-row pass; share assembly at Bootstrap, not a second inference entry path. Do not call `RuntimeBootstrap::start` from recovery: use a local progress sink and the existing owner-only adoption/handshake fence. Carry the candidate warmup report only on successful adoption. Prove that the fresh private graph has no live or pending request/restore borrowers and that all runway pages used in each pass are exclusively owned Full scratch (including the post-audit reallocation); `RunwayHold` alone is not proof. Persistent adoption currently installs disk-backed blocks; verify no resident runway owner, or prepare before resident materialization/refuse. Temporary internal upstream requests are allowed only here and must not reach Engine/transport or publish cache entries; all entries retire and adopted user backing remains unchanged. Retain admission, cancellation and actual backend/ANE retirement even before an Engine exists and during exception cleanup. No preserved-user-prefix replay or full-context warmup; no warm startup calibration.

Exact implementation, admission/compatibility, runway and retirement evidence remain mandatory at S4b authorization and acceptance.

### 3.4 Transactional model state storage

Preserve the target cached-state staging destination:

```cpp
auto spans = stateSpans(
    next(index).stateBase,
    layout_.target.cachedCellBytes(),
    window(index));
```

- Copy the exact span descriptors before moving them into the asynchronous read.
- Verify SHA-256 over the serialized cached representation and accompanying window before publishing running-state lengths or permitting successful promotion.
- Retain Battery's linearizable finish/cancel decision.
- For offload, retain the target `stage(staged)` producer and hash the exact bytes it produced before creating the immutable disk-backed state.
- For persist, hash the target cached-cell spans and window, not the historical running-state representation.
- Preserve synchronous disk-adoption validation and immutable retryable-source semantics.
- Do not hash transformed running-state bytes as a substitute for serialized-payload integrity.

Successful restore path:

```text
deserialize into cached landing
verify payload + window hash
if target.cachedCellBytes():
    code(false, current(index), landing(index))
restoreLengths(index, lengths, restoreDraftState)
committed()
promoteRead(index, lengths)
```

The target commit block is the authoritative reference:

```cpp
if (layout_.target.cachedCellBytes())
    code(false, current(index), landing(index));

restoreLengths(index, lengths, restoreDraftState);
committed();
```

Cancellation that wins before terminal commit prevents all publication. Destination failure publishes nothing and leaves the immutable source retryable.

### 3.5 Cache identity and adoption compatibility

Preserve all target persistent-namespace dimensions (O13). Do not simplify to an application build string or an older namespace formula.

Distinguish:

- retained-graph adoption compatibility; and
- persistent-cache namespace compatibility.

Equal byte counts do not establish compatible state representation. An unproven representation or insufficient backing falls back cold without corrupting the source.

### 3.6 Bootstrap, recovery and Shutdown

Preserve:

- private asynchronous recovery off the safe-point thread;
- serial worker ownership;
- move-only completion envelopes;
- rollback on refused/failed adoption;
- separate worker-slot release notification;
- revision-fenced owner-only adoption;
- two-phase publication: physical residency/effective context first, admission open only after the final fence;
- the three AC-during-release branches;
- ordered stale-candidate reaping even when current intent is not recovery-eligible;
- terminal Shutdown with observer teardown before bootstrap destruction.

For model-less startup, use the validated configured lane capability for `readyEventFor`. The static context ceiling remains the configured ceiling; effective recovery capacity must not replace it.

## 4. Required assertions and evidence

| Area | Positive evidence | Negative evidence |
|---|---|---|
| Lifetime | Engine → RuntimeModel → ModelResidency → candidate graph | No retained weights, ANE residency or wrong destruction order |
| Warm graph | Same Cache/KV/WriteBehind identities across cycles | No replacement graph construction on warm recovery |
| Metal seat | Attached to target commit sequence | No obsolete `beginSubmission(count)` |
| Seat retirement | Retired on normal/watchdog/abandoned/encoding paths | Authority handoff refuses while callbacks are owed; no premature or duplicate retirement |
| ANE late split | Cold-first upstream bounded measured startup; warm reconstruction of accepted profile/base tables and actual split verification; adaptive relearning | No external or surviving temporary requests, nonexclusive cold runway, stale members or warm KV scratch |
| Resolved profile | Preserve expert placement, store sizing, execution widths and accepted StepCosts base tables and measured/unmeasured width dispositions; preserve execution mode and verify eligible relearning after reset | No fresh auto-replan mode drift, additional warm extent, forced eviction or stale-candidate overwrite |
| Command limits | Refreshed on matching live Engine before publication | No stale/absent Engine |
| Restore staging | Target cached spans/window used | No historical `current(index)` destination |
| Integrity | SHA-256 over serialized cached bytes + window before lengths/promotion | No hash over transformed running state; no pre-hash publication |
| Cancellation | Finish/cancel linearizable; cancel before commit publishes nothing | No partial destination; no duplicate commit |
| Retry | Immutable source remains available after destination failure | Source not discarded |
| Offload | Hash exact staged bytes before immutable state creation | No reusable pending state |
| Cache identity | All target dimensions retained | No build-string or older namespace |
| Adoption | Owner-only, revision-fenced, two-phase | No worker publication; no admission before final fence |
| Stale candidate | Ordered reaping with correct authority | No retained cold graph on Battery |
| Shutdown | Terminal; observer before bootstrap | No later power/candidate reopening |
| Model-less | Configured lanes validated | No fabricated lane/context values |

## 5. Test and gate dependencies

Tests linking `build/engine/libsplash.a` cannot establish acceptance until the native translation units and shared headers are compatible. The external reviewer must establish:

- actual closure of the operator-approved S4a/S4b boundaries at owning authorization;
- independently runnable gates per boundary;
- exact Git-free build and run commands;
- assertion-level dispositions for each affected test.

No approval of deferred, skipped or weakened per-slice testing is implied except the explicit D06 scheduling transfer: D06 transfers only execution of `reconstructed_history_cost=PASS` and `installed_ane_recovery=verified_split_adopted` to mandatory S6/T092; both remain OPEN until observed. All implementation, registrations, deterministic gates, both independent reviews and all other local predicates (including NoGain adoption) remain S4b-owned. G4/G5 cannot close without both actual witnesses.

## 6. External dependencies

- R-S4: Accepted S4a/S4b boundaries; actual link closure at S4a authorization.
- R-ANE: Accepted resolved-profile design; shared upstream private cold-first startup and exclusive runway, warm reconstruction, live admission and exception-safe installation at S4b authorization.
- R-D1: `FileRestore` span-copy and hash integration points.
- R-E1: `runtime.setAneFfn` binding update API.
- R-E4: Callback-seat retirement points for encoding failure.
- R-F2: Target persistent-namespace formula and retained-graph mapping.
- R-C1/R-C3: Live Engine command-limit access; model-less lane validation.
- R-F3: Stale-candidate reaping and worker-slot release.
- R-T1: Git-safe command matrix.

## 7. HOLD

S4 remains on HOLD until S2/S3 preconditions are met, slice boundaries are approved, targeted assertions execute (except the two D06 executions owned by T092), both reviews close and findings are corrected under a finding-scoped slice-close-hold. The ANE/StepCosts design direction is established; implementation and targeted evidence remain mandatory.


## Independent technical review disposition

See `research.md`, Independent technical review disposition
(2026-11-25), and the corresponding owning tasks.
These corrections refine the design above.
The original review did not itself close acceptance; see the subsequent design and inventory records. Actual link closure, implementation evidence and final G2 remain mandatory.
