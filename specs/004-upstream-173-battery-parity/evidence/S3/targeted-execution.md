# S3 — Targeted execution

8 of 8 gates have a passing compile and run.
Independent source-level and slice reviews are pending.

The Implement prerequisite returned the authorized feature directory and tasks. The requirements checklist was 55/55, the 20 scoped hashes and 950 source hashes matched, and T001–T040 were checked with T041–T102 unchecked. No Implement extension file was present at either check. The prerequisite used the explicit feature directory with persistence disabled and the operator-provided repository identity. The initial discovery command ran read-only git status before the attachment boundary was read. No Git commands followed.

## Source identity and restricted Bootstrap delta

| Source | Authorized SHA-256 | Final SHA-256 |
|---|---|---|
| `dev/tests/engine/native_fd_transport_test.cpp` | `4bd4c9a07ce2d5f1f2df69b7ccda1159cc415e4ac21d169e43d8ea73451584c2` | `1fb6d4eff7c7ff94b82f42ac4a86fb2bc122b36e14cbcbc51fb7042eece2bc47` |
| `dev/tests/engine/native_loop_battery_test.cpp` | `4e00f12de62e809d47fe8a2f82dc604397dddf3e50cf0c0afa67a5af0ae46199` | `7abdbddc8f00b4b654f99d118cf5233cf84f27a1aa4a61a533311028d952b4b3` |
| `dev/tests/engine/native_loop_wire_test.cpp` | `293d70f660a68ae876bd4e3f78b5a6865e8fae80a9fd39ad1fc89eea43f8f219` | `a28c9dcea0b94544ed29125ef9e4fd68595726e07bd6ab504d7e569211d71319` |
| `dev/tests/engine/persistent_cache_test.cpp` | `a429fb1c9d0ea70da283c7b0cb7f031427362652180d2de5dd13307ef3abff41` | `74aff39b06e18d7af3c4d3f581c500c4978406c195395aa06442b0d0e7ede342` |
| `dev/tests/engine/runtime_status_test.cpp` | `41706895e55c588dbc127f8c0877d28db65361b04d4b92a9cf64f2446b49d82b` | `470892d41a751afe9310906b9fe90d58449b9f8a058b8faafa8d9d082eeb3cfa` |
| `runtime/engine/Bootstrap.mm` | `93ccc163ba07d23d508d35dcf4ff4c0d0870f5f9c59a95305e9fd01447617450` | `b747802de3f0f0d074f4f3fcda400d432f53d4c400bedd0f66b9a3860c1fab89` |
| `runtime/engine/NativeRuntime.cpp` | `89ec9201350f5a9a4403ef35a5389d1a8f60200706c02059ae7dfb9741d84128` | `294bd410f38b914a7bf54459e703eac892e30839951090380b35a05067394c9a` |
| `runtime/engine/NativeRuntime.hpp` | `27db5d8c0879a1713ba851143374a0ed003de58fd13434dd8308108b77b94426` | `f09aba07cd81f6151c82105455fb579854ce6809ac37023004c622bfc743b1ca` |
| `runtime/engine/RuntimeResources.hpp` | `c2f455bb559e1ebea0cd84bc830b31648a05f74aed436bf4ae035a037acca19a` | `7d434e60e2c44512224f693a16b6075d3db6e831982dea03b28e48ffc0df40cc` |
| `runtime/engine/Status.cpp` | `c4da0c519284fa03109f290561e54781b6151dfaeaaad4b78e2fd2a3fb0629e0` | `8b4667bd76b6524d026c6900845f0618dd0fa6ad50721e0df0b8f8e1e66319c2` |

Reversing the exact following change reproduces the authorized Bootstrap SHA-256.

```diff
-    protocolLimitsFor(config.resources.model.capabilities, ceiling)));
+    protocolLimitsFor(config.resources.model.capabilities, ceiling),
+    config.resources.lanes));
```

The first sequence records SHA-256 of the same 950 source paths in [before](source-manifest-before.json) and [after](source-manifest-after.json) manifests for the eight approved gates. Each compile and run was fenced by the same manifest. The runner inputs are [source-inputs.json](source-inputs.json) and [gate-commands.json](gate-commands.json).

