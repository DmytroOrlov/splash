# S2 — Targeted execution, reconciled final source

Disposition: PASS for all twelve targeted execution gates.
Independent finding closure remains pending.

Current source:
`F03-F05/source-manifest-after.json`.

Initial and F01/F02 manifests remain historical execution identities.
The current applicability of every execution is recorded separately
in `F03-F05/final-gate-evidence.json`.

Only engine_commands_test.cpp changed after F01/F02.
No production source changed in F03-F05.

One fresh gate and eleven applicable earlier execution witnesses.
No required gate waived. No filtered execution. No new skips.

| Gate | Compile | Run | Binary SHA-256 | Execution evidence |
|---|---:|---:|---|---|
| engine-cache | 0 | 0 | `2a49bdeff417143f0279cc6210bad590a1a40213d4f36757928f6a27e68b5bf3` | `specs/004-upstream-173-battery-parity/evidence/S2/gate-results.json` |
| cache-property | 0 | 0 | `19378af843b1d62befb838a2a8fd085367e716d3206eabca7c0bcafd59d9719c` | `specs/004-upstream-173-battery-parity/evidence/S2/gate-results.json` |
| kv-page-cache | 0 | 0 | `0952b8b25742e6730fecf89a7d24d745a2bf340871f50476eef447d7e7dd2ad9` | `specs/004-upstream-173-battery-parity/evidence/S2/gate-results.json` |
| kv-page-tier-host | 0 | 0 | `a8b858a8a0d64336cbd158a35a06fbccc1601218fc8d090026ced61665cd6fc1` | `specs/004-upstream-173-battery-parity/evidence/S2/gate-results.json` |
| engine | 0 | 0 | `5ad66125f645343a28dfa17aa16a25ce171129cb557e974b35d9c7ade7926f6c` | `specs/004-upstream-173-battery-parity/evidence/S2/F03-F05/gate-results.json` |
| memory-governor | 0 | 0 | `a3a95a80e197c18a89080cfa893bda88cec3d940ad9a629eeeb4c4b71b2bd76b` | `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/gate-results.json` |
| memory-ledger | 0 | 0 | `5d93bf73993ec044c6614fef7696966d65bc1e760886182382eb4dc39c6b570c` | `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/gate-results.json` |
| weight-residency | 0 | 0 | `676babda762826f19e69214ea51078b226f9ab6adf746eecce0ff22326ae58a5` | `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/gate-results.json` |
| writer-authority | 0 | 0 | `ce597f30dd4bd21b8dde2361d73d82fd5f3831b423c6c179bf121c3e5a2e600d` | `specs/004-upstream-173-battery-parity/evidence/S2/gate-results.json` |
| domain-governor-scope | 0 | 0 | `f2d6a6d8dcbb899f6fea797aecf79bb082fe93168a80a0a1ffac04d3adb26357` | `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/gate-results.json` |
| memory-snapshot-publication | 0 | 0 | `f853e677fc9e9c2687e2d9d322a079bb414a4524865d361560bb24a9208757d9` | `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/gate-results.json` |
| engine-writer | 0 | 0 | `f5c2a1afbbb04877973bc75ad9a2f60e142194e611efba218eb209e491f8f0c6` | `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/gate-results.json` |

## Current changed source identities

