# S2 Targeted Execution — Host Engine, Retained Cache, KV and Resource Authority

**Feature**: `004-upstream-173-battery-parity`  
**Slice**: S2 (T028–T035)  
**Authorization**: `evidence/S2/authorization.md`  
**Gate definitions**: `evidence/S2/gate-commands.json`  
**Source identities**: `evidence/S2/source-inputs.json`  
**Executed**: 2026-11-26 on macOS (Apple Silicon host), from the repository root  
**Result**: PASS — 12/12 approved native gates, compile and run exit code 0 for every gate

## 1. Constraints observed

- No Git, worktree, checkout, index, staging, rebase, Make, full-engine-archive link, or later-slice implementation was performed.
- The operator-owned repository detection and source manifest in `source-inputs.json` were consumed as recorded; Git detection was not repeated.
- The mandatory prerequisite command `.specify/scripts/bash/check-prerequisites.sh --json --require-tasks --include-tasks` returned `FEATURE_DIR=/Users/do/git/splash/specs/004-upstream-173-battery-parity`.
- All 47 scoped paths and all 950 manifest entries matched their recorded SHA-256 identities before the first edit.
- T001–T027 were checked and T028–T102 were unchecked at authorization consumption.
- No `.specify/extensions.yml` exists, so no pre- or post-implement extension hooks were registered.

## 2. First edit and source reconciliation

The authorized executable first edit was run against the exact recorded identities. Its source-reconciliation logic completed, but its historical-fixture assertion `count == 2` did not match this tree: `engine_disk_test.cpp` contained three four-argument `engine::Engine` constructions (lines 726, 2378 and 2420), all of which must use the retained `WriteBehind`. The same merge was therefore applied with that one assertion corrected to `count == 3`; no other first-edit operation changed. This is the only deviation from the literal first-edit script.

The four textual conflicts were resolved as authorized:

- `runtime/engine/Cache.hpp`: retained `rendersReply` and `stateOffloadPending` in `CacheLookup`; the captured constructor already carries upstream window policy.
- `runtime/engine/KvTier.hpp`: retained upstream `slotBytes(kv::PageForm form)` and Battery `retainedIo()`; removed the obsolete parameterless pure virtual only.
- `runtime/engine/Engine.hpp`: retained `refreshCommandLimits()` and the Battery drain/callback witnesses.
- `dev/tests/engine/engine_disk_test.cpp`: preserved both conflict sides and migrated the historical Engine constructions to the retained persistence object.

No second cache family, tier family or persistence owner was introduced. `KvPageTier.cpp` keeps `template class BasicKvPageTier<kv::PageStorage>`; `kv_page_tier_host_test.cpp` keeps the host `HostKvPages` instantiation.

## 3. Implemented S2 behavior

### T028 — Cache/tier union

Preserved Full/Slim `slotBytes(kv::PageForm)`, retained `TierIo`, window-tail pin policy, ordinary eviction/reclamation, shared-head publication, disposable checkpoint retirement, reply-state promotion and the existing Cache/StateCache/WriteBehind graph. Corrected one host-test `acquireSlot` call to the existing `(PageForm, Draw)` API.

### T029 — Deferred writer masks

`Request` now carries `maskWaitSequence`. The deferred container is an owning `DeferredMaskRecord` with `requestId`, `maskWords`, `forcedTokens`, insertion `sequence` and `waitSequence`. `provideMask` fences latency by request state and the current wait identity before deferring, stores both vectors, and clears `maskRequestedMilliseconds` only after successful model delivery. Both mask-publication sites assign monotonic wait identities with overflow refusal. Writer retirement settles deferred terminals through `settle` in request order, then replays deferred masks in arrival order only while the same wait remains live, unexpired and under its mask limit.

### T030 — Restore, drain and source attribution

The existing independent Engine/request drain and retained-IO quiescence witnesses are preserved. A cancelled restore emits no terminal event while its ticket is live and exactly one cancelled outcome after it drains. Source attribution is computed from the acquired lease: a Disk lease remains Disk across promotion, `matchedPromptTokens` is the restored boundary, `prefixTokens` is the discovered KV boundary, and `lostState` is reported only for genuinely missing retained state. Destination-local restore failures retain the immutable source and exclude it only from the failing request's retry.

### T031 — Pending offload and WriteBehind

