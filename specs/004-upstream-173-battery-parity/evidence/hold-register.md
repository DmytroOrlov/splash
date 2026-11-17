# HOLD register

| Scope | Reason | Blocking gate | Release condition |
|---|---|---|---|
| Pre-implementation | Final consistency and owning authorization pending | G2/T010 and T015 | Actual Analyze PASS and S1 authorization |
| Per-slice | No slice has executed | G3 | Targeted tests and both reviews; all findings closed with applicable close-hold |
| Final | Union and real validation pending | G4 | Convergence, repository and physical gates |
| Human acceptance | No final approval | G5 | Explicit final human sign-off |

## Superseding current dispositions (D07)

| Scope | Disposition | Evidence / remaining condition |
|---|---|---|
| Pre-implementation and S1–S5 | CLOSED | Accepted owning slice and planning records |
| S6 software gates and reviews | ACCEPT | R017/R018, Convergence 019 and R020/R021; all eight findings closed |
| Software delivery | Operator acceptance only after final packaging | Separate D07 approval |
| Full physical and G4 | DEFERRED OPEN | Actual representative matrix, integrated smoke and both D06 witnesses |
| Full G5 | OPEN | Full evidence and human acceptance |