The follow-up changed only native_loop_wire_test.cpp. It retained the original open-admission mask exchange and additionally exercised both valid replies after gate closure. That translation unit appears only in the native-engine-loop recipe and is not included by another translation unit. The seven unaffected gates keep their original execution identity. The follow-up also records matching [before](source-manifest-followup-before.json) and [after](source-manifest-followup-after.json) manifests. See the [final applicability ledger](final-gate-applicability.json).

## Gates and registration evidence

### native-engine-loop

- Compile. Exit 0, skip reason none, 2026-11-26T16:35:14.837204+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`native-engine-loop-compile-1.log`](logs/native-engine-loop-compile-1.log), SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/Protocol.cpp runtime/engine/NativeRuntime.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/MemoryControl.cpp runtime/model/SlotFile.cpp dev/tests/engine/ProtocolPeer.cpp dev/tests/engine/native_loop_wire_test.cpp dev/tests/engine/native_loop_battery_test.cpp dev/tests/engine/native_loop_weights_test.cpp dev/tests/engine/native_loop_memory_test.cpp dev/tests/engine/native_loop_test_main.cpp -o build/engine-tests/native-engine-loop
```

- Run. Exit 0, skip reason none, 2026-11-26T16:35:15.484296+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`native-engine-loop-run-1.log`](logs/native-engine-loop-run-1.log), SHA-256 `ca78900ace255e4e9513179394d179d5f8d00d881d61704a3b6706fcd17e4324`.

```sh
build/engine-tests/native-engine-loop
```

Executed binary SHA-256 `e42f685838956f09b3038f8c79ecc2967ed2343235e5ad087b9b0add0eef5a51`.

- Compile. Exit 0, skip reason none, 2026-11-26T16:42:05.168033+00:00. Manifest [`source-manifest-followup-before.json`](source-manifest-followup-before.json). Log [`native-engine-loop-compile-2.log`](logs/native-engine-loop-compile-2.log), SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/Protocol.cpp runtime/engine/NativeRuntime.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/MemoryControl.cpp runtime/model/SlotFile.cpp dev/tests/engine/ProtocolPeer.cpp dev/tests/engine/native_loop_wire_test.cpp dev/tests/engine/native_loop_battery_test.cpp dev/tests/engine/native_loop_weights_test.cpp dev/tests/engine/native_loop_memory_test.cpp dev/tests/engine/native_loop_test_main.cpp -o build/engine-tests/native-engine-loop
```

- Run. Exit 0, skip reason none, 2026-11-26T16:42:05.603103+00:00. Manifest [`source-manifest-followup-before.json`](source-manifest-followup-before.json). Log [`native-engine-loop-run-2.log`](logs/native-engine-loop-run-2.log), SHA-256 `4fdfe5518bde9f8e65868c8d0baf8a23c392477d55bed46c5ba146be7af8e00a`.

```sh
build/engine-tests/native-engine-loop
```

Executed binary SHA-256 `d47db8e8671530a5343ab4b88821ad8c5cc96bdfc36356444b22d3367f4d439c`.

Ordinary resident startup serves immediately. The cold shell refuses before and after publication until explicit opening, then serves, retains its notifier and emits one Ready. Adoption keeps the 1024 ceiling while enforcing a 640 window and refusing 641. The 129-token refresh fixture completes in multiple chunks at 32 rows; its unrefreshed pair reaches one fatal execution error. Both valid mask replies reach the Executor with exact words and forced tokens before and after gate closure in separate runs of the fixture. The retained-memory fixture emits one cold start and two hits, all at capacity 1024, restoring 128 tokens in total. Admission races, cancelled restore drain, ordinary weights, in-flight status and memory/pressure cases run in their original groups.

Executed registrations (79). The unfiltered registry count or direct main completion in the execution log is paired with this source registration list.

<details>
<summary>native-engine-loop registrations</summary>

