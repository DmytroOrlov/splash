# Implementation Plan: Splash 1.7.3 Battery Warm-Recovery Parity Migration

**Branch**: `004-upstream-173-battery-parity` | **Date**: 2026-11-25 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `specs/004-upstream-173-battery-parity/spec.md`

**Status**: Design accepted; G0 inventory and Plan/Tasks acceptance records are present. Implementation remains on HOLD until G2 and owning-slice authorization.

## Summary

> Migrate Battery commit `88ddfcf8` from Splash 1.6.1 onto target upstream `d40c250f` (Splash 1.7.3), preserving the existing three-stratum lifetime contract, same-generation warm recovery, exclusive resource authority, transactional state restoration, fail-closed admission and lifecycle reporting, and the full target-upstream capability union. Retain the upstream execution, model-loading, cache-format and scheduling semantics rather than replacing them with historical implementations. Deliver dependency-coherent slices with assertion-level test migration, targeted validation, independent external source-level review, separate slice-review, and finding-scoped slice-close-hold. The accepted plan records the migration dispositions and seven execution units; all slice-level implementation and execution evidence remains mandatory.

This is a semantic migration of an accepted Battery warm-recovery implementation, not a new feature design. The plan records supplied source observations and proposed migration decisions separately from remaining external source-review work. The inventory records path-specific migration dispositions rather than claiming the captured merge is correct. No implementation test or physical gate has run.

## Technical Context

**Language/Version**: C++20 and Objective-C++ for the native runtime; existing Python 3 server and public serving launcher; existing Swift macOS application. No new language or runtime is introduced.

**Primary Dependencies**: Existing Splash Apple Silicon runtime, Metal and ANE execution, native binary protocol, model loading, persistent storage, test infrastructure and build identity. No additional framework, dependency, provider, cache implementation or lifecycle state machine is introduced.

**Storage**: Existing process-local retained Cache/KV/StateCache/SlotFile/WriteBehind graph; existing disk-backed immutable state sources; persistent-cache namespace derived from model layout and KV/state formats. No database and no second cache implementation.

**Testing**: Existing native C++ test binaries and protocol peer/golden-vector fixtures; Python `unittest` suites; Swift XCTest via the existing package. Targeted commands require external approval because several repository targets invoke Git. No test or build is executed by this planning invocation.

**Target Platform**: macOS on Apple Silicon, using Metal and ANE execution. The physical validation host and installed model artifacts are operator-supplied and not established by this plan.

**Project Type**: Native inference runtime plus Python serving layer plus macOS desktop application in one repository.

**Performance Goals**: No new numerical performance SLA. Preserve target-upstream pipelined ANE prefill, concurrency 1–8, decode/prefill mechanisms, memory-pressure and reclaim behavior, cache-format semantics and scheduling. Physical evidence must show objective release of expensive residency and actual retained-prefix/state reuse with suffix-only prefill.

**Constraints**:
- Satisfy the Battery behavioral contract AND the target-upstream capability union; neither side wins wholesale.
- Fail closed on missing, malformed, inconsistent or incompatible state, and on missing or invalid published Engine capacity.
- Do not add a parallel cache implementation, a provider-specific lifecycle state machine, another power-policy selector or a second scheduling contract.
- Do not inspect production sources, resolve conflicts, perform repository-wide discovery, run builds or tests, or perform Git operations in this planning invocation.
- Git, including read-only and indirect invocations, remains human-owned. An unverified Make target is not agent-safe, and `make -n` is not a safe substitute.
- G0 path-specific dispositions are archived; no implementation result is claimed.

**Scale/Scope**: Captured migration surface of 154 changed paths, 34 textual conflict paths, 102 conflict-stage blobs, 70 automatically merged paths, 44 paths matching Battery while upstream is unchanged relative to the historical base, and 6 historical-evidence paths supplied separately. The specification contains 184 requirements in `B00…B22`, `U01…U08`, `E01…E03`, GOV and NFR groups. Six integration groups define seven accepted execution units (S1, S2, S3, S4a, S4b, S5, S6).

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

### Initial Check (pre-research)

