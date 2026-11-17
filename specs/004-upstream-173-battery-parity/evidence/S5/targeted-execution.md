# S5 targeted execution

`gate-results.json` records the exact argv and environment overrides and the checkout-relative log path and SHA-256 for each gate. `gate-attempts.jsonl` retains the execution history, including the failed server-union attempt. `source-manifest-after.json` covers all 950 baseline source paths; `finalArtifacts` covers all 24 accepted native artifacts.

## Agent gates

- **Native-main build and run:** the prescribed `make` target linked `dev/tests/engine/native_main_test.mm` to the accepted archive, rebuilding only `build/slice-s4b/engine-tests/native-main`. The full executable ran six registered test functions and exited 0.
- **Launcher:** full `dev.tests.install.test_launcher`, 60 executed tests, exit 0. This covers the default, opt-in, option help and single forwarding for `--pause-on-battery`.
- **Server union, first attempt:** full discovery registered and ran 1,236 tests; exit 1 (4 failures and 107 errors, including failed subtests). The log is `1795779284796436000-server-union.log`. The fixes use stable family identity for fixture Ready construction with customized token IDs, exercise missing status through an unanswered probe, preserve the template traceback stimulus, restore the timeout-clock assertion after a valid observation, and retain the stopped-status golden and health/readiness split.
- **Server union, second attempt:** full discovery registered and ran 1,237 tests; exit 1 (1 failure and 4 errors, including failed subtests). The log is `1795779748642574000-server-union.log`. The fixes supply transport status on stand-in backends, import the protocol type used by the malformed-status stimulus, and keep the top-level cache `state` telemetry separate from the nested lifecycle authority. The quoted-token Battery/AC integration test passed.
- **Server union, final attempt:** full discovery ran 1,237 tests, exit 0, with no skips. The log is `1795780288519570000-server-union.log`. It includes the real startup-refusal test and the full protocol, quoted-token, Inkling vision, HTTP and recovery suites. The launcher gate also reported no skips.

An evidence wrapper initially stopped before dispatching the third server command because it required the native-main hash to change. The authorized build rebuilt the test executable and reproduced the accepted bytes. The wrapper was corrected to permit that hash; it did not execute a build or test before stopping.

The real `test_the_engines_refusals_before_it_plans_reach_the_serve_record` ran with `SPLASH_TEST_NATIVE_BINARY=/Users/do/git/splash/build/slice-s4b/splash`: the test passes it to `_native_command` as `argv[0]`. The gate verifies the S4b executable and its sibling shaders against the accepted hashes before and after execution. The real executable refuses the out-of-range context, missing target directories, and unsupported model before planning the startup; those paths do not prove shader execution.

| Accepted artifact | SHA-256 |
| --- | --- |
| `build/slice-s4b/splash` | `3d51b9b9a95ac7e6261b3f9b79d677d413c66aa91945421aaefd4694e39c2cce` |
| `build/slice-s4b/splash.metallib` | `868ec4fa4d0a00c1348d9fb842d16c138bb20664832f2ab5d65220545d900afd` |
| `build/slice-s4b/host-step.metallib` | `dc7d6916fbae274bdcff3f3dcf16838a777ae6772f2457c926d839f13833967d` |

## Asserted telemetry

- A real Python FD lifecycle through the fake child correlates the request wire ID with `StartEvent` and checks lane `2`, matched tokens `2`, capacity `640`, prefix `1`, source `disk`, lost state `true`, static Ready `1024`, and a successful terminal. Capacity is absent before Start. These are test-asserted decoded values.
- The status/metadata fixture exercises a live configured ceiling of `128` with an effective context of `64`: direct output budgeting, image limits and scoring follow `64`; both model metadata fields stay at `128`. Missing, malformed, and contradictory current resolutions fail closed.
- Same-generation Battery status retains the control plane, refuses new inference, and allows the admitted request's terminal. Fresh AC status at a newer lifecycle order restores inference without a handshake. Actual replacement-child Ready changes the static and serving context to `65,536` and rebinds the prompt tokenizer; an older child’s status is refused.

## Operator gate — final

Exact approved argv `swift test --package-path app --no-parallel`, detached POSIX session, stdin /dev/null; no filter on final run. Exit 0; terminal summary 268 tests in 28 suites passed after 387.032 seconds with 1 known issue. All three previously failed tests pass. 14 conditional skipped tests explicitly operator-approved only for S5; see R015-conditional-skips.json. The known issue is the deliberate false-condition bounded-wait test, not unexpected failure. All attempts including incomplete receipt, full red run, correction precondition failure, red focused runs, restored original fixture and complete green run are preserved in R015-history. No rerun of applicable native/Python gates; final-gate-applicability.json binds them and the actual Swift receipt to the successor source. No D06 execution; both OPEN at T092.