```text
wire/testWireLifecycleAndCacheHit
wire/testSnapshotReportsLiveRequests
wire/testGenerationPromptBoundsTheReplayState
wire/testCacheSaltAndDeduplicationCrossTheWire
wire/testRequestFlagsReachTheModel
wire/testSamplingReachesTheModel
wire/testPromptProgress
wire/testCapacityFailureHasOneTerminalFrame
wire/testFatalFramingClosesConnection
wire/testInvalidLimitsAreRejectedAtConstruction
wire/testLoopNeedsItsComponents
wire/testStatusNeedsASource
wire/testRequestErrorKeepsFraming
wire/testCommandWatchdogAndPendingHealthWake
wire/testDuplicateLiveRequestClosesWithoutAmbiguousError
wire/testCancelledIdIsReusableInTheSameInput
wire/testControlFailureUsesExecutionBoundary
wire/testAdmissionExceptionStopsTheEngineOnce
wire/testFrameFailureUsesExecutionBoundary
wire/testOutputFailureClosesTheConnection
wire/testReadyThatCannotBeSentThrows
wire/testEngineFailureNamesItsReason
wire/testOutOfVocabularyTokensStayRequestScoped
wire/testAnnounceReadySendsTheReadyItIsGiven
wire/testImageRequestBeyondVisionStaysRequestScoped
wire/testStepTokensFitTheWire
wire/testScoreRequestCompletesAfterFullPrompt
wire/testCancelledScoreReturnsEmptyLogits
wire/testStopFrameEndsTheRequestAsStopped
wire/testPrefillTimeCountsFromTheStart
wire/testInvalidScoreFailsOneRequestAndKeepsTheBatch
wire/testConstrainedMaskExchange
wire/testPublishedEngineRefreshesCommandLimits
battery/testDetachedRetainedPersistenceDrivesThePollBound
battery/testCloseBeforeSubmitStartsNothing
battery/testSubmitBeforeCloseKeepsTheAdmittedRequest
battery/testControlAndCancellationSurviveClosedAdmission
battery/testReopenIsExplicit
battery/testClockCallbacksQueryAdmissionWithoutReenteringTheGate
battery/testCloseInsideTheClockRefusesThatRequest
battery/testCloseStartedInsideTheClockRacesTheSubmission
battery/testWakeupBoundAggregatesSources
battery/testEngineSchedulingStillDrivesTheBound
battery/testRetainedPersistenceDrivesThePollBound
battery/testStalledWriteBudgetAdmissionIsTheBound
battery/testHandoffRefusesIOTheRetainedGraphStillRuns
battery/testHandoffRefusesClosuresAndDescendantsPastTheGPU
battery/testStagedAdoptionBindingsAndPreparationFailure
battery/testEnginelessShellRefusesThenPublishesAndServes
battery/testTryPublishEngineKeepsRefusedCandidatesOwnable
battery/testDestroyEngineRefusesRetainedGraphIO
battery/testPublishedEngineCapacityIsTheExactWindow
battery/testPendingRestoreLifecycleClosedAdmission
battery/testClosedAdmissionRetainsRequestsAndRequiresExplicitReopen
battery/testHandoffRequiresClosedAdmissionAndEveryWitness
battery/testHandoffWaitsForQueuedAndParkedRequests
battery/testHandoffProofExpiresAfterDomainMutation
battery/testCloseAndSubmitHaveOneWinner
weights/testIdleWeightsAreReleasedAndRestored(false)
weights/testIdleWeightsAreReleasedAndRestored(true)
weights/testReleasableMemoryRestoresTheExpertsAfterTheImages
weights/testIdleReleaseRestoresTheSplitLast
weights/testRefusedRestoreWaitsForMemory
weights/testIdleReleaseOffReleasesOnlyOnRequest
weights/testReleaseRequestGivesTheWeightsBackWhenIdle
weights/testEachReleaseLogsOnce
weights/testHoldingRequestsSpansFirstToLastRequest
weights/testDeadlineEndsARequestWaitingForTheWeights
weights/testTransfersLandWhileTheWeightsAreRestored
weights/testTheLoopAnswersWhileAPartIsWritten
weights/testRequestsWaitForTheWeightsEachOnItsOwnClock
weights/testRestoreTriesAgainAtTheLimit
weights/testARestoredRequestWaitsAfreshAtItsStart
weights/testIdleRestoreTakesTheFloorForTheRequest
weights/testRestoreTakesTheFloorWhateverTheHostSpares
memory/testMemoryStatusReporterLogsTransitionsOnly
memory/testRestoreBringsTheFloorThenGrowthTheRest
memory/testStoreRetakesFreeRoomAfterCriticalPressure
memory/testLaggingHostReadingsCauseNoSecondRelease
```

