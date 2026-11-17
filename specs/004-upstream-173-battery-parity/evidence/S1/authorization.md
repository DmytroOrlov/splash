# S1 — External reviewer authorization

Authorized scope: T016–T022, following completed T015.
T023–T026 remain independently reviewer-owned.

Verified inputs: O1–O9 in contracts/S1-wire-protocol.md;
154 captured source identities; exact ten-path S1 inventory.

Decision: protocol v17, 16-byte header, 26-byte StartEvent,
<QIIIIBB>, status schema 8, complete upstream mask payload.

First edit: native Protocol.hpp conflict resolution as
prescribed in the external reviewer's implementation prompt.

Native protocol source closure consists of Protocol.cpp,
ProtocolPeer.cpp and protocol_test.cpp plus existing headers.
No production archive link is required.

The original native test flags are preserved.
The Python codec suite imports the actual production codec
and independent Python peer without launching the server.

R-A1 consumer disposition:
All raw StartEvent codec and golden-vector formats belong
to S1. NativeRuntime event construction belongs to S3.
Remaining Python serving constructors and fixtures belong
to S5. Their existence is recorded, not evidence of closure.

Original test union:
- Native: 19 upstream functions plus two Battery-only functions.
- Python: 35 upstream methods plus two Battery-only methods.
- Preserve old-version rejection including v1, v12 and v13;
  extend rejection to incompatible v14/v15/v16.
- Preserve all original predicates, not only test names.
- Add strict merged-layout, enum/boolean and forced-mask checks.
- Independent golden bytes must not be regenerated solely
  from the implementation being tested.

HOLD criteria: any failed command, missing assertion,
unapproved source change, unapproved skip or unresolved
review finding prevents slice acceptance.

No later slice is authorized.

## Approved exact Git-free commands

```sh
mkdir -p build/engine-tests
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Protocol.cpp dev/tests/engine/ProtocolPeer.cpp dev/tests/engine/protocol_test.cpp -o build/engine-tests/protocol
build/engine-tests/protocol dev/tests/engine/protocol_golden.txt
.venv/bin/python -m unittest -v dev.tests.server.test_protocol_python
```

Python standard-library source edits, manifests and evidence recording are permitted. No Make invocation is approved.
