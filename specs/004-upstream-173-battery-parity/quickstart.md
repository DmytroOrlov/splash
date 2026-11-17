# Quickstart: Validation Guide for the Battery Parity Migration

**Feature**: `004-upstream-173-battery-parity`

**Status**: Draft validation guide. No command in this document has been executed. Nothing here authorizes implementation or bypasses a gate.

This guide describes how the migration will be validated after the Plan and Tasks are accepted and an implementation slice is authorized. It is not a claim that the feature works.

## 1. Prerequisites

1. Read `spec.md`, `plan.md`, `research.md`, `data-model.md` and the applicable `contracts/S*` document.
2. Confirm the feature directory is `specs/004-upstream-173-battery-parity`.
3. Obtain external-reviewer authorization for the specific slice and its exact source evidence.
4. Obtain the exact approved command list for that slice. The complete invocation path must be verified Git-free for agent execution.
5. Confirm the operator owns all Git actions, including read-only commands and repository gates that expand Git.
6. Confirm no production or test change is made outside the authorized slice.

**Stop conditions**:

- G0 inventory acceptance record is absent or its source identity is invalid.
- The slice has no approved first edit, assertions or targeted gates.
- A required command invokes Git or an unverified Make target.
- A review, finding or HOLD is open.
- Physical validation is being used to replace deterministic assertions.

## 2. Command approval status

| Command | Status | Notes |
|---|---|---|
| `.venv/bin/python -m unittest dev.tests.server.test_protocol_python` | Candidate only | Full path must be confirmed Git-free. |
| `build/engine-tests/protocol` | Candidate binary only | Build/run command and environment require approval. |
| Focused native binaries (`engine-cache`, `cache-property`, `kv-page-cache`, `kv-page-tier-host`, `engine`, `memory-governor`, `memory-ledger`, `weight-residency`, `native-engine-loop`, `native-fd-transport`, `native-lifecycle-focused`, `runtime-status`, `runtime-metrics`, `fake-memory`, `engine-sim`, `runtime-bootstrap`, `runtime-resources`, `qwen-state-storage`) | Candidate only | Exact build/run forms not supplied. |
| `swift test --package-path app --no-parallel` | Candidate only | Availability and Git-free status require approval. |
| `make check` | Operator only | Invokes Git through `check-source`/architecture checks. |
| `make test` and equivalents | Operator only | Expansion and Git dependency must be verified. |
| `make -n` | Not acceptable as safety proof | Does not establish that expansion is Git-free. |

No historical test count or timing is a pass threshold.

## 3. Scenario A — Wire codec and forced-token round trip

**Purpose**: Prove native and Python agree on protocol v17 and that forced tokens survive the complete mask path.

**Preconditions**: S1 authorized; codec changes implemented; golden vectors available.

**Steps (candidate)**:

1. Build the independent protocol peer/binary through the approved command.
2. Run native protocol tests.
3. Run the Python protocol suite:
   ```sh
   .venv/bin/python -m unittest dev.tests.server.test_protocol_python
   ```
4. Decode the same golden vectors independently in native and Python and compare field values and bytes.
5. Encode a mask response with non-empty forced tokens, decode it, and compare both vectors.
6. Exercise malformed, truncated, over-capacity and incompatible-version inputs.

**Expected outcomes**:

- StartEvent carries `requestId`, `lane`, `matchedPromptTokens`, `capacityTokens`, `prefixTokens`, `stateSource`, `lostState`.
- Payload is 26 bytes; frame header remains 16 bytes.
- Native and Python agree on every golden vector.
- `capacityTokens == 0` and `matchedPromptTokens > capacityTokens` are rejected.
- Invalid enums/booleans and truncated frames fail closed.
- Empty forced tokens are valid; non-empty forced tokens round-trip exactly.
- v14/v16 incompatible peers fail closed; no silent downgrade.

**Evidence to archive**: command, exit code, golden-vector identity, actual byte hex, mismatch diagnostics.

**Do not claim**: live native-to-Python serving from this scenario.

## 4. Scenario B — Deferred mask, drain and offload behavior

**Purpose**: Prove the host Engine preserves complete deferred masks and transactional retained-state behavior.