</details>

### native-fd-transport

- Compile. Exit 0, skip reason none, 2026-11-26T16:35:47.314176+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`native-fd-transport-compile-1.log`](logs/native-fd-transport-compile-1.log), SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/PowerSource.mm runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/Protocol.cpp runtime/engine/NativeRuntime.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/FdTransport.cpp dev/tests/engine/metal_stand_in.cpp dev/tests/engine/ProtocolPeer.cpp dev/tests/engine/native_fd_transport_test.cpp -framework CoreFoundation -framework IOKit -o build/engine-tests/native-fd-transport
```

- Run. Exit 0, skip reason none, 2026-11-26T16:35:48.914672+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`native-fd-transport-run-1.log`](logs/native-fd-transport-run-1.log), SHA-256 `7f5604e3a58b3e7a63fe2b61ced3151da944e7efc011c7d08ee4ca0819fda65f`.

```sh
build/engine-tests/native-fd-transport
```

Executed binary SHA-256 `1634992922ff1b767d5e05ee07a79741020a2bd3b9db85d654ab11c0e5f60e20`.

Real input/output pipes, reader thread, IOKit-linked PowerSource.mm mailbox and actual FdTransport. Request 701 receives one request-scoped inference_unavailable before the owner consumes pending Battery, with zero submissions and telemetry records and no Start or Done; status 702 remains available and the transport exits CleanEof. Detached retained work wakes on its own deadline. Idle/full readers, blocked output and EOF are covered. A post-Shutdown AC/control wake and valid input leave pipe bytes, read/pass counts, closed admission and submissions unchanged. These fixtures use a single local transport identity and do not start a production child.

Executed registrations (18). The unfiltered registry count or direct main completion in the execution log is paired with this source registration list.

<details>
<summary>native-fd-transport registrations</summary>

```text
testTransportNeedsRoomForInput
testCleanEofAndProtocolFailure
testShutdownRequestAndControlContinuation
testPendingBatteryRefusesInputBeforeControl
testControlWaitsForTheCommandInFlight
testLoopRecordsItsLongestTick
testLoopWakesForAnEngineDeadline
testTheLoopAnswersWhileTheWeightsAreWritten
testReaderReadsWhileTheLoopIsBusy
testQueueBoundStopsTheWriter
testShutdownAndTheTransportsEndStopTheReader
testTheInputsEndBeforeRunIsAShutdown
testInputEndsAfterItsBytes
testShutdownInterruptsABlockedOutputWrite
testNoOutputWriteStartsAfterAShutdown
testFailedOutputEndsTheLoop
testDetachedStratumWakesForADueRestorePoint
testFlushEndsOrStopsAtItsDeadline
```

</details>

### native-lifecycle-focused

- Compile. Exit 0, skip reason none, 2026-11-26T16:36:24.009117+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`native-lifecycle-focused-compile-1.log`](logs/native-lifecycle-focused-compile-1.log), SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/Protocol.cpp runtime/engine/NativeRuntime.cpp runtime/engine/PowerSource.mm runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryAudit.cpp runtime/engine/Status.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/ProtocolPeer.cpp dev/tests/engine/native_lifecycle_ledger_test.cpp -framework Foundation -framework IOKit -o build/engine-tests/native-lifecycle-focused
```

- Run. Exit 0, skip reason none, 2026-11-26T16:36:24.603572+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`native-lifecycle-focused-run-1.log`](logs/native-lifecycle-focused-run-1.log), SHA-256 `a20fcc961f30da3a4a1eb4ba14164bf91da71ae8977c74ceaf877f20b98335cf`.

```sh
build/engine-tests/native-lifecycle-focused
```