- `dev/tests/engine/TestEngine.hpp`: `d2d1fe9d24a228619978442c90c855ddea710caaefd57357281b7e9922ab6009`
- `dev/tests/engine/TestExecutor.hpp`: `66cfd704d036154896230531eec0f6cbf7196130b486002918a873b9f06d603e`
- `dev/tests/engine/engine_cache_test.cpp`: `07258fd3984178d29883d39568eb5263e776e16b3511359611ffc51ce65d8bd0`
- `dev/tests/engine/engine_commands_test.cpp`: `8b9c3e7ab1c94f9ad4841bd5cb8c7f7320cfa8bb4e5aeebddf4ef6887cc45cc6`
- `dev/tests/engine/engine_disk_test.cpp`: `38a63dddd79353cb992306eedabf31bccc6bb20a5c06bffcabf6cb302de19381`
- `dev/tests/engine/engine_memory_rules_test.cpp`: `fe5d455350b718f47c4b7343af4d7f86529249c59cd4c4ad73c8f3cd64e00cda`
- `dev/tests/engine/engine_memory_test.cpp`: `d6aa1831f7fd92b2fc316489756fd38eb79c9ff8b5fdcd91e517597eefa3b03a`
- `dev/tests/engine/engine_writer_test.cpp`: `f62a34390bee2a485c802c38f74f2d4ba0f2433f8c91a452f5994d732fecedc1`
- `dev/tests/engine/kv_page_tier_host_test.cpp`: `52ac7cefe37c71ccd066c70272bb53f27f9c41e7f0dd08bb77b180fe4fcc479f`
- `runtime/engine/Cache.hpp`: `d613ce5779841909a907f0db30a017e0af12e0434d21350ff0aab20dc4d72667`
- `runtime/engine/Engine.cpp`: `a680417c89edf3f776073466876f8aa19cffae4974c6391739598e83525854a7`
- `runtime/engine/Engine.hpp`: `45670b7155e9754f822b9f7c7e4405b48221259113fe69cbf52737ce55c8a65a`
- `runtime/engine/KvTier.hpp`: `bed24ca9ae1284a4d67195fa2c13c3f6a0f62d60f6169e1e2201edf4a558b14d`

## Actual commands and execution evidence

### engine-cache

Applicability: Outside F01/F02 transitive source closure and F05 test translation unit.

Execution manifest: `specs/004-upstream-173-battery-parity/evidence/S2/source-manifest-after.json`.

- compile: exit 0; timestamp 2026-11-26T14:34:44.110121+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/logs/engine-cache-compile.log`; SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; skip reason: none.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/engine_cache_test.cpp -o build/engine-tests/engine-cache
```
- run: exit 0; timestamp 2026-11-26T14:34:44.776312+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/logs/engine-cache-run.log`; SHA-256 `ffe2f0b1030ce224b17ff22eb5bd017b8b9bebd3908ecad8b7978bfbf3a44239`; skip reason: none.

```sh
build/engine-tests/engine-cache
```

### cache-property

Applicability: Outside F01/F02 transitive source closure and F05 test translation unit.

Execution manifest: `specs/004-upstream-173-battery-parity/evidence/S2/source-manifest-after.json`.

- compile: exit 0; timestamp 2026-11-26T14:34:58.730917+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/logs/cache-property-compile.log`; SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; skip reason: none.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/cache_property_test.cpp -o build/engine-tests/cache-property
```
- run: exit 0; timestamp 2026-11-26T14:35:04.508100+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/logs/cache-property-run.log`; SHA-256 `1f150c0c732ba8d5d82e2d01d3a6cebb32ef84c353d86df4b97dd1d32d88b082`; skip reason: none.

```sh
build/engine-tests/cache-property
```

### kv-page-cache

Applicability: Outside F01/F02 transitive source closure and F05 test translation unit.

Execution manifest: `specs/004-upstream-173-battery-parity/evidence/S2/source-manifest-after.json`.

- compile: exit 0; timestamp 2026-11-26T14:35:09.155335+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/logs/kv-page-cache-compile.log`; SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; skip reason: none.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp dev/tests/engine/kv_page_cache_test.cpp -o build/engine-tests/kv-page-cache
```
- run: exit 0; timestamp 2026-11-26T14:35:09.648772+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/logs/kv-page-cache-run.log`; SHA-256 `74508cf11216923c31fa9806cffdae1ebb7431275b36afd3c091d99875ccee29`; skip reason: none.

```sh
build/engine-tests/kv-page-cache
```

### kv-page-tier-host

Applicability: Outside F01/F02 transitive source closure and F05 test translation unit.

Execution manifest: `specs/004-upstream-173-battery-parity/evidence/S2/source-manifest-after.json`.

- compile: exit 0; timestamp 2026-11-26T14:35:14.741541+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/logs/kv-page-tier-host-compile.log`; SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; skip reason: none.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/ops/KvSlotFormat.cpp runtime/model/SlotFile.cpp runtime/model/SsdReaders.cpp runtime/model/KvCopyRead.cpp dev/tests/engine/kv_page_tier_host_test.cpp -o build/engine-tests/kv-page-tier-host
```
- run: exit 0; timestamp 2026-11-26T14:35:16.119598+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/logs/kv-page-tier-host-run.log`; SHA-256 `2d43d4de9f5c285a0cf7a76729494f0d911a375ec38e70903900a7f0ac306b77`; skip reason: none.