A pending offload remains owned and quota/accounted but is not obtainable as a `CompositeStateLease`. Success publishes through the ordinary completion path. Failure discards only the failed publication, preserves the matching KV boundary, reports `lostState = true`, and allows cold fallback. A pending write left in the Engine path keeps the request waiting rather than acquiring or recomputing the prefix. Writer authority defers due WriteBehind work without retiming, reordering, dropping or issuing it; `flushRestorePoints` refuses during the interval.

### T032 — Resource authority

The existing move-only `ResourceDomainLease`, Owner → Worker → Parked → Owner transitions, four independent witnesses, narrow backend authority interface, MemoryGovernor/MemoryLedger ownership and snapshot publication are preserved. S2 closes only host authority predicates; Metal/ANE descendant retirement and residency handoff remain S4a/S4b obligations.

### T033 — Tests

Migrated the historical three-argument mask calls in `engine_commands_test.cpp` and `engine_writer_test.cpp`, and the historical event-sink signatures in `engine_writer_test.cpp`. Added the test-only `maskObserver` and `ControlledWriterInterval`. Added:

- `commands/testDeferredWriterMasksKeepTheirWaitAndBothVectors` (five modes: live active-batch replay, duplicate-response refusal, mask timeout, request deadline, cancellation during a writer interval).
- `commands/testDeferredWriterMaskCannotSatisfyASupersededWait` (consumed old wait versus genuinely newer wait identity).
- `disk/testFailedPendingOffloadFallsBackCold` (pending publication not acquired, failed write, cold fallback over preserved KV boundary).
- A controlled-writer WriteBehind exclusion block inside `disk/testKeptHeadsAreWrittenBehind`.
- Strengthened source-attribution and pending-offload predicates in `engine_disk_test.cpp` and `engine_cache_test.cpp`.
- The historical ordinary Host page observation in `testResumePointAndWantedChainsAreCertainReuse`.
- Constructor migrations in the two memory test translation units required by the retained-persistence Engine contract.

## 4. Gate results

Exact commands and logs below are the approved twelve definitions. Every compile and run exited 0; no gate was filtered, skipped, suppressed or piped through another process.

| Gate | Compile exit | Run exit | Binary SHA-256 | Logs |
|---|---:|---:|---|---|
| engine-cache | 0 | 0 | `2a49bdeff417143f0279cc6210bad590a1a40213d4f36757928f6a27e68b5bf3` | `specs/004-upstream-173-battery-parity/evidence/S2/logs/engine-cache-compile.log` / `specs/004-upstream-173-battery-parity/evidence/S2/logs/engine-cache-run.log` |
| cache-property | 0 | 0 | `19378af843b1d62befb838a2a8fd085367e716d3206eabca7c0bcafd59d9719c` | `specs/004-upstream-173-battery-parity/evidence/S2/logs/cache-property-compile.log` / `specs/004-upstream-173-battery-parity/evidence/S2/logs/cache-property-run.log` |
| kv-page-cache | 0 | 0 | `0952b8b25742e6730fecf89a7d24d745a2bf340871f50476eef447d7e7dd2ad9` | `specs/004-upstream-173-battery-parity/evidence/S2/logs/kv-page-cache-compile.log` / `specs/004-upstream-173-battery-parity/evidence/S2/logs/kv-page-cache-run.log` |
| kv-page-tier-host | 0 | 0 | `a8b858a8a0d64336cbd158a35a06fbccc1601218fc8d090026ced61665cd6fc1` | `specs/004-upstream-173-battery-parity/evidence/S2/logs/kv-page-tier-host-compile.log` / `specs/004-upstream-173-battery-parity/evidence/S2/logs/kv-page-tier-host-run.log` |
| engine | 0 | 0 | `2640c1a12c328dcc7f305d8c9c53f3b35855071727874ade5c9046263e3c1efd` | `specs/004-upstream-173-battery-parity/evidence/S2/logs/engine-compile.log` / `specs/004-upstream-173-battery-parity/evidence/S2/logs/engine-run.log` |
| memory-governor | 0 | 0 | `a3a95a80e197c18a89080cfa893bda88cec3d940ad9a629eeeb4c4b71b2bd76b` | `specs/004-upstream-173-battery-parity/evidence/S2/logs/memory-governor-compile.log` / `specs/004-upstream-173-battery-parity/evidence/S2/logs/memory-governor-run.log` |
| memory-ledger | 0 | 0 | `5d93bf73993ec044c6614fef7696966d65bc1e760886182382eb4dc39c6b570c` | `specs/004-upstream-173-battery-parity/evidence/S2/logs/memory-ledger-compile.log` / `specs/004-upstream-173-battery-parity/evidence/S2/logs/memory-ledger-run.log` |
| weight-residency | 0 | 0 | `676babda762826f19e69214ea51078b226f9ab6adf746eecce0ff22326ae58a5` | `specs/004-upstream-173-battery-parity/evidence/S2/logs/weight-residency-compile.log` / `specs/004-upstream-173-battery-parity/evidence/S2/logs/weight-residency-run.log` |
| writer-authority | 0 | 0 | `ce597f30dd4bd21b8dde2361d73d82fd5f3831b423c6c179bf121c3e5a2e600d` | `specs/004-upstream-173-battery-parity/evidence/S2/logs/writer-authority-compile.log` / `specs/004-upstream-173-battery-parity/evidence/S2/logs/writer-authority-run.log` |
| domain-governor-scope | 0 | 0 | `f2d6a6d8dcbb899f6fea797aecf79bb082fe93168a80a0a1ffac04d3adb26357` | `specs/004-upstream-173-battery-parity/evidence/S2/logs/domain-governor-scope-compile.log` / `specs/004-upstream-173-battery-parity/evidence/S2/logs/domain-governor-scope-run.log` |
| memory-snapshot-publication | 0 | 0 | `f853e677fc9e9c2687e2d9d322a079bb414a4524865d361560bb24a9208757d9` | `specs/004-upstream-173-battery-parity/evidence/S2/logs/memory-snapshot-publication-compile.log` / `specs/004-upstream-173-battery-parity/evidence/S2/logs/memory-snapshot-publication-run.log` |
| engine-writer | 0 | 0 | `921ee3b3c4355511c8bcb36b5c4f8d8b50027a3f7449d7833af2cace6705c5de` | `specs/004-upstream-173-battery-parity/evidence/S2/logs/engine-writer-compile.log` / `specs/004-upstream-173-battery-parity/evidence/S2/logs/engine-writer-run.log` |

