# Independent slice review protocol

Date: 2026-11-25
Disposition: Review invocation mechanism resolved.

Every implementation slice requires:

1. Source-grounded external reviewer authorization.
2. Complete slice implementation and targeted acceptance gates.
3. Independent external source-level review.
4. Separate independent slice-review.
5. Correction of any findings.
6. Finding-scoped slice-close-hold after corrections, if applicable.
7. Closure before advancement.

The separate reviewer must not be the implementation agent
continuing its own session.

Finding records contain id, slice, severity, evidenceRequired,
owner, status and closureEvidence.

When both reviews find no issues, record a zero-findings
disposition. Do not manufacture a finding or repeat sufficient
evidence.

No review gate is waived. No Git operation is delegated.
Implementation remains subject to pre-implementation HOLD.