```sh
build/engine-tests/kv-page-tier-host
```

### engine

Applicability: Fresh execution after F05.

Execution manifest: `specs/004-upstream-173-battery-parity/evidence/S2/F03-F05/source-manifest-after.json`.

- compile: exit 0; timestamp 2026-11-26T16:11:04.423218+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F03-F05/logs/engine-compile.log`; SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; skip reason: none.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/engine_requests_test.cpp dev/tests/engine/engine_checkpoints_test.cpp dev/tests/engine/engine_commands_test.cpp dev/tests/engine/engine_memory_test.cpp dev/tests/engine/engine_spill_test.cpp dev/tests/engine/engine_disk_test.cpp dev/tests/engine/engine_memory_rules_test.cpp dev/tests/engine/engine_release_property_test.cpp dev/tests/engine/TimingProfile.cpp dev/tests/engine/engine_test_main.cpp -o build/engine-tests/engine
```
- run: exit 0; timestamp 2026-11-26T16:11:07.881808+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F03-F05/logs/engine-run.log`; SHA-256 `e34e7c01e9a1fcc91a0f5c7823c4fd58a70977f3022469ae5c3a1bfb1d1d00b0`; skip reason: none.

```sh
build/engine-tests/engine
```

### memory-governor

Applicability: F05 changes only engine_commands_test.cpp.

Execution manifest: `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/source-manifest-after.json`.

- compile: exit 0; timestamp 2026-11-26T15:37:43.110152+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/logs/memory-governor-compile.log`; SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; skip reason: none.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/ResourceDomainLease.cpp dev/tests/engine/memory_governor_test.cpp -o build/engine-tests/memory-governor
```
- run: exit 0; timestamp 2026-11-26T15:37:43.421173+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/logs/memory-governor-run.log`; SHA-256 `606971f8e3e7f5fdd6b98db6b168c31f1a146c20d98d2e239b8a52ae5d760c07`; skip reason: none.

```sh
build/engine-tests/memory-governor
```

### memory-ledger

Applicability: F05 changes only engine_commands_test.cpp.

Execution manifest: `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/source-manifest-after.json`.

- compile: exit 0; timestamp 2026-11-26T15:37:49.022225+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/logs/memory-ledger-compile.log`; SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; skip reason: none.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/ResourceDomainLease.cpp dev/tests/engine/memory_ledger_test.cpp -o build/engine-tests/memory-ledger
```
- run: exit 0; timestamp 2026-11-26T15:37:49.390504+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/logs/memory-ledger-run.log`; SHA-256 `b744ab3d8abdf765cb7ec8b27e55731a814f8d7d5cf53c61f3cc0162bc3d5c75`; skip reason: none.

```sh
build/engine-tests/memory-ledger
```

### weight-residency

Applicability: F05 changes only engine_commands_test.cpp.

Execution manifest: `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/source-manifest-after.json`.

- compile: exit 0; timestamp 2026-11-26T15:37:50.856752+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/logs/weight-residency-compile.log`; SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; skip reason: none.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/WeightResidency.cpp dev/tests/engine/weight_residency_test.cpp -o build/engine-tests/weight-residency
```
- run: exit 0; timestamp 2026-11-26T15:37:51.154524+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/logs/weight-residency-run.log`; SHA-256 `1a9dfc57a0148b42f2c7e4440c1c9f0915d5d8e113480bd692503e9080796de0`; skip reason: none.

```sh
build/engine-tests/weight-residency
```

### writer-authority

Applicability: Outside F01/F02 transitive source closure and F05 test translation unit.

Execution manifest: `specs/004-upstream-173-battery-parity/evidence/S2/source-manifest-after.json`.

