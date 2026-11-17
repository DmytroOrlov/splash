# Feature Specification: Splash 1.7.3 Battery Warm-Recovery Parity Migration

**Feature Branch**: `004-upstream-173-battery-parity`

**Created**: 2026-11-25

**Status**: Draft — Implementation on HOLD

**Input**: User description: "Semantic migration of Battery warm recovery to Splash 1.7.3 (`d40c250f`), replaying Battery commit `88ddfcf8` from its historical baseline `d8af1054` (Splash 1.6.1) onto target `d40c250f` in an intentionally interrupted rebase, while preserving the complete Battery behavioral contract and every Splash 1.7.3 upstream capability, safety property and performance mechanism."

## Scope Statement

This specification defines a **semantic migration**, not a new Battery feature, a redesign of Battery, or a conflict-resolution patch. The Battery behavioral contract is already established by:

- `specs/001-battery-aware-suspension/spec.md` — the accepted behavior contract (`FR-001…FR-026`, `SC-001…SC-012`);
- `specs/002-pause-on-battery-flag/spec.md` — the public default-off opt-in gate (`FR-001…FR-015`, `SC-001…SC-008`, status **Reopened / Not Accepted**);
- `specs/003-upstream-battery-parity/spec.md` — the first upstream-parity migration contract (`FR-001…FR-032`, `SC-001…SC-012`) and its accepted evidence;
- `contracts/battery-88ddfcf8.md` — the complete verbatim Battery commit message that is the authoritative minimum statement of the Battery behavioral guarantees, prohibited shortcuts, ownership relations and race outcomes.

The accepted behavioral requirements and prohibitions in those sources are binding by incorporation, including the public opt-in chain and its negative assertions. Historical acceptance decisions remain unchanged. Prior test results are regression evidence, not current validation. No inherited obligation may be silently weakened. Their detailed contents have **not** been independently reconciled against Splash 1.7.3 by this invocation. This specification does not modify, reopen or reinterpret `001`, `002` or `003`. What it defines is the **second migration obligation**: the established Battery warm-recovery contract must be re-established on Splash 1.7.3 without regressing any 1.7.3 capability.

Operator-approved Strategy B (D01–D05, 2026-11-26) governs only the remaining migration; see `evidence/strategy-b-decisions.md`. Historical contracts and accepted S1–S4a evidence remain unchanged. D01 permits bounded upstream internal startup requests exclusively on the private first-load graph on AC, with proven exclusive scratch for every pass, no writes to adopted user backing, no externally visible synthetic request, no surviving temporary entries, no user-prefix replay, and retirement before release. Populated warm recovery never runs startup warmup or allocates calibration KV scratch. D02 retains resolved placement, accepted base calibration and ANE operating/safety decisions; adaptive fits may restart and relearn through ordinary serving. D03 preserves wire v17, native status and Swift opt-in while consolidating Python readiness and removing only the optional `SPLASH_START_EVIDENCE` trace. D04 permits shared evidence and proven equivalent gate accounting, not omission of distinct assertions or gates; D05 requires measured architecture compliance and separate approval of any bounded allowance.

The objective is the intersection of two behavior sets, subject only to the above explicit scoped decisions:

1. the complete Battery behavioral contract, including its prohibited simplifications and its physical warm-recovery outcome; and
2. the target upstream's supported models, loaders, weight formats, draft-tree decoding, prompt lookup, KV/state retention, checkpointing, pinned window tails, pipelined ANE prefill, concurrency, telemetry, protocol capabilities, memory-management paths and test assertions.

Neither branch wins wholesale. A clean mechanical merge, a successful compilation, a preserved symbol name, a preserved test name, or a passing historical test count does **not** prove that intersection.

### Captured Baseline

The following facts are observations of the captured baseline supplied for this migration. They are not assertions about subsequent worktree changes or completed conflict resolution.

| Item | Captured value |
|------|----------------|
| Common ancestor | `d8af1054aab0f97de21d043e01aa98af3754f10e` (Splash 1.6.1) |
| Local Spec Kit commit | `7ce3469396c820bb2b101f0b6c388f5ece3d0411` |
| Battery commit being replayed | `88ddfcf83b4742f5e5aa5d85058d6df96c618ac8` |
| Target upstream | `d40c250ff248938edebdb91fb6124514e32daeaa` (Splash 1.7.3) |
| Active-rebase snapshot HEAD | `d4f5773f5997e0a5a35ce2415a617dd676d740c3` (after replay of the Spec Kit commit) |
| Changed paths in the active snapshot | 154 |
| Unmerged paths | 34 |
| Conflict-stage records | 102 |
| Other changed paths | 120 |
| Pre-rebase inventory overlap | 104 paths relative to the Battery commit's parent; this is **not** a textual-conflict count |

The 120 other changed paths are not thereby semantically validated. The active textual conflict inventory is reproduced in Appendix B of the invocation input; it is a starting inventory, not an exhaustive semantic-conflict map.

### Authority and Compatibility Rules

- Historical protocol version numbers, schema numbers, older API names, test counts, manifest counts and measured durations are **historical context or evidence**, not automatically current requirements. The actual Battery conflict stage records protocol v14 and status schema v8; the actual target upstream conflict stage records protocol v16 and status schema v8. No historical numbering is restored by this specification.
- A coordinated, compatible merged wire contract is required. An exact new protocol version and field layout are **not approved** at Specify. The merged contract must preserve both capability sets and must keep the current 16-byte frame header and the target stage's status-schema capabilities.
- If a historical implementation mechanism conflicts with a changed upstream mechanism, the **behavioral invariant** is retained and the compatibility question is recorded. A guarantee is not discarded, one side is not silently chosen, and an obsolete symbol name is not treated as mandatory architecture.
- Historical evidence is evidence of prior acceptance only. It is not evidence that this migration passes.
- No concrete architectural solution, ownership implementation, protocol number, field layout or delivery-slice boundary is selected by this specification.

### This Invocation's Boundary

The repository is in an intentionally interrupted rebase. Only the human operator may execute Git commands, including read-only commands. During artifact authoring, this invocation:

- does not invoke Git directly or indirectly through scripts, hooks, wrappers or helpers;
- does not create a branch, switch HEAD, change the index, stage files, continue or abort the rebase, or resolve conflicts;
- does not run the previously proposed wire-resolution script;
- writes only inside `specs/004-upstream-173-battery-parity/`;
- does not modify production sources, tests, build infrastructure, or `specs/001`…`specs/003`;
- does not run Clarify, Plan, Tasks, Analyze, Implement, slice-review or Convergence.

Implementation remains on **HOLD**.

## Clarifications

### Session 2026-11-25

- Q: What retention scope applies to the new upstream state mechanisms across Battery suspension? → A: Preserve every retained-state mechanism's upstream lifetime, compatibility, retirement, eviction, reclaim and reuse semantics. Battery itself introduces no additional invalidation policy. Compatible retained state must be reused; correct cold fallback is allowed only when state is genuinely unavailable, invalid, incompatible, unsafe or normally evicted. Every materially distinct mechanism requires deterministic positive and negative evidence.
- Q: What physical warm-recovery validation coverage is required across model families and weight formats? → A: Use a representative Apple Silicon matrix covering materially distinct retention and recovery mechanisms, including GDN/composite-state reuse and windowed-KV/state-tail behavior. Preserve all applicable deterministic correctness and regression obligations for the remaining supported families, formats and execution paths.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Operators who did not opt in see an untouched Splash 1.7.3 (Priority: P1)

As a Splash operator who does not enable Battery suspension, I want the migrated tree to behave exactly like Splash 1.7.3: every new model, loader and weight format; draft-tree decoding and prompt lookup; pipelined ANE prefill; the 1–8 concurrency limit; new KV/state retention and telemetry; ordinary startup, serving, memory-pressure handling and shutdown. No Battery lifecycle may participate.

**Why this priority**: A parity migration that changes default behavior is a regression. The public opt-in is default-off, so the disabled path is the primary guard for every upstream user.

**Independent Test**: Run the 1.7.3 upstream suites and the disabled-mode evidence on the migrated tree with `--pause-on-battery` absent, under fake Battery, AC and Unknown initial power, and compare startup, admission, memory-pressure/reclaim, thermal, idle-release, ANE and cache behavior with the 1.7.3 baseline. No Battery observer or initial power sample may be started merely to ignore it.

**Acceptance Scenarios**:

1. **Given** the opt-in is absent and initial power is fake Battery or Unknown, **When** serving starts, **Then** ordinary 1.7.3 full startup occurs, including the selected model/loader, draft behaviour, ANE path, concurrency default and inference admission; zero Battery-specific lifecycle or status transition occurs (`FR-B09-05`, `FR-B09-06`, `FR-U01-01`…`FR-U08-01`).
2. **Given** ordinary serving is active, **When** fake Battery then AC observations arrive, **Then** admission closure, residency release, recovery and Battery-specific status transitions all occur zero times, while unrelated memory-pressure, reclaim, thermal, idle-release, ANE and cache behavior remains unchanged (`FR-B09-06`, `FR-B21-01`, `NFR-006`).
3. **Given** the opt-in is absent, **When** power-machinery startup is observed, **Then** no Battery observer is created or started and no initial power sample is taken merely to ignore it (`FR-B09-05`).
4. **Given** the 1.7.3 upstream-only suites, **When** they run on the migrated tree with Battery disabled, **Then** every upstream assertion passes, including negative assertions, boundary conditions and concurrency ordering (`FR-U01-02`…`FR-U08-02`, `FR-B21-01`).

---

### User Story 2 - Opted-in operator gets one-generation warm recovery on 1.7.3 (Priority: P1)

As a Splash operator who opts into Battery suspension, I want the 1.7.3 tree to deliver the established Battery outcome: on Battery the expensive model residency is released while the long-lived process and useful retained Cache/KV/state/WriteBehind graph survive; on AC the disposable residency is rebuilt in the same process generation; control traffic remains available; and a compatible request actually reuses the retained prefix and its corresponding state instead of replaying it.

**Why this priority**: This is the entire value of the migration. Structural survival without actual reuse, or a child restart that reconstructs similar objects, is a failure even if serving eventually works.

**Independent Test**: Drive the deterministic power, startup and status seams through repeated AC → Battery → AC cycles, then prove actual token-level prefix/state reuse across two serving instances sharing one retained graph, and confirm the outcome on physical Apple Silicon.

**Acceptance Scenarios**:

1. **Given** the migrated tree is serving on AC with inference ready, **When** Battery is observed, **Then** native admission closes before draining, work admitted before closure reaches its normal completion or cancellation boundary, both independent drain barriers are proven, residency is released, and the retained graph remains (`FR-B06-01`…`FR-B06-05`, `FR-B07-01`…`FR-B07-04`, `FR-B08-03`).
2. **Given** the tree is suspended, **When** status, health, metrics, model metadata and readiness surfaces are read, **Then** control readiness remains true while inference readiness is false, the reads are passive, and no residency is restored (`FR-B02-01`…`FR-B02-05`, `FR-B19-01`, `FR-B20-01`…`FR-B20-05`).
3. **Given** the tree is suspended, **When** AC is observed, **Then** a private candidate is built off the safe-point thread, only the native owner publishes it in two phases, admission opens only after the final fence, the native process generation is unchanged, and exactly one ReadyEvent exists for that generation (`FR-B01-01`…`FR-B01-05`, `FR-B10-01`…`FR-B10-05`, `FR-B12-01`…`FR-B12-06`).
4. **Given** more than one Battery → AC cycle, **When** each recovery completes, **Then** the same generation survives, no residency accumulates or leaks, and the retained Cache/KV/StateCache/WriteBehind/resource-domain identities remain the same (`FR-B01-02`, `FR-B15-01`…`FR-B15-06`).
5. **Given** a populated warm graph and a compatible request whose prefix was warmed before suspension, **When** recovery completes and the request is served again, **Then** the matching retained KV prefix and CompositeState/GDN/draft boundary are reused, only the uncached suffix is prefilled, and no preserved-prefix replay, synthetic recovery prompt or full-context warmup occurs (`FR-B15-03`…`FR-B15-06`).

---

### User Story 3 - Protocol clients and draft-tree masks keep both capability sets (Priority: P1)

As a client or mask consumer, I want the merged wire contract to preserve 1.7.3's StartEvent prefix/state telemetry, ReadyEvent capabilities, image spans, usage fields and status schema **and** the Battery per-request effective-capacity telemetry. Draft-tree masks must carry their forced tokens through every path, including deferred writer-interval processing.

**Why this priority**: Dropping either telemetry set breaks a consumer. Dropping forced tokens changes draft-tree mask semantics and can silently corrupt generation. A merged contract that only compiles is not a merged contract.

**Independent Test**: Exercise native and Python codecs against shared golden vectors; send non-empty forced-token mask responses through admission, Engine, deferred writer masks and replay; validate capacity, prefix/state telemetry, malformed frames and incompatible versions. Compare native and Python decoding of the same bytes.

**Acceptance Scenarios**:

1. **Given** a served request, **When** its StartEvent is decoded, **Then** it carries the upstream matched-prefix, prefix-token, state-source and lost-state telemetry **and** the Battery per-request effective capacity, with native and Python codecs agreeing on the same bytes (`FR-B03-09`, `FR-E01-01`, `FR-E01-02`).
2. **Given** a draft-tree mask response with non-empty forced tokens, **When** it passes through native admission, Engine execution and the Battery deferred-writer-mask path, **Then** the complete mask response, including forced tokens, is delivered and replayed; a negative assertion detects any dropped forced token (`FR-E02-01`…`FR-E02-03`, `FR-E03-01`…`FR-E03-03`, `FR-U08-01`).
3. **Given** malformed, over-capacity, truncated or invalid-enum payloads and an incompatible protocol version, **When** they are decoded, **Then** the contract fails closed with the correct request-scoped or fatal classification, and capacity telemetry is never silently lost or fabricated (`FR-B03-06`, `FR-B03-08`, `FR-B03-09`, `FR-E01-04`).
4. **Given** usage and status telemetry, **When** it is read during and after recovery, **Then** prefix/state fields reflect the actual cache/restore outcome, capacity belongs to the Engine that served the request, and the read remains passive (`FR-B03-10`, `FR-B20-01`, `FR-B20-05`).

---

### User Story 4 - New upstream capabilities survive the migration and work under Battery (Priority: P1)

As an upstream capability owner, I want every 1.7.3 capability group — quoted control tokens, memory-wall decoding, SSD cache accounting, draft trees with prompt lookup, cost-selected steps, int8 cached GDN states, pipelined ANE prefill, concurrency 1–8, shared-prompt-head state, int8 MoE prefill, Inkling-2-Mini with its draft and vision, head checkpoints, retained long-reply state, Q8_0 int8 prefill, M5 one-lane starts, and long-conversation window-tail reclamation — to remain present and correct on the migrated tree, both with Battery disabled and across Battery suspension/recovery.

**Why this priority**: These are the capabilities the new upstream contributes. A Battery migration that silently disables one to make suspension easier has not preserved the intersection.

**Independent Test**: Run the 1.7.3 upstream assertion sets for each capability group, add deterministic interaction coverage where Battery touches the capability, and verify on physical Apple Silicon that suspension does not corrupt the capability or its retained state.

**Acceptance Scenarios**:

1. **Given** each supported model family, loader and weight format in the 1.7.3 matrix, **When** it loads and serves, **Then** the family's supported formats, draft, vision (where applicable), tokenizer and context behavior match 1.7.3 (`FR-U01-01`, `FR-U04-01`, `FR-U05-01`).
2. **Given** draft-tree decoding and prompt lookup, **When** decode cycles run with masks and non-empty forced tokens, **Then** tree verification, lookup proposals, cost-selected rows and sampling exactness are preserved, and no Battery path bypasses or narrows them (`FR-U02-01`, `FR-U02-02`, `FR-U08-01`, `FR-E02-01`).
3. **Given** pipelined ANE prefill and concurrency 1–8, **When** serving and suspending, **Then** the pipelined execution path, the configured lane count, resource authority and memory-management paths remain intact, and neither is serialized or bypassed by Battery (`FR-U03-01`, `FR-U03-02`).
4. **Given** Inkling-2-Mini GGUF, release and MLX conversions, including images, **When** they load and serve on supported Macs, **Then** text, vision, draft and 24 GB configurations behave as upstream, and no migration path forces text-only or loses the vision tower (`FR-U04-01`, `FR-U05-01`, `FR-U05-02`).
5. **Given** long conversations on Inkling-2-Mini or Flint with window tails pinned by cached states, **When** memory is reclaimed or a lane resumes, **Then** the lane takes back the tails its states pin and the conversation reaches the context limit instead of failing early with `capacity_exhausted` (`FR-U07-01`, `FR-U07-02`).
6. **Given** Battery is enabled, **When** suspension and recovery run around any of these capabilities, **Then** the capability remains functional afterward, retained state that survives the ordinary upstream lifetime, retirement, eviction and reclaim policies and is compatible is reused rather than discarded, and cold fallback occurs only when that state is genuinely unavailable, invalid, incompatible, unsafe or normally evicted — never merely because Battery suspension occurred — with no capability silently downgraded and no retained-state mechanism categorically excluded (`FR-B15-01`…`FR-B15-06`, `FR-U01-01`…`FR-U08-02`).

---

### User Story 5 - Warm state, restore and persistence remain transactional (Priority: P1)

As an operator whose conversations rely on retained state, I want recovery to reuse only state whose safety and compatibility are proven; a failed restore to publish nothing partial; a failed destination to leave the immutable source retryable; and a pending asynchronous offload never to be obtainable or published as warm state before its write succeeds.

**Why this priority**: Warm recovery is subordinate to correctness. Publishing partial state, discarding a retryable source, or handing out a pending offload corrupts the very state the feature promises to preserve.

**Independent Test**: Populate warm state, force corrupt payload, cancellation, failed IO, verification failure, destination failure and pending-offload failure; observe destination publication, source retryability, KV boundary, lost-state reporting and cold fallback. Then run two populated recovery cycles and verify reuse and identity.

**Acceptance Scenarios**:

1. **Given** two populated warm-recovery cycles, **When** compatible requests resume, **Then** the same retained identities are reused, the matching KV prefix and CompositeState/GDN/draft boundary are used, and only the uncached suffix is prefilled (`FR-B15-01`…`FR-B15-03`).
2. **Given** a retained disk state and a destination restore failure, **When** the failure is handled, **Then** no partial destination state is published, the request may go cold, and the immutable source remains available for a later attempt unless the source itself is proven invalid (`FR-B16-01`…`FR-B16-06`).
3. **Given** an asynchronous offload still writing, **When** a lookup asks for reusable state, **Then** the pending object is not obtainable as a reusable lease and is not published, while its ownership, quota/accounting and completion processing remain intact (`FR-B17-01`, `FR-B17-02`, `FR-B17-04`).
4. **Given** a pending write that fails, **When** a later lookup runs, **Then** the failed disk publication is discarded, the matching KV boundary remains, `lostState` is reported truthfully, cold fallback succeeds, and the original valid source and retry path are not corrupted (`FR-B17-03`).
5. **Given** due and not-yet-due durable-state work during suspension, **When** the native owner or the residency worker holds authority, **Then** the work executes or is deferred without loss, re-timing or reordering, and clean-shutdown flush behavior remains as upstream (`FR-B17-05`).

---

### User Story 6 - Lifecycle races and Shutdown end truthfully (Priority: P1)

As an operator, when recovery is refused, fails, goes stale, races a newer AC observation or races Shutdown, I want the server to end in a state that matches physical reality: no half-published residency, no leaked candidate, no admission on destroyed objects, no stale publication, and a terminal Shutdown.

**Why this priority**: These are the ownership and race boundaries the historical contract exists to protect. A second ReadyEvent is fatal to the protocol; admission on a destroyed Engine is a correctness failure; a stale candidate can retain a whole cold graph on Battery.

**Independent Test**: Force each branch: AC before destructive disposal, AC during disposal, AC after committed release but before stale Suspend publication, Shutdown during drain/suspend/recover, stale candidate completion on Battery, refused adoption, over-ceiling context, and cancelled restore ticket. Observe authority, admission, destruction order, publication and terminal state.

**Acceptance Scenarios**:

1. **Given** Battery has closed admission and entered Draining but destructive disposal has not begun, **When** AC arrives, **Then** the drain is cancelled, the existing admission is reopened, the exact published Engine/RuntimeModel/graph remain intact, and no needless destroy/reload occurs (`FR-B13-01`, `FR-B13-02`, `FR-B13-06`).
2. **Given** destructive disposal has started without a complete receipt, **When** AC arrives, **Then** admission stays closed, the worker outcome is reconciled, and the Engine under destruction is not reused (`FR-B13-03`, `FR-B13-06`).
3. **Given** release has committed physical detachment but the stale Suspend-complete publication has not happened, **When** AC arrives, **Then** the stale publication is rejected, the state is reconciled as model-less Suspended, and ordinary revision-fenced recovery rebuilds around the retained graph without reopening admission on destroyed objects or stranding the newer AC in Draining (`FR-B13-04`, `FR-B13-05`).
4. **Given** Shutdown during draining, suspended or recovering, **When** teardown runs, **Then** Shutdown is terminal, later power observations cannot reopen it, stale candidates cannot override it, and observer teardown precedes Bootstrap teardown (`FR-B14-01`…`FR-B14-04`).
5. **Given** a completed stale candidate on Battery, **When** lifecycle eligibility is reported, **Then** the candidate is reaped before eligibility returns, outside lifecycle locks, with the correct graph authority and destruction order (`FR-B11-04`…`FR-B11-07`).
6. **Given** a refused or failed adoption, **When** the candidate is abandoned, **Then** transferred resources roll back into the private candidate before destruction, no live component borrows destroyed or half-published state, and a later valid recovery remains possible (`FR-B05-06`, `FR-B05-07`, `FR-B12-04`).

---

### User Story 7 - The migration is auditable and cannot close without evidence (Priority: P2)