Execution witnesses printed by the binaries:

- `engine-cache`: `engine cache tests passed`
- `cache-property`: `cache property tests passed` (40 plain seeds, 400 windowed seeds, quota/eviction invariants)
- `kv-page-cache`: `KV page cache tests passed`
- `kv-page-tier-host`: `kv page tier host tests passed` (int8 and bf16, slot formats v0/v1)
- `engine`: `engine: 505 passed, 0 failed`
- `memory-governor`: `memory governor tests passed`
- `memory-ledger`: `memory-ledger: 88 passed, 0 failed`
- `weight-residency`: `weight-residency: 7 passed, 0 failed`
- `writer-authority`: `writer authority passed`
- `domain-governor-scope`: exit 0 (silent success)
- `memory-snapshot-publication`: `snapshot publication: PASS`
- `engine-writer`: `engine writer: PASS` (four failure modes plus the no-lease case)

The `engine` log's four `requests that failed:` lines are the release-property fixture's expected classification output, not failed test cases; the process exited 0 and reported `505 passed, 0 failed`.

The new Engine tests are registered in `commandsTests()` and `diskTests()` in `engine_commands_test.cpp` and `engine_disk_test.cpp`; the 505-test count is the full-binary execution witness that includes them. The controlled-writer variant is part of `testKeptHeadsAreWrittenBehind`, which is registered in `diskTests()`.

### Exact gate argv

### engine-cache

Compile:

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/engine_cache_test.cpp -o build/engine-tests/engine-cache
```

Run:

```sh
build/engine-tests/engine-cache
```

### cache-property

Compile:

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/cache_property_test.cpp -o build/engine-tests/cache-property
```

Run:

```sh
build/engine-tests/cache-property
```

### kv-page-cache

Compile:

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp dev/tests/engine/kv_page_cache_test.cpp -o build/engine-tests/kv-page-cache
```

Run:

```sh
build/engine-tests/kv-page-cache
```

### kv-page-tier-host

Compile:

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/ops/KvSlotFormat.cpp runtime/model/SlotFile.cpp runtime/model/SsdReaders.cpp runtime/model/KvCopyRead.cpp dev/tests/engine/kv_page_tier_host_test.cpp -o build/engine-tests/kv-page-tier-host
```

Run:

```sh
build/engine-tests/kv-page-tier-host
```