**Preconditions**: S2 authorized; focused binaries runnable through approved commands.

**Steps (candidate)**:

1. Run the `engine` binary with the approved filter for request/mask/checkpoint/command groups.
2. Submit a draft-tree mask with a non-empty forced-token vector that enters the writer-deferred path.
3. Cancel or remove a second request before deferred replay.
4. Force a pending offload, then a failed offload.
5. Exercise both drain barriers and a release attempt with lower-level work remaining.

**Expected outcomes**:

- Deferred record owns request ID, mask words and forced tokens.
- Existing request receives both vectors exactly; cancelled/removed request receives nothing.
- No duplicate terminal outcome.
- Window tails pinned by states are retained and reclaimed under ordinary policy.
- Pending offload is not obtainable as a reusable lease and is not published.
- Failed offload discards the failed publication, preserves the KV boundary, reports `lostState = true` and allows cold fallback.
- Release is refused or delayed while a barrier/lower-level work remains.
- No sleep is used as proof.

**Evidence to archive**: command, exit code, test names, assertion-level witness, before/after state observations.

## 5. Scenario C — NativeRuntime, FD lifecycle and status

**Purpose**: Prove nullable Engine ownership, complete mask forwarding, live command-limit refresh, one ReadyEvent and passive status behavior.

**Preconditions**: S3 authorized; S1/S2 preconditions met.

**Steps (candidate)**:

1. Run the approved FD transport test binary that compiles actual `PowerSource.mm`, NativeRuntime and FdTransport.
2. Start model-less, read `/ready`, `/status`, `/health`, `/metrics` and `/v1/models`.
3. Drive AC → Battery → AC and observe admission, residency and ReadyEvent.
4. Force an invalid or absent published capacity and a stale generation/revision status completion.
5. Shut down during draining, suspended and recovering.

**Expected outcomes**:

- Model-less process is control-ready while inference-ready is false.
- Passive reads do not load weights, create RuntimeResources, publish an Engine or call `wait_ready`.
- Exactly one ReadyEvent per process generation; no recovery-ready handshake.
- All `StartFound` telemetry preserved.
- Capacity comes from the published Engine; missing/invalid capacity fails closed.
- Command limits refresh on the live Engine only.
- Pre-closure requests drain; post-closure requests are rejected.
- Cancelled restore emits exactly one cancelled `DoneEvent` after ticket drain.
- Stale generation/revision status is discarded.
- Shutdown is terminal; observers are torn down before Bootstrap.

**Evidence to archive**: command, exit code, real FD assertion witness, event counts, status snapshots, process identity.

**Do not substitute**: a direct lifecycle-helper test for a required real FD transport assertion.

## 6. Scenario D — Transactional cached-state restore

**Purpose**: Prove integrity verification, no partial publication and retryable sources.

**Preconditions**: S4 authorized; native test binaries link compatible translation units.

**Steps (candidate)**:

1. Persist a cached int8 state and an exact representation where applicable.
2. Corrupt the serialized payload or window and attempt restore.
3. Cancel a restore before terminal commit.
4. Force a destination failure, then retry from the retained source.
5. Force insufficient backing and zero-capacity cases.
6. Verify the hash covers the serialized cached representation plus window, not transformed running state.

**Expected outcomes**:

- Target cached staging spans used; no historical `current(index)` destination.
- Hash verification precedes length publication and `promoteRead`.
- Corruption publishes nothing and reports failure.
- Cancellation before commit prevents publication.
- Destination failure leaves the immutable source retryable.
- Successful retry commits once.
- Insufficient backing fails closed with no partial destination.
- Persist hashes cached-cell spans and window; offload hashes exact `stage(staged)` bytes.

**Evidence to archive**: command, exit code, hash inputs, destination observation before/after, retry result.

## 7. Scenario E — Residency, Metal and ANE

**Purpose**: Prove authority, callback retirement and late ANE setup ownership.

**Preconditions**: S4 authorized; integrated native library and shared headers compatible.

**Steps (candidate)**:

1. Run Metal submission tests that cover normal completion, watchdog, abandoned ticket and encoding failure.
2. Verify `commitSubmission(sequence, command, dispatchCount, completion, commitEncoded)` is used and the Battery seat is armed at the matching sequence.
3. Exercise shared bounded upstream first-load startup on the private graph with exclusive Full scratch for every pass, including after audit; no external/surviving temporary requests or writes to adopted backing. Warm recovery reconstructs accepted resolved profile/base calibration without KV scratch. Verify the real split, preserved ANE safety decisions, accepted tables independent of persistence and eligible adaptive relearning. Bind and refresh the private Engine; cancellation waits for actual retirement.
4. Verify command limits refresh before publication.
5. Attempt authority handoff while a callback or host-step descendant is owed.
6. Destroy in order Engine → RuntimeModel → ModelResidency → candidate graph.

**Expected outcomes**:

- No obsolete `beginSubmission(dispatches.size())`.
- Callback seat retires on every path, before and after command-buffer commit.
- No overlapping authority window.
- Cold-first ANE uses actual upstream measured timing and guarded scratch; warm uses the accepted in-generation decision and actual split verification. Exercise CostLine/StepCosts placement drift, zero free Full pages, sub-extent headroom, live admission and stale candidate isolation. No warm scratch or synthetic request, nonexclusive cold runway, retained-page overwrite, fabricated timing or stale published outcome.
- No stale `RuntimeResources` member use.
- Live Engine limits refreshed before inference publication.
- Correct destruction order; no retained weight/ANE residency.
- Stale candidate reaped in the correct authority domain.

**Evidence to archive**: command, exit code, callback/authority observations, ANE split inputs, destruction sequence.

## 8. Scenario F — Serving, CLI and Swift

**Purpose**: Prove the public path preserves target behavior and the default-off option chain.

**Preconditions**: S5 authorized; S4 native execution compatible.

**Steps (candidate)**:

1. Run the applicable Python server tests.
2. Start with `--pause-on-battery` absent; verify ordinary upstream startup and zero Battery transitions.
3. Start with the option present; verify the chain propagates to native handling.
4. Exercise image requests, scoring, draft-tree support, prompt progress, status metrics, cancellation and request-scoped failures.
5. Run the Swift gate:
   ```sh
   swift test --package-path app --no-parallel
   ```
6. Verify `en_US`/`de_DE` locale tests use explicit locales and literal expectations.

**Expected outcomes**:

- `capacity_tokens`, `prefix_tokens`, `state_source` and `lost_state` are consumed correctly.
- All constructors/fixtures supply the complete contract.
- Newer generation/revision wins; stale status is discarded; malformed context fails closed.
- Passive readiness/status does not start a model or call `wait_ready`.
- Option absent: no Battery observer or Battery-specific suspension; ordinary memory-pressure/reclaim/thermal/idle behavior unchanged.
- Option present: public help accurate; no second selector.
- Target image/request/scoring/draft/progress/status/cancellation semantics preserved.
- Swift tests use explicit locales and literal expectations.

**Evidence to archive**: commands, exit codes, skip reasons, status/telemetry snapshots, Swift test output.

## 9. Scenario G — Physical Apple Silicon warm recovery

**Purpose**: Establish the physical property that structural tests cannot prove.

**Preconditions**: S6 authorized; operator host available; candidate models/artifacts verified installed; native execution accepted.

**Candidate matrix**:

| Candidate | Mechanism |
|---|---|
| `mlx-community/Qwen3.8-27B-4bit` | GDN/composite-state recovery |
| `mlx-community/flint-mixed-3-4bit` | Windowed attention/state-tail |
| Inkling-2-Mini | Window-tail/draft; applicable image paths |

Availability is not claimed until the operator verifies it. A configuration may cover multiple mechanisms only with recorded evidence.

**Procedure (operator)**:

1. Start serving on AC and populate retained state with a request.
2. Observe the ready state, process identity and one ReadyEvent.
3. Transition to Battery; observe admission closure, both drain barriers and objective release of model/weight/ANE residency.
4. While suspended, read status/health/metrics/models and confirm passive behavior.
5. Transition to AC; observe private candidate construction, owner-only two-phase publication, effective context from the recovered Engine and unchanged process generation.
6. Re-send a compatible request; observe reused KV prefix/state boundary and suffix-only prefill.
7. Repeat at least two populated Battery/AC cycles.
8. Record direct observations separately from deterministic proofs.
9. D06: execute both mandatory installed-model witnesses in `evidence/strategy-b-D06-decision.md` with eligible dense model, actual exit codes, positive markers and current identities. Both must close before accepting Convergence.