As a migration reviewer or release owner, I want a complete accounting of every changed path and semantic incompatibility, assertion-level preservation of both test unions, dependency-coherent implementation slices, independent source and slice reviews, mandatory Analyze and Convergence gates, all applicable repository gates, new physical Apple Silicon evidence, and explicit human approval for any exception. I want each implementation slice and final acceptance to be gated by the evidence appropriate to its phase.

**Why this priority**: The migration's correctness claim is only as strong as its evidence. A passing binary, a preserved test name, a historical count or a clean merge is not sufficient proof of the intersection.

**Independent Test**: Audit the ledgers, the coverage rows, the slice gates and the archived evidence. Verify that every finding has a source-grounded disposition, every skipped gate has explicit human approval, and no HOLD or finding is closed without sufficient evidence.

**Acceptance Scenarios**:

1. **Given** the captured baseline, **When** the migration inventory is produced, **Then** all 154 changed paths and relevant unchanged/upstream-only dependencies are accounted for, all 34 unmerged paths and 102 conflict-stage records are dispositioned, and automatically merged files have explicit semantic verification rather than being assumed compatible (`FR-GOV-01`, `FR-GOV-02`).
2. **Given** the Battery and upstream requirements, **When** coverage is reviewed, **Then** every `B00…B22`, `U01…U08` and `E01…E03` category has stable requirement IDs, positive and negative observations, and an acceptance/evidence method; no row relies on "warm recovery" or "tests pass" alone (`FR-GOV-03`, `FR-GOV-04`).
3. **Given** the two test unions, **When** they are reconciled, **Then** preservation is demonstrated at assertion level, including negative and boundary predicates, and every changed contract has a source-grounded rationale and replacement assertions (`FR-B21-01`…`FR-B21-03`, `FR-GOV-04`).
4. **Given** implementation planning, **When** slices are defined, **Then** each slice has scope, dependencies, verified source evidence, a directly executable first edit, concrete assertions, targeted tests, an external source-level review and a separate slice-review, with explicit HOLD and findings-resolution criteria (`FR-GOV-06`, `FR-GOV-08`).
5. **Given** implementation is proposed, **When** gates are checked, **Then** Analyze has passed before implementation, Convergence passes afterward, all applicable repository gates pass with actual exit codes and source stability, and physical Apple Silicon validation establishes actual release and reuse (`FR-GOV-07`, `FR-GOV-09`, `FR-GOV-10`).
6. **Given** any skipped gate, exception or reduced acceptance requirement, **When** it is proposed, **Then** explicit human approval is recorded with scope and rationale; a skipped gate is never reported as a pass, and no finding or HOLD is closed without sufficient evidence (`FR-GOV-11`, `FR-GOV-13`).

### Edge Cases

- **Repeated identical power observations**: harmless; no contradictory lifecycle state and no additional ReadyEvent (`FR-B01-01`, `FR-B09-01`).
- **Unknown power**: fails closed; never authorizes recovery or native inference admission (`FR-B09-04`).
- **Battery while an admitted restore ticket is draining**: no premature terminal event; exactly one cancelled DoneEvent after the ticket drains (`FR-B06-05`).
- **AC before destructive disposal**: cancels the drain and reopens existing admission; no destroy/reload (`FR-B13-02`).
- **AC during destructive disposal without a complete receipt**: admission stays closed; the worker outcome is reconciled (`FR-B13-03`).
- **AC after committed release but before stale Suspend publication**: stale publication rejected; model-less Suspended; ordinary recovery (`FR-B13-04`).
- **Shutdown during any phase**: terminal; no later power observation or completed candidate reopens it (`FR-B14-01`, `FR-B14-02`).
- **Stale candidate completes on Battery**: reaped before eligibility returns; no retained cold graph or weights on Battery (`FR-B11-01`…`FR-B11-07`).
- **Adoption refused or fails**: transactional rollback into the private candidate; no Borrower of destroyed or half-published state (`FR-B05-06`).
- **Recovered Engine context exceeds the immutable shell ceiling**: rejected without opening admission; resources reaped; later valid AC may succeed in the same generation (`FR-B05-07`).
- **Cancelled restore before terminal commit**: prevents publication; a destination failure may go cold while the source stays retryable (`FR-B16-02`, `FR-B16-05`).
- **Pending asynchronous offload in flight**: not obtainable as reusable state; failed write leaves the KV boundary and reports `lostState` truthfully (`FR-B17-01`, `FR-B17-03`).
- **A retained state's compatibility with 1.7.3 cannot be proven**: cold recovery is used and remains correct; the source is not corrupted (`FR-B15-01`, `FR-B16-01`).
- **New 1.7.x state formats or cache namespaces differ from the retained source**: fail closed to cold recovery; no structural retention without actual reuse (`FR-B15-06`, `FR-U02-01`).
- **Concurrency lanes, ANE pipeline or draft-tree work in flight at suspension**: both drain barriers and callback/descendant retirement must cover them; no sleep-based proof (`FR-B07-01`, `FR-B08-03`).
- **Window tails pinned by cached states during long-conversation reclamation**: the lane takes back the tails its states pin; no premature `capacity_exhausted` (`FR-U07-01`).
- **Head checkpoint or long-reply state captured near suspension**: either survives with proven compatibility or falls back cold; no pending publication (`FR-B16-02`, `FR-B17-01`).
- **Mask response with zero forced tokens**: valid; the merged path must not require a non-empty forced array or confuse empty with absent (`FR-E02-01`).
- **Mask response with malformed, oversized or truncated forced tokens**: fail closed; no partial mask delivery (`FR-E01-04`, `FR-E03-01`).
- **Protocol version mismatch**: incompatible peers fail closed with the correct classification; no silent downgrade or partial decode (`FR-E01-04`).
- **Model-less generation with 1.7.3 ReadyEvent fields**: the single ReadyEvent remains truthful; model-derived fields are not fabricated and model-independent fields remain available (`FR-B03-01`, `FR-B20-03`).
- **Battery disabled with new models, ANE, concurrency and telemetry**: ordinary 1.7.3 behavior; zero Battery transitions (`FR-B09-06`).
- **A Spec Kit step would invoke Git**: it is a blocker; the operator executes it. No agent bypass (`FR-GOV-12`, `FR-GOV-14`).

## Requirements *(mandatory)*

Requirement IDs are namespaced by the coverage category. They are stable, individually testable units. Every requirement is mapped to a row in `contracts/coverage.md`; a category reference does not replace an individual requirement.

### Functional Requirements

#### Battery Contract Requirements (B00–B22)

##### B00 — Ownership hierarchy and prohibited simplifications

- **FR-B00-01**: The three-stratum lifetime hierarchy MUST hold: the control/process generation outlives the retained Cache/KV/state graph, which outlives the disposable ModelResidency + RuntimeModel + Engine. Battery removes only the last stratum; AC rebuilds only that stratum around the retained graph in the same native generation.
- **FR-B00-02**: The retained stratum MUST include the Cache/KV/state backing and pending WriteBehind persistence intent. Recovery MUST NOT rebuild Cache, KV/state backing or their identities.
- **FR-B00-03**: Battery suspension MUST NOT restart or replace the child process and MUST NOT create a new process generation.
- **FR-B00-04**: Battery suspension MUST NOT destroy all RuntimeResources, and warm recovery MUST NOT reconstruct the retained base graph.
- **FR-B00-05**: ModelResidency MUST remain outside the permanent retained base graph, and Engine MUST NOT remain permanently embedded in NativeRuntime.
- **FR-B00-06**: ReadyEvent MUST NOT be treated as current inference readiness, and recovery MUST NOT replay the preserved user prefix.

##### B01 — Process generation and inference lifecycle

- **FR-B01-01**: There MUST be exactly one ReadyEvent per process generation, not one per Engine publication. Only an actual child failure may create a new process generation and therefore a new ReadyEvent.
- **FR-B01-02**: The native process and FdTransport MUST remain alive across intentional AC → Battery → AC transitions, including repeated cycles. `inference_ready` MAY transition true → false → true many times inside one generation without another ReadyEvent.
- **FR-B01-03**: ReadyEvent MUST mean that the protocol/control shell exists. It MUST NOT imply that an Engine, RuntimeModel, ModelResidency or inference-ready model is currently resident.
- **FR-B01-04**: Process-local retained identity, including SlotFile-owned backing/workers and scratch/process-local state, MUST survive the suspension boundary. It MUST NOT be reconstructed by starting a new child with similar values.
- **FR-B01-05**: No second "recovery ready" handshake MAY be introduced. Dynamic lifecycle state MUST belong to status, not to the one-shot generation handshake.

##### B02 — Control readiness and inference readiness

- **FR-B02-01**: A model-less native process MUST be able to be control-ready while inference-ready is false.
- **FR-B02-02**: Status, health, metrics, model metadata and other control-plane requests MUST remain observable while model residency is absent.
- **FR-B02-03**: Process alive, `control_ready`, `inference_ready` and `model_resident` MUST remain distinct concepts and MUST NOT be collapsed into one boolean or one lifecycle string.
- **FR-B02-04**: Reading `/ready`, `/status`, `/health`, `/metrics` or `/v1/models` while suspended MUST NOT load weights, recreate RuntimeResources, publish an Engine, call `wait_ready()`, replace the process, or otherwise make inference available as a side effect.
- **FR-B02-05**: Status/readiness inspection MUST remain passive: no read may restore residency, refresh inference implicitly, or change lifecycle state.

##### B03 — Static ReadyEvent and dynamic context values

- **FR-B03-01**: `ReadyEvent.maxContextTokens` MUST be the static configured/pre-residency capability ceiling for the process generation. It MUST exist before the recovered Engine, MUST NOT change when recovery resolves a smaller memory-plan context, and MUST remain one-shot.
- **FR-B03-02**: `/v1/models` MUST report the static configured capability, not the momentary serving limit.
- **FR-B03-03**: `lifecycle/status effective_context_tokens` MUST be the current authoritative serving context. An inference-ready status MUST be invalid unless this value is present, positive, within the configured ceiling, and agrees with the live Engine.
- **FR-B03-04**: `StartEvent` per-request capacity telemetry MUST follow the currently published Engine, not the historical ReadyEvent ceiling. Engine adoption MUST update the request-telemetry context only after that exact Engine is successfully published. D03 retires only the optional JSONL trace; actual native/wire attribution remains mandatory.
- **FR-B03-05**: The implementation MUST NOT make ReadyEvent dynamic, emit another ReadyEvent after recovery, derive effective context from historical startup/warmup data, or use the static model capability as the current request limit.
- **FR-B03-06**: Malformed or internally inconsistent inference-ready context data MUST fail closed rather than fall back to a plausible-looking older value.
- **FR-B03-07**: Wire framing and status schemas MUST remain separate compatibility axes. The merged contract MUST keep the current 16-byte frame header and MUST NOT regress the target stage's status-schema capabilities (status schema v8 at the captured target stage). Historical v7 framing, a 24-byte header, removed event fields or older schema numbers MUST NOT be restored merely because the historical artifact records them.
- **FR-B03-08**: Capacity refusals MUST be request-scoped nonretryable ErrorEvents, not the retired CapacityExhaustedEvent.
- **FR-B03-09**: The merged StartEvent contract MUST carry both the upstream cache/prefix/state telemetry (matched prompt tokens, prefix tokens, state source, lost state) and the Battery per-request effective capacity, with coordinated native/Python codecs, peers and fixtures; invalid data MUST be rejected and incompatible versions handled.
- **FR-B03-10**: Per-request capacity and prefix/state telemetry MUST be truthfully attributed: capacity MUST belong to the Engine that served the request, and prefix/state fields MUST reflect the actual cache/restore outcome. Missing measurements MUST be absence, not zero or a fabricated value.

