# Requirements Quality Checklist: Splash 1.7.3 Battery Warm-Recovery Parity Migration

**Purpose**: Validate specification completeness, traceability, acceptance readiness and migration-governance coverage before Clarify and Plan; Analyze follows Plan and Tasks.

**Created**: 2026-11-25

**Feature**: [spec.md](../spec.md)

**Historical contract**: [battery-88ddfcf8.md](../contracts/battery-88ddfcf8.md)

**Coverage ledger**: [coverage.md](../contracts/coverage.md)

**Note**: This checklist is reviewer-owned. `[x]` means the requirements-quality criterion has been reviewed and satisfied for this specification; it does not mean implementation, test, review, gate or physical-validation work is complete.

## Content Quality

- [x] The specification is a semantic migration, not a new Battery feature, redesign or conflict-resolution patch.
- [x] Historical contracts (`001`–`003` and `contracts/battery-88ddfcf8.md`) are referenced as regression sources without being modified or reinterpreted.
- [x] The objective is the intersection of the Battery contract and Splash 1.7.3 capabilities; neither side wins wholesale.
- [x] User stories are prioritized and state operator/system value, not implementation tasks.
- [x] Mandatory sections are present: user scenarios and testing, functional and non-functional requirements, success criteria, assumptions, compatibility constraints, coverage traceability, open questions, scope and HOLD.
- [x] No concrete architectural solution, ownership implementation, protocol version, field layout or final slice boundary is selected.
- [x] Historical protocol numbers, schema numbers, API names, test counts, manifest counts and measured durations are treated as context or evidence, not automatic requirements.
- [x] All new artifacts are in English.

## Requirement Completeness

- [x] Every Battery contract category `B00`–`B22` has stable, individually testable requirements.
- [x] Every upstream capability group `U01`–`U08` has preservation requirements and assertion obligations.
- [x] Every verified semantic incompatibility `E01`–`E03` has explicit capability-complete requirements.
- [x] The complete historical contract is preserved verbatim in `contracts/battery-88ddfcf8.md`; its headings align with the supplied line ranges and it is 599 lines.
- [x] Every material prohibition in the historical contract is represented by a requirement or an explicit negative observation.
- [x] The independent cases required by the invocation are represented: static/dynamic context separation, cold versus warm startup, candidate ownership/rollback, admitted-work closure, cancelled restore tickets, independent drains, four handoff witnesses, move-only authority, callback ordering, worker/owner publication, stale reaping, two-phase publication, newer-AC branches, terminal Shutdown, repeated warm cycles, transactional restore, pending offload, Python ordering/freshness and physical-status truthfulness.
- [x] Edge cases cover disabled mode, cold Battery startup, populated warm recovery, repeated recovery cycles, concurrency races, failure paths and Shutdown.
- [x] Dependencies and assumptions are identified.
- [x] The specification distinguishes historical regression obligations from current validation.
- [x] The specification does not claim that assertion-level reconciliation, source inventory or physical validation has already been performed.
- [x] No `[NEEDS CLARIFICATION]` markers remain. Clarify Session 2026-11-25 resolved `Q1` and `Q2`; the Open Questions section retains only technical source-inspection questions.

## Traceability and Acceptance

- [x] Every functional requirement has a coverage row in `contracts/coverage.md`.
- [x] Every coverage row states a required positive observation, a required negative observation and an intended acceptance/evidence method.
- [x] No coverage row relies only on "warm recovery" or "tests pass".
- [x] Every `B00`–`B22`, `U01`–`U08` and `E01`–`E03` category has a dedicated coverage section.
- [x] The coverage ledger distinguishes `CONTRACT`, `HISTORICAL-EVIDENCE`, `UPSTREAM-CAPABILITY`, `UNRESOLVED-SOURCE` and `DEFERRED-PRODUCT` statuses.
- [x] Uncertain compatibility points are marked for source investigation rather than assumed.
- [x] Bidirectional traceability from Battery/upstream requirements to acceptance assertions is required.
- [x] Assertion-level test-union reconciliation is required; test names, binaries, counts and historical pass evidence are explicitly insufficient.
- [x] Changed contracts require a source-grounded rationale and replacement assertions.
- [x] Negative assertions and boundary conditions are explicitly preserved.
- [x] The specification requires the later source inventory to cover all 154 changed paths, all 34 unmerged paths, all 102 conflict-stage records and the 120 other changed paths, including automatically merged semantic conflicts.
- [x] The specification does not treat the 104-path pre-rebase overlap as a conflict count.

## Delivery and Gates

- [x] The specification requires dependency-coherent slices sized for one run at approximately GPT-6.1 Terra Low capability (AA Intelligence Index about 29).
- [x] Oversized implementation batches and fragmented micro-slices are both prohibited.
- [x] Final slice boundaries are explicitly deferred to Plan/Tasks.
- [x] Each slice is required to have explicit scope/dependencies, verified source evidence, a first edit, assertions, targeted tests, targeted acceptance gates, external source-level review and separate slice-review.
- [x] Each slice is required to state HOLD and findings-resolution criteria.
- [x] Analyze is a mandatory pre-implementation gate.
- [x] Convergence is a mandatory post-implementation gate.
- [x] All applicable repository-level gates are required, including current equivalents of `make check`, `make test`, Ruff, architecture and native/Python/Swift suites.
- [x] Actual exit codes, skip reasons and source stability are required; pipeline masking is prohibited.
- [x] Physical Apple Silicon validation of actual residency release and retained-state reuse is required.
- [x] Direct physical observations are distinguished from deterministic proofs and from privileged/unavailable measurements.
- [x] Historical counts and timings are not treated as current pass thresholds.
- [x] Explicit human approval is required for every skipped gate, exception or reduced acceptance requirement.
- [x] No finding or HOLD status may close without sufficient evidence.
- [x] Rebase completion is explicitly human-only.
- [x] The authoring boundary (feature directory only, no Git, no production/test/build/historical-spec edits, no downstream commands) is explicit.

