# S4a findings correction — T060

S4a-F01 and S4a-F02 were corrected together.

Exact correction delta:
- runtime/metal/MetalBackend.mm
- dev/tests/engine/metal_backend_test.mm
- dev/tests/engine/ane_ffn_test.mm

The previous 72 gate records and their logs remain unchanged.
The F01-F02 attempt adds 20 observations:
one base, eight links, eleven executions, all exit 0.

Four unaffected writer-authority and slot-file link/run
observations retain applicability by actual dependency and
binary identity.

Metal unfiltered registry: 63 passed, 0 failed.

Exact commands, environments, logs and source/output identities:
gate-results.json and final-gate-applicability.json.

Both findings have actual correction witnesses and independent
closure assessments. No unresolved local finding remains.

Recorded: 2026-11-26T20:30:50.331149+00:00
