# S4a targeted execution

The operator prerequisite record returned exit 0, identifies this workspace,
and binds `requirements.md` by SHA-256 (55 checked, 0 unchecked). T051 authorizes
this slice and the exact commands in `gate-commands.json`. No prerequisite or
preauthorization build was repeated. No extension hook file is present.

`gate-results.json` records actual subprocess exit codes, timestamps, exact
argument arrays, run-specific environment overrides, source manifest identities,
output hashes and log paths. `source-manifest-before.json` is the first gate's
source closure. Per-correction manifests identify later command inputs;
`source-manifest-after.json` and `final-gate-applicability.json` record the final
applicable source and gate results. The shell environment was sanitized of
inherited Make flags/includes and `MTL_SHADER_VALIDATION`.

## First fresh pass

The fresh build in `build/slice-s4a` returned 0. It produced all 112 expected
production object files, the ordinary archive, the two instrumented objects
and all five shaders. All ten recorded binaries linked with exit 0.

| Execution | First exit | Witness |
|---|---:|---|
| `metal-backend` | 0 | Full TestRegistry, 62 passed; callbacks and real GPU/host-step retirement |
| `handoff` | 0 | Shared-event ordering, optional timing, failures and outstanding reports |
| `ane-ffn kernels` | 0 | Real Metal kernels |
| `ane-ffn split` | 0 | MLX and GGUF pipelining, shapes, limits and fallback |
| `ane-ffn faults` | 0 | Real evaluations and split fault/fallback cases |
| `ane-ffn program` | 0 | Real program and service queue work |
| `ane-program-faults` | 0 | Program construction and evaluation faults |
| `weight-images-writer` | 0 | Writer allocation, admission, completion, failure and retry |
| `writer-authority` | 0 | External writer authority, launch, join and reclaim sequencing |
| `qwen-state-storage` | 1 | The historical Engine corruption fixture flipped an active byte; the digest correctly covered the inactive cached landing instead |
| `state-codec-metal` | 0 | FP32/BF16 reference, nonfinite blocks and extents |
| `model-execution-plans` | 0 | Actual `checkDraftGateScratch` registration for all four configurations, including one lane × 16 draft rows |
| `slot-file` | 0 | Real payload and slot operations, quota and shared-budget refusal |

Original failure record: `logs/run-qwen-state-storage.log`. The correction
changes that corruption stimulus to the digest-covered cached landing, keeping
the original failed-restore, cold-fallback and immutable-source retry
assertions. The updated source and decisive assertions are subject to separate
fresh links and execution for the affected closures. Writer-authority and
SlotFile execution are reusable when their source closures are unchanged.

## Corrections and applicability

The `assertions` attempt rebuilt the affected ordinary dependencies and had
exit 0 for the base and each of its eight links. Its full Metal run exited 1:
the first-part fixture initially passed an event through an API that requires
the first part to be event-free, and the new authority probe added a command
before the original absolute submission-count checks. The first part now uses
the existing commit interception gate; the authority assertions verify the
same one-submission increments from the newly verified baseline count.

Every other affected execution in that attempt exited 0, including the
corrected Qwen destination-corruption test, its Engine-backed logical refusal
and the actual ANE report after the injected notification refusal. The
`fixture-corrections` attempt also passed Qwen with explicit cached landing
extent and failed-application metadata checks. Its Metal compile exited 2
because the new early call to `waitFor` did not see a declaration. The
subsequent recorded Metal exit 1 in that attempt is from the previous
binary and provides no acceptance evidence. The declaration was corrected.

The last production correction preallocates the abandonment retention slot
and performs retirement and retention before formatting the encoding
diagnostic. This preserves the original submission failure and accepted
leading work even if that diagnostic allocation also fails.

## Applicable results at the external-review baseline

The base gate, all ten links and all thirteen executions passed with exit 0.
The archive contains exactly 112 members, including the distinct ops and
model `InklingVision.o` objects. All recorded artifact identities match. All
ten actual link closures match the T051 archive-member witnesses.

| Binary | Link exit | Execution exit | Evidence attempt |
|---|---:|---:|---|
| `metal-backend` | 0 | 0 (62 passed, 0 failed) | `authority-proof`, with foreign-worker refusal |
| `handoff` | 0 | 0 | `final` |
| `ane-ffn` | 0 | 0 (`kernels`, `split`, `faults`, `program`) | `final` |
| `ane-program-faults` | 0 | 0 | `final` |
| `weight-images-writer` | 0 | 0 | `final` |
| `writer-authority` | 0 | 0 | First fresh pass, unchanged closure |
| `qwen-state-storage` | 0 | 0 | `final` |
| `state-codec-metal` | 0 | 0 | `final` |
| `model-execution-plans` | 0 | 0 | `final` |
| `slot-file` | 0 | 0 | First fresh pass, unchanged closure |

