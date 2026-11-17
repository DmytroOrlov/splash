# S1 — Targeted execution and acceptance evidence

**Tasks**: T021 (targeted acceptance) and T022 execution record for S1.
**Slice**: S1 — Wire and build registration.
**Date**: 2026-11-26.
**Result**: PASS for the authorized S1 codec/peer/golden/fixture predicates.
**Git**: No Git command was run in this implementation session. The operator-owned
repository detection result `operator_git_directory: ".git"` from
`evidence/S1/source-inputs.json` was consumed as recorded.

## 1. Mandatory prerequisite and hook checks

| Check | Result |
|---|---|
| `.specify/extensions.yml` | Absent; no before/after Implement hooks registered. |
| Approved prerequisite command | `.specify/scripts/bash/check-prerequisites.sh --json --require-tasks --include-tasks` returned `FEATURE_DIR=/Users/do/git/splash/specs/004-upstream-173-battery-parity` with `research.md`, `data-model.md`, `contracts/`, `quickstart.md`, `tasks.md`. |
| Checklist gate | `checklists/requirements.md`: 55 total, 55 checked, 0 unchecked. PASS. |
| Task state before execution | T001–T015 checked; T016–T102 unchecked. |
| Ten S1 input identities | All ten SHA-256 values in `source-inputs.json` matched the working tree before the first edit. |
| Ignore coverage | Existing `.gitignore` covers `build/`, `.venv`, `__pycache__/`, `.DS_Store`, `dist/`, `app/.build/`; no ignore file was modified. |
| Primary investigation | Not repeated. The external reviewer's source-grounded decisions were applied as supplied. |

## 2. Authorized source changes

Only these S1 source paths changed. `Makefile` was verified unchanged. No other
path in the 950-path operator source manifest changed.

| Path | SHA-256 after S1 |
|---|---|
| `runtime/engine/Protocol.hpp` | `c57e55e17cd2be06d2909f95674839fedf722a4544e553ee468c89abaca7385e` |
| `runtime/engine/Protocol.cpp` | `862c57c0ac613212a72a69eaf5055d99efc867f2822039d982541fb13a8781a7` |
| `server/protocol.py` | `6c5253805f2af748188570c39b5a06cd870cef5a1373473206733d3b34eed107` |
| `dev/tests/engine/ProtocolPeer.cpp` | `cacfaf7bef8a412100f0509fe8ea4d02aadaa844184cdc1015d8d459beaa4cb0` |
| `dev/tests/engine/protocol_golden.txt` | `c2ac0a7a532b8827c9fb57f1f3955336d4b9cbf2bce5f363c6318b3f44791832` |
| `dev/tests/engine/protocol_test.cpp` | `193e11085ee68efcf3c5dc35b88d285f23d677e658af56071483e68dc43aa6de` |
| `dev/tests/native_peer.py` | `aacfd45644d4b474b0b68c311d44618877153bfb9f9fe99d449907818d3a3691` |
| `dev/tests/server/test_protocol_python.py` | `209d9c42caac45573aaeb8d58aeb00022547ed1b546da5168dc7c40b45165db7` |
| `dev/native.mk` | `846a16de4a32c6b53f2f6e2d597326dec91d87ea3ea5891193943b1de82aee89` |

`Makefile` remained `f817a7f99bef49beeafac6878c3f10def14cfd02565c0f5324ed0bbde6401198`.
No out-of-scope conflict file was touched.

### Implemented wire decisions

- Protocol version 17; 16-byte frame header; status schema 8.
- StartEvent payload 26 bytes, `<QIIIIBB>`, fields at absolute offsets:
  `requestId` 16, `lane` 24, `matchedPromptTokens` 28,
  `capacityTokens` 32, `prefixTokens` 36, `stateSource` 40, `lostState` 41.
- Native encoder validates request ID, lane, zero capacity,
  `matchedPromptTokens > capacityTokens`, and `stateSource` outside
  None/Memory/Disk → EngineUnhealthy `InvalidEnumValue`.
- Native and Python decoders reject raw boolean bytes other than 0/1.
- Python decoder rejects lane ≥ 8, zero capacity, matched > capacity and
  invalid source/boolean as ProtocolFatal with the approved issue codes.
- MaskResponse remains `<QQII>` with mask words then forced tokens; the native
  framing codec does not adopt Python encoder-side odd-pair validation.

## 3. Final approved gates (actual commands and exit codes)

Run after every S1 source change, with no Make invocation, warning
suppression, stale library or old binary.

```sh
mkdir -p build/engine-tests
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Protocol.cpp dev/tests/engine/ProtocolPeer.cpp dev/tests/engine/protocol_test.cpp -o build/engine-tests/protocol
# NATIVE_COMPILE_EXIT=0

build/engine-tests/protocol dev/tests/engine/protocol_golden.txt
# NATIVE_RUN_EXIT=0
# stdout: native protocol tests passed

.venv/bin/python -m unittest -v dev.tests.server.test_protocol_python
# PYTHON_RUN_EXIT=0
# Ran 37 tests in 0.053s; OK
```

Raw outputs and exit statuses:

- `evidence/S1/logs/native-compile.log`, `native-compile.status`
- `evidence/S1/logs/native-run.log`, `native-run.status`
- `evidence/S1/logs/python-run.log`, `python-run.status`
- `evidence/S1/logs/wire-verification.log`
- `evidence/S1/logs/registration-witness.log`

No test was skipped, filtered, or substituted. No skip authorization was needed.

Capture note: an earlier output-capture wrapper for the same compiler command
used the zsh read-only name `status` and returned shell exit 1 after invoking
the compiler. No source changed; the command was immediately rerun with `rc`
and the approved invocation above completed with exit 0. Only the clean rerun
is used as gate evidence.

## 4. Source stability manifests

The operator-supplied 950-path source manifest was hashed with Python
`hashlib.sha256`, without Git.

| Manifest | Digest |
|---|---|
| Before final gates (`source-manifest-before.txt`) | `c89cc9680096940a744d6aaa47486c57c9e80631d8814dad7f51ef77b3eeff0f` |
| After final gates (`source-manifest-after.txt`) | `c89cc9680096940a744d6aaa47486c57c9e80631d8814dad7f51ef77b3eeff0f` |

The manifests are byte-identical. Nine paths differ from the T015 baseline:
the nine changed S1 sources above. `Makefile` is unchanged. The list of
changed paths contains no path outside the authorized S1 source inventory.

## 5. Artifact identity

| Artifact | Identity |
|---|---|
| Native binary | `build/engine-tests/protocol`, 333112 bytes, SHA-256 `a3b4b228c7f5225c61e54a0301215ca1692b863130189127a187613804005504` |
| Golden vectors | `dev/tests/engine/protocol_golden.txt`, SHA-256 `c2ac0a7a532b8827c9fb57f1f3955336d4b9cbf2bce5f363c6318b3f44791832` |
| Golden names | 31 unique entries: 30 frames plus the non-frame `supervision` entry |
| Frame versions | All 30 frame entries parse as `SPLH` version 17 with `len(frame) == 16 + payload_bytes` |
| Start literal | `53504c48110001011a000000000000005b00000000000000020000000010000000200000401000000201` |
| Start payload | `5b00000000000000020000000010000000200000401000000201` |
| Start fields | `(91, 2, 4096, 8192, 4160, 2, 1)` |
| Status JSON | Opaque payload unchanged in content: 8-byte correlation id 808 followed by `{\n  "schema_version": 6, "ready": true\n}`; its frame version is 17 |
| Supervision | Unchanged 24-byte non-frame entry; the golden contribution is independent of the frame version rewrite |

## 6. Build-registration witness (source-level, T018)

A direct protocol compile cannot prove Make registration; the source-level
witness is recorded separately:

- `TEST_DRAFT_VOCABULARY := $(ENGINE_TEST_BUILD)/draft-vocabulary` (line 182).
- Five Battery targets: `TEST_WRITER_AUTHORITY`, `TEST_DOMAIN_GOVERNOR`,
  `TEST_SNAPSHOT_PUBLICATION`, `TEST_ENGINE_WRITER`,
  `TEST_WEIGHT_IMAGES_WRITER` (lines 150–154).
- Dependency rules: draft vocabulary line 473; the five Battery rules lines
  476–480.
- Shared compile recipe membership: draft vocabulary and the four CPU Battery
  targets at lines 484–486; weight-images-writer at line 487, followed by the
  common `$(RUN_CONFIGURED) ... $(ENGINE_LINKFLAGS) -o $@` recipe.
- CPU execution: `TEST_DRAFT_VOCABULARY` line 762; writer/domain/snapshot/
  engine-writer lines 780–783.
- Metal execution: `TEST_WEIGHT_IMAGES_WRITER` line 799.
- Sanitizer registration: the five Battery targets and draft vocabulary have
  no pre-existing sanitizer target entries in `dev/native.mk`; none was added
  or removed. Existing protocol ASan/TSan registrations remain at lines
  61–62, 371, 978, 1088–1089.
- Independent protocol closure remains exactly
  `runtime/engine/Protocol.cpp`, `dev/tests/engine/ProtocolPeer.cpp`,
  `dev/tests/engine/protocol_test.cpp` (line 978), with no engine archive.
- `Makefile` was not modified. Its already-merged upstream DenseAttention,
  InklingVision, ShortConvolution and StateCodec source additions remain, as
  does the Battery `ResourceDomainLease.cpp` registration.

## 7. Closure boundary

Closed by S1 evidence only:

- E01 codec predicates: merged StartEvent capability union, byte agreement,
  capacity/enum/boolean validation, version 17 fail-closed peers.
- U08 codec/peer/fixture predicates: native/Python peer agreement, golden
  bytes, empty and non-empty forced-mask payload fidelity.

Not closed and not claimed:

- E02/E03 (native admission, Engine delivery, deferred replay) — owners S2/S3.
- U08 end-to-end public serving — owners S2/S3/S5.
- Live native-to-Python serving, Battery recovery, full library validation and
  physical acceptance.

## 8. Disposition

T021 and T022 local acceptance obligations are satisfied. T023–T026 remain
open and independently reviewer-owned. No later slice was started.
