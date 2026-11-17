# Phase 1 Data Model: Migration Planning Entities and Runtime Contracts

**Feature**: `004-upstream-173-battery-parity`

**Date**: 2026-11-25

**Status**: Planning model. Field names for target-source structures are descriptive unless supplied as verified evidence. This document does not approve a class decomposition or an API.

## 1. Model conventions

| Convention | Meaning |
|---|---|
| **Verified field** | Field, type or relation supplied as a source observation in the design evidence. |
| **Planning field** | Descriptive field needed to express an obligation; the target source may name or structure it differently. |
| **Obligation reference** | `FR-*`, `SC-*` or gate ID from `spec.md`. |
| **External** | The exact target-source form remains external-review work. |

Entities are grouped by governance, wire, lifecycle, retained state and serving. They are not a proposed C++ class hierarchy.

## 2. Entity map

```text
Migration governance
  MigrationInventoryEntry ── ConflictRecord
        │                        │
        └── SemanticIncompatibility
        │
  CoverageRow ── Requirement ── ImplementationSlice ── GateEvidence
        │                              │
        └── Finding ── HOLD ── ReviewRecord

Wire
  ProtocolVersion ── Frame ── StartEventPayload
                        ├── ReadyEvent
                        ├── MaskResponse
                        └── StatusSnapshot

Lifecycle
  ProcessGeneration ── ControlShell ── AdmissionGate
        │                    │
        │                    └── EnginePublication
        └── RetainedGraph ── DisposableResidency
                                  ├── RuntimeModel
                                  ├── Engine
                                  └── Aneresidency

Recovery
  RecoveryCandidate ── ResidencyWorker ── CompletionEnvelope
        │                    │
        └── ResourceAuthorityLease ── ResourceDomainToken

Retained state
  CacheNamespace ── KvTierContract ── StateSource
        │                │
        │                └── PendingOffload
        └── RestoreTransaction ── RestoreSpan
```

## 3. Migration governance entities

### 3.1 MigrationInventoryEntry

One changed path or relevant unchanged/upstream-only dependency.

| Field | Type | Rule |
|---|---|---|
| `path` | repository-relative path | Unique within the inventory. |
| `origin` | enum: `battery`, `upstream`, `both`, `historical-evidence` | Must be supplied by source review. |
| `changeKind` | enum: `modified`, `added`, `deleted`, `renamed`, `auto-merged`, `conflicted` | Automatic merge is not evidence of semantic compatibility. |
| `conflictStatus` | enum: `none`, `textual`, `semantic`, `both`, `unknown` | `unknown` fails G0 closure. |
| `semanticSurfaces` | list of surface IDs | Cache, wire, lifecycle, Metal/ANE, storage, Python, Swift, build, tests. |
| `disposition` | enum: `accepted`, `changed-contract`, `rejected`, `deferred` | `deferred` must name an external owner and blocking gate. |
| `evidence` | list of source references and gate IDs | Must be source-grounded. |
| `historicalEvidenceFile` | boolean | True for the six separately supplied files. |

**Validation**:

- All 154 captured changed paths must appear in the completed inventory.
- All 34 textual conflict paths and 102 conflict-stage records must be dispositioned.
- The 70 automatically merged paths require explicit semantic checks, not only `changeKind = auto-merged`.
- The 44 Battery-matching/upstream-unchanged paths and 6 historical-evidence paths must be accounted for.

### 3.2 ConflictRecord

One textual conflict stage or automatically merged semantic incompatibility.

| Field | Type | Rule |
|---|---|---|
| `id` | stable ID | Never reused. |
| `path` | path | Must resolve to an inventory entry. |
| `stage` | enum: `base`, `ours`, `theirs`, `merged`, `semantic` | Conflict-stage blob or semantic finding. |
| `summary` | text | States the competing contracts. |
| `batteryEvidence` | reference | Source-grounded. |
| `upstreamEvidence` | reference | Source-grounded. |
| `resolution` | text | Must preserve both capability sets or record a changed-contract disposition. |
| `status` | enum: `open`, `dispositioned`, `verified` | `verified` requires reviewer sign-off. |

### 3.3 SemanticIncompatibility

A behavior-level mismatch not visible as a textual conflict.