The last follow-up changed only the Metal test source, so only that execution
needed another run. The retained `writer-authority` and `slot-file` records
match their current direct source and binary identities and any loaded
archive members. The other retained `final` executions differ from the last
manifest only in the unrelated Metal test translation unit. No applicable
gate was skipped. All failed attempts and their logs remain in the record.

## Authorized source delta

The authorized baseline and per-file final SHA-256 values are in
`final-gate-applicability.json`. The source delta consists of these paths:

| Paths | Change |
|---|---|
| `runtime/metal/MetalBackend.hpp`, `runtime/metal/MetalBackend.mm` | Aggregate and category seats, tracked leading/held/final handoff, runner-tail lifetime, logical finish election and encoding-failure retention |
| `runtime/ane/Handoff.mm`, `runtime/ane/Program.mm` | Accepted evaluation report debt and service queue retention through capture release |
| `runtime/model/QwenState.hpp`, `runtime/model/QwenState.cpp`, `runtime/model/Runtime.cpp` | Cached representation, verified restore transaction, effective-length validation and application-only runtime commit |
| `runtime/model/WeightImages.cpp` | Exact prototype preserves external writer authority while reconciling the duplicate declaration |
| `dev/tests/engine/metal_backend_test.mm`, `dev/tests/engine/ane_ffn_test.mm` | Real Metal retirement/authority and real ANE notification-failure witnesses |
| `dev/tests/engine/qwen_state_storage_test.mm`, `dev/tests/engine/slot_file_test.cpp` | Exact/packed restore, Engine retry and approved payload-sized SlotFile migration |

No filtered tests, stale preauthorization results or physical/startup inference
are counted. See [test-union-acceptance.md](test-union-acceptance.md) for the
assertions exercised by each registration.

## S4A-CORRECT-F01-F02-007

The reviewed source manifest, gate-results file and applicability file matched
the operator's three supplied SHA-256 values before correction. All 72 prior
attempt records remain as a byte-equivalent JSON prefix, with their original
logs. No prerequisite or preauthorization build was repeated.

- **S4a-F01:** `runtime/metal/MetalBackend.mm:587,1187–1197` adds best-effort
  health recording and a preallocated terminal failure for the elected
  finisher. `dev/tests/engine/metal_backend_test.mm:266,4146` adds and registers
  the real-driver and watchdog exception witnesses. The Metal test source
  change consists only of insertions against the reviewed source.
- **S4a-F02:** `dev/tests/engine/ane_ffn_test.mm:766–781` restores the historical
  duplicate layer-0 refusal at the unjoined-step boundary and checks unchanged
  dispatch count. The prior assertions and existing legal post-join
  pipelining remain in place. `runtime/ops/AneFfn.cpp` is unchanged.

The correction observations use attempt `F01-F02` and separate `logs/F01-F02-*`
paths. Each subprocess has a 900-second deadline; a timeout is a failed
observation. Commands and per-command environment are unchanged from the
approved gate record.

The four retained link/run records are `writer-authority` and `slot-file`.
`writer-authority` still has its original binary, direct test source and
`ResourceDomainLease.o` archive input. `slot-file` still has its original
binary and the directly compiled `SlotFile.cpp`, `SsdReaders.cpp` and
`slot_file_test.cpp` sources, and loads no archive members. Their identities
were checked against the reviewed evidence; neither test was repeated.

All **20 new observations** exited 0. There were no timeouts or failed
correction attempts.

| Gate | New exit codes |
|---|---|
| Base archive, two instrumented objects and five shaders | 0; all 112 production archive members verified |
| `metal-backend` | Link 0; unfiltered execution 0 (63 passed, 0 failed) |
| `handoff` | Link 0; execution 0 |
| `ane-ffn` | Link 0; kernels 0, split 0, faults 0, program 0 |
| `ane-program-faults` | Link 0; execution 0 |
| `weight-images-writer` | Link 0; execution 0 |
| `qwen-state-storage` | Link 0; execution 0 |
| `state-codec-metal` | Link 0; execution 0 |
| `model-execution-plans` | Link 0; execution 0 |

The eight relinks match their reviewed archive-member closures. With the four
retained observations, all 24 effective gates pass. The combined
`gate-results.json` contains 92 observations, and `final-gate-applicability.json`
records the three-file correction delta, final identities, logs and retained
witnesses. S4a-F01 and S4a-F02 are **CLOSED**.
T058–T061 are satisfied by the recorded independent reviews and finding-scoped closure. S4a: ACCEPTED.
