# Phase 0 Research: Splash 1.7.3 Battery Warm-Recovery Parity Migration

**Feature**: `004-upstream-173-battery-parity`

**Date**: 2026-11-25

**Status**: Draft research record. No source inventory, build, test, gate or physical validation has been executed by this planning invocation.

## 1. Purpose and evidence classes

This research record consolidates the supplied source observations and planning decisions for the semantic migration. It deliberately separates three evidence classes so that a proposed decision is never presented as an observed fact or as an accepted implementation:

| Class | Meaning | Treatment |
|---|---|---|
| **Observed (O)** | A source-level fact supplied by the external reviewer and independently verified against the captured upstream, Battery and active-rebase sources. | Recorded as evidence; not re-derived here. |
| **Decision (D)** | A proposed migration decision derived from the observations and the accepted specification. | Planning input only; not executed or accepted. |
| **Remaining (R)** | Work that still requires external source investigation, operator execution or explicit acceptance. | Kept open; not marked resolved. |

The authoritative behavioral inputs are specifications 001–004, the exact historical Battery commit-message contract, the accepted Q1/Q2 Clarify decisions, and the applicable target-upstream semantics. Historical test results establish obligations, not current validation.

Boundaries observed by this research:

- No production-source inspection, repository-wide discovery, conflict resolution, build or test execution.
- No Git invocation, including read-only or indirect invocation.
- No reconsideration of accepted Clarify decisions.
- No invention of unresolved APIs or source facts.
- No claim that G0, assertion reconciliation or physical validation is complete.

## 2. Baseline and inventory context

| Item | Supplied value | Evidence class |
|---|---|---|
| Historical common baseline | `d8af1054` | O |
| Historical Spec Kit commit | `7ce34693` | O |
| Battery implementation replayed | `88ddfcf8` | O |
| Target upstream | `d40c250f` (Splash 1.7.3) | O |
| Active interrupted-rebase HEAD | `d4f5773f5997e0a5a35ce2415a617dd676d740c3` | O |
| Changed paths | 154 | O |
| Textual conflict paths | 34 | O |
| Conflict-stage blobs | 102 | O |
| Automatically merged paths | 70 | O |
| Paths matching Battery while upstream is unchanged from the historical base | 44 | O |
| Historical evidence paths excluded from the original snapshots, now supplied separately | 6 | O |

At initial capture, counts alone did not establish semantic reconciliation. The subsequent G0 record supplies per-path dispositions and source identities. Neither record claims the automatically merged implementation is already correct.

## 3. Technical Context resolution

The Plan's Technical Context contains no `NEEDS CLARIFICATION` marker. The product architecture is fixed by the specification and the target checkout:

| Question | Resolution | Basis |
|---|---|---|
| Language/runtime | Existing C++20, Objective-C++, Python server/launcher, Swift app | Specification and supplied architecture |
| Execution platform | macOS Apple Silicon with Metal and ANE | Specification |
| Storage | Existing retained Cache/KV/state/SlotFile/WriteBehind graph and disk-backed state | Specification and Design F |
| Test frameworks | Existing native test binaries, Python `unittest`, Swift XCTest | Supplied build/test evidence |
| New framework/dependency | None | Specification constraint and Principle IX |
| Exact target APIs and slice boundaries | Remaining external source work | Not resolvable from supplied evidence without source investigation |

The unresolved items are source or acceptance dependencies, not product clarifications. They are consolidated in section 12.

## 4. Design A — Wire capability union

### Observed facts

- **O-A1**: Target native and Python codecs use protocol version 16; Battery codecs use version 14.
- **O-A2**: Both use a 16-byte frame header.
- **O-A3**: Upstream `StartEvent` contains `uint64_t requestId`, `uint32_t lane`, `uint32_t matchedPromptTokens`, `uint32_t prefixTokens`, `engine::StateSource stateSource`, and `bool lostState`.
- **O-A4**: Battery additionally requires request-local `capacityTokens`.
- **O-A5**: The upstream StartEvent payload is 22 bytes; the Battery payload is 20 bytes.
- **O-A6**: Upstream Python `_MASK_RESPONSE` is `struct.Struct("<QQII")`; the two counts cover mask words and forced token words. The upstream forced-token path must remain intact.

### Decision D-A — Coordinated protocol version 17

**Decision**: Use protocol version 17 for the merged wire contract. Use this StartEvent field order:

```text
u64 requestId
u32 lane
u32 matchedPromptTokens
u32 capacityTokens
u32 prefixTokens
u8  stateSource
u8  lostState
```

Python format: `struct.Struct("<QIIIIBB")`. Payload size: 26 bytes. Keep the 16-byte frame header and all target-upstream frame types, enum semantics, limits, failure classification and status-schema capabilities.

**Rationale**:

- The merged StartEvent layout is incompatible with both prior layouts, so retaining v14 or v16 would misdescribe the bytes.
- A new coordinated version makes native and Python peers fail closed on incompatible layouts rather than silently misdecoding.
- The layout preserves every upstream field and adds the Battery request-local capacity in a fixed position.
- Native and Python decoders can share golden vectors and reject invalid capacity consistently.

**Validation obligations**:

- Both decoders preserve existing enum/boolean validation.
- Reject zero capacity and matched-token counts greater than capacity.
- Preserve upstream mask-response semantics, including both mask words and forced tokens.
- Keep protocol layout, version, independent test peers and golden vectors synchronized.
- Static ReadyEvent context remains the configured ceiling; StartEvent capacity comes from the Engine actually serving the request.
- No backward-compatible decoding of an incompatible wire version is proposed.

**Alternatives considered**:

| Alternative | Why rejected as a planning decision |
|---|---|
| Keep v16 and append capacity without a version change | The StartEvent payload changes size and offsets; old peers would misdecode rather than fail closed. |
| Keep v14 and add upstream fields | Same incompatibility in the other direction; also restores a historical number without justification. |
| Add a separate capacity event | Splits request-local telemetry across messages and creates a second attribution path; the merged StartEvent already has an authoritative request identity. |
| Preserve mixed-version decode for old peers | No source-grounded public compatibility obligation was supplied; silent partial decode is prohibited by FR-E01-04. |

**Remaining R-A**:

- R-A1: External reviewer confirmation that no same-tree consumer or fixture assumes the old byte offsets.
- R-A2: Final approval of the version number and layout through Plan/Tasks review; this research proposes, not approves.
- R-A3: Exact independent peer/golden-vector execution commands, subject to the Git boundary.

## 5. Design B — Host cache, Engine and retained IO

### Observed facts

- **O-B1**: `Cache.hpp` contains conflicting constructor contracts: upstream includes window-policy functionality; Battery includes retained authority/IO functionality.
- **O-B2**: `KvTier.hpp` contains two independently required capability sets: upstream Full/Slim page-form-aware quota accounting through `slotBytes(kv::PageForm form)`, and Battery retained IO ownership and quiescence observations.
- **O-B3**: The supplied `runtime/engine/KvPageTier.cpp` explicitly instantiates `template class BasicKvPageTier<kv::PageStorage>`.
- **O-B4**: The implementation contract resides primarily in the template header; the `.cpp` file does not justify a second independent tier implementation.
- **O-B5**: The active worktree `Engine::provideMask` signature takes mask words and forced tokens, but the writer-deferred branch stores only mask words and replays with `provideMask(id, words)`, losing forced tokens.

### Decision D-B1 — Merge both capability sets into the existing tier

**Decision**: Preserve both upstream Full/Slim `slotBytes(kv::PageForm form)` accounting and Battery retained IO ownership/quiescence in the existing `KvTier`/`BasicKvPageTier` template family. Update actual implementations and test doubles consistently. Do not create a second tier implementation because of the explicit instantiation in `KvPageTier.cpp`.

**Rationale**: The two capability sets are independently required and both belong to the tier contract. The `.cpp` instantiation is evidence of one template implementation, not two ownership models. A parallel tier would violate Principle IX and risk divergent quota/IO semantics.

**Alternatives considered**:

| Alternative | Why rejected |
|---|---|
| Choose upstream quota accounting and drop retained IO | Breaks Battery drain/quiescence and retained-state ownership. |
| Choose Battery retained IO and drop page-form quota | Breaks upstream Full/Slim accounting and window-tail reclamation. |
| Add a second tier implementation in the `.cpp` | Duplicates ownership and quota semantics; the template header remains the contract. |

### Decision D-B2 — Named owning deferred-mask record

**Decision**: Replace the two-element deferred-mask pair with a named record that owns request identity, mask words and forced tokens for the complete deferral lifetime. Replay both vectors only for the still-valid request. Preserve upstream mask validation and Battery writer-exclusion semantics.

**Rationale**: The current deferred branch loses forced tokens and conflicts with the target API. A named record makes the complete payload explicit and prevents accidental narrowing during later edits.

**Required negative evidence**:

- A non-empty forced-token vector survives deferral and replay.
- A cancelled or removed request receives no deferred work.
- No duplicate terminal outcome is emitted.

**Alternatives considered**:

| Alternative | Why rejected |
|---|---|
| Store `std::pair<id, words>` and look up forced tokens later | The forced payload may no longer be available; the deferred record must own it. |
| Replay immediately instead of deferring | Violates the writer-exclusion/deferral contract that the Battery path exists to protect. |
| Drop deferral and call `provideMask` directly | Conflicts with the writer interval and target API ownership. |

### Decision D-B3 — Retained cache and persistence semantics

**Decision**: Preserve the accepted Q1 retention policy:

- Battery introduces no additional eviction policy.
- Preserve Full/Slim page geometry and window-tail pin accounting.
- Preserve ordinary shared-head state publication and WriteBehind participation.
- Preserve disposable progress-checkpoint retirement.
- Preserve opportunistic/kept reply-state classification and promotion.
- Preserve existing eviction and reclamation permissions.
- Require compatible retained backing for state reuse.
- Preserve correct cold fallback when retained state is genuinely unavailable or unsafe.

Retain independently observable request drain and retained-IO drain. Pending offload is accounted for but not available through reusable composite-state acquisition. On failed offload, discard the failed publication while preserving the appropriate KV boundary and truthful lost-state reporting. WriteBehind keeps due times, ordering, budgets, counters and clean-stop flush behavior; due work executes under owner authority and is deferred without retiming under worker authority.

**Rationale**: Q1 is accepted and binding. Structural retention without actual reuse is a failure, but Battery must not become a new invalidation policy.

**Remaining R-B**:

- R-B1: Exact target `Cache.hpp` constructor and retained-authority API shapes, from external source review.
- R-B2: Exact test-double updates for the merged `KvTier` contract.
- R-B3: Source-level disposition of all auto-merged cache/Engine paths under G0.
- R-B4: Exact targeted commands for the focused binaries listed in the Plan.

## 6. Design C — NativeRuntime, transport and status

### Observed facts