##### B04 — Ownership split

- **FR-B04-01**: The retained base graph MUST retain the backend, memory governor, Cache/StateCache, KV pool/tier/backing, StateStorage and SlotFiles, SSD readers and directory state, and pending WriteBehind persistence work.
- **FR-B04-02**: The disposable ModelResidency MUST own the loaded model/weight images, streamed stores, execution bindings and optional ANE residency, and MUST remain movable out of the retained base graph.
- **FR-B04-03**: RuntimeModel and Engine MUST borrow the disposable stratum while serving. The normal suspended destruction order MUST be Engine → RuntimeModel → ModelResidency, with the retained Cache/KV/state graph still alive.
- **FR-B04-04**: The disposable ModelResidency MUST NOT be put back inside the permanent retained lifetime, and warm recovery MUST NOT reconstruct the retained base.
- **FR-B04-05**: Persistent cache identity MUST be derived from the combined model layout and KV/state format/scaling, not the application's build ID.
- **FR-B04-06**: Retained Cache, target/draft layout, WriteBehind intent and SlotFile-backed state MUST stay attached to the same compatible graph across warm recovery.
- **FR-B04-07**: An older build-specific cache namespace rule MUST NOT be restored merely because it is historically recorded.
- **FR-B04-08**: Engine MUST NOT stay permanently embedded in NativeRuntime, and references MUST NOT be made nullable or rebindable merely to preserve the old ownership shape. NativeRuntime is the long-lived control/protocol shell and owns an Engine only while inference residency is published.

##### B05 — Cold Battery startup versus warm suspension

- **FR-B05-01**: After a normal AC session is suspended, RuntimeResources and the useful Cache/KV/CompositeState/SlotFile/WriteBehind graph MUST remain alive. A warm candidate MUST borrow that graph and own only its private ModelResidency, RuntimeModel and Engine until publication.
- **FR-B05-02**: While a cold-start process remains on Battery or Unknown, the process MUST start only the model-less control shell: no RuntimeResources, no ModelResidency, no RuntimeModel, no Engine, no synthetic retained cache graph, and no recovery warmup/prefix replay. First AC is governed by FR-B15-04/05 (D01); the existing control generation and handshake remain unchanged.
- **FR-B05-03**: The implementation MUST NOT prebuild the expensive base graph on Battery merely to resemble the post-suspend path. The first valid AC transition MUST construct RuntimeResources as private recovery work.
- **FR-B05-04**: For the first cold recovery, the candidate MAY own RuntimeResources. Candidate destruction MUST then follow Engine → RuntimeModel → ModelResidency → candidate-owned RuntimeResources.
- **FR-B05-05**: On successful cold publication, the same graph MUST be transferred into Bootstrap and MUST NOT be rebuilt again.
- **FR-B05-06**: If NativeRuntime refuses Engine adoption, transferred resources MUST be rolled back into the private candidate before destruction. No live component may borrow from destroyed or half-published resources.
- **FR-B05-07**: A candidate whose resolved Engine context exceeds the immutable control-shell ceiling MUST be rejected without opening admission; its resources MUST be retained for orderly reaping, and a later valid AC recovery MAY succeed in the same control generation.

##### B06 — Native admission

- **FR-B06-01**: Battery MUST close the native admission gate before draining begins.
- **FR-B06-02**: Work that crossed the gate before closure MAY finish. Work arriving after closure MUST be rejected even if Python still has a briefly stale `inference_ready=true` snapshot.
- **FR-B06-03**: Python readiness MUST be a fail-closed optimization/prefilter, not the authority that makes inference safe. The shared native admission gate MUST be the final boundary and MUST be held through native Engine submission. Frontend-only gating MUST NOT replace it.
- **FR-B06-04**: Closing the gate MUST NOT cancel or destroy resources merely because the gate closed. An admitted request may still own a lane, ticket, restore, command or state IO; those borrowers MUST reach their proper quiescence boundary before Engine destruction is legal.
- **FR-B06-05**: A cancelled request holding a restore ticket MUST emit no premature terminal event; after the ticket drains it MUST emit exactly one cancelled DoneEvent.

##### B07 — Independent drain barriers

- **FR-B07-01**: Engine/request drain and retained-state IO drain MUST be independent conditions; neither may substitute for the other.
- **FR-B07-02**: `Engine::idle()` alone MUST NOT be sufficient evidence that Cache/StateCache preservation work has completed, and apparently drained high-level state MUST NOT override NativeRuntime's final knowledge about live tickets, telemetry, masks, commands or restore ownership.
- **FR-B07-03**: Destructive release MUST begin only after both barriers are witnessed, and the native destroy path MUST still be allowed to refuse destruction if lower-level ownership evidence says work remains.
- **FR-B07-04**: Sleeps or timing delays MUST NOT replace the pumpable safe-point protocol, and expensive destruction MUST NOT run while lifecycle or admission locks are held.

##### B08 — Resource execution authority

- **FR-B08-01**: The retained backend/memory-governor domain authority MUST be an explicit exclusive execution authority with move-only lifetime ownership or an equivalent mechanism; a mutex that merely serializes calls MUST NOT be treated as sufficient.
- **FR-B08-02**: Authority MUST move only through explicitly observed Owner → Worker → Parked → Owner transitions or an equivalent explicit handoff mechanism. The backend MUST check authority through a narrow interface and MUST NOT depend on engine policy.
- **FR-B08-03**: Before handoff, four independent witnesses MUST be satisfied: admission closed; native requests, commands, tickets, masks, restores and completion records drained; retained Cache/StateCache/KV IO quiescent; callbacks and descendant resource borrowers retired.
- **FR-B08-04**: A snapshot, `Engine::idle()`, or an empty queue alone MUST NOT substitute for any of the four witnesses.
- **FR-B08-05**: One serial owner of the claimed authority MUST exist during expensive physical disposal or construction (a single residency worker or an equivalent mechanism). It MUST park authority with the completion envelope or an equivalent handoff record, and only the native owner may claim it, reconcile revision intent and publish an Engine.
- **FR-B08-06**: Candidate-owned cold graphs MUST have their own token domain; warm candidates MUST borrow the retained graph's domain.
- **FR-B08-07**: Completions, worker-slot or equivalent worker-ownership release, and control notification MUST have explicit ordering. An owner wake from a published completion MUST NOT by itself prove the worker slot is free.
- **FR-B08-08**: Stale candidate disposal MUST be serialized on the same worker, with the correct graph authority and Engine → RuntimeModel → residency → graph lifetime order. It MUST NOT run while holding the lifecycle lock.

##### B09 — Power callbacks and disabled mode

- **FR-B09-01**: OS power callbacks MUST be observations only: record the latest power value and wake the existing control notifier. Policy MUST be applied on the native owner/safe-point thread.
- **FR-B09-02**: A power callback MUST NOT load or destroy models, mutate lifecycle ownership, wait for recovery, or perform Metal work.
- **FR-B09-03**: Notification registration MUST happen before the synchronous initial sample. A callback that races ahead of that sample is newer information and MUST NOT be overwritten by a late initial record.
- **FR-B09-04**: Unknown power MUST NOT be treated as AC. Unknown MUST fail closed and MUST NOT authorize recovery or native inference admission.
- **FR-B09-05**: The public `--pause-on-battery` option MUST default off, and the launcher, Python serve options, server and native argument handling MUST forward it without changing the ordinary upstream startup path. With the option absent, no Battery observer or Battery-specific suspension may be started.
- **FR-B09-06**: With the option absent, ordinary memory-pressure, thermal, idle-release and cache policies MUST continue to operate. A Battery observation MUST NOT trigger, complete or substitute for any of them.

##### B10 — Recovery construction off the safe point

- **FR-B10-01**: Recovery construction MUST happen off the native safe-point thread (for example, on a worker) because model/package loading and arena allocation can take a long time. FdTransport MUST remain responsive to status/control and newer Battery/Shutdown intent while that work runs.
- **FR-B10-02**: The worker MUST NOT own lifecycle publication, transport writes or the control ReadyEvent.
- **FR-B10-03**: Only the native safe point may inspect the current lifecycle revision, decide whether the candidate is current, transfer residency into Bootstrap, publish the Engine into NativeRuntime, expose the effective context, and finally open inference admission.
- **FR-B10-04**: An in-flight recovery worker MUST NOT be joined from a safe point. Battery and Shutdown MUST remain responsive while loading runs; cancellation/revision checks and the completion wake MUST bring the result back to the owner thread.
- **FR-B10-05**: Joining an already-completed worker is permitted and MUST remain distinguishable from joining an in-flight worker.

##### B11 — Stale recovery work

- **FR-B11-01**: A completed candidate MUST NOT be assumed safe to adopt. Battery, Unknown or Shutdown may win during construction.
- **FR-B11-02**: The worker MUST check cancellation immediately before publication.
- **FR-B11-03**: A candidate cancelled before worker-side publication MUST be destroyed on that worker without claiming it passed through the owner's stale-candidate queue or an equivalent ordered reaping mechanism.
- **FR-B11-04**: A completed candidate that reaches the owner but fails the lifecycle/revision/publication fence MUST be queued for ordered reaping by the same serial worker or an equivalent ordered mechanism. Later construction MUST NOT race that ownership-correct disposal.
- **FR-B11-05**: The lifecycle pump MUST process completions and pending reaps even when the current power intent is no longer eligible for recovery. Returning first would retain stale weights or a whole cold graph on Battery.
- **FR-B11-06**: Stale destruction MUST occur outside lifecycle bookkeeping locks and MUST respect the candidate's token domain.
- **FR-B11-07**: The final worker-side cancellation check is necessary but not sufficient. Both the observation generation and the final revision/power fence MUST protect publication.

##### B12 — Two-phase recovery publication

- **FR-B12-01**: Publishing physical residency and opening inference MUST be separate operations.
- **FR-B12-02**: In phase one, only a current AC revision may transfer the private model/residency objects, adopt the exact Engine, and publish the newly resolved effective context. During this phase lifecycle MUST be Recovering and native admission MUST remain closed.
- **FR-B12-03**: Only after a final revision/power fence confirms that the same AC intent is still current may inference readiness become true and the admission gate open.
- **FR-B12-04**: The two phases MUST NOT be combined into one optimistic "publish and mark ready" operation.
- **FR-B12-05**: If Battery arrives after physical adoption but before the final gate-opening decision, the native gate MUST remain closed; normal subsequent suspension MUST release the just-published residency.
- **FR-B12-06**: A recovered Engine's effective context MUST come from that Engine itself. Startup reports and ReadyEvent describe historical/static configuration and MUST NOT be used as the recovered serving capacity.

