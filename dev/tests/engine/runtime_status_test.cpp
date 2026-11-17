#include "TestChecks.hpp"
#include "TestModel.hpp"
#include "TestStderr.hpp"
#include "engine/RuntimeResources.hpp"
#include "StderrLine.hpp"
#include "engine/Status.hpp"

#include <chrono>
#include <cstdlib>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <iterator>
#include <limits>
#include <regex>
#include <sstream>
#include <stdexcept>
#include <thread>
#include <utility>
#include <vector>

using namespace splash;
using namespace splash::engine;

namespace {

using splash::test::capturedStderr;
using splash::test::require;
using splash::test::rejects;

// The 27B's plan, or with another KV layout and a spill plan.
EngineMemoryPlan plan(const kv::Layout &kvLayout = kv::Layout{16, 4, 256}, const KvSpillPlan &spill = {}) {
  DeviceCapabilities device;
  device.deviceName = "test";
  device.appleGpuFamily = 9;
  device.macosMajor = 26;
  device.macosMinor = 4;
  device.physicalMemoryBytes = 32 * kGiB;
  device.recommendedMaxWorkingSetBytes = 24 * kGiB;
  device.maxBufferLengthBytes = 16 * kGiB;
  device.maxThreadgroupMemoryBytes = 32 * 1024;
  device.maxThreadgroupWidth = 1024;
  device.hasUnifiedMemory = true;
  ModelMemoryProfile profile = test::modelMemoryProfile(2 * kGiB, 1 * kGiB, 1 * kGiB);
  profile.targetKvLayout = kvLayout;
  profile.spill = spill;
  return test::requireMemoryPlan(device, profile);
}

MemoryAuditResult audit(const EngineMemoryPlan &memoryPlan) {
  const auto &b = memoryPlan.breakdown();
  ActualMemoryReport actual;
  actual.targetWeightsBytes = b.targetWeightsBytes;
  actual.draftWeightsBytes = b.draftWeightsBytes;
  actual.visionWeightsBytes = b.visionWeightsBytes;
  actual.stateAllocatedBytes = b.laneStateBytes;
  actual.sharedPrefillBytes = b.sharedPrefillBytes;
  actual.sharedDecodeBytes = b.sharedDecodeBytes;
  actual.kvAllocatedBytes = b.kvExtentBytes;
  actual.backendAllocatedBytes =
      actual.targetWeightsBytes + actual.draftWeightsBytes +
      actual.visionWeightsBytes + actual.stateAllocatedBytes +
      actual.sharedPrefillBytes + actual.sharedDecodeBytes +
      actual.kvAllocatedBytes;
  actual.deviceCurrentAllocatedBytes = actual.backendAllocatedBytes;
  actual.devicePeakAllocatedBytes = actual.backendAllocatedBytes;
  actual.backendPeakAllocatedBytes = actual.backendAllocatedBytes;
  return auditActualMemory(memoryPlan, actual);
}

// The document of `sample` under `memoryPlan`, with an empty cache identity
// unless one is given.
std::string statusOf(const EngineMemoryPlan &memoryPlan, const StatusSample &sample, const WarmupReport &warmup = {},
                     const MemoryAuditResult &memoryAudit = {}, const engine::RuntimeCacheIdentity &identity = {}) {
  return runtimeStatusJson(
      {.plan = memoryPlan, .cacheIdentity = identity, .warmup = warmup, .memoryAudit = memoryAudit}, sample);
}

// What one status document is written from: what the start fixed, and a
// sample.
struct StatusInputs {
  EngineMemoryPlan memoryPlan;
  engine::RuntimeCacheIdentity identity;
  WarmupReport warmup;
  MemoryAuditResult memoryAudit;
  StatusSample sample;