Executed binary SHA-256 `84e9431a5da0b60dab5fe68e0e7f2ccbabec4be148b6c324c3218714857ea395`.

The same native shell and retained graph span private construction, ceiling refusal with the candidate still owned, staged 128-token adoption, rollback to absent/closed, simple publication/detach and committed adoption. Writer active or ended-but-unretired blocks detach and flush; one Ready and Done and a request refusal persist across the writer interval. Registry slot reuse, both writer shutdown outcomes and ordinary AC release/restore are separately executed.

Executed registrations (5). The unfiltered registry count or direct main completion in the execution log is paired with this source registration list.

<details>
<summary>native-lifecycle-focused registrations</summary>

```text
fullRegistryReuse
nativeCycle
shutdownWriter(false)
shutdownWriter(true)
normalACServing
```

</details>

### runtime-status

- Compile. Exit 0, skip reason none, 2026-11-26T16:36:32.865804+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`runtime-status-compile-1.log`](logs/runtime-status-compile-1.log), SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/metal/DeviceCapabilities.cpp runtime/engine/MemoryPlan.cpp runtime/engine/MemoryAudit.cpp runtime/engine/Status.cpp dev/tests/engine/runtime_status_test.cpp -o build/engine-tests/runtime-status
```

- Run. Exit 0, skip reason none, 2026-11-26T16:36:33.561230+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`runtime-status-run-1.log`](logs/runtime-status-run-1.log), SHA-256 `501542022587854ef15650a24e317be415efa12d2d8d1342df68acfa586c590b`.

```sh
build/engine-tests/runtime-status dev/tests/engine/status_golden.json dev/tests/engine/status_variants_golden.jsonl
```

Executed binary SHA-256 `395467300cd197fc04d02b4a2bf9a32ad1cd42b2ed7a591bb7112666e694e4b8`.

Both existing goldens are compared. The ready snapshot has actual 8192 capacity, static ceiling 16384, revision 17 and observation sequence 8. A mismatched 8191 capacity, zero Engine capacity and unhealthy Metal each throw, then the restored healthy fixture renders draining as closed. Absent resources keep retained accounting with null model fields, resident zeros remain measured, and repeat readings are passive.

Executed registrations (24). The unfiltered registry count or direct main completion in the execution log is paired with this source registration list.

<details>
<summary>runtime-status registrations</summary>

```text
testCleanRuntimeStatus
testStatusVariants
testDetachedLifecycleValues
testControlReadyStatusCanBeModelLess
testDetachedStatusKeepsRetainedMeasurements
testDetachedStatusRefusesResidencyClaims
testDetachedStatusIsPassiveAndRepeatable
testDetachedStatusReportsRecoveryCandidateResidency
testResidentLifecycleStatus
testResidentZerosAndAbsentResidencyReadApart
testCurrentReadinessAndSimultaneousPeak
testWarmupStepsReportMeasurementTruth
testMemoryPressureTelemetry
testResourceWaitDiagnostics
testWeightsStatus
testAneFfnStatus
testStreamedTableStatus
testStreamedExpertsStatus
testKvSpillStatus
testKvWindowStatus
testThermalStateStatus
testThermalStateTransitions
testStderrLinesStayWhole
testNoticesCarryTheTime
```

</details>

### runtime-metrics

- Compile. Exit 0, skip reason none, 2026-11-26T16:36:56.267629+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`runtime-metrics-compile-1.log`](logs/runtime-metrics-compile-1.log), SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp dev/tests/engine/runtime_metrics_test.cpp -o build/engine-tests/runtime-metrics
```

- Run. Exit 0, skip reason none, 2026-11-26T16:36:56.778049+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`runtime-metrics-run-1.log`](logs/runtime-metrics-run-1.log), SHA-256 `6378414c3093595b5f3ad3738ee845e34ed7f4d2c221f73dd57d5e532a886ca0`.

```sh
build/engine-tests/runtime-metrics
```

Executed binary SHA-256 `15b98b0dfac1b97f330ef33c8911b346d27ad3a8ad2e79b758449f07fe725734`.

Latency windows, throughput, decode gaps across the full interval, tick host time, empty-window refusal and invalid input checks run against the existing fixture.

