# S3 Planning Contract — NativeRuntime, FD Transport and Status

**Feature**: `004-upstream-173-battery-parity`

**Status**: Draft planning contract. Not implemented, not accepted.

**Dependencies**: S1 and S2.

## 1. Scope

- NativeRuntime Engine ownership, mask forwarding and command-limit refresh.
- FD transport and process-generation lifetime.
- Status, readiness, model-less startup and lifecycle reporting seams.
- Power-policy lifecycle integration.
- Host-native loop regression tests.

Existing focused test binaries:

- `native-engine-loop`
- `native-fd-transport`
- `native-lifecycle-focused`
- `runtime-status`
- `runtime-metrics`
- `fake-memory`
- `engine-sim`

The FD test target compiles actual `PowerSource.mm`, NativeRuntime and FdTransport with the host Metal stand-in. The native loop binary contains wire, Battery, weights and memory test groups.

## 2. Verified observations

| ID | Observation |
|---|---|
| O1 | Active NativeRuntime already uses nullable Engine ownership from Battery. |
| O2 | Upstream mask forwarding uses `core_.provideMask(mask.requestId, mask.maskWords, mask.forcedTokens)`. |
| O3 | Historical Battery pointer ownership omits forced tokens. |
| O4 | `void refreshCommandLimits() noexcept { core_.refreshCommandLimits(); }` is incompatible with `std::unique_ptr<engine::Engine> core_`. |
| O5 | Active StartEvent callback has upstream `StartFound` telemetry and Battery published capacity in conflicting branches. |
| O6 | Model-less startup calls `readyEventFor` with three arguments, while the target helper takes four including `uint32_t lanes`. |
| O7 | `runtime/main.mm` configures `config.resources.lanes` from native arguments before creating the expensive residency. |
| O8 | Process generation and FD transport lifetime must remain independent from Engine lifetime. |

## 3. Proposed contract

### 3.1 Engine ownership and mask forwarding

- Keep nullable `std::unique_ptr<engine::Engine>` ownership; do not restore a permanently resident Engine.
- Forward the complete mask payload: request identity, mask words and forced tokens.
- No permanent Engine merely to preserve upstream call syntax.
- No pointer path that drops forced tokens.

### 3.2 Command-limit refresh

`refreshCommandLimits()` must act on the live Engine associated with the residency being prepared. Initial startup uses its live Engine; private recovery uses the candidate-owned Engine directly, before adoption. It must never:

- dereference an absent Engine;
- use a stale Engine after release;
- silently no-op while claiming success;
- require a permanently resident Engine.

The exact membership/accessor shape and call ordering remain external source review. The refresh must occur before inference publication of a recovered Engine, and after late ANE setup where applicable.

### 3.3 StartEvent callback and capacity

- Preserve every upstream `StartFound` value.
- Obtain `capacityTokens` from the currently published Engine.
- Missing or invalid published capacity is fail-closed: no fabricated value and no admission on that basis.
- Update request telemetry only after the exact Engine is successfully published.
- Static ReadyEvent context remains the configured ceiling; effective context remains the live Engine value.

### 3.4 Lifecycle contract

- Process generation and FD transport are independent of Engine lifetime.
- Admission is serialized with actual native submission.
- A request admitted before gate closure may complete or cancel with its dependencies intact.
- A cancelled asynchronous restore retains its lane and ownership until the ticket reaches the real drain boundary.
- Exactly one terminal outcome is emitted per request/ticket.
- One ReadyEvent per process generation.
- Status is passive: reads do not restore residency, call `wait_ready` or change lifecycle state.
- Effective context is independent of the configured ceiling and must agree with the live Engine when inference-ready.
- Shutdown is terminal; observer teardown precedes bootstrap destruction.
- With Battery policy disabled, target memory-pressure and reclaim behavior remains active.

### 3.5 Model-less startup

Use the validated configured lane capability for model-less `readyEventFor`. Verify consistency with the supported recovered execution configuration. Do not derive the static context ceiling from recovery capacity and do not fabricate model-derived measurements.

## 4. Required assertions and evidence

| Area | Positive evidence | Negative evidence |
|---|---|---|
| Nullable ownership | Model-less process is control-ready without Engine | No permanent Engine or stale rebinding |
| Mask forwarding | Forced tokens reach the Engine | No call path drops forced tokens |
| Command limits | Matching startup or private candidate Engine is refreshed | No absent/stale Engine dereference |
| StartFound | All upstream values preserved | No dropped telemetry branch |
| Capacity | Published Engine capacity is used | Missing/invalid capacity fails closed; no historical ceiling substitution |
| FD transport | Real `PowerSource.mm`/FdTransport assertions pass | No direct lifecycle-helper substitute for a required FD assertion |
| Admission | Pre-closure work drains; post-closure work rejected | No admission on destroyed/stale Engine |
| Restore cancel | One cancelled DoneEvent after ticket drain | No premature/duplicate terminal event |
| ReadyEvent | Exactly one per generation | No recovery-ready handshake or duplicate event |
| Status | Passive, truthful, generation/revision ordered | No read restores residency or fabricates metrics |
| Shutdown | Terminal in every phase | No later power observation reopens it |
| Disabled mode | Zero Battery transitions | Ordinary memory-pressure/reclaim/thermal/idle behavior unchanged |

## 5. External dependencies

- R-C1: Exact live-Engine access and ordering for `refreshCommandLimits()`.
- R-C2: Exact StartEvent branch reconciliation and published-capacity source.
- R-C3: Model-less lane validation against recovered execution configuration.
- R-C4: Real FD transport assertions that cannot be replaced.
- R-F3: Stale-candidate reaping and worker-slot release API.
- R-T1: Git-safe commands for the focused binaries.

## 6. HOLD

S3 remains on HOLD until S1 and S2 acceptance preconditions are met, the slice is authorized, targeted assertions execute, both reviews close and findings are corrected under a finding-scoped slice-close-hold.