| Field | Type | Rule |
|---|---|---|
| `id` | stable ID | E01–E03 are examples, not the exhaustive set. |
| `contracts` | list of requirement IDs | At least one per side. |
| `observedBehavior` | text | What the merged tree currently does. |
| `requiredBehavior` | text | Intersection behavior. |
| `evidence` | source references | Must include the actual path/line-level observation. |
| `closure` | `open` / `closed` | Cannot close on a successful merge or test name alone. |

### 3.4 CoverageRow

Existing ledger row in `contracts/coverage.md`. Preserved; not regenerated here.

Required fields remain: requirement IDs, source paragraph/section, positive observation, negative observation, acceptance/evidence method, source status (`CONTRACT`, `HISTORICAL-EVIDENCE`, `UPSTREAM-CAPABILITY`, `UNRESOLVED-SOURCE`, `DEFERRED-PRODUCT`).

### 3.5 ImplementationSlice

| Field | Type | Rule |
|---|---|---|
| `id` | `S1`, `S2`, `S3`, `S4a`, `S4b`, `S5`, `S6` | S4 is an integration group, not a separate execution slice. |
| `scope` | paths/behaviors | Dependency-coherent; no oversized batch. |
| `dependencies` | slice IDs | Must be acyclic. |
| `sourceEvidence` | references | Reviewer-supplied and verified. |
| `firstEdit` | exact file/change | Must be directly executable. |
| `assertions` | list of assertion mappings | See section 10. |
| `targetedCommands` | approved commands | Must be Git-free and operator-approved. |
| `sourceReview` | `open` / `closed` | Independent reviewer. |
| `sliceReview` | `open` / `closed` | Separate review artifact. |
| `findings` | list of Finding IDs | All must close before slice closure. |
| `sliceCloseHold` | `open` / `satisfied` / `not-applicable` | Finding-scoped after correction; not-applicable only with two closed zero-findings reviews. |
| `holdCriteria` | text | Slice-specific. |

### 3.6 Finding, HOLD and GateEvidence

| Entity | Fields | Rules |
|---|---|---|
| `Finding` | `id`, `slice`, `severity`, `evidenceRequired`, `owner`, `status`, `closureEvidence` | No closure without sufficient evidence. |
| `HOLD` | `scope`, `reason`, `blockingGate`, `releaseCondition` | Phase-specific; does not relax automatically. |
| `GateEvidence` | `gate` (G0–G5), `command`, `exitCode`, `skipReason`, `sourceManifest`, `timestamp`, `artifactPath` | Actual exit codes; no pipeline-masked result. |

## 4. Wire entities

### 4.1 ProtocolVersion

| Field | Value | Rule |
|---|---|---|
| `version` | 17 (proposed) | Not executed; subject to Plan acceptance. |
| `frameHeaderBytes` | 16 | Preserved from both target and Battery. |
| `startEventPayloadBytes` | 26 | `u64 + 4×u32 + 2×u8`, packed per codec. |
| `pythonStartFormat` | `"<QIIIIBB"` | Must match native layout exactly. |
| `statusSchema` | Target stage v8 capabilities | Must not regress. |

### 4.2 StartEventPayload

Verified fields plus the Battery addition:

| Field | Type | Source | Validation |
|---|---|---|---|
| `requestId` | `u64` | Upstream | Required request identity. |
| `lane` | `u32` | Upstream | Valid lane range. |
| `matchedPromptTokens` | `u32` | Upstream | Must be ≤ `capacityTokens`. |
| `capacityTokens` | `u32` | Battery | Must be > 0; request-local; from the Engine that served the request. |
| `prefixTokens` | `u32` | Upstream | Telemetry from actual cache outcome. |
| `stateSource` | `u8` enum | Upstream | Must be a valid enum value. |
| `lostState` | `u8` boolean | Upstream | Must be a valid boolean encoding. |

**Invariants**:

- `matchedPromptTokens ≤ capacityTokens`; otherwise reject.
- Zero capacity is invalid.
- Missing capacity is not zero; it is a fail-closed error.
- Native and Python codecs must encode/decode identical bytes.
- Frame header remains 16 bytes.

### 4.3 ReadyEvent

| Field | Rule |
|---|---|
| `maxContextTokens` | Static configured ceiling for the process generation; not the recovered Engine context. |
| `lanes` | Configured lane capability validated before model-less startup. |
| Model-derived measurements | Absent when no model is resident; never fabricated. |
| Emission count | Exactly one per process generation. |

### 4.4 MaskResponse