  [[nodiscard]] std::string json() const { return statusOf(memoryPlan, sample, warmup, memoryAudit, identity); }
};

// A representative status document, every section of it set.
StatusInputs representativeStatus() {
  EngineMemoryPlan memoryPlan = plan();
  engine::EngineSnapshot engine;
  engine.maximumContextTokens = 102400;
  require(memoryPlan.maximumContextTokens() > engine.maximumContextTokens,
          "context regression needs a model capacity larger than the limit");
  engine.submitted = 3;
  engine.completed = 2;
  engine.cacheHits = 1;
  engine.coldMisses = 2;
  engine.reusedTokens = 64;
  engine.deduplicatedKvTokens = 96;
  engine.junctionMaterializations = 1;
  engine.checkpointPublications = 3;
  engine.checkpointPublicationFailures = 1;
  engine.resourceReplayTokens = 1234;
  engine.resourceSuspensions = 5;
  engine.prioritySuspensions = 2;
  engine.deduplicatedStatePublications = 2;
  engine.recycledStatePublications = 1;
  engine.scheduler.waitingPrefix = 3;
  engine.diskStatePublications = 4;
  engine.stateCaptures = 6;
  engine.captureCuts = 1;
  engine.scheduler.prefillBatches = 4;
  engine.scheduler.prefillRows = 4096;
  engine.scheduler.decodeBatches = 4;
  engine.scheduler.decodeBatchesByWidth = {1, 1, 1, 1};
  engine.activeRequests = {{.id = 7,
                            .phase = engine::Phase::Prefill,
                            .priority = engine::RequestPriority::Foreground,
                            .promptTokens = 4096,
                            .promptProcessed = 2048,
                            .maxNewTokens = 256,
                            .ageMilliseconds = 1500.5},
                           {.id = 9,
                            .phase = engine::Phase::Decode,
                            .promptTokens = 512,
                            .promptProcessed = 512,
                            .generatedTokens = 40,
                            .maxNewTokens = 128,
                            .ageMilliseconds = 2250.25}};
  // Four extents of 32 pages: the 24 pages requests hold are in two of them.
  engine.resources.pool = {128, 72, 24, 32, 128 * 4096ULL,
                           32 * 4096ULL, 2, 64 * 4096ULL, 5, 3, 2.5, 0.75, 2, 9};
  engine.resources.extentCompactMaxMilliseconds = 1.25;
  engine.resources.stateCache = {2, 0, 128, 1, 1, 2, 0};
  engine.resources.stateCache.checkpointEntries = 1;
  engine.resources.stateCache.checkpointBytes = 64;
  engine.resources.stateCache.checkpointEvictions = 4;
  engine.resources.stateCache.checkpointRetirements = 3;
  engine.resources.stateCache.inUse = 2;
  engine.resources.stateCache.inUseEvictions = 5;
  engine.resources.lookup = {.probeHashedBlocks = 7,
                             .kvHitTokens = 128,
                             .stateDiskHits = 1,
                             .lazyJunctions = 1};
  engine.resources.activeRequests = 1;
  engine.resources.kvTier.restores = 3;
  engine.resources.kvTier.readBytes = 12345;
  engine.resources.kvTier.writtenBytes = 67890;
  engine.resources.kvTier.writeRate = {.hourBytes = 16384, .dayBytes = 65536};
  engine.resources.kvTier.fileBytes = 24680;
  engine.resources.kvTier.capacityBytes = 34359738368;
  engine.resources.kvTier.limitBytes = 8589934592;
  engine.resources.kvTier.usedBytes = 4096;
  engine.resources.kvTier.volumeAvailableBytes = 46170898432;
  engine.resources.kvTier.writesGated = engine::DiskWritesGate::Budget;
  engine.resources.kvTier.writesDeferredMicroseconds = 2'500;
  engine.resources.persistent = true;
  engine.resources.kvTier.copies = 64;
  engine.resources.adoption = {2, 96, 4096, 1};
  engine.writeBehind = {1, 5, 3, 0};
  // Sliding windows that trim, and a target whose KV can spill: a request
  // spilled, one converted and one's output was bounded.
  engine.resources.window = engine::KvWindowSnapshot{
      .windowPages = 16, .trim = true, .pinnedBlocks = 4, .trimmedPages = 12, .upgrades = 1, .refusedStates = 1};
  engine.spill = {.spill = 1, .resident = 2, .converted = 1, .bounded = 1};
  // Prefill ran six units, three of them beside decoders; a command ran in
  // passes and a superseding plan abandoned it between them; one plan was
  // prepared again.
  engine.scheduler.decodeGapTargetMilliseconds = 500.0;
  // Four decode gaps past the bound: three a prefill unit caused, priced at
  // 1.2 s and taking 1.5 s, and one a claim's wait caused.
  engine.decodeGapCauses.gaps[static_cast<size_t>(engine::GapCause::PrefillUnit)] = 3;
  engine.decodeGapCauses.milliseconds[static_cast<size_t>(engine::GapCause::PrefillUnit)] = 1950.5;
  engine.decodeGapCauses.gaps[static_cast<size_t>(engine::GapCause::ClaimWait)] = 1;
  engine.decodeGapCauses.milliseconds[static_cast<size_t>(engine::GapCause::ClaimWait)] = 700.0;
  engine.decodeGapCauses.prefillMilliseconds = 1500.0;
  engine.scheduler.contendedPrefill = {.count = 3, .totalMilliseconds = 1200, .maximumMilliseconds = 480,
                                       .p50Milliseconds = 262.144, .p95Milliseconds = 524.288,
                                       .p99Milliseconds = 524.288};
  engine.scheduler.prefillUnits = 6;
  engine.scheduler.passCommands = 1;
  engine.scheduler.abandonedPassCommands = 1;
  engine.scheduler.boundCuts = 1;
  engine.scheduler.indexPageConflicts = 2;
  engine.replans = 1;
  // Twelve ticks submitted a command, the longest after 1.75 ms of planning.
  engine.tickHostMilliseconds = {.count = 12, .totalMilliseconds = 4.5, .maximumMilliseconds = 1.75,
                                 .p50Milliseconds = 0.512, .p95Milliseconds = 1.024, .p99Milliseconds = 2.048};

  WarmupReport warmup;
  warmup.maximumPrefill = WarmupStepStatus::Complete;
  warmup.prefillRowClasses = WarmupStepStatus::Complete;
  warmup.decodeBatches.fill(WarmupStepStatus::Complete);
  warmup.compositeStateRestore = WarmupStepStatus::Complete;
  warmup.maximumPrefillDetail = "rows=2048";

  RuntimeMetricsSnapshot metrics;
  metrics.prefillInputTokens = 4096;
  metrics.decodeOutputTokens = 32;
  metrics.decodeWallMilliseconds = 10.0;
  metrics.decodeCycleMilliseconds = 12.5;
  metrics.draftedTokens = 28;
  metrics.acceptedDraftTokens = 20;
  metrics.draftAcceptanceRate = 20.0 / 28.0;
  metrics.currentDecodeBatch = {true, 3, 0, 4, 21, 15, 1.5, 2666.0};
  metrics.decodeGap = {.count = 31, .totalMilliseconds = 1240, .maximumMilliseconds = 96.5,
                       .p50Milliseconds = 32.768, .p95Milliseconds = 65.536, .p99Milliseconds = 131.072};
  // Two first tokens: their own prefill and the rest held them.
  metrics.ttftParts[static_cast<size_t>(engine::TtftPart::OwnPrefill)] = {
      .count = 2, .totalMilliseconds = 900, .maximumMilliseconds = 600,
      .p50Milliseconds = 524.288, .p95Milliseconds = 1048.576, .p99Milliseconds = 1048.576};
  metrics.ttftParts[static_cast<size_t>(engine::TtftPart::Rest)] = {
      .count = 2, .totalMilliseconds = 30, .maximumMilliseconds = 20,
      .p50Milliseconds = 16.384, .p95Milliseconds = 32.768, .p99Milliseconds = 32.768};

  engine::RuntimeCacheIdentity identity;
  identity.modelLayoutSha256 = std::string(64, 'a');
  identity.buildId = "build";
  identity.kvLayout = kv::Layout{16, 4, 256};
  identity.targetModelSha256 = std::string(64, 'b');

  metal::MetalMemoryStats metal;
  metal.allocatedBytes = 4 * kGiB;
  metal.peakAllocatedBytes = metal.allocatedBytes;
  metal.deviceCurrentAllocatedBytes = metal.allocatedBytes;
  metal.devicePeakAllocatedBytes = metal.allocatedBytes;

  MemoryGovernorSnapshot governor;
  governor.limitBytes = memoryPlan.breakdown().hardBudgetBytes;
  governor.chargedBytes = metal.allocatedBytes;
  governor.headroomBytes = governor.limitBytes - governor.chargedBytes;
  governor.hostMeasurementValid = true;
  governor.hostAvailableBytes = 8 * kGiB;
  governor.hostReserveBytes = 2 * kGiB;
  governor.hostSpareBytes = 8 * kGiB;
  governor.hostSpareReserveBytes = 2 * kGiB;
  governor.hostHeadroomBytes = 6 * kGiB;
  governor.hostGrowthAllowed = true;
  // The host as macOS counts it: the process's footprint, part of it
  // compressed, the host's file-backed and inactive pages and its file
  // cache's minimum.
  governor.hostTelemetry = HostTelemetry{.physFootprintBytes = 5 * kGiB,
                                         .compressedBytes = 256 * kMiB,
                                         .fileBackedBytes = 3 * kGiB,
                                         .inactiveBytes = 2 * kGiB,
                                         .fileCacheMinimumBytes = 6 * kGiB};
  // The ledger's KV account, of extents of 32 pages, and the experts' pool;
  // two demotions return two extents, one of them
  // owed to the requests that wait for memory.
  governor.accounts = {{.name = "kv",
                        .floorBytes = 32 * 4096ULL,
                        .currentBytes = 128 * 4096ULL,
                        .capBytes = 256 * 4096ULL,
                        .unitBytes = 32 * 4096ULL,
                        .grows = 5,
                        .shrinks = 3},
                       {.name = "experts",
                        .floorBytes = 512 * kMiB,
                        .currentBytes = 768 * kMiB,
                        .capBytes = 1 * kGiB,
                        .unitBytes = 256 * kMiB,
                        .grows = 1,
                        .shrinks = 2}};
  governor.owed = {.transfers = 2, .bytes = 64 * 4096ULL, .toClaimsBytes = 32 * 4096ULL, .oldestMilliseconds = 12.5};
  governor.claims = {.waiting = 2, .bytes = 32 * 4096ULL, .oldestMilliseconds = 1250.0};
  // Of 40 takes on a count that covered what their claim lacked, one freed
  // less; two releases taken first freed less than they counted.
  governor.countChecks = {.coveredRuns = 40, .overcountedRuns = 1, .shortReleases = 2};

  // A streamed table, the experts' store and KV on the SSD cache with its
  // readers.
  model::SparseRowStats table;
  table.table = "per_layer_token_embd.weight";
  table.tableBytes = 28800138240;
  table.cacheBytes = 2147483648;
  table.cacheCapacityRows = 18000000;
  table.cachedRows = 1200;
  table.uses[1] = {10, 1280, 1000, 750, 250, {10, 12.5, 3.25, 1.024, 2.048, 4.096}};
  table.readBytes = 22500;
  model::ExpertStoreStats experts{.capBytes = 1 * kGiB,
                                  .floorBytes = 512 * kMiB,
                                  .capChunks = 4,
                                  .chunks = 3,
                                  .arenaBytes = 768 * kMiB,
                                  .stagingBytes = 32 * kMiB,
                                  .slots = 3072,
                                  .experts = 10240,
                                  .resident = 3000,
                                  .shrinks = 2,
                                  .regrows = 1};
  experts.uses[1] = {
      .loads = 480, .routed = 4000, .read = 1000, .prefetched = 600, .readAhead = 900, .readBytes = 1973000000};
  StatusSample::KvSpill spill;
  spill.cache = {.spilledPages = 640,
                 .spilledBytes = 272'629'760,
                 .writeThroughPages = 640,
                 .writeThroughBytes = 272'629'760,
                 .spillMoves = 640,
                 .indexRestores = 2,
                 .activeLimitBytes = 32 * kGiB,
                 .heldBytes = 272'629'760};
  spill.blockCache = model::KvBlockCacheStats{
      .bytes = 408'944'640,
      .targetBytes = 408'944'640,
      .floorBytes = 408'944'640,
      .slotsPerLayer = 8'192,
      .lanes = 1,
      .reads = {.resolves = 24, .entries = 98'304, .hits = 60'000, .misses = 37'280, .readBytes = 310'000'000}};
  spill.historyStream = model::KvHistoryStreamStats{
      .commands = 2, .layers = 24, .pages = 7'500, .bytes = 249'600'000, .stagingBytes = 1'056'440'320, .buffers = 2};

  model::ModelTelemetry executorTelemetry;
  executorTelemetry.stateAllocatedBytes = 350'224'384;
  executorTelemetry.idleGdnCells = 1;
  executorTelemetry.idleCachedCells = 4;
  executorTelemetry.idleDraftRings = 2;
  executorTelemetry.idleContextWindows = 3;
  executorTelemetry.targetPrefillRows = 10000;
  executorTelemetry.draftContextRowsActive = 2048;
  executorTelemetry.draftContextRowsMaterialization = 31;
  executorTelemetry.draftContextRowsAvoided = 7921;
  executorTelemetry.draftStateRestoreSkipped = 1;
  executorTelemetry.draftStateResets = 2;
  executorTelemetry.constrainedMaskOverlapBatches = 5;
  executorTelemetry.constrainedMaskOverlapRequests = 8;
  executorTelemetry.lastConstrainedTargetForwardGpuSeconds = 0.0725;
  executorTelemetry.totalConstrainedTargetForwardGpuSeconds = 0.25;
  executorTelemetry.lastConstrainedMaskWaitSeconds = 0.0015;
  executorTelemetry.totalConstrainedMaskWaitSeconds = 0.012;
  executorTelemetry.lastPrefillGpuSeconds = 5.25;
  executorTelemetry.lastPrefillWallSeconds = 116.921479;
  executorTelemetry.totalPrefillGpuSeconds = 500.5;
  executorTelemetry.totalPrefillWallSeconds = 700.25;
  executorTelemetry.lastDecodeGpuSeconds = 0.0725;
  executorTelemetry.lastDecodeWallSeconds = 0.083;
  executorTelemetry.totalDecodeGpuSeconds = 1.125;
  executorTelemetry.totalDecodeWallSeconds = 1.5;
  executorTelemetry.imageEncodes = 3;
  executorTelemetry.imageEmbeddingReuses = 4;
  executorTelemetry.imageEmbeddingEvictions = 9;
  executorTelemetry.visionArenaBytes = 5;
  executorTelemetry.embeddingCacheBytes = 6;
  executorTelemetry.stateHeldImageBytes = 7;
  executorTelemetry.imageRowsBytes = 8;
  executorTelemetry.aneFfnReruns = 1;
  executorTelemetry.verifyBudget = true;
  const AneFfnSnapshot aneFfn{AneFfnSnapshot::State::Stopped,
                              "an evaluation did not complete within 2 s",
                              0.235,
                              1037,
                              12,
                              768,
                              10752.5};
  const ResourceWaitSnapshot wait{.memory = 2, .concurrency = 1, .heldBehindRefusal = 4,
                                  .restoring = 1, .suspended = 1,
                                  .oldestWaitMilliseconds = 1250.0, .draining = true};
  const MemoryAuditResult memoryAudit = audit(memoryPlan);
  return {.memoryPlan = std::move(memoryPlan),
          .identity = std::move(identity),
          .warmup = std::move(warmup),
          .memoryAudit = memoryAudit,
          .sample = {.engine = std::move(engine),
                     .resourceWait = wait,
                     .weights = {600.0, false, false, 2, 1},
                     .metrics = metrics,
                     .telemetry = executorTelemetry,
                     .metalMemory = metal,
                     .memoryGovernor = std::move(governor),
                     .aneFfn = aneFfn,
                     .thermalState = ThermalState::Fair,
                     .loopMaxTickMilliseconds = 1843.25,
                     .streamedTable = std::move(table),
                     .streamedExperts = experts,
                     .kvSpill = std::move(spill)}};
}

// The representative document and the golden copy of it that the server's
// reading of it is tested on (dev/tests/server/test_status_contract.py).
void testCleanRuntimeStatus(const char *goldenPath) {
  const StatusInputs status = representativeStatus();
  const std::string json = status.json();
  std::ifstream golden(goldenPath);
  const std::string expected{std::istreambuf_iterator<char>(golden), {}};
  require(golden && json + '\n' == expected,
          std::string(goldenPath) + " is not the status document, which is now:\n" + json);
  StatusInputs bf16 = status;
  bf16.identity.kvLayout = kv::Layout{16, 4, 256, kv::Format::BFloat16};
  const std::string bf16Status = bf16.json();
  require(bf16Status.find("\"format\":\"bf16\"") != std::string::npos &&
              bf16Status.find("\"scale_type\":\"none\"") != std::string::npos,
          "BF16 cache identity advertised INT8 storage");
  // YaRN's factor, to the digits that read back as it, as a context of a
  // million tokens takes it, and its original window, which every key went
  // through; the rest of the document keeps its precision.
  StatusInputs yarn = status;
  yarn.identity.ropeScaling = {3.814697265625, 262144};
  std::string yarnExpected = json;
  const std::string unscaled = "\"rope_scaling\":null";
  yarnExpected.replace(yarnExpected.find(unscaled), unscaled.size(),
                       "\"rope_scaling\":{\"type\":\"yarn\",\"factor\":3.814697265625,"
                       "\"original_context_tokens\":262144}");
  require(yarn.json() == yarnExpected,
          "the cache identity did not report YaRN, or the status after it lost its precision");
  StatusInputs tokenMajor = status;
  tokenMajor.identity.kvLayout.valuesTokenMajor = true;
  const std::string tokenMajorStatus = tokenMajor.json();
  require(tokenMajorStatus.find("\"dtype\":\"q8s8_f32_scale_per_token_head_k_token_major_v_token_major\"") !=
                  std::string::npos &&
              tokenMajorStatus.find("\"value_layout\":\"token_major\"") != std::string::npos,
          "token-major values were reported dimension-major");

  StatusInputs unmeasuredInputs = status;
  unmeasuredInputs.sample.telemetry = {};
  const std::string unmeasured = unmeasuredInputs.json();
  require(unmeasured.find("\"model_timing\":{\"scope\":\"model_lifetime\","
                          "\"prefill\":{\"last_gpu_ms\":0,\"last_wall_ms\":0,"
                          "\"total_gpu_ms\":0,\"total_wall_ms\":0},"
                          "\"decode\":{\"last_gpu_ms\":0,\"last_wall_ms\":0,"
                          "\"total_gpu_ms\":0,\"total_wall_ms\":0}}") !=
              std::string::npos,
          "status invented model timings from request metrics");
  require(unmeasured.find("\"verify_rows\":\"all\"") != std::string::npos,
          "status lost the rows decode cycles verify");
}

// Whole documents for the branches the representative one leaves out. A
// spilling target: the plan's kv_spill, readers not yet built, a Spill
// request, the Neural Engine split serving, SSD writes closed and two warmup
// steps memory-limited. A resident target with windows: the plan's kv_window,
// no kv_spill or kv.window, no host telemetry, the idle release off, the
// split off, the streamed stores absent, SSD writes open, Metal failed with a
// reason that needs escaping after it created two pipelines while serving,
// YaRN, BF16 token-major KV, no requests, no ledger accounts and one warmup
// step memory-limited.
std::vector<std::pair<const char *, StatusInputs>> statusVariants() {
  const StatusInputs representative = representativeStatus();

  StatusInputs spilling = representative;
  spilling.memoryPlan = plan(test::sparseKvLayout(), KvSpillPlan{.enabled = true,
                                                                 .densePages = 64,
                                                                 .windowPages = 65,
                                                                 .groupPages = 256,
                                                                 .slotBytes = 425'984,
                                                                 .laneSlots = 4'096,
                                                                 .hotFloorBytes = 408'944'640,
                                                                 .hotTargetBytes = 817'889'280,
                                                                 .hotLimitBytes = 1'635'778'560,
                                                                 .stagingBuffers = 2,
                                                                 .stagingBytes = 1'056'440'320,
                                                                 .indexRunwayBytes = 6'291'456,
                                                                 .floorTokens = 2'048,
                                                                 .floorBytes = 1'500'000'000,
                                                                 .memoryTokens = 300'000,
                                                                 .diskTokens = 400'000});
  spilling.memoryAudit = audit(spilling.memoryPlan);
  spilling.sample.kvSpill->blockCache.reset();
  spilling.sample.kvSpill->historyStream.reset();
  spilling.sample.engine.activeRequests[1].kvMode = engine::KvMode::Spill;
  spilling.sample.aneFfn = {AneFfnSnapshot::State::Split, "at share 0.41 for chunks of 640 rows or more", 0.41, 640, 3,
                     192, 1234.5};
  spilling.sample.engine.resources.kvTier.writesGated = engine::DiskWritesGate::Closed;
  spilling.warmup.decodeBatches[2] = WarmupStepStatus::MemoryLimited;
  spilling.warmup.decodeBatches[3] = WarmupStepStatus::MemoryLimited;

  constexpr uint64_t windowedLayers = [] {
    uint64_t layers = (uint64_t{1} << 48) - 4;
    for (uint32_t layer = 5; layer < 48; layer += 4)
      layers &= ~(uint64_t{1} << layer);
    return layers;
  }();
  StatusInputs resident = representative;
  resident.memoryPlan = plan(kv::Layout{49, 4, 128, kv::Format::Int8, 0, false, 512, windowedLayers});
  resident.memoryAudit = audit(resident.memoryPlan);
  resident.sample.kvSpill.reset();
  resident.sample.engine.resources.window.reset();
  resident.sample.engine.activeRequests.clear();
  resident.sample.memoryGovernor.hostTelemetry.reset();
  resident.sample.memoryGovernor.accounts.clear();
  resident.sample.weights.idleReleaseSeconds = std::numeric_limits<double>::infinity();
  resident.sample.aneFfn = {.reason = "as given"};
  resident.sample.streamedTable.reset();
  resident.sample.streamedExperts.reset();
  resident.sample.engine.resources.kvTier.writesGated = engine::DiskWritesGate::No;
  // An SSD cache the start asked for that its volume left off says why.
  resident.sample.engine.resources.kvTier.offReason =
      "1.3 GiB available on /System/Volumes/Data is too little beyond the 10.0 GiB it keeps free";
  resident.sample.metalHealthy = false;
  resident.sample.metalFailureReason = "command buffer \"decode\" failed:\n\tGPU timeout";
  resident.sample.pipelinesCreatedWhileServing = 2;
  resident.identity.ropeScaling = {3.814697265625, 262144};
  resident.identity.kvLayout = kv::Layout{16, 4, 256, kv::Format::BFloat16};
  resident.identity.kvLayout.valuesTokenMajor = true;
  resident.warmup.maximumPrefill = WarmupStepStatus::Pending;
  resident.warmup.compositeStateRestore = WarmupStepStatus::MemoryLimited;
  return {{"spilling", std::move(spilling)}, {"resident", std::move(resident)}};
}

void testStatusVariants(const char *goldenPath) {
  std::string documents;
  for (const auto &[name, inputs] : statusVariants())
    documents += std::string("{\"variant\":\"") + name + "\",\"status\":" + inputs.json() + "}\n";
  std::ifstream golden(goldenPath);
  const std::string expected{std::istreambuf_iterator<char>(golden), {}};
  require(golden && documents == expected,
          std::string(goldenPath) + " is not the variant documents, which are now:\n" + documents);
}

void testCurrentReadinessAndSimultaneousPeak() {
  const EngineMemoryPlan memoryPlan = plan();
  require(memoryPlan.breakdown().hardBudgetBytes == 23 * kGiB,
          "readiness regression requires a 23 GiB budget");
  WarmupReport warmup;
  warmup.maximumPrefill = WarmupStepStatus::Complete;
  warmup.decodeBatches.fill(WarmupStepStatus::Complete);
  warmup.compositeStateRestore = WarmupStepStatus::Complete;
  MemoryGovernorSnapshot governor;
  governor.hostMeasurementValid = true;
  governor.hostAvailableBytes = 8 * kGiB;
  governor.hostReserveBytes = 2 * kGiB;
  metal::MetalMemoryStats memory;
  // KV extents are ordinary allocations: their bytes are part of the
  // backend's current and peak bytes.
  memory.allocatedBytes = 22 * kGiB;
  memory.peakAllocatedBytes = 22 * kGiB;
  memory.deviceCurrentAllocatedBytes = 22 * kGiB;
  memory.devicePeakAllocatedBytes = 22 * kGiB;
  auto status = [&] {
    return statusOf(memoryPlan, {.metalMemory = memory, .memoryGovernor = governor}, warmup, audit(memoryPlan));
  };
  const std::string healthy = status();
  require(healthy.find("\"ready\":true") != std::string::npos &&
              healthy.find("\"peak_bytes\":" + std::to_string(22 * kGiB)) !=
                  std::string::npos,
          "allocations within the budget were not ready or lost their peak");

  memory.allocatedBytes = 24 * kGiB;
  memory.peakAllocatedBytes = 24 * kGiB;
  memory.deviceCurrentAllocatedBytes = 24 * kGiB;
  memory.devicePeakAllocatedBytes = 24 * kGiB;
  require(status().find("\"ready\":false") != std::string::npos,
          "current over-budget allocation was marked ready");
  memory.allocatedBytes = 22 * kGiB;
  memory.deviceCurrentAllocatedBytes = 22 * kGiB;
  const std::string recovered = status();
  require(recovered.find("\"ready\":true") != std::string::npos &&
              recovered.find("\"peak_bytes\":" + std::to_string(24 * kGiB)) !=
                  std::string::npos,
          "historical overage permanently poisoned recovered readiness");

  // Reaching the host reserve is a warning: growth pauses and cache is shed
  // while requests keep running, so the server stays ready. Only the
  // governor's critical verdict marks it not ready.
  governor.hostAvailableBytes = 2 * kGiB;
  governor.pressure = MemoryPressure::Warning;
  governor.hostGrowthAllowed = false;
  require(status().find("\"ready\":true") != std::string::npos,
          "reaching the host reserve under warning marked the server not ready");
  governor.hostAvailableBytes = 1 * kGiB;
  governor.pressure = MemoryPressure::Critical;
  require(status().find("\"ready\":false") != std::string::npos,
          "critical memory pressure was marked ready");
  governor.hostAvailableBytes = 8 * kGiB;
  governor.pressure = MemoryPressure::Normal;
  governor.hostGrowthAllowed = true;
}

void testWarmupStepsReportMeasurementTruth() {
  const EngineMemoryPlan memoryPlan = plan();
  WarmupReport warmup;
  warmup.maximumPrefill = WarmupStepStatus::Complete;
  warmup.prefillRowClasses = WarmupStepStatus::Complete;
  warmup.decodeBatches.fill(WarmupStepStatus::Complete);
  warmup.compositeStateRestore = WarmupStepStatus::Complete;
  MemoryGovernorSnapshot governor;
  governor.hostMeasurementValid = true;
  governor.hostAvailableBytes = 8 * kGiB;
  governor.hostReserveBytes = 2 * kGiB;
  auto status = [&] {
    return statusOf(memoryPlan, {.memoryGovernor = governor}, warmup, audit(memoryPlan));
  };
  require(status().find("\"memory_limited_steps\":[]") != std::string::npos,
          "fully measured warmup listed a memory-limited step");

  struct OptionalStep {
    WarmupStepStatus *state;
    const char *name;
  };
  const OptionalStep optional[] = {
      {&warmup.decodeBatches[1], "decode_b2"},
      {&warmup.decodeBatches[2], "decode_b3"},
      {&warmup.decodeBatches[3], "decode_b4"},
      {&warmup.compositeStateRestore, "composite_state_restore"},
  };
  for (const auto &step : optional) {
    const std::string key = std::string("\"") + step.name + "\":";
    *step.state = WarmupStepStatus::Pending;
    const std::string pending = status();
    require(pending.find(key + "false") != std::string::npos &&
                pending.find("\"memory_limited_steps\":[]") != std::string::npos,
            "unexecuted optional warmup was treated as memory-limited");

    *step.state = WarmupStepStatus::MemoryLimited;
    const std::string limited = status();
    require(limited.find(key + "false") != std::string::npos &&
                limited.find(std::string("\"memory_limited_steps\":[\"") +
                             step.name + "\"]") != std::string::npos,
            "memory-limited warmup was reported as measured or not listed");

    *step.state = WarmupStepStatus::Complete;
    require(status().find(key + "true") != std::string::npos,
            "completed optional warmup was not reported as measured");
  }
  for (const auto &step : optional)
    *step.state = WarmupStepStatus::MemoryLimited;
  const std::string limited = status();
  require(limited.find("\"memory_limited_steps\":[\"decode_b2\",\"decode_b3\","
                       "\"decode_b4\",\"composite_state_restore\"]") !=
                  std::string::npos &&
              limited.find("\"decode_b1\":true") != std::string::npos,
          "single-lane status omitted or mislabeled memory-limited steps");
}

void testMemoryPressureTelemetry() {
  const EngineMemoryPlan memoryPlan = plan();
  MemoryGovernorSnapshot governor;
  governor.limitBytes = 10 * kGiB;
  governor.headroomBytes = 5 * kGiB;
  governor.hostMeasurementValid = true;
  governor.hostAvailableBytes = 2 * kGiB;
  governor.hostReserveBytes = 2 * kGiB;
  governor.pressure = MemoryPressure::Critical;
  governor.hostGrowthAllowed = false;
  auto status = [&] {
    return statusOf(memoryPlan, {.memoryGovernor = governor});
  };
  const std::string hostLimited = status();
  require(hostLimited.find("\"memory_pressure\":\"critical\"") !=
                  std::string::npos &&
              hostLimited.find("\"system_pressure\":\"normal\"") !=
                  std::string::npos &&
              hostLimited.find("\"headroom_bytes\":" + std::to_string(5 * kGiB)) !=
                  std::string::npos &&
              hostLimited.find("\"host_headroom_bytes\":0") != std::string::npos &&
              hostLimited.find("\"growth_allowed\":false") != std::string::npos,
          "host shortage was hidden by unused engine budget or OS Normal");
  governor.systemPressure = MemoryPressure::Warning;
  governor.pressure = MemoryPressure::Warning;
  require(status().find("\"system_pressure\":\"warning\"") != std::string::npos,
          "OS pressure was not exposed independently");
  governor.hostMeasurementValid = false;
  governor.hostAvailableBytes = 0;
  governor.pressure = MemoryPressure::Critical;
  require(status().find("\"host_measurement_valid\":false") != std::string::npos,
          "missing host measurement was reported as a valid zero");
  require(status().find("\"host_telemetry\":null") != std::string::npos,
          "host telemetry macOS did not report was reported as zeros");
}

void testResourceWaitDiagnostics() {
  ResourceWaitSnapshot wait{.memory = 2, .concurrency = 1, .heldBehindRefusal = 4,
                            .restoring = 1, .suspended = 1,
                            .oldestWaitMilliseconds = 1250.0, .draining = true};
  const auto memoryPlan = plan();
  const std::string json = statusOf(memoryPlan, {.resourceWait = wait});
  require(json.find("\"admission\":{\"waiting\":3,\"waiting_memory\":2,"
                    "\"waiting_concurrency\":1,\"held_behind_refusal\":4,\"restoring\":1,"
                    "\"suspended\":1,\"draining\":true,"
                    "\"oldest_wait_ms\":1250},\"loop\":{\"max_tick_ms\":0,\"stall_budget_ms\":30000,") !=
              std::string::npos,
          "resource wait summary is missing or inaccurate");
  const std::string ticked = statusOf(memoryPlan, {.resourceWait = wait, .loopMaxTickMilliseconds = 1843.25});
  require(ticked.find("\"loop\":{\"max_tick_ms\":1843.25,\"stall_budget_ms\":30000,\"tick_host_ms\":{\"p50\":0,"
                      "\"p95\":0,\"p99\":0,\"max\":0,\"total\":0,\"samples\":0}}") != std::string::npos &&
              ticked.find("\"schema_version\":8") != std::string::npos,
          "the loop's longest tick, its stall budget or its ticks' host time is missing, or changed the "
          "status schema");
  // A measurement that is not finite is null, and the rest of the document
  // still reads.
  for (const double unmeasured :
       {std::numeric_limits<double>::quiet_NaN(), std::numeric_limits<double>::infinity()}) {
    const std::string json = statusOf(memoryPlan, {.resourceWait = wait, .loopMaxTickMilliseconds = unmeasured});
    require(json.find("\"loop\":{\"max_tick_ms\":null,\"stall_budget_ms\":30000,") != std::string::npos &&
                json.find(":nan") == std::string::npos && json.find(":-nan") == std::string::npos &&
                json.find(":inf") == std::string::npos && json.find(":-inf") == std::string::npos,
            "a loop tick that is not finite is not null: " + json);
  }
}

// The weights' idle release, null with --idle-release off, whether they are
// released and whether a restore is under way, how often they were written
// back and how often a restore gave up.
void testWeightsStatus() {
  const auto memoryPlan = plan();
  const auto status = [&](WeightsSnapshot weights) {
    return statusOf(memoryPlan, {.weights = weights});
  };
  require(status({600.0, true, false, 2, 1})
                  .find("\"weights\":{\"idle_release_seconds\":600,\"released\":true,"
                        "\"restoring\":false,\"restores\":2,\"restore_failures\":1}") !=
              std::string::npos,
          "the weights' status is missing or inaccurate");
  require(status({600.0, true, true, 2, 1})
                  .find("\"released\":true,\"restoring\":true,") != std::string::npos,
          "a restore under way is missing from the weights' status");
  require(status({1234567.5, false, false, 0}).find("\"idle_release_seconds\":1234567.5,") !=
              std::string::npos,
          "the idle release lost precision");
  require(status({std::numeric_limits<double>::infinity(), false, false, 0})
                  .find("\"weights\":{\"idle_release_seconds\":null,\"released\":false,"
                        "\"restoring\":false,\"restores\":0,\"restore_failures\":0}") !=
              std::string::npos,
          "an idle release that is off is not null");
}

// Streamed routed experts' store (--expert-memory): null without one; with
// one its cap and floor, its live chunks and those at the cap, its shrinks
// and regrows, its live arena, staging, slots, residency, loads, hit rate,
// the latencies of its host steps' round trips, the line of its loads' work
// against their reads (the loads on it, a miss's price, its slope, and a
// load's own work at that price) and its failure. An added field: the
// schema version stays.
void testStreamedExpertsStatus() {
  const auto memoryPlan = plan();
  const auto status = [&](const std::optional<model::ExpertStoreStats> &experts) {
    return statusOf(memoryPlan, {.streamedExperts = experts});
  };
  require(status(std::nullopt).find(",\"streamed_experts\":null,") != std::string::npos,
          "a model without streamed experts does not report null");
  model::ExpertStoreStats experts{.capBytes = 18602770432,
                                  .floorBytes = 15837691904,
                                  .capChunks = 4,
                                  .chunks = 3,
                                  .arenaBytes = 17179869184,
                                  .stagingBytes = 452984832,
                                  .slots = 8192,
                                  .experts = 25088,
                                  .resident = 8000,
                                  .shrinks = 2,
                                  .regrows = 1};
  experts.uses[1] = {.loads = 480,
                     .routed = 4000,
                     .read = 1000,
                     .prefetched = 600,
                     .readAhead = 900,
                     .readBytes = 1973000000,
                     .pickup = {.count = 500, .totalMilliseconds = 11.5, .maximumMilliseconds = 0.09,
                                .p50Milliseconds = 0.032, .p95Milliseconds = 0.032, .p99Milliseconds = 0.064},
                     .work = {.count = 500, .totalMilliseconds = 240, .maximumMilliseconds = 9.5,
                              .p50Milliseconds = 0.512, .p95Milliseconds = 2.048, .p99Milliseconds = 8.192},
                     .resume = {.count = 500, .totalMilliseconds = 48.5, .maximumMilliseconds = 12.5,
                                .p50Milliseconds = 0.128, .p95Milliseconds = 0.128, .p99Milliseconds = 16.384}};
  experts.failure = "injected";
  const std::string none = "{\"p50\":0,\"p95\":0,\"p99\":0,\"max\":0,\"total\":0,\"samples\":0}";
  require(status(experts).find(
              "\"streamed_experts\":{\"cap_bytes\":18602770432,\"floor_bytes\":15837691904,\"chunks\":3,"
              "\"cap_chunks\":4,\"shrinks\":2,\"regrows\":1,\"arena_bytes\":17179869184,"
              "\"staging_bytes\":452984832,\"slots\":8192,"
              "\"experts\":25088,\"resident\":8000,\"prefill\":{\"loads\":0,\"routed\":0,\"read\":0,\"prefetched\":0,"
              "\"read_ahead\":0,\"hit_rate\":0,\"read_bytes\":0,\"host_steps\":{\"pickup_ms\":" +
              none + ",\"work_ms\":" + none + ",\"resume_ms\":" + none +
              "}},"
              "\"decode\":{\"loads\":480,\"routed\":4000,\"read\":1000,\"prefetched\":600,"
              "\"read_ahead\":900,\"hit_rate\":0.75,\"read_bytes\":1973000000,\"host_steps\":"
              "{\"pickup_ms\":{\"p50\":0.032,\"p95\":0.032,\"p99\":0.064,\"max\":0.09,\"total\":11.5,"
              "\"samples\":500},\"work_ms\":{\"p50\":0.512,\"p95\":2.048,\"p99\":8.192,\"max\":9.5,"
              "\"total\":240,\"samples\":500},\"resume_ms\":{\"p50\":0.128,\"p95\":0.128,\"p99\":16.384,"
              "\"max\":12.5,\"total\":48.5,\"samples\":500}}},\"failure\":\"injected\"}") != std::string::npos,
          "streamed experts' status differs");
  // Both uses' reads count among the weights' reads beside the SSD cache's.
  experts.uses[0].readBytes = 27000;
  require(status(experts).find("\"weights_read_bytes\":1973027000,") != std::string::npos,
          "the streamed experts' reads are not the disk's weights_read_bytes");
}

// A target whose KV can spill reports what spilling does under kv_spill,
// and each active request's kv_mode; one whose KV stays in memory reports
// neither, as before (its plan's kv_spill is null). The pages that hold only their
// index are the pool's pages of that form in use, each a spilled block's,
// which a request holds as the cache does: counted once. An added section:
// the schema version stays.
void testKvSpillStatus() {
  engine::EngineSnapshot engine;
  engine.activeRequests = {{.id = 7, .phase = engine::Phase::Decode, .promptTokens = 4096, .maxNewTokens = 256},
                           {.id = 9,
                            .phase = engine::Phase::Decode,
                            .promptTokens = 1'000'000,
                            .promptProcessed = 1'000'000,
                            .maxNewTokens = 512,
                            .kvMode = engine::KvMode::Spill}};
  // That one spilled, 7 others did after they converted, the quota bounded
  // the output of 6, 4 of them converted, and 5 ended at that bound, 2 of
  // them converted; one was refused for want of quota, and another start
  // waits for it. The counts differ, so one reported under another's key
  // fails.
  engine.spill = {.spill = 1,
                  .resident = 3,
                  .converted = 7,
                  .bounded = 6,
                  .lengthEnds = 5,
                  .convertedBounded = 4,
                  .convertedLengthEnds = 2,
                  .refusedQuota = 1};
  // 31,250 of its pages hold only their index, of 24 KiB, and a free extent of
  // them is the runway.
  engine.resources.pool.index = {.pagesAllocated = 31'506,
                                 .pagesFree = 256,
                                 .pagesActive = 31'250,
                                 .pagesPrefix = 31'250,
                                 .allocatedBytes = 31'506 * 24'576ULL};
  ResourceWaitSnapshot wait;
  wait.diskQuota = 1;
  StatusSample::KvSpill spill;
  spill.cache = {.spilledPages = 31'250,
                 .spilledBytes = 13'312'000'000,
                 .writeThroughPages = 31'250,
                 .writeThroughBytes = 13'312'000'000,
                 .writeThroughInFlight = 3,
                 .spillMoves = 31'250,
                 .releases = 3,
                 .releasedPages = 1'536,
                 .indexRestores = 12,
                 .wholeRestores = 2,
                 .restore = {.count = 2, .totalMilliseconds = 1.5, .maximumMilliseconds = 1, .p50Milliseconds = 0.5,
                             .p95Milliseconds = 1, .p99Milliseconds = 1},
                 .activeLimitBytes = 32 * kGiB,
                 .heldBytes = 13'312'000'000,
                 .committedBytes = 55'000'000};
  spill.blockCache = model::KvBlockCacheStats{.bytes = 408'944'640,
                                              .targetBytes = 408'944'640,
                                              .floorBytes = 408'944'640,
                                              .slotsPerLayer = 8'192,
                                              .lanes = 1,
                                              .reads = {.resolves = 24,
                                                        .entries = 98'304,
                                                        .paged = 1'024,
                                                        .hits = 60'000,
                                                        .misses = 37'280,
                                                        .ghostHits = 512,
                                                        .readBytes = 310'000'000}};
  // Two commands read 24 layers' history in 5 s.
  spill.historyStream = model::KvHistoryStreamStats{
      .commands = 2,
      .layers = 24,
      .pages = 750'000,
      .bytes = 24'960'000'000,
      .stagingBytes = 1'056'440'320,
      .buffers = 2,
      .read = {.count = 24, .totalMilliseconds = 5'000, .maximumMilliseconds = 250, .p50Milliseconds = 262.144,
               .p95Milliseconds = 262.144, .p99Milliseconds = 262.144}};
  const auto status = [&](const EngineMemoryPlan &memoryPlan, const std::optional<StatusSample::KvSpill> &kvSpill) {
    return statusOf(memoryPlan, {.engine = engine, .resourceWait = wait, .kvSpill = kvSpill});
  };
  const std::string resident = status(plan(), std::nullopt);
  const size_t planned = resident.find("\"kv_spill\":null");
  require(planned < resident.find("\"memory_actual\"") &&
              resident.find("\"kv_spill\"", planned + 1) == std::string::npos &&
              resident.find("\"kv_mode\"") == std::string::npos,
          "a target whose KV stays in memory reported spilling");
  const std::string json = status(plan(test::sparseKvLayout()), spill);
  require(json.find("\"id\":7,") < json.find("\"kv_mode\":\"resident\"") &&
              json.find("\"id\":9,") < json.find("\"kv_mode\":\"spill\""),
          "the active requests' KV modes are missing");
  const std::string none = "{\"p50\":0,\"p95\":0,\"p99\":0,\"max\":0,\"total\":0,\"samples\":0}";
  const std::string expected =
      "\"kv_spill\":{\"requests\":{\"spill\":1,\"resident\":3,\"converted\":7,\"bounded\":6,\"length_ends\":5,"
      "\"converted_bounded\":4,\"converted_length_ends\":2,\"refused\":{\"quota\":1,\"write_budget\":0,"
      "\"closed\":0},\"waiting_quota\":1},\"pages\":{\"index\":31250,"
      "\"index_bytes\":768000000,\"spilled\":31250,\"spilled_bytes\":13312000000},\"write_through\":{\"pages\":31250,"
      "\"bytes\":13312000000,\"in_flight\":3,\"failures\":0,\"paused\":false},\"spill_moves\":31250,\"unspills\":0,"
      "\"releases\":3,\"released_pages\":1536,\"rewrites\":0,\"restores\":{\"index_pages\":12,\"whole_pages\":2,"
      "\"ms\":{\"p50\":0.5,\"p95\":1,\"p99\":1,\"max\":1,\"total\":1.5,\"samples\":2}},\"quota\":"
      "{\"active_limit_bytes\":34359738368,\"held_bytes\":13312000000,\"committed_bytes\":55000000,"
      "\"revoked\":0},\"index_runway_bytes\":6291456,\"block_cache\":"
      "{\"bytes\":408944640,\"target_bytes\":408944640,\"floor_bytes\":408944640,\"slots_per_layer\":8192,\"lanes\":1,"
      "\"resolves\":24,\"entries\":98304,\"paged\":1024,\"hits\":60000,\"read\":37280,\"hit_rate\":0.6167763158,"
      "\"ghost_hits\":512,\"read_bytes\":310000000,\"read_failures\":0,\"resolve_ms\":" +
      none + ",\"read_ms\":" + none + ",\"host_steps\":{\"pickup_ms\":" + none + ",\"work_ms\":" + none +
      ",\"resume_ms\":" + none +
      "}},\"history_stream\":{\"commands\":2,\"layers\":24,\"pages\":750000,"
      "\"bytes\":24960000000,\"staging_bytes\":1056440320,\"buffers\":2,\"read_ms\":{\"p50\":262.144,"
      "\"p95\":262.144,\"p99\":262.144,\"max\":250,\"total\":5000,\"samples\":24},\"wait_ms\":" +
      none + "}}";
  require(json.find(expected) != std::string::npos, "the spilling target's kv_spill differs:\n" + json);
  // The spilled K/V the block cache and the history stream read is part of the SSD cache's reads.
  require(json.find("\"spilled_kv_read_bytes\":25270000000,") != std::string::npos,
          "the spilled K/V reads are not the disk's spilled_kv_read_bytes:\n" + json);
}

// A windowed target's KV reports its window under kv.window: the pages a
// window keeps Full, whether the pages past every window give up their
// windowed layers' K/V, the pool's Full and Slim pages in use and the Slim
// pages' bytes, the blocks states' tails pin, and the pages trimmed, the
// blocks that took the page of a writer that computed them again and the
// states refused a tail that was not Full. Another target reports none. An
// added field: the schema version stays.
void testKvWindowStatus() {
  engine::EngineSnapshot engine;
  engine.resources.pool = {.pagesAllocated = 1024, .pagesFree = 124, .pagesActive = 300, .pagesPrefix = 700};
  engine.resources.pool.slim = {.pagesAllocated = 768, .pagesFree = 68, .allocatedBytes = 768 * 473'088ULL};
  const auto status = [&] {
    return statusOf(plan(), {.engine = engine});
  };
  require(status().find("\"window_pages\"") == std::string::npos, "a target without a window reported one");
  engine.resources.window = engine::KvWindowSnapshot{
      .windowPages = 16, .trim = true, .pinnedBlocks = 48, .trimmedPages = 9000, .upgrades = 3, .refusedStates = 1};
  require(status().find("\"window\":{\"window_pages\":16,\"trim\":true,\"full_pages\":200,\"slim_pages\":700,"
                        "\"slim_bytes\":363331584,\"pinned_blocks\":48,\"trimmed_pages\":9000,\"upgrades\":3,"
                        "\"refused_states\":1}") != std::string::npos,
          "a windowed target's kv.window differs:\n" + status());
}

// A streamed table's store (--ple-memory): null without one; with one its
// memory, per use its stages, rows, hit rate and stage latencies, its reads,
// prefetches and failure. An added field: the schema version stays.
void testStreamedTableStatus() {
  const auto memoryPlan = plan();
  const auto status = [&](const std::optional<model::SparseRowStats> &table) {
    return statusOf(memoryPlan, {.streamedTable = table});
  };
  require(status(std::nullopt).find(",\"streamed_table\":null,") != std::string::npos,
          "a model without a streamed table does not report null");
  model::SparseRowStats table;
  table.table = "per_layer_token_embd.weight";
  table.tableBytes = 28800138240;
  table.cacheBytes = 2147483648;
  table.cacheCapacityRows = 18000000;
  table.cachedRows = 1200;
  table.uses[1] = {10, 1280, 1000, 750, 250, {10, 12.5, 3.25, 1.024, 2.048, 4.096}};
  table.readBytes = 22500;
  table.prefetchRequestedRows = 32768;
  table.prefetchReadRows = 30000;
  table.poisoned = true;
  table.failure = "injected";
  const std::string json = status(table);
  require(json.find("\"streamed_table\":{\"table\":\"per_layer_token_embd.weight\",\"table_bytes\":28800138240,"
                    "\"cache_bytes\":2147483648,\"cache_capacity_rows\":18000000,\"cached_rows\":1200,"
                    "\"evictions\":0,\"prefill\":{\"stages\":0,") != std::string::npos &&
              json.find("\"decode\":{\"stages\":10,\"requested_rows\":1280,\"unique_rows\":1000,"
                        "\"hit_rows\":750,\"read_rows\":250,\"hit_rate\":0.75,\"stage_ms\":{\"p50\":1.024,"
                        "\"p95\":2.048,\"p99\":4.096,\"max\":3.25,\"total\":12.5,\"samples\":10}}") !=
                  std::string::npos &&
              json.find("\"read_errors\":0,\"read_ms\":{\"p50\":0,\"p95\":0,\"p99\":0,\"max\":0,\"total\":0,"
                        "\"samples\":0},\"prefetch_requested_rows\":32768,") != std::string::npos &&
              json.find("\"prefetch_read_rows\":30000,\"prefetch_dropped_rows\":0,\"poisoned\":true,"
                        "\"failure\":\"injected\"}") != std::string::npos &&
              json.find("\"schema_version\":8,") != std::string::npos &&
              json.find("\"weights_read_bytes\":22500,") != std::string::npos,
          "the streamed table's status is missing or inaccurate");
}

// The prefill FFN's Neural Engine split: off with the start's reason and no
// share, serving with the start's, stopped with why, and what it ran beside
// the chunks the GPU ran again.
void testAneFfnStatus() {
  const auto memoryPlan = plan();
  const auto status = [&](const AneFfnSnapshot &split, uint64_t reruns) {
    model::ModelTelemetry telemetry;
    telemetry.aneFfnReruns = reruns;
    return statusOf(memoryPlan, {.telemetry = telemetry, .aneFfn = split});
  };
  require(status({.reason = "as given"}, 0)
                  .find("\"ane_ffn\":{\"state\":\"off\",\"share\":0,\"minimum_rows\":0,"
                        "\"reason\":\"as given\",\"split_commands\":0,\"reruns\":0,\"ane_ms\":0,"
                        "\"evaluations\":0},\"kv\":") != std::string::npos,
          "a split the start left off is missing or inaccurate");
  require(status({AneFfnSnapshot::State::Split, "at share 0.41 for chunks of 640 rows or more", 0.41, 640, 3,
                  192, 1234.5},
                 0)
                  .find("\"ane_ffn\":{\"state\":\"split\",\"share\":0.41,\"minimum_rows\":640,"
                        "\"reason\":\"at share 0.41 for chunks of 640 rows or more\",\"split_commands\":3,"
                        "\"reruns\":0,\"ane_ms\":1234.5,\"evaluations\":192}") != std::string::npos,
          "a split that serves is missing or inaccurate");
  require(status({AneFfnSnapshot::State::Stopped,
                  "losing to the GPU alone (19.4 ms on the Neural Engine per 2048-row layer against 19.0 ms "
                  "on the GPU alone)",
                  0.26, 1037, 8, 512, 9932.8},
                 0)
                  .find("\"state\":\"stopped\",\"share\":0.26,\"minimum_rows\":1037,\"reason\":\"losing "
                        "to the GPU alone (19.4 ms on the Neural Engine per 2048-row layer against 19.0 ms on the "
                        "GPU alone)\",\"split_commands\":8,\"reruns\":0,\"ane_ms\":9932.8,"
                        "\"evaluations\":512}") != std::string::npos,
          "a split the breaker stopped is missing or inaccurate");
  require(status({AneFfnSnapshot::State::Stopped, "an evaluation failed", 0.26, 1037, 2, 128, 100.0}, 1)
                  .find("\"reason\":\"an evaluation failed\",\"split_commands\":2,\"reruns\":1,") !=
              std::string::npos,
          "a split that failed lost its rerun");
}

// The thermal state beside the memory pressure, in each of its spellings; a
// hot Mac serves slower but stays ready.
void testThermalStateStatus() {
  const auto memoryPlan = plan();
  const auto status = [&](ThermalState state) {
    return statusOf(memoryPlan, {.thermalState = state});
  };
  for (const auto &[state, name] :
       {std::pair{ThermalState::Nominal, "nominal"}, std::pair{ThermalState::Fair, "fair"},
        std::pair{ThermalState::Serious, "serious"},
        std::pair{ThermalState::Critical, "critical"}}) {
    const std::string json = status(state);
    require(json.find("\"memory_pressure\":\"normal\",\"thermal_state\":\"" +
                      std::string(name) + "\",\"admission\":") != std::string::npos,
            std::string("the thermal state ") + name + " is missing or misspelled");
    require(json.find("\"ready\":true") != std::string::npos,
            std::string("the thermal state ") + name + " made the engine unready");
  }
}

// The log names the thermal state once per change: a start at nominal says
// nothing, a warm start names its state, and a repeat says nothing.
void testThermalStateTransitions() {
  ThermalStateReporter cool;
  require(cool.update(ThermalState::Nominal).empty() &&
              cool.state() == ThermalState::Nominal,
          "a start at nominal was logged");
  require(cool.update(ThermalState::Fair) == "Thermal state: nominal → fair" &&
              cool.update(ThermalState::Fair).empty() &&
              cool.update(ThermalState::Serious) == "Thermal state: fair → serious" &&
              cool.update(ThermalState::Nominal) == "Thermal state: serious → nominal" &&
              cool.state() == ThermalState::Nominal,
          "a thermal transition was not logged once");
  ThermalStateReporter warm;
  require(warm.state() == ThermalState::Nominal &&
              warm.update(ThermalState::Serious) == "Thermal state: serious" &&
              warm.state() == ThermalState::Serious &&
              warm.update(ThermalState::Serious).empty(),
          "a warm start was not logged once");
}

// The server reads the runtime's stderr from a pipe, which, once full, keeps a
// write whole only up to PIPE_BUF (512 bytes on macOS): 8 threads write lines
// of 2 KiB at once while the reader drains the pipe 256 bytes at a time, and
// every line arrives whole.
void testStderrLinesStayWhole() {
  int ends[2];
  require(::pipe(ends) == 0, "no pipe");
  const int saved = ::dup(STDERR_FILENO);
  ::dup2(ends[1], STDERR_FILENO);
  ::close(ends[1]);
  std::string received;
  std::thread reader([&] {
    char chunk[256];
    for (ssize_t got; (got = ::read(ends[0], chunk, sizeof chunk)) > 0;) {
      received.append(chunk, static_cast<size_t>(got));
      std::this_thread::sleep_for(std::chrono::microseconds(50));
    }
  });
  std::vector<std::thread> writers;
  for (int writer = 0; writer < 8; ++writer)
    writers.emplace_back([writer] {
      for (int line = 0; line < 50; ++line)
        writeStderrLine("writer " + std::to_string(writer) + " line " +
                        std::to_string(line) + ' ' + std::string(2048, char('a' + writer)));
    });
  for (std::thread &writer : writers)
    writer.join();
  // The pipe's last write end closes: the reader reads to its end.
  ::dup2(saved, STDERR_FILENO);
  ::close(saved);
  reader.join();
  ::close(ends[0]);
  std::istringstream lines(received);
  const std::regex head("writer ([0-7]) line [0-9]+ ");
  int count = 0;
  for (std::string line; std::getline(lines, line); ++count) {
    std::smatch parts;
    require(std::regex_search(line, parts, head, std::regex_constants::match_continuous) &&
                line.substr(parts.length(0)) ==
                    std::string(2048, char('a' + std::stoi(parts[1].str()))),
            "a stderr line was broken");
  }
  require(count == 8 * 50, "stderr lines were lost or merged");
}

// A notice carries the time first, as the server's console lines do, and
// stays on its line: an exception message's newline becomes a space.
void testNoticesCarryTheTime() {
  const std::string notice = capturedStderr([] {
    logLine("Weights restored in ", std::fixed, std::setprecision(2), 1.5,
            " s (first line\nsecond line)");
  });
  require(std::regex_match(notice,
                           std::regex("[0-9]{2}:[0-9]{2}:[0-9]{2} Weights restored in "
                                      "1\\.50 s \\(first line second line\\)\n")),
          "a notice did not carry the time on one line: " + notice);
}

// ---------------------------------------------------------------------------
// Status while the model-bound stratum is absent (FR-019 partial). The
// residency-absent observation seam is driven directly: no Engine-less runtime
// exists before T024, and the model-less field shape's wire contract (the server
// codec, the golden document and the Python reading) is T037's, so nothing
// here claims a suspended lifecycle has already been served. What is proven is
// that the observation states the physical ownership it was given, keeps the
// retained graph's own measurements, and invents no live model reading.
// ---------------------------------------------------------------------------

// A lifecycle the runtime can hold while its model is resident: the label and
// the context it resolved. A status document may not widen what it attests.
LifecycleStatusSnapshot liveLifecycle(uint32_t effectiveContext,
                                      bool inferenceReady = false) {
  LifecycleStatusSnapshot lifecycle;
  lifecycle.power = LifecyclePower::AC;
  lifecycle.state = inferenceReady ? LifecycleState::Ready
                                   : LifecycleState::Recovering;
  lifecycle.revision = 4;
  lifecycle.controlReady = true;
  lifecycle.inferenceReady = inferenceReady;
  lifecycle.modelResident = true;
  lifecycle.configuredContextCeiling = 131072;
  lifecycle.effectiveContextTokens = effectiveContext;
  return lifecycle;
}

// Every field of two resource snapshots, for the passivity checks below.
bool sameResources(const ResourceSnapshot &left, const ResourceSnapshot &right) {
  const auto &l = left.lifecycle;
  const auto &r = right.lifecycle;
  return l.power == r.power && l.state == r.state && l.revision == r.revision &&
         l.controlReady == r.controlReady && l.inferenceReady == r.inferenceReady &&
         l.modelResident == r.modelResident &&
         l.configuredContextCeiling == r.configuredContextCeiling &&
         l.effectiveContextTokens == r.effectiveContextTokens &&
         l.lastError == r.lastError &&
         left.backendAllocatedBytes == right.backendAllocatedBytes &&
         left.modelPackageResident == right.modelPackageResident &&
         left.modelPackageResidentBytes == right.modelPackageResidentBytes &&
         left.runtimeResident == right.runtimeResident &&
         left.runtimeResidentBytes == right.runtimeResidentBytes &&
         left.retainedCacheBytes == right.retainedCacheBytes &&
         left.retainedKvBytes == right.retainedKvBytes &&
         left.retainedStateBytes == right.retainedStateBytes &&
         left.modelTelemetryAvailable == right.modelTelemetryAvailable;
}

// A model-less snapshot describes an ownership state, so the vocabulary of
// the snapshot must fail closed on every claim it cannot support: an unknown
// power can never authorize inference, a model-less lifecycle can never carry
// live model telemetry, and residency of the runtime cannot be claimed without
// the package its runtime sits on.
void testDetachedLifecycleValues() {
  LifecycleStatusSnapshot status;
  status.power = LifecyclePower::Unknown;
  status.state = LifecycleState::RecoveryFailed;
  status.revision = 7;
  status.controlReady = true;
  status.configuredContextCeiling = 131072;
  require(validLifecycleStatus(status),
          "unknown power must remain representable while failing closed");
  require(!status.inferenceReady && !status.effectiveContextTokens,
          "model-less lifecycle status advertised inference context/readiness");
  require(std::string(lifecyclePowerName(status.power)) == "unknown" &&
              std::string(lifecycleStateName(status.state)) ==
                  "recovery_failed",
          "detached lifecycle enum serialization changed its wire names");
  for (LifecyclePower power : {LifecyclePower::Unknown, LifecyclePower::AC,
                               LifecyclePower::Battery})
    require(validLifecyclePower(power), "legal lifecycle power was rejected");
  for (LifecycleState state : {
           LifecycleState::Ready, LifecycleState::Draining,
           LifecycleState::Suspended, LifecycleState::Recovering,
           LifecycleState::RecoveryFailed, LifecycleState::Shutdown})
    require(validLifecycleState(state), "legal lifecycle state was rejected");
  require(!validLifecyclePower(static_cast<LifecyclePower>(255)) &&
              !validLifecycleState(static_cast<LifecycleState>(255)),
          "unknown lifecycle enum value was accepted");

  status.power = LifecyclePower::AC;
  status.state = LifecycleState::Ready;
  status.inferenceReady = true;
  status.modelResident = true;
  status.effectiveContextTokens = 102400;
  require(validLifecycleStatus(status), "valid serving lifecycle was rejected");

  auto unsafeContext = status;
  unsafeContext.effectiveContextTokens = status.configuredContextCeiling + 1;
  require(!validLifecycleStatus(unsafeContext),
          "effective context above configured ceiling was accepted");
  auto unreadyUnknownPower = status;
  unreadyUnknownPower.power = LifecyclePower::Unknown;
  require(!validLifecycleStatus(unreadyUnknownPower),
          "unknown power source authorized inference readiness");
  auto missingContext = status;
  missingContext.effectiveContextTokens.reset();
  require(!validLifecycleStatus(missingContext),
          "inference readiness without effective context was accepted");
  auto readyButClosed = status;
  readyButClosed.inferenceReady = false;
  require(!validLifecycleStatus(readyButClosed),
          "ready lifecycle state was accepted with admission closed");
  auto invalidState = status;
  invalidState.state = static_cast<LifecycleState>(255);
  require(!validLifecycleStatus(invalidState),
          "unknown lifecycle state was accepted");

  ResourceSnapshot modelLess;
  modelLess.lifecycle = LifecycleStatusSnapshot{
      .power = LifecyclePower::Battery,
      .state = LifecycleState::Suspended,
      .revision = 8,
      .controlReady = true,
      .inferenceReady = false,
      .modelResident = false,
      .configuredContextCeiling = 131072,
  };
  modelLess.backendAllocatedBytes = 4096;
  modelLess.retainedCacheBytes = 2048;
  modelLess.retainedKvBytes = 1024;
  modelLess.retainedStateBytes = 512;
  require(validResourceSnapshot(modelLess),
          "model-less retained resource snapshot was rejected");
  require(!modelLess.modelTelemetryAvailable &&
              !modelLess.modelPackageResident && !modelLess.runtimeResident,
          "model-less snapshot retained residency telemetry");
  auto staleTelemetry = modelLess;
  staleTelemetry.modelTelemetryAvailable = true;
  require(!validResourceSnapshot(staleTelemetry),
          "model-less snapshot advertised stale model telemetry");

  auto recovering = modelLess;
  recovering.lifecycle.state = LifecycleState::Recovering;
  recovering.modelPackageResident = true;
  recovering.modelPackageResidentBytes = 8192;
  require(validResourceSnapshot(recovering),
          "private recovery package allocation was treated as published residency");
  require(!recovering.lifecycle.modelResident &&
              !recovering.lifecycle.inferenceReady &&
              !recovering.modelTelemetryAvailable,
          "private recovery candidate appeared as published/live telemetry");

  recovering.runtimeResident = true;
  recovering.runtimeResidentBytes = 4096;
  require(validResourceSnapshot(recovering),
          "private recovery runtime allocation was rejected before publication");

  auto runtimeWithoutPackage = recovering;
  runtimeWithoutPackage.modelPackageResident = false;
  runtimeWithoutPackage.modelPackageResidentBytes.reset();
  require(!validResourceSnapshot(runtimeWithoutPackage),
          "runtime residency without its package dependency was accepted");

  auto publishedWithoutRuntime = recovering;
  publishedWithoutRuntime.lifecycle.state = LifecycleState::Ready;
  publishedWithoutRuntime.lifecycle.power = LifecyclePower::AC;
  publishedWithoutRuntime.lifecycle.inferenceReady = true;
  publishedWithoutRuntime.lifecycle.modelResident = true;
  publishedWithoutRuntime.lifecycle.effectiveContextTokens = 102400;
  publishedWithoutRuntime.runtimeResident = false;
  publishedWithoutRuntime.runtimeResidentBytes.reset();
  publishedWithoutRuntime.modelTelemetryAvailable = true;
  require(!validResourceSnapshot(publishedWithoutRuntime),
          "published model residency without package/runtime was accepted");

  modelLess.lifecycle.effectiveContextTokens = 102400;
  require(validResourceSnapshot(modelLess),
          "resolved effective context was forgotten while model-less");
  require(!modelLess.lifecycle.inferenceReady &&
              !modelLess.lifecycle.modelResident &&
              !modelLess.modelTelemetryAvailable,
          "retained detached effective context implied published residency");

  auto unsafeDetachedContext = modelLess;
  unsafeDetachedContext.lifecycle.effectiveContextTokens =
      unsafeDetachedContext.lifecycle.configuredContextCeiling + 1;
  require(!validResourceSnapshot(unsafeDetachedContext),
          "model-less effective context above its configured ceiling was accepted");
}

// Control readiness survives the model going away, and is not inference.
void testControlReadyStatusCanBeModelLess() {
  ResourceSnapshot snapshot;
  snapshot.lifecycle = LifecycleStatusSnapshot{
      .power = LifecyclePower::Battery,
      .state = LifecycleState::Suspended,
      .revision = 9,
      .controlReady = true,
      .inferenceReady = false,
      .modelResident = false,
      .configuredContextCeiling = 131072,
  };
  snapshot.backendAllocatedBytes = 4096;
  snapshot.retainedCacheBytes = 2048;
  require(validResourceSnapshot(snapshot) &&
              snapshot.lifecycle.controlReady &&
              !snapshot.lifecycle.inferenceReady &&
              !snapshot.lifecycle.modelResident &&
              !snapshot.lifecycle.effectiveContextTokens &&
              !snapshot.modelTelemetryAvailable,
          "model-less lifecycle status conflated control and inference readiness");
}

// A Battery-suspended graph keeps what the retained stratum measured: the
// backend's own allocation, the cache, KV and state bytes, the context a
// start resolved, the loop's metrics and admission. Model-scoped sections read
// null, which is this schema's spelling of "not measured here": no live model
// memory, ANE split, streamed store, weights or Engine scheduler is invented
// from what the start once reported.
void testDetachedStatusKeepsRetainedMeasurements() {
  ResourceSnapshot resources;
  resources.lifecycle.power = LifecyclePower::Battery;
  resources.lifecycle.state = LifecycleState::Suspended;
  resources.lifecycle.revision = 19;
  resources.lifecycle.observationSequence = 27;
  resources.lifecycle.controlReady = true;
  resources.lifecycle.configuredContextCeiling = 131072;
  resources.lifecycle.effectiveContextTokens = 65536;
  resources.backendAllocatedBytes = 4 * kGiB;
  resources.retainedCacheBytes = 2048;
  resources.retainedKvBytes = 1024;
  resources.retainedStateBytes = 512;

  RuntimeMetricsSnapshot metrics;
  metrics.prefillInputTokens = 77;
  metrics.decodeOutputTokens = 9;
  metrics.capacityFailures = 2;
  metrics.decodeCycleMilliseconds = 3.5;
  metrics.ttftP95Milliseconds = 12.5;
  metrics.currentDecodeBatch = {true, 3, 0, 4, 21, 15, 1.5, 2666.0};
  const ResourceWaitSnapshot waits{.memory = 1, .concurrency = 2,
                                   .heldBehindRefusal = 4, .restoring = 1,
                                   .suspended = 1, .oldestWaitMilliseconds = 250.0,
                                   .draining = true};
  const std::string status =
      runtimeStatusJson(resources, metrics, MemoryPressure::Warning,
                        "weights released for Battery", waits);
  require(status.find("\"ready\":false") != std::string::npos &&
              status.find("\"control_ready\":true") != std::string::npos &&
              status.find("\"inference_ready\":false") != std::string::npos &&
              status.find("\"state\":\"suspended\"") != std::string::npos &&
              status.find("\"model_resident\":false") != std::string::npos &&
              status.find("\"inference_ready\":true") == std::string::npos &&
              status.find("\"power\":\"battery\"") != std::string::npos &&
              status.find("\"revision\":19,\"observation_sequence\":27") != std::string::npos,
          "detached status did not distinguish control and inference readiness");
  // The ceiling and the context actually resolved are the only context
  // numbers this document may carry; it advertises no serving engine's limit.
  require(status.find("\"maximum_context_tokens\":null") != std::string::npos &&
              status.find("\"configured_context_ceiling\":131072") !=
                  std::string::npos &&
              status.find("\"effective_context_tokens\":65536") !=
                  std::string::npos &&
              status.find("\"failure_reason\":\"weights released for Battery\"") !=
                  std::string::npos,
          "detached status lost static context or lifecycle diagnostics");
  require(status.find("\"backend_allocated_bytes\":" + std::to_string(4 * kGiB)) !=
                  std::string::npos &&
              status.find("\"model_package_resident\":false,\"model_package_resident_bytes\":null") !=
                  std::string::npos &&
              status.find("\"runtime_resident\":false,\"runtime_resident_bytes\":null") !=
                  std::string::npos &&
              status.find("\"retained_cache_bytes\":2048,\"retained_kv_bytes\":1024,"
                          "\"retained_state_bytes\":512,\"model_telemetry_available\":false}") !=
                  std::string::npos,
          "detached status lost the retained graph's own measurements or claimed "
          "a residency it does not hold");
  require(status.find("\"memory_pressure\":\"warning\"") != std::string::npos &&
              status.find("\"admission\":{\"waiting\":3,\"waiting_memory\":1,"
                          "\"waiting_concurrency\":2,\"held_behind_refusal\":4,\"restoring\":1,"
                          "\"suspended\":1,\"draining\":true,\"oldest_wait_ms\":250}") !=
                  std::string::npos,
          "detached status lost the pressure or admission the loop still measures");
  require(status.find("\"prefill_input_tokens\":77") != std::string::npos &&
              status.find("\"decode_output_tokens\":9") != std::string::npos &&
              status.find("\"decode_cycle_ms\":3.5") != std::string::npos &&
              status.find("\"capacity_failures\":2") != std::string::npos &&
              status.find("\"ttft_ms\":{\"p50\":0,\"p95\":12.5,\"samples\":0}") !=
                  std::string::npos &&
              status.find("\"current_decode_batch\":{\"valid\":true,\"width\":3,") !=
                  std::string::npos,
          "detached status did not serve the loop's own metrics");
  // Nothing scoped to a loaded model or an Engine: null, never a zero this
  // observation did not take, and never the start's cached reading either.
  require(status.find("\"memory_plan\":null") != std::string::npos &&
              status.find("\"memory_actual\":null") != std::string::npos &&
              status.find("\"memory_governor\":null") != std::string::npos &&
              status.find("\"memory_audit\":null") != std::string::npos &&
              status.find("\"weights\":null") != std::string::npos &&
              status.find("\"streamed_table\":null") != std::string::npos &&
              status.find("\"streamed_experts\":null") != std::string::npos &&
              status.find("\"ane_ffn\":null") != std::string::npos &&
              status.find("\"model_timing\":null") != std::string::npos &&
              status.find("\"scheduler\":null") != std::string::npos &&
              status.find("\"identity\":null") != std::string::npos &&
              status.find("\"kv\":null") != std::string::npos &&
              status.find("\"state\":null") != std::string::npos &&
              status.find("\"disk\":null") != std::string::npos &&
              status.find("\"cache\":null") != std::string::npos &&
              status.find("\"warmup\":null") != std::string::npos &&
              status.find("\"metal\":null") != std::string::npos &&
              status.find("\"requests\":null") != std::string::npos &&
              status.find("\"draft_context\":null") != std::string::npos &&
              status.find("\"constraint_masks\":null") != std::string::npos &&
              status.find("\"images\":null") != std::string::npos,
           "detached status invented a model or Engine section:\n" + status);
  require(status.find("\"schema_version\":8") != std::string::npos &&
              status.find("\"ready\":true") == std::string::npos,
          "detached status changed the status schema or claimed readiness");

  // A retained resource measured at zero stays an observable zero: null is
  // only ever used for the sections residency absence makes unmeasurable.
  resources.retainedCacheBytes = 0;
  resources.retainedKvBytes = 0;
  resources.retainedStateBytes = 0;
  const std::string cleared =
      runtimeStatusJson(resources, metrics, MemoryPressure::Normal, {}, waits);
  require(cleared.find("\"retained_cache_bytes\":0,\"retained_kv_bytes\":0,"
                       "\"retained_state_bytes\":0,\"model_telemetry_available\":false}") !=
              std::string::npos &&
              cleared.find("\"retained_cache_bytes\":null") == std::string::npos &&
              cleared.find("\"streamed_experts\":null") != std::string::npos,
          "a retained measurement of zero was hidden, or an unmeasurable model "
          "section read as a zero");
}

// A snapshot is the only ownership evidence this observation may read; it can
// never be talked into reporting a resident model's live status, and a snapshot
// that misstates its own ownership never reaches a document at all.
void testDetachedStatusRefusesResidencyClaims() {
  const auto resident = [] {
    ResourceSnapshot resources;
    resources.lifecycle = liveLifecycle(65536);
    resources.modelPackageResident = true;
    resources.modelPackageResidentBytes = 8192;
    resources.runtimeResident = true;
    resources.runtimeResidentBytes = 4096;
    resources.modelTelemetryAvailable = true;
    resources.retainedCacheBytes = 2048;
    return resources;
  }();
  require(validResourceSnapshot(resident),
          "the published-residency fixture is meant to be a valid snapshot, one "
          "this observation must refuse rather than serialize");
  rejects([&] { (void)runtimeStatusJson(resident, {}, MemoryPressure::Normal, {}, {}); },
          "cannot report a resident model's live telemetry",
          "the residency-absent status serialized a published model");

  auto serving = resident;
  serving.lifecycle.inferenceReady = true;
  serving.lifecycle.state = LifecycleState::Ready;
  require(validResourceSnapshot(serving),
          "the serving fixture is meant to be a valid snapshot");
  rejects([&] { (void)runtimeStatusJson(serving, {}, MemoryPressure::Normal, {}, {}); },
          "cannot report a resident model's live telemetry",
          "the residency-absent status serialized inference readiness");

  // Absent residency under a label that reads ready: the snapshot itself is
  // what fails, so no document is produced from a lifecycle label alone.
  auto labelled = serving;
  labelled.lifecycle.modelResident = false;
  labelled.lifecycle.state = LifecycleState::Ready;
  labelled.modelTelemetryAvailable = false;
  labelled.modelPackageResident = false;
  labelled.runtimeResident = false;
  labelled.modelPackageResidentBytes.reset();
  labelled.runtimeResidentBytes.reset();
  require(!validLifecycleStatus(labelled.lifecycle),
          "a Ready label without residency was accepted by the vocabulary");
  rejects([&] { (void)runtimeStatusJson(labelled, {}, MemoryPressure::Normal, {}, {}); },
          "needs a valid resource snapshot",
          "a lifecycle label became status without ownership evidence");

  // Stale telemetry beside absent residency: the model's own counters cannot
  // be carried over from an earlier document.
  auto stale = resident;
  stale.lifecycle.modelResident = false;
  require(!validResourceSnapshot(stale),
          "absent residency with previously published model telemetry was accepted");
  rejects([&] { (void)runtimeStatusJson(stale, {}, MemoryPressure::Normal, {}, {}); },
          "needs a valid resource snapshot",
          "stale model telemetry reached a residency-absent document");
}

// Reading status is a read: it repeats byte-for-byte, leaves its inputs
// untouched, notifies nothing and constructs nothing.
void testDetachedStatusIsPassiveAndRepeatable() {
  ResourceSnapshot resources;
  resources.lifecycle.power = LifecyclePower::Battery;
  resources.lifecycle.state = LifecycleState::Draining;
  resources.lifecycle.revision = 3;
  resources.lifecycle.controlReady = true;
  resources.lifecycle.configuredContextCeiling = 131072;
  resources.lifecycle.lastError = "the last restore was refused";
  resources.backendAllocatedBytes = 4096;
  resources.retainedCacheBytes = 2048;
  resources.retainedKvBytes = 1024;
  resources.retainedStateBytes = 512;
  const RuntimeMetricsSnapshot metrics{
      .ttftP50Milliseconds = 1.0,
      .ttftP95Milliseconds = 2.0,
      .ttftSamples = 1,
      .itlP50Milliseconds = 3.0,
      .itlP95Milliseconds = 4.0,
      .itlSamples = 2,
      .prefillInputTokens = 5,
      .prefillWallMilliseconds = 6.0,
      .decodeOutputTokens = 7,
      .decodeWallMilliseconds = 8.0,
      .decodeCycleMilliseconds = 9.0,
      .draftedTokens = 10,
      .acceptedDraftTokens = 11,
      .capacityFailures = 12,
      .metalFailures = 13};
  const std::string first =
      runtimeStatusJson(resources, metrics, MemoryPressure::Warning,
                        "draining", ResourceWaitSnapshot{});
  const std::string second =
      runtimeStatusJson(resources, metrics, MemoryPressure::Warning,
                        "draining", ResourceWaitSnapshot{});
  require(first == second, "status collection is not repeatable");
  const ResourceSnapshot before = resources;
  const RuntimeMetricsSnapshot metricsBefore = metrics;
  const std::string written = capturedStderr([&] {
    for (int pass = 0; pass < 4; ++pass)
      require(runtimeStatusJson(resources, metrics, MemoryPressure::Warning,
                                "draining", ResourceWaitSnapshot{}) == first,
              "status collection changed its own answer");
  });
  require(written.empty(), "status collection wrote to stderr: " + written);
  require(sameResources(before, resources),
          "status collection mutated the ownership snapshot it was given");
  require(metricsBefore.prefillInputTokens == metrics.prefillInputTokens &&
              metricsBefore.decodeOutputTokens == metrics.decodeOutputTokens &&
              metricsBefore.ttftP95Milliseconds == metrics.ttftP95Milliseconds &&
              metricsBefore.capacityFailures == metrics.capacityFailures,
          "status collection mutated the metrics it was given");
  // A refusal is a read too: it changes nothing either.
  auto claiming = resources;
  claiming.lifecycle.modelResident = true;
  claiming.lifecycle.state = LifecycleState::Recovering;
  claiming.modelTelemetryAvailable = true;
  claiming.modelPackageResident = true;
  claiming.modelPackageResidentBytes = 8192;
  claiming.runtimeResident = true;
  claiming.runtimeResidentBytes = 4096;
  require(validResourceSnapshot(claiming),
          "the claiming fixture is meant to be a valid snapshot of a resident "
          "model, which this observation refuses");
  rejects([&] { (void)runtimeStatusJson(claiming, metrics, MemoryPressure::Warning,
                                        "draining", ResourceWaitSnapshot{}); },
          "cannot report a resident model's live telemetry",
          "the refusal did not name the residency it refused");
  const ResourceSnapshot claimingBefore = claiming;
  require(runtimeStatusJson(resources, metrics, MemoryPressure::Warning,
                            "draining", ResourceWaitSnapshot{}) == first &&
              sameResources(claimingBefore, claiming),
          "a refused status left state behind");
}

// A recovering candidate's private allocations are physically resident while
// the model is not published: the document states the snapshot's own
// ownership — booleans and optional byte counts exactly as supplied — while
// publication, inference readiness and model telemetry stay false and every
// model/Engine section stays null. Neither the detached nor the package-only
// shape may gain bytes it was not given.
void testDetachedStatusReportsRecoveryCandidateResidency() {
  const RuntimeMetricsSnapshot metrics;
  const ResourceWaitSnapshot waits;
  auto recovering = [] {
    ResourceSnapshot resources;
    resources.lifecycle.power = LifecyclePower::AC;
    resources.lifecycle.state = LifecycleState::Recovering;
    resources.lifecycle.revision = 11;
    resources.lifecycle.controlReady = true;
    resources.lifecycle.configuredContextCeiling = 131072;
    resources.backendAllocatedBytes = 4096;
    resources.retainedCacheBytes = 2048;
    resources.retainedKvBytes = 1024;
    resources.retainedStateBytes = 512;
    return resources;
  }();

  // 1. Neither package nor runtime: the false/null pair the detached
  // observation has always written.
  require(validResourceSnapshot(recovering) &&
              !recovering.modelPackageResident && !recovering.runtimeResident &&
              !recovering.modelPackageResidentBytes &&
              !recovering.runtimeResidentBytes,
          "the neither-resident recovery fixture is meant to hold no package "
          "or runtime");
  const std::string none =
      runtimeStatusJson(recovering, metrics, MemoryPressure::Normal, {}, waits);
  require(none.find("\"model_package_resident\":false,"
                    "\"model_package_resident_bytes\":null,"
                    "\"runtime_resident\":false,\"runtime_resident_bytes\":null") !=
              std::string::npos,
          "the neither-resident shape lost its false/null pair");

  // 2. The private package, its bytes measured, no runtime yet.
  recovering.modelPackageResident = true;
  recovering.modelPackageResidentBytes = 8192;
  const std::string packageOnly =
      runtimeStatusJson(recovering, metrics, MemoryPressure::Normal, {}, waits);
  require(packageOnly.find("\"model_package_resident\":true,"
                           "\"model_package_resident_bytes\":8192,"
                           "\"runtime_resident\":false,"
                           "\"runtime_resident_bytes\":null") != std::string::npos,
          "a recovery candidate's private package allocation was serialized as "
          "not resident");

  // 3. Package and runtime both allocated privately, one package still
  // measured as no bytes of its own: the optional number, not a fabricated
  // zero.
  recovering.runtimeResident = true;
  recovering.runtimeResidentBytes = 4096;
  const std::string both =
      runtimeStatusJson(recovering, metrics, MemoryPressure::Normal, {}, waits);
  require(both.find("\"model_package_resident\":true,"
                    "\"model_package_resident_bytes\":8192,"
                    "\"runtime_resident\":true,\"runtime_resident_bytes\":4096") !=
              std::string::npos,
          "the recovering candidate's private residency was not reported as "
          "allocated");

  // 4. Booleans and byte counts exactly match the input, including a package
  // that carries no byte measurement beside a runtime that does.
  auto unmeasured = recovering;
  unmeasured.modelPackageResidentBytes.reset();
  const std::string partial =
      runtimeStatusJson(unmeasured, metrics, MemoryPressure::Normal, {}, waits);
  require(partial.find("\"model_package_resident\":true,"
                       "\"model_package_resident_bytes\":null,"
                       "\"runtime_resident\":true,\"runtime_resident_bytes\":4096") !=
              std::string::npos,
          "an unmeasured private package byte count was fabricated or a measured "
          "runtime one hidden");

  // 5. Physical residency is not publication: readiness, telemetry and every
  // model/Engine section stay as an absent-model observation writes them.
  for (const auto &document : {none, packageOnly, both, partial}) {
    require(document.find("\"lifecycle\":{") != std::string::npos &&
                document.find("\"model_resident\":false") != std::string::npos &&
                document.find("\"state\":\"recovering\"") != std::string::npos &&
                document.find("\"ready\":false") != std::string::npos &&
                document.find("\"inference_ready\":false") != std::string::npos &&
                document.find("\"inference_ready\":true") ==
                    std::string::npos &&
                document.find("\"model_telemetry_available\":false") !=
                    std::string::npos &&
                document.find("\"ane_ffn\":null") != std::string::npos &&
                document.find("\"memory_actual\":null") != std::string::npos &&
                document.find("\"weights\":null") != std::string::npos &&
                document.find("\"identity\":null") != std::string::npos &&
                document.find("\"scheduler\":null") != std::string::npos &&
                document.find("\"schema_version\":8") != std::string::npos,
            "a recovery candidate's physical residency was published as live "
            "model status");
  }
  // The candidate's own retained counts still read beside it.
  require(packageOnly.find("\"retained_cache_bytes\":2048,\"retained_kv_bytes\":1024,"
                           "\"retained_state_bytes\":512") != std::string::npos,
          "the recovery document lost the retained graph's measurements");
}

// The same keys must read apart when a resident model measured a zero and when
// the model is gone: an ANE split left Off, weights that read as held and a
// store measured at nothing are all facts a live model leaves behind, and none
// of them is evidence about residency.
void testResidentLifecycleStatus() {
  const auto memoryPlan = plan();
  engine::EngineSnapshot core;
  core.maximumContextTokens = 8192;
  LifecycleStatusSnapshot lifecycle;
  lifecycle.power = LifecyclePower::AC;
  lifecycle.state = LifecycleState::Ready;
  lifecycle.revision = 17;
  lifecycle.observationSequence = 8;
  lifecycle.controlReady = true;
  lifecycle.inferenceReady = true;
  lifecycle.modelResident = true;
  lifecycle.configuredContextCeiling = 16384;
  lifecycle.effectiveContextTokens = 8192;
  bool metalHealthy = true;
  auto render = [&] {
    const RuntimeCacheIdentity identity;
    const WarmupReport warmup;
    const auto memoryAudit = audit(memoryPlan);
    StatusSample sample;
    sample.engine = core;
    sample.lifecycle = lifecycle;
    sample.metalHealthy = metalHealthy;
    return runtimeStatusJson(StatusStart{memoryPlan, identity, warmup, memoryAudit}, sample);
  };
  const auto ready = render();
  require(ready.find("\"ready\":true") != std::string::npos &&
              ready.find("\"maximum_context_tokens\":8192") != std::string::npos &&
              ready.find("\"configured_context_ceiling\":16384") != std::string::npos &&
              ready.find("\"revision\":17,\"observation_sequence\":8") != std::string::npos,
          "resident lifecycle contract lost readiness or ordering");
  const auto rejectContradiction = [&](const char *message) {
    bool rejected = false;
    try {
      (void)render();
    } catch (const std::invalid_argument &error) {
      rejected = std::string_view(error.what()) == "inference-ready status contradicts the live Engine";
    }
    require(rejected, message);
  };
  lifecycle.effectiveContextTokens = 8191;
  rejectContradiction("inference-ready accepted an effective context that differs from the Engine");
  lifecycle.effectiveContextTokens = 8192;
  core.maximumContextTokens = 0;
  rejectContradiction("inference-ready accepted a zero Engine window");
  core.maximumContextTokens = 8192;
  metalHealthy = false;
  rejectContradiction("inference-ready accepted unhealthy Metal");
  metalHealthy = true;
  lifecycle.state = LifecycleState::Draining;
  lifecycle.inferenceReady = false;
  const auto draining = render();
  require(draining.find("\"ready\":false") != std::string::npos &&
              draining.find("\"inference_ready\":false") != std::string::npos,
          "resident draining status authorized inference");
  lifecycle.inferenceReady = true;
  bool rejected = false;
  try { (void)render(); } catch (const std::invalid_argument &) { rejected = true; }
  require(rejected, "invalid resident lifecycle was accepted");
}

void testResidentZerosAndAbsentResidencyReadApart() {
  const auto memoryPlan = plan();
  engine::EngineSnapshot core;
  core.maximumContextTokens = 102400;
  WarmupReport warmup;
  warmup.maximumPrefill = WarmupStepStatus::Complete;
  warmup.decodeBatches.fill(WarmupStepStatus::Complete);
  warmup.compositeStateRestore = WarmupStepStatus::Complete;
  MemoryGovernorSnapshot governor;
  governor.hostMeasurementValid = true;
  governor.hostAvailableBytes = 8 * kGiB;
  governor.hostReserveBytes = 2 * kGiB;
  governor.hostGrowthAllowed = true;
  model::SparseRowStats table;
  table.table = "per_layer_token_embd.weight";
  const model::ExpertStoreStats experts;
  const RuntimeCacheIdentity identity;
  const auto memoryAudit = audit(memoryPlan);
  StatusSample sample;
  sample.engine = core;
  sample.memoryGovernor = governor;
  sample.weights = WeightsSnapshot{600.0, false, false, 0, 0};
  sample.streamedTable = table;
  sample.streamedExperts = experts;
  const std::string live = runtimeStatusJson(StatusStart{memoryPlan, identity, warmup, memoryAudit}, sample);
  require(live.find("\"streamed_table\":{\"table\":\"per_layer_token_embd.weight\",\"table_bytes\":0,") !=
              std::string::npos &&
              live.find("\"streamed_experts\":{\"cap_bytes\":0,\"floor_bytes\":0,") !=
                  std::string::npos,
          "a resident model's measured zeros were serialized as if unmeasurable");
  // A split the start left Off says nothing about residency: the live
  // document keeps every live model section beside it.
  require(live.find("\"ane_ffn\":{\"state\":\"off\"") != std::string::npos &&
              live.find("\"weights\":{\"idle_release_seconds\":600,\"released\":false,") !=
                  std::string::npos &&
              live.find("\"memory_actual\":{\"allocated_bytes\":0,") != std::string::npos &&
              live.find("\"model_timing\":{\"scope\":\"model_lifetime\"") !=
                  std::string::npos &&
              live.find("\"kv\":{\"block_tokens\":32,") != std::string::npos &&
              live.find("\"warmup\":{") != std::string::npos,
          "an ANE outcome of Off was read as proof the model resource is absent");

  ResourceSnapshot absent;
  absent.lifecycle.power = LifecyclePower::Battery;
  absent.lifecycle.state = LifecycleState::Suspended;
  absent.lifecycle.revision = 2;
  absent.lifecycle.controlReady = true;
  absent.lifecycle.configuredContextCeiling = 131072;
  absent.backendAllocatedBytes = 4096;
  absent.retainedCacheBytes = 2048;
  absent.retainedKvBytes = 1024;
  absent.retainedStateBytes = 512;
  const std::string detached =
      runtimeStatusJson(absent, RuntimeMetricsSnapshot{}, MemoryPressure::Normal,
                        {}, ResourceWaitSnapshot{});
  // The same key is null here, an object of measured zeros there: a consumer
  // can tell the model away from a model that measured nothing.
  require(detached.find("\"streamed_table\":null") != std::string::npos &&
              detached.find("\"streamed_experts\":null") != std::string::npos &&
              detached.find("\"ane_ffn\":null") != std::string::npos &&
              detached.find("\"weights\":null") != std::string::npos &&
              detached.find("\"memory_actual\":null") != std::string::npos &&
              detached.find("\"warmup\":null") != std::string::npos &&
              detached.find("\"model_telemetry_available\":false") != std::string::npos &&
              detached.find("\"model_resident\":false") != std::string::npos &&
              detached.find("\"retained_cache_bytes\":2048") != std::string::npos,
          "residency-absent and resident readings are not distinguishable");
}

} // namespace

int main(int argc, char **argv) {
  if (argc != 3) {
    std::cerr << "usage: " << argv[0] << " status_golden.json status_variants_golden.jsonl\n";
    return 2;
  }
  try {
    testCleanRuntimeStatus(argv[1]);
    testStatusVariants(argv[2]);
    testDetachedLifecycleValues();
    testControlReadyStatusCanBeModelLess();
    testDetachedStatusKeepsRetainedMeasurements();
    testDetachedStatusRefusesResidencyClaims();
    testDetachedStatusIsPassiveAndRepeatable();
    testDetachedStatusReportsRecoveryCandidateResidency();
    testResidentLifecycleStatus();
    testResidentZerosAndAbsentResidencyReadApart();
    testCurrentReadinessAndSimultaneousPeak();
    testWarmupStepsReportMeasurementTruth();
    testMemoryPressureTelemetry();
    testResourceWaitDiagnostics();
    testWeightsStatus();
    testAneFfnStatus();
    testStreamedTableStatus();
    testStreamedExpertsStatus();
    testKvSpillStatus();
    testKvWindowStatus();
    testThermalStateStatus();
    testThermalStateTransitions();
    testStderrLinesStayWhole();
    testNoticesCarryTheTime();
    std::cout << "runtime status tests passed\n";
    return EXIT_SUCCESS;
  } catch (const std::exception &error) {
    std::cerr << "runtime status tests failed: " << error.what() << '\n';
    return EXIT_FAILURE;
  }
}
