# S6 Planning Contract — Final Integration and Evidence

**Feature**: `004-upstream-173-battery-parity`

**Status**: Draft planning contract. Not implemented, not accepted.

**Dependencies**: S1–S5.

## D07 — software-only delivery boundary

The operator-approved D07 record in `evidence/S6-preparation/D07-software-delivery-decision.json` takes precedence over the full-acceptance sequencing below only for software delivery. R-P is not a software authorization blocker. Corrective preparation under a separate bounded reviewer authorization is not T089 acceptance. Software delivery requires complete applicable software assertion reconciliation and gates, software Convergence, explicit applicable approvals, both independent reviews, finding-scoped closure and software evidence packaging, then explicit operator software-delivery acceptance. Only the operator may complete the rebase. A software-ready disposition is not full S6 acceptance, G4 or G5. T092, both D06 actual installed-model witnesses, outstanding physical integrated smoke, full T093/G4 and T102/G5 remain OPEN. Do not mark partly fulfilled tasks complete. All physical observations, requirements, distinct test predicates and review gates below remain mandatory for full acceptance. No functional waiver or new source allowance is created by D07.

## 1. Scope

- Cross-group assertion-union reconciliation.
- Integration scenarios across wire, Engine, lifecycle, residency, storage and serving.
- Repository-level validation.
- Physical Apple Silicon validation.
- Convergence.

S6 is not a holding area for known uncorrected defects in earlier accepted slices. Every earlier slice must satisfy its own approved acceptance and both reviews before S6 closure can be claimed.

## 2. Verified observations

| ID | Observation |
|---|---|
| O1 | `dev/Makefile` defines `RELEASE_VERSION ?= $(shell git describe --tags --always)`. |
| O2 | `dev/Makefile` defines `check: check-source check-native-engine check-python check-app`. |
| O3 | `check-source` invokes Git directly; its architecture dependency invokes Git through `check_architecture.py`. |
| O4 | `test-python` depends on the production native target. |
| O5 | `build_identity.py` computes deterministic identity from runtime sources and build constants; it does not require Git. |
| O6 | The interrupted rebase and existing build outputs make stale-binary acceptance unsafe. |
| O7 | `TestRegistry.hpp` supports `--list` and `--filter`; a filtered run with zero executed tests fails. |
| O8 | The historical 36-case reconciliation is a binding regression input, not a current pass threshold. |

## 3. Assertion-union contract

Every migrated test must be mapped at assertion level:

| Column | Requirement |
|---|---|
| Original side and test | Battery or upstream identity. |
| Original fixture and stimulus | Setup, inputs and controlled seam. |
| Original predicate | Exact observable predicate, including negative and boundary cases. |
| Target contract | Requirement ID and expected target behavior. |
| Replacement or preserved assertion | Preserved assertion or source-grounded replacement. |
| Registration and execution witness | Binary/suite registration plus proof the predicate executed. |
| Disposition | Preserved / changed-contract / rejected with evidence. |

Rules:

- A changed-contract disposition requires source evidence and a corresponding replacement assertion.
- A binary passing without executing the migrated predicate does not establish preservation.
- Test definitions, registrations, fixtures and actual assertions are preserved; a filtered zero-test run fails.
- No historical count or timing is a current threshold.
- The 36-case reconciliation must be re-derived against the target, including pending-restore cancellation, real FD revision fencing, one ReadyEvent, fail-closed invalid-context adoption, two populated recovery cycles and Python startup/no-premature-wire behavior.
- No unresolved case may remain at Convergence. Under D04 one predicate ledger can serve multiple evidence documents through explicit references; every distinct predicate retains its own actual witness.

## 4. Repository validation and Git boundary

The human operator executes Gate-dependent repository commands. The agent may execute only concrete targeted commands whose complete invocation path is approved as Git-free.

| Command/gate | Owner | Rule |
|---|---|---|
| `make check` | Operator | Invokes Git through `check-source`/architecture checks; not agent-safe. |
| `make test` and equivalents | Operator | Exact expansion must be verified; `test-python` depends on native production target. |
| Native focused binaries | Agent only with approved command | Must not expand through a Git-dependent Make target. |
| Python targeted `unittest` | Agent only with approved command | Full invocation path must be Git-free. |
| `swift test --package-path app --no-parallel` | Agent only with approved command | Subject to approval; not executed here. |
| Sanitizer/hardware checks | Operator or approved agent command | Must be retained. |