| Field | Rule |
|---|---|
| `requestId` | Required. |
| `maskWords` | Upstream payload; preserved. |
| `forcedTokens` | Upstream payload; must survive admission, Engine execution and deferred replay. |
| Python format | `"<QQII"` remains the target mask-response format. |
| Empty forced tokens | Valid; distinguished from absent/malformed. |

### 4.5 StatusSnapshot

| Field | Rule |
|---|---|
| `processGeneration` | Orders status across child replacement. |
| `lifecycleRevision` | Orders status within one generation. |
| `controlReady` | Independent of inference readiness. |
| `inferenceReady` | Requires a live Engine and valid effective context. |
| `modelResident` | Physically verified, not inferred from a lifecycle string. |
| `effectiveContextTokens` | Present, positive, ≤ configured ceiling, agrees with live Engine. |
| `modelDerivedMetrics` | Absent when residency is absent. |

## 5. Lifecycle entities

### 5.1 ProcessGeneration

| Field | Rule |
|---|---|
| `identity` | Survives AC → Battery → AC; only child failure creates a new generation. |
| `readyEventEmitted` | One-shot true. |
| `fdTransport` | Alive across intentional suspension. |
| `controlShell` | Model-less capable. |

### 5.2 ControlShell

Owns the protocol/status surface and the one ReadyEvent. Does not permanently own Engine, RuntimeModel or ModelResidency.

### 5.3 AdmissionGate

| State | Meaning |
|---|---|
| `open` | Native submission may be admitted. |
| `closing` | Closure requested; no new admission after the serialized boundary. |
| `closed` | No new admission; admitted work may still drain. |

**Rules**:

- Close before draining.
- Admission is serialized with actual native submission.
- Pre-closure work may complete or cancel with dependencies.
- Post-closure work is rejected even if Python reports stale `inference_ready=true`.
- Gate closure does not cancel resources by itself.

### 5.4 RetainedGraph

Planning contents: backend, memory governor, Cache/StateCache, KV pool/tier/backing, StateStorage/SlotFiles, SSD readers/directory state, WriteBehind intent and retained resource-domain identity.

**Rules**: Survives suspension; not reconstructed on warm recovery; must not retain model/weight/ANE residency.

### 5.5 DisposableResidency

Planning contents: ModelResidency, RuntimeModel, Engine, loaded model/weight images, streamed stores, execution bindings, ANE residency and execution plans.

**Rules**: Released on Battery; rebuilt on AC around the retained graph; destruction order Engine → RuntimeModel → ModelResidency; cold candidate graph last.

### 5.6 EnginePublication

| Field | Rule |
|---|---|
| `engine` | Nullable; non-null only while published. |
| `effectiveContextTokens` | Comes from the published Engine. |
| `commandLimits` | Refreshed on the live Engine. |
| `capacityTelemetry` | Follows the published Engine. |

### 5.7 RecoveryCandidate

| Field | Rule |
|---|---|
| `candidateId` | Stable. |
| `graphAuthority` | Borrowed retained-graph token for warm recovery; candidate-owned token for cold. |
| `privateResidency` | ModelResidency/RuntimeModel/Engine owned until publication or destruction. |
| `observationGeneration` | Captured at construction. |
| `revisionAtConstruction` | Compared at the final fence. |
| `cancelled` | Set by worker-side cancellation check. |
| `queuedForReap` | Owner-side ordered reaping when publication fails. |
| `completed` | Completion envelope delivered exactly once. |

D01: only a first-load private candidate may use bounded upstream startup with exclusive runway in every pass, no external/surviving temporary requests or writes to adopted user backing. Its warmup report is private until successful adoption. D02: Owner retains resolved profile and base calibration record after drain, including accepted StepCosts tables/dispositions and ANE safety/operating state, but adaptive fits may reset. An unadopted candidate cannot replace the record. Warm candidates never need calibration KV scratch.

### 5.8 ResourceAuthorityLease

Move-only planning representation of the exclusive execution authority.

| State | Allowed transition | Preconditions |
|---|---|---|
| `Owner` | → `Worker` | Admission closed; four witnesses satisfied. |
| `Worker` | → `Parked` | Expensive construction/disposal owned by one serial worker; completion envelope prepared. |
| `Parked` | → `Owner` | Owner wake; revision reconciliation; publication or reaping decision. |
| `Worker` | → `Owner` | Only through the same explicit handoff record, not an implicit unlock. |

**Rules**:

- No mutex-only substitute.
- No overlapping authority windows.
- Worker cannot acquire while a driver callback or host-step descendant is owed.
- Authority is parked with the completion envelope or equivalent handoff record.