**Expected outcomes**:

- Native process identity unchanged; exactly one ReadyEvent.
- Expensive residency objectively released; retained Cache/KV/state graph present.
- No long-lived reference retains released residency.
- Recovered effective context from the live Engine; static ceiling unchanged.
- Restored cached-prefix boundary > 0; prefill equals only the uncached suffix.
- For populated warm cycles: zero prefix replay, synthetic recovery prompt or full-context warmup. Capture native prefill-token counter deltas over isolated requests, not only derived Python counts. D01 first-load internal startup is a separate witness.
- No residency accumulation or leak across cycles.
- Stale candidates reaped; no cold graph retained on Battery.

**Evidence to archive**: host/model/artifact identity, process identity, event counts, residency measurements, retained-graph identity, prefix/state boundary, prefill token counts, cycle log.

**Do not claim** privileged or unavailable measurements. Do not substitute physical observations for deterministic assertion proofs.

## 10. Scenario H — Repository gates and Convergence

**Purpose**: Close the migration with unmasked evidence.

**Preconditions**: S1–S5 accepted (both reviews and applicable finding closure complete); S6 authorized; operator available for Git-dependent gates.

**Steps**:

1. Operator runs the approved repository gate sequence, including current equivalents of `make check`, `make test`, Ruff, architecture and native/Python/Swift suites. D04: one frozen-source sequence; count aggregate aliases only through verified equivalent executed checks, never as executed aliases. D05: measure actual architecture count and obtain separate approval for any allowance.
2. Record each command, actual exit code, skip reason and source identity.
3. Confirm source stability across the sequential gates.
4. Complete and archive physical validation and secure explicit human approval for every applicable skipped gate, exception or reduced requirement before accepting Convergence. Run Convergence after implementation and applicable repository gates.
5. Close both S6 reviews and applicable finding-scoped closure afterward. If corrections change the source, revalidate affected evidence and restore sequential source-stability proof before S6 acceptance.

**Expected outcomes**:

- All applicable gates pass with unmasked exit codes.
- Source manifest stable across the sequence.
- Assertion-level union complete; zero lost predicates or unapproved skips.
- Convergence passes.
- Physical evidence archived.
- Every HOLD resolved with sufficient evidence or explicitly approved.

**Failure disposition**: HOLD. A failed or reduced gate is never reported as a pass.

## 11. Troubleshooting and fail-closed expectations

| Symptom | Expected handling |
|---|---|
| Protocol version mismatch | Fail closed; do not attempt partial decode. |
| Capacity missing/invalid | Reject; do not substitute ceiling or zero. |
| Stale generation/revision status | Discard; keep the newer authoritative snapshot. |
| Model-less read attempts recovery | Fail the test; passive reads must not restore residency. |
| Pending offload requested as reusable | Refuse; retain internal ownership/accounting. |
| Hash mismatch/corrupt payload | Publish nothing; keep source retryable. |
| Authority handoff with owed callback | Refuse handoff. |
| Stale candidate completes on Battery | Reap before eligibility returns. |
| Shutdown races recovery | Shutdown wins; stale candidate cannot publish. |
| Make target invokes Git | Stop; operator executes the gate. |
| Command path unverified | Do not run; obtain approval. |

## 12. Evidence checklist

- [ ] Slice authorization and source evidence recorded.
- [ ] Exact approved commands recorded.
- [ ] Actual exit codes and skip reasons recorded.
- [ ] Source identity/manifest recorded.
- [ ] Assertion-level mapping completed.
- [ ] Negative/boundary assertions witnessed.
- [ ] Both reviews closed.
- [ ] Both reviews report zero findings, or findings corrected and applicable slice-close-hold satisfied.
- [ ] Physical evidence archived (S6).
- [ ] Human approvals recorded for any exception.
- [ ] HOLD released only by the responsible gate.

No item above is claimed complete by this planning invocation.