Executed registrations (5). The unfiltered registry count or direct main completion in the execution log is paired with this source registration list.

<details>
<summary>runtime-metrics registrations</summary>

```text
testLatencyWindowAndThroughput
testDecodeGapIsTheWholeInterval
testTickHostTimeIsRecorded
testEmptyLatencyWindowIsRefused
testValidation
```

</details>

### fake-memory

- Compile. Exit 0, skip reason none, 2026-11-26T16:37:26.220570+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`fake-memory-compile-1.log`](logs/fake-memory-compile-1.log), SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/Protocol.cpp runtime/engine/NativeRuntime.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/MemoryControl.cpp dev/tests/engine/ProtocolPeer.cpp dev/tests/engine/fake_memory_test.cpp -o build/engine-tests/fake-memory
```

- Run. Exit 0, skip reason none, 2026-11-26T16:37:27.335680+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`fake-memory-run-1.log`](logs/fake-memory-run-1.log), SHA-256 `ff433980507c0f1c399f33b13765baa3510aad809d4999c931e983c938daa3ee`.

```sh
build/engine-tests/fake-memory
```

Executed binary SHA-256 `340dfa0065b3493ee2be5898a358ee711f5ec734f216a2304238bcba7ba966c2`.

Existing seeded accounting, refusal without a leftover governor reservation, allocation and reclaim checks, pooled-lane behavior and native fixture memory invariants run unchanged.

Executed registrations (11). The unfiltered registry count or direct main completion in the execution log is paired with this source registration list.

<details>
<summary>fake-memory registrations</summary>

```text
fake-memory/theBooksBalanceOverSeededSequences
fake-memory/aRefusalThroughTheGovernorHoldsNothing
fake-memory/theHostScriptMovesTheHostAtItsInstants
fake-memory/aWriteBehindItsBackFailsTheCheck
fake-memory/thePoolReleasesAndGrowsByUnits
fake-memory/theStorageAllocatesThroughMemory
fake-memory/theModelAllocatesThroughMemory
fake-memory/endedLanesLeaveOneLanesBuffersPooled
fake-memory/theHarnessChecksTheBooksEveryTick
fake-memory/aTickThatChangesNothingSpinsOnlyWhenItWouldRunAgain
fake-memory/theLoopFixtureRunsOverMemory
```

</details>

### engine-sim

- Compile. Exit 0, skip reason none, 2026-11-26T16:37:58.734235+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`engine-sim-compile-1.log`](logs/engine-sim-compile-1.log), SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/Protocol.cpp runtime/engine/NativeRuntime.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/engine/MemoryControl.cpp dev/tests/engine/ProtocolPeer.cpp dev/tests/engine/TimingProfile.cpp dev/tests/engine/engine_sim_test.cpp -o build/engine-tests/engine-sim
```

- Run. Exit 0, skip reason none, 2026-11-26T16:41:03.397261+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`engine-sim-run-1.log`](logs/engine-sim-run-1.log), SHA-256 `b9dc8ce72026d8270248fc7681e3857ee7a481f22ae0c862bd9c4d1c6f15f621`.

```sh
build/engine-tests/engine-sim
```

Executed binary SHA-256 `571baceebc96c4c083846820a47261f80b9309679e6115b4bbf377c6d2b4799d`.

All eight simulation registrations run without a filter. They cover long-prefill/decode coexistence, cache churn and conversion, burst regrowth, critical pressure with resume, cached resends with a waiting long prompt, bounded overtaking and seeded schedules with versus without releases.

Executed registrations (8). The unfiltered registry count or direct main completion in the execution log is paired with this source registration list.

<details>
<summary>engine-sim registrations</summary>

```text
sim/testLongPromptBesideTwoDecoders
sim/testChurnKeepsTheStoreThroughAHostEpisode
sim/testChurnKeepsItsBoundsWhereLanesConvert
sim/testRegrowthAfterABurstTakesOnlyCacheThatFreesNow
sim/testCriticalTakesTheMarginASecondAndKeepsTheResumePoint
sim/testAResendStartsBesideARefusedLongerPrompt
sim/testAColdPromptStartsWithinTheOvertakesAmidCachedResends
sim/testRandomSchedulesWithReleasesEndAsWithoutThem
```