### 5.9 ResidencyWorker and CompletionEnvelope

The worker performs recovery construction off the safe-point thread. It does not publish lifecycle, write transport or emit ReadyEvent.

CompletionEnvelope planning fields: `candidateId`, `outcome`, `authorityToken`, `workerSlotReleased`, `controlWake`. Completion delivery and worker-slot release are separate observations; an owner wake does not prove the slot is free.

## 6. Retained-state entities

### 6.1 CacheNamespace

Compatibility dimensions preserved from the target:

- combined model-layout digest;
- KV format and layout;
- indexed KV and windowed-layer geometry;
- slot format;
- GDN cached int8 codes or exact representation;
- state-codec block format;
- auxiliary state;
- draft layout and sliding-window geometry;
- RoPE scaling.

**Rule**: Equal byte counts do not establish compatibility. Retained-graph adoption compatibility and persistent-cache namespace compatibility are distinct.

### 6.2 KvTierContract

| Capability | Source | Rule |
|---|---|---|
| `slotBytes(kv::PageForm form)` | Upstream | Full/Slim page-form-aware quota accounting. |
| Retained IO ownership | Battery | Quiescence observation and ownership survive suspension. |
| Window-tail pin accounting | Upstream | Preserved; lane takes back tails its states pin. |
| Template instantiation | Target | `BasicKvPageTier<kv::PageStorage>` remains the implementation family. |

### 6.3 StateSource

| Field | Rule |
|---|---|
| `identity` | Cache namespace + model layout + state representation. |
| `immutability` | Retained disk state is immutable for restore purposes. |
| `retryability` | Destination failure does not invalidate the source unless the source is proven invalid. |
| `sha256` | Covers serialized cached representation plus accompanying window. |

### 6.4 PendingOffload