| Principle | Assessment for this plan | Status |
|---|---|---|
| I. Inference Correctness Over Optimization | Warm-recovery capability and reuse of proven-compatible retained state are mandatory under Q1 and FR-B15; correct cold fallback is mandatory when that state is unavailable or unsafe; upstream execution, model-loading, cache-format and scheduling semantics are retained. | PASS as a design obligation |
| II. Explicit Ownership for Concurrent Lifecycles | The plan requires explicit retained/disposable ownership, move-only resource authority, admission-before-submission, and exact Engine ownership. Exact ANE late-split binding remains external source work. | PASS with an open source dependency; no exception requested |
| III. One Authoritative Lifecycle Owner | Native owner/safe point owns publication and admission; the recovery worker constructs only; Python and power callbacks remain passive inputs. | PASS |
| IV. Suspension and Destructive Teardown Are Distinct | Three-stratum lifetime, retained graph survival, no child restart, and three AC-during-release branches are preserved. | PASS |
| V. Cache Reuse Requires Proven Lifetime and Compatibility | Retained state requires compatible backing and identity; SHA-256 covers serialized cached representation plus window; incompatible or unavailable state falls back cold. Exact target namespace mapping remains external review. | PASS with an open source dependency; no exception requested |
| VI. Newer Lifecycle Intent Takes Precedence | Native revision fences and Python generation/revision ordering are required; stale candidates are reaped rather than published. | PASS |
| VII. Model-Less Control Plane Is Truthful | ReadyEvent remains the static configured ceiling; model-derived values are absent rather than fabricated; passive reads never restore residency. Model-less lane population remains external review. | PASS with an open source dependency; no exception requested |
| VIII. Observability Is Passive and Correctly Attributed | Capacity comes from the Engine that served the request; prefix/state telemetry reflects actual cache/restore outcome; missing measurements are absence. | PASS |
| IX. Preserve Proven Architecture | No parallel cache, provider-specific lifecycle machine or new policy selector; the KvTier capability union is integrated into the existing template/tier, not duplicated. | PASS |
| X. Concurrency Claims Require Deterministic Evidence | Required negative evidence covers deferred forced masks, cancellation, drain witnesses, stale publication and terminal outcomes; sleeps are prohibited as proof. | PASS as an evidence obligation |
| XI. Resource Release Must Be Real | The plan requires objective physical release evidence and forbids long-lived references retaining released residency. Physical proof is not yet executed. | PASS with a pending physical gate; no exception requested |
| XII. Evidence Before Architecture | Decisions are tied to verified source observations and the accepted inventory. | PASS at planning level |

**Compliance dispositions (no waiver):**

The current inventory and design decisions are recorded under §8 and in the evidence records. Actual S4a executable closure, S4b workload/profile bindings and feasibility, assertion-level dispositions, exact approved commands and physical evidence remain mandatory at the owning authorizations and gates. Separate independent reviews and applicable finding-scoped closure remain mandatory.

No constitution exception is implicitly approved. If later source evidence shows that a proposed decision conflicts with a principle, the slice must HOLD and the conflict must be resolved explicitly.

### Post-Design Check (after Phase 1 artifacts)

| Principle | Post-design assessment | Status |
|---|---|---|
| I | `research.md` and `contracts/S1`–`S6` retain upstream semantics and cold fallback; no optimization is allowed to change model output. | PASS |
| II | Ownership relations are explicit in `data-model.md` and `contracts/S3`/`S4`; the ANE binding remains an explicit external dependency, not an assumed implementation. | PASS with open source dependency |
| III | Lifecycle ownership is recorded once: native owner publishes; worker constructs; Python/status/power remain passive. | PASS |
| IV | Suspension and destructive teardown remain distinct across the retained graph and disposable residency. | PASS |
| V | Cache identity dimensions, transactional restore hashing and immutable-source retry semantics are preserved; the exact target namespace formula is not invented. | PASS with open source dependency |
| VI | Revision fences, generation ordering and stale-candidate reaping are preserved in the design and evidence contracts. | PASS |
| VII | Static ReadyEvent context and truthful model-less status are preserved; configured lanes are used for model-less startup subject to validation. | PASS with open source dependency |
| VIII | Capacity and prefix/state attribution remain truthful and passive. | PASS |
| IX | The KvTier union and deferred-mask record extend existing owners rather than creating parallel mechanisms. | PASS |
| X | Test contracts require assertion-level negative evidence at ownership boundaries. | PASS as an evidence obligation |
| XI | Physical evidence remains a separate mandatory gate; no structural-only claim is accepted. | PASS with pending physical gate |
| XII | Accepted source inventory and design dispositions precede implementation; exact owning-slice evidence remains mandatory. | PASS at planning level |