## Feature Readiness

- [x] Every functional requirement has at least one clear acceptance/evidence row.
- [x] User scenarios cover the primary flows: disabled mode, warm recovery in one generation, protocol/mask compatibility, upstream capability preservation, transactional retained state, lifecycle races and Shutdown, and migration governance.
- [x] Success criteria are measurable and trace to the requirements.
- [x] The specification prescribes no implementation architecture. Historical class names are explicitly capability labels, and the mandated 16-byte framing/status-schema compatibility constraints are acceptance constraints, not a design.
- [x] The specification is ready for external review, with implementation still on HOLD.
- [x] The specification is ready for Plan drafting. Independent Clarify review completed on 2026-11-25. Both decisions are consistent with the requirements and coverage ledger; all 184 requirement IDs are preserved. Plan acceptance, source inventory and implementation authorization remain subject to their respective gates.

## Open Questions

- [x] **Q1 answered — retention scope for new 1.7.x state mechanisms.** Recorded 2026-11-25: every retained-state mechanism preserves its upstream lifetime, compatibility, retirement, eviction, reclaim and reuse semantics; Battery introduces no additional invalidation policy; compatible retained state is reused and cold fallback is limited to genuinely unavailable, invalid, incompatible, unsafe or normally evicted state; every materially distinct mechanism requires deterministic positive and negative evidence.
- [x] **Q2 answered — model-family and weight-format coverage for warm-reuse evidence.** Recorded 2026-11-25: physical validation uses a representative Apple Silicon matrix covering materially distinct retention and recovery mechanisms, including GDN/composite-state reuse and windowed-KV/state-tail behavior; remaining families, formats and execution paths retain deterministic obligations, with the exact matrix deferred to source-grounded planning.

**Status**: Both questions are resolved by Clarify Session 2026-11-25 and recorded in `spec.md`; the answers are binding acceptance scope, not implementation-agent decisions.

## Pending Implementation and Evidence Gates (informational)

The authoritative gate definitions are G0–G5 in `spec.md`.
These are not requirements-quality checkboxes and none is claimed as executed:

| Gate | Status |
|---|---|
| G0 — Source inventory | PENDING |
| G1 — Requirements and coverage review | PENDING |
| G2 — Analyze after Plan and Tasks | PENDING |
| G3 — Per-slice tests and both reviews | PENDING |
| G4 — Convergence, test union, full gates and physical validation | PENDING |
| G5 — Human acceptance and applicable exception approvals | PENDING |

Rebase completion remains human-only and subject to final acceptance.
Moving future evidence out of checkbox state does not waive any gate.

## Validation Results

| Check | Result | Note |
|-------|--------|------|
| Historical contract verbatim and complete | PASS | External reviewer restored the exact commit-message bytes and checked SHA-256 against the captured Git object. |
| Battery category coverage `B00`–`B22` | PASS | 23 categories, 134 requirements, 93 coverage rows. |
| Upstream capability coverage `U01`–`U08` | PASS | 8 groups, 16 requirements, 8 coverage rows. |
| Verified incompatibility coverage `E01`–`E03` | PASS | 3 groups, 10 requirements, 3 coverage rows. |
| Governance coverage | PASS | 16 requirements, 12 coverage rows. |
| Non-functional coverage | PASS | 8 requirements, 8 coverage rows. |
| Requirement-to-coverage linkage | PASS | 176 functional requirements and 8 non-functional requirements all appear in the coverage ledger; zero missing and zero extra. |
| No concrete architecture/protocol/slice selection | PASS | Explicitly deferred; capability-only requirements. |
| Material Clarify questions resolved | PASS | `Q1` and `Q2` were resolved on 2026-11-25 and recorded in `spec.md`; the approved retention and physical-validation scopes are reflected in the requirements and coverage ledger. |
| Implementation evidence | PENDING | No inventory, reconciliation, test, review, gate or physical validation has been executed. |

## Notes

- The specification and coverage ledger deliberately use capability language for historical class names. `RuntimeResources`, `ModelResidency`, `RuntimeModel`, `Engine`, `RecoveryCandidate`, `ResourceDomainLease` and `ResidencyWorker` denote required lifetime relations, not approved 1.7.3 APIs.
- `Q1` and `Q2` were resolved by Clarify on 2026-11-25. Technical questions are listed separately in `spec.md` and belong to external source inspection.
- Implementation remains on HOLD. Independent external review of the Clarify result is complete. Source-grounded Plan drafting may proceed; implementation still requires G0/G1, reviewed Plan and Tasks, and a passing Analyze.
- No test, review, gate, source inventory or physical observation has been run for this migration. The `PASS` entries above are specification-quality checks only.
- Constraint nonconformance: the no-Git rule applied from invocation start, yet the agent executed `git status`. The session shows no Git mutation from that command; this does not retrospectively authorize it. No further Git execution by an agent is permitted.
