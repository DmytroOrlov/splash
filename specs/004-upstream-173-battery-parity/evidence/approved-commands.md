# Exact command approval register

No implementation command is approved by this planning record. Each owning slice authorization must fill its exact Git-free invocation and complete dependencies before execution; Git-dependent commands remain operator-only. S1 source closure: Protocol.cpp, ProtocolPeer.cpp, protocol_test.cpp; original C++ flags and independent Python codec suite. Future entries remain not approved. This is the initialized matrix, not a gate execution.

## S1 — Approved Git-free agent commands

See S1/authorization.md for exact invocations. All other execution slices remain unapproved. No execution result is claimed.

## S2 — Approved exact Git-free gates

Full argv: `S2/gate-commands.json`.

### engine-cache

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/engine_cache_test.cpp -o build/engine-tests/engine-cache
build/engine-tests/engine-cache
```

### cache-property

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/cache_property_test.cpp -o build/engine-tests/cache-property
build/engine-tests/cache-property
```

### kv-page-cache

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp dev/tests/engine/kv_page_cache_test.cpp -o build/engine-tests/kv-page-cache
build/engine-tests/kv-page-cache
```

### kv-page-tier-host

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/ops/KvSlotFormat.cpp runtime/model/SlotFile.cpp runtime/model/SsdReaders.cpp runtime/model/KvCopyRead.cpp dev/tests/engine/kv_page_tier_host_test.cpp -o build/engine-tests/kv-page-tier-host
build/engine-tests/kv-page-tier-host
```

### engine

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/engine_requests_test.cpp dev/tests/engine/engine_checkpoints_test.cpp dev/tests/engine/engine_commands_test.cpp dev/tests/engine/engine_memory_test.cpp dev/tests/engine/engine_spill_test.cpp dev/tests/engine/engine_disk_test.cpp dev/tests/engine/engine_memory_rules_test.cpp dev/tests/engine/engine_release_property_test.cpp dev/tests/engine/TimingProfile.cpp dev/tests/engine/engine_test_main.cpp -o build/engine-tests/engine
build/engine-tests/engine
```

### memory-governor

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/ResourceDomainLease.cpp dev/tests/engine/memory_governor_test.cpp -o build/engine-tests/memory-governor
build/engine-tests/memory-governor
```

### memory-ledger

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/ResourceDomainLease.cpp dev/tests/engine/memory_ledger_test.cpp -o build/engine-tests/memory-ledger
build/engine-tests/memory-ledger
```

### weight-residency

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/WeightResidency.cpp dev/tests/engine/weight_residency_test.cpp -o build/engine-tests/weight-residency
build/engine-tests/weight-residency
```

### writer-authority

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/ResourceDomainLease.cpp dev/tests/engine/writer_authority_test.cpp -framework Foundation -framework Metal -framework IOKit -framework IOSurface -o build/engine-tests/writer-authority
build/engine-tests/writer-authority
```

### domain-governor-scope

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/ResourceDomainLease.cpp dev/tests/engine/resource_domain_governor_scope_test.cpp -framework Foundation -framework Metal -framework IOKit -framework IOSurface -o build/engine-tests/domain-governor-scope
build/engine-tests/domain-governor-scope
```

### memory-snapshot-publication

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/ResourceDomainLease.cpp dev/tests/engine/memory_snapshot_publication_test.cpp -framework Foundation -framework Metal -framework IOKit -framework IOSurface -o build/engine-tests/memory-snapshot-publication
build/engine-tests/memory-snapshot-publication
```

### engine-writer

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/TimingProfile.cpp dev/tests/engine/engine_writer_test.cpp -framework Foundation -framework Metal -framework IOKit -framework IOSurface -o build/engine-tests/engine-writer
build/engine-tests/engine-writer
```


## S3 — Approved exact Git-free gates

### native-engine-loop

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/Protocol.cpp runtime/engine/NativeRuntime.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/MemoryControl.cpp runtime/model/SlotFile.cpp dev/tests/engine/ProtocolPeer.cpp dev/tests/engine/native_loop_wire_test.cpp dev/tests/engine/native_loop_battery_test.cpp dev/tests/engine/native_loop_weights_test.cpp dev/tests/engine/native_loop_memory_test.cpp dev/tests/engine/native_loop_test_main.cpp -o build/engine-tests/native-engine-loop
build/engine-tests/native-engine-loop
```

### native-fd-transport

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/PowerSource.mm runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/Protocol.cpp runtime/engine/NativeRuntime.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/FdTransport.cpp dev/tests/engine/metal_stand_in.cpp dev/tests/engine/ProtocolPeer.cpp dev/tests/engine/native_fd_transport_test.cpp -framework CoreFoundation -framework IOKit -o build/engine-tests/native-fd-transport
build/engine-tests/native-fd-transport
```

### native-lifecycle-focused

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/Protocol.cpp runtime/engine/NativeRuntime.cpp runtime/engine/PowerSource.mm runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryAudit.cpp runtime/engine/Status.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/ProtocolPeer.cpp dev/tests/engine/native_lifecycle_ledger_test.cpp -framework Foundation -framework IOKit -o build/engine-tests/native-lifecycle-focused
build/engine-tests/native-lifecycle-focused
```

### runtime-status

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryAudit.cpp runtime/engine/Status.cpp dev/tests/engine/runtime_status_test.cpp -o build/engine-tests/runtime-status
build/engine-tests/runtime-status dev/tests/engine/status_golden.json dev/tests/engine/status_variants_golden.jsonl
```

### runtime-metrics

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp dev/tests/engine/runtime_metrics_test.cpp -o build/engine-tests/runtime-metrics
build/engine-tests/runtime-metrics
```

### fake-memory

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/Protocol.cpp runtime/engine/NativeRuntime.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/MemoryControl.cpp dev/tests/engine/ProtocolPeer.cpp dev/tests/engine/fake_memory_test.cpp -o build/engine-tests/fake-memory
build/engine-tests/fake-memory
```

### engine-sim

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/Protocol.cpp runtime/engine/NativeRuntime.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/MemoryControl.cpp dev/tests/engine/ProtocolPeer.cpp dev/tests/engine/TimingProfile.cpp dev/tests/engine/engine_sim_test.cpp -o build/engine-tests/engine-sim
build/engine-tests/engine-sim
```

### persistent-cache

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/Protocol.cpp runtime/engine/NativeRuntime.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/persistent_cache_test.cpp -o build/engine-tests/persistent-cache
build/engine-tests/persistent-cache
```


## S4a — Approved exact Git-free commands

See S4a/gate-commands.json and S4a/authorization.md.
Only the recorded ordinary archive, link and run commands are authorized for the agent.