## Project Structure

### Documentation (this feature)

```text
specs/004-upstream-173-battery-parity/
├── plan.md                  # This file
├── research.md              # Phase 0: observations, decisions, open external work
├── data-model.md            # Phase 1: planning entities and state transitions
├── quickstart.md            # Phase 1: validation/run guide (not executed)
├── contracts/
│   ├── battery-88ddfcf8.md  # Existing historical contract; preserved byte-for-byte
│   ├── coverage.md          # Existing coverage ledger; preserved byte-for-byte
│   ├── S1-wire-protocol.md
│   ├── S2-host-engine-retained-cache.md
│   ├── S3-nativeruntime-fd-status.md
│   ├── S4-native-model-residency.md
│   ├── S5-public-serving.md
│   └── S6-integration-evidence.md
└── checklists/
    └── requirements.md      # Existing requirements checklist; preserved byte-for-byte
```

`tasks.md` is the reviewed execution index; its acceptance record binds the current artifact.

### Source Code (repository root)

The following are planning touchpoints established by the supplied evidence. This is not a repository inventory and does not claim a complete source map.

```text
runtime/
├── engine/
│   ├── Protocol.hpp / Protocol.cpp
│   ├── Cache.hpp
│   ├── KvTier.hpp
│   ├── KvPageTier.cpp
│   ├── Engine (request, mask, drain and deferred-writer paths)
│   ├── NativeRuntime (Engine ownership, status, admission)
│   ├── Metal execution / backend async state
│   ├── ANE handoff and governor paths
│   ├── transactional Qwen state storage
│   ├── ModelResidency / RuntimeResources / RuntimeModel
│   └── Bootstrap / recovery candidates
└── main.mm

server/
├── protocol.py
└── backend.py

dev/
├── Makefile
├── native.mk
└── tests/
    ├── engine/ (ProtocolPeer.cpp, protocol_test.cpp and focused binaries)
    └── server/ (test_protocol_python and related suites)

app/                         # Swift macOS application and Swift tests
```

**Structure Decision**: Preserve the existing monorepo and existing ownership boundaries. Planning artifacts are written only under `specs/004-upstream-173-battery-parity/`. No new top-level project, framework, cache or lifecycle component is introduced. Production files are touched only by later authorized slices, within the existing native, Python, Swift and build-registration structure.

## Complexity Tracking

No constitution violation or exception is requested. No fourth project, parallel state machine, alternate cache implementation or new policy layer is approved. The following are acceptance dependencies, not exceptions:

| Dependency | Why it matters | Resolution owner |
|---|---|---|
| G0 per-path semantic inventory | Without it, the plan cannot claim that all 154 paths and auto-merged semantic conflicts are dispositioned | External reviewer + operator |
| S4 slice boundaries and gates | The integrated native library cannot be accepted as one oversized or unverifiable batch | External reviewer |
| ANE late-split binding and exception-safe install | The current merge refers to stale `RuntimeResources` members; inventing an API would violate Principle XII | External reviewer |
| Assertion-union dispositions | Test names, binaries and historical counts are insufficient; predicates must be mapped | External reviewer |
| Git-safe command matrix | Repository Make targets invoke Git, which is human-owned | External reviewer + operator |
| Physical matrix availability | Physical release and reuse cannot be proven by structure alone | Operator |
| Independent review invocation | RESOLVED: separate independent agent sessions in addition to external source-level review; finding-scoped slice-close-hold after corrections | External reviewer |

## Plan Body

### 1. Binding migration invariants