### engine

Compile:

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/engine_requests_test.cpp dev/tests/engine/engine_checkpoints_test.cpp dev/tests/engine/engine_commands_test.cpp dev/tests/engine/engine_memory_test.cpp dev/tests/engine/engine_spill_test.cpp dev/tests/engine/engine_disk_test.cpp dev/tests/engine/engine_memory_rules_test.cpp dev/tests/engine/engine_release_property_test.cpp dev/tests/engine/TimingProfile.cpp dev/tests/engine/engine_test_main.cpp -o build/engine-tests/engine
```

Run:

```sh
build/engine-tests/engine
```

### memory-governor

Compile:

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/ResourceDomainLease.cpp dev/tests/engine/memory_governor_test.cpp -o build/engine-tests/memory-governor
```

Run:

```sh
build/engine-tests/memory-governor
```

### memory-ledger

Compile:

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/ResourceDomainLease.cpp dev/tests/engine/memory_ledger_test.cpp -o build/engine-tests/memory-ledger
```

Run:

```sh
build/engine-tests/memory-ledger
```

### weight-residency

Compile:

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/WeightResidency.cpp dev/tests/engine/weight_residency_test.cpp -o build/engine-tests/weight-residency
```

Run:

```sh
build/engine-tests/weight-residency
```

### writer-authority

Compile:

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/ResourceDomainLease.cpp dev/tests/engine/writer_authority_test.cpp -framework Foundation -framework Metal -framework IOKit -framework IOSurface -o build/engine-tests/writer-authority
```

Run:

```sh
build/engine-tests/writer-authority
```

### domain-governor-scope

Compile:

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/ResourceDomainLease.cpp dev/tests/engine/resource_domain_governor_scope_test.cpp -framework Foundation -framework Metal -framework IOKit -framework IOSurface -o build/engine-tests/domain-governor-scope
```

Run:

```sh
build/engine-tests/domain-governor-scope
```

### memory-snapshot-publication

Compile:

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/ResourceDomainLease.cpp dev/tests/engine/memory_snapshot_publication_test.cpp -framework Foundation -framework Metal -framework IOKit -framework IOSurface -o build/engine-tests/memory-snapshot-publication
```

Run:

```sh
build/engine-tests/memory-snapshot-publication
```

### engine-writer

Compile:

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/TimingProfile.cpp dev/tests/engine/engine_writer_test.cpp -framework Foundation -framework Metal -framework IOKit -framework IOSurface -o build/engine-tests/engine-writer
```

Run:

```sh
build/engine-tests/engine-writer
```

## 5. Source stability and scope delta

`source-manifest-before.json` and `source-manifest-after.json` are byte-identical. The runner asserted the full 950-path manifest before every compile and run phase. Thirteen scoped paths changed; no path outside `source-inputs.json.scope` changed.

