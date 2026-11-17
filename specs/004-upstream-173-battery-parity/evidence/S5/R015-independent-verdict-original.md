## S5-REVIEW-015 — independent read-only disposition

### Reviewed source identity

- Final source manifest: `specs/004-upstream-173-battery-parity/evidence/S5/source-manifest-after.json`
  - SHA-256 `e551238d9b41a49bae00d0bab07c6ec8319cfdbc3b2055dbd80ceb4bc581ef11`
  - All **950/950** manifest paths hash-match the working tree exactly.
- S4b prerequisite/baseline manifest: `f6c21304323cd6d6af69a5aba038084fcf01cd4f8f8e5c2536df0bee5989ef1d`.
- `source-inputs.json` records baseline head `d4f5773f5997e0a5a35ce2415a617dd676d740c3`; no final Git HEAD was independently resolved because Git is operator-owned and prohibited for this review. The final source identity above is the exact manifest identity.
- S5 delta: **21 changed paths** versus S4b baseline—4 server modules (`backend.py`, `frontend.py`, `runtime.py`, `server.py`), 11 server test/fixture files, 1 native test (`native_main_test.mm`), and 5 Swift app/test files. No native production source changed.
- Scope reviewed: T076–T084, S5 contract §§3.1–3.5/4, D03 and the relevant D01/D02/D04–D06 boundary. S1–S4b were not reopened.

### Verdict

- **Technical source disposition: ACCEPT** for the reviewed Python/native/public-serving source and the completed agent gates, with no new production-source finding.
- **Final S5 slice disposition: HOLD.** T083/T084 remain open, the operator Swift gate is red, T084 reconciliation is not closed, and both D06 installed-model witnesses remain OPEN under S6/T092.

### Obligation-to-evidence matrix

| Obligation | Disposition | Evidence |
|---|---|---|
| T076 authorization/inventory/scope | PASS | `authorization.md`; `source-inputs.json` 35-path scope; 950-path manifest match |
| T077 one lifecycle authority, generation/revision fences, freshness, `wait_ready` prohibition | PASS | `server/backend.py:35-50, 544-605, 737-785, 898-1044`; `server/frontend.py:276-304`; tests below |
| T078 default-off public option chain | PASS | `server/serve_options.py:525-534, 1017-1031`; `server/server.py:1249-1266`; `install/launcher.py:415`; launcher gate 60/60 |
| T079 public serving semantics, telemetry, trace removal | PASS | `server/backend.py:94-117, 1354-1366`; `server/frontend.py:338-363, 403-416, 1072-1083`; full server union 1,237/1,237 |
| T080 Swift app/locales/toggle | HOLD | `Server.problem`/locale arguments source-verified; `operator-swift.json` is stale; actual operator run exit 1 |
| T081 S5 test migration and predicate preservation | PARTIAL | Python/native rows verified; T084 mapping not closed; Swift row pending |
| T082 disabled-mode witness | PASS (applicable) | `native_main_test.mm:405-420`; native-main exit 0, 6 tests |
| T083 targeted execution | HOLD | Python/native/launcher pass; actual Swift exit 1 |
| T084 test-union acceptance | HOLD | `test-union-acceptance.md` explicitly does not close T084; Swift row pending |
| D03 single snapshot | PASS | `ServingSnapshot` immutable; telemetry bytes; Frontend reads backend directly |
| D01/D02/D04–D06 boundary | Not reopened | No contrary S5 edit; D06 remains OPEN |

### Focus-area verification

- **One immutable lifecycle authority.** `ServingSnapshot` is frozen and stores telemetry as immutable bytes (`server/backend.py:35-50`). `status_document()` returns a fresh decode. Frontend has no `_current_context`; `max_context` and `_output_budget` read `backend.serving_snapshot()` directly (`server/frontend.py:276-304, 1072-1083`). `make_frontend`'s stand-in backend supplies the same snapshot contract; there is no permissive production fallback.
- **Generation and ordering fences.** `_status_order` accepts only non-negative integer `(revision, observation_sequence)` and rejects top-level/nested disagreement (`server/backend.py:958-972`). `_cache_status` rejects a mismatched process generation, a lower order, or a status whose request generation no longer matches the live runtime (`984-1006`).
- **Invalidation.** Malformed/newer statuses invalidate confirmation without rolling back the order; same-order authority contradictions set `conflicted` and cannot reopen readiness (`979-982, 1016-1024`). Later same-order health telemetry may refresh readiness only through a valid new ordinal.
- **Bounded passive refresh.** `STATUS_LIFECYCLE_FRESHNESS_SECONDS` and `STATUS_REFRESH_TIMEOUT_SECONDS` are 0.25 s; one coalesced worker refresh is queued under `status_changed` (`898-946, 737-785`). No unsolicited push and no `wait_ready()` on suspension.
- **Native final admission.** Frontend readiness is only a prefilter; `runtime.submit` checks the live runtime under lock and the native gate remains the final authority (`server/runtime.py:691-743`; `server/backend.py:1293-1347`). `test_stale_positive_refuses_before_native_submit_and_refreshes` confirms no submission on stale Python evidence.
- **Tokenizer binding.** `Frontend.prompt_tokenizer` rebinds only on a new generation and a new Ready identity, synchronously before use; same-generation suspension preserves the tokenizer object (`server/frontend.py:265-274`). `test_relaunch_serving_less_context_is_adopted` checks replacement rebind and old-status rejection; `test_battery_control_ready_http_recovers_on_ac_without_new_generation` checks same-generation preservation.
- **Malformed/late completions, health telemetry, timeout clock, missing context.** Verified by `test_lifecycle_order_rejects_reverse_sequence_and_old_generation`, `test_duplicate_lifecycle_confirms_without_reapplying`, `test_same_order_health_telemetry_updates_readiness`, `test_same_order_contradictions_cannot_reopen_readiness`, `test_answered_refresh_stops_the_unanswered_clock`, `test_skipped_probe_does_not_start_the_unanswered_clock`, `test_invalid_resolved_context_fails_closed_without_fencing_generation`, and `test_effective_context_limits_and_static_metadata`.
- **Actual native status schema compatibility.** `runtime/engine/Status.cpp:736-781` writes live `maximum_context_tokens`/`effective_context_tokens` at top level and `configured_context_ceiling` under `lifecycle`; detached status (`904-942`) puts `configured_context_ceiling` at top level and `null` maximum. Python's `_context_status` reads both sources and fails closed on missing/mismatched effective context; no schema incompatibility found.
- **Swift `Server.problem` merge and locale arguments.** `Server.problem` and `exitProblem` retain the locale parameter and explicit `en_US`/`de_DE` literals in tests (`app/Sources/Splash/Server.swift:343-396`; `app/Tests/SplashTests/SplashTests.swift:280-318, 903-936`). The Preferences toggle is default-off (`app/Sources/Splash/Preferences.swift:357-360`).