- compile: exit 0; timestamp 2026-11-26T14:36:53.359978+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/logs/writer-authority-compile.log`; SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; skip reason: none.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/ResourceDomainLease.cpp dev/tests/engine/writer_authority_test.cpp -framework Foundation -framework Metal -framework IOKit -framework IOSurface -o build/engine-tests/writer-authority
```
- run: exit 0; timestamp 2026-11-26T14:36:53.697954+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/logs/writer-authority-run.log`; SHA-256 `cbec42e7dcb9dabe95ee0006ead8a8b660d7763d864413c751c97c4b15a0e65c`; skip reason: none.

```sh
build/engine-tests/writer-authority
```

### domain-governor-scope

Applicability: F05 changes only engine_commands_test.cpp.

Execution manifest: `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/source-manifest-after.json`.

- compile: exit 0; timestamp 2026-11-26T15:37:55.394511+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/logs/domain-governor-scope-compile.log`; SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; skip reason: none.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/ResourceDomainLease.cpp dev/tests/engine/resource_domain_governor_scope_test.cpp -framework Foundation -framework Metal -framework IOKit -framework IOSurface -o build/engine-tests/domain-governor-scope
```
- run: exit 0; timestamp 2026-11-26T15:37:55.720136+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/logs/domain-governor-scope-run.log`; SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; skip reason: none.

```sh
build/engine-tests/domain-governor-scope
```

### memory-snapshot-publication

Applicability: F05 changes only engine_commands_test.cpp.

Execution manifest: `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/source-manifest-after.json`.

- compile: exit 0; timestamp 2026-11-26T15:38:00.015547+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/logs/memory-snapshot-publication-compile.log`; SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; skip reason: none.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/ResourceDomainLease.cpp dev/tests/engine/memory_snapshot_publication_test.cpp -framework Foundation -framework Metal -framework IOKit -framework IOSurface -o build/engine-tests/memory-snapshot-publication
```
- run: exit 0; timestamp 2026-11-26T15:38:00.330285+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/logs/memory-snapshot-publication-run.log`; SHA-256 `6f34760510d58486e00a61cf3105366ba513c73fdcbd7a2d22c2ceffce45bca4`; skip reason: none.

```sh
build/engine-tests/memory-snapshot-publication
```

### engine-writer

Applicability: F05 changes only engine_commands_test.cpp.

Execution manifest: `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/source-manifest-after.json`.

- compile: exit 0; timestamp 2026-11-26T15:37:37.864757+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/logs/engine-writer-compile.log`; SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; skip reason: none.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/TimingProfile.cpp dev/tests/engine/engine_writer_test.cpp -framework Foundation -framework Metal -framework IOKit -framework IOSurface -o build/engine-tests/engine-writer
```
- run: exit 0; timestamp 2026-11-26T15:37:38.299811+00:00; log `specs/004-upstream-173-battery-parity/evidence/S2/F01-F02/logs/engine-writer-run.log`; SHA-256 `f91bc93f86e6475d761d1a5c901d4a0d1f88507e60acd587f2becc67d4b12406`; skip reason: none.

```sh
build/engine-tests/engine-writer
```

## Assertions and observations

The original execution observations remain in
`F03-F05/historical-targeted-execution.md`.

F01/F02 correction observations are recorded in
`F01-F02/findings-correction.md` and its actual gate logs.

F05 adds a registered two-request replay witness in ascending and
descending response order, with a third cancelled-first variant.
The observed full engine result is 506 passed, zero failed.

Exact assertion mapping:
`F03-F05/assertion-reconciliation.md`.

The separate slice review reported another full twelve-gate run.
That reported execution is not substituted for the archived actual
execution records above.

No native lifecycle, Metal/ANE, public-serving or physical acceptance
is claimed by this host-only record.

## Final disposition

S2 accepted. All five findings CLOSED through the actual independent ACCEPT in `slice-close-hold.md`. Historical dispositions and execution identities are retained above.

Operator procedural disposition: `operator-review-disposition.md`.

Recorded: 2026-11-26T16:23:00.418456+00:00