- **O-C1**: The active NativeRuntime already uses nullable Engine ownership introduced by Battery.
- **O-C2**: Upstream mask forwarding is `core_.provideMask(mask.requestId, mask.maskWords, mask.forcedTokens)`.
- **O-C3**: The historical Battery path uses pointer ownership but omits forced tokens.
- **O-C4**: The active NativeRuntime has `void refreshCommandLimits() noexcept { core_.refreshCommandLimits(); }`, which is incompatible with `std::unique_ptr<engine::Engine> core_`.
- **O-C5**: The active StartEvent callback has upstream `StartFound` telemetry and the Battery published-capacity requirement in conflicting branches.
- **O-C6**: The target helper is `protocol::ReadyEvent readyEventFor(const model::ModelDescriptor&, const EngineConfig&, const protocol::ProtocolLimits&, uint32_t lanes)`; active `startModelLess()` calls it with only three arguments.
- **O-C7**: `runtime/main.mm` configures `config.resources.lanes` from native arguments before creating the expensive residency.

### Decision D-C1 — Nullable ownership plus complete mask payload

**Decision**: Keep nullable `std::unique_ptr<engine::Engine>` ownership and forward the complete target mask payload, including `forcedTokens`. Do not restore a permanently resident Engine merely to preserve the upstream call syntax.

**Rationale**: The nullable shape is required for model-less control readiness and Battery release. The complete payload is required by FR-E02 and FR-E03. Combining them avoids both a permanent Engine and a dropped forced-token path.

**Alternatives considered**:

| Alternative | Why rejected |
|---|---|
| Keep permanent Engine to match upstream call syntax | Prevents real residency release and violates the three-stratum contract. |
| Keep Battery pointer path without forced tokens | Reproduces the verified E02/E03 defect. |

### Decision D-C2 — Refresh limits through the live Engine

**Decision**: Implement `refreshCommandLimits()` against the correct live Engine associated with the current residency. Never call through a stale, absent or destroyed Engine. The initial startup call site must establish its valid live Engine. Private recovery invokes Engine::refreshCommandLimits directly on its candidate-owned Engine before adoption. Neither path may dereference an absent or stale published Engine.

**Rationale**: The current one-line indirection cannot compile against the ownership representation and would be unsafe if mechanically rebound to a stale pointer. The operation must be tied to the residency that owns the Engine.

**Remaining R-C1**: Exact membership/accessor shape and call ordering for `refreshCommandLimits()`, from external source review.

### Decision D-C3 — Preserve StartFound and published capacity

**Decision**: Preserve all upstream `StartFound` values and obtain capacity from the currently published Engine. Missing or invalid published capacity is a fail-closed condition.

**Rationale**: The two telemetry sets are both required. A fallback to ReadyEvent ceiling or a historical startup value would violate FR-B03-04 and FR-B03-10.

### Decision D-C4 — Lifecycle and status contract

**Decision**: Keep process-generation and FD transport lifetime independent from Engine lifetime. Admission remains serialized with actual native submission. A request admitted before gate closure may complete or cancel with its dependencies intact. A cancelled asynchronous restore retains its required lane and ownership until its ticket reaches the real drain boundary. Exactly one terminal outcome is emitted.

Keep one ReadyEvent per process generation, passive status, truthful absent model-derived measurements, independent effective context and configured ceiling, and terminal Shutdown. Preserve target-upstream memory-pressure and reclaim behavior when Battery policy is disabled.

**Rationale**: These are the direct obligations of FR-B01, B02, B03, B06, B07, B12, B13, B14, B19 and B20.

**Remaining R-C**:

- R-C1: Exact `refreshCommandLimits()` membership/accessor and call ordering.
- R-C2: Exact StartEvent callback branch reconciliation and published-capacity source.
- R-C3: Exact model-less `readyEventFor` lane argument and validation against recovered execution configuration.
- R-C4: Real FD transport assertions that cannot be replaced by a direct lifecycle-helper test.

## 7. Design D — Transactional model state storage

### Observed facts

- **O-D1**: The target Qwen state representation distinguishes running state and cached state.
- **O-D2**: The target restore destination is:
  ```cpp
  auto spans = stateSpans(
      next(index).stateBase,
      layout_.target.cachedCellBytes(),
      window(index));
  ```
- **O-D3**: The historical Battery destination uses `current(index)` and is not an appropriate replacement for the target representation.
- **O-D4**: The target commits a successful restore by decoding the cached landing representation into running state:
  ```cpp
  if (layout_.target.cachedCellBytes())
      code(false, current(index), landing(index));

  restoreLengths(index, lengths, restoreDraftState);
  committed();
  ```
- **O-D5**: The target uses `promoteRead(index, lengths)` to promote the landed cached representation.
- **O-D6**: Battery supplies payload SHA-256 validation, terminal-state synchronization and destination-local failure isolation through `FileRestore`.

### Decision D-D — Preserve target staging and hash the serialized cached representation

**Decision**:

- Preserve the target cached-state staging destination, format conversion, state-length publication and `promoteRead` path.
- Copy the exact restore span descriptors before moving them into the asynchronous read.
- Verify SHA-256 over the serialized cached representation and accompanying window before publishing running-state lengths or permitting successful promotion.
- Retain Battery's linearizable finish/cancel decision.
- For offload, retain the target `stage(staged)` producer and hash the exact bytes it produced before creating the immutable disk-backed state.
- For persist, hash the target cached-cell spans and window, not the historical running-state representation.
- Preserve synchronous disk-adoption validation and immutable retryable-source semantics.
- Do not introduce a hash over transformed running-state bytes as a substitute for serialized-payload integrity.

**Rationale**: The target representation is the authoritative cache format. Hashing transformed running-state bytes would verify a different representation than the one stored and could accept a corrupt cached payload or reject a valid one. The target `promoteRead` path and cached landing decode must remain intact.

**Alternatives considered**:

| Alternative | Why rejected |
|---|---|
| Reuse historical `current(index)` destination | Wrong representation for the target cached-state layout. |
| Hash running-state bytes after decode | Verifies transformed data, not the serialized payload; violates FR-B16-04. |
| Publish lengths before hash verification | Permits partial destination publication before integrity is established. |
| Replace target `promoteRead` with Battery's historical promotion | Discards the target cached-state commit path. |

**Required focused tests**:

- Cached int8 representation and exact representation where applicable.
- Corruption detection.
- Cancellation before publication.
- Successful retry from the retained source.
- Insufficient backing.
- Zero partial destination publication.
- Successful persisted state hashes the cached spans plus window.

**Remaining R-D**:

- R-D1: Exact `FileRestore` integration points and span-copy ordering, from external source review.
- R-D2: Exact int8 and exact-representation fixtures on the target.
- R-D3: Whether any target path requires an additional integrity dimension; not assumed here.

## 8. Design E — Resource domain, Metal and ANE

### Observed facts

- **O-E1**: The target `BackendAsyncState::beginSubmission()` takes no dispatch count.
- **O-E2**: The dispatch count is supplied at `asyncState->commitSubmission(ticketState->sequence, command, dispatchCount, completion, commitEncoded)`.
- **O-E3**: Battery adds `if (ticketState->completion) ticketState->gpuSeat.arm(&asyncState->gpuCallbacksOwed);`.
- **O-E4**: The target has `bool aneFfnPending() const noexcept;` and `void finishAneFfn(double prefillMilliseconds, model::RuntimeModel &runtime);`.
- **O-E5**: The target `finishAneFfn` uses `aneFfnPending_`, builds the split using measured GPU prefill timing, updates the split outcome and calls `runtime.setAneFfn(...)`.
- **O-E6**: Battery `ModelResidency::Storage` owns the loaded model, execution plans, ANE split and `ReleasableMemory`.
- **O-E7**: The active merge still refers to the old `RuntimeResources` model, operator, split and releasable-memory members.

### Decision D-E1 — Preserve target submission sequence and attach the callback seat

**Decision**: Preserve the target submission sequence, pipelined encoding and aggregate dispatch accounting. Attach the Battery callback seat to `commitSubmission(sequence, command, dispatchCount, completion, commitEncoded)` rather than restoring the obsolete `beginSubmission(dispatches.size())` API. Retire the callback seat correctly on normal completion, watchdog completion, abandoned tickets and encoding failures, distinguishing failure before and after command buffers have been committed.

**Rationale**: The target API is the authoritative submission path. Reintroducing the old call shape would discard the target's aggregate dispatch accounting and pipelined encoding.

**Required authority invariant**: The worker cannot acquire authority while a driver callback or host-step descendant remains owed.

**Alternatives considered**:

| Alternative | Why rejected |
|---|---|
| Restore `beginSubmission(dispatches.size())` | Obsolete API; loses target submission accounting. |
| Arm the seat before `commitSubmission` | The seat must correspond to the target submission sequence and committed command buffers. |
| Retire only on normal completion | Leaks owed callbacks on watchdog, abandonment or encoding failure. |

### Decision D-E2 — Keep ANE late setup with the disposable residency

**Decision**: Keep late ANE setup state with the disposable residency that owns it. Preserve stable addresses and dependency-safe destruction of model images, execution plans, ANE programs and idle-release bindings. Complete late setup against the private RuntimeModel and matching Engine, then refresh that Engine's command limits before inference publication.

**Rationale**: The target late-initialization contract uses measured prefill timing and owns the split outcome. Moving it back to the retained graph would retain disposable state and risk stale addresses.

**Remaining R-E**:

- R-E1: Exact internal binding update API for `runtime.setAneFfn(...)`.
- R-E2: Exception-safe late-split installation sequence.
- R-E3: ANE handoff and governor mutation authority on exception/cancellation paths.
- R-E4: Exact callback-seat retirement points for encoding failure before/after command-buffer commit.

These are explicitly not resolved by this research.

## 9. Design F — ModelResidency and Bootstrap

### Observed facts

- **O-F1**: The required lifetime relations are Process/control generation → retained RuntimeResources graph → disposable ModelResidency / RuntimeModel / Engine.
- **O-F2**: The required normal destruction order is Engine → RuntimeModel → ModelResidency; a cold private candidate destroys its candidate-owned retained graph last.
- **O-F3**: Warm recovery borrows the original retained graph; it must not construct a replacement Cache, KV pool or WriteBehind graph.
- **O-F4**: The target persistent namespace includes combined model-layout digest, KV format/layout, indexed KV and windowed-layer geometry, slot format, GDN cached int8 codes or exact representation, state-codec block format, auxiliary state, draft layout and sliding-window geometry, and RoPE scaling.
- **O-F5**: The target `readyEventFor` helper requires four arguments, including `uint32_t lanes`; active `startModelLess()` passes three.
- **O-F6**: `runtime/main.mm` configures `config.resources.lanes` from native arguments before creating the expensive residency.

### Decision D-F1 — Preserve lifetime relations and candidate order

**Decision**: Retain the lifetime relations and destruction order above. For a cold private candidate, destroy its candidate-owned retained graph last. Warm recovery borrows the original retained graph and does not construct a replacement Cache, KV pool or WriteBehind graph.

**Rationale**: Directly required by FR-B00, B04, B05 and B22. Any reverse order or graph reconstruction breaks the three-stratum contract.

### Decision D-F2 — Late ANE setup against the private RuntimeModel

**Decision**: Complete late ANE setup against the private RuntimeModel and matching Engine, then refresh that Engine's command limits before inference publication. Do not invent an internal binding update API or declare the seam closed.

**Rationale**: O-E4–O-E7 show a real conflict between target late initialization and the active merged member graph. The exact API and exception-safe sequence are external source-review items. Inventing them would violate Principle XII.