1. **Three strata**: process/control generation → retained RuntimeResources graph → disposable ModelResidency/RuntimeModel/Engine. Battery removes only the disposable stratum; AC rebuilds only that stratum around the same retained graph in the same native generation.
2. **One ReadyEvent per process generation**. `inference_ready` may toggle; the control shell handshake does not repeat.
3. **Exclusive authority** moves Owner → Worker → Parked → Owner only after closed admission, drained requests/commands/tickets/masks/restores/completions, quiescent retained IO, and retired callbacks/descendants.
4. **Transactional state**: immutable retained sources; no partial destination publication; SHA-256 over the exact serialized cached representation plus window; linearizable finish/cancel; pending offload is not reusable before successful write.
5. **Fail closed**: unknown power, missing/invalid capacity, incompatible state, stale generation/revision, malformed protocol data and over-ceiling context all fall back or reject without opening admission.
6. **Passive observability**: status/readiness reads never load weights, restore residency, call `wait_ready` or change lifecycle state.
7. **Upstream semantics retained**: execution, model loading, cache formats, WriteBehind scheduling, memory-pressure/reclaim, ANE pipelining and concurrency are not replaced by historical Battery implementations.
8. **Terminal Shutdown**: observer teardown precedes Bootstrap teardown; later power observations and stale candidates cannot reopen it.

### 2. Design decisions carried into Phase 1

| Design | Planning decision | Artifact reference |
|---|---|---|
| A — Wire capability union | Coordinated protocol version 17 with merged StartEvent `<QIIIIBB` (26-byte payload), 16-byte frame header, preserved upstream frame types/enums/limits/status schema; invalid capacity and matched > capacity rejected; no legacy decode. | `research.md` D-A; `contracts/S1-wire-protocol.md` |
| B — Host cache, Engine, retained IO | Merge upstream Full/Slim `slotBytes(PageForm)` with Battery retained IO/quiescence; one template-based tier, no second tier; named owning deferred-mask record; independent drain barriers; truthful failed-offload behavior; WriteBehind timing/order/budget preserved. | `research.md` D-B; `contracts/S2-host-engine-retained-cache.md` |
| C — NativeRuntime, transport, status | Nullable Engine ownership plus complete forced-token mask payload; Startup refresh targets its live Engine; private recovery refresh targets the candidate's own Engine before publication; StartFound telemetry preserved; capacity from the published Engine or fail closed; process/FD lifetime independent of Engine lifetime. | `research.md` D-C; `contracts/S3-nativeruntime-fd-status.md` |
| D — Transactional model state | Preserve target cached-state staging, format conversion, length publication and `promoteRead`; hash serialized cached representation plus window; copy restore spans before async move; retain linearizable finish/cancel and immutable retryable source. | `research.md` D-D; `contracts/S4-native-model-residency.md` |
| E — Resource domain, Metal, ANE | Preserve Owner → Worker → Parked → Owner; attach Battery callback seat to target `commitSubmission(sequence, command, dispatchCount, completion, commitEncoded)`; retire seats on every completion/failure path; retain ANE handoff/governor authority. | `research.md` D-E; `contracts/S4-native-model-residency.md` |
| F — ModelResidency and Bootstrap | Preserve the same-generation resolved execution profile and CPU-only calibration state; use already-funded runway only for cold-first bounded upstream startup on exclusively owned private runway (D01); keep late ANE setup with disposable residency; never invoke the startup runway warmup on a populated retained graph; destroy Engine → RuntimeModel → ModelResidency, candidate graph last; warm recovery borrows the retained graph; model-less startup uses validated configured lanes; cache identity retains all target dimensions; owner-only publication and terminal Shutdown. | `research.md` D-F; `contracts/S4-native-model-residency.md` |
| G — Python, CLI, Swift | Preserve target cache telemetry with Battery capacity; complete codec/constructor/fixture contract; one validated backend readiness snapshot, generation/revision freshness, passive readiness; remove only optional SPLASH_START_EVIDENCE trace (D03); default-off `--pause-on-battery` chain; existing image/request/scoring/draft/status semantics; explicit Swift locales. | `research.md` D-G; `contracts/S5-public-serving.md` |

Full decision rationale, alternatives and unresolved work are in `research.md`. Interface and ownership obligations are in the six planning contracts.

### 3. Proposed delivery groups

The operator and independent technical reviewer accepted S1 → S2 → S3 → S4a → S4b → S5 → S6. S4 remains an integration group. S4a owns low-level retirement, writer authority and transactional storage; S4b owns production lifecycle wiring, reaping, recovery preparation and native startup. Actual S4a production-object closure is verified at S4a authorization, not before S1.