##### B13 — Newer AC racing destructive release

- **FR-B13-01**: The native lifecycle MUST distinguish the three physical boundaries: drain before destructive disposal, disposal started without a complete receipt, and release committed with physical detachment/destruction. It MUST NOT act merely on the latest power label.
- **FR-B13-02**: If Battery has closed admission and entered Draining but destructive disposal has not begun, a newer AC observation MAY cancel the drain. The exact published Engine, RuntimeModel and retained graph are still intact; their existing admission MUST be reopened and the state MAY return to Ready without needless destroy/reload. Work admitted before Battery continues to drain normally.
- **FR-B13-03**: If destructive disposal has started but has not produced a complete receipt, admission MUST stay closed and the worker outcome MUST be reconciled. A newer AC observation MUST NOT authorize reuse of an Engine whose destruction may be in progress.
- **FR-B13-04**: If release has committed physical detachment/destruction but a newer AC observation arrives before the stale Suspend-complete publication, the stale publication MUST be rejected. The physical model-less state MUST be reconciled as closed Suspended, and ordinary revision-fenced recovery MUST rebuild residency around the retained graph.
- **FR-B13-05**: The implementation MUST NOT reopen admission on destroyed objects, resurrect them synchronously, or leave the newer AC revision stranded in Draining.
- **FR-B13-06**: These branches MUST reflect actual disposal progress, not optimism about a power value. A started or incomplete release MUST NOT become Ready merely because AC was observed.

##### B14 — Terminal Shutdown

- **FR-B14-01**: Shutdown MUST supersede Draining, Suspended and Recovering, and MUST be terminal.
- **FR-B14-02**: Later power observations MUST NOT reopen Shutdown, stale candidates MUST NOT override it, and completed private recovery work MUST NOT become residency merely because it finished after Shutdown won.
- **FR-B14-03**: Bootstrap teardown MUST first invalidate recovery intent, then wait for its worker.
- **FR-B14-04**: Power observer teardown MUST happen before Bootstrap teardown so OS callbacks cannot outlive the lifecycle object they wake. The ordering MUST NOT be reversed.

##### B15 — Retained-state reuse

- **FR-B15-01**: The retained graph is useful only if compatible requests after recovery actually resume from it. Structural object survival alone MUST NOT satisfy warm recovery. Every target-upstream retained-state mechanism MUST preserve its original lifetime, compatibility, retirement, eviction, reclaim and reuse semantics. Battery suspension MUST NOT become an additional invalidation, retirement or eviction policy, and no retained-state mechanism may be categorically excluded from warm-recovery parity. Disposable progress checkpoints, opportunistic reply states, active-request resources and pinned pages remain subject to their existing upstream retirement and reclaim semantics; indefinite retention of these is not required.
- **FR-B15-02**: Actual reuse MUST remain true across more than one Battery → AC cycle, with the same Cache, KV, StateCache, WriteBehind and resource-domain identities, not just pointers with fresh contents.
- **FR-B15-03**: A compatible request MUST reuse the matching retained KV prefix together with its CompositeState/GDN/draft boundary and prefill only the uncached suffix. Reuse MUST require compatible retained boundaries and the applicable cached-state representation; exact running-state representations and compressed cached-state representations MUST NOT be conflated.
- **FR-B15-04**: Rebuilding ModelResidency and RuntimeModel is permitted and expected. On first AC with no accepted generation-local residency, bounded upstream startup preparation MAY use internal temporary requests on a private graph only, with proven exclusive Full-page scratch for every pass (including late ANE after the memory audit), no writes to adopted user backing, no externally visible synthetic request, no surviving temporary entries, actual admission, cancellation and retirement before release. Warm reconstruction MUST retain resolved placement, accepted base calibration and ANE safety/operating decisions; ordinary adaptive fits MAY reset and relearn without switching execution mode (D01/D02).
- **FR-B15-05**: Replaying the preserved user prefix or performing full-context warmup MUST NOT occur. Synthetic recovery prompts, startup warmup and KV calibration scratch MUST NOT occur during populated warm recovery. Only the bounded private first-load preparation explicitly permitted by FR-B15-04 is exempt from the internal synthetic-request prohibition; it MUST NOT publish a request, cache entry, second ReadyEvent or stale candidate.
- **FR-B15-06**: A system that structurally preserves Cache objects but then repeats the expensive prefix prefill MUST be treated as a warm-recovery failure.

##### B16 — Transactional restore

- **FR-B16-01**: A retained disk state MUST be treated as an immutable source. Failure to restore that source into one destination request MUST NOT prove the source itself is bad.
- **FR-B16-02**: Corrupt or truncated payload, cancellation, failed IO, verification failure or destination failure MUST NEVER publish partially restored destination state.
- **FR-B16-03**: The restore path MUST verify payload integrity before commit and MUST make finish/cancel terminal ordering linearizable. Successful state MUST be committed once; cancellation that wins before the terminal commit MUST prevent publication.
- **FR-B16-04**: The payload integrity check MUST NOT be weakened, and "read completed" MUST NOT be treated as equivalent to "state is publishable".
- **FR-B16-05**: If a destination restore fails, that request MAY bypass the retained state and continue cold. The retained immutable source MUST remain available for a later attempt unless the source itself is proven invalid.
- **FR-B16-06**: The retained source MUST NOT be discarded merely to simplify cold fallback.

##### B17 — Pending offload and WriteBehind

- **FR-B17-01**: An asynchronous offload whose disk write has not succeeded MUST NOT be obtainable as a reusable CompositeStateLease while writing is in flight.
- **FR-B17-02**: The pending entry MUST remain owned for transfer ownership, quota/accounting and completion processing. The restriction belongs at acquisition/publication semantics, not at internal existence.
- **FR-B17-03**: If the asynchronous write fails, the failed disk publication MUST be discarded while the matching KV boundary remains. A later lookup MUST be able to report the retained KV boundary, no CompositeState and `lostState = true`, and cold-fallback without corrupting the original valid source or the later retry path.
- **FR-B17-04**: A pending offload MUST NOT be published as warm state prematurely.
- **FR-B17-05**: The migration MUST NOT change the target upstream's durable-state scheduling or retention behavior: due times, publication order, disk-write budget behavior, counters, clean-shutdown flush semantics, ordinary retirement and ordinary reclaim MUST remain compatible with the target upstream. Battery suspension MUST NOT introduce a Battery-specific persistence, retirement or reclaim policy that discards or re-times otherwise valid retained persistence intent. The historical `003` durable-state requirements remain binding: due work may execute during suspension under owner authority; while the residency worker holds authority it is deferred without loss, retiming or reordering, and becomes eligible when authority returns. This is not a second scheduling contract or a new Battery-specific design.

##### B18 — Python lifecycle cache ordering

- **FR-B18-01**: Lifecycle revision MUST order status inside one native process generation, and process generation MUST order status across child replacement.
- **FR-B18-02**: Lifecycle revision alone MUST NOT be used across process restarts; a replacement child may legitimately begin at a lower revision.
- **FR-B18-03**: Inside the same generation, a delayed lower-revision status completion MUST NOT overwrite a newer Battery or AC lifecycle snapshot.
- **FR-B18-04**: Every asynchronous status request MUST capture the child generation that issued it. A completion from an old generation MUST be discarded even if it arrives after a replacement child is live.
- **FR-B18-05**: Within the current generation, lower lifecycle revisions MUST be ignored. This MUST prevent stale AC from reopening a newer Battery state and stale Battery from reclosing a newer AC recovery, while permitting a fresh child to restart its lifecycle numbering.

##### B19 — Python status freshness

- **FR-B19-01**: Python MUST NOT receive an unsolicited lifecycle push. It MUST use the existing status request/response path with bounded freshness.
- **FR-B19-02**: Expired or missing lifecycle state MUST close Python admission and schedule one passive refresh. D03: one validated immutable backend snapshot governs Frontend request preparation and output budgeting; retain real replacement-child tokenizer rebind, not a second lifecycle cache.
- **FR-B19-03**: A suspended generation MUST be refreshed at the same bounded rate so ordinary traffic can discover AC recovery without requiring manual `/status` polling. This MUST NOT become busy polling.
- **FR-B19-04**: `wait_ready()` MUST NOT be called merely because `inference_ready` became false. The control generation is still alive; another handshake is neither expected nor correct.
- **FR-B19-05**: A stale Python `true` value is tolerable only because native admission remains the final correctness boundary. Malformed, missing or inconsistent inference-ready context/status MUST fail closed.

##### B20 — Status describes physical ownership

- **FR-B20-01**: Lifecycle strings alone MUST NOT be treated as proof that memory was released. Status MUST describe physical ownership rather than infer it.
- **FR-B20-02**: Detached/model-less status MUST report the absence of ModelResidency, RuntimeModel and model telemetry separately from the retained Cache/KV/state accounting.
- **FR-B20-03**: Live Engine/model metrics MUST NOT be fabricated from a historical startup report while residency is absent.
- **FR-B20-04**: When lifecycle claims inference-ready, status MUST validate that the physical Engine exists, the effective context agrees with it, and model health is safe.
- **FR-B20-05**: Current readiness MUST NOT be derived from an old warmup report. The status path MUST remain observation, not lifecycle execution.

##### B21 — Compatibility and regression evidence

- **FR-B21-01**: The upstream test union MUST NOT be proved merely by passing a binary or preserving a test name. Assertion-level reconciliation MUST be performed for both the historical Battery suite and the 1.7.3 upstream suites.
- **FR-B21-02**: The historical 36-flagged-case reconciliation (19 preserved, 10 source-verified changed contracts, 7 repaired and verified) is a regression source and a reference fact, not a current result or threshold. The migration MUST re-derive the surviving predicates against 1.7.3, including pending-restore cancellation outcomes, real FD revision fencing, one ReadyEvent, fail-closed invalid-context adoption, two populated retained-state recovery cycles, and Python startup/no-premature-wire behavior, with no unresolved case at Convergence.
- **FR-B21-03**: Negative outcomes and concurrency ordering MUST be preserved. Any legitimately changed contract MUST have an explicit source-grounded rationale and corresponding replacement assertions.
- **FR-B21-04**: Swift number and duration tests MUST use explicit `en_US`/`de_DE` locales and literal expected strings rather than expectations computed by the production formatter. Optional client/fish skips MUST remain documented.
- **FR-B21-05**: Physical Apple Silicon validation is mandatory for final acceptance under FR-GOV-10. It establishes physical outcomes and MUST NOT replace independent assertion-level and concurrency proofs.
- **FR-B21-06**: Full sequential gates MUST record actual exit codes and skip reasons and MUST show the source manifest is stable across the sequence. Native binaries MUST NOT be inferred from the count of printed native commands. Historical test counts and timings MUST NOT be used as current pass thresholds.

##### B22 — The desired property