### Decision D-F3 — Model-less startup uses configured lanes

**Decision**: Use the validated configured lane capability for model-less startup. Verify consistency with the supported recovered execution configuration. Do not replace the static context ceiling with effective recovery capacity.

**Rationale**: `readyEventFor` requires a lane count before any residency exists; `runtime/main.mm` already configures lanes from native arguments. Using a fabricated or default lane count would make the one ReadyEvent untruthful.

**Remaining R-F1**: Exact validation that the configured lanes match the recovered execution configuration.

### Decision D-F4 — Preserve cache identity dimensions

**Decision**: Preserve every target persistent-namespace dimension listed in O-F4. Do not simplify cache identity to an application build string or revert to an older namespace formula. Distinguish retained-graph adoption compatibility from persistent-cache namespace compatibility; equal byte counts alone do not establish compatible state representation.

**Rationale**: FR-B04-05, FR-B15-03 and FR-B15-06 require format-aware identity. The target namespace is broader than the historical Battery identity.

**Remaining R-F2**: Exact target namespace formula and mapping to the retained graph, from external source review.

### Decision D-F5 — Adoption, recovery and Shutdown

**Decision**: Preserve private asynchronous recovery, serial worker ownership, move-only completion envelopes, rollback, separate worker-slot release notification, and revision-fenced owner adoption. Only the owner may publish effective context and reopen admission. Preserve the three AC-during-release cases: before destructive release, during committed release, and after physical detachment. Completed stale candidates must be reaped in the correct authority domain even when current intent is not eligible for recovery. Shutdown remains terminal; observer teardown precedes bootstrap destruction.

**Rationale**: Directly required by FR-B08, B10–B14 and B22. The ordering is the ownership proof, not an implementation preference.

**Alternatives considered**:

| Alternative | Why rejected |
|---|---|
| Combine publication and admission opening | Violates two-phase publication and the final revision fence. |
| Let the worker publish | Worker does not own lifecycle truth and may be stale. |
| Reap stale candidates on the lifecycle pump only when recovery is eligible | Retains weights or a cold graph on Battery. |
| Tear down observers after bootstrap | OS callbacks could outlive the lifecycle object they wake. |

**Remaining R-F3**: Exact stale-candidate queue/reaping API and worker-slot release notification shape.

## 10. Design G — Python, CLI and Swift

### Observed facts

- **O-G1**: The active `server/backend.py` consumes `event.capacity_tokens`, `event.prefix_tokens`, `event.state_source` and `event.lost_state`.
- **O-G2**: The codec and every constructor/fixture must supply the complete contract.
- **O-G3**: Process generation and lifecycle revision ordering are required; late prior-generation status, stale revisions and malformed effective context must be rejected.
- **O-G4**: Passive readiness and status must not invoke model startup or `wait_ready` as an implicit recovery mechanism.
- **O-G5**: The complete default-off `--pause-on-battery` option chain and accurate public help must be preserved; no second policy selector is added.
- **O-G6**: Target image requests, request-lifetime behavior, scoring, draft-tree support, prompt progress, status metrics, cancellation and response semantics must be preserved.
- **O-G7**: Swift locale tests must use explicit `en_US` and `de_DE` locales and literal expectations.

### Decision D-G — Preserve target serving semantics and complete the telemetry contract

**Decision**: Preserve target Python cache telemetry fields while retaining Battery per-request capacity evidence. Keep process generation and lifecycle revision ordering. Reject late prior-generation status, stale revisions and malformed effective context. Passive readiness/status must not invoke model startup or `wait_ready`. Preserve the default-off `--pause-on-battery` chain and public help without adding another selector. Preserve target image/request/scoring/draft/progress/status/cancellation/response semantics. Keep Swift locale tests explicit and literal.

**Rationale**: These are direct obligations of FR-B18, B19, B21-04, U01–U08 and the specification's public-option constraints. The Python layer is a fail-closed prefilter; native admission remains the final boundary.

**Alternatives considered**:

| Alternative | Why rejected |
|---|---|
| Poll `/status` aggressively or push lifecycle events | Violates passive, bounded-freshness contract. |
| Call `wait_ready()` when inference becomes false | The control generation is still alive; a second handshake is incorrect. |
| Add a second policy option for Battery behavior | Public surface is fixed; another selector would be a new product decision. |
| Compute Swift expectations through the production formatter | Makes the test tautological; explicit locales and literals are required. |

**Remaining R-G**:

- R-G1: Exact Python fixture/constructor inventory to update for the merged StartEvent.
- R-G2: Exact launcher/CLI/Swift files and currently installed test suites; the Plan lists only known touchpoints.
- R-G3: Final `swift test` availability and skip documentation on the operator host.

## 11. Test execution and review research

### Observed facts

- **O-T1**: `dev/Makefile` contains `RELEASE_VERSION ?= $(shell git describe --tags --always)`.
- **O-T2**: `dev/Makefile` defines `check: check-source check-native-engine check-python check-app`.
- **O-T3**: `check-source` invokes Git directly; its architecture-check dependency uses Git through `check_architecture.py`.
- **O-T4**: `test-python` depends on the production native target.
- **O-T5**: `build_identity.py` computes deterministic identity from runtime source files and build constants and does not require Git.
- **O-T6**: `TestRegistry.hpp` supports `--list` and `--filter`; a filtered run with zero executed tests fails.
- **O-T7**: The protocol binary dependencies are `runtime/engine/Protocol.cpp`, `dev/tests/engine/ProtocolPeer.cpp` and `dev/tests/engine/protocol_test.cpp`; it does not link the full engine library. Its target path under the default build directory is `build/engine-tests/protocol`.
- **O-T8**: The FD test target compiles actual `PowerSource.mm`, NativeRuntime and FdTransport with the host Metal stand-in.
- **O-T9**: The native loop binary contains wire, Battery, weights and memory test groups.
- **O-T10**: The captured project did not contain identified `slice-review` or `slice-close-hold` definitions.

