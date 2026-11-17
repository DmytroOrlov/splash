# S5 Planning Contract — Public Serving Integration

**Feature**: `004-upstream-173-battery-parity`

**Status**: Draft planning contract. Not implemented, not accepted.

**Dependencies**: S4 for compatible native execution.

## 1. Scope

- Remaining Python server changes.
- Public serving launcher and CLI options.
- Swift macOS application and Swift tests.
- Python/Swift regressions for public behavior.

Known touchpoints from supplied evidence:

- `server/protocol.py`
- `server/backend.py`
- public serving launcher/CLI chain
- `app/` Swift package and tests

This is not an exhaustive file inventory.

## 2. Verified observations

| ID | Observation |
|---|---|
| O1 | `server/backend.py` consumes `event.capacity_tokens`, `event.prefix_tokens`, `event.state_source` and `event.lost_state`. |
| O2 | The codec and every constructor/fixture must supply the complete StartEvent contract. |
| O3 | Process generation orders status across child replacement; lifecycle revision orders status within one generation. |
| O4 | Passive readiness/status must not invoke model startup or `wait_ready` as an implicit recovery mechanism. |
| O5 | The full `--pause-on-battery` option chain is default off and must remain accurately documented. |
| O6 | Target image requests, request-lifetime behavior, scoring, draft-tree support, prompt progress, status metrics, cancellation and response semantics must be preserved. |
| O7 | Swift locale tests use explicit `en_US` and `de_DE` locales and literal expectations. |

## 3. Proposed contract

### 3.1 Python telemetry and protocol consumption

Preserve target Python cache telemetry fields while retaining Battery per-request capacity evidence. The codec, event constructors and fixtures must agree with the S1 wire contract:

- `capacity_tokens` is the Battery effective capacity from the serving Engine;
- `prefix_tokens`, `state_source`, `lost_state` are upstream telemetry reflecting actual cache/restore outcome;
- missing measurements are absence, not zero or a fabricated value;
- malformed or inconsistent values fail closed.

Under D03 keep v17 capacity and the native status schema. Retire only the optional `SPLASH_START_EVIDENCE` JSONL writer, queue and trace-specific assertion; retain capacity attribution via wire/native FD fixtures and physical native prefill counter deltas on isolated requests. Python derived prompt-minus-match counts alone are not physical proof.

### 3.2 Lifecycle freshness and ordering

Use one validated immutable NativeBackend readiness view of generation, native revision/observation order, freshness, inference readiness and effective context. Frontend consumes this view for admission prefilter and output budgeting instead of a second lifecycle cache or weak-reference callback synchronization. Preserve tokenizer rebind on actual replacement child Ready, upstream supervision/relaunch, one coalesced passive status refresh and native authoritative admission. Reconcile duplicate payload fields once at decode. Verify all consumers and fake backends at T076.

| Condition | Required behavior |
|---|---|
| Status completion from an older process generation | Discard, even if it arrives after a replacement child is live. |
| Lower lifecycle revision within current generation | Ignore. |
| Expired/missing lifecycle state | Close Python admission; schedule one passive refresh. |
| Suspended generation | Refresh at the same bounded rate; no busy polling and no unsolicited lifecycle push. |
| `inference_ready` becomes false | Do not call `wait_ready()` merely for that reason; control generation is still alive. |
| Malformed/missing/inconsistent inference-ready context | Fail closed. |
| Bounded freshness | Python admission remains a prefilter; native admission is the final authority. |

### 3.3 Public option chain

Preserve the complete default-off `--pause-on-battery` chain:

- public launcher/CLI parsing and help;
- Python serve options;
- server forwarding;
- native argument handling.

Use the existing option serializer to forward the flag once where compatible. Keep the Swift toggle and locale assertions. No additional policy selector is introduced. With the option absent, ordinary upstream startup occurs and no Battery observer or Battery-specific suspension is created.

### 3.4 Target serving semantics

Preserve:

- image requests and request-lifetime behavior;
- scoring;
- draft-tree support and prompt lookup;
- prompt progress;
- status metrics;
- cancellation and response semantics;
- effective-context reporting;
- request-scoped failures.

No Battery path may bypass, narrow or disable these behaviors.

### 3.5 Swift application

Preserve the target app behavior and the existing Swift test gate. Locale-sensitive number/duration tests use explicit `en_US` and `de_DE` locales and literal expected strings, not expectations computed by the production formatter.

Optional client/fish skips remain documented. No new UI redesign is in scope.

## 4. Required assertions and evidence

| Area | Positive evidence | Negative evidence |
|---|---|---|
| Telemetry | `capacity_tokens`, `prefix_tokens`, `state_source`, `lost_state` all consumed correctly | No dropped or fabricated field |
| Codec/fixtures | All constructors/fixtures supply the complete contract | No fixture silently defaults capacity |
| Generation/revision | Newer status wins; replacement child may restart revision | No stale prior-generation overwrite |
| Freshness | Bounded passive refresh discovers AC | No busy polling, unsolicited push or `wait_ready` misuse |
| Admission | Native gate is final boundary | No frontend-only safety claim |
| Public option | Default-off chain propagates accurately | No Battery observer when absent; no second selector |
| Startup | Ordinary upstream startup with option absent | Zero Battery transitions |
| Images/requests | Target image and request semantics preserved | No text-only forced path |
| Draft/scoring/progress | Target behavior preserved | No narrowing or bypass |
| Status metrics | Truthful, passive, effective context present when ready | No fabricated model metrics while absent |
| Swift locales | Explicit `en_US`/`de_DE` literal expectations | No formatter-computed expectations |

## 5. Validation

Use applicable targeted Python tests and the existing Swift gate:

```sh
swift test --package-path app --no-parallel
```

This command has not been executed. Final Python integration depends on compatible native execution; S5 must not claim live serving evidence before S4 is compatible and the operator-approved command path is established.

## 6. External dependencies

- R-G: Exact Python fixture/constructor inventory and launcher/CLI/Swift file list.
- R-G3: Swift test availability and documented skips on the operator host.
- R-T1: Git-safe command matrix.
- S4 acceptance for native-backed serving evidence.

## 7. HOLD

S5 remains on HOLD until S4 is compatible, the slice is authorized, targeted Python/Swift assertions execute with recorded exit codes, both reviews close and findings are corrected under a finding-scoped slice-close-hold.
