# S2 Planning Contract — Host Engine, Cache, KV and Authority

**Feature**: `004-upstream-173-battery-parity`

**Status**: Draft planning contract. Not implemented, not accepted.

**Dependencies**: S1 where codec/test-peer registration crosses the host Engine boundary; otherwise independently reviewable.

## 1. Scope

- Retained-cache contracts (`Cache.hpp`, `KvTier.hpp`, `KvPageTier.cpp` and implementations/test doubles).
- Engine request handling, deferred writer masks, drain and terminal outcomes.
- Host resource-domain authority and memory governor/ledger integration.
- Host test doubles and affected CPU regressions.

Existing focused test binaries:

- `engine-cache`
- `cache-property`
- `kv-page-cache`
- `kv-page-tier-host`
- `engine`
- `memory-governor`
- `memory-ledger`
- `weight-residency`

The `engine` binary registers requests, checkpoints, commands, memory, spill, disk, rules and release test groups. `TestRegistry.hpp` supports `--list` and `--filter`; a filtered run with zero executed tests fails.

## 2. Verified observations

| ID | Observation |
|---|---|
| O1 | `Cache.hpp` has conflicting constructor contracts: upstream window-policy functionality versus Battery retained authority/IO functionality. |
| O2 | `KvTier.hpp` has two independently required capability sets: upstream Full/Slim page-form quota via `slotBytes(kv::PageForm form)` and Battery retained IO ownership/quiescence. |
| O3 | `runtime/engine/KvPageTier.cpp` explicitly instantiates `template class BasicKvPageTier<kv::PageStorage>`. |
| O4 | The tier implementation contract resides primarily in the template header; the `.cpp` does not justify a second tier implementation. |
| O5 | `Engine::provideMask` accepts mask words and forced tokens, but the deferred branch stores only mask words and replays `provideMask(id, words)`. |
| O6 | Pending offload is accounted for but must not be available as reusable composite state. |
| O7 | WriteBehind keeps due times, ordering, budgets, counters and clean-stop flush behavior. |

## 3. Proposed contract

### 3.1 Cache and tier capability union

Preserve both capability sets in the existing cache/tier family:

- upstream Full/Slim page-form-aware quota accounting through `slotBytes(kv::PageForm form)`;
- Battery retained IO ownership and quiescence observations;
- window-tail pin accounting and reclamation permissions;
- ordinary shared-head state publication and WriteBehind participation;
- disposable progress-checkpoint retirement;
- opportunistic/kept reply-state classification and promotion.

Update actual implementations and all test doubles consistently. Do not create a second tier implementation, a second cache, or a parallel persistence graph.

State reuse requires compatible retained backing. When retained state is genuinely unavailable, invalid, incompatible, unsafe or normally evicted, the path must fall back cold without corrupting the source or claiming warm reuse.

**Invariant**: The retained graph must not retain disposable model/weight/ANE residency. Quota accounting and retained IO must describe the same backing and lifetime.

### 3.2 Deferred mask record

Replace the two-element deferred entry with a named owning record:

```text
DeferredMaskRecord {
  requestId
  maskWords        (owning vector)
  forcedTokens     (owning vector)
  sequence/order   (writer-interval ordering)
}
```

On replay:

- if the request still exists, deliver both vectors exactly;
- if the request was cancelled or removed, deliver nothing;
- emit no duplicate terminal outcome.

Preserve upstream mask validation and Battery writer-exclusion semantics. The deferred record must remain valid for the complete deferral lifetime, including a non-empty forced-token vector.

### 3.3 Drain and request lifecycle

- Request/Engine drain and retained-state IO drain are independent barriers.
- `Engine::idle()` alone is not evidence that retained preservation work completed.
- High-level drained state does not override live ticket, telemetry, mask, command, restore or completion ownership.
- Destructive release starts only after both barriers; the native destroy path may still refuse if lower-level ownership shows work remains.
- No sleep-based proof and no expensive destruction under lifecycle/admission locks.
- A cancelled request holding a restore ticket emits no premature terminal event; exactly one cancelled `DoneEvent` occurs after the ticket drains.

### 3.4 Pending offload and WriteBehind

| Condition | Required behavior |
|---|---|
| Write pending | Accounted and owned, but not obtainable as a reusable `CompositeStateLease` and not published. |
| Write succeeds | Normal completion processing; reusable according to existing upstream semantics. |
| Write fails | Discard failed publication; preserve the matching KV boundary; report `lostState = true`; cold fallback succeeds; do not corrupt the original valid source or retry path. |
| Suspension with due work under owner authority | Execute under owner authority. |
| Worker holds authority | Defer without loss, retiming or reordering; eligible when authority returns. |
| Clean stop | Preserve upstream flush behavior. |

Battery introduces no additional eviction, invalidation, retirement or reclaim policy.

### 3.5 Resource-domain authority

Planning representation: a move-only lease with explicit `Owner → Worker → Parked → Owner` transitions. A mutex that merely serializes calls is not sufficient.

Handoff requires four witnesses:

1. native admission closed;
2. requests, commands, tickets, masks, restores and completion records drained;
3. retained Cache/StateCache/KV IO quiescent;
4. callbacks and descendant resource borrowers retired.

The backend checks authority through a narrow interface and does not depend on Engine policy. One serial owner exists during expensive construction or disposal. The completion envelope parks authority; only the native owner may claim it, reconcile revision intent and publish an Engine.

## 4. Required assertions and evidence

| Requirement | Assertion |
|---|---|
| Cache/KvTier union | Full/Slim `slotBytes(PageForm)` accounting works together with retained IO/quiescence observations and shared test doubles. |
| Deferred forced tokens | Non-empty forced tokens survive deferral and replay byte-for-byte. |
| Deferred cancellation | A removed/cancelled request receives no deferred mask and no duplicate terminal outcome. |
| Window-tail retention/reclaim | Pinned tails are retained and reclaimed under the ordinary upstream policy; no premature `capacity_exhausted`. |
| Pending offload | Not obtainable as reusable state while writing; ownership/quota remain. |
| Failed offload | KV boundary remains; `lostState = true`; failed publication discarded; source/retry path intact. |
| Drain barriers | Independent observations; no `Engine::idle()` substitution; release refused while lower-level work remains. |
| Authority | No overlapping authority; worker cannot claim while callbacks/descendants are owed; stale candidate disposal uses the correct graph token. |
| WriteBehind | Due times, order, budget, counters and clean-stop flush preserved. |
| Test registration | Actual definitions/registrations/fixtures/assertions preserved; filtered zero-test run fails. |

No historical count is a pass threshold. The historical 36-case reconciliation must be re-derived, not reused as a count.

## 5. External dependencies

- R-G0: Per-path semantic disposition for cache/Engine/authority paths.
- R-B1: Exact target `Cache.hpp` constructor and retained-authority API.
- R-B2: Exact test-double updates for the merged `KvTier`.
- R-B4: Exact Git-free commands for the focused binaries.
- R-T1: Git-safe command matrix.

## 6. HOLD

S2 remains on HOLD until the slice is authorized, targeted assertions execute with recorded exit codes, both reviews close and findings are corrected under a finding-scoped slice-close-hold. No deferred, skipped or weakened test is accepted.
