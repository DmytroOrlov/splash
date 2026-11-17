# S1-F01 — Wire layout documentation

Severity: low. Documentation-only correction.
Owner: operator.
Both product reviews passed; external follow-up found the omitted capacityTokens field in the layout comment.
Only Protocol.hpp changed. All 950 source identities verified.
Affected native gates passed. Python source and predicates unchanged.
CLOSED: external correction verification passed. Operator explicitly waived an additional review invocation.

2026-11-26T13:46:19.728621+00:00

[
  {
    "command": [
      "xcrun",
      "-sdk",
      "macosx",
      "clang++",
      "-std=c++20",
      "-O2",
      "-Wall",
      "-Wextra",
      "-Werror",
      "-Iruntime",
      "-Idev",
      "-mmacosx-version-min=26.4",
      "runtime/engine/Protocol.cpp",
      "dev/tests/engine/ProtocolPeer.cpp",
      "dev/tests/engine/protocol_test.cpp",
      "-o",
      "build/engine-tests/protocol"
    ],
    "exitCode": 0,
    "log": "specs/004-upstream-173-battery-parity/evidence/S1/logs/F01-0.log"
  },
  {
    "command": [
      "build/engine-tests/protocol",
      "dev/tests/engine/protocol_golden.txt"
    ],
    "exitCode": 0,
    "log": "specs/004-upstream-173-battery-parity/evidence/S1/logs/F01-1.log"
  }
]