| Group | Scope | Dependencies | Primary evidence |
|---|---|---|---|
| **S1 — Wire and build registration** | `runtime/engine/Protocol.hpp`, `runtime/engine/Protocol.cpp`, `server/protocol.py`, required `dev/native.mk` reconciliation. Preserve upstream `TEST_DRAFT_VOCABULARY` and Battery writer/domain/snapshot registrations. | None within this plan; build registration must be approved before execution | `ProtocolPeer`, native/Python protocol suites, golden vectors, native peer fixtures; candidate Python gate `dev.tests.server.test_protocol_python` |
| **S2 — Host Engine, Cache, KV and authority** | Retained-cache contracts, Engine request/deferred-writer behavior, host resource-domain authority, memory governor/ledger, Host test doubles and affected CPU regressions. | S1 for codec/test peer consistency where registration crosses groups; otherwise independently reviewable | `engine-cache`, `cache-property`, `kv-page-cache`, `kv-page-tier-host`, `engine`, `memory-governor`, `memory-ledger`, `weight-residency` |
| **S3 — NativeRuntime and FD lifecycle** | NativeRuntime, FD transport, status, power-policy lifecycle seams and host-native loop regressions. | S1 and S2 | `native-engine-loop`, `native-fd-transport`, `native-lifecycle-focused`, `runtime-status`, `runtime-metrics`, `fake-memory`, `engine-sim` |
| **S4 — Native model and residency integration** | Metal/ANE authority, weight-image writer ownership, transactional Qwen storage, ModelResidency/RuntimeResources, RuntimeModel integration, bootstrap/recovery, native startup/options and affected native tests. | S2 and S3; integrated native library boundaries | `runtime-bootstrap`, `runtime-resources`, `qwen-state-storage`, writer-authority and related tests linking `build/engine/libsplash.a` |
| **S5 — Public serving integration** | Remaining Python server, launcher, CLI, Swift app and regressions; public argument propagation, default-off startup, image support, request-scoped failures, lifecycle freshness, effective context and telemetry. | S4 for compatible native execution | Targeted Python suites; `swift test --package-path app --no-parallel` |
| **S6 — Final integration and evidence** | Cross-group assertion-union reconciliation, integration scenarios, repository validation, physical Apple Silicon validation and Convergence. | All prior groups | Operator-run repository gates, physical evidence archive, Convergence |

**Boundary rules:**

- S4 is an integration group, not a claim that all integrated native work fits one low-capacity agent invocation.
- S6 is not a holding area for known uncorrected defects in earlier accepted slices. Every earlier slice must satisfy its own acceptance and both reviews.
- No deferred, skipped or weakened per-slice testing is approved by this plan.
- The exact first edit, test commands and HOLD criteria for each slice remain reviewer-supplied before implementation authorization.

### 4. Test execution and Git boundary

Verified from the supplied build evidence:

- `dev/Makefile` defines `RELEASE_VERSION ?= $(shell git describe --tags --always)`.
- `dev/Makefile` defines `check: check-source check-native-engine check-python check-app`.
- `check-source` invokes Git directly; its architecture dependency invokes Git through `check_architecture.py`.
- `test-python` depends on the production native target.
- `build_identity.py` computes deterministic identity from runtime sources and build constants and does not require Git.

Therefore:

1. The human operator executes all Git-dependent repository gates, including `make check` and anything that expands Git through Make, scripts or architecture checks.
2. The agent may execute only concrete targeted commands whose complete invocation path has been approved as Git-free.
3. An unverified Make target is not automatically agent-safe. `make -n` is not an acceptable substitute for checking Git-dependent expansion.
4. Do not alter build or architecture checks to avoid operator-owned Git operations.
5. Do not substitute a fake Git executable or fabricate success.
6. Record actual exit codes and source identity; do not mask failures with pipelines.
7. Retain all applicable repository gates, including sanitizer and hardware-dependent checks.
8. The external reviewer supplies the exact approved commands with each implementation slice.

No command in this plan has been executed. The candidate commands named in `quickstart.md` are not approved merely by appearing there.