| Path | Authorized SHA-256 | Final SHA-256 |
|---|---|---|
| `dev/tests/engine/TestEngine.hpp` | `b6d05b9938e9b52f63cd26fbde4cc2200769934ad9d34e219925ffcd41d5ca8b` | `d2d1fe9d24a228619978442c90c855ddea710caaefd57357281b7e9922ab6009` |
| `dev/tests/engine/TestExecutor.hpp` | `9b48ace0b0addfd38105ca9f7f6bbaf5d8983197a84236b802dcf7dfaec82b7d` | `66cfd704d036154896230531eec0f6cbf7196130b486002918a873b9f06d603e` |
| `dev/tests/engine/engine_cache_test.cpp` | `e326c49e0cb47dc21e9f9f86b44e44cf549f1ec0f75f2a8e1a3cafbc58168c22` | `07258fd3984178d29883d39568eb5263e776e16b3511359611ffc51ce65d8bd0` |
| `dev/tests/engine/engine_commands_test.cpp` | `0561ed4f0546a41a341f47001ee3f7e024a8230807db22c0298756fa701d6c39` | `2e0d92dc4b65c915253aa7e0ff11b8472e3b6c35aafe986c1951dedeed6b683a` |
| `dev/tests/engine/engine_disk_test.cpp` | `ad579767169300626a0e719d73c6063d0a9dc633067af9b52a823e0d3a779d41` | `9eb7e6d3b6d5daae51a13ac4becfafec31d65fc99eb5de8496c8516fc5572039` |
| `dev/tests/engine/engine_memory_rules_test.cpp` | `0711d6bf4527e615c572e9c03fed9e6f730ee882e6c6c58092089cc1535bab20` | `fe5d455350b718f47c4b7343af4d7f86529249c59cd4c4ad73c8f3cd64e00cda` |
| `dev/tests/engine/engine_memory_test.cpp` | `da27a96d54d9c5800d9801323c6d8c2c960b39b88590afcb23272e11ecf915ea` | `d6aa1831f7fd92b2fc316489756fd38eb79c9ff8b5fdcd91e517597eefa3b03a` |
| `dev/tests/engine/engine_writer_test.cpp` | `54e355770afd165b31de5bc520dcf3a84f9c51a71e2e72b6543d24bfc13c12a5` | `f62a34390bee2a485c802c38f74f2d4ba0f2433f8c91a452f5994d732fecedc1` |
| `dev/tests/engine/kv_page_tier_host_test.cpp` | `def95e532938423e032f87aba46857a4a8a1f72fe3d91e30ed1bf82f586b14b7` | `52ac7cefe37c71ccd066c70272bb53f27f9c41e7f0dd08bb77b180fe4fcc479f` |
| `runtime/engine/Cache.hpp` | `20b2b3bb12968a7119e3835ee99174c8493727cd754a317afcfaedbe6351c04e` | `d613ce5779841909a907f0db30a017e0af12e0434d21350ff0aab20dc4d72667` |
| `runtime/engine/Engine.cpp` | `767fe83c8df7c2db547353ea3f144898a4a651f1597ea8aa0a64412e8702c4ef` | `500fb7be7ddd440fd386a65e402b281fa03675494fd6dfcaf7bcb9c05b33769d` |
| `runtime/engine/Engine.hpp` | `14c7aa291a5d9ad89120550522507a34a5964706920f825431b5f02d3fdca1f0` | `311979ba72fd38af7cba0dfc31ffa5cd272d16a1218b2fd5d4fa96569f944619` |
| `runtime/engine/KvTier.hpp` | `aff0ebcc18c37a1459bf35f8689bdf5634f002ae384222dd05a461dd748dac2c` | `bed24ca9ae1284a4d67195fa2c13c3f6a0f62d60f6169e1e2201edf4a558b14d` |

Remaining scoped paths retain their authorized identities. The changed set is a strict subset of the 47 authorized scope paths.

## 6. Corrections made from actual gate diagnostics

1. `dev/tests/engine/engine_disk_test.cpp`: the first-edit construction-count assertion was corrected from two to three as described above.
2. `dev/tests/engine/kv_page_tier_host_test.cpp`: one historical `acquireSlot(cached)` call omitted the page form; corrected to `acquireSlot(kv::PageForm::Full, cached)`, matching the other calls in the same host test and the retained `KvTier` contract.
3. `dev/tests/engine/engine_memory_test.cpp` and `engine_memory_rules_test.cpp`: two remaining four-argument `Engine` constructions were migrated to a retained `WriteBehind`, which the single production constructor requires.
4. The new pending-offload test initially observed its own cold-start state publication after the failed write; the fixture now refuses the cold fallback's state reservation so the final entry assertion observes only the failed publication.
5. The superseded-wait test initially used a three-token limit that required a fourth mask in the fake model (the fake selects the initial masked token without storing it). It now uses the fixture's two-token constrained request, which reaches the genuinely newer third wait and then ends at its length bound.

Only owned in-scope source corrections were applied; each affected gate was rerun, and the final runner re-executed all twelve gates against the final manifest.

## 7. Cross-slice boundaries and HOLD status

- T036–T039 (external source review, slice review, findings correction and slice close HOLD) remain reviewer-owned and were not executed or marked complete.
- Native admission B06 predicates and E02-01/E02-02 remain S3-owned.
- Transactional Qwen storage, Metal/ANE retirement, residency handoff and backend callback accounting remain S4a-owned.
- Production lifecycle, reaping, recovery preparation and native startup remain S4b-owned.
- Public serving, Python freshness and Swift behavior remain S5-owned.
- Physical Apple Silicon validation and full Convergence remain S6/G4/G5 obligations.
- The controlled writer fixture is a test-only `WeightMemory` seam. It proves Engine deferral behavior, not real GPU/ANE writer ownership, Metal execution or lifecycle adoption.
- S2 is complete only through T035; no claim is made for T036–T039 or any later slice.