D04: run one operator-owned frozen-source final sequence. Aggregate aliases may be covered by actual executed equivalent checks only after verifying identical scope, flags, artifacts, source identities and exit evidence. Record alias coverage (not an executed alias); otherwise execute the missing checks. Preserve serial GPU ordering and distinct sanitizer/model/hardware cases. D05: keep upstream architecture layer/counting rules and 31,209 reference; measure resolved engine count and obtain separate approval for any justified bounded Battery allowance. No automatic 36,606 selection, budget inflation or moving code to evade counting.

Prohibitions:

- Do not alter build or architecture checks merely to avoid operator-owned Git operations.
- Do not substitute a fake Git executable that returns fabricated success.
- Do not use `make -n` as proof that a Make target is Git-free.
- Do not mask exit codes with pipelines.
- Record actual exit codes, skip reasons and source identity.
- Do not infer native binaries from the count of printed native commands.
- Do not treat unexecuted commands as passes.

## 5. Physical Apple Silicon validation

Candidate representative matrix (D04: GDN plus one verified window-tail representative; prefer Inkling if it covers tail and vision. Add another only for a distinct uncovered mechanism):

| Candidate | Mechanism | Status |
|---|---|---|
| `mlx-community/Qwen3.8-27B-4bit` | Recurrent GDN/composite-state recovery | Candidate, availability not claimed |
| `mlx-community/flint-mixed-3-4bit` | Windowed attention/state-tail behavior | Candidate, availability not claimed |
| Inkling-2-Mini | Window-tail/draft; applicable image paths | Candidate, availability not claimed |

D06: D06 transfers only execution of `reconstructed_history_cost=PASS` and `installed_ane_recovery=verified_split_adopted` to mandatory S6/T092; both remain OPEN until observed. All implementation, registrations, deterministic gates, both independent reviews and all other local predicates (including NoGain adoption) remain S4b-owned. G4/G5 cannot close without both actual witnesses. Use the eligible prepared dense-model commands and positive markers recorded in `evidence/S4b/installed-model-witnesses-011.json`; revalidate identities against the final source and rebuild applicable outputs if required.

Before final acceptance, validate:

- exact hardware availability;
- installed model artifacts;
- applicable cached-state formats;
- mechanism coverage per configuration.

Required observations:

- at least two populated Battery/AC cycles per distinct mechanism;
- unchanged native process identity;
- exactly one ReadyEvent;
- objective expensive-residency release;
- retained-graph identity;
- actual restored state boundaries;
- suffix-only prefill measured by native prefill-token counter delta over an isolated request;
- zero preserved-prefix replay, synthetic recovery prompt or full-context warmup in populated warm cycles (first-load D01 is separate). Observe actual ANE split execution where model and hardware support it; retain distinct deterministic model/format cases, disabled-mode Battery/AC/Unknown and ordinary integrated smoke.

Direct physical observations are separate from deterministic proofs. No privileged or unavailable measurement is claimed. A single configuration may cover multiple mechanisms only with source evidence and recorded observations.

## 6. Convergence gate

Convergence requires:

- complete assertion-level test union;
- all applicable repository-level gates, including current equivalents of `make check`, `make test`, Ruff, architecture and native/Python/Swift suites;
- actual exit codes, skip reasons and source stability across the sequential gates;
- no pipeline-masked exit code;
- physical validation archive, including actual execution of both D06 witnesses;
- explicit human approval for every skipped gate, exception or reduced requirement;
- zero unresolved findings or HOLD states without sufficient evidence.

No exception is implicitly approved.

## 7. Review and closure workflow

For each slice, including S6:

1. External reviewer authorization based on verified source evidence.
2. Complete implementation of the prescribed slice.
3. Targeted acceptance execution with recorded exit codes and source identity.
4. Independent external source-level review.
5. Separate independent slice-review.
6. Findings correction where necessary.
7. Finding-scoped slice-close-hold after correction.

The captured project did not contain identified `slice-review` or `slice-close-hold` definitions. This does not establish global unavailability. No command name is invented. The operator has confirmed separate independent review sessions in addition to external source-level review. Each slice must pass both reviews. After correction of findings, slice-close-hold examines only the correction delta and remaining findings.

## 8. External dependencies

- R-AS: Final assertion-union dispositions and re-derived 36-case reconciliation.
- R-P: Physical configuration availability and representative coverage.
- R-T1: Exact Git-safe execution command matrix.
- R-T2: RESOLVED — separate independent review sessions; execution of every applicable review gate remains mandatory.
- R-G0: Complete source inventory before Plan acceptance.
- All prior slice acceptances.

## 9. HOLD

S6 and final acceptance remain on HOLD until all prior slices are accepted, the assertion union is complete, repository gates pass with actual exit codes and stable source, physical validation is archived, Convergence passes and applicable human approvals are recorded.