### Findings

**No new S5-R015 production-source findings.**

One bounded T084 reconciliation finding remains:

**S5-R015-F01 — Low — T084 witness attribution, not a production defect**
- Exact location: `specs/004-upstream-173-battery-parity/evidence/S5/test-union-acceptance.md:9`, referring to `dev/tests/server/test_runtime.py:791-828`.
- Violated predicate: T084/`FR-B21-01` requires assertion-level mapping and zero lost predicates, not test-name attribution.
- Mechanism: the row says `test_mask_response_preserves_both_ids_and_exact_word_count` “keeps the simulated tokens, parents”. That test supplies simulation tokens/parents but its stub provider ignores them; it asserts only correlated IDs and response word count. The actual preservation witness is `dev/tests/server/test_native_backend.py:451-461` (`constraint.mask_calls == [((), ()), (simulation, parents)]`). The predicate is not lost, but the T084 mapping is inaccurate.
- Minimum correction: cite `test_real_runtime_correlates_initial_and_verify_mask_rows` as the simulation/parents witness, or add the corresponding assertion to the named test.
- Closure evidence: corrected T084 row plus final server-union registration/execution witness; T084 sign-off.

### Known pending Swift gate — not a new implementation finding

The persisted `specs/004-upstream-173-battery-parity/evidence/S5/operator-swift.json` records exit 0 against a **162-line truncated log** ending mid-suite; it is not valid closure evidence. The operator-reported actual run is exit 1: **268 tests, 28 suites, 6 issues, 3 failures**. Exact missing artifact: the complete operator Swift log with the actual exit code and issue dispositions on final manifest `e551…`.

Causal assessment of the three failures:

- `ChatScreenTests.swift:450` — title-fade final-frame pixels. `ChatScreen.swift`, `MainView.swift`, and `ChatScreenTests.swift` are byte-identical to the S4b baseline. `Chats.swift` changed, but the title/place animation path is in unchanged files; no S5-caused mechanism was established. Rerun after correction; do not treat as a source finding.
- `DrawerTests.swift:244,248` — login-shell settings empty after ~5.7 s. `Drawer.swift`, `Runtime.swift`, `ChildProcess.swift`, and the test are unchanged from baseline. This is host-shell/timing behavior, not an S5 code path; rerun.
- `SplashTests.swift:1571` — installer disk figures use German separators against English literals. `Installer.swift` and `MainView.swift` (`Format`) are unchanged; the production call uses `.current` locale. This is a pre-existing locale-sensitive test gap, not an S5 regression. It nevertheless leaves T080’s explicit-locale obligation unmet; operator Swift correction should inject/assert `en_US` (and preferably a `de_DE` case). This is an operator-owned gate correction, not a new source finding.

### Native-main and launcher receipt applicability

- **Native-main:** applicable. `dev/tests/engine/native_main_test.mm` was last modified at 11:28:37 UTC, before the 11:34:44 build; no native production path changed; the rebuilt executable matches accepted bytes `2f3d…`; exit 0, six tests. The gate’s recorded manifest is `188c…`, but the only later changes are Python/Swift/test files outside the native-main link input.
- **Launcher:** applicable to the public option-chain path. `install/launcher.py`, `dev/tests/install/test_launcher.py`, `server/serve_options.py`, and `app/Sources/Splash/Preferences.swift` are unchanged from baseline; `server/server.py` was final at 11:34:04, before the 11:34:44 launcher run. Exit 0, 60 tests, zero skips. Later `backend.py`/`frontend.py` changes are outside the launcher assertions.

### Nonblocking deferrals

- T084 external reconciliation remains open.
- Both D06 installed-model witnesses remain OPEN under mandatory S6/T092.
- Optional client/fish coverage remains outside the exact S5 gates; no new skip expansion was found.
- Physical/integrated closure remains T090–T092.

No files were changed, no tests were executed, and no Git operation was performed during this review. **Stop.**