### 5. Assertion-level reconciliation

Every migrated test must preserve its original observable predicate and negative assertion, not merely its name. The reviewer-owned mapping columns are:

| Original side and test | Original fixture and stimulus | Original predicate | Target contract | Replacement or preserved assertion | Registration and execution witness | Disposition |
|---|---|---|---|---|---|---|
| Battery or upstream test identity | Setup, inputs, controlled seams | Exact observable predicate, including negative/boundary cases | Requirement ID and target behavior | Preserved assertion or source-grounded replacement | Binary/suite registration plus execution witness | Preserved / changed-contract / rejected with evidence |

Rules:

- A changed-contract disposition requires source evidence and a corresponding replacement assertion.
- A test binary passing without executing a migrated predicate does not establish preservation.
- Test definitions, registrations, fixtures and actual assertions are preserved; a filtered run with zero executed tests fails.
- No historical count (including the 36-case reconciliation) is a current pass threshold. The historical 36-case reconciliation must be re-derived against the target.
- Required new negative evidence includes: non-empty forced tokens surviving deferred-mask processing; cancelled/removed requests receiving no deferred work; no duplicate terminal outcome; no partial destination publication; pending offload not reusable; failed offload preserves the KV boundary and reports `lostState` truthfully.

### 6. Representative physical matrix

The target documentation supports these candidate families:

| Candidate | Mechanism coverage | Planning status |
|---|---|---|
| `mlx-community/Qwen3.8-27B-4bit` | Recurrent GDN/composite-state recovery | Candidate, not a claim of installed availability |
| `mlx-community/flint-mixed-3-4bit` | Windowed attention and state-tail behavior | Candidate, not a claim of installed availability |
| Inkling-2-Mini | Window-tail and draft behavior; applicable image/vision paths | Candidate, not a claim of installed availability |

Before final physical-matrix acceptance, the operator must validate exact hardware availability, installed artifacts, applicable cached-state formats and mechanism coverage. Select GDN and one verified window-tail representative (prefer vision-enabled Inkling if it covers tail); add another only if a materially distinct mechanism remains uncovered. The matrix must include at least two populated Battery/AC cycles per mechanism and observe:

- unchanged native process identity and exactly one ReadyEvent;
- objective expensive-residency release;
- retained-graph identity;
- actual restored state boundaries;
- suffix-only prefill.

Direct observations remain separate from deterministic proofs. No privileged or unavailable measurement is claimed. Q2's deterministic obligations for remaining families, formats and execution paths remain binding.

### 7. Review workflow and HOLD conditions

Each implementation slice requires, in order:

1. External reviewer authorization based on verified source evidence.
2. Complete implementation of the prescribed slice.
3. Targeted acceptance execution with recorded exit codes and source identity.
4. Independent external source-level review.
5. A separate independent slice-review.
6. Findings correction where necessary.
7. Finding-scoped slice-close-hold after correction if either review finds issues; otherwise record two closed zero-findings reviews.

The captured project and searched workflow locations did not contain `slice-review` or `slice-close-hold` definitions. This does not establish that the capabilities are globally unavailable. No slash-command name is invented. The operator has confirmed the invocation mechanism: the external reviewer performs independent source-level review, and a separate independent agent session performs slice-review for every implementation slice. After findings are corrected, slice-close-hold examines only the changes and remaining findings. Both reviews are mandatory; no gate is waived.

Slice HOLD remains until both reviews close and findings are corrected. Plan acceptance is recorded separately; implementation HOLD remains until G2 and owning-slice authorization. Final acceptance HOLD remains until Convergence, repository gates, physical validation and applicable human approvals complete.

### 8. Acceptance dependencies and dispositions

Strategy B D01–D05 is operator-approved for remaining tasks only. Preserve existing S1–S4a acceptances. Use shared startup assembly and one modelContext implementation, not alternate inference bindings; retain resolved placement/base calibration and safety decisions but not detailed adaptive history. Use one predicate ledger and final frozen-source sequence, equivalent gate accounting only after actual equivalence proof, and the mechanism-based physical matrix. Measure the resolved engine against upstream's 31,209 reference with unchanged counting/layer rules; any bounded Battery allowance needs separate operator approval. Historical 36,606 is not an automatic allowance. See `evidence/strategy-b-decisions.md`.

