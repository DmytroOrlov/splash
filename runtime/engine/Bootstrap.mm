#include "engine/Bootstrap.hpp"
#include "StderrLine.hpp"

#include <algorithm>
#include <atomic>
#include <cmath>
#include <span>
#include <sstream>
#include <thread>
#include <utility>
#include <variant>

namespace splash::engine {
namespace {

// macOS counts what Metal frees as available a moment later; a start's last check of the reserve waits for it.
constexpr auto kMemoryReleaseWait = std::chrono::seconds(2);
constexpr auto kMemoryReleasePoll = std::chrono::milliseconds(100);

RuntimeBootstrapReport reportForPlan(const EngineMemoryPlan &plan) {
  RuntimeBootstrapReport report;
  report.budgetDescription = plan.breakdown().describe();
  return report;
}

// `why`, and the advice where another process holds the memory.
std::string startFailureMessage(protocol::StartFailureKind kind, std::string why) {
  return kind == protocol::StartFailureKind::CommandMemory ? startMemoryRefusal(why) : why;
}

[[noreturn]] void fail(RuntimeBootstrapReport report,
                       RuntimeBootstrapStage stage, std::string message) {
  report.stage = stage;
  report.message = startFailureMessage(report.kind, std::move(message));
  throw RuntimeBootstrapError(std::move(report));
}

[[noreturn]] void fail(RuntimeBootstrapReport report, RuntimeBootstrapStage stage, const std::string &what,
                       const std::exception &error) {
  report.kind = startFailureKind(error);
  fail(std::move(report), stage, what + error.what());
}

} // namespace

std::string_view runtimeBootstrapStageName(RuntimeBootstrapStage stage) {
  switch (stage) {
  case RuntimeBootstrapStage::ResourceAssembly:
    return "resource_assembly";
  case RuntimeBootstrapStage::ModelCreation:
    return "model_creation";
  case RuntimeBootstrapStage::MaximumPrefill:
    return "maximum_prefill";
  case RuntimeBootstrapStage::PrefillRowClasses:
    return "prefill_row_classes";
  case RuntimeBootstrapStage::DecodeWarmup:
    return "decode_warmup";
  case RuntimeBootstrapStage::CompositeStateRestore:
    return "composite_state_restore";
  case RuntimeBootstrapStage::AneFfnSetUp:
    return "ane_ffn_set_up";
  case RuntimeBootstrapStage::MemoryAudit:
    return "memory_audit";
  case RuntimeBootstrapStage::Ready:
    return "ready";
  }
  return "unknown";
}

std::string RuntimeBootstrapReport::describe() const {
  std::ostringstream out;
  out << (stage == RuntimeBootstrapStage::Ready ? "runtime bootstrap ready"
                                                : "runtime bootstrap failed")
      << " [" << runtimeBootstrapStageName(stage);
  if (resourceStage)
    out << '/' << runtimeResourceStageName(*resourceStage);
  out << "]: " << message;
  if (!memoryAudit.message.empty()) {
    out << '\n' << memoryAudit.describe();
  }
  if (!budgetDescription.empty())
    out << '\n' << budgetDescription;
  return out.str();
}

RuntimeBootstrapError::RuntimeBootstrapError(RuntimeBootstrapReport report)
    : std::runtime_error(report.describe()), report_(std::move(report)) {}

RuntimeBootstrapError::RuntimeBootstrapError(const RuntimeResourcesError &error)
    : RuntimeBootstrapError(RuntimeBootstrapReport{.resourceStage = error.stage(),
                                                   .kind = error.kind(),
                                                   .message = startFailureMessage(error.kind(), error.what()),
                                                   .budgetDescription = error.budgetDescription(),
                                                   .shortfall = error.shortfall()}) {}

std::optional<StartupRetryWindow::Clock::time_point>
StartupRetryWindow::retryUntil(const RuntimeBootstrapReport &failure,
                               Clock::time_point now) {
  if (failure.kind != protocol::StartFailureKind::HostMemory &&
      failure.kind != protocol::StartFailureKind::DriverAllocation)
    return std::nullopt;
  const std::pair reached{failure.stage, failure.resourceStage};
  if (!deadline_ || reached > reached_) {
    deadline_ = now + length_;
    reached_ = reached;
  }
  if (now >= *deadline_)
    return std::nullopt;
  return deadline_;
}

protocol::ProtocolLimits protocolLimitsFor(
    const model::ModelCapabilities &capabilities, uint32_t maxContext) noexcept {
  protocol::ProtocolLimits limits;
  limits.maxPromptTokens = maxContext;
  limits.maxLogicalOutputTokens = maxContext;
  limits.maxTokenBatch = model::ExecutionLimits::maximumStepTokens;
  // One mask row at a lane's anchor and one after each of its verify rows.
  limits.maxSimulationTokens = model::ExecutionLimits::targetVerifyRows;
  limits.maxMaskWords = model::maskWordsPerToken(capabilities.vocabularySize) *
                        (model::ExecutionLimits::targetVerifyRows + 1);
  limits.imagePatchPixels = capabilities.imagePatchPixels;
  limits.videoPool = capabilities.videoPool;
  limits.imageRowBreaks = capabilities.imageRowBreaks;
  return limits;
}

protocol::ReadyEvent readyEventFor(const model::ModelDescriptor &model,
                                   const EngineConfig &engine,
                                   const protocol::ProtocolLimits &limits, uint32_t lanes) {
  const std::span<const uint32_t> stops = std::visit(
      [](const auto &layout) { return layout.stopTokens.tokens(); }, model.target);
  return {.maxConcurrentRequests = lanes,
          .maxContextTokens = engine.maxContext,
          .vision = engine.maxImagePatches != 0,
          .vocabularySize = model.capabilities.vocabularySize,
          .stopTokens = {stops.begin(), stops.end()},
          .maskRows = limits.maxSimulationTokens + 1};
}

protocol::StartFailedEvent startFailedEvent(const RuntimeBootstrapReport &report) {
  return {report.kind, report.shortfall.value_or(protocol::StartShortfall{}), report.message};
}

// Only a first AC after a cold start needs a new graph. Never rebuild it on a warm transition.
struct ServingRuntime::Prepared {
  std::unique_ptr<RuntimeResources> resources;
  std::unique_ptr<model::RuntimeModel> model;
  std::unique_ptr<Engine> engine;
  EngineConfig config;
  protocol::ReadyEvent ready;
  RuntimeBootstrapReport report;