- **FR-B22-01**: The desired property is: Battery releases the expensive model/runtime residency while the native process and useful process-local warm state survive, and AC rebuilds only the disposable residency around that same state.
- **FR-B22-02**: Physical validation MUST distinguish directly observed facts (process identity, objective residency release, retained graph, actual prefix/state reuse) from deterministic proofs, and MUST NOT claim privileged or unavailable measurements.
- **FR-B22-03**: The following MUST be treated as regressions even if objects can eventually be reconstructed: child restart, second ReadyEvent, retained-prefix replay, premature admission, stale-status regression, pending-state publication, and loss of the retryable source.
- **FR-B22-04**: When simplifying the implementation, the behavioral property MUST take precedence over a cleaner-looking ownership graph, lifecycle state machine, status protocol or recovery worker.

#### Upstream Capability Preservation (U01–U08)

The commit subjects identify coverage groups; they do not by themselves establish precise implementation contracts. The later source-grounded inventory MUST map each group to its actual upstream assertions and mechanisms.

- **FR-U01-01**: The migrated tree MUST preserve 1.6.2 behaviours: quoted control tokens remain text, memory-wall decoding continues to make progress, and SSD cache quota/accounting remains correct.
- **FR-U01-02**: The corresponding upstream assertions, including negative and boundary cases, MUST pass on the merged tree; no Battery path may weaken them.
- **FR-U02-01**: The migrated tree MUST preserve 1.7.0 capabilities: draft trees with prompt lookup in one decode forward, cost-selected steps, and int8 cached GDN states.
- **FR-U02-02**: The corresponding upstream assertions MUST pass, and any Battery interaction MUST preserve tree, lookup, cost-selection and int8-state semantics. Evidence MUST include positive reuse of a compatible int8 cached-state representation after recovery and negative evidence that an incompatible, insufficiently backed or differently represented state is refused rather than conflated with the exact running-state representation.
- **FR-U03-01**: The migrated tree MUST preserve 1.7.1 capabilities: pipelined ANE prefill, concurrency 1–8, shared-prompt-head state, faster weight loads/startup, int8 MoE prefill experts, and Flint/Qwen3.8-Flash-Next MLX support.
- **FR-U03-02**: The corresponding upstream assertions and performance mechanisms MUST remain present; Battery MUST NOT serialize, disable or bypass them. Ordinary shared-prompt-head state MUST retain its upstream reuse and persistence semantics across Battery suspension; Battery MUST NOT discard, reclassify or bypass otherwise reusable shared-head state.
- **FR-U04-01**: The migrated tree MUST preserve 1.7.2 capabilities: Inkling-2-Mini with its DFlash2 draft, faster decode/prefill, head checkpoints and retained long-reply state, and Q8_0 prefill with int8 activations.
- **FR-U04-02**: The corresponding upstream assertions MUST pass, including the state-retention and precision boundaries the upstream states. Progress checkpoints MUST retain their ordinary disposable retirement and reclaim semantics. Reply states MUST retain their existing opportunistic classification, promotion-to-kept eligibility and ordinary reuse semantics; Battery MUST neither broaden nor narrow those conditions.
- **FR-U05-01**: The migrated tree MUST preserve 1.7.3 capabilities: Inkling-2-Mini images, MLX conversions, and 24 GB Mac support.
- **FR-U05-02**: The corresponding image, MLX and 24 GB assertions MUST pass; no migration path may force text-only or drop the vision tower.
- **FR-U06-01**: The migrated tree MUST preserve the M5 one-lane start and gate-scratch correctness for the 16-row tile used by a draft pair.
- **FR-U06-02**: The corresponding start and scratch-boundary assertions MUST pass, including the narrow-M5 configuration.
- **FR-U07-01**: The migrated tree MUST preserve long-conversation correctness on Inkling-2-Mini and Flint, including a lane taking back the window tails its states pin.
- **FR-U07-02**: The corresponding long-context assertions MUST pass; no premature `capacity_exhausted` may result from the migration. Evidence MUST establish correct retained window-tail pin counts, refusal of state reuse when the required compatible tail is insufficient, and release of the appropriate pins under ordinary upstream-authorized eviction so eligible page reclamation remains possible.
- **FR-U08-01**: The migrated tree MUST preserve wire/telemetry compatibility and the complete draft-tree mask data path, including forced tokens.
- **FR-U08-02**: The corresponding native/Python codec, peer, fixture and negative assertions MUST pass together; neither side may be validated in isolation.

#### Verified Semantic Incompatibilities (E01–E03)

These findings are verified examples, not an exhaustive semantic-conflict inventory.

- **FR-E01-01**: The merged StartEvent MUST preserve both capability sets: the upstream cache/prefix/state telemetry (`requestId`, lane, matched prompt tokens, prefix tokens, state source, lost state) and the Battery per-request effective capacity.
- **FR-E01-02**: Native and Python codecs, peers and fixtures MUST agree on the merged contract; a payload decoded by one side MUST be encodable by the other with the same semantics.
- **FR-E01-03**: The merged contract MUST keep the 16-byte frame header and MUST NOT regress the target stage's status schema capabilities. Exact merged protocol numbering and field layout are deferred to later source-grounded planning.
- **FR-E01-04**: Capacity MUST be correct, invalid data MUST be rejected, and incompatible protocol versions MUST be handled fail-closed. No historical v14 or v16 number may be restored merely because it appears in a conflict stage.
- **FR-E02-01**: Forced tokens MUST be preserved through native admission, including the path that erases the pending mask and forwards mask words plus forced tokens to the Engine.
- **FR-E02-02**: The forced-token contract MUST coexist with Battery admission, Engine lifetime, cancellation and ownership boundaries; neither call site alone represents the combined contract.
- **FR-E02-03**: The merged implementation MUST preserve both mask words and forced tokens through the complete execution path, not only through one admission call.
- **FR-E03-01**: The Battery deferred-writer-mask mechanism MUST retain the complete mask response, including mask words and forced tokens, and MUST replay both through the Engine.
- **FR-E03-02**: Deferred replay MUST preserve lifetime and cancellation behavior: a request that no longer exists MUST NOT receive a mask, and a request that does exist MUST receive the exact deferred payload.
- **FR-E03-03**: A negative regression assertion MUST detect dropped forced tokens through the deferred path. Automatic merge success MUST NOT be treated as semantic compatibility, and this finding MUST NOT be closed without source-level evidence.

#### Migration Governance and Acceptance (GOV)

- **FR-GOV-01**: A later source-grounded migration inventory MUST account for all 154 changed paths in the captured replay plus relevant unchanged and upstream-only dependencies. The inventory MUST include automatically merged semantic conflicts, not only the 34 unmerged paths. This inventory is not performed by this invocation.
- **FR-GOV-02**: All 34 unmerged paths and 102 conflict-stage records MUST be dispositioned with source evidence. The 120 other changed paths MUST be independently checked for semantic compatibility. The 104-path pre-rebase overlap MUST NOT be reported as a conflict count.
- **FR-GOV-03**: Every Battery guarantee and upstream capability MUST trace bidirectionally to stable requirement IDs, acceptance assertions, targeted tests/commands and archived evidence. A blanket reference to a whole commit message, category or test binary is insufficient.
- **FR-GOV-04**: Assertion-level test-union reconciliation MUST preserve outcomes and negative predicates, not merely names or counts. Every changed contract needs a source-grounded rationale and replacement assertions. No unresolved case may remain at Convergence. Shared predicate-to-execution evidence is permitted (D04); D01–D03 changed-contract assertions must be explicitly mapped, not silently deleted.
- **FR-GOV-05**: Clarify MUST resolve material product/compatibility ambiguity with the human. Technical questions resolvable by source inspection belong to external-reviewer investigation, not speculative agent decisions.
- **FR-GOV-06**: Plan and Tasks MUST define dependency-coherent implementation slices suitable for a single run by an agent at approximately GPT-6.1 Terra Low capability (Artificial Analysis Intelligence Index about 29). Oversized batches and fragmented micro-slices that add review overhead MUST both be avoided. Final slice boundaries are not defined here.
- **FR-GOV-07**: Analyze MUST pass before implementation begins. No implementation work may start while Analyze is incomplete or failing.
- **FR-GOV-08**: Each implementation slice MUST have an explicit scope and dependencies, reviewer-supplied verified source evidence, a directly executable first edit, concrete acceptance predicates, targeted validation commands, targeted acceptance gates, an independent external source-level review and a separate slice-review. Both reviews MUST close before proceeding. Findings cause HOLD; follow-up review MUST check changed areas and open findings. After correction of findings, a slice-close HOLD gate MUST be satisfied, limited to the changed areas and the open findings, before the slice may be treated as closed. Every applicable Spec Kit gate, including optional gates, MUST be satisfied; any skipped or unavailable applicable gate MUST have explicit human approval recorded before it may be bypassed. Each slice MUST state its own HOLD and findings-resolution criteria. The actual invocation mechanism for the review and slice-close HOLD gates MUST be established during planning from the then-current installed tooling; this specification neither names an invocation nor asserts that slice-close-hold tooling is installed, and an unavailable required review capability remains an operational dependency that MUST be resolved before implementation authorization.
- **FR-GOV-09**: Convergence MUST run after implementation and MUST include the complete assertion-level test union and all applicable repository-level gates, including the current equivalents of `make check`, `make test`, Ruff checks, architecture checks and native/Python/Swift suites. Exact commands MUST come from the later verified source/gate inventory. Actual exit codes, skip reasons and source stability across the full sequential gates MUST be recorded. No pipeline may mask an exit code. D04 permits counting an aggregate alias as covered only after the operator verifies identical expanded checks, flags, scope, artifacts, source identity and actual exit evidence; never report an unexecuted alias as executed. D05 requires the resolved engine count against the upstream architecture threshold and a separately approved, measured bounded allowance if necessary; no automatic budget increase or counting-boundary evasion.
- **FR-GOV-10**: A new operator-run Apple Silicon validation MUST use a representative matrix organized by materially distinct state-retention and recovery mechanisms rather than the Cartesian product of all model families, weight formats and runtime configurations. The matrix MUST cover actual GDN/composite-state warm recovery, actual windowed-KV/state-tail behavior, objective release of expensive model residency, same-process-generation continuity, actual retained-prefix/state reuse with suffix-only prefill, and repeated Battery/AC recovery cycles. A single model/configuration may cover multiple mechanisms only where source evidence and recorded observations establish that coverage; the exact matrix belongs to later source-grounded planning. All remaining supported model families, weight formats and execution paths retain their applicable deterministic correctness, loading, serving, compatibility and regression obligations. Representative physical validation MUST NOT waive upstream or Battery test assertions, and physical observations and deterministic concurrency proofs remain separate evidence obligations. The validation MUST distinguish directly observed physical facts from deterministic proofs and MUST NOT claim privileged or unavailable measurements or introduce a numerical performance SLA.
- **FR-GOV-11**: Explicit human approval MUST be recorded for every skipped applicable gate, exception or reduced acceptance requirement, including its scope and rationale. A skipped gate MUST NOT be reported as a pass. Historical test/evidence counts and prior physical timings are reference facts, not new results or current thresholds.
- **FR-GOV-12**: Rebase completion is a human-only action after the required acceptance and reviews. No agent may perform Git actions, including read-only commands, branch changes, index changes or rebase operations. Authorized implementation slices may edit worktree files, including conflicted files; only the human may stage them or continue the rebase.
- **FR-GOV-13**: Pre-implementation HOLD blocks source edits until Clarify is complete, Plan and Tasks are reviewed, G0/G1 are satisfied and Analyze passes. Once a slice is authorized, its implementation and targeted tests may run. Its post-implementation HOLD blocks advancement to dependent or subsequent slices until both required reviews and its gates close. Final acceptance HOLD remains until Convergence, repository gates, physical validation and applicable human approvals are complete. No finding or HOLD status may be closed without sufficient evidence; a failing or reduced gate cannot be counted as evidence of success.
- **FR-GOV-14**: During the artifact-authoring phase, this specification invocation MUST write only inside `specs/004-upstream-173-battery-parity/` and MUST NOT modify production sources, tests, build infrastructure or `specs/001`…`specs/003`. That phase MUST NOT invoke Git directly or indirectly, and MUST NOT run Clarify, Plan, Tasks, Analyze, Implement, slice-review or Convergence.
- **FR-GOV-15**: Exact merged protocol versioning and field layout are technical decisions for later source-grounded planning. This specification approves the required capabilities, not a version number or byte layout.
- **FR-GOV-16**: Concrete architectural solutions, ownership implementations and final slice boundaries MUST NOT be selected during Specify. Implementation agents MUST NOT be delegated unresolved product/compatibility decisions.