</details>

### persistent-cache

- Compile. Exit 0, skip reason none, 2026-11-26T16:41:24.835295+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`persistent-cache-compile-1.log`](logs/persistent-cache-compile-1.log), SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`.

```sh
xcrun -sdk macosx clang++ -std=c++20 -O2 -Wall -Wextra -Werror -Iruntime -Idev -mmacosx-version-min=26.4 runtime/engine/Scheduler.cpp runtime/model/DraftContextPlan.cpp runtime/engine/KvPool.cpp runtime/engine/KvCache.cpp runtime/engine/StateCache.cpp runtime/engine/Cache.cpp runtime/engine/WriteBehind.cpp runtime/engine/ResourceDomainLease.cpp runtime/engine/Engine.cpp runtime/engine/EngineMemory.cpp runtime/engine/PassCommand.cpp runtime/engine/WeightResidency.cpp runtime/engine/Protocol.cpp runtime/engine/NativeRuntime.cpp runtime/engine/MemoryGovernor.cpp runtime/engine/MemoryLedger.cpp runtime/model/SlotFile.cpp dev/tests/engine/persistent_cache_test.cpp -o build/engine-tests/persistent-cache
```

- Run. Exit 0, skip reason none, 2026-11-26T16:41:25.444244+00:00. Manifest [`source-manifest-before.json`](source-manifest-before.json). Log [`persistent-cache-run-1.log`](logs/persistent-cache-run-1.log), SHA-256 `6bf55b036902b7eeafab9ad80dfa183e9d6c5145276fe2675d3bae983258d291`.

```sh
build/engine-tests/persistent-cache
```

Executed binary SHA-256 `a37a1286df5ef837dd9669d8c2cdfe1655819373e285365f2934409aae2817c4`.

Real SlotFile-backed persistence fixtures check labels and page forms, window tails and accounting, retained/persistent-state adoption and quota, and suspended authority including writer and retained-IO refusal.

Executed registrations (40). The unfiltered registry count or direct main completion in the execution log is paired with this source registration list.

<details>
<summary>persistent-cache registrations</summary>

```text
testCopiesAreLabelled
testWindowedCopiesNameTheirForm
testWindowedPointsKeepTheirTailsFull
testWindowedPointsCountWhatTheirCopiesHold
testCopiesCountWhatTheirSlotsTakeAfterATrim
testRecomputedTailsKeepFullCopies
testRestorePointsComeBack
testSaltedPointsComeBackUnderTheirSalt
testBrokenChainsStayBehind
testOldestPointGoes
testAPointAQueuedRequestRestoresStays
testOldestPointInRamGoesWithItsChain
testPointKeepsItsChainWhileItsStateIsWritten
testAdoptionTrimsToTheLimit
testLowerLimitKeepsCopiesInUse
testCleanStopRecordsRecency
testReusedCheckpointsComeBackOrdinary
testPointGivenUpForItselfIsRefused
testPointLargerThanTheQuotaIsRefused
testPersistingStateStaysInRam
testDurablePointsStayInRam
testOnlyTheNewestPointsAreKept
testRestoresGoFirst
testCopiesWaitForWritesNeededNow
testTemporaryCopiesTakeOnlyFreeRoom
testPointsWaitTheirTurn
testEnginesBorrowRetainedPersistence
testWritesKeepToTheWriteBudget
testPointsWaitForTheTier
testRefusedDemotionTakesTheLeafBesideCopiesAhead
testCopiesAheadOfSpilledPagesArePending
testTemporaryPointsWaitForTheirRequests
testCopiesFollowDemandNotAWindow
testCopyDemandCountsOnlyWhatGoesAtOnce
testSuspendedPersistenceFollowsTheAuthority
testWriteThroughCopiesAreRestorePoints
testCleanStopGivesUpCopiesPastAPoint
testRecomputedChainsStayWhole
testCommittedPagesTakeTheSpilledChainOfAStateInRam
testAPrefixWithoutOwnCopiesHoldsBackNoSpill
```

</details>