### Decision D-T — Human-owned Git boundary and approved targeted execution

**Decision**: The human operator executes Git-dependent repository gates. The agent may execute only concrete targeted commands whose full invocation path is approved as Git-free. An unverified Make target is not automatically agent-safe; `make -n` is not a safe substitute. Do not alter build/architecture checks merely to avoid operator-owned Git, substitute a fake Git, mask failures or record unexecuted commands as passes.

**Rationale**: The interrupted rebase and existing build outputs make stale-binary acceptance unsafe. Make expansion can invoke Git indirectly. The operator owns rebase completion and repository Git state.

### Decision D-R — Independent review workflow resolved

**Decision**: Require external source-level review and a separate slice-review for every slice, followed by finding-scoped slice-close-hold after correction. Do not invent command names or assume the capabilities are globally unavailable.

**Rationale**: FR-GOV-08 requires both reviews and the post-correction gate, but the exact invocation mechanism was not found in the captured project. The operator has confirmed separate independent review sessions. The external reviewer supplies the review prompts and independently verifies source-level guarantees. The separate reviewer must not be the implementation agent continuing its own session. Findings closure is restricted to the correction delta and open findings.

**Remaining R-T**:

- R-T1: Exact Git-safe execution command matrix, including build commands for native test binaries and Python/Swift suites.
- R-T2: RESOLVED — separate independent review sessions; finding-scoped slice-close-hold after corrections.
- R-T3: Source-stability manifest procedure and archive format.
- R-T4: Operator-run full repository gate sequence and sanitizer/hardware checks.

## 12. Consolidated remaining external-review register

Current dispositions are recorded in the table; remaining owning-slice dependencies are not waivers or execution evidence.

| ID | Open item | Owner | Blocks |
|---|---|---|---|
| R-G0 | Recorded path-specific migration dispositions for 154 paths and exact capture identities | External reviewer | Closed at inventory level |
| R-S4 | Boundaries accepted; actual production-object link closure and independently runnable gates | External reviewer | S4a authorization |
| R-ANE | Accepted resolved-profile design; shared upstream cold-first startup and exclusive runway, profile reconstruction, live admission and late-split installation | External reviewer | S4b authorization |
| R-A1 | StartEvent layout/consumer compatibility confirmation | External reviewer | S1 |
| R-C1 | `refreshCommandLimits()` live-Engine access and ordering | External reviewer | S3 |
| R-C2 | StartEvent callback branch and published-capacity source | External reviewer | S3 |
| R-C3 | Model-less `readyEventFor` lane validation | External reviewer | S3/S4 |
| R-D1 | `FileRestore` span-copy and hash integration points | External reviewer | S4 |
| R-E1 | `runtime.setAneFfn` binding update API | External reviewer | S4 |
| R-F2 | Target persistent-namespace formula and retained-graph mapping | External reviewer | S4 |
| R-F3 | Stale-candidate reaping and worker-slot release API | External reviewer | S3/S4 |
| R-T1 | Exact Git-safe command matrix | External reviewer + operator | All execution |
| R-T2 | RESOLVED — independent review sessions confirmed; actual review execution remains mandatory per slice | External reviewer | Invocation mechanism closed |
| R-P | Physical configuration availability and representative coverage | Operator | S6, final acceptance |
| R-AS | Assertion dispositions for each slice before that slice closes; final cross-slice reconciliation including the historical 36 cases | External reviewer | Every affected slice, S6, Convergence |
| R-G0S | Six historical evidence identities verified and integrated | External reviewer | Closed at inventory level |

## 13. NEEDS CLARIFICATION status

No `NEEDS CLARIFICATION` marker remains in the Plan's Technical Context. The accepted Clarify decisions Q1 and Q2 are recorded in the specification and are not reopened. The items above are technical source-investigation, execution or acceptance dependencies; they are not product questions for an implementation agent.

## 14. Research conclusion

The supplied design supports a coherent planning direction:

- one coordinated wire contract that carries both capability sets;
- one retained cache/tier contract that carries both quota and retained-IO capabilities;
- complete forced-token ownership through deferral and replay;
- nullable Engine ownership with live-Engine command-limit refresh and truthful capacity;
- target cached-state staging with serialized-payload integrity;
- target submission accounting with the Battery callback seat;
- disposable-residency ownership of late ANE setup, with the binding API left open;
- target cache identity dimensions and truthful model-less readiness;
- passive Python/status behavior and the default-off public option chain;
- human-owned Git and reviewer-owned source/evidence gates.

None of these decisions is marked implemented, source-verified for the target tree, or accepted. The Plan and implementation remain on HOLD.


## 15. Independent Plan review — 2026-11-25

Status: HOLD. These source findings are verified; no implementation or
execution gate is claimed complete.

### PR-01 — Mandatory warm reuse

Corrected the initial Constitution Check: Q1 and FR-B15 require proven
compatible warm reuse, not merely the availability of cold recovery.

### PR-02 — Restore publication ordering

Target QwenState.cpp beginRestore reads into next(index).stateBase and
the window. On successful integrity verification, decode the cached
representation into running state when required, restore lengths,
then invoke committed(). Snapshot promotion is eligible only after
successful terminal completion. No preliminary length publication.

### PR-03 — Late ANE binding