  ~Prepared() {
    if (resources)
      resources->stop();
  }
};

ServingRuntime::ServingRuntime(std::unique_ptr<NativeRuntime> loop, protocol::ReadyEvent ready,
                               std::function<double()> loopMaxTick)
    : nativeLoop_(std::move(loop)), ready_(std::move(ready)), loopMaxTick_(std::move(loopMaxTick)) {
  nativeLoop_->serveStatus([this] { return statusJson(); });
}

ServingRuntime::~ServingRuntime() {
  nativeLoop_->stopPower();
  if (resources_)
    resources_->stop();
}

void ServingRuntime::install(Prepared &graph) {
  resources_ = std::move(graph.resources);
  model_ = std::move(graph.model);
  report_ = std::move(graph.report);
  nativeLoop_->installEngine(std::move(graph.config), std::move(graph.engine), graph.ready.repliesFile);
  memoryControl_.emplace(resources_->memoryGovernor(), resources_->backend(), *nativeLoop_);
  sampleThermalState();
}

void ServingRuntime::beginMetalServing() {
  resources_->backend().setOperationGuard({});
  resources_->backend().beginServing();
}

void ServingRuntime::announceReady() {
  if (resources_)
    beginMetalServing();
  nativeLoop_->announceReady(ready_);
  if (resources_)
    resources_->beginServing();
}

StatusSample ServingRuntime::statusSample() {
  // Status can arrive during GPU work, so it reads cached samples and does not refresh them.
  metal::MetalBackend &backend = resources_->backend();
  const bool healthy = backend.healthy();
  StatusSample sample{.engine = nativeLoop_->statusSnapshot(),
                      .resourceWait = nativeLoop_->resourceWaitSnapshot(),
                      .weights = nativeLoop_->weightsSnapshot(),
                      .metrics = nativeLoop_->metricsSnapshot(),
                      .telemetry = model_->telemetry(),
                      .metalMemory = backend.memoryStats(),
                      .metalHealthy = healthy,
                      .metalFailureReason = healthy ? std::string{} : backend.unhealthyReason(),
                      .pipelinesCreatedWhileServing = backend.pipelinesCreatedWhileServing(),
                      .memoryGovernor = resources_->memoryGovernor().snapshot(),
                      .aneFfn = resources_->aneFfnSnapshot(),
                      .thermalState = thermalState_.state(),
                      .loopMaxTickMilliseconds = loopMaxTick_(),
                      .streamedTable = resources_->streamedTableStats(),
                      .streamedExperts = resources_->streamedExpertStats()};
  sample.cacheDamage = model::slotFileDamage();
  if (std::optional<KvSpillSnapshot> spill = resources_->kvSpillSnapshot())
    sample.kvSpill = StatusSample::KvSpill{.cache = std::move(*spill),
                                           .blockCache = resources_->kvBlockCacheStats(),
                                           .historyStream = resources_->kvHistoryStreamStats()};
  return sample;
}

std::string ServingRuntime::statusJson() {
  const auto power = nativeLoop_->powerSnapshot();
  if (!resources_)
    return coldStatusJson(power.value(), nativeLoop_->gpuShare());
  StatusSample sample = power && power->borrowed ? frozen_.value() : statusSample();
  sample.engine.gpuSharePercent = nativeLoop_->gpuShare();
  if (power && power->phase == PowerPhase::Restoring)
    sample.weights.restoring = true;
  return runtimeStatusJson({.plan = resources_->memoryPlan(),
                            .cacheIdentity = resources_->cacheIdentity(),
                            .warmup = report_.warmup,
                            .memoryAudit = report_.memoryAudit},
                           sample, power);
}

void ServingRuntime::sampleThermalState() {
  const std::string transition = thermalState_.update(queryThermalState());
  if (!transition.empty())
    logLine(transition);
}

RuntimeBootstrapReport ServingRuntime::requireWarmup(
    const EngineMemoryPlan &memoryPlan, std::span<const uint32_t> prefillRowClasses,
    model::RuntimeModel &modelRuntime, KvPool &kvPool, WarmupProgress progress,
    ActualMemoryReporter memoryReporter, const std::function<uint32_t(double)> &setUp,
    const std::function<bool()> &superseded) {
  RuntimeBootstrapReport report = reportForPlan(memoryPlan);
  // Each step counts as done when it ends, whatever its outcome.
  protocol::WarmingEvent warming{.steps = static_cast<uint32_t>(prefillRowClasses.size()) +
                                          memoryPlan.breakdown().maximumBatchWidth + 2 + (setUp ? 1 : 0)};
  const auto checkpoint = [&] {
    progress(warming);
    if (superseded && superseded())
      throw RuntimeBootstrapError({.message = "warmup superseded by a power change"});
  };
  checkpoint();
  const auto ended = [&] {
    ++warming.stepsDone;
    checkpoint();
  };
  auto run = [&](RuntimeBootstrapStage stage, WarmupStepStatus &status,
                 auto &&operation, bool optional = false) {
    model::WarmupStepResult result;
    const std::string name(runtimeBootstrapStageName(stage));
    try {
      result = operation();
    } catch (const std::exception &error) {
      if (!optional || !dynamic_cast<const metal::MetalAllocationError *>(&error))
        fail(report, stage, name + " threw: ", error);
      status = WarmupStepStatus::MemoryLimited;
      ended();
      return model::WarmupStepResult{};
    } catch (...) {
      fail(report, stage, name + " threw an unknown exception");
    }
    if (!(result.wallSeconds > 0.0) || !std::isfinite(result.wallSeconds)) {
      std::string message = name + " did not complete a real measured path";
      if (!result.detail.empty())
        message += ": " + result.detail;
      fail(report, stage, std::move(message));
    }
    status = WarmupStepStatus::Complete;
    ended();
    return result;
  };

  double mostRowsMilliseconds = 0.0;
  {
    const KvPool::RunwayHold runway(kvPool);
    model::WarmupStepResult maximumPrefill =
        run(RuntimeBootstrapStage::MaximumPrefill, report.warmup.maximumPrefill,
            [&] {
              const double before = modelRuntime.telemetry().totalPrefillGpuSeconds;
              // The split's set-up needs the time of every layer.
              model::WarmupStepResult result =
                  modelRuntime.warmupPrefill(model::ExecutionLimits::prefillTokenBudget,
                                             setUp ? model::PrefillWarmup::Run : model::PrefillWarmup::RunFirstLayers);
              mostRowsMilliseconds = 1000.0 * (modelRuntime.telemetry().totalPrefillGpuSeconds - before);
              return result;
            });
    report.warmup.maximumPrefillDetail = maximumPrefill.detail;
    // A request would wait for these kernels. A class needs no more memory than the largest prefill, so it is required.
    for (const uint32_t rows : prefillRowClasses)
      run(RuntimeBootstrapStage::PrefillRowClasses, report.warmup.prefillRowClasses,
          [&] { return modelRuntime.warmupPrefill(rows, model::PrefillWarmup::PipelinesOnly); });
    const auto &budget = memoryPlan.breakdown();
    // Warms only the widths that fit now; this is no limit on concurrency when serving.
    const EngineMemoryPlan::Warmup fits = memoryPlan.warmup(kvPool.runwayPages());
    std::vector<uint32_t> unrun;
    for (uint32_t width = 1; width <= budget.maximumBatchWidth; ++width) {
      WarmupStepStatus &status = report.warmup.decodeBatches[width - 1];
      if (width > fits.decodeWidth ||
          (width > 1 && report.warmup.decodeBatches[width - 2] ==
                            WarmupStepStatus::MemoryLimited))
        status = WarmupStepStatus::MemoryLimited;
      if (status == WarmupStepStatus::Pending && modelRuntime.runsDecodeWarmup(width))
        run(RuntimeBootstrapStage::DecodeWarmup, status,
            [&] { return modelRuntime.warmupDecodeBatch(width); }, width > 1);
      else
        ended();
      if (status != WarmupStepStatus::Complete)
        unrun.push_back(width);
    }
    // Those not created here are created while serving.
    try {
      if (!unrun.empty())
        modelRuntime.prepareDecodeBatches(unrun, [&](uint32_t width) {
          WarmupStepStatus &status = report.warmup.decodeBatches[width - 1];
          if (status == WarmupStepStatus::Pending)
            status = WarmupStepStatus::Prepared;
        });
    } catch (const std::exception &error) {
      logWarning("The decode pipelines of some batch widths were not created at the start: ", error.what());
    }
    if (fits.restore) {
      run(RuntimeBootstrapStage::CompositeStateRestore, report.warmup.compositeStateRestore,
          [&] { return modelRuntime.warmupCompositeStateRestore(); }, true);
    } else {
      report.warmup.compositeStateRestore = WarmupStepStatus::MemoryLimited;
      ended();
    }
  }

  const auto audit = [&] {
    ActualMemoryReport actual;
    try {
      actual = memoryReporter();
    } catch (const std::exception &error) {
      fail(report, RuntimeBootstrapStage::MemoryAudit, "actual memory reporting failed: ", error);
    } catch (...) {
      fail(report, RuntimeBootstrapStage::MemoryAudit,
           "actual memory reporting failed with an unknown exception");
    }
    report.memoryAudit = auditActualMemory(memoryPlan, actual);
    if (!report.memoryAudit.valid) {
      fail(report, RuntimeBootstrapStage::MemoryAudit,
           report.memoryAudit.describe());
    }
  };
  audit();
  // The split joins last, when the engine holds the least memory. The second audit then sees it.
  if (setUp) {
    WarmupStepStatus status = WarmupStepStatus::Pending;
    run(RuntimeBootstrapStage::AneFfnSetUp, status, [&] {
      const auto started = AwakeClock::now();
      if (const uint32_t rows = setUp(mostRowsMilliseconds)) {
        const KvPool::RunwayHold runway(kvPool, kv::pagesOf(rows) * memoryPlan.model().targetKvLayout.blockPages());
        return modelRuntime.warmupPrefill(rows);
      }
      // More than zero even where the clock did not advance, as run() requires a measured time.
      return model::WarmupStepResult{"the GPU alone", std::max(millisecondsSince(started) / 1000.0, 1e-9), {}};
    }, true);
    audit();
  }
  report.stage = RuntimeBootstrapStage::Ready;
  report.message = "required warmup paths and memory audit passed";
  return report;
}

bool RuntimeBootstrapConfig::prepareWhileCurrent(
    const std::function<bool()> &stale, const std::function<void(RuntimeBootstrapConfig)> &prepare) const {
  if (!stale) {
    prepare(*this);
    return true;
  }
  if (stale())
    return false;
  // Some startup failures cross several layers of exception translation. Record
  // actual cancellation at a checkpoint, not a power change seen after a fault.
  // A retained ANE callback must stop checking the revision once preparation ends.
  auto interrupted = std::make_shared<std::atomic<bool>>(false);
  RuntimeBootstrapConfig attempt = *this;
  attempt.resources.superseded = [active = std::weak_ptr{interrupted}, stale] {
    auto flag = active.lock();
    if (!flag || !stale())
      return false;
    flag->store(true);
    return true;
  };
  try {
    prepare(std::move(attempt));
  } catch (const RuntimeBootstrapError &) {
    if (!interrupted->load() || (resources.cancelled && resources.cancelled()))
      throw;
    return false;
  }
  return !stale();
}

std::unique_ptr<ServingRuntime> ServingRuntime::start(
    RuntimeBootstrapConfig config,
    NativeRuntime::ByteSink output,
    std::function<double()> loopMaxTick) {
  if (!loopMaxTick)
    throw std::invalid_argument("the serving runtime was given no measure of its loop's ticks");
  const auto &options = config.resources;
  EngineConfig declared = config.nativeLoop.engine;
  if (!declared.maxContext)
    declared.maxContext = options.model.capabilities.maximumContextTokens;
  if (options.relaunchContext)
    declared.maxContext = std::min(declared.maxContext, options.relaunchContext);
  declared.maxImagePatches = options.model.hasVision() ? options.maximumImagePatches : 0;
  const auto limits = protocolLimitsFor(options.model.capabilities, declared.maxContext);
  auto runtime = std::unique_ptr<ServingRuntime>(new ServingRuntime(
      std::make_unique<NativeRuntime>(config.nativeLoop, std::move(output), limits),
      readyEventFor(options.model, declared, limits, options.lanes), std::move(loopMaxTick)));

  const auto gate = config.power;
  const Observation initial = gate ? gate->read() : Observation{Power::AC};
  if (initial.source == Power::AC) {
    std::function<bool()> stale;
    if (gate)
      stale = [gate, initial] { return gate->read() != initial; };
    std::shared_ptr<Prepared> graph;
    if (config.prepareWhileCurrent(stale, [&](RuntimeBootstrapConfig attempt) {
          graph = runtime->prepare(std::move(attempt), true);
        })) {
      runtime->install(*graph);
      runtime->ready_ = std::move(graph->ready);
      if (gate)
        runtime->ready_.maxContextTokens = declared.maxContext;
    }
  }
  if (gate) {
    auto *owner = runtime.get();
    PowerConfig power{.gate = gate};
    if (!runtime->loaded()) {
      power.load = [owner, config](std::function<bool()> stale) {
        std::shared_ptr<Prepared> graph;
        try {
          if (!config.prepareWhileCurrent(stale, [&](RuntimeBootstrapConfig attempt) {
                graph = owner->prepare(std::move(attempt), false);
              }))
            return PowerConfig::Candidate{};
        } catch (const RuntimeBootstrapError &error) {
          // The same two startup refusals are recoverable on a cold AC edge.
          using Kind = protocol::StartFailureKind;
          if (error.report().kind == Kind::HostMemory)
            throw metal::MetalAllocationError(error.what(), metal::AllocationFailure::HostPressure);
          if (error.report().kind == Kind::DriverAllocation)
            throw metal::MetalAllocationError(error.what());
          throw;
        }
        return PowerConfig::Candidate{
            .install = [owner, graph] {
              owner->install(*graph);
              owner->beginMetalServing();
            },
            .beginServing = [owner] { owner->resources_->beginServing(); }};
      };
    }
    power.capture = [owner] { owner->frozen_ = owner->statusSample(); };
    power.healthy = [owner] { return owner->loaded() && owner->resources().backend().healthy(); };
    runtime->nativeLoop().enablePower(std::move(power));
  }
  return runtime;
}

std::shared_ptr<ServingRuntime::Prepared> ServingRuntime::prepare(RuntimeBootstrapConfig config, bool warming) {
  auto graph = std::make_shared<Prepared>();
  auto &resources = graph->resources;
  try {
    resources = RuntimeResources::create(config.resources, config.nativeLoop.engine.maxContext);
  } catch (const RuntimeResourcesError &error) {
    throw RuntimeBootstrapError(error);
  }

  RuntimeBootstrapReport base = reportForPlan(resources->memoryPlan());
  const uint32_t planContext =
      resources->memoryPlan().maximumContextTokens();
  if (!planContext) {
    fail(std::move(base), RuntimeBootstrapStage::ModelCreation,
         "memory plan cannot hold one model token");
  }
  const uint32_t relaunchContext = config.resources.relaunchContext;
  if (relaunchContext) {
    // A relaunch keeps the context the server's first engine served, or serves less where the plan now holds less.
    if (relaunchContext > planContext)
      logLine("The memory plan holds ", planContext, " tokens of context, less than the ",
              relaunchContext, " the server's first engine served.");
    config.nativeLoop.engine.maxContext = std::min(relaunchContext, planContext);
  } else if (!config.nativeLoop.engine.maxContext) {
    config.nativeLoop.engine.maxContext = resources->aneFfnOutcome().context;
  }
  config.nativeLoop.engine.vocabularySize =
      config.resources.model.capabilities.vocabularySize;
  config.nativeLoop.engine.maxImagePatches =
      config.resources.model.hasVision() ? config.resources.maximumImagePatches
                                         : 0;
  config.nativeLoop.engine.imagePatchPixels = config.resources.model.capabilities.imagePatchPixels;
  if (config.nativeLoop.engine.maxImagePatches) {
    config.nativeLoop.engine.pixelStagingBytes =
        pixelStagingFor(config.resources.model.capabilities.videoPool, config.resources.maximumVideoBytes);
    // An image request whose vision memory and prompt do not fit together spills or is refused before it takes any.
    config.nativeLoop.engine.residentTokensBeside = [plan = resources->memoryPlan()](uint64_t bytes) {
      return plan.residentTokensBeside(bytes, true);
    };
  }

  auto &modelRuntime = graph->model;
  try {
    // The plan already proved that the arenas fit.
    const auto &budget = resources->memoryPlan().breakdown();
    // Admission reports only the kind of failure, so the message of the exception is kept, which says what to do.
    std::string refusal;
    const metal::AllocationResult arenas =
        resources->memoryGovernor().allocationAdmission()(
            budget.sharedPrefillBytes + budget.sharedDecodeBytes, [&] {
              try {
                modelRuntime = model::createRuntime(resources->modelContext());
              } catch (const metal::MetalAllocationError &error) {
                refusal = error.what();
                throw;
              }
            });
    if (!arenas) {
      throw metal::MetalAllocationError(
          refusal.empty() ? std::string("unable to admit model arenas: ") +
                                metal::allocationFailureName(arenas.failure)
                          : refusal,
          arenas.failure);
    }
  } catch (const std::exception &error) {
    fail(std::move(base), RuntimeBootstrapStage::ModelCreation, "modelRuntime creation failed: ", error);
  } catch (...) {
    fail(std::move(base), RuntimeBootstrapStage::ModelCreation,
         "modelRuntime creation failed with an unknown exception");
  }
  // Parser and engine share this limit, which is known only once the resources are planned.
  const protocol::ProtocolLimits limits = protocolLimitsFor(
      config.resources.model.capabilities, config.nativeLoop.engine.maxContext);
  protocol::ReadyEvent ready =
      readyEventFor(config.resources.model, config.nativeLoop.engine, limits,
                    resources->memoryPlan().breakdown().maximumBatchWidth);
  ready.repliesFile = resources->repliesFile();
  auto &engine = graph->engine;
  try {
    connectToGovernor(config.nativeLoop.engine, resources->memoryGovernor());
    // The ledger ranks the pools after the victim sources, which the engine registers as it is built.
    MemoryLedger &ledger = resources->memoryGovernor().ledger();
    for (model::ElasticPool *pool : modelRuntime->pools())
      ledger.addPool(*pool);
    ledger.setDecisionLog([](std::string_view line) { logLine(line); });
    config.nativeLoop.engine.spill = resources->spillConfig();
    resources->releasableMemory().addStepScratch(modelRuntime->stepScratch());
    config.nativeLoop.engine.weights = WeightResidencyConfig{
        .weights = &resources->releasableMemory(),
        .admit = resources->memoryGovernor().allocationAdmission(),
        .idleReleaseMilliseconds = 1000.0 * config.resources.idleReleaseSeconds};
    engine = nativeLoop_->prepareEngine(config.nativeLoop.engine, resources->cache(), *modelRuntime);
  } catch (const std::exception &error) {
    fail(std::move(base), RuntimeBootstrapStage::ModelCreation, "native loop creation failed: ", error);
  }

  RuntimeResources *resourcesPointer = resources.get();
  model::RuntimeModel *modelPointer = modelRuntime.get();
  // Given the GPU time of the warmup's full-chunk prefill; returns the fewest rows the split takes.
  std::function<uint32_t(double)> aneFfn;
  if (resources->aneFfnPending())
    aneFfn = [resourcesPointer, modelPointer](double gpuMilliseconds) {
      resourcesPointer->finishAneFfn(gpuMilliseconds, *modelPointer);
      return resourcesPointer->aneFfnMinimumRows();
    };
  RuntimeBootstrapReport report = requireWarmup(
      resources->memoryPlan(), modelRuntime->prefillRowClasses(), *modelRuntime, resources->kvPool(),
      [this, warming](const protocol::WarmingEvent &event) {
        if (warming)
          nativeLoop_->announceWarming(event);
      },
      [resourcesPointer, modelPointer] {
        // Audit every warmup before reclaiming idle buffers.
        ActualMemoryReport report = resourcesPointer->actualMemoryReport(
            modelPointer->actualRuntimeMemory());
        // Keep what the first request starts from: one lane's state buffers and one empty KV extent.
        static_cast<void>(modelPointer->releaseIdleBuffers(true));
        static_cast<void>(resourcesPointer->cache().releaseEmptyExtents(true));
        // The last check of the host's reserve weighs what the engine serves with, not the warmups' idle lanes.
        const auto deadline = AwakeClock::now() + kMemoryReleaseWait;
        for (;;) {
          try {
            resourcesPointer->backend().checkOperation();
            break;
          } catch (const metal::MetalAllocationError &) {
            if (AwakeClock::now() >= deadline)
              throw;
          }
          std::this_thread::sleep_for(kMemoryReleasePoll);
        }
        return report;
      },
      aneFfn, config.resources.superseded);
  // Logged after warmup, which has planned every kind of chunk and step.
  const DeviceCapabilities &device = resources->backend().capabilities();
  logLine("Runtime precision on GPU family ", device.appleGpuFamily, " with ", device.gpuCoreCount, " cores: weights ",
          config.resources.weights == model::gguf::Float16Weights::Q8_0 ? "auto, 16-bit projections as Q8_0"
                                                                        : "original, as their files store them",
          " (--weights), KV cache ", kv::formatName(resources->cacheIdentity().kvLayout.format),
          " (--kv-format), cached states ",
          resources->cacheIdentity().cachedStates, " (--cached-states), activations ",
          modelRuntime->activationsDescription(config.nativeLoop.engine.maxContext), " (--activations)",
          resources->aneFfnMinimumRows() ? "; the Neural Engine FFN split multiplies its share in int8" : "", ".");
  // The pools start at their floors. A memory warning that began during the start keeps them there.
  resources->memoryGovernor().growToTargets(config.nativeLoop.monotonicMilliseconds(),
                                            config.resources.memoryPressure ? config.resources.memoryPressure()
                                                                            : MemoryPressure::Normal);

  // Reject an unusable cold candidate on the worker before lending it to the owner.
  if (ready.maxContextTokens > ready_.maxContextTokens || !resources->backend().healthy())
    throw std::logic_error("engine cannot serve within the advertised limits");
  graph->config = std::move(config.nativeLoop.engine);
  graph->ready = std::move(ready);
  graph->report = std::move(report);
  return graph;
}

} // namespace splash::engine
