# S4b targeted execution

The approved production build exited 0 and the archive listing contains 115 members. The build linked the installed-model oracle for S6.

[Full build log](1795771565353272000-build.log) · [Archive membership](1795771576589840000-archive-members.log) · [Command and applicability data](gate-results.json) · [All attempts](gate-attempts.jsonl) · [Final source identities](source-manifest-after.json)

| Suite | Exit | Log |
|---|---:|---|
| runtime-bootstrap | 0 | [complete log](1795771576725841000-runtime-bootstrap.log) |
| native-main | 0 | [complete log](1795770245448025000-native-main.log) |
| ane-ffn-startup | 0 | [complete log](1795770245823200000-ane-ffn-startup.log) |
| elastic-kv-pool | 0 | [complete log](1795733266215387000-elastic-kv-pool.log) |
| ane-ffn-breaker | 0 | [complete log](1795733266734500000-ane-ffn-breaker.log) |
| ane-ffn-calibration | 0 | [complete log](1795733266972800000-ane-ffn-calibration.log) |
| model-execution-plans | 0 | [complete log](1795769496382197000-model-execution-plans.log) |
| native-arguments | 0 | [complete log](1795733267512624000-native-arguments.log) |
| model-configuration | 0 | [complete log](1795733267830068000-model-configuration.log) |
| backend-benchmark-cli | 0 | [complete log](1795770246212187000-backend-benchmark-cli.log) |
| runtime-resources | 0 | [complete log](1795770246670563000-runtime-resources.log) |
| pressure-serving | 0 | [complete log](1795770288838896000-pressure-serving.log) |
| qwen-state-storage | 0 | [complete log](1795733406631061000-qwen-state-storage.log) |
| metal-backend | 0 | [complete log](completion-010-metal-backend.log) |
| handoff | 0 | [complete log](shader-correction-handoff.log) |
| ane-ffn-kernels | 0 | [complete log](1795770330899287000-ane-ffn-kernels.log) |
| ane-ffn-split | 0 | [complete log](1795770333609085000-ane-ffn-split.log) |
| ane-ffn-faults | 0 | [complete log](1795770354120548000-ane-ffn-faults.log) |
| ane-ffn-program | 0 | [complete log](1795770445626895000-ane-ffn-program.log) |
| ane-program-faults | 0 | [complete log](1795733570219549000-ane-program-faults.log) |

None of the conditional gate trigger paths changed. GPU suites ran serially. Earlier usable runs are carried forward only when their input artifacts match. The authorized corrected Metal attempt passed all 63 checks. Metal and Handoff applicability includes the adjacent host-step metallib. The failed attempts and correction records are preserved. The initial read-only Git status invocation preceded reading the Git restriction and is recorded in the authorization revision.

## Changed source paths

- `dev/tests/engine/ane_ffn_test.mm`
- `dev/tests/engine/elastic_kv_pool_test.cpp`
- `dev/tests/engine/handoff_test.mm`
- `dev/tests/engine/model_runtime_oracle_test.mm`
- `dev/tests/engine/native_arguments_test.cpp`
- `dev/tests/engine/native_main_test.mm`
- `dev/tests/engine/runtime_bootstrap_test.mm`
- `dev/tests/engine/runtime_resources_test.mm`
- `runtime/ane/Handoff.mm`
- `runtime/engine/Bootstrap.hpp`
- `runtime/engine/Bootstrap.mm`
- `runtime/engine/KvPool.cpp`
- `runtime/engine/KvPool.hpp`
- `runtime/engine/RecoveryCandidate.hpp`
- `runtime/engine/RuntimeResources.hpp`
- `runtime/engine/RuntimeResources.mm`
- `runtime/main.mm`
- `runtime/model/Model.hpp`
- `runtime/model/Runtime.cpp`
- `runtime/model/Runtime.hpp`
- `runtime/ops/AneFfn.cpp`
- `runtime/ops/AneFfn.hpp`
- `runtime/ops/AneFfnMeasurement.cpp`

## Optional dependency edits

- `runtime/ane/Handoff.mm`. Keep already accepted report debt and signal dependent waits even if an exception's diagnostic cannot be allocated. Roll back incomplete receipt registration on insertion failure.
- `dev/tests/engine/handoff_test.mm`. Exercise submitted Metal waits with a partially accepted queue and distinguish logical completion from physical callback retirement.

## Installed-model witness applicability

The bounded installed-model pass found no eligible prepared model. All 20 deterministic suite results remain applicable. T067, T068 and T071 remain open. [Inventory, input identities and exact commands](installed-model-witnesses-011.md)

## D06 successor

D06 transfers only execution of `reconstructed_history_cost=PASS` and `installed_ane_recovery=verified_split_adopted` to mandatory S6/T092; both remain OPEN until observed. All implementation, registrations, deterministic gates, both independent reviews and all other local predicates (including NoGain adoption) remain S4b-owned. G4/G5 cannot close without both actual witnesses. Original execution records remain historical; the focused NoGain test correction and its actual execution receipt are recorded separately in `D06-nogain-execution.json`. No acceptance is implied.