Target Runtime.cpp:4745 implements Runtime::setAneFfn by assigning the
split pointer and recomputing command limits from runtime geometry and
split minimum rows. Target Engine.hpp:293 implements
refreshCommandLimits by passing model_.commandLimits() to the scheduler.

Historical RuntimeResources.mm:614-645 provides heap-stable Storage,
whose ReleasableMemory currently captures a fixed raw split pointer.

Target RuntimeResources.mm:633-636 instead resolves the split dynamically
through its owner. Apply that established callback pattern to stable
ModelResidency::Storage. ReleasableMemory must die before the split,
operators and model it borrows.

The candidate's own Engine, not the detached NativeRuntime's published
Engine slot, is the refresh target during private recovery.

### PR-04 — CRITICAL: startup runway is not recovery scratch

Historical finding: still binding for warm recovery. The final D01/D02 disposition below supersedes the request-free cold-first prescription only.

Target Runtime.cpp:4351 warmupPrefill creates a synthetic ModelRequest
and fills its page table with consecutive page IDs starting at zero.

Target KvPool.cpp:42-60 RunwayHold retains those page IDs. It does not
establish that the retained pages are empty, exclusively owned scratch,
or safe to overwrite.

Historical Bootstrap.mm buildCandidateOnWorker constructs a private model
and Engine without running the startup warmup procedure.

Therefore transplanting target startup requireWarmup or warmupPrefill
into warm recovery would be unsafe: the page IDs may belong to preserved
prefixes. The resource-domain lease does not make retained contents
disposable.

Required evidence: no synthetic recovery prompt; no access to retained
pages as scratch; unchanged populated retained contents and reuse
boundaries across preparation; valid calibration input; no pending
split left published; worker cancellation and candidate disposal proven.

A safe model-only recovery calibration path must be designed before Plan
acceptance. Do not delegate this decision to implementation.

### PR-05 — Metal partially built submissions

Target MetalBackend.mm:1933 and :2117 retain an unbuilt exception.
The first successfully encoded part may still commit at :2145,
with a completion handler. At :2174 the error is rethrown only after
construction of the local CommandTicket.

Do not conflate this path with an encoding exception before the final
handler is committed. A synchronous exception does not prove that
the outstanding completion or host-step descendant has retired.

Preserve the Battery callback-seat release after the actual completion
notification returns. Outstanding submissions and host-step witnesses
remain separate proofs. Final failure-path integration is still open.

### PR-06 — Assertion acceptance belongs to each slice

The final union audit is additional evidence, not permission to accept
earlier slices with unresolved migrated predicates.

### PR-07 — Native library test coupling

The Metal backend, handoff, writer-authority, Qwen state storage,
runtime-resources and bootstrap tests link the production engine library.
An execution subdivision of S4 cannot be accepted merely because an
individual translation unit compiles.

Final executable slice gates must be established without stale objects,
unapproved test omissions or an oversized implementation batch.


## 16. Operator decisions and additional source evidence (historical; see final D01/D02 disposition below)

The operator requires full preservation of both the historical Battery
contract and target-upstream capabilities. Implementation complexity does
not justify weakening either contract.

The historical prohibition on synthetic recovery prompts, preserved-prefix
replay and full-context warmup remains binding. No exception is approved.

R-T2 is resolved: every implementation slice receives external independent
source-level review and a separate independent slice-review session.
After findings correction, slice-close-hold examines only the correction
delta and remaining findings.

Additional verified ANE evidence:

- Target Bootstrap.mm obtains calibration input from the difference in
  RuntimeModel::telemetry().totalPrefillGpuSeconds before and after its
  maximum-row prefill, multiplied by 1000. This is GPU time, not elapsed
  wall time.
- The subsequent startup split warmup also uses KvPool::RunwayHold.
  Neither startup warmup is automatically safe for recovery.
- Runtime::withPrefillFfn exposes residency-owned FFN scratch buffers.
  It does not by itself provide equivalent mixer calibration timing.
- QwenTarget::addPrefill exposes lower-level command graph construction,
  but its sequences include explicit KV page-table and recurrent-state
  bindings. Its existence alone does not establish isolated model-only
  calibration.

PR-04 remains open pending a safe model-only calibration design.
PR-05, PR-07 and G0 remain open. No execution gate has been completed.


## Independent technical review disposition (2026-11-25; historical; see final D01/D02 disposition below)

Verdict: ACCEPT WITH SPECIFIC CORRECTIONS.

Retain the three strata and S1 → S2 → S3 → S4a → S4b → S5 → S6.
No product contract or gate is relaxed.

- S2: Preserve arrival order and live mask-wait ownership, including
  the active batch ticket; reject a deadline elapsed during the
  writer interval before replay. Preserve acquired source attribution
  across disk-to-RAM promotion and restored/discovered KV boundaries.

- S4a: Validate fallible restore predicates before logical publication
  or roll back on failure; preserve auxiliary and convolution regions,
  draft/window semantics and cached landing promotion.
  Destination-local failure must follow the unsuccessful-restore path,
  not invalidate the immutable source or fabricate lostState.

- S4a: Keep CallbackSeat for user notification; add independent backend
  handed-off-buffer and real driver-handler retirement accounting,
  including leading/held/dropped/abandoned buffers and host-runner tail.
  A watchdog terminal result is not retirement.
  S4b wires this witness into actual detach, handoff, private candidate
  preparation and reaping.

- S4b: Preserve automatic ANE calibration AND measured decode-step
  selection. Factor bounded workloads from upstream graph execution
  using private, memory-accounted scratch, not synthetic ModelRequest,
  user-prefix replay, startup runway or retained cache pages.
  ANE measures equivalent full prefill GPU time and prepares the
  installed split at minimum rows.
  Decode cost measurement preserves full cycle wall time, width/row
  classes, recall, stale detection and replacement, including cold-first
  absent tables. Preserve streamed-expert CostLine, explicit settings
  and legitimate upstream outcomes.