| Field | Rule |
|---|---|
| `requestId`/boundary` | Retained accounting. |
| `writeState` | `pending`, `succeeded`, `failed`. |
| `reusable` | False until successful completion. |
| `published` | False before successful write. |
| `quota/accounting` | Retained while pending. |
| On failure | Discard failed publication; preserve KV boundary; report `lostState = true`; cold fallback remains possible. |

### 6.5 RestoreTransaction

| Field | Rule |
|---|---|
| `source` | Immutable retained source. |
| `spans` | Exact descriptors copied before moving into asynchronous read. |
| `landing` | Target cached landing representation. |
| `window` | Included in SHA-256 scope. |
| `state` | `reading`, `verifying`, `committing`, `committed`, `cancelled`, `failed`. |
| `publishedLengths` | Only after integrity verification. |
| `promotion` | `promoteRead(index, lengths)` only after commit. |

**State transitions**:

```text
reading → verifying → committed      (only successful path)
reading → cancelled                   (cancel wins before terminal commit)
verifying → failed                    (hash/format failure; no destination publication)
verifying → cancelled                 (cancel wins before terminal commit)
committed → (terminal)
failed → (terminal for this attempt; source remains retryable)
cancelled → (terminal for this request; source remains retryable)
```

**Invariants**:

- No partial destination publication.
- No length publication before hash verification.
- Cancellation that wins before terminal commit prevents publication.
- Successful state is committed once.
- A failed destination does not corrupt the source.

### 6.6 DeferredMaskRecord

Planning named record replacing the two-element pair:

| Field | Type | Rule |
|---|---|---|
| `requestId` | `u64` | Owning identity. |
| `maskWords` | owning `std::vector<uint32_t>` | Complete mask payload. |
| `forcedTokens` | owning `std::vector<uint32_t>` | Must survive deferral even when non-empty. |
| `sequence` | planning field | Preserves writer-interval order. |

**Replay rule**: Replay both vectors only if the request still exists. A removed/cancelled request receives no deferred work and no duplicate terminal outcome.

## 7. Serving entities

### 7.1 PythonLifecycleCache

D03: one immutable, validated NativeBackend readiness snapshot (including inference readiness and effective context) is consumed by Frontend; no duplicate lifecycle cache or synchronization callbacks. Preserve real replacement-child tokenizer binding; native admission stays final. The optional JSONL diagnostic trace is not a state owner or acceptance requirement.

| Field | Rule |
|---|---|
| `generation` | Captured per asynchronous status request; old-generation completions discarded. |
| `revision` | Lower revisions ignored within the current generation. |
| `freshness` | Bounded; expired/missing state closes Python admission and schedules one passive refresh. |
| `suspendedRefresh` | Same bounded rate; not busy polling. |
| `waitReady` | Not called merely because `inference_ready` became false. |

### 7.2 PublicOptionChain

`--pause-on-battery` remains default off and is forwarded through launcher, Python serve options, server and native arguments. No additional policy selector is added.

### 7.3 AssertionReconciliationRow

| Field | Rule |
|---|---|
| `originalSide` | Battery or upstream. |
| `originalTest` | Identity. |
| `fixtureStimulus` | Setup and controlled seam. |
| `originalPredicate` | Exact observable, including negative/boundary. |
| `targetContract` | Requirement ID. |
| `replacementAssertion` | Preserved or source-grounded replacement. |
| `registrationWitness` | Registration plus execution witness. |
| `disposition` | Preserved / changed-contract / rejected with evidence. |

## 8. Relationship and ordering invariants

1. `ProcessGeneration` owns `ControlShell` and `RetainedGraph`; it does not permanently own `Engine`.
2. `RetainedGraph` outlives `DisposableResidency`; warm recovery borrows it, cold recovery may own a candidate graph until transfer.
3. `DisposableResidency` owns `RuntimeModel` and `Engine`; destruction is Engine → RuntimeModel → ModelResidency → candidate-owned graph.
4. `AdmissionGate` closes before `ResourceAuthorityLease` moves Owner → Worker.
5. `RecoveryCandidate` construction is off the safe point; publication is owner-only and two-phase.
6. `EnginePublication` occurs before effective-context publication; admission opens only after the final revision fence.
7. `RestoreTransaction` commits before state lengths are published or `promoteRead` runs.
8. `PendingOffload` becomes reusable only after successful write and completion processing.
9. Exactly one terminal outcome exists per admitted request, cancelled restore or stale candidate.
10. Shutdown destroys observers before Bootstrap and cannot be reopened.

## 9. Validation rules

| Rule | Failure behavior |
|---|---|
| Protocol version mismatch or malformed/truncated frame | Fail closed; correct request-scoped or fatal classification. |
| Invalid enum/boolean in StartEvent | Reject; no partial decode. |
| `capacityTokens == 0` or `matchedPromptTokens > capacityTokens` | Reject as request-scoped nonretryable error; no fabricated telemetry. |
| Missing/invalid published Engine capacity | Fail closed; no admission. |
| Effective context absent, non-positive, over ceiling or disagreeing with live Engine | Inference-ready status invalid; fail closed. |
| Stale process generation or lower lifecycle revision | Discard status completion. |
| Incompatible/unavailable retained state | Cold fallback; do not corrupt source. |
| Hash mismatch, truncated payload or destination failure | No destination publication; source remains retryable. |
| Pending offload requested as reusable | Refuse acquisition; keep internal ownership/accounting. |
| Authority handoff with any open witness | Refuse handoff. |
| Stale candidate completion | Ordered reaping; no publication. |
| Shutdown during any phase | Terminal; later power observations ignored. |

## 10. State transition summaries

### 10.1 Native lifecycle (planning states)

```text
Cold/Model-less ──AC──> Recovering ──publish──> Ready
      ▲                    │                   │
      │                    │ fail/cancel       │ Battery
      │                    ▼                   ▼
      └──────────────── Suspended <──── Draining/Releasing
                           │
                           └──Shutdown──> Terminal
```

### 10.2 Three AC-during-release branches

| Branch | Physical state | Required outcome |
|---|---|---|
| Before destructive disposal | Existing Engine/RuntimeModel/graph intact | Cancel drain; reopen admission; no destroy/reload. |
| Disposal started, no complete receipt | Destruction may be in progress | Admission stays closed; reconcile worker outcome; do not reuse Engine. |
| Release committed / physical detachment before stale Suspend publication | Model-less | Reject stale publication; reconcile as Suspended; ordinary revision-fenced recovery. |

### 10.3 Python status ordering

```text
newer generation/revision ──> accept and update snapshot
older generation ───────────> discard
older revision in same gen ─> discard
malformed/inconsistent ─────> fail closed; close admission; passive refresh
```

## 11. Out of scope for this data model

- Concrete C++ class declarations, templates, accessors or ABI.
- Exact target API names for files not supplied as observations.
- Final slice boundaries, test counts or command forms.
- Any claim that a state transition has been implemented or tested.
