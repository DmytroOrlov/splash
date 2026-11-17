# S1 Planning Contract — Wire and Build Registration

**Feature**: `004-upstream-173-battery-parity`

**Status**: Draft planning contract. Not implemented, not accepted.

**Dependencies**: None within the proposed plan. Build registration must be approved before execution.

## 1. Scope

Production touchpoints:

- `runtime/engine/Protocol.hpp`
- `runtime/engine/Protocol.cpp`
- `server/protocol.py`
- required reconciliation in `dev/native.mk`

Test scope:

- `dev/tests/engine/ProtocolPeer.cpp`
- `dev/tests/engine/protocol_test.cpp`
- native protocol suites and fixtures
- Python `dev.tests.server.test_protocol_python`
- shared golden vectors and independent peer fixtures

This contract covers the merged binary wire contract and its build registration. It does not cover Engine execution, NativeRuntime lifecycle, model residency or serving semantics except where a wire field is attributed.

## 2. Verified observations

| ID | Observation |
|---|---|
| O1 | Target native and Python codecs use protocol version 16; Battery codecs use version 14. |
| O2 | Both use a 16-byte frame header. |
| O3 | Upstream StartEvent fields are `requestId:u64`, `lane:u32`, `matchedPromptTokens:u32`, `prefixTokens:u32`, `stateSource:enum`, `lostState:bool`. |
| O4 | Battery adds request-local `capacityTokens`. |
| O5 | Upstream StartEvent payload is 22 bytes; Battery payload is 20 bytes. |
| O6 | Upstream Python `_MASK_RESPONSE` is `struct.Struct("<QQII")`; the two counts cover mask words and forced token words. |
| O7 | Protocol binary dependencies are `runtime/engine/Protocol.cpp`, `dev/tests/engine/ProtocolPeer.cpp` and `dev/tests/engine/protocol_test.cpp`; it does not link the full engine library. |
| O8 | Default target path is `build/engine-tests/protocol`. |
| O9 | `dev/native.mk` currently contains the upstream `TEST_DRAFT_VOCABULARY` registration and Battery writer/domain/snapshot registrations in conflict. |

## 3. Proposed contract

### 3.1 Protocol version and frame

| Property | Value |
|---|---|
| Protocol version | 17 |
| Frame header | 16 bytes, unchanged |
| StartEvent payload | 26 bytes |
| Python StartEvent format | `struct.Struct("<QIIIIBB")` |
| Status schema | Target-stage capabilities preserved; no regression |
| Legacy decode | Not proposed for incompatible versions |
| Target frame/enum/limit surface | Every target-upstream frame type, enum semantic, size/length limit and failure classification is preserved; none is removed or renumbered except the coordinated StartEvent/version change. |

### 3.2 StartEvent layout

```text
offset  field                 type
0       requestId             u64
8       lane                  u32
12      matchedPromptTokens   u32
16      capacityTokens        u32
20      prefixTokens          u32
24      stateSource           u8
25      lostState             u8
```

The exact byte offsets above follow the declared Python format and are the planning reference for the native codec. The native layout must produce the same bytes under its serialization rules; the reviewer must confirm packing/alignment against the actual codec.

### 3.3 Semantics

- `requestId` identifies the request; capacity and prefix/state telemetry are request-local.
- `lane` is the serving lane.
- `matchedPromptTokens` is the upstream matched-prefix count.
- `capacityTokens` is the Battery effective capacity from the Engine that served the request.
- `prefixTokens` is the upstream prefix-token telemetry.
- `stateSource` is the upstream enum describing the state source.
- `lostState` reports whether retained state was unavailable/lost; it must reflect the actual outcome.

### 3.4 Capacity and enum validation

Reject as invalid:

- `capacityTokens == 0`;
- `matchedPromptTokens > capacityTokens`;
- any invalid `stateSource` enum value;
- any invalid `lostState` boolean encoding;
- truncated, oversized or malformed payloads.

Invalid capacity is a fail-closed condition. Missing capacity is not zero and must not be fabricated. Capacity refusals remain request-scoped nonretryable `ErrorEvent`s, not the retired `CapacityExhaustedEvent`.

### 3.5 Mask response

- Preserve `_MASK_RESPONSE` as `"<QQII"`; the two counts are mask-word count and forced-token count.
- Preserve forced tokens through admission, Engine execution and deferred-writer replay.
- Empty forced-token vectors are valid and distinct from an absent or malformed field.
- Malformed, oversized or truncated forced tokens fail closed with no partial mask delivery.

### 3.6 Build registration

Reconcile `dev/native.mk` so that both of the following remain registered:

- upstream `TEST_DRAFT_VOCABULARY`;
- Battery writer, domain and snapshot test registrations.

Do not drop a registration merely because the merge chose one side. The exact target names/paths are external-review work; this contract requires both capability sets.

## 4. Required assertions and evidence

| Assertion | Positive evidence | Negative evidence |
|---|---|---|
| Merged StartEvent encodes/decodes both capability sets | Native and Python decode the same golden bytes to the same values | No field is dropped, reordered or defaulted |
| Capacity validation | Valid capacity accepted | Zero capacity and matched > capacity rejected |
| Enum/boolean validation | Valid values accepted | Invalid values rejected without partial decode |
| Forced-token round trip | Non-empty forced tokens survive encode/decode | Truncated/oversized forced tokens rejected |
| Protocol version | v17 peers agree | v14/v16 incompatible peers fail closed |
| Frame header | 16 bytes preserved | No 24-byte or v7 framing restoration |
| Status schema | Target capabilities preserved | No status-schema regression |
| Build registration | Both upstream and Battery test groups registered | No registration silently dropped |

**Candidate Python gate**:

```sh
.venv/bin/python -m unittest dev.tests.server.test_protocol_python
```

This command has not been executed and is not approved merely by appearing here. The reviewer must confirm that its full invocation path is Git-free.

**Candidate native protocol binary**:

```text
build/engine-tests/protocol
```

The build command and execution environment require external approval. Do not claim native-to-Python live serving evidence in S1; S1 establishes codec/peer/golden-vector agreement only.

## 5. External dependencies

- R-A1: Confirm no same-tree consumer assumes old StartEvent offsets.
- R-A2: Approve protocol version and layout through Plan/Tasks review.
- R-A3: Supply exact Git-free build/run commands for the protocol binary.
- R-B1: Confirm `dev/native.mk` registration names and target paths.
- R-T1: Git-safe command matrix.

## 6. HOLD

S1 HOLD remains until:

1. external reviewer authorization with verified source evidence;
2. all required assertions above are executed with recorded exit codes;
3. independent external source-level review closes;
4. separate slice-review closes;
5. findings are corrected and finding-scoped slice-close-hold is satisfied.

No native-to-Python live serving claim is permitted from this slice.