### Non-Functional Requirements

- **NFR-001**: Inference correctness MUST take precedence over power saving, telemetry, cache reuse, warm recovery and observability. If a warm path cannot be proven safe, a correct colder or slower path MUST be used.
- **NFR-002**: Race-sensitive behavior MUST be verified with deterministic synchronization, explicit state/ownership observations or controlled seams. Arbitrary sleeps MUST NOT serve as proof of drain ordering, stale-action invalidation, admission closure, teardown safety, retry ownership, cache handoff or concurrent request attribution.
- **NFR-003**: Evidence MUST be complete and unmasked: actual exit codes, skip reasons, source manifests and gate commands MUST be archived. Historical counts, names and timings MUST NOT be presented as current validation.
- **NFR-004**: All admission, context, capacity, protocol, restore, offload and lifecycle checks MUST fail closed when data is missing, malformed, inconsistent or incompatible.
- **NFR-005**: Requirements, coverage rows and findings MUST use stable IDs and bidirectional traceability so an independent reviewer can audit every claim.
- **NFR-006**: Upstream correctness and performance mechanisms MUST be preserved. The later Plan MUST identify appropriate upstream reference measurements or deterministic mechanism-level assertions for each capability group. This specification invents no new numerical performance SLA; historical timings are reference facts only, and a skipped measurement or reduced gate requires explicit human approval.
- **NFR-007**: All new artifacts MUST be in English, and this invocation's writes MUST remain inside the designated feature directory.
- **NFR-008**: Historical accepted evidence establishes regression obligations only. It MUST NOT be presented as validation of this migration.

### Acceptance Conditions and Gates

The following gates are binding for later stages. None is executed by this invocation.

| Gate | Condition | Required evidence | Failure disposition |
|------|-----------|-------------------|---------------------|
| G0 — Source inventory | All 154 changed paths, 34 unmerged paths, 102 conflict records and the 120 other changed paths are accounted for, with auto-merged semantic conflicts explicitly checked | Source-grounded inventory, per-path disposition, reviewer sign-off | HOLD on Plan acceptance and implementation; drafting is permitted |
| G1 — Requirements and coverage | Every `B00…B22`, `U01…U08`, `E01…E03` category has stable requirements, positive/negative observations and an evidence method | `contracts/coverage.md` complete; no blanket rows | Analyze must fail |
| G2 — Analyze | Cross-artifact consistency, traceability and ambiguity analysis passes before implementation | Analyze report with zero unresolved material findings | Implementation HOLD |
| G3 — Per-slice review | Each slice has explicit scope/dependencies, verified source evidence, a first edit, assertions, targeted tests, targeted acceptance gates, external source-level review and separate slice-review | Two independent reviews closed; findings resolved; slice-close-hold completed after corrections where applicable; slice HOLD criteria satisfied | Slice HOLD |
| G4 — Convergence | Assertion-level test union complete; all applicable repository gates pass; source stable; physical validation archived; exceptions human-approved | Actual exit codes, logs, source manifest, physical evidence, approval record | No closure |
| G5 — Human acceptance | Operator approvals recorded for any skipped gate, exception or reduced requirement; rebase completion is operator-only | Signed approval record with scope/rationale | HOLD remains |

### Compatibility and Ownership Constraints

The migration must interoperate with the target upstream's behavioural seams, described here as capabilities rather than as APIs to copy:

- the long-lived native loop, FdTransport and control/status path;
- the startup owner and its staged bootstrap, ending in one readiness announcement;
- the retained cache/KV/state graph and its persistent-cache, checkpoint, shared-head and reply-state machinery;
- the KV pool/tier/backing, page storage, slot files and recycler, including window-tail reclamation;
- model loading, streamed expert stores, image/weight readers and supported weight formats;
- draft-tree decoding, prompt lookup, mask generation and forced-token delivery;
- Metal execution, memory governor, ANE prefill pipeline, concurrency lanes and resource authority;
- the thermal-state and memory-control reporters;
- the native protocol, status schema and Python server's per-generation readiness, lifecycle caching and child-relaunch handling;
- the public serving launcher chain governed by the default-off `--pause-on-battery` option.

The target upstream's current ownership shape must be re-derived from the actual checkout. The historical names `RuntimeResources`, `ModelResidency`, `RuntimeModel`, `Engine`, `RecoveryCandidate`, `ResourceDomainLease` and `ResidencyWorker` denote required **capabilities and lifetime relations**, not approved class structures. A planning-stage name is not evidence that the target upstream has that API.

Where a requirement names a historical mechanism, such as a move-only lease, a serial residency worker or a two-phase publication, the binding obligation is the invariant that mechanism protects. An equivalent mechanism is acceptable only if it proves the same invariant; the historical mechanism is not approved as the target architecture merely because this specification names it.

This specification does not approve:

- a concrete ownership implementation or class decomposition;
- a protocol version number, field layout or codec design;
- a final slice boundary or implementation sequence;
- any concrete architecture or implementation derived from the approved Clarify decisions. The approved retention and physical-validation scopes specify behavior and evidence obligations only; all technical mechanisms and the exact physical matrix remain subject to later source-grounded planning.

### Coverage and Traceability

The detailed mapping is in `contracts/coverage.md`. The summary below is a navigation aid, not a substitute for the individual rows.

| Coverage area | Source | Requirement IDs | Rows in coverage ledger |
|---------------|--------|-----------------|--------------------------|
| B00 | Battery contract, ownership hierarchy | `FR-B00-01`…`FR-B00-06` | See B00 |
| B01 | Battery contract, process generation | `FR-B01-01`…`FR-B01-05` | See B01 |
| B02 | Battery contract, control/inference readiness | `FR-B02-01`…`FR-B02-05` | See B02 |
| B03 | Battery contract, static/dynamic context and wire | `FR-B03-01`…`FR-B03-10` | See B03 |
| B04 | Battery contract, ownership split | `FR-B04-01`…`FR-B04-08` | See B04 |
| B05 | Battery contract, cold versus warm | `FR-B05-01`…`FR-B05-07` | See B05 |
| B06 | Battery contract, native admission | `FR-B06-01`…`FR-B06-05` | See B06 |
| B07 | Battery contract, drain barriers | `FR-B07-01`…`FR-B07-04` | See B07 |
| B08 | Battery contract, execution authority | `FR-B08-01`…`FR-B08-08` | See B08 |
| B09 | Battery contract, power callbacks and disabled mode | `FR-B09-01`…`FR-B09-06` | See B09 |
| B10 | Battery contract, recovery construction | `FR-B10-01`…`FR-B10-05` | See B10 |
| B11 | Battery contract, stale recovery | `FR-B11-01`…`FR-B11-07` | See B11 |
| B12 | Battery contract, two-phase publication | `FR-B12-01`…`FR-B12-06` | See B12 |
| B13 | Battery contract, newer AC race | `FR-B13-01`…`FR-B13-06` | See B13 |
| B14 | Battery contract, Shutdown | `FR-B14-01`…`FR-B14-04` | See B14 |
| B15 | Battery contract, warm reuse | `FR-B15-01`…`FR-B15-06` | See B15 |
| B16 | Battery contract, restore integrity | `FR-B16-01`…`FR-B16-06` | See B16 |
| B17 | Battery contract, pending offload and WriteBehind | `FR-B17-01`…`FR-B17-05` | See B17 |
| B18 | Battery contract, Python ordering | `FR-B18-01`…`FR-B18-05` | See B18 |
| B19 | Battery contract, Python freshness | `FR-B19-01`…`FR-B19-05` | See B19 |
| B20 | Battery contract, physical status | `FR-B20-01`…`FR-B20-05` | See B20 |
| B21 | Battery contract, regression evidence | `FR-B21-01`…`FR-B21-06` | See B21 |
| B22 | Battery contract, desired property | `FR-B22-01`…`FR-B22-04` | See B22 |
| U01–U08 | Upstream 1.6.2–1.7.3 capability groups | `FR-U01-01`…`FR-U08-02` | See U01–U08 |
| E01–E03 | Verified semantic incompatibilities | `FR-E01-01`…`FR-E03-03` | See E01–E03 |
| GOV | Migration governance and gates | `FR-GOV-01`…`FR-GOV-16` | See GOV |
| NFR | Cross-cutting non-functional requirements | `NFR-001`…`NFR-008` | See NFR |

Every requirement must have at least one coverage row with:

- the source paragraph/section;
- the required positive observation;
- the required negative observation;
- the intended acceptance/evidence method;
- a source status (`CONTRACT`, `HISTORICAL-EVIDENCE`, `UPSTREAM-CAPABILITY`, `UNRESOLVED-SOURCE`, or `DEFERRED-PRODUCT`).

Uncertain compatibility points must be marked, not assumed. A future test must not be described as already executed. A coverage row must not say only "covered by warm recovery" or "tests pass".

### Key Entities

