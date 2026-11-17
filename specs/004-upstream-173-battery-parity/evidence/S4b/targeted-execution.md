# S4b targeted execution — final applicability after R012

**20/20 applicable suites PASS; 24/24 current build outputs verified.** The historical pre-R012 report is preserved in `R012-pre-correction/targeted-execution.md`. The actual initial full build and final 115-member archive passed; the D06 test-only successor build changed only `runtime-bootstrap`. No production change or new build in R012.

Current source manifest SHA-256 `f6c21304323cd6d6af69a5aba038084fcf01cd4f8f8e5c2536df0bee5989ef1d`. Full exact commands, environments, actual exit codes, log hashes, artifact identities and applicability are in `final-gate-applicability.json`. Preserve `gate-results.json`, all 97 original attempt records and logs, shader correction records, both D06 attempts and seven fresh R012 attempts.

| Suite | Exit | Actual log | Applicability |
|---|---:|---|---|
| runtime-bootstrap | 0 | [D06-nogain-runtime-bootstrap.log](D06-nogain-runtime-bootstrap.log) | successor full suite, 28 PASS including NoGain |
| native-main | 0 | [1795770245448025000-native-main.log](1795770245448025000-native-main.log) | historical execution with identical final input artifacts |
| ane-ffn-startup | 0 | [1795770245823200000-ane-ffn-startup.log](1795770245823200000-ane-ffn-startup.log) | historical execution with identical final input artifacts |
| elastic-kv-pool | 0 | [elastic-kv-pool.log](R012-F01/elastic-kv-pool.log) | fresh execution on final source and artifacts |
| ane-ffn-breaker | 0 | [ane-ffn-breaker.log](R012-F01/ane-ffn-breaker.log) | fresh execution on final source and artifacts |
| ane-ffn-calibration | 0 | [ane-ffn-calibration.log](R012-F01/ane-ffn-calibration.log) | fresh execution on final source and artifacts |
| model-execution-plans | 0 | [1795769496382197000-model-execution-plans.log](1795769496382197000-model-execution-plans.log) | historical execution with identical final input artifacts |
| native-arguments | 0 | [native-arguments.log](R012-F01/native-arguments.log) | fresh execution on final source and artifacts |
| model-configuration | 0 | [model-configuration.log](R012-F01/model-configuration.log) | fresh execution on final source and artifacts |
| backend-benchmark-cli | 0 | [1795770246212187000-backend-benchmark-cli.log](1795770246212187000-backend-benchmark-cli.log) | historical execution with identical final input artifacts |
| runtime-resources | 0 | [1795770246670563000-runtime-resources.log](1795770246670563000-runtime-resources.log) | historical execution with identical final input artifacts |
| pressure-serving | 0 | [1795770288838896000-pressure-serving.log](1795770288838896000-pressure-serving.log) | historical execution with identical final input artifacts |
| qwen-state-storage | 0 | [qwen-state-storage.log](R012-F01/qwen-state-storage.log) | fresh execution on final source and artifacts |
| metal-backend | 0 | [completion-010-metal-backend.log](completion-010-metal-backend.log) | historical execution with identical final input artifacts |
| handoff | 0 | [shader-correction-handoff.log](shader-correction-handoff.log) | historical execution with identical final input artifacts |
| ane-ffn-kernels | 0 | [1795770330899287000-ane-ffn-kernels.log](1795770330899287000-ane-ffn-kernels.log) | historical execution with identical final input artifacts |
| ane-ffn-split | 0 | [1795770333609085000-ane-ffn-split.log](1795770333609085000-ane-ffn-split.log) | historical execution with identical final input artifacts |
| ane-ffn-faults | 0 | [1795770354120548000-ane-ffn-faults.log](1795770354120548000-ane-ffn-faults.log) | historical execution with identical final input artifacts |
| ane-ffn-program | 0 | [1795770445626895000-ane-ffn-program.log](1795770445626895000-ane-ffn-program.log) | historical execution with identical final input artifacts |
| ane-program-faults | 0 | [ane-program-faults.log](R012-F01/ane-program-faults.log) | fresh execution on final source and artifacts |

The seven fresh executions include all four R012-F01 findings and the three additional suites with absent original executed-artifact hashes. No failed timing attempt is removed or relabeled. Conditional trigger paths unchanged. The remaining twelve historical suite receipts carry forward by identical input hashes; adjacent production host-step shader identity is corroborated by the prior successful build records (not claimed as newly observed by those original attempts).

The two installed-model executions remain OPEN under D06/S6/T092; neither was run. Actual installed-model availability, D06 positive markers and all other S6 physical obligations remain required. No S4b acceptance or S5 authorization is implied.


## R013 final disposition (supersedes earlier pending/HOLD wording)

Independent close-hold S4B-CLOSE-HOLD-013: ACCEPT. F01/F02/F03 CLOSED; see `slice-close-hold.md`. S4b local acceptance established, with 20 applicable deterministic results at the reviewed source identity. Exactly two D06 installed-model execution witnesses remain OPEN at S6/T092. Historical receipts and original HOLD are preserved; no S6 or G4/G5 acceptance.
