#include "engine/RuntimeResources.hpp"
#include "engine/StreamedMemoryPlan.hpp"
#include "AwakeClock.hpp"
#include "Checked.hpp"
#include "StderrLine.hpp"
#include "Supervision.hpp"
#include "engine/DiskLabels.hpp"
#include "metal/abi/ExecutionGeometry.h"
#include "metal/abi/PagedAttention.h"
#include "model/ExpertStore.hpp"
#include "model/ModelSizing.hpp"
#include "model/RuntimeArenas.hpp"
#include "model/QwenState.hpp"
#include "model/WeightStore.hpp"
#include "ops/AneFfnMeasurement.hpp"
#include "ops/KvSlotFormat.hpp"

#import <Foundation/Foundation.h>

#include <array>
#include <chrono>
#include <cmath>
#include <iomanip>
#include <limits>
#include <optional>
#include <span>
#include <sstream>
#include <utility>
#include <type_traits>

namespace splash::engine {
namespace {

uint8_t hexNibble(char value) {
  if (value >= '0' && value <= '9') {
    return static_cast<uint8_t>(value - '0');
  }
  if (value >= 'a' && value <= 'f') {
    return static_cast<uint8_t>(value - 'a' + 10);
  }
  if (value >= 'A' && value <= 'F') {
    return static_cast<uint8_t>(value - 'A' + 10);
  }
  throw std::invalid_argument("manifest SHA-256 is not hexadecimal");
}

uint64_t mebibytes(uint64_t bytes) noexcept { return bytes / kMiB; }

// The startup admission rule. Deliberately independent of the model size:
// it is checked here again at every Metal operation, each image's
// allocation included, as loading and warmup build the residency up.
void requireStartupHeadroom(
    const MemoryGovernor::HostMemoryProvider &hostMemory, uint64_t reserveBytes,
    MemoryPressure pressure) {
  const std::optional<HostMemory> host = hostMemory();
  const std::optional<uint64_t> available =
      host ? std::optional<uint64_t>(host->available) : std::nullopt;
  if (!available || *available <= reserveBytes ||
      pressure == MemoryPressure::Critical) {
    std::ostringstream message;
    message << "not enough free memory to start (";
    if (!available)
      message << "reclaimable host memory cannot be measured";
    else
      message << mebibytes(*available) << " MiB reclaimable, "
              << mebibytes(reserveBytes) << " MiB protected for macOS, system "
              << "pressure " << memoryPressureName(pressure);
    message << "): close other applications for the best performance, or pass "
               "--max-memory to limit Splash's memory";
    throw metal::MetalAllocationError(message.str(),
                                      metal::AllocationFailure::HostPressure);
  }
}

// The format of a persistent cache's files and of what its copies hold. A
// change to either, such as a fix to a kernel that writes KV or state or a
// change to the block identities its labels record (blockIdentity), bumps
// it, so that no start takes back copies of the old one.
constexpr uint32_t kPersistentCacheFormat = 2;
// How long a start waits for the cache directory another process holds: one
// that is closing has finished its flush, or been stopped by the server, by
// then (supervision::kStop).
constexpr std::chrono::seconds kCacheLockWait{20};
static_assert(kCacheLockWait > supervision::kStop);
// A cache nobody opened or wrote for this long is removed at the next start,
// whether or not that start keeps a cache itself.
constexpr std::chrono::hours kStaleCache{24 * 14};
// How long a start serves on probation (supervision::kProbation).
constexpr auto kProbation = supervision::kProbation;

// A cache root the engine made stays out of Time Machine backups, as
// ~/Library/Caches and $TMPDIR do: its files change with every write.
void excludeFromBackups(const std::filesystem::path &root) {
  NSURL *url = [NSURL fileURLWithPath:@(root.c_str()) isDirectory:YES];
  NSError *error = nil;
  if (![url setResourceValue:@YES forKey:NSURLIsExcludedFromBackupKey error:&error])
    logLine("Persistent cache root ", root.string(), " stays in Time Machine backups (",
            error.localizedDescription.UTF8String, ").");
}

// A persistent tier's directory under root and its files, each with its
// slots' size and options, empty when another process holds the directory or
// it cannot be used: the tier then keeps temporary files, as without one. A
// root it makes is excluded from backups. The KV file's records keep labels
// of kvLabelBytes.
PersistentCacheFiles openPersistentCache(const std::filesystem::path &root,
                                         const std::string &cacheNamespace,
                                         uint64_t kvSlotBytes, uint32_t kvLabelBytes,
                                         const model::SlotFile::Options &kvOptions,
                                         uint64_t stateSlotBytes, const model::SlotFile::Options &stateOptions,
                                         const std::shared_ptr<model::DiskBudget> &budget,
                                         const std::function<bool()> &cancelled) {
  try {
    if (root.empty())
      throw std::runtime_error("no home directory to keep it in");
    std::error_code ignored;
    const bool made = !std::filesystem::exists(root, ignored);
    PersistentCacheFiles files;
    files.directory = CacheDirectory::open(root, cacheNamespace, kCacheLockWait, cancelled);
    if (made && std::filesystem::exists(root, ignored))
      excludeFromBackups(root);
    if (!files.directory) {
      if (!cancelled || !cancelled())
        logLine("Persistent cache ", (root / cacheNamespace).string(),
                " is in use by another process; this one keeps a temporary cache.");
      return {};
    }
    const std::vector<std::byte> tag(reinterpret_cast<const std::byte *>(cacheNamespace.data()),
                                     reinterpret_cast<const std::byte *>(cacheNamespace.data()) +
                                         cacheNamespace.size());
    files.kv = std::make_shared<model::SlotFile>(
        kvSlotBytes, budget,
        model::SlotFile::Persistence{files.directory->kvSlots(), files.directory->kvRecords(),
                                     tag, kvLabelBytes},
        kvOptions);
    files.states = std::make_shared<model::SlotFile>(
        stateSlotBytes, budget,
        model::SlotFile::Persistence{files.directory->stateSlots(),
                                     files.directory->stateRecords(), tag, sizeof(StateLabel)},
        stateOptions);
    return files;
  } catch (const std::exception &error) {
    logLine("Persistent cache disabled (", error.what(), "); this process keeps a temporary cache.");
    return {};
  }
}

// The disk tier's startup line: where its files are, its limit and why, its
// write budget and what passes it when one is set, what it holds and stages
// through, and how to turn it off.
void reportDiskTier(const DiskSpace &space, const model::DiskBudget &budget, uint64_t writesPerDay,
                    std::string_view files, uint64_t kvSlotBytes, uint64_t stateBytes) {
  std::ostringstream line;
  line << "SSD cache: up to " << gibibytes(budget.limitBytes()) << " of " << files;
  if (space.othersBytes())
    line << " beside " << gibibytes(space.othersBytes()) << " of other caches there";
  const std::optional<DiskVolume> &volume = space.volume();
  line << " (";
  if (!space.followed()) {
    line << "its quota, on a volume whose free space it does not follow";
  } else {
    const uint64_t floor = diskFloorBytes(volume->sizeBytes);
    if (budget.limitBytes() < budget.capacityBytes())
      line << (space.automatic() ? "a quarter of the " : "the ")
           << gibibytes(diskRoomBytes(volume->availableBytes, space.heldBytes(), floor))
           << " its volume has";
    else
      line << (space.automatic() ? "its automatic quota" : "its quota") << ", while its volume has room";
    line << " beyond the " << gibibytes(floor) << " it keeps free";
  }
  line << ")";
  if (writesPerDay)
    line << "; a write budget of " << gibibytes(writesPerDay)
         << " a day, which the states conversations resume from and KV pages pass, starting with "
            "a quarter of a day's";
  line << "; ";
  if (kvSlotBytes)
    line << "KV pages of " << kvSlotBytes / 1024 << " KiB and ";
  line << "states of " << mebibytes(stateBytes) << " MiB, a state's write staging through "
       << mebibytes(stateBytes) << " MiB of the memory plan; --max-cache-disk 0 turns it off.";
  logLine(line.str());
}

// The SSD cache tier as a start opens its files (openDiskTier): its budget,
// its state and KV files, a persistent tier's directory, and its volume's
// measure; none of them when it is off, and no KV file when that alone
// could not be made.
struct DiskTier final {
  std::shared_ptr<model::DiskBudget> budget;
  std::shared_ptr<model::SlotFile> states;
  std::shared_ptr<model::SlotFile> kv;
  PersistentCacheFiles persistent;
  std::unique_ptr<DiskSpace> space;
  // Why it is off though it had a quota (its "SSD cache off" line).
  std::string offReason;
};

// Opens the tier's files where the disk takes them, with `quotaBytes` (none
// leaves it off), each with its slots' size and options: a persistent tier
// keeps its files in a cache directory of its own; when another process
// holds it or it cannot be used, the tier keeps temporary files, as without
// one. The automatic tier opens files only on a volume where its limit would
// hold two states and 1 GiB of KV: a persistent tier's root, whose caches
// nobody holds count as the tier's, else the temporary files'. A relaunch
// whose plan spills (`relaunchSpills`) opens temporary files whatever room
// their volume has: the first engine's context it keeps may rest on the
// tier's KV, and the room bounds each request's commitment instead
// (Engine::admitSpill). Every start removes the root's stale caches.
DiskTier openDiskTier(const RuntimeResourcesConfig &config, const std::string &cacheNamespace,
                      uint64_t quotaBytes, uint64_t kvSlotBytes, uint32_t kvLabelBytes,
                      const model::SlotFile::Options &kvOptions,
                      uint64_t stateBytes, const model::SlotFile::Options &stateOptions, bool relaunchSpills) {
  DiskTier tier;
  // The cache root's caches nobody holds, this start's own included, looked
  // at once: they are room an automatic persistent tier may take, the stale
  // ones go once this start holds its own, and the rest share the root's
  // limit with a persistent tier (DiskSpace).
  const std::vector<CacheDirectory::Idle> rootCaches =
      config.cacheRoot.empty() ? std::vector<CacheDirectory::Idle>{} : CacheDirectory::idle(config.cacheRoot);
  const uint64_t stateSlotBytes = model::SlotFile::slotBytesFor(stateBytes);
  if (quotaBytes) {
    // A write budget, when one is set, refills on the awake clock the
    // engine schedules its wake-ups on (awakeMilliseconds), so a write it
    // holds back is taken up again when the budget admits it. Without one
    // every write passes.
    tier.budget = std::make_shared<model::DiskBudget>(quotaBytes);
    if (config.cacheDiskWritesPerDay)
      tier.budget->setWriteBudget(config.cacheDiskWritesPerDay);
    std::optional<std::string> rootRefusal, temporaryRefusal;
    if (config.cacheDisk.automatic) {
      const uint64_t minimumBytes = 2 * stateSlotBytes + (uint64_t{1} << 30);
      std::error_code ignored;
      temporaryRefusal = automaticDiskRefusal(
          config.diskVolume(std::filesystem::temp_directory_path(ignored)), 0, relaunchSpills ? 0 : minimumBytes);
      if (config.persistentCache && !config.cacheRoot.empty()) {
        uint64_t heldBytes = 0;
        for (const CacheDirectory::Idle &cache : rootCaches)
          heldBytes += cache.bytes;
        rootRefusal = automaticDiskRefusal(config.diskVolume(config.cacheRoot), heldBytes, minimumBytes);
      }
    }
    if (config.persistentCache && !rootRefusal) {
      tier.persistent = openPersistentCache(config.cacheRoot, cacheNamespace, kvSlotBytes, kvLabelBytes,
                                            kvOptions, stateSlotBytes, stateOptions, tier.budget,
                                            config.cancelled);
      tier.states = tier.persistent.states;
    }
    if (!tier.states && temporaryRefusal) {
      if (rootRefusal)
        tier.offReason = "for its root, " + *rootRefusal + "; for temporary files, " + *temporaryRefusal;
      else
        tier.offReason = config.persistentCache ? "for temporary files, " + *temporaryRefusal : *temporaryRefusal;
    } else if (!tier.states) {
      if (rootRefusal)
        logLine("Persistent cache off: ", *rootRefusal, "; the SSD cache keeps temporary files.");
      try {
        tier.states = std::make_shared<model::SlotFile>(stateSlotBytes, tier.budget, stateOptions);
      } catch (const std::exception &error) {
        tier.offReason = error.what();
      }
    }
    if (!tier.offReason.empty()) {
      logLine("SSD cache off: ", tier.offReason, "; the state staging the plan set aside stays unused.");
      tier.budget.reset();
    }
  }
  // After the open, which holds this start's own cache: a held one stays.
  // The stale ones go, and the others share the root's limit with the
  // tier.
  std::vector<CacheDirectory::Idle> otherCaches = CacheDirectory::removeStale(rootCaches, kStaleCache);
  std::erase_if(otherCaches,
                [&](const CacheDirectory::Idle &cache) { return cache.path.filename() == cacheNamespace; });
  if (!tier.budget)
    return tier;
  tier.kv = tier.persistent.kv;
  try {
    if (!tier.kv)
      tier.kv = std::make_shared<model::SlotFile>(kvSlotBytes, tier.budget, kvOptions);
  } catch (const std::exception &error) {
    // The persistent files are open by now; without the tier nothing would
    // keep or replace their copies.
    if (tier.persistent.directory)
      throw;
    logLine("SSD cache KV storage disabled; state storage remains enabled (", error.what(), ").");
  }
  // The volume sizes the tier before it takes anything back, read through
  // diskVolume, the probe the automatic quota reads it with before the files
  // open, for the folder they opened in: a persistent tier's root, which holds
  // the other caches nobody holds too, else the temporary files' directory.
  // Its links are resolved now, so that a measure after the folder went still
  // reads the volume that holds the open files.
  std::vector<std::shared_ptr<model::SlotFile>> files{tier.states};
  if (tier.kv)
    files.push_back(tier.kv);
  const std::filesystem::path directory =
      tier.persistent.directory ? config.cacheRoot : std::filesystem::temp_directory_path();
  std::error_code unresolved;
  std::filesystem::path resolved = std::filesystem::canonical(directory, unresolved);
  if (unresolved)
    resolved = directory;
  tier.space = std::make_unique<DiskSpace>(
      tier.budget, config.cacheDisk.automatic, std::move(files),
      [diskVolume = config.diskVolume, resolved] { return diskVolume(resolved); },
      tier.persistent.directory ? std::move(otherCaches) : std::vector<CacheDirectory::Idle>{});
  reportDiskTier(*tier.space, *tier.budget, config.cacheDiskWritesPerDay,
                 tier.persistent.directory
                     ? "persistent files in " + tier.persistent.directory->path().string()
                     : "temporary files in " + directory.string(),
                 tier.kv ? kvSlotBytes : 0, stateBytes);
  return tier;
}

// A setting the planner refuses, or a plan the budget cannot hold, refused
// with what its floors take of those the model has: the stores of parts
// that stream, and the floors of a block-sparse target's KV on the SSD
// cache.
RuntimeResourcesError planRefusal(const StreamedMemoryResult &result, uint64_t configuredLimitBytes,
                                  uint64_t hardBudgetBytes, const model::StreamableWeights &streamable,
                                  const model::ModelDescriptor &model, uint32_t lanes) {
  if (!result.requiredBytes)
    return RuntimeResourcesError(RuntimeResourceStage::Configuration, result.error);
  std::string floors = "model weights and their arenas" +
                       (lanes > model::ExecutionLimits::defaultLanes
                            ? " of " + std::to_string(lanes) + " lanes (--max-concurrent-requests; fewer take less)"
                            : std::string()) +
                       " with the runtime reserves, one lane's state, the KV runway";
  if (streamable.expertBytes || streamable.tableBytes)
    floors += ", the streamed stores at their smallest or at the size --expert-memory or --ple-memory sets";
  if (model.capabilities.sparseKv)
    floors += ", the floors of KV on the SSD cache";
  return RuntimeResourcesError(RuntimeResourceStage::MemoryPlanning,
                               floors + " and any SSD cache state staging require " +
                                   std::to_string(result.requiredBytes) + " bytes but the Metal memory budget is " +
                                   std::to_string(hardBudgetBytes) + " bytes",
                               {}, RuntimeResourceFailure::EngineCapacity,
                               protocol::StartShortfall{.bound = memoryBound(configuredLimitBytes, hardBudgetBytes),
                                                        .requiredBytes = result.requiredBytes,
                                                        .budgetBytes = hardBudgetBytes});
}

// An explicit size of `option` that changes nothing: the model has no `what`
// to stream, or the size holds all of it, which then loads.
void reportIgnoredSetting(std::string_view option, const StreamedSetting &setting, uint64_t allBytes,
                          std::string_view modelName, std::string_view what, std::string_view loads) {
  if (setting.mode != StreamedSetting::Mode::Size)
    return;
  if (!allBytes)
    logLine(option, " ignored: ", modelName, " has no ", what, " to stream");
  else if (setting.bytes >= allBytes)
    logLine(option, " ignored: its ", setting.bytes / kMiB, " MiB hold all of the ", what, " (",
            allBytes / kMiB, " MiB), which ", loads);
}

// What `plan` streams that `other` loads whole, the routed experts before
// the PLE table, and that it does; empty for neither.
std::string_view streamedOnlyIn(const StreamedMemoryPlan &plan, const StreamedMemoryPlan &other) {
  if (plan.expertBytes && !other.expertBytes)
    return "routed experts, which load whole without it";
  if (plan.tableBytes && !other.tableBytes)
    return "PLE table, which loads whole without it";
  return {};
}

// Whether the routed experts' store of a model loaded with `loaded` keeps the
// floor a share of `share` of its slots gives: a store no size sets keeps a
// share of its slots as its floor (model::ExpertStoreOptions::floorShare),
// which matters only above its smallest size (`expertMinimumBytes`), where
// every slot is its floor at any share; a model without one keeps any.
bool keepsFloor(const model::ModelLoadOptions &loaded, double share, const model::StreamableWeights &streamable) {
  return loaded.expertFloorBytes || loaded.expertMemoryBytes <= streamable.expertMinimumBytes ||
         loaded.expertFloorShare == share;
}

// What streams of the loaded model, and how an automatic part's store was
// sized; for the routed experts' store, its cap and the floor it starts at
// and gives memory back down to, the model plan's `floorShare` of its slots:
// all of them in a store --expert-memory sizes.
void reportStreamedStores(const model::LoadedModel &loaded, const model::StreamableWeights &streamable,
                          const StreamedSetting &experts, const StreamedSetting &table, double floorShare) {
  const auto automatic = [](const StreamedSetting &setting, std::string_view option, std::string_view beside) {
    return setting.mode == StreamedSetting::Mode::Auto
               ? std::string(", all that ") + std::string(option) + " auto leaves it beside " + std::string(beside)
               : std::string();
  };
  if (const model::SparseRowStore *store = loaded.streamedTable()) {
    const model::SparseRowStats stats = store->stats();
    logLine("Table ", stats.table, " streams from its file: ", stats.tableBytes / kMiB,
            " MiB stay on the SSD; row cache of ", stats.cacheCapacityRows, " rows in ",
            store->committedBytes() / kMiB, " MiB",
            table.mode == StreamedSetting::Mode::Auto && store->committedBytes() == streamable.tableShareBytes
                ? ", the most --ple-memory auto takes: the rows of every id a 128K-token prompt stages"
                : automatic(table, "--ple-memory", "the floors and the KV kept resident"),
            "; ", model::kSsdReaders, " readers.");
  } else if (streamable.tableBytes && table.mode == StreamedSetting::Mode::Auto) {
    logLine("The PLE table loads with the weights: memory holds its ", streamable.tableBytes / kMiB,
            " MiB (--ple-memory auto).");
  }
  if (const model::ExpertStore *store = loaded.expertStore()) {
    const model::ExpertStoreStats stats = store->stats();
    const bool sized = experts.mode == StreamedSetting::Mode::Size;
    // A store --expert-memory sizes is that size in whole slots and chunks,
    // all of it its floor.
    const std::string size =
        sized ? ", the " + std::to_string(experts.bytes / kMiB) + " MiB --expert-memory sets" +
                    (stats.capBytes / kMiB != experts.bytes / kMiB ? " in whole slots and chunks" : "")
              : automatic(experts, "--expert-memory", "the floors and the KV kept resident");
    const std::string floor = std::to_string(stats.floorBytes / kMiB) + " MiB, " +
                              std::to_string(static_cast<int>(std::lround(floorShare * 100))) + "% of its slots";
    const std::string shrinks =
        stats.floorBytes < stats.capBytes
            ? "; it starts at its floor and grows toward its cap as memory allows; while memory is short it gives "
                  "chunks back down to its floor, " + floor
            : "; it gives none back, its floor, " + floor + ", being all of it";
    logLine("Routed experts stream from their files: ", stats.slots, " slots for ", stats.experts, " experts (",
            stats.slots * 100 / std::max<uint64_t>(stats.experts, 1), "%) in ", stats.arenaBytes / kMiB,
            " MiB, a store of ", stats.capBytes / kMiB, " MiB in ", stats.capChunks, " chunks", size, shrinks, ".");
  } else if (streamable.expertBytes && experts.mode == StreamedSetting::Mode::Auto) {
    logLine("Routed experts load with their layers: memory holds their ", streamable.expertBytes / kMiB,
            " MiB (--expert-memory auto).");
  }
}

// The rows the target's decode cycles verify (--verify-rows), and why: those
// its cycles' cost line's floor passes where its experts stream
// (model::CostLine).
void reportVerifyRows(model::VerifyRows rows, bool streamed) {
  if (rows == model::VerifyRows::All)
    logLine("Decode cycles verify every row of the draft's block (--verify-rows all).");
  else
    logLine("Decode cycles verify the rows ",
            streamed ? "their cost line's floor passes" : "of the step their measured costs choose",
            " (--verify-rows auto): greedy and seeded outputs can differ from run to run.");
}

// Why a target's long requests keep their KV in memory, empty when they
// spill.
std::string spillOffReason(const model::ModelDescriptor &model, const kv::Layout &layout,
                           const KvSpillPlan &spill, bool tierWritable) {
  if (spill.enabled)
    return {};
  if (!model.capabilities.sparseKv)
    return "its attention is dense";
  if (!layout.spillable())
    return "its KV layout cannot keep a page's index alone";
  if (!tierWritable)
    return "the SSD cache is off";
  return "the floors of KV on the SSD cache do not fit beside the model";
}

// A block-sparse target's startup line: where long requests' KV lives, the
// context and what bounds it, and the readers' memory.
void reportSpill(const model::ModelDescriptor &model, const EngineMemoryBreakdown &budget,
                 std::string_view offReason, uint64_t activeLimitBytes) {
  if (!model.capabilities.sparseKv)
    return;
  const ContextBounds &bounds = budget.contextBounds;
  const KvSpillPlan &spill = budget.kvSpill;
  if (!spill.enabled) {
    logLine("Long requests keep their KV in memory, ", offReason, ": ", bounds.maximum(), " tokens of context.");
    return;
  }
  logLine("Long requests keep their KV on the SSD cache: ", bounds.maximum(), " tokens of context (bound: ",
          bounds.bound(), "; window ", bounds.window, ", resident ", bounds.resident, ", spilled ", bounds.spilled,
          ", disk ", bounds.disk, "); hot block cache ", spill.hotTargetBytes / kMiB, " MiB (floor ",
          spill.hotFloorBytes / kMiB, " MiB); history staging in ", spill.stagingBuffers,
          " buffers; SSD room for active KV ", gibibytes(activeLimitBytes), ".");
}

std::array<uint8_t, 32> parseSha256(std::string_view value) {
  if (value.size() != 64) {
    throw std::invalid_argument(
        "manifest SHA-256 must contain exactly 64 hex characters");
  }
  std::array<uint8_t, 32> result{};
  for (size_t index = 0; index < result.size(); ++index) {
    result[index] = static_cast<uint8_t>((hexNibble(value[index * 2]) << 4) |
                                         hexNibble(value[index * 2 + 1]));
  }
  return result;
}

} // namespace

void requireLoadedModel(const model::LoadedModel &loaded) {
  if (!loaded.targetActualAllocatedBytes() ||
      !loaded.draft.actualAllocatedBytes ||
      (loaded.descriptor.hasVision() && !loaded.vision.actualAllocatedBytes) ||
      loaded.manifestFingerprintSha256.empty() ||
      loaded.targetManifestFingerprint().empty()) {
    throw std::invalid_argument(
        "loaded model has incomplete allocation accounting");
  }
}

std::string_view runtimeResourceStageName(RuntimeResourceStage stage) {
  switch (stage) {
  case RuntimeResourceStage::Configuration:
    return "configuration";
  case RuntimeResourceStage::BackendCreation:
    return "backend_creation";
  case RuntimeResourceStage::CapabilityValidation:
    return "capability_validation";
  case RuntimeResourceStage::ModelLoading:
    return "model_loading";
  case RuntimeResourceStage::MemoryPlanning:
    return "memory_planning";
  case RuntimeResourceStage::StorageAllocation:
    return "storage_allocation";
  }
  return "unknown";
}

RuntimeCacheIdentity
makeRuntimeCacheIdentity(std::string_view combinedManifestSha256,
                         std::string_view targetManifestSha256,
                         std::string_view buildId,
                         kv::Layout targetKvLayout,
                         model::RopeScaling ropeScaling) {
  if (buildId.empty()) {
    throw std::invalid_argument("runtime build id is required");
  }
  if (!targetKvLayout.valid()) {
    throw std::invalid_argument("runtime target KV layout is invalid");
  }
  // Parsing rejects a malformed manifest digest before the KV pool and the
  // cache are built.
  RuntimeCacheIdentity result;
  result.modelLayoutSha256 = model::digestHex(parseSha256(combinedManifestSha256));
  result.buildId = buildId;
  result.kvLayout = targetKvLayout;
  result.ropeScaling = ropeScaling;
  result.targetModelSha256 = model::digestHex(parseSha256(targetManifestSha256));
  return result;
}

std::string persistentCacheNamespace(const RuntimeCacheIdentity &identity,
                                     const model::CompositeStateLayout &states) {
  const kv::Layout &kv = identity.kvLayout;
  const model::GdnStateLayout &gdn = states.target;
  const model::DraftStateLayout &draft = states.draft;
  std::ostringstream canonical;
  canonical << "splash-persistent-cache-v" << kPersistentCacheFormat << '\n'
            << identity.modelLayoutSha256 << '\n'
            << "kv " << kv::kPageTokens << ' ' << kv.attentionLayers << ' ' << kv.kvHeads << ' '
            << kv.headDimension << ' ' << kv::formatName(kv.format)
            // Dimension-major values add nothing, so dense layouts keep the
            // caches they wrote.
            << (kv.valuesTokenMajor ? " values-token-major" : "");
  // A block index's pooled keys (kv::Layout::indexDimension), bf16, one a
  // block of SPLASH_ATTENTION_BLOCK_TOKENS tokens. A change to how a block's
  // key is pooled, normalized or rotated changes this line.
  if (kv.indexDimension)
    canonical << " index " << kv.indexDimension << " bf16 block " << SPLASH_ATTENTION_BLOCK_TOKENS;
  // A sliding window (kv::Layout::windowTokens), which also orders a page's
  // regions in its slot (kv::Layout::region) and labels a slot with its
  // page's form (KvSlotLabel). A layout without one keeps the line it had.
  if (kv.windowedLayers)
    canonical << " window " << kv.windowTokens << " layers 0x" << std::hex << kv.windowedLayers << std::dec;
  // How a slot holds a page; nothing for the spans' order, so the caches
  // written before slots had another order stay valid.
  canonical << KvPageTier::slotFormatToken(kv) << '\n'
            << "gdn " << gdn.layers << ' ' << gdn.convolutionHistory << ' '
            << gdn.convolutionChannels << ' ' << gdn.recurrentGroups << ' ' << gdn.recurrentRows
            << ' ' << gdn.recurrentColumns
            // A cached state stores its recurrent layers as the codes of
            // ops::StateCodec, whatever the running format, or as that
            // format holds them (--cached-states exact), named apart from
            // 1.6.x's line for it; without GDN layers there are none.
            << (!gdn.layers        ? ""
                : gdn.cachedCodes ? " codes int8 block " + std::to_string(SPLASH_STATE_CODEC_BLOCK) + " bf16"
                                  : " exact " + std::string(ops::formatName(gdn.format)));
  // A family's state after the GDN layers' (Qwen3.8-Flash-Next's PLE history
  // and QSA pending keys, model::QwenHybridLayout::gdnStateLayout).
  if (gdn.auxiliaryBytes) canonical << " auxiliary " << gdn.auxiliaryBytes;
  canonical << '\n'
            << "draft " << draft.layers << ' ' << draft.kvHeads << ' ' << draft.headDimension << ' '
            << SPLASH_DRAFT_SLIDING_WINDOW << '\n'
            << "context " << draft.contextWidth << " q4 " << SPLASH_DRAFT_CONTEXT_GROUP << '\n';
  // Without YaRN the line is left out, so the caches written before it
  // existed stay valid. The factor takes the digits that read back as the
  // same double, so no two factors share a namespace.
  if (const model::RopeScaling &rope = identity.ropeScaling; rope.yarn())
    canonical << "rope yarn " << std::setprecision(std::numeric_limits<double>::max_digits10) << rope.factor
              << ' ' << rope.originalContextTokens << '\n';
  // 128 bits name it.
  return model::weightDigest(canonical.str()).substr(0, CacheDirectory::kNamespaceDigits);
}

RuntimeResourcesError::RuntimeResourcesError(RuntimeResourceStage stage,
                                             std::string message,
                                             std::string budgetDescription,
                                             RuntimeResourceFailure failure,
                                             std::optional<protocol::StartShortfall> shortfall)
    : std::runtime_error(std::move(message)), stage_(stage), failure_(failure),
      budgetDescription_(std::move(budgetDescription)),
      shortfall_(std::move(shortfall)) {}

RuntimeResourcesError::RuntimeResourcesError(RuntimeResourceStage stage,
                                             const metal::MetalBackendError &error,
                                             std::string budgetDescription)
    : RuntimeResourcesError(stage, error.what(), std::move(budgetDescription)) {
  commandFailed_ = true;
  commandOutOfMemory_ = error.outOfMemory();
}

// Plans die before LoadedModel. LoadedModel destroys vision/draft/target
// views (including model-only stores, which drain their reads) before images;
// images own the source-writer closures and weight allocations. Shared SSD
// readers are not owned here: all stream shares refer to the retained pool.
// Once synchronization constructs, resource assembly only performs these
// nonthrowing moves; a constructor failure cannot strand a model borrow.
static_assert(std::is_nothrow_move_constructible_v<model::LoadedModel>);
static_assert(std::is_nothrow_move_constructible_v<ops::ExecutionPlans>);
static_assert(std::is_nothrow_move_constructible_v<EngineMemoryPlan>);
static_assert(std::is_nothrow_move_constructible_v<RuntimeCacheIdentity>);
static_assert(std::is_nothrow_move_constructible_v<PersistentCacheFiles>);
static_assert(std::is_nothrow_move_constructible_v<ReleasableMemory>);
static_assert(std::is_nothrow_move_constructible_v<AneFfnOutcome>);

struct RuntimeResources::ResolvedPlacement {
  uint64_t tableBytes = 0;
  uint64_t expertBytes = 0;
  uint64_t explicitFloorBytes = 0;
  double floorShare = 0;
  uint64_t capBytes = 0;
  uint64_t floorBytes = 0;
  uint64_t tableCharge = 0;
  ops::Int8Activations int8Activations;
  model::RuntimeGeometry geometry;
  CacheDiskQuota cacheDisk;
};

struct RuntimeResources::AcceptedCalibration {
  std::string key;
  std::vector<std::optional<std::string>> tables;
  std::vector<uint32_t> prefillRows;
  AneFfnOutcome outcome;
  std::optional<ops::AneFfn::OperatingState> split;
};

struct ModelResidency::Storage final {
  // Declaration order is the destruction order reversed: ReleasableMemory's
  // images/store pointers and split callbacks die before the split's program,
  // the plans, and the model's images, streamed stores and writer closures.
  model::LoadedModel model;
  ops::ExecutionPlans operators;
  std::unique_ptr<ops::AneFfn> aneFfn;
  std::optional<AneFfnStart> pending;
  AneFfnOutcome outcome;
  std::function<bool()> cancelled;
  ReleasableMemory releasable;