- **Migration inventory entry**: One changed path or relevant unchanged dependency, with origin, conflict status, semantic surface, disposition and evidence.
- **Conflict record**: One textual conflict stage or an automatically merged semantic incompatibility, with source evidence and resolution status.
- **Semantic incompatibility**: A behaviour-level mismatch not visible as a textual conflict, such as the forced-token deferral gap.
- **Coverage row**: The mapping from a stable requirement to positive observation, negative observation and acceptance/evidence method.
- **Retained graph**: The Cache/KV/state/WriteBehind graph and its process-local identities that must survive suspension.
- **Disposable residency**: ModelResidency, RuntimeModel, Engine and related execution/ANE resources that Battery releases and AC rebuilds.
- **Process generation**: The native process/FdTransport lifetime that survives Battery transitions and owns exactly one ReadyEvent.
- **Protocol capability set**: The union of upstream 1.7.3 wire/telemetry capabilities and Battery per-request capacity/prefix/state telemetry.
- **Implementation slice**: A dependency-coherent unit of work sized for one agent execution, with its own evidence, assertions, reviews and HOLD criteria.
- **Gate evidence**: The archived command output, exit codes, source manifest, review record or physical observation that supports a gate.
- **Finding**: A migration defect, ambiguity or unproven claim, with an owner, evidence requirement and closure disposition.
- **HOLD**: The state in which implementation or closure is prohibited because a gate, review or finding is unresolved.
- **Clarify question**: A material product/compatibility decision that only the human can resolve.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of the 154 changed paths are accounted for in the later inventory; 100% of the 34 unmerged paths and 102 conflict-stage records are dispositioned; 100% of the 120 other changed paths have an explicit semantic-compatibility check; zero auto-merged paths are treated as compatible merely because they merged.
- **SC-002**: 100% of `B00…B22`, `U01…U08` and `E01…E03` categories have at least one stable requirement and at least one coverage row with positive and negative observations; 100% of requirements trace to an assertion or evidence method; zero coverage rows rely only on "warm recovery" or "tests pass".
- **SC-003**: Assertion-level reconciliation shows zero lost original predicates, zero weakened or deleted assertions, and zero newly skipped cases without explicit human approval; negative and boundary predicates from both unions are preserved or replaced by a source-grounded changed-contract assertion.
- **SC-004**: With Battery disabled, zero Battery-specific lifecycle, admission, residency or status transitions occur in any deterministic case, and ordinary 1.7.3 startup, serving, memory-pressure, thermal, idle-release, ANE, concurrency and cache behaviour is unchanged.
- **SC-005**: Across at least two AC → Battery → AC cycles, native process identity is unchanged, exactly one ReadyEvent exists for the generation, zero child replacements are attributable to power, and zero second readiness handshakes occur.
- **SC-006**: Physical Apple Silicon validation objectively observes that model-sized residency, weight/streamed-store residency and ANE/execution residency are absent while the retained Cache/KV/state graph is present; no stale long-lived reference retains the released residency.
- **SC-007**: In populated warm recovery, the restored cached-prefix boundary is greater than zero, the tokens executed as prefill equal only the uncached suffix, and preserved-prefix replay, synthetic recovery prompts and full-context warmup each occur zero times.
- **SC-008**: `control_ready`, `inference_ready`, process alive and `model_resident` remain distinguishable in every lifecycle state; zero passive reads change lifecycle state or restore residency; model-less status reports absence without fabricating live metrics.
- **SC-009**: Each independent drain barrier and each of the four handoff witnesses has at least one deterministic proof at its ownership boundary; zero proofs rely on arbitrary sleeps; zero overlapping authority windows are observed.
- **SC-010**: Each of the revision-fence, two-phase publication, stale-candidate reaping, newer-AC branch, refused/failed adoption and Shutdown races has a deterministic proof; zero half-published or leaked residency remains; Shutdown is terminal in every tested phase.
- **SC-011**: The merged wire contract carries both capability sets; forced tokens survive non-empty and deferred mask paths; malformed, over-capacity, truncated and incompatible inputs fail closed; native and Python codecs agree; 16-byte framing and the target status-schema capabilities are preserved.
- **SC-012**: Failed restores publish zero partial destination state; retryable sources remain available; pending offloads are never reusable or published before successful completion; failed offloads preserve the KV boundary and report `lostState` truthfully; clean-stop WriteBehind flush remains compatible.
- **SC-013**: The representative 1.7.3 capability matrix (`U01`–`U08`) passes with no lost model, loader, weight format, draft-tree, prompt-lookup, ANE, concurrency, state-retention, checkpoint, window-tail or telemetry capability; no new numerical performance SLA is invented.
- **SC-014**: Analyze passes before implementation; every slice has a closed external source-level review and a closed separate slice-review; every applicable post-correction slice-close-hold gate is satisfied; Convergence passes afterward; all applicable repository gates pass with actual exit codes and source stability; zero exit codes are masked.
- **SC-015**: The new physical Apple Silicon validation archives process continuity, objective release, retained-graph presence, actual prefix/state reuse and repeated-cycle behaviour, and its representative matrix covers every materially distinct state-retention and recovery mechanism identified for the migration, including GDN/composite-state warm recovery, windowed-KV/state-tail behavior, objective release of expensive model residency, same-process-generation continuity, retained-prefix/state reuse with suffix-only prefill and repeated Battery/AC recovery cycles; zero materially distinct mechanism is left without representative physical coverage or an explicitly approved exclusion, and a single configuration counts for multiple mechanisms only with source evidence and recorded observations. Direct observations are distinguished from deterministic proofs; no privileged or unavailable measurement is claimed.
- **SC-016**: Every skipped gate, exception or reduced acceptance requirement has explicit human approval with scope and rationale; zero findings and zero HOLD states are closed without sufficient evidence; Each phase-specific HOLD remains active until its own conditions are satisfied.
- **SC-017**: The artifact-authoring phase writes only the four permitted feature artifacts; zero production, test, build or historical-specification files are modified; no Git state changes are made and no Git operations are performed during that phase; Clarify, Plan, Tasks, Analyze, Implement, slice-review and Convergence are not executed.

## Assumptions

- `contracts/battery-88ddfcf8.md` is the complete, verbatim historical Battery contract and the authoritative minimum statement of its behavioral guarantees, prohibited shortcuts, ownership relations and race outcomes.
- `001`, `002` and `003` are historical regression sources. Their detailed contents have not been independently reconciled against 1.7.3 by this invocation; no claim of reconciliation completeness is made.
- The captured baseline facts in the Scope Statement are observations of the supplied snapshots, not assertions about later worktree changes.
- Historical protocol numbers, schema numbers, API names, test counts, manifest counts and measured durations are context or evidence, not requirements. A concrete merged protocol version and field layout will be derived later from the actual source.
- The target upstream's ownership shape and capability mechanisms must be re-derived from the actual 1.7.3 checkout. Historical class names denote capabilities and lifetime relations only.
- The native/Python protocol is treated as a same-tree internal contract unless source inspection establishes a public compatibility obligation. Mixed-version compatibility is a technical question for source inspection, not an invented product requirement.
- Physical validation will be an operator-performed Apple Silicon session using a scripted evidence-capture procedure defined later. An automated hardware CI runner is not assumed.
- "Independent external source-level review" means a reviewer who did not author the implementation and who examines the actual source, not merely test output. "Separate slice-review" means a distinct review artifact that checks slice scope, dependencies, assertions, evidence and HOLD criteria.
- Human approval authority is the project owner/operator. Any exception must be explicit, scoped and recorded.
- Historical test/evidence counts and prior physical timings are reference facts, not new pass thresholds.
- The exact current gate commands will be determined from the later verified source/gate inventory. No historical command list is assumed to be current.
- Implementation slices will be defined in Plan/Tasks; this specification fixes the sizing principle and review obligations, not the boundaries.
- The repository remains in its interrupted rebase state throughout this invocation; the operator owns all Git actions.

## Dependencies

- The target upstream tree at `d40c250f` (Splash 1.7.3) and the captured Battery commit `88ddfcf8` are available to the later source-grounded inventory.
- The operator can run Git commands and the repository-level gates when later stages require them.
- An Apple Silicon macOS host is available for the new physical validation.
- The existing `001`, `002` and `003` artifacts and their evidence remain readable and unmodified.
- The installed Specify workflow's Analyze and Convergence capabilities are available for the later mandatory gates.

## Open Questions (Clarify Inputs)

### Resolved Material Decisions

Both material product/compatibility questions were resolved by Clarify Session 2026-11-25; the accepted answers are recorded in **Clarifications** above.

- **Q1 — Retention scope for new 1.7.x state mechanisms**: Resolved. Every retained-state mechanism preserves its upstream lifetime, compatibility, retirement, eviction, reclaim and reuse semantics; Battery introduces no additional invalidation policy; compatible retained state must be reused; cold fallback is limited to genuinely unavailable, invalid, incompatible, unsafe or normally evicted state; every materially distinct mechanism requires deterministic positive and negative evidence. See `FR-B15-01`, `FR-B15-03`, `FR-B17-05`, `FR-U02-02`, `FR-U03-02`, `FR-U04-02`, `FR-U07-02`, `FR-GOV-10`.
- **Q2 — Model-family and weight-format coverage for warm-reuse evidence**: Resolved. Physical validation uses a representative Apple Silicon matrix covering materially distinct retention and recovery mechanisms; all remaining supported families, formats and executable paths retain their deterministic obligations; the exact matrix belongs to later source-grounded planning. See `FR-GOV-10`, `SC-015`.

### Technical Questions for Source Inspection (Not Clarify)

These are technical questions that the external reviewer can settle from the actual 1.7.3 source and conflict stages. They must not be escalated as product decisions or delegated to an implementation agent.

- Which exact 1.7.3 structures belong to the retained graph versus the disposable residency stratum?
- Which automatically merged files contain additional semantic incompatibilities beyond `E01`–`E03`?
- What is the exact merged protocol version and field layout that carries both telemetry sets while keeping the 16-byte header?
- How can the single model-less ReadyEvent truthfully populate the 1.7.3 model-derived fields without fabricating data?
- Which 1.7.3 cache namespaces or state formats change the compatibility of retained state, and which require cold fallback?
- What are the exact current repository gate commands, native/Python/Swift suite counts and skip reasons?
- What are the exact assertion-level dispositions for the historical Battery suite and the 1.7.3 upstream suites?
- What are the dependency-coherent implementation slice boundaries and their first executable edits?

## Out of Scope

- Defining new Battery behavior, new power policy, new lifecycle commands or a new public option.
- Selecting a concrete architecture, protocol version, field layout or slice boundary.
- Performing conflict resolution, implementation, compilation, testing, source inventory or assertion reconciliation.
- Modifying production sources, tests, build infrastructure, `specs/001`, `specs/002` or `specs/003`.
- Executing Git commands, branch changes, index changes, rebase continuation or conflict resolution.
- Running Clarify, Plan, Tasks, Analyze, Implement, slice-review or Convergence.
- Shipping a release or installer, or a product-level app UI redesign. Necessary app-side migration work is not excluded from later implementation scope.

## HOLD Statement

Implementation remains on **HOLD**. This specification is a Specify-stage artifact. It authorizes no implementation, no conflict resolution, no protocol decision, no architecture decision and no slice boundary. Clarify is complete as of 2026-11-25 with the two decisions recorded above, so external requirements review of these artifacts and subsequent Plan drafting may proceed. Implementation remains blocked until the required pre-implementation gates pass: G0/G1 are satisfied, Plan and Tasks are reviewed, and Analyze passes. Convergence plus the required reviews and physical validation must pass before closure. No finding or HOLD status may be closed without sufficient evidence, and every skipped gate or exception requires explicit human approval.

## D06 — hardware-dependent witness scheduling

D06 transfers only execution of `reconstructed_history_cost=PASS` and `installed_ane_recovery=verified_split_adopted` to mandatory S6/T092; both remain OPEN until observed. All implementation, registrations, deterministic gates, both independent reviews and all other local predicates (including NoGain adoption) remain S4b-owned. G4/G5 cannot close without both actual witnesses. See `evidence/strategy-b-D06-decision.md`.