1. G0: accepted per-path inventory and migration dispositions recorded in evidence/g0-inventory-acceptance.md; no implementation proof claimed.
2. S4a/S4b boundaries accepted by operator; actual production-object/generated-input/shader closure and original flags at S4a authorization. Full native library and integration at S4b.
3. Recovery preparation design: preserve resolved execution profile and accepted CPU-only calibration state across warm recovery; cold-first shares upstream bounded startup on its exclusively owned runway; adaptive fits may reset (D02). Exact runway fences, allocation feasibility, late-split installation and negative tests at S4b authorization and acceptance. See the updated S4 contract.
4. Assertion dispositions: mandatory per owning slice, final union at S6. No known local defect may be deferred.
5. Git-free commands: exact commands per owning slice before execution; operator owns Git-dependent gates.
6. Physical configuration: representative mechanism coverage and actual hardware validation at S6; no deterministic obligation waived.
7. Independent review mechanism resolved: two independent reviews per slice, finding-scoped closure after correction.

Exact namespace mapping, lane validation and implementation hook placement are external-review preparation obligations of their owning slices.

### 9. Bounded consistency check

One bounded consistency check was performed against the specification, the accepted Q1/Q2 decisions and the supplied design evidence:

| Check | Result |
|---|---|
| Summary uses the prescribed migration text | PASS |
| Protocol v17/26-byte StartEvent keeps the 16-byte frame header and preserves upstream frame types, enums, limits and status schema | PASS as a proposed planning decision; not executed |
| Battery per-request capacity and upstream prefix/state telemetry both remain in the wire contract | PASS |
| Forced tokens survive admission and deferred-writer replay, with negative evidence | PASS as a contract requirement |
| Retained graph / disposable residency distinction and destruction order match the three-stratum contract | PASS |
| Q1 retention decision is preserved (no additional Battery eviction policy; compatible state reused; cold fallback limited) | PASS |
| Q2 representative mechanism coverage is preserved (GDN/composite state, window-tail, repeated cycles) | PASS |
| Transactional restore hashes serialized cached representation, not transformed running state | PASS |
| Metal callback seat is attached to the target submission sequence and retired on all paths | PASS as a proposed planning decision |
| Model-less ReadyEvent uses configured lanes and truthful absent measurements | PASS with external validation dependency |
| No production, test, build or historical-spec file was modified | PASS |
| No Git, build, test, source-inventory or conflict-resolution action was performed | PASS |
| G0 and slice boundaries recorded; exact implementation evidence remains at owning gates | Current disposition |

No inconsistency requiring a plan rewrite was found within this bounded check. This is not a source-level validation of the proposed decisions.

## Generated Artifacts

- `plan.md` (this file)
- `research.md`
- `data-model.md`
- `contracts/S1-wire-protocol.md`
- `contracts/S2-host-engine-retained-cache.md`
- `contracts/S3-nativeruntime-fd-status.md`
- `contracts/S4-native-model-residency.md`
- `contracts/S5-public-serving.md`
- `contracts/S6-integration-evidence.md`
- `quickstart.md`

Preserved unchanged: `contracts/battery-88ddfcf8.md`, `contracts/coverage.md`, `checklists/requirements.md`, `spec.md`.

## HOLD Statement

Plan/Tasks design acceptance and G0/G1 are recorded. Final G2 and Phase 2 preparation remain on HOLD. No production or test change or execution is authorized by this record.


## Independent technical review disposition

See `research.md`, Independent technical review disposition
(2026-11-25), and the corresponding owning tasks.
These corrections refine the design above.
The original review did not itself close acceptance; see the subsequent design and inventory records. Actual link closure, implementation evidence and final G2 remain mandatory.

## D06 — hardware-dependent witness scheduling

D06 transfers only execution of `reconstructed_history_cost=PASS` and `installed_ane_recovery=verified_split_adopted` to mandatory S6/T092; both remain OPEN until observed. All implementation, registrations, deterministic gates, both independent reviews and all other local predicates (including NoGain adoption) remain S4b-owned. G4/G5 cannot close without both actual witnesses. See `evidence/strategy-b-D06-decision.md`.