- S4b: Account for peak aligned scratch extent, private bindings,
  candidate arenas and split alongside the fixed retained graph under
  the governor and original config intent. Compare actual retained state
  layout and execution geometry before adoption; release scratch after
  its borrowers retire. Keep cancellation and retirement witnesses
  alive before Engine construction.

- S4a: Require a real per-binary production object/generated input/
  shader closure with original flags and full predicate execution.
  A full archive Make prerequisite is not itself a linker dependency.
  Candidate wiring and reaping predicates are owned by S4b.
  Full archive and ordinary repository gates remain mandatory.

Source anchors: Engine.cpp provideMask/tick/completeAdmission/
pollRestores; Runtime.cpp finishRestore, measureDecodeSteps and
warmupDecodeBatch; RuntimeResources.mm modelContext;
ModelFactory.cpp stepCostsKey; Bootstrap.mm requireWarmup;
MetalBackend.mm held/partial submission paths.

Exact hooks, fixtures, object closure and commands require
source-grounded preparation, not delegated design.

This records the review decisions, not implementation evidence.
G0 and the indispensable recovery workload/memory feasibility and
S4a executable-closure evidence remain pending; Plan/Tasks acceptance
and final G2 remain HOLD.


## Final technical design correction — resolved execution profile (updated by D01/D02)

This section and the current §12 register supersede all earlier open planning statuses, separate warm scratch proposals and repeat-startup calibration proposals. Earlier review entries are historical evidence, not outstanding Plan gates. In particular, the prior absolute ban on first-load internal requests and the alternate private binding workload in §§15–16 are superseded only by D01; the detailed adaptive-history export requirement is superseded by D02. G0 is recorded at inventory level; exact implementation and execution evidence remain mandatory at owning authorization and acceptance.

The previous proposal to allocate separate KV scratch during warm recovery is rejected. The existing runway is already charged to the serving KV pool; a new aligned Full extent can fail while free pages in partially occupied extents already support the workload. Leasing free pages alone cannot cover a completely occupied graph.

The independent reviewer confirmed that upstream performs stale StepCosts validation at initial startup, not on every in-process residency replacement. The reviewer also found a concrete auto-expert placement counterexample: RuntimeResources.mm:912 resamples live SSD room; StreamedMemoryPlan.cpp:138,249 can change the spill floor and expert placement; RuntimeResources.mm:1877-1881 does not compare expert load mode; Runtime.cpp:771-810 selects CostLine or StepCosts based on ExpertStore. ModelFactory.cpp:165-185 includes cap/floor and table sizing in the cost key. The accepted direction is therefore to preserve the actual resolved profile as an input to warm reconstruction.

Warm recovery is same-generation reconstruction, not a second startup. Under Owner authority after drain retain a CPU-only resolved execution profile and compact accepted calibration record. Keep original option intent separately from actual expert mode/cap/floor, streamed-table/PLE placement and bytes, spill and retained geometry, lanes, row/step classes, verify settings, activation mode, and model/device/build/layout compatibility. Supply the resolved profile before store and arena planning; do not perform a fresh automatic plan followed by a mismatch refusal. Apply live governor, disk, host and driver admission; compare actual layouts and geometry. Retain accepted StepCosts base tables and measured/unmeasured width dispositions independently of persistence success; preserve compatibility keys and initial-start recall/stale/remember/forget semantics. CostLine, StepCosts context fits, VerifyBudget and lookup acceptance statistics may restart from upstream initial values and relearn from eligible real serving cycles; preserve cost-selection mode and learning eligibility. Keep ANE accepted outcome (including NoGain), both shares and row thresholds, breaker parameters, pause deadline, pending probe and terminal-stop decisions. Recreate and verify the actual runnable split on private FFN/hidden buffers via upstream preparation with chunk timing off, bind and refresh the matching Engine; never publish pending or stale split state or revive a stopped split. Stale or rejected candidates cannot replace the accepted record. Warm preparation has no KV calibration scratch, extra extent, required free Full pages, capacity reduction, or eviction to fund calibration. If the original profile still fits, reconstruct it.

Cold-first AC has no accepted generation record. Reuse the existing bounded upstream `requireWarmup` sequence, including its actual memory audit and cleanup, recall/stale checks, optional-width outcomes, measured prefill/decode and late ANE minimum-row pass; share assembly at Bootstrap, not a second inference entry path. Do not call `RuntimeBootstrap::start` from recovery: use a local progress sink and the existing owner-only adoption/handshake fence. Carry the candidate warmup report only on successful adoption. Prove that the fresh private graph has no live or pending request/restore borrowers and that all runway pages used in each pass are exclusively owned Full scratch (including the post-audit reallocation); `RunwayHold` alone is not proof. Persistent adoption currently installs disk-backed blocks; verify no resident runway owner, or prepare before resident materialization/refuse. Temporary internal upstream requests are allowed only here and must not reach Engine/transport or publish cache entries; all entries retire and adopted user backing remains unchanged. Retain admission, cancellation and actual backend/ANE retirement even before an Engine exists and during exception cleanup. No preserved-user-prefix replay or full-context warmup; no warm startup calibration.

AneFfn.cpp:879,921 and AneFfnCalibration.hpp:206 support recreating and verifying the program while preserving the accepted decision and breaker state. No warm full-workload remeasurement is required for a compatible profile. This supersedes the earlier separate-scratch and repeat-startup proposals. Exact implementation and executable proof remain owning-slice obligations.