  Storage(model::LoadedModel &&loadedModel, ops::ExecutionPlans &&plans,
          std::unique_ptr<ops::AneFfn> &&split);
};

ModelResidency::Storage::Storage(model::LoadedModel &&loadedModel,
                                 ops::ExecutionPlans &&plans,
                                 std::unique_ptr<ops::AneFfn> &&split)
    : model(std::move(loadedModel)), operators(std::move(plans)),
      aneFfn(std::move(split)),
      // Built last from members already in place: the images and expert store
      // it borrows, and the split's callbacks. Its parts vector may throw
      // before ReleasableMemory itself is entered, unwinding the moves already
      // made into the partially built Storage.
      releasable({model.images.get(), model.expertStore()},
                 ReleasableMemory::Split{[this] { return aneFfn && aneFfn->release(); },
                                         [this] { if (aneFfn) aneFfn->restore(); }}) {}

ModelResidency::ModelResidency(model::LoadedModel &&model,
                               ops::ExecutionPlans &&operators,
                               std::unique_ptr<ops::AneFfn> &&aneFfn)
    // Allocate before moving: a failed allocation (Storage's new, or its
    // ReleasableMemory's parts) leaves the caller's model, plans and split
    // intact until they unwind, in their own local destruction order.
    : storage_(std::make_unique<Storage>(std::move(model), std::move(operators),
                                         std::move(aneFfn))) {}
ModelResidency::ModelResidency(ModelResidency &&) noexcept = default;
ModelResidency &ModelResidency::operator=(ModelResidency &&) noexcept = default;
ModelResidency::~ModelResidency() = default;
model::LoadedModel &ModelResidency::model() noexcept { return storage_->model; }
const model::LoadedModel &ModelResidency::model() const noexcept { return storage_->model; }
const ops::ExecutionPlans &ModelResidency::operators() const noexcept {
  return storage_->operators;
}
ops::AneFfn *ModelResidency::aneFfn() noexcept {
  return storage_ ? storage_->aneFfn.get() : nullptr;
}
const ops::AneFfn *ModelResidency::aneFfn() const noexcept {
  return storage_ ? storage_->aneFfn.get() : nullptr;
}
ReleasableMemory *ModelResidency::releasableMemory() noexcept {
  return storage_ ? &storage_->releasable : nullptr;
}
const ReleasableMemory *ModelResidency::releasableMemory() const noexcept {
  return storage_ ? &storage_->releasable : nullptr;
}

RuntimeResources::RuntimeResources(
    PersistentCacheFiles &&persistentCache,
    std::unique_ptr<metal::MetalBackend> &&backend, std::shared_ptr<model::SsdReaders> &&readers,
    ModelResidency &&residency, EngineMemoryPlan &&memoryPlan,
    RuntimeCacheIdentity &&cacheIdentity,
    std::unique_ptr<MemoryGovernor> &&memoryGovernor, ClaimId startClaim,
                   std::unique_ptr<MemoryGovernor::Scope> &&startScope,
    std::unique_ptr<kv::PageStorage> &&kvPages,
    std::unique_ptr<model::QwenStateStorage> &&stateStorage,
    std::unique_ptr<KvPageTier> &&kvTier, std::unique_ptr<DiskSpace> &&diskSpace,
    std::unique_ptr<KvPool> &&kvPool, std::unique_ptr<engine::Cache> &&cache,
    std::unique_ptr<WriteBehind> &&writeBehind,
    AneFfnOutcome &&aneFfnOutcome,
    std::unique_ptr<model::KvBlockCache> &&blockCache,
    std::unique_ptr<model::KvHistoryStream> &&historyStream, bool spillAlways,
    model::VerifyRows verifyRows)
    : persistentCache_(std::move(persistentCache)),
      backend_(std::move(backend)), readers_(std::move(readers)),
      memoryPlan_(std::move(memoryPlan)),
      cacheIdentity_(std::move(cacheIdentity)),
      memoryGovernor_(std::move(memoryGovernor)),
      // The Owner interval of this graph's resource domain, bound to the
      // thread assembling it.
      startClaim_(startClaim), startScope_(std::move(startScope)),
      resourceAuthority_(ResourceDomainLease::acquireForOwner()),
      kvPages_(std::move(kvPages)),
      stateStorage_(std::move(stateStorage)), kvTier_(std::move(kvTier)),
      diskSpace_(std::move(diskSpace)), kvPool_(std::move(kvPool)),
      cache_(std::move(cache)), writeBehind_(std::move(writeBehind)),
      blockCache_(std::move(blockCache)), historyStream_(std::move(historyStream)),
      residency_(std::move(residency)), aneFfnOutcome_(std::move(aneFfnOutcome)),
      spillAlways_(spillAlways), verifyRows_(verifyRows) {
  // Both mutation surfaces of the domain answer to the Owner lease from here
  // on: submit/allocate/prepare/release and the governor's mutations and
  // admission callbacks demand this thread until a handoff transfers the
  // lease; passive reads never do.
  resourceAuthority_.attach(*backend_);
  resourceAuthority_.attach(*memoryGovernor_);
}

// [T031 prerequisite] The model-bound stratum of one construction: the loaded
// model (its images and streamed stores as loaded), the execution plans, the
// prefill FFN's Neural Engine split and the plan/identity that sized them,
// plus what a FIRST assembly opens its SSD cache tier with. Declaration order
// is the destruction order reversed (split -> plans -> model), so a failure
// anywhere in the loader retires exactly what it allocated, in the order
// ModelResidency's own Storage gives back nothing it does not own.
struct ModelStratum final {
  std::shared_ptr<model::SsdReaders> readers;
  model::LoadedModel loaded;
  std::optional<ops::ExecutionPlans> operators;
  std::unique_ptr<ops::AneFfn> split;
  std::optional<AneFfnStart> pending;
  AneFfnOutcome outcome;
  std::optional<EngineMemoryPlan> plan;
  RuntimeCacheIdentity identity;
  DiskTier disk;
  kv::Layout kvLayout;
  uint64_t stateStagingBytes = 0;
  model::ModelLoadOptions options;
};

// [T031 prerequisite] The ONE model-bound phase: the streamed-store plan, the
// load (once, or again where the arenas give a part another store), the plan
// with the parts as loaded, the cache identity and the split. create() runs it
// with `retained` null to assemble a graph for the first time; RuntimeResources-
// :buildModelResidency runs the SAME loader against a RETAINED graph, which
// reuses that graph's backend and SSD readers, reports its already-open tier
// instead of opening another, and allocates nothing retained and no governor.
// Nothing here mutates the retained graph's residency, admission or serving
// state; allocations it performs answer to the calling thread's authority over
// that domain, exactly as a first assembly's answer to its Owner interval.
ModelStratum RuntimeResources::loadModelStratum(metal::MetalBackend &backend,
                                                const RuntimeResourcesConfig &config,
                                                uint32_t requestedContextTokens,
                                                const std::function<bool()> &cancelled,
                                                const RuntimeResources *retained) {
  ModelStratum stratum;
  const DeviceCapabilities &device = backend.capabilities();
  if (auto error = device.validationError()) {
    throw RuntimeResourcesError(RuntimeResourceStage::CapabilityValidation,
                                *error);
  }

  const uint64_t hostReserveBytes =
      EngineMemoryPolicy::hostAvailableReserveBytes(device.physicalMemoryBytes);
  // Startup work stops on cancellation and keeps its reserve of host memory.
  const auto throwIfCancelled = [cancelled, retained] {
    if (cancelled && cancelled())
      throw metal::MetalBackendError(retained ? "recovery construction cancelled"
                                              : "startup cancelled");
  };
  const auto currentPressure = [pressure = config.memoryPressure] {
    return pressure ? pressure() : MemoryPressure::Normal;
  };
  const auto admitMetalOperation = [throwIfCancelled, currentPressure,
                                    hostMemory = config.hostMemory, hostReserveBytes] {
    throwIfCancelled();
    requireStartupHeadroom(hostMemory, hostReserveBytes, currentPressure());
  };
  if (!retained) {
    backend.setOperationGuard(admitMetalOperation);
    // A synchronous command wait gives up when the process shuts down, also
    // after startup.
    backend.setWaitInterrupt(config.cancelled);
  } else {
    // The rebuild runs on the RETAINED backend, whose per-operation startup
    // guard the lifecycle cleared at Ready: the operation's cooperative
    // cancellation fences its command waits for the construction (the caller
    // restores the graph's own predicate), and the boundaries below keep
    // checking the host's reserve as the residency grows.
    backend.setWaitInterrupt(cancelled);
    backend.setOperationGuard(admitMetalOperation);
  }
  // One disk quota serves KV pages and states. Without room for a state,
  // disk KV cannot preserve a restorable prefix, so the tier stays off, and
  // no state's write needs the staging buffer the plan would set aside. The
  // plan of a target whose KV cannot spill never depends on the disk, so
  // that every start of the model serves the same context: an explicit quota
  // that holds a state sets the staging aside, and the automatic one where
  // the plan holds the model, its parts as they load without it and the
  // requested context beside it and the Neural Engine split does not need
  // its memory (below). The disk decides only whether the tier's files open,
  // once the weights have loaded: where they do not, the tier is off and the
  // staging stays unused. The volume sizes the tier once its files are open
  // (DiskSpace); a target whose KV spills plans its stores and context
  // (ContextBounds::disk) with the room it leaves active KV, before the
  // weights load and again once the files open.
  model::CompositeStateLayout stateLayout = config.model.stateLayout;
  stateLayout.target.format = config.stateFormat;
  stateLayout.target.cachedCodes = !config.exactCachedStates;
  const uint64_t stateBytes = stateLayout.cachedBytes();
  const bool automaticDisk = config.cacheDisk.automatic;
  const uint64_t cacheDiskBytes = automaticDisk ? kAutomaticCacheDiskBytes : config.cacheDisk.bytes;
  // A state's write to the disk tier stages through one buffer of a state's
  // size. It is the backend's like every other, so the governor charges it
  // beside the weights and the plan sets it aside before it sizes KV.
  uint64_t stateStagingBytes = 0;
  // The tier turns off before the engine's plan is made with it, saying why.
  std::string diskOffReason;
  const auto diskOff = [&](std::string_view reason) {
    logLine("SSD cache off: ", reason, "; no state staging is set aside.");
    diskOffReason = reason;
    stateStagingBytes = 0;
  };
  if (cacheDiskBytes >= model::SlotFile::slotBytesFor(stateBytes))
    stateStagingBytes = stateBytes;
  else if (cacheDiskBytes)
    diskOff("its quota holds no state of " + std::to_string(mebibytes(stateBytes)) + " MiB");
  // The one pool of SSD readers, which the model's streamed weights and the
  // reads of the KV the tier holds share. It goes after the model and the
  // tier, which read on it.
  auto readers = retained ? retained->readers_
                          : std::make_shared<model::SsdReaders>(model::kSsdReaders);

  // One plan (planStreamedMemory) sizes the parts of the weights that may
  // stream from the SSD, a MoE target's routed experts and a GGUF's PLE
  // table: a part set to a size or off loads as set, and the plan sizes an
  // automatic one. It rests on the weights' sizes and on the arenas, which
  // rest on the weights' formats and grow with what streams
  // (model::StreamedParts): their files give both before they load
  // (model::plannedTargetGeometry), so the weights load once, with the
  // stores the plan gives. It rests too on the SSD cache's room for active KV
  // and whether its KV file opened.
  kv::Layout kvLayout = config.model.targetKvLayout;
  kvLayout.format = config.kvFormat;
  // How the KV tier lays a page out in its slot, and so the slots' size.
  const kv::SlotFormat kvFormat(kvLayout);
  const uint64_t kvSlotBytes = model::SlotFile::slotBytesFor(kvFormat.payloadBytes());
  const uint64_t hardBudgetBytes = EngineMemoryPolicy::hardBudgetBytes(
      device.recommendedMaxWorkingSetBytes, config.maximumMemoryBytes, device.physicalMemoryBytes);
  if (config.maximumMemoryBytes > hardBudgetBytes)
    logLine("--max-memory capped: its ", gibibytes(config.maximumMemoryBytes), " exceed the most it can set on this Mac, ",
            gibibytes(hardBudgetBytes), ", Metal's recommended working set less its margin.");
  model::StreamableWeights streamable;
  // The arenas of the model by what streams of it, and those of a runtime
  // whose K/V spills, which only a block-sparse target with a spillable
  // layout may have.
  const bool kvMaySpill = config.model.capabilities.sparseKv && kvLayout.spillable();
  std::array<std::array<uint64_t, 2>, 2> arenaBytes{}, spillArenaBytes{};
  // The arenas' lanes, the start's (the default's where a start compares what
  // its lanes cost, below), and the target's geometry that plans them.
  uint32_t lanes = config.lanes;
  model::QwenTargetGeometry plannedTarget;
  // The room for active KV, which only a target whose KV may spill plans
  // with: until the tier's files open, what the volume they will take
  // leaves now, a persistent tier's root, whose caches nobody holds count as
  // the tier's, else the temporary files'; the room the open measures then
  // bounds it, so that the floors the stores were sized beside only shrink.
  uint64_t activeLimitBytes = cacheDiskBytes;
  if (kvMaySpill && !retained) {
    std::error_code ignored;
    const bool root = config.persistentCache && !config.cacheRoot.empty();
    uint64_t heldBytes = 0;
    if (root)
      for (const CacheDirectory::Idle &cache : CacheDirectory::idle(config.cacheRoot))
        heldBytes += cache.bytes;
    activeLimitBytes = volumeActiveLimitBytes(
        cacheDiskBytes,
        config.diskVolume(root ? config.cacheRoot : std::filesystem::temp_directory_path(ignored)), heldBytes);
  }
  bool kvFileOpen = true;
  // The expert store's chunks above its floor, which it starts without and
  // the ledger grows into: the engine's plan holds them all the same
  // (ModelMemoryFootprint::hostHeldBackBytes).
  uint64_t hostHeldBackBytes = 0;
  // The pages of a prefill group's rows (model::kPrefillGroupChunks chunks).
  constexpr uint32_t groupPages =
      model::kPrefillGroupChunks * model::ExecutionLimits::prefillTokenBudget / kv::kPageTokens;
  // The plan with the parts set as `experts` and `table`, `stagingBytes` set
  // aside for the disk tier's state staging and `aneFfnBytes` for the
  // prefill FFN's Neural Engine split.
  const auto streamedPlan = [&](const StreamedSetting &experts, const StreamedSetting &table,
                                uint64_t stagingBytes, uint64_t aneFfnBytes) {
    return planStreamedMemory(
        {.hardBudgetBytes = hardBudgetBytes,
         .fixedBytes = streamable.loadedBytes + model::kPipelineReserveBytes + model::kRuntimeOverheadReserveBytes +
                       stagingBytes + aneFfnBytes,
         .arenaBytes = arenaBytes,
         .spillArenaBytes = spillArenaBytes,
         .laneStateBytes = stateLayout.laneBytes(),
         .kvLayout = kvLayout,
         .windowTokens = config.model.capabilities.maximumContextTokens,
         .requestedContextTokens = requestedContextTokens,
         .relaunchContextTokens = config.relaunchContext,
         .experts = {streamable.expertBytes, streamable.expertMinimumBytes, experts},
         .table = {streamable.tableBytes, streamable.tableMinimumBytes, table},
         .tableShareBytes = streamable.tableShareBytes,
         .hotCacheBytes = config.sparseKvMemory,
         .sparseKv = config.model.capabilities.sparseKv,
         .tierWritable = stagingBytes && kvFileOpen,
         .kvSlotBytes = kvSlotBytes,
         .stateSlotBytes = model::SlotFile::slotBytesFor(stateBytes),
         .activeLimitBytes = activeLimitBytes,
         .groupPages = groupPages,
         .lanes = lanes});
  };
  // The plan of the parts as configured, which sizes their stores.
  const auto sizingPlan = [&](uint64_t stagingBytes) {
    return streamedPlan(config.expertMemory, config.pleMemory, stagingBytes, 0);
  };
  // The sizing plan with the staging the tier keeps. The automatic tier gives
  // it up where the plan cannot hold the model beside it, and, unless the
  // plan spills, which the tier makes possible, where the staging would
  // stream a part that loads whole without it: a tier that only caches costs
  // the weights nothing, as it costs the context nothing (below).
  const auto storesPlan = [&] {
    StreamedMemoryResult planned = sizingPlan(stateStagingBytes);
    if (!stateStagingBytes || !automaticDisk || (planned.plan && planned.plan->spill.enabled))
      return planned;
    StreamedMemoryResult without = sizingPlan(0);
    if (!without.plan)
      return planned;
    std::string reason;
    if (!planned.plan && planned.requiredBytes)
      reason = "the memory budget has no room for its " + std::to_string(mebibytes(stateBytes)) +
               " MiB of state staging beside the model";
    else if (planned.plan)
      if (const std::string_view part = streamedOnlyIn(*planned.plan, *without.plan); !part.empty())
        reason = "its " + std::to_string(mebibytes(stateBytes)) + " MiB of state staging would stream the " +
                 std::string(part);
    if (reason.empty())
      return planned;
    diskOff(reason);
    return without;
  };
  // One plan owner is used both before allocation and during encoding. The
  // engine lends it to model execution without inspecting its plans.
  ops::ExecutionPlans operators(device, config.int8Activations);
  // The arenas by what streams of the model, from the geometry its target's
  // files give: whatever streams, its projections are those of its formats.
  const auto planArenas = [&](const model::QwenTargetGeometry &target) {
    try {
      const auto arenas = [&](model::StreamedParts parts) {
        const model::ModelMemoryPlan streamed = model::plannedRuntimeMemory(
            config.model, target, operators, config.kvFormat, config.stateFormat, parts, lanes);
        return streamed.sharedPrefillPlannedAllocatedBytes + streamed.sharedDecodePlannedAllocatedBytes;
      };
      for (const bool table : {false, true}) {
        if (retained && table != (retained->placement_->tableBytes != 0)) continue;
        const uint64_t tableRowBytes = table ? streamable.tableRowBytes : 0;
        for (const bool experts : {false, true}) {
          if (retained && experts != (retained->placement_->expertBytes != 0)) continue;
          model::StreamedParts parts{.experts = experts && streamable.expertBytes, .tableRowBytes = tableRowBytes};
          arenaBytes[experts][table] = arenas(parts);
          parts.kv = true;
          if (kvMaySpill) spillArenaBytes[experts][table] = arenas(parts);
        }
      }
    } catch (const std::exception &error) {
      throw RuntimeResourcesError(
          RuntimeResourceStage::MemoryPlanning,
          std::string("model allocated-size plan is invalid: ") + error.what());
    }
  };
  // The stores the plan gives the parts: the routed experts' store at its
  // cap, which starts at its floor.
  const auto storesOf = [&](const StreamedMemoryPlan &plan) {
    return model::ModelLoadOptions{.streamedTableBytes = plan.tableBytes,
                                   .expertMemoryBytes = plan.expertBytes,
                                   .expertFloorBytes = plan.expertFloorBytes,
                                   .expertFloorShare = plan.expertFloorShare,
                                   .readers = readers};
  };
  model::ModelLoadOptions loadOptions;
  try {
    // A table set off is among the images that load: its streaming is never
    // planned.
    streamable = model::streamableWeights(
        config.modelRoot, config.model,
        {.streamExperts = true, .streamTable = config.pleMemory.mode != StreamedSetting::Mode::Off});
    if (!streamable.tableRefusal.empty()) {
      if (config.pleMemory.mode == StreamedSetting::Mode::Size)
        throw RuntimeResourcesError(RuntimeResourceStage::Configuration,
                                    "--ple-memory cannot stream the PLE table: " + streamable.tableRefusal);
      logLine("The PLE table loads with the weights: ", streamable.tableRefusal, " (--ple-memory auto).");
    }
    reportIgnoredSetting("--ple-memory", config.pleMemory, streamable.tableBytes, config.model.name, "PLE table",
                         "loads with the weights");
    reportIgnoredSetting("--expert-memory", config.expertMemory, streamable.expertBytes, config.model.name,
                         "routed experts", "load with their layers");
    // A table that may stream streams through its smallest row cache while
    // the target's files give its geometry.
    const uint64_t plannedTable = retained ? retained->placement_->tableBytes
                                           : (streamable.tableBytes ? streamable.tableMinimumBytes : 0);
    plannedTarget = model::plannedTargetGeometry(backend, config.modelRoot, config.model, plannedTable, readers);
    planArenas(plannedTarget);
    // Refuse a model that cannot fit before loading its weights: beside them
    // the plan needs at least their arenas, the runtime reserves, one lane's
    // state, the KV runway, the streamed stores at their smallest or at the
    // size --expert-memory or --ple-memory sets, the floors of KV on the SSD
    // cache and any SSD cache state staging.
    if (retained) {
      const auto &placement = *retained->placement_;
      if (lanes != retained->memoryPlan_.breakdown().maximumBatchWidth ||
          config.verifyRows != retained->verifyRows_ ||
          config.int8Activations != placement.int8Activations ||
          config.cacheDisk.automatic != placement.cacheDisk.automatic ||
          config.cacheDisk.bytes != placement.cacheDisk.bytes)
        throw std::invalid_argument("recovery execution settings differ from the retained graph");
      loadOptions = {.streamedTableBytes = placement.tableBytes,
                     .expertMemoryBytes = placement.expertBytes,
                     .expertFloorBytes = placement.explicitFloorBytes,
                     .expertFloorShare = placement.floorShare,
                     .readers = readers};
    } else {
      const StreamedMemoryResult planned = storesPlan();
      if (!planned.plan)
        throw planRefusal(planned, config.maximumMemoryBytes, hardBudgetBytes, streamable, config.model, lanes);
      loadOptions = storesOf(*planned.plan);
    }
    // Fail before loading the model when the machine has no headroom at
    // all; the guard installed above keeps checking as residency grows.
    admitMetalOperation();
  } catch (const RuntimeResourcesError &) {
    throw;
  } catch (const metal::MetalAllocationError &error) {
    throw RuntimeResourcesError(RuntimeResourceStage::ModelLoading,
                                error.what(), {},
                                resourceAllocationFailure(error.failure()));
  } catch (const std::exception &error) {
    throw RuntimeResourcesError(RuntimeResourceStage::ModelLoading,
                                error.what());
  }

  model::LoadedModel loaded;
  // The runtime's lane state and arenas as the model loaded, with its K/V in
  // memory and where it spills.
  model::ModelMemoryPlan modelMemoryPlan, spillModelMemoryPlan;
  const auto planRuntime = [&] {
    modelMemoryPlan = model::plannedRuntimeMemory(loaded, operators, config.kvFormat, config.stateFormat,
                                                  model::StreamedParts::loaded(loaded), lanes);
    if (kvMaySpill)
      spillModelMemoryPlan = model::plannedRuntimeMemory(loaded, operators, config.kvFormat, config.stateFormat,
                                                         model::StreamedParts::loaded(loaded, true), lanes);
  };
  // Loads the model as loadOptions says, `again` where a store the plan sized
  // is laid out again (below), and plans its runtime memory as it loaded.
  const auto load = [&](bool again) {
    try {
      const auto started = AwakeClock::now();
      // The images of the last load go before the next allocates its own,
      // and the backend's peaks start again: the memory audit holds the load
      // that serves to its plan.
      loaded = {};
      backend.restartPeaks();
      loaded = model::loadModel(backend, config.modelRoot, config.model, loadOptions);
      requireLoadedModel(loaded);
      const std::chrono::duration<double> loading = AwakeClock::now() - started;
      logLine("Weights loaded ", again ? "again " : "", "in ", std::fixed, std::setprecision(2), loading.count(),
              " s.");
    } catch (const metal::MetalAllocationError &error) {
      throw RuntimeResourcesError(RuntimeResourceStage::ModelLoading,
                                  error.what(), {},
                                  resourceAllocationFailure(error.failure()));
    } catch (const metal::MetalBackendError &error) {
      // A command of the load, the expert store's fill.
      throw RuntimeResourcesError(RuntimeResourceStage::ModelLoading, error);
    } catch (const std::exception &error) {
      throw RuntimeResourcesError(RuntimeResourceStage::ModelLoading,
                                  error.what());
    }
    try {
      planRuntime();
    } catch (const std::exception &error) {
      throw RuntimeResourcesError(
          RuntimeResourceStage::MemoryPlanning,
          std::string("model allocated-size plan is invalid: ") + error.what());
    }
    // The stores were sized beside the arenas the model's files planned
    // (planArenas), and the engine's plan holds those of the model as it
    // loaded: one quantity from two sources, which a start requires equal,
    // for the K/V in memory and where it spills, rather than serve stores
    // sized for another model's arenas.
    const auto requirePlanned = [&](uint64_t planned, const model::ModelMemoryPlan &as, const char *runtime) {
      const uint64_t loadedBytes = as.sharedPrefillPlannedAllocatedBytes + as.sharedDecodePlannedAllocatedBytes;
      if (planned != loadedBytes)
        throw RuntimeResourcesError(RuntimeResourceStage::MemoryPlanning,
                                    std::string("the arenas of ") + runtime + " that the model's files planned, " +
                                        std::to_string(planned) + " bytes, are not those of the model as it loaded, " +
                                        std::to_string(loadedBytes) + " bytes");
    };
    const bool expertsStream = loaded.expertStore() != nullptr, tableStreams = loaded.streamedTable() != nullptr;
    requirePlanned(arenaBytes[expertsStream][tableStreams], modelMemoryPlan, "a runtime whose K/V is in memory");
    if (kvMaySpill)
      requirePlanned(spillArenaBytes[expertsStream][tableStreams], spillModelMemoryPlan,
                     "a runtime whose K/V spills");
  };
  load(false);
  throwIfCancelled();

  if (retained) {
    const auto &placement = *retained->placement_;
    const auto *experts = loaded.expertStore();
    auto *table = loaded.streamedTable();
    const auto expertStats = experts ? experts->stats() : model::ExpertStoreStats{};
    if (table) table->commit();
    const auto &budget = retained->memoryPlan_.breakdown();
    const auto actualLayout = loaded.stateLayout(config.stateFormat, !config.exactCachedStates);
    const auto &actualMemory = budget.kvSpill.enabled ? spillModelMemoryPlan : modelMemoryPlan;
    const auto geometry = model::RuntimeGeometry::from(
        loaded, config.kvFormat, actualLayout.target,
        model::StreamedParts::loaded(loaded, budget.kvSpill.enabled), lanes);
    if (static_cast<const model::QwenTargetDimensions &>(geometry.target) != placement.geometry.target ||
        geometry.draft != placement.geometry.draft ||
        geometry.target.captureLayerValues != placement.geometry.target.captureLayerValues ||
        geometry.target.captureLayerCount != placement.geometry.target.captureLayerCount ||
        geometry.target.stepRows() != placement.geometry.target.stepRows() ||
        geometry.prefillChunks != placement.geometry.prefillChunks ||
        geometry.prefillChunkRows != placement.geometry.prefillChunkRows ||
        actualLayout != retained->stateStorage_->layout() ||
        (experts != nullptr) != (placement.expertBytes != 0) ||
        (table != nullptr) != (placement.tableBytes != 0) ||
        expertStats.capBytes != placement.capBytes || expertStats.floorBytes != placement.floorBytes ||
        (table ? table->committedBytes() : 0) != placement.tableCharge ||
        actualMemory.sharedPrefillPlannedAllocatedBytes != budget.sharedPrefillBytes ||
        actualMemory.sharedDecodePlannedAllocatedBytes != budget.sharedDecodeBytes)
      throw std::runtime_error("rebuilt placement or model geometry differs from the retained graph");
    stratum.identity = makeRuntimeCacheIdentity(
        loaded.manifestFingerprintSha256, loaded.targetManifestFingerprint(), config.buildId,
        loaded.targetKvLayout(config.kvFormat), loaded.descriptor.ropeScaling);
    stratum.plan = retained->memoryPlan_;
    stratum.loaded = std::move(loaded);
    stratum.operators = std::make_optional(std::move(operators));
    if (retained->calibration_)
      stratum.outcome = retained->calibration_->outcome;
    else if (retained->aneFfnOutcome().kind != AneFfnOutcome::Kind::Pending)
      stratum.outcome = retained->aneFfnOutcome();
    return stratum;
  }

  // The engine's memory plan, with `stagingBytes` set aside for the disk
  // tier's state staging and `aneFfnBytes` for the prefill FFN's Neural Engine
  // split, each part as it loaded, whole or through its store, and the spill
  // plan beside them, with the arenas of a runtime whose K/V spills where it
  // spills. Floors that the spill plan refuses refuse it with the engine
  // plan's breakdown.
  const auto planWith = [&](uint64_t stagingBytes, uint64_t aneFfnBytes) -> EngineMemoryPlanResult {
    // The routed experts' store counts at its cap, as it loaded, and the PLE
    // row cache at the share the limit gives it: the context and the KV the
    // plan holds beside them never rest on what the store gives back, which
    // only adds room.
    const auto asLoaded = [](uint64_t storeBytes) {
      return storeBytes ? StreamedSetting{StreamedSetting::Mode::Loaded, storeBytes}
                        : StreamedSetting{StreamedSetting::Mode::Off, 0};
    };
    const StreamedMemoryResult streamed = streamedPlan(
        asLoaded(loadOptions.expertMemoryBytes), asLoaded(loadOptions.streamedTableBytes),
        stagingBytes, aneFfnBytes);
    ModelMemoryFootprint footprint{
        loaded.targetActualAllocatedBytes(),
        loaded.draft.actualAllocatedBytes,
        loaded.vision.actualAllocatedBytes,
        streamed.plan && streamed.plan->spill.enabled ? spillModelMemoryPlan : modelMemoryPlan,
        stagingBytes,
        aneFfnBytes,
        loaded.streamedTable() ? loaded.streamedTable()->committedBytes() : 0,
        hostHeldBackBytes,
    };
    // A lane's prefill command writes a group of chunks where the routed
    // experts stream (model::RuntimeGeometry::prefillChunks).
    const uint32_t commandPages = loadOptions.expertMemoryBytes ? groupPages : 0;
    ModelMemoryProfile modelProfile{
        loaded.name(), loaded.maximumContextTokens(), loaded.targetKvLayout(config.kvFormat), footprint,
        config.stateFormat, streamed.plan ? streamed.plan->spill : KvSpillPlan{}, commandPages};
    EngineMemoryPlanResult result = evaluateEngineMemoryPlan(device, modelProfile, config.maximumMemoryBytes);
    if (streamed.plan || !result.plan)
      return result;
    BudgetValidationStatus &status = result.status;
    status.valid = false;
    status.code = BudgetErrorCode::KvPoolDoesNotFit;
    status.message = streamed.error;
    if (streamed.requiredBytes) {
      status.breakdown.minimumRequiredBytes = streamed.requiredBytes;
      status.breakdown.deficitBytes = streamed.requiredBytes - status.breakdown.hardBudgetBytes;
    }
    return {std::nullopt, std::move(status)};
  };
  // The plan with the staging the tier keeps.
  const auto planMemory = [&](uint64_t aneFfnBytes) { return planWith(stateStagingBytes, aneFfnBytes); };

  // The model's side of the split (startAneFfn).
  AneFfnModel splitModel;
  // Readies the model as it loaded: the expert store's bytes above the floor
  // it starts at are held back, as the engine's plan charges the store at its
  // cap and the weights' allocations count its floor alone; the PLE row cache
  // takes all of its host memory now, before the checks of the host that the
  // start and the expert store's growth make, which see it whole from here
  // on rather than as rows fill it; and the split's side is that model's.
  const auto ready = [&] {
    if (const model::ExpertStore *store = loaded.expertStore()) {
      const model::ExpertStoreStats stats = store->stats();
      hostHeldBackBytes = stats.capBytes - stats.liveBytes;
    }
    if (model::SparseRowStore *table = loaded.streamedTable())
      table->commit();
    splitModel = aneFfnModel(backend, loaded, operators, config.kvFormat, config.buildId, {cancelled, {}});
  };

  ready();
  reportVerifyRows(config.verifyRows, loaded.expertStore() != nullptr);

  // The automatic tier keeps its staging only where the plan holds the model
  // and the requested context beside it, the parts as they load, or where
  // turning it off would not help: a spilling plan's context is the tier's
  // (its spilled KV and SSD quota), so without the tier it holds less. The
  // split wins over it: where the plan refuses the split beside the staging
  // but not without it, the tier turns off before the split is decided. A
  // relaunch decides it as its first engine did, so that it keeps the
  // staging that engine kept; only its split leaves that engine's context
  // (below).
  if (stateStagingBytes && automaticDisk) {
    const auto withoutStaging = [&](uint64_t aneFfnBytes) { return planWith(0, aneFfnBytes); };
    const auto holdsContext = [&](const EngineMemoryPlanResult &result) {
      return result.plan && result.plan->maximumContextTokens() >= std::max<uint32_t>(1, requestedContextTokens);
    };
    const EngineMemoryPlanResult planResult = planMemory(0);
    if (!planResult.plan)
      diskOff("the memory plan cannot hold the model beside its state staging");
    else if (!holdsContext(planResult) &&
             (!planResult.plan->breakdown().kvSpill.enabled || holdsContext(withoutStaging(0))))
      diskOff(requestedContextTokens
                  ? "the memory plan cannot hold a " + std::to_string(requestedContextTokens) +
                        "-token context beside its state staging"
                  : std::string("the memory plan cannot hold the model beside its state staging"));
    else if (aneFfnRefused(splitModel, config.aneFfn, requestedContextTokens, planMemory) &&
             !aneFfnRefused(splitModel, config.aneFfn, requestedContextTokens, withoutStaging))
      diskOff(requestedContextTokens
                  ? "the memory plan cannot hold the Neural Engine FFN split and a " +
                        std::to_string(requestedContextTokens) +
                        "-token context beside its state staging"
                  : std::string("the memory plan cannot hold the Neural Engine FFN split and any "
                                "context beside its state staging"));
  }

  // The engine's plan with the staging the tier keeps; one that cannot hold
  // the model stops the start with its breakdown, before the tier's files
  // open, and one the budget cannot hold with what its floors require.
  const auto requirePlan = [&] {
    EngineMemoryPlanResult planResult = planMemory(0);
    if (!planResult.plan) {
      const EngineMemoryBreakdown &breakdown = planResult.status.breakdown;
      if (planResult.status.code != BudgetErrorCode::KvPoolDoesNotFit)
        throw RuntimeResourcesError(RuntimeResourceStage::MemoryPlanning,
                                    planResult.status.message,
                                    planResult.status.describe());
      throw RuntimeResourcesError(
          RuntimeResourceStage::MemoryPlanning, planResult.status.message,
          planResult.status.describe(), RuntimeResourceFailure::EngineCapacity,
          protocol::StartShortfall{
              .bound = memoryBound(breakdown.configuredMemoryLimitBytes, breakdown.hardBudgetBytes),
              .requiredBytes = breakdown.minimumRequiredBytes,
              .budgetBytes = breakdown.hardBudgetBytes});
    }
    return std::move(*planResult.plan);
  };
  EngineMemoryPlan memoryPlan = requirePlan();

  RuntimeCacheIdentity cacheIdentity;
  try {
    cacheIdentity = makeRuntimeCacheIdentity(
        loaded.manifestFingerprintSha256,
        loaded.targetManifestFingerprint(), config.buildId,
        loaded.targetKvLayout(config.kvFormat), loaded.descriptor.ropeScaling);
  } catch (const std::exception &error) {
    throw RuntimeResourcesError(RuntimeResourceStage::ModelLoading,
                                error.what(),
                                memoryPlan.breakdown().describe());
  }

  try {
    // The tier's files open now, where the disk takes them (openDiskTier):
    // the plan set the staging aside without asking it, and where they do
    // not open the staging stays unused. A plan that spills takes the room
    // the tier's volume leaves active KV, and spills only where its KV file
    // opened: its floors can only shrink. A relaunch whose plan spills opens
    // them whatever room the volume has, as the first engine's context it
    // keeps may rest on them.
    const std::string cacheNamespace =
        persistentCacheNamespace(cacheIdentity, loaded.stateLayout(config.stateFormat, !config.exactCachedStates));
    // The KV file's slots hold a page as the tier lays it out, checksummed by
    // segment when persistent, and the writes of both files hold back while
    // a step waits for reads.
    const model::SlotFile::Options kvFileOptions{.segments = kvFormat.segments(),
                                                 .deferWrites = readers->criticalBusyProbe()};
    const model::SlotFile::Options stateFileOptions{.deferWrites = readers->criticalBusyProbe()};
    DiskTier disk;
    if (!retained)
      disk = openDiskTier(config, cacheNamespace, stateStagingBytes ? cacheDiskBytes : 0, kvSlotBytes,
                          kvSlotLabelBytes(kvLayout.windowedLayers != 0), kvFileOptions, stateBytes,
                          stateFileOptions, config.relaunchContext && memoryPlan.breakdown().kvSpill.enabled);
    if (memoryPlan.breakdown().kvSpill.enabled) {
      // A rebuild reports the RETAINED tier as it already stands: a plan that
      // spills was assembled where its KV file opened, and the graph it was
      // assembled for still holds that file; no second tier opens here.
      kvFileOpen = retained ? retained->kvTier_ != nullptr : disk.kv != nullptr;
      if (!retained && disk.budget)
        activeLimitBytes = std::min(activeLimitBytes, disk.budget->activeLimitBytes());
      memoryPlan = requirePlan();
    }
    // Whether the run spills is settled now, after the stores were sized: an
    // automatic expert store laid out beside a spill the plan no longer
    // makes (the tier turned off or its KV file did not open) loads again
    // with the floor the plan's spill gives (expertFloorShare) where that
    // floor is another (keepsFloor). The plan holds the store at its cap
    // whatever its floor, and is made again with it. The stores are final
    // now, and the start reports them.
    const double servedShare = expertFloorShare(memoryPlan.breakdown().kvSpill.enabled);
    if (!keepsFloor(loadOptions, servedShare, streamable)) {
      loadOptions.expertFloorShare = servedShare;
      load(true);
      ready();
      memoryPlan = requirePlan();
    }
    reportStreamedStores(loaded, streamable, config.expertMemory, config.pleMemory, loadOptions.expertFloorShare);

    // The governor holds the complete Metal footprint to the hard budget. The
    // plan budgets pipelines and driver allocations inside the pipeline and
    // allocator reserves, so memory outside the backend's buffers is charged
    // only beyond them, and elastic state and KV never grow into them. The
    // split only moves bytes from KV to fixed runtime memory, so the governor
    logLine("Kernel policy for GPU family ", device.appleGpuFamily,
            " with ", device.gpuCoreCount, " cores.");
    if (const model::RopeScaling &rope = config.model.ropeScaling; rope.yarn())
      logLine("YaRN is on: the target's RoPE is scaled by ", rope.factor, " for ",
              config.model.capabilities.maximumContextTokens, " tokens of context, past the native window of ",
              rope.originalContextTokens, ". Static YaRN changes answers at every length, so pass a --max-context "
              "above ", rope.originalContextTokens, " only when a request needs it.");
    // The split leaves the context asked for, else a relaunch's.
    const RequestedContext splitContext =
        requestedContextTokens ? RequestedContext{.tokens = requestedContextTokens}
                               : RequestedContext{.tokens = config.relaunchContext,
                                                  .relaunch = config.relaunchContext != 0};
    throwIfCancelled();
    AneFfnStart aneFfn = startAneFfn(splitModel, config.aneFfn, splitContext, planMemory, cancelled);
    if (aneFfn.plan)
      memoryPlan = std::move(*aneFfn.plan);
    // What lanes past the default's cost against a start of the default's
    // lanes with the same staging and split: the stores the parts stream
    // through where those differ, else the context this start serves and the
    // one a first start of four would, capped by --max-context.
    if (lanes > model::ExecutionLimits::defaultLanes) {
      const uint64_t staging = memoryPlan.breakdown().stateStagingBytes;
      // The split the context served rests on: the one that runs where a
      // context is asked for, else the automatic context's.
      const uint64_t split =
          requestedContextTokens ? memoryPlan.breakdown().aneFfnBytes : aneFfn.outcome.contextSplitBytes;
      const auto planLanes = [&](uint32_t count) {
        lanes = count;
        planArenas(plannedTarget);
        planRuntime();
        return std::pair(sizingPlan(staging).plan, planWith(staging, split).plan);
      };
      const auto [fewerStores, fewer] = planLanes(model::ExecutionLimits::defaultLanes);
      const std::optional<StreamedMemoryPlan> stores = planLanes(config.lanes).first;
      const auto storeCosts = [&](const char *part, uint64_t StreamedMemoryPlan::*bytes) {
        const uint64_t these = (*stores).*bytes, fewerBytes = (*fewerStores).*bytes;
        if (these != fewerBytes)
          logLine("A concurrency limit of ", config.lanes, " (--max-concurrent-requests) streams the ", part, " through ",
                  gibibytes(these), "; ", model::ExecutionLimits::defaultLanes, " would ",
                  fewerBytes ? "stream it through " + gibibytes(fewerBytes) : std::string("load it whole"), ".");
        return these != fewerBytes;
      };
      const bool expertsCost = stores && fewerStores && storeCosts("routed experts", &StreamedMemoryPlan::expertBytes);
      const bool tableCosts = stores && fewerStores && storeCosts("PLE table", &StreamedMemoryPlan::tableBytes);
      // What this start serves (Bootstrap): a relaunch's or the asked
      // context where the plan holds it, else the automatic context.
      const uint32_t asked = config.relaunchContext ? config.relaunchContext : requestedContextTokens;
      const uint32_t served = asked ? std::min(asked, memoryPlan.maximumContextTokens()) : aneFfn.outcome.context;
      if (!expertsCost && !tableCosts && fewer)
        if (const uint32_t more = memoryPlan.compareDefaultLanes(*fewer, served, requestedContextTokens))
          logLine("A concurrency limit of ", config.lanes, " (--max-concurrent-requests) leaves ", served,
                  " tokens of context; ", model::ExecutionLimits::defaultLanes, " would leave ", more, ".");
    }
    const EngineMemoryBreakdown &budget = memoryPlan.breakdown();
    const KvSpillPlan &spill = budget.kvSpill;
    const std::string spillOff = spillOffReason(config.model, kvLayout, spill, stateStagingBytes && kvFileOpen);
    reportSpill(config.model, budget, spillOff, activeLimitBytes);
    if (!spill.enabled) {
      if (config.kvSpillAlways)
        logLine("--kv-spill always ignored: ", config.model.name, " keeps its KV in memory, ", spillOff, ".");
      if (config.sparseKvMemory)
        logLine("--sparse-kv-memory ignored: ", config.model.name, " keeps its KV in memory, ", spillOff, ".");
    }
    stratum.readers = std::move(readers);
    stratum.loaded = std::move(loaded);
    stratum.operators = std::make_optional(std::move(operators));
    stratum.split = std::move(aneFfn.split);
    stratum.outcome = aneFfn.outcome;
    if (aneFfn.outcome.kind == AneFfnOutcome::Kind::Pending)
      stratum.pending.emplace(std::move(aneFfn));
    if (disk.offReason.empty()) disk.offReason = diskOffReason;
    stratum.plan = std::make_optional(std::move(memoryPlan));
    stratum.identity = std::move(cacheIdentity);
    stratum.disk = std::move(disk);
    stratum.kvLayout = kvLayout;
    stratum.stateStagingBytes = stateStagingBytes;
    stratum.options = loadOptions;
    return stratum;
  } catch (const RuntimeResourcesError &) {
    throw;
  } catch (const metal::MetalAllocationError &error) {
    throw RuntimeResourcesError(RuntimeResourceStage::StorageAllocation,
                                error.what(),
                                memoryPlan.breakdown().describe(),
                                resourceAllocationFailure(error.failure()));
  } catch (const metal::MetalBackendError &error) {
    throw RuntimeResourcesError(RuntimeResourceStage::StorageAllocation, error,
                                memoryPlan.breakdown().describe());
  } catch (const std::exception &error) {
    throw RuntimeResourcesError(RuntimeResourceStage::StorageAllocation,
                                error.what(),
                                memoryPlan.breakdown().describe());
  }
}

std::unique_ptr<RuntimeResources>
RuntimeResources::create(const RuntimeResourcesConfig &config,
                         uint32_t requestedContextTokens) {
  if (config.metallibPath.empty() || config.modelRoot.empty() ||
      !kv::validFormat(config.kvFormat) || !ops::validFormat(config.stateFormat) ||
      !config.model.valid() || !config.hostMemory || !config.diskVolume ||
      config.buildId.empty() || !config.maximumImagePatches ||
      config.maximumImagePatches % 4 ||
      config.maximumImagePatches > ops::kMaximumImagePatches) {
    throw RuntimeResourcesError(
        RuntimeResourceStage::Configuration,
        "metallib path, model root, a valid model layout, KV and state format, "
        "host memory and volume probes, build id and a merge-aligned image "
        "patch limit no larger than the protocol's are required");
  }
  std::unique_ptr<metal::MetalBackend> backend;
  try {
    backend = std::make_unique<metal::MetalBackend>(config.metallibPath.string(),
                                                    config.idleReleaseSeconds);
  } catch (const metal::MetalAllocationError &error) {
    throw RuntimeResourcesError(RuntimeResourceStage::BackendCreation,
                                error.what(), {},
                                resourceAllocationFailure(error.failure()));
  } catch (const std::exception &error) {
    throw RuntimeResourcesError(RuntimeResourceStage::BackendCreation,
                                error.what());
  }

  ModelStratum stratum;
  try {
    stratum = loadModelStratum(*backend, config, requestedContextTokens, config.cancelled, nullptr);
  } catch (const RuntimeResourcesError &) {
    throw;
  } catch (const metal::MetalAllocationError &error) {
    throw RuntimeResourcesError(RuntimeResourceStage::ModelLoading, error.what(), {},
                                resourceAllocationFailure(error.failure()));
  } catch (const std::exception &error) {
    throw RuntimeResourcesError(RuntimeResourceStage::ModelLoading, error.what());
  }

  // What a first assembly allocates around its stratum. These locals keep the
  // names this phase already reads: the graph borrows them until the constructor
  // below takes ownership, exactly as before the phase was shared with recovery.
  EngineMemoryPlan memoryPlan = std::move(*stratum.plan);
  const kv::Layout kvLayout = stratum.kvLayout;
  const kv::SlotFormat kvFormat(kvLayout);
  auto readers = std::move(stratum.readers);
  DiskTier &disk = stratum.disk;
  model::LoadedModel &loaded = stratum.loaded;
  const EngineMemoryBreakdown &budget = memoryPlan.breakdown();
  const KvSpillPlan &spill = budget.kvSpill;
  std::unique_ptr<MemoryGovernor> memoryGovernor;
  try {
    // The governor holds the complete Metal footprint to the hard budget. The
    // plan budgets pipelines and driver allocations inside the pipeline and
    // allocator reserves, so memory outside the backend's buffers is charged
    // only beyond them, and elastic state and KV never grow into them. The
    // split only moves bytes from KV to fixed runtime memory, so the governor
    // is the same with it or without.
    memoryGovernor = std::make_unique<MemoryGovernor>(*backend, budget, config.hostMemory);
    if (config.memoryPressure)
      memoryGovernor->setPressure(config.memoryPressure());
    // What the start allocates, the KV runway, the arenas and the warmup, is
    // memory a request in service needs: like loading, it needs only the
    // reserve macOS keeps short of critical pressure, which every Metal
    // operation checks. The host's margins and macOS's warning hold back
    // only what serving adds (beginServing).
    const ClaimId startClaim = memoryGovernor->ledger().open({.cls = ClaimClass::Floor});
    auto startScope = std::make_unique<MemoryGovernor::Scope>(*memoryGovernor, startClaim);
    // Page ids for every extent the hard budget could hold, of the smallest
    // pages the pool takes: Index pages where spilled pages hold only their
    // index, Slim ones where pages every window has passed hold the layers
    // no window bounds. The governor, never the id range, limits the pool.
    const uint64_t idExtentBytes =
        spill.enabled          ? uint64_t{budget.kvExtentPages} * budget.kvIndexPageBytes
        : kvLayout.slimmable() ? uint64_t{budget.kvExtentPages} * kvLayout.bytesPerModelPage(kv::PageForm::Slim)
                               : budget.kvExtentBytes;
    const uint64_t poolExtents = std::min<uint64_t>(
        (budget.hardBudgetBytes + idExtentBytes - 1) / idExtentBytes,
        std::numeric_limits<uint32_t>::max() / budget.kvExtentPages);
    auto kvPages = std::make_unique<kv::PageStorage>(
        *backend, memoryGovernor->allocationAdmission(), kvLayout,
        static_cast<uint32_t>(poolExtents * budget.kvExtentPages), budget.kvExtentPages);
    auto kvPool = std::make_unique<KvPool>(*kvPages, model::ExecutionLimits::runwayPages(budget.kvExtentPages, budget.maximumBatchWidth));
    auto stateStorage = std::make_unique<model::QwenStateStorage>(
        *backend, memoryGovernor->allocationAdmission(),
        loaded.stateLayout(config.stateFormat, !config.exactCachedStates), disk.states);
    std::unique_ptr<KvPageTier> kvTier;
    if (disk.kv)
      kvTier = std::make_unique<KvPageTier>(*kvPages, kvFormat, disk.kv, readers);
    std::optional<CacheSpillPolicy> spillPolicy;
    if (spill.enabled)
      spillPolicy = CacheSpillPolicy{
          .densePages = spill.densePages, .windowPages = spill.windowPages, .always = config.kvSpillAlways};
    // A windowed layout's pages give up their windowed layers' K/V where
    // they can (kv::Layout::slimmable), unless --kv-window-trim off.
    std::optional<CacheWindowPolicy> windowPolicy;
    if (kvLayout.windowedLayers)
      windowPolicy = CacheWindowPolicy{.windowPages = kvLayout.windowPages(),
                                       .trim = kvLayout.slimmable() && config.kvWindowTrim,
                                       .floorPages = budget.kvWindowFloorPages};
    auto cache = std::make_unique<engine::Cache>(*kvPool, kvTier.get(), disk.budget, spillPolicy, windowPolicy);
    // Allocate the queue before any retained ownership transfer: its containers
    // may throw on construction. The owner then moves only the unique_ptr.
    auto writeBehind = std::make_unique<WriteBehind>(*cache);
    if (disk.space)
      cache->setDiskMeasure([space = disk.space.get()] { space->measure(); });
    if (!disk.budget && (config.cacheDisk.automatic || config.cacheDisk.bytes))
      cache->setDiskOff(disk.offReason);
    // A target that can spill holds one empty Index extent from the start
    // (the plan's indexRunwayBytes, one extent): a lane's first conversion
    // lands its pages there at the memory wall, where no allocation is
    // granted. It stays through an idle release of the weights, and no claim
    // takes it, under critical pressure either (TakeRights::Reserves).
    if (spill.enabled)
      if (const metal::AllocationResult runway = kvPool->fillRunway(kv::PageForm::Index); !runway)
        throw metal::MetalAllocationError("the KV pool's Index runway was refused", runway.failure);
    // The ledger's accounts of the KV pages and the lane states, which it
    // reads from their storage. The engine registers the cache and its own
    // victims as it is built, and the model's pools follow
    // (ServingRuntime::start).
    MemoryLedger &ledger = memoryGovernor->ledger();
    ledger.addAccount("kv", [pages = kvPages.get()] { return pages->actualAllocatedBytes(); });
    ledger.addAccount("states", [states = stateStorage.get()] { return states->actualAllocatedBytes(); });
    // A target whose KV spills reads it back through one hot block cache and
    // one history stream, which take KV memory from the governor.
    std::unique_ptr<model::KvBlockCache> blockCache;
    std::unique_ptr<model::KvHistoryStream> historyStream;
    if (spill.enabled) {
      blockCache = std::make_unique<model::KvBlockCache>(
          *backend, memoryGovernor->allocationAdmission(), kvLayout, budget.kvExtentPages,
          model::KvBlockCacheOptions{.shape = *config.model.capabilities.sparseKv,
                                     .targetBytes = spill.hotTargetBytes,
                                     .readers = readers,
                                     .format = kvFormat,
                                     .lanes = budget.maximumBatchWidth});
      historyStream = std::make_unique<model::KvHistoryStream>(
          *backend, memoryGovernor->allocationAdmission(), kvLayout, budget.kvExtentPages, readers, kvFormat,
          spill.stagingBuffers);
    }

    if (stateStorage->actualAllocatedBytes() != 0) {
      throw std::runtime_error("lane state was allocated eagerly");
    }
    metal::MetalMemoryStats memory = backend->memoryStats();
    if (!backend->healthy()) {
      throw std::runtime_error(
          "Metal backend became unhealthy during resource allocation: " +
          backend->unhealthyReason());
    }
    if (memory.allocatedBytes > budget.hardBudgetBytes ||
        memory.deviceCurrentAllocatedBytes > budget.hardBudgetBytes) {
      throw std::runtime_error(
          "base Metal allocation exceeds immutable hard budget");
    }

    // Finish every throwing model/callback allocation while all retained
    // locals are still owned here. The constructor below only transfers
    // ownership after its synchronization primitives construct. Arguments
    // borrow locals until then, including on allocation failure of its new.
    // The residency takes the split with the model and plans it borrows and
    // builds ReleasableMemory over them inside its Storage: a later failure
    // or teardown destroys that as one unit, callbacks before program,
    // plans and model images/stores/writers.
    ModelResidency residency(std::move(stratum.loaded), std::move(*stratum.operators),
                             std::move(stratum.split));
    residency.storage_->pending = std::move(stratum.pending);
    residency.storage_->outcome = stratum.outcome;
    residency.storage_->cancelled = config.cancelled;
    auto result = std::unique_ptr<RuntimeResources>(new RuntimeResources(
        std::move(disk.persistent), std::move(backend), std::move(readers),
        std::move(residency), std::move(memoryPlan), std::move(stratum.identity),
        std::move(memoryGovernor), startClaim, std::move(startScope), std::move(kvPages), std::move(stateStorage),
        std::move(kvTier), std::move(disk.space), std::move(kvPool), std::move(cache),
        std::move(writeBehind), std::move(stratum.outcome), std::move(blockCache),
        std::move(historyStream), config.kvSpillAlways, config.verifyRows));
    const auto *experts = result->residency_.model().expertStore();
    const auto *table = result->residency_.model().streamedTable();
    const auto stats = experts ? experts->stats() : model::ExpertStoreStats{};
    const auto &options = stratum.options;
    result->placement_ = std::make_unique<ResolvedPlacement>(ResolvedPlacement{
        options.streamedTableBytes, options.expertMemoryBytes, options.expertFloorBytes,
        options.expertFloorShare, stats.capBytes, stats.floorBytes,
        table ? table->committedBytes() : 0, config.int8Activations,
        model::RuntimeGeometry::from(result->residency_.model(), config.kvFormat, result->stateStorage_->layout().target,
                                     model::StreamedParts::loaded(result->residency_.model(), spill.enabled),
                                     budget.maximumBatchWidth), config.cacheDisk});
    result->adoptPersistentCache();
    return result;
  } catch (const RuntimeResourcesError &) {
    throw;
  } catch (const metal::MetalAllocationError &error) {
    throw RuntimeResourcesError(RuntimeResourceStage::StorageAllocation,
                                error.what(),
                                memoryPlan.breakdown().describe(),
                                resourceAllocationFailure(error.failure()));
  } catch (const metal::MetalBackendError &error) {
    // A command before any warmup: the Neural Engine split's setup and
    // calibration.
    throw RuntimeResourcesError(RuntimeResourceStage::StorageAllocation, error,
                                memoryPlan.breakdown().describe());
  } catch (const std::exception &error) {
    throw RuntimeResourcesError(RuntimeResourceStage::StorageAllocation,
                                error.what(),
                                memoryPlan.breakdown().describe());
  }
}

RuntimeResources::~RuntimeResources() {
  stopProbation();
  if (persistentCache_.directory) {
    persistentCache_.kv->seal();
    persistentCache_.states->seal();
  }
}

void RuntimeResources::adoptPersistentCache() {
  if (!persistentCache_.directory)
    return;
  CacheDirectory &directory = *persistentCache_.directory;
  if (!directory.coldReason().empty())
    logLine("Persistent cache emptied: ", directory.coldReason(), ".");
  std::vector<PersistedKv> blocks;
  for (const model::SlotRecord &record : persistentCache_.kv->records())
    blocks.push_back({record.label, [this, record] { return kvTier_->adopt(record); }});
  std::vector<PersistedState> states;
  // T006's state adoption still reads synchronously through existing staging
  // before finishAdoption(). T035 must validate SlotFile-adoption ordering,
  // staging/write sequencing and failed/cancelled restores; T007 changes none
  // of those semantics and its ownership tests do not establish their safety.
  for (const model::SlotRecord &record : persistentCache_.states->records())
    states.push_back({record.label, [this, record](uint32_t tokens) {
                        return stateStorage_->adopt(record, tokens);
                      }});
  const CacheAdoption adoption = cache_->adopt(std::move(blocks), std::move(states));
  persistentCache_.kv->finishAdoption();
  persistentCache_.states->finishAdoption();
  logLine("Persistent cache ", directory.path().string(), ": took back ", adoption.states,
          " restore points over ", adoption.blocks, " KV blocks (", adoption.bytes / kMiB,
          " MiB); left ", adoption.dropped, " copies behind.",
          directory.uncleanExit() ? " The last process did not stop cleanly." : "");
}

void RuntimeResources::beginServing() {
  startScope_.reset();
  memoryGovernor_->ledger().close(startClaim_);
  if (beginServingTest_) beginServingTest_();
  CacheDirectory *directory = persistentCache_.directory.get();
  if (!directory)
    return;
  try {
    directory->beginServing();
  } catch (const std::exception &error) {
    logLine("Persistent cache cannot mark this process serving (", error.what(),
            "); the next start will not know how it ended.");
    return;
  }
  probation_ = std::thread([this, directory] {
    std::unique_lock lock(probationMutex_);
    if (probationWake_.wait_until(lock, AwakeClock::now() + kProbation,
                                  [this] { return probationStopped_; }))
      return;
    try {
      directory->endProbation();
    } catch (const std::exception &error) {
      logLine("Persistent cache probation did not end (", error.what(), ").");
    }
  });
}

void RuntimeResources::engineFailed() noexcept {
  CacheDirectory *directory = persistentCache_.directory.get();
  if (!directory)
    return;
  // A probation that has not ended yet ends failed.
  stopProbation();
  try {
    directory->engineFailed();
  } catch (const std::exception &error) {
    logLine("Persistent cache cannot record the engine's failure (", error.what(), ").");
  }
}

void RuntimeResources::stopProbation() noexcept {
  {
    std::lock_guard lock(probationMutex_);
    probationStopped_ = true;
  }
  probationWake_.notify_all();
  if (probation_.joinable())
    probation_.join();
}

bool RuntimeResources::closePersistentCache() {
  if (!persistentCache_.directory)
    return true;
  stopProbation();
  // Each file runs its operations in order, a freed slot's punch, which clears
  // its record, first; no copy goes, and no punch starts, past kDrain.
  const auto drainEnd = AwakeClock::now() + supervision::kDrain;
  cache_->closePersistentTier(drainEnd);
  persistentCache_.kv->seal(drainEnd);
  const auto kv = persistentCache_.kv->synchronize({});
  const auto states = persistentCache_.states->synchronize({});
  const bool kvSynchronized = kv->wait();
  if (!states->wait() || !kvSynchronized)
    return false;
  try {
    persistentCache_.directory->close();
  } catch (const std::exception &) {
    return false;
  }
  return true;
}

const AneFfnOutcome &RuntimeResources::aneFfnOutcome() const noexcept {
  if (residency_.storage_) return residency_.storage_->outcome;
  return calibration_ ? calibration_->outcome : aneFfnOutcome_;
}

bool RuntimeResources::aneFfnPending() const noexcept {
  return residency_.storage_ && residency_.storage_->pending.has_value();
}

void RuntimeResources::finishAneFfn(double prefillMilliseconds, model::RuntimeModel &runtime) {
  if (!aneFfnPending()) throw std::logic_error("the Neural Engine split was not left to set up");
  auto &storage = *residency_.storage_;
  AneFfnTiming timing;
  timing.cancelled = storage.cancelled;
  timing.buffers = [&runtime](const AneFfnTiming::Use &use) { runtime.withPrefillFfn(use); };
  AneFfnFinished finished = engine::finishAneFfn(
      aneFfnModel(*backend_, storage.model, storage.operators, cacheIdentity_.kvLayout.format,
                  cacheIdentity_.buildId, std::move(timing)),
      *storage.pending, prefillMilliseconds, storage.cancelled);
  // Install in the existing stable owner; never replace ReleasableMemory.
  runtime.setAneFfn(finished.split.get());
  storage.aneFfn = std::move(finished.split);
  storage.outcome = std::move(finished.outcome);
  storage.pending.reset();
}

std::optional<model::RuntimeContext> RuntimeResources::modelContext() {
  return modelContext(residency_);
}

ReleasableMemory *RuntimeResources::releasableMemory() noexcept {
  return residency_.releasableMemory();
}

std::pair<uint64_t, uint64_t> RuntimeResources::retainedMemoryBytes() const {
  resourceAuthority_.check("sample retained backing");
  return {kvPages_->actualAllocatedBytes(), stateStorage_->actualAllocatedBytes()};
}

// [T031 prerequisite] The same RuntimeContext over one private residency this
// owner does not hold: ONLY the model, plans and ANE split are the candidate's;
// the backend, KV pages, state storage, block cache, history stream, verify
// rows and the retained governor's growth admission stay this graph's, so a
// RuntimeModel built here executes against the retained storage exactly as
// the published one does. Absent private residency reports absence.
std::optional<model::RuntimeContext>
RuntimeResources::modelContext(ModelResidency &privateResidency) {
  if (!privateResidency.storage_)
    return std::nullopt;
  const std::string key = model::stepCostsKey(privateResidency.model(), *kvPages_, *stateStorage_,
      privateResidency.operators(), *backend_, cacheIdentity_.buildId);
  const bool warm = &privateResidency != &residency_;
  const auto *accepted = warm ? calibration_.get() : nullptr;
  if (accepted && accepted->key != key)
    throw std::invalid_argument("accepted StepCosts key differs from the rebuilt runtime");
  return model::RuntimeContext{
      *backend_,
      privateResidency.model(),
      *kvPages_,
      *stateStorage_,
      privateResidency.operators(),
      privateResidency.aneFfn(),
      blockCache_.get(),
      historyStream_.get(),
      verifyRows_,
      [key, warm, accepted](uint32_t lanes) -> std::optional<std::string> {
        if (!warm) return ane::recall(key + std::to_string(lanes));
        if (!accepted || !lanes || lanes > accepted->tables.size()) return std::nullopt;
        return accepted->tables[lanes - 1];
      },
      [key](uint32_t lanes, std::string_view line) { ane::remember(key + std::to_string(lanes), line); },
      [key](uint32_t lanes) { ane::forget(key + std::to_string(lanes)); },
      memoryPlan_.breakdown().maximumBatchWidth,
  };
}

EngineSpillConfig RuntimeResources::spillConfig() const noexcept {
  const KvSpillPlan &spill = memoryPlan_.breakdown().kvSpill;
  return {.capable = spill.enabled,
          .always = spillAlways_,
          .denseTokens = spill.densePages * kv::kPageTokens,
          .geometry = memoryPlan_.spillGeometry()};
}

std::optional<KvSpillSnapshot> RuntimeResources::kvSpillSnapshot() const {
  if (!memoryPlan_.breakdown().kvSpill.enabled)
    return std::nullopt;
  return cache_->spillSnapshot();
}

std::optional<model::KvBlockCacheStats> RuntimeResources::kvBlockCacheStats() const {
  if (blockCache_) return blockCache_->stats();
  return std::nullopt;
}

std::optional<model::KvHistoryStreamStats> RuntimeResources::kvHistoryStreamStats() const {
  if (historyStream_) return historyStream_->stats();
  return std::nullopt;
}

std::optional<model::SparseRowStats> RuntimeResources::streamedTableStats() const {
  // Absent residency is reported as "no table", like modelResident() being
  // false; a present one distinguishes a genuine no-table model (also nullopt)
  // via modelResident().
  if (!residency_.storage_)
    return std::nullopt;
  if (const model::SparseRowStore *table = residency_.model().streamedTable()) return table->stats();
  return std::nullopt;
}

std::optional<model::ExpertStoreStats> RuntimeResources::streamedExpertStats() const {
  if (!residency_.storage_)
    return std::nullopt;
  if (const model::ExpertStore *experts = residency_.model().expertStore()) return experts->stats();
  return std::nullopt;
}

// [T024] The lifecycle safe point's hand-off to the designated disposal path:
// the model-bound stratum (loaded model, plans, ANE split, idle-weight
// callbacks) moves out as one unit, in the same reverse-destruction order the
// class comment gives (callbacks -> ANE program -> plans -> model), and this
// residency keeps reporting absence (the T009 absence contract) until the
// recovery adoption protocol establishes one again. Only the residency-worker
// disposal destroys what came out, under its claimed Worker interval; nothing
// here drains, destroys or adopts anything by itself.
void RuntimeResources::captureRecoveryCalibration(const model::RuntimeModel &runtime) {
  if (!residency_.storage_ || aneFfnPending())
    throw std::logic_error("cannot capture an unfinished residency's calibration");
  auto accepted = std::make_unique<AcceptedCalibration>();
  accepted->key = model::stepCostsKey(residency_.model(), *kvPages_, *stateStorage_,
                                     residency_.operators(), *backend_, cacheIdentity_.buildId);
  accepted->tables = runtime.acceptedStepCosts();
  accepted->prefillRows = runtime.prefillRowClasses();
  accepted->outcome = aneFfnOutcome();
  if (const auto *split = residency_.aneFfn())
    accepted->split = split->operatingState();
  else if (calibration_ && calibration_->split && calibration_->split->stopped)
    accepted->split = calibration_->split;
  calibration_ = std::move(accepted);
}

void RuntimeResources::prepareWarmRecovery(ModelResidency &residency, model::RuntimeModel &runtime) {
  if (!calibration_) return;
  if (runtime.acceptedStepCosts() != calibration_->tables ||
      runtime.prefillRowClasses() != calibration_->prefillRows)
    throw std::runtime_error("rebuilt runtime cannot use the accepted calibration");
  if (!calibration_->split || calibration_->split->stopped) return;
  auto &storage = *residency.storage_;
  const auto &accepted = *calibration_->split;
  AneFfnTiming timing{
      .cancelled = storage.cancelled,
      .buffers = [&runtime](const AneFfnTiming::Use &use) { runtime.withPrefillFfn(use); }};
  const auto model = aneFfnModel(*backend_, storage.model, storage.operators, cacheIdentity_.kvLayout.format,
                                 cacheIdentity_.buildId, std::move(timing));
  if (!model.prepare)
    throw std::runtime_error("rebuilt model cannot prepare its accepted Neural Engine split");
  if (storage.cancelled && storage.cancelled())
    throw std::runtime_error("warm recovery cancelled");
  AneFfnPrepared prepared;
  const auto admitted = memoryGovernor_->allocationAdmission()(
      ops::AneFfn::plannedBytes(model::aneFfnLayers(storage.model), accepted.shares),
      [&] { prepared = model.prepare(accepted.shares, accepted.rows, false); });
  if (!admitted)
    throw metal::MetalAllocationError("unable to admit the accepted Neural Engine split", admitted.failure);
  if (!prepared.split)
    throw std::runtime_error("accepted Neural Engine split preparation produced no program");
  prepared.split->restoreOperatingState(accepted);
  runtime.setAneFfn(prepared.split.get());
  storage.aneFfn = std::move(prepared.split);
  if (storage.cancelled && storage.cancelled())
    throw std::runtime_error("warm recovery cancelled");
}

ModelResidency RuntimeResources::releaseModelResidency() noexcept {
  return std::move(residency_);
}

// [T031 prerequisite] The private residency a recovery assembles against this
// retained graph, for a candidate to carry while the published slot stays
// empty. The backend and governor demand this thread's authority over the
// domain, so the construction runs only under a claimed interval of this
// graph's lease (Worker, when a residency operation built it); a first
// construction's own Owner interval is the only other lawful holder, and that
// path belongs to create(). The shared loader reports the RETAINED tier rather
// than opening another, reuses the retained SSD readers, and allocates only
// this stratum: any failure retires exactly what it allocated, in the split
// -> plans -> model order, with every retained object untouched. The gate below
// REFUSES a rebuild whose model/KV/state identity does not match this graph's
// before anything can move anywhere: recovery never rebuilds retained storage.
ModelResidency RuntimeResources::buildModelResidency(const RuntimeResourcesConfig &config,
                                                     uint32_t requestedContextTokens,
                                                     const std::function<bool()> &cancelled,
                                                     bool keepWorkerInterrupt) {
  ModelStratum stratum;
  const auto claim = memoryGovernor_->ledger().open({.cls = ClaimClass::Floor});
  struct CloseClaim {
    MemoryLedger &ledger;
    ClaimId id;
    ~CloseClaim() { ledger.close(id); }
  } close{memoryGovernor_->ledger(), claim};
  const MemoryGovernor::Scope floor(*memoryGovernor_, claim);
  const auto &budget = memoryPlan_.breakdown();
  try {
    const auto admitted = memoryGovernor_->allocationAdmission()(
        budget.targetWeightsBytes + budget.draftWeightsBytes + budget.visionWeightsBytes,
        [&] { stratum = loadModelStratum(*backend_, config, requestedContextTokens, cancelled, this); });
    if (!admitted)
      throw metal::MetalAllocationError("unable to admit the resolved recovery weights", admitted.failure);
  } catch (...) {
    ops::AneFfn::waitForPreparation(*backend_);
    // The construction's cooperative wait interrupt goes back to the graph's
    // own startup predicate, whatever the load, plan or split threw.
    backend_->setWaitInterrupt(config.cancelled);
    backend_->setOperationGuard({});
    throw;
  }
  if (!keepWorkerInterrupt) {
    backend_->setWaitInterrupt(config.cancelled);
    backend_->setOperationGuard({});
  }
  const EngineMemoryBreakdown &kept = memoryPlan_.breakdown();
  // The gate a rebuild must pass before it exists as anything: this graph's
  // identity (model manifests, build, KV layout, RoPE) and the retained
  // geometry the plan was assembled with -- one lane's state, the KV page and
  // extent geometry, the SSD cache's state staging, the streamed table's charge
  // and the spill policy. A mismatch fails closed here; recovery never rebuilds
  // retained storage, and the disposable stratum retires in the loader's own
  // order.
  if (!stratum.plan)
    throw RuntimeResourcesError(RuntimeResourceStage::MemoryPlanning,
                                "a recovery residency built without a memory plan",
                                kept.describe(), RuntimeResourceFailure::EngineCapacity);
  const EngineMemoryBreakdown &made = stratum.plan->breakdown();
  if (!(stratum.identity == cacheIdentity_) || made.laneStateBytes != kept.laneStateBytes ||
      made.kvPageBytes != kept.kvPageBytes || made.kvExtentPages != kept.kvExtentPages ||
      made.kvExtentBytes != kept.kvExtentBytes || made.stateStagingBytes != kept.stateStagingBytes ||
      made.streamedTableBytes != kept.streamedTableBytes ||
      made.kvSpill.enabled != kept.kvSpill.enabled) {
    throw RuntimeResourcesError(
        RuntimeResourceStage::MemoryPlanning,
        "a recovery residency is incompatible with this graph: its rebuilt model identity or "
        "KV/state geometry does not match the retained one",
        kept.describe(), RuntimeResourceFailure::EngineCapacity);
  }
  ModelResidency result(std::move(stratum.loaded), std::move(*stratum.operators),
                        std::move(stratum.split));
  result.storage_->pending = std::move(stratum.pending);
  result.storage_->outcome = std::move(stratum.outcome);
  result.storage_->cancelled = cancelled;
  return result;
}

// [T031 prerequisite] The checked gate before a residency move into this
// owner's EMPTY slot: the candidate must hold a stratum, that stratum's loaded
// model must carry `expectedIdentity` -- the identity its own construction
// reported against -- and this graph must agree with that identity; the slot
// must be empty, since an adoption never replaces a live stratum. Non-throwing:
// a malformed candidate, an unknown identity or a live slot all refuse, and the
// caller's residency stays intact for the rollback path.
bool RuntimeResources::canAdoptModelResidency(const ModelResidency &candidate,
                                              const RuntimeCacheIdentity &expectedIdentity) const noexcept {
  if (!candidate.storage_ || residency_.storage_)
    return false;
  try {
    const model::LoadedModel &loaded = candidate.model();
    requireLoadedModel(loaded);
    const auto identity = makeRuntimeCacheIdentity(
        loaded.manifestFingerprintSha256, loaded.targetManifestFingerprint(),
        expectedIdentity.buildId, loaded.targetKvLayout(expectedIdentity.kvLayout.format),
        loaded.descriptor.ropeScaling);
    return identity == expectedIdentity && identity == cacheIdentity_ &&
           loaded.stateLayout(stateStorage_->layout().target.format,
                              stateStorage_->layout().target.cachedCodes) == stateStorage_->layout();
  } catch (...) {
    return false;
  }
}

// Moves a private residency into the empty slot only through that gate: false
// with the candidate untouched when it refuses. What an adoption rebinds or
// announces beyond this move is T031/T033's; nothing is opened here.
bool RuntimeResources::adoptModelResidency(ModelResidency &&candidate,
                                           const RuntimeCacheIdentity &expectedIdentity) noexcept {
  if (!canAdoptModelResidency(candidate, expectedIdentity))
    return false;
  residency_ = std::move(candidate);
  return true;
}

AneFfnSnapshot RuntimeResources::aneFfnSnapshot() const {
  if (!residency_.aneFfn()) {
    if (calibration_ && calibration_->split && calibration_->split->stopped)
      return {.state = AneFfnSnapshot::State::Stopped, .reason = *calibration_->split->stopped};
    return {.reason = aneFfnOutcome().reason};
  }
  const auto *split = residency_.aneFfn();
  const bool stopped = split->retired();
  const ops::AneFfn::Served &served = split->served();
  return {stopped ? AneFfnSnapshot::State::Stopped : AneFfnSnapshot::State::Split,
          stopped ? split->reason() : aneFfnOutcome().reason,
          aneFfnShare(),
          split->minimumRows(),
          served.commands,
          served.evaluations,
          served.milliseconds};
}

std::optional<ActualMemoryReport>
RuntimeResources::actualMemoryReport(const model::ModelMemoryActual &modelMemory) const {
  if (!residency_.storage_)
    return std::nullopt;
  ActualMemoryReport report;
  report.targetWeightsBytes = residency_.model().targetActualAllocatedBytes();
  report.draftWeightsBytes = residency_.model().draft.actualAllocatedBytes;
  report.visionWeightsBytes = residency_.model().vision.actualAllocatedBytes;
  report.stateAllocatedBytes = modelMemory.stateActualAllocatedBytes;
  report.sharedPrefillBytes = modelMemory.sharedPrefillActualAllocatedBytes;
  report.sharedDecodeBytes = modelMemory.sharedDecodeActualAllocatedBytes;
  if (kvPool_->allocatedBytes() != kvPages_->actualAllocatedBytes()) {
    throw std::logic_error("the KV pool and its storage disagree on allocated extents");
  }
  report.kvAllocatedBytes = kvPool_->allocatedBytes();
  if (blockCache_) {
    const model::KvBlockCacheStats hot = blockCache_->stats();
    report.spilledKvHotBytes = hot.bytes;
    report.spilledKvTableBytes += hot.tableBytes;
  }
  if (historyStream_) {
    const model::KvHistoryStreamStats staging = historyStream_->stats();
    report.spilledKvStagingBytes = staging.stagingBytes;
    report.spilledKvTableBytes += staging.tableBytes;
  }
  report.stateStagingBytes = modelMemory.stateStagingBytes;
  if (const auto *split = residency_.aneFfn()) report.aneFfnBytes = split->allocatedBytes();
  if (const auto table = streamedTableStats()) report.streamedTableBytes = table->cacheBytes;
  // Optional warmup may end with a rolled-back allocation and no subsequent
  // command. Refresh the current counts after that rollback; peaks stay intact.
  metal::MetalMemoryStats memory = backend_->refreshMemoryStats();
  report.backendAllocatedBytes = memory.allocatedBytes;
  report.deviceCurrentAllocatedBytes = memory.deviceCurrentAllocatedBytes;
  report.devicePeakAllocatedBytes = memory.devicePeakAllocatedBytes;
  // A capacity-limited warmup can roll back a partial allocation before it
  // returns a result; the backend's own high-water mark keeps it.
  report.backendPeakAllocatedBytes = memory.peakAllocatedBytes;
  return report;
}

AneFfnModel aneFfnModel(metal::MetalBackend &backend, const model::LoadedModel &loaded,
                        const ops::ExecutionPlans &operators, kv::Format format, std::string_view buildId,
                        AneFfnTiming timing) {
  auto layers = std::make_shared<const std::vector<ops::SwiGluProjections>>(model::aneFfnLayers(loaded));
  AneFfnModel model;
  model.dense = !layers->empty();
  if (!model.dense) return model;
  if (const char *reason = ops::AneFfn::unsupported(*layers)) {
    model.unsupported = reason;
    return model;
  }
  model.unavailable = [] { return ane::unavailable(); };
  model.units = ops::AneFfn::units(*layers);
  model.layers = static_cast<uint32_t>(layers->size());
  model.plannedBytes = [layers](uint32_t aneUnits) {
    return ops::AneFfn::plannedBytes(*layers, {aneUnits, aneUnits});
  };
  const auto on = [&backend, &loaded, &operators, format, buffers = timing.buffers](const AneFfnTiming::Use &use) {
    if (buffers)
      buffers(use);
    else
      model::withPrefillArena(backend, loaded, operators, format, use);
  };
  const ops::Linear &linear = operators.linear();
  const std::function<bool()> cancelled = timing.cancelled;
  // A measurement of the split on the buffers `on` hands it.
  const auto measured = [&backend, &linear, layers, cancelled, on](const auto &measure) {
    on([&](const ops::PrefillFfnBuffers &ffn, const std::array<metal::MetalBuffer, 2> &hidden) {
      ops::ane_ffn::Measurement measurement(backend, linear, *layers, ffn, hidden, cancelled);
      measure(measurement);
    });
  };
  model.time = [measured] {
    ops::ane_ffn::Timings timings;
    measured([&](ops::ane_ffn::Measurement &measurement) { timings = measurement.time(); });
    return timings;
  };
  model.timeAt = [measured](uint32_t aneUnits) {
    ops::ane_ffn::Timing timing;
    measured([&](ops::ane_ffn::Measurement &measurement) { timing = measurement.time(aneUnits); });
    return timing;
  };
  model.prepare = [&backend, &linear, layers, cancelled, on](ops::AneFfn::Shares shares, ops::AneFfn::Rows rows,
                                                             bool timeChunks) {
    AneFfnPrepared prepared;
    try {
      on([&](const ops::PrefillFfnBuffers &ffn, const std::array<metal::MetalBuffer, 2> &hidden) {
        // The chunks are timed on a split of their own before this one is
        // made, so that no two splits are held at once.
        if (timeChunks)
          prepared.chunks =
              ops::ane_ffn::Measurement(backend, linear, *layers, ffn, hidden, cancelled).chunks(shares);
        prepared.split = std::make_unique<ops::AneFfn>(backend, linear, *layers, shares, rows, cancelled);
        prepared.error = prepared.split->verify(*layers, ffn, hidden);
      });
    } catch (...) {
      prepared.split.reset();
      ops::AneFfn::waitForPreparation(backend);
      throw;
    }
    return prepared;
  };
  const std::string key = ops::AneFfn::calibrationKey(*layers, linear) + " device " +
                          backend.capabilities().deviceName + " macos " +
                          [[NSProcessInfo processInfo] operatingSystemVersionString].UTF8String + " build " +
                          std::string(buildId) + " most ";
  model.recall = [key](uint32_t maxAneUnits) -> std::optional<ops::ane_ffn::Calibration> {
    const std::optional<std::string> line = ane::recall(key + std::to_string(maxAneUnits));
    return line ? ops::ane_ffn::Calibration::parse(*line) : std::nullopt;
  };
  model.remember = [key](uint32_t maxAneUnits, const ops::ane_ffn::Calibration &calibration) {
    return ane::remember(key + std::to_string(maxAneUnits), calibration.text());
  };
  model.healthy = [&backend] { return backend.healthy(); };
  return model;
}

} // namespace splash::engine
