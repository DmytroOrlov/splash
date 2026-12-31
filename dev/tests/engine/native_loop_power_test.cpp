#include "LoopFixture.hpp"
#include "TestFiles.hpp"
#include "TestRegistry.hpp"
#include "engine/CacheDirectory.hpp"
#include "engine/PowerSource.hpp"
#include "engine/ReleasableMemory.hpp"
#include "engine/WriteBehind.hpp"

#include <atomic>
#include <chrono>
#include <condition_variable>
#include <future>
#include <mutex>
#include <thread>

using namespace splash;
using namespace splash::engine;
using namespace splash::test;

namespace {
constexpr std::string_view testArea = "power";
using namespace std::chrono_literals;

// Drive only on progress or a real wake. No idle timeout, control timer or fake incoming work.
class Wakes {
public:
  void signal() {
    const std::lock_guard guard(lock_);
    ++count_;
    changed_.notify_all();
  }
  unsigned count() {
    const std::lock_guard guard(lock_);
    return count_;
  }
  void wait(unsigned before) {
    std::unique_lock guard(lock_);
    require(changed_.wait_for(guard, 5s, [&] { return count_ != before; }), "no completion woke the owner");
  }
  void until(NativeRuntime &loop, const std::function<bool()> &done) {
    for (int steps = 0; steps < 100 && !done(); ++steps) {
      const unsigned before = count();
      const bool progressed = loop.tick();
      require(loop.engineHealthy(), loop.engineFailure());
      if (!progressed && !done())
        wait(before);
    }
    require(done(), "power transition did not settle");
  }
private:
  std::mutex lock_;
  std::condition_variable changed_;
  unsigned count_ = 0;
};

struct Powered {
  Wakes wakes;
  std::shared_ptr<PowerGate> gate = std::make_shared<PowerGate>([this] { wakes.signal(); });
  LoopFixture fixture;
  NativeRuntime &loop = fixture.loop;

  explicit Powered(NativeLoopConfig config = {}, std::function<void()> capture = {},
                   std::function<bool()> healthy = {})
      : fixture(config, {}, {}, std::numeric_limits<double>::infinity()) {
    gate->observe(Power::AC);
    loop.enablePower({.gate = gate, .capture = std::move(capture), .healthy = std::move(healthy)});
    loop.setCompletionNotifier([this] { wakes.signal(); });
    loop.announceReady(protocol::peer::kTestReady);
  }
  void receive(const protocol::ClientMessage &message) {
    require(loop.receive(protocol::peer::serialize(message)), "the transport closed");
  }
  void tick() {
    static_cast<void>(loop.tick());
    require(loop.engineHealthy(), loop.engineFailure());
  }
  PowerSnapshot state() const { return *loop.powerSnapshot(); }
  void settle(PowerPhase phase) {
    wakes.until(loop, [&] { return state().phase == phase && !state().borrowed; });
  }
  void refuse(uint64_t id, std::string_view code) {
    receive(request(id));
    const auto events = fixture.events();
    const auto *error = std::get_if<protocol::ErrorEvent>(&events.back());
    require(error && error->requestId == id && error->code == code && !error->retryable &&
                error->retryAfterSeconds == 0,
            "a closed gate failed to return its typed refusal");
  }
  template<class Event> int count(uint64_t id) const {
    int count = 0;
    for (const auto &message : fixture.events())
      if (const auto *e = std::get_if<Event>(&message); e && e->requestId == id)
        ++count;
    return count;
  }
};

TEST(PowerObservationWinsBeforeSampleAndStops) {
  unsigned wakes = 0;
  PowerGate gate([&] { ++wakes; });
  gate.observe(Power::Battery);
  gate.observe(Power::AC, true);
  gate.observe(Power::Battery);
  require(gate.read() == Observation{Power::Battery, 1} && wakes == 1, "a late initial sample won");
  gate.observe(Power::Unknown);
  gate.observe(Power::AC);
  require(gate.read() == Observation{Power::AC, 3} && wakes == 3, "lost observation");
  gate.stop();
  gate.wake();
  gate.observe(Power::AC);
  require(gate.read().source == Power::Unknown && wakes == 3, "a stopped gate reopened");
}

TEST(PowerChangesInsideFrameProcessing) {
  Powered p;
  // The parser has a valid request. Drop power as handleRequest reads the deadline,
  // before either tick or the availability notice can have told the Python backend.
  p.fixture.clocks.emplace([&] {
    p.gate->observe(Power::Battery);
    return uint64_t{1'000'000};
  }, [] { return 100.0; });
  p.refuse(1, "battery_suspended");
  require(!p.count<protocol::AcceptedEvent>(1) && !p.loop.statusSnapshot().submitted, "stale request entered Engine");
  p.gate->observe(Power::AC);
  p.tick();
  require(p.state().available && p.state().releases == 0, "short power interruption lost the graph");
}

TEST(PowerChangesBetweenTheHealthCheckAndEngineAdmission) {
  std::shared_ptr<PowerGate> gate;
  Powered p({}, {}, [&] {
    gate->observe(Power::Battery);
    return true;
  });
  gate = p.gate;
  p.refuse(1, "battery_suspended");
  require(!p.loop.statusSnapshot().submitted && !p.count<protocol::AcceptedEvent>(1),
          "a valid request crossed the engine gate after power changed");
  p.settle(PowerPhase::Suspended);
  require(!p.count<protocol::StartEvent>(1), "a late refusal ran");
}

TEST(PowerDrainsConcurrentAndCancelledRequestsOnTerminalTick) {
  Powered p;
  auto ready = p.fixture.executor.holdCommands();
  for (int id = 1; id <= 3; ++id)
    p.receive(request(id, 2));
  p.tick();
  require(p.loop.commandInFlight(), "no held command");
  p.gate->observe(Power::Battery);
  p.tick();
  p.refuse(4, "battery_suspended");
  p.receive(protocol::CancelFrame{3});
  p.receive(protocol::StatusRequestFrame{5});
  require(answeredStatus(p.fixture, 5) && p.state().phase == PowerPhase::Draining &&
              !p.state().borrowed && !p.fixture.weights.released(), "drain blocked control or released early");
  *ready = true;
  p.fixture.executor.holdPrefillUntil.reset();
  p.fixture.executor.holdDecodeUntil.reset();
  auto lastCallback = std::exchange(p.fixture.executor.heldCompletion, {});
  require(bool(lastCallback), "no completion to hold");
  for (int i = 0; i < 40 && !p.state().borrowed; ++i)
    p.tick();
  require(p.state().borrowed && p.state().phase == PowerPhase::Draining, "lost the callback retirement barrier");
  for (int id = 1; id <= 3; ++id)
    require(p.count<protocol::AcceptedEvent>(id) == 1 && p.count<protocol::DoneEvent>(id) == 1 &&
                p.count<protocol::ErrorEvent>(id) == 0, "admitted work lost or ended twice");
  require(!p.count<protocol::StartEvent>(4) && p.count<protocol::ErrorEvent>(4) == 1, "a refused request ran");
  p.refuse(6, "battery_suspended");
  lastCallback();
  p.tick();
  require(!p.fixture.weights.released(), "the callback was still retained");
  // Cancelling the drain can re-arm the same engine before its final callback retires.
  p.gate->observe(Power::AC);
  p.tick();
  require(p.state().available && !p.state().borrowed, "AC did not cancel the drain");
  p.gate->observe(Power::Battery);
  p.tick();
  require(p.state().borrowed && p.state().phase == PowerPhase::Draining,
          "the second drain lost the original callback");
  const auto before = p.wakes.count();
  lastCallback = {};
  require(p.wakes.count() > before, "last callback retirement did not wake the loop");
  p.tick();
  require(p.state().phase == PowerPhase::Releasing, "last safe point did not dispatch release");
  p.settle(PowerPhase::Suspended);
  require(p.fixture.weights.released() && p.state().releases == 1 && p.fixture.monotonic == 100.0,
          "release needed an idle timer");
  p.gate->observe(Power::AC);
  p.settle(PowerPhase::Ready);
  require(p.state().available && p.fixture.weights.restores == Weights::kImages &&
              p.loop.statusSnapshot().submitted == 3, "prefetch needed a synthetic request");
}

TEST(PowerReturnBeforeReleaseKeepsGraph) {
  Powered p;
  auto ready = p.fixture.executor.holdCommands();
  p.receive(request(1));
  p.tick();
  p.gate->observe(Power::Battery);
  p.tick();
  p.refuse(2, "battery_suspended");
  p.gate->observe(Power::AC);
  p.tick();
  require(p.state().available, "a healthy draining graph was not reused");
  *ready = true;
  p.receive(request(3));
  runUntilIdle(p.loop);
  p.fixture.executor.heldCompletion = {};
  require(!p.fixture.weights.released() && p.state().releases == 0 && p.state().attempts == 0 &&
              p.count<protocol::DoneEvent>(1) && p.count<protocol::DoneEvent>(3), "unnecessary reload");
}

TEST(PowerPhysicalResultSurvivesUnknownBeforeOwnerReadsIt) {
  Powered p;
  p.gate->observe(Power::Battery);
  // Retirement of the notifier itself wakes too. Count the subsequent worker completion separately.
  const unsigned before = p.wakes.count();
  p.tick();
  while (p.wakes.count() < before + 2)
    p.wakes.wait(before + 1);
  p.gate->observe(Power::Unknown);
  p.tick();
  p.refuse(7, "power_source_unknown");
  require(p.state().phase == PowerPhase::Suspended && p.state().releases == 1 &&
              p.fixture.weights.released(), "new observation hid a confirmed release");
  p.gate->observe(Power::AC);
  p.settle(PowerPhase::Ready);
  require(p.state().attempts == 1 && !p.fixture.weights.released(), "stuck draining");
}

TEST(PowerAlreadyReleasedAndAdmissionBeforeDemandRestore) {
  for (bool accepted : {false, true}) {
    Powered p;
    require(releaseAnswer(p.fixture, 11).released, "manual release failed");
    if (accepted)
      p.receive(request(1));
    p.gate->observe(Power::Battery);
    p.settle(PowerPhase::Suspended);
    require(p.state().releases == unsigned(accepted) && p.count<protocol::DoneEvent>(1) == int(accepted) &&
                p.fixture.weights.released(), "confused an accepted demand restore with released idle weights");
    p.gate->observe(Power::AC);
    p.settle(PowerPhase::Ready);
    require(!p.fixture.weights.released(), "released weights were not prefetched");
  }
}

TEST(PowerCoalescedEdgesRestoreAnAlreadyReleasedGraph) {
  // Two notifications can arrive before poll wakes. A healthy resident graph needs
  // no release, but previously released weights need an explicit AC prefetch.
  for (bool released : {false, true}) {
    Powered p;
    if (released)
      require(releaseAnswer(p.fixture, 11).released, "manual release failed");
    p.gate->observe(Power::Battery);
    p.gate->observe(Power::AC);
    if (released)
      p.refuse(1, "power_recovering");
    p.tick();
    p.settle(PowerPhase::Ready);
    require(p.state().available && !p.fixture.weights.released() && !p.state().releases &&
                p.state().attempts == unsigned(released),
            "coalesced notifications left AC waiting for a request or restarted a resident graph");
  }
}

TEST(PowerAlreadyReleasedCancellationLendsNothing) {
  Powered p;
  auto ready = p.fixture.executor.holdCommands();
  p.receive(request(1));
  p.tick();
  auto callback = std::exchange(p.fixture.executor.heldCompletion, {});
  *ready = true;
  runUntilIdle(p.loop);
  p.fixture.executor.heldCompletion = {};
  require(callback && releaseAnswer(p.fixture, 11).released, "failed to hold a completed callback");
  p.gate->observe(Power::Battery);
  p.settle(PowerPhase::Suspended);
  p.gate->observe(Power::AC);
  p.tick();
  require(p.state().borrowed && !p.state().available, "restore passed a callback");
  p.gate->observe(Power::Battery);
  p.tick();
  require(!p.state().borrowed && !p.loop.commandInFlight() && !p.state().attempts,
          "cancelling prefetch left control frozen");
  callback = {};
  p.gate->observe(Power::AC);
  p.settle(PowerPhase::Ready);
}

TEST(PowerBrokenWeightsFollowEngineFailurePolicy) {
  Powered p;
  p.fixture.weights.failRestore = true;
  p.gate->observe(Power::Battery);
  p.settle(PowerPhase::Suspended);
  p.gate->observe(Power::AC);
  for (int step = 0; step < 10 && p.loop.engineHealthy() && p.state().phase != PowerPhase::Failed; ++step) {
    const auto before = p.wakes.count();
    if (!p.loop.tick() && p.loop.engineHealthy() && p.state().phase != PowerPhase::Failed)
      p.wakes.wait(before);
  }
  require(!p.loop.engineHealthy() && p.loop.connectionMustClose() && !p.state().available,
          "an unsafe weight image could be restored on a later AC observation");
}

TEST(PowerCancellationStopsDemandRestoreAfterItsLastWriter) {
  Powered p;
  p.fixture.weights.writes = true;
  require(releaseAnswer(p.fixture, 11).released, "manual release failed");
  p.receive(request(1));
  p.tick();
  require(p.fixture.weights.writing(), "demand restore did not begin");
  p.gate->observe(Power::Battery);
  p.receive(protocol::CancelFrame{1});
  p.tick();
  require(p.fixture.weights.writing() && p.count<protocol::DoneEvent>(1) == 1, "cancellation lost its writer");
  p.fixture.weights.writes = false;
  p.fixture.weights.endWrite();
  p.settle(PowerPhase::Suspended);
  require(!p.fixture.weights.held() && p.fixture.weights.restores == 1,
          "demand restore kept reading images after the last waiter was cancelled on battery");
  p.gate->observe(Power::AC);
  p.settle(PowerPhase::Ready);
  require(p.fixture.weights.restores == 1 + Weights::kImages && p.count<protocol::DoneEvent>(1) == 1,
          "AC did not finish recovery after cancellation");
}

TEST(PowerBriefACDuringCancellationDoesNotStrandPartialImages) {
  Powered p;
  auto ready = p.fixture.executor.holdCommands();
  p.receive(request(1));
  p.tick();
  auto callback = std::exchange(p.fixture.executor.heldCompletion, {});
  *ready = true;
  runUntilIdle(p.loop);
  p.fixture.executor.heldCompletion = {};
  require(callback && releaseAnswer(p.fixture, 11).released, "failed to hold a completed callback");
  p.receive(request(2));
  p.tick();
  p.gate->observe(Power::Battery);
  p.receive(protocol::CancelFrame{2});
  p.tick();
  require(p.state().borrowed && p.fixture.weights.restores == 1, "did not stop a partial restore");
  p.gate->observe(Power::AC);
  p.tick();
  p.gate->observe(Power::Battery);
  p.tick();
  callback = {};
  p.settle(PowerPhase::Suspended);
  require(!p.loop.weightsSnapshot().restoring && p.fixture.weights.restores == 1,
          "brief AC left an unfinished demand restore on battery");
  p.gate->observe(Power::AC);
  p.settle(PowerPhase::Ready);
  require(p.fixture.weights.restores == 1 + Weights::kImages, "the partial image survived");
}

TEST(PowerReturnKeepsAdmissionClosedDuringAcceptedDemandRestore) {
  Powered p;
  p.fixture.weights.writes = true;
  require(releaseAnswer(p.fixture, 11).released, "manual release failed");
  p.receive(request(1));
  p.tick();
  p.gate->observe(Power::Battery);
  p.tick();
  p.gate->observe(Power::AC);
  p.tick();
  require(!p.state().available, "admission opened before the ongoing restore finished");
  p.refuse(2, "power_recovering");
  p.fixture.weights.writes = false;
  p.fixture.weights.endWrite();
  p.settle(PowerPhase::Ready);
  runUntilIdle(p.loop);
  require(p.fixture.weights.restores == Weights::kImages && p.count<protocol::DoneEvent>(1) == 1 &&
              !p.state().releases, "an accepted demand restore lost its graph");
}

TEST(PowerChangesAsTheLastPartComesBack) {
  Weights images;
  std::shared_ptr<PowerGate> gate;
  int loads = 0;
  ReleasableMemory parts(&images, nullptr, {
    [] { return true; },
    [&] {
      if (++loads == 1)
        gate->observe(Power::Battery);
    }
  });
  NativeLoopConfig config;
  config.engine.weights.emplace();
  config.engine.weights->weights = &parts;
  Powered p(config);
  gate = p.gate;
  gate->observe(Power::Battery);
  p.settle(PowerPhase::Suspended);
  gate->observe(Power::AC);
  p.tick();
  p.settle(PowerPhase::Suspended);
  require(loads == 1 && parts.released() && p.state().releases == 2 && !p.state().available,
          "a completed stale graph did not count as a second physical release");
  for (const auto &event : p.fixture.events()) {
    const auto *notice = std::get_if<protocol::PowerEvent>(&event);
    require(!notice || notice->revision == 1 || notice->state != protocol::PowerState::Available,
            "a stale final restore opened admission");
  }
  gate->observe(Power::AC);
  p.settle(PowerPhase::Ready);
  require(loads == 2 && !parts.released(), "last-part interruption broke a fresh load");
}

TEST(PowerRestoreDoesNotSpendTheIdleDelayWhileLoading) {
  Wakes wakes;
  auto gate = std::make_shared<PowerGate>([&] { wakes.signal(); });
  LoopFixture fixture({}, {}, {}, 1.0);
  NativeRuntime &loop = fixture.loop;
  gate->observe(Power::AC);
  loop.enablePower({.gate = gate, .healthy = [&] {
    fixture.monotonic += 2000;  // Loading and its final check took longer than the idle delay.
    return true;
  }});
  loop.setCompletionNotifier([&] { wakes.signal(); });
  loop.announceReady(protocol::peer::kTestReady);
  gate->observe(Power::Battery);
  wakes.until(loop, [&] { return loop.powerSnapshot()->phase == PowerPhase::Suspended; });
  gate->observe(Power::AC);
  wakes.until(loop, [&] { return loop.powerSnapshot()->available; });
  loop.releaseIdleWeights();
  require(fixture.weights.held() == Weights::kImages, "recovery used up the idle timer");
  fixture.monotonic += 1000;
  loop.releaseIdleWeights();
  require(fixture.weights.released(), "idle release stopped working after AC");
}

TEST(PowerRevisionChangesInTheFinalHealthCheck) {
  std::shared_ptr<PowerGate> gate;
  unsigned checks = 0;
  Powered p({}, {}, [&] {
    if (++checks == 1) {
      gate->observe(Power::Battery);
      gate->observe(Power::AC);
    }
    return true;
  });
  gate = p.gate;
  gate->observe(Power::Battery);
  p.settle(PowerPhase::Suspended);
  gate->observe(Power::AC);
  p.tick();
  p.settle(PowerPhase::Ready);
  require(p.state().attempts == 2 && p.state().releases == 2 &&
              p.fixture.weights.restores == 2 * Weights::kImages,
          "an obsolete recovery served on a different AC observation");
}

TEST(PowerStopsStaleRestoreAfterItsWriterRetires) {
  Powered p;
  p.fixture.weights.writes = true;
  p.gate->observe(Power::Battery);
  p.settle(PowerPhase::Suspended);
  p.gate->observe(Power::AC);
  p.wakes.until(p.loop, [&] { return p.fixture.weights.writing(); });
  p.refuse(3, "power_recovering");
  p.gate->observe(Power::Battery);
  p.tick();
  p.refuse(4, "battery_suspended");
  require(p.fixture.weights.writing() && p.state().borrowed, "abandoned an active writer");
  p.fixture.weights.endWrite();
  p.settle(PowerPhase::Suspended);
  require(p.fixture.weights.held() == 0 && !p.state().available, "partial restore opened admission");
  p.fixture.weights.writes = false;
  p.gate->observe(Power::AC);
  p.settle(PowerPhase::Ready);
  require(p.fixture.weights.restores == 1 + Weights::kImages && p.state().attempts == 2, "fresh AC failed");
}

TEST(PowerBoundedMemoryFailureRetriesWithoutARequest) {
  std::atomic<bool> refuse = true;
  NativeLoopConfig config;
  config.engine.weights.emplace();
  config.engine.weights->admit = [&](uint64_t, const std::function<void()> &allocate) -> metal::AllocationResult {
    if (refuse)
      return metal::AllocationFailure::HostPressure;
    allocate();
    return {};
  };
  Powered p(config);
  p.gate->observe(Power::Battery);
  p.settle(PowerPhase::Suspended);
  p.gate->observe(Power::AC);
  p.settle(PowerPhase::Failed);
  p.refuse(1, "power_recovery_failed");
  require(!p.state().failure.empty() && p.loop.millisecondsUntilNextWakeup() == 1000, "no bounded retry");
  p.fixture.monotonic += 1000;
  p.tick();
  p.settle(PowerPhase::Failed);
  p.fixture.monotonic += 60'000;
  p.gate->observe(Power::AC);
  p.tick();
  require(p.state().attempts == 2 && p.state().phase == PowerPhase::Failed && p.loop.weightsSnapshot().restoreFailures == 2,
          "recovery spun or lost a failure");
  refuse = false;
  p.gate->observe(Power::Unknown);
  p.tick();
  p.gate->observe(Power::AC);
  p.settle(PowerPhase::Ready);
  require(p.state().attempts == 3 && p.state().failure.empty(), "new AC failed to clear the failure");
}

TEST(PowerReturnAfterFreezeBeforeWorkerCancelsRelease) {
  std::shared_ptr<PowerGate> gate;
  Powered p({}, [&] { gate->observe(Power::AC); });
  gate = p.gate;
  gate->observe(Power::Battery);
  p.tick();
  p.settle(PowerPhase::Ready);
  require(p.state().available && !p.fixture.weights.released() && p.state().releases == 0 &&
              p.state().attempts == 0, "AC before the worker did not cancel release");
}

TEST(PowerReturnDuringPhysicalReleaseDoesNotLendABrokenGraph) {
  Weights images;
  std::promise<void> started, finish;
  auto barrier = finish.get_future();
  bool reloaded = false;
  ReleasableMemory all(&images, nullptr, {
    [&] {
      started.set_value();
      require(barrier.wait_for(5s) == std::future_status::ready, "owner blocked during unload");
      return true;
    },
    [&] { reloaded = true; }
  });
  NativeLoopConfig config;
  config.engine.weights.emplace();
  config.engine.weights->weights = &all;
  Powered p(config);
  p.gate->observe(Power::Battery);
  p.tick();
  require(started.get_future().wait_for(5s) == std::future_status::ready, "the worker did not start");
  p.gate->observe(Power::AC);
  p.tick();
  p.refuse(1, "power_recovering");
  p.receive(protocol::GpuShareFrame{22, 85});
  p.receive(protocol::ReleaseRequestFrame{23});
  require(answeredStatus(p.fixture, 22) && answeredStatus(p.fixture, 23), "physical unload blocked control");
  finish.set_value();
  p.settle(PowerPhase::Ready);
  require(p.state().available && reloaded && !all.released() && p.loop.gpuShare() == 85 &&
              p.state().releases == 1 && p.state().attempts == 1, "AC cut the physical release short");
}

TEST(PowerPendingMaskAndLateCancellation) {
  NativeLoopConfig config;
  config.engine.maxContext = 1024;
  config.engine.vocabularySize = 96;
  Powered p(config);
  auto constrained = request(7);
  constrained.constraint = ConstraintMode::TokenMask;
  p.receive(constrained);
  while (p.loop.tick()) {}
  require(p.count<protocol::MaskRequestEvent>(7) == 1, "no initial mask");
  p.gate->observe(Power::Battery);
  p.tick();
  p.refuse(8, "battery_suspended");
  require(!p.state().borrowed && !p.fixture.weights.released(), "lost a pending mask");
  p.receive(protocol::CancelFrame{7});
  p.settle(PowerPhase::Suspended);
  p.receive(protocol::MaskResponseFrame{7, 1, {1, 0, 0}, {}});
  p.receive(protocol::CancelFrame{7});
  require(p.count<protocol::DoneEvent>(7) == 1 && !p.count<protocol::ErrorEvent>(7),
          "a late mask or cancellation ended the request twice");
}

TEST(PowerFinishesAcceptedImagesAndIgnoresLatePixels) {
  NativeLoopConfig config;
  config.engine.maxContext = 1024;
  Powered p(config);
  auto image = request(9);
  image.imageSpans = {{8, 16, 8, 8, 1, 2}};
  const std::vector<uint8_t> pixels(image.imageSpans[0].pixelBytes(splash::ops::kImagePatchPixels), 1);
  p.receive(image);
  for (int step = 0; step < 32 && !p.count<protocol::PixelsRequestEvent>(9); ++step)
    p.tick();
  p.gate->observe(Power::Battery);
  p.tick();
  require(p.count<protocol::PixelsRequestEvent>(9) == 1 && p.state().phase == PowerPhase::Draining &&
              !p.state().borrowed && !p.fixture.weights.released(), "ignored the image wait");
  p.refuse(10, "battery_suspended");
  p.receive(protocol::ImagePixelsFrame{9, 0, pixels});
  p.settle(PowerPhase::Suspended);
  p.receive(protocol::ImagePixelsFrame{9, 0, pixels});
  require(p.count<protocol::DoneEvent>(9) == 1 && !p.count<protocol::ErrorEvent>(9),
          "accepted image did not finish exactly once");
  for (const auto &event : p.fixture.events())
    if (const auto *start = std::get_if<protocol::StartEvent>(&event))
      require(start->requestId == 9 && start->capacityTokens == 1024, "wrong serving capacity during a drain");
}

TEST(PowerWaitsForWriteBehindAndCatchesTheLastLanding) {
  Wakes wakes;
  auto gate = std::make_shared<PowerGate>([&] { wakes.signal(); });
  gate->observe(Power::AC);
  LoopFixture f({}, {.pages = 128}, {}, std::numeric_limits<double>::infinity(),
                LoopOptions{.tier = TierOptions{.capacity = 128, .transferLimit = 64, .persistent = true}});
  f.executor.keptTier = std::make_shared<OffloadControl>();
  auto &loop = f.loop;
  loop.enablePower({.gate = gate});
  loop.setCompletionNotifier([&] { wakes.signal(); });
  loop.announceReady(protocol::peer::kTestReady);
  auto conversation = request(1);
  conversation.promptTokens.assign(2060, 7);
  require(loop.receive(protocol::peer::serialize(conversation)), "conversation failed");
  runUntilIdle(loop);
  f.monotonic += WriteBehind::kDelayMilliseconds;
  static_cast<void>(loop.tick());
  require(f.tier->inFlight(), "no KV copies to wait for");
  gate->observe(Power::Battery);
  static_cast<void>(loop.tick());
  require(loop.powerSnapshot()->phase == PowerPhase::Draining && !f.weights.released(), "released during KV DMA");
  for (int i = 0; i < 32 && f.tier->inFlight(); ++i) {
    f.tier->complete();
    static_cast<void>(loop.tick());
  }
  require(!loop.powerSnapshot()->borrowed && f.cache.writesInFlight(), "forgot the state writer");
  f.executor.keptTier->ready = true;
  wakes.until(loop, [&] { return loop.powerSnapshot()->phase == PowerPhase::Suspended; });
  require(f.weights.released() && !f.cache.writesInFlight() && !f.cache.transfersInFlight(),
          "the last storage completion did not release the weights");
}

TEST(PowerOnlyTheAcceptedColdLoadStartsCacheProbation) {
  TemporaryDirectory root("splash-cold-cache");
  const auto open = [&] { return CacheDirectory::open(root.path(), std::string(32, 'a'), 100ms); };
  {
    auto seed = open();
    writeFile(seed->kvSlots(), "kv");
    writeFile(seed->stateSlots(), "state");
    writeFile(seed->replies(), "replies");
    seed->beginServing();
    seed->close();
  }
  Wakes wakes;
  auto gate = std::make_shared<PowerGate>([&] { wakes.signal(); });
  gate->observe(Power::Battery);
  TestKvStorage storage{32, 4096, 4};
  KvPool pool{storage, 32};
  Cache cache(pool, nullptr, nullptr);
  Executor executor;
  Weights images;
  const auto config = test::engineConfig({.maxContext = 512,
      .weights = WeightResidencyConfig{.weights = &images, .admit = test::admitAll}});
  std::shared_ptr<CacheDirectory> serving;
  const auto owner = std::this_thread::get_id();
  std::promise<void> marked, resume;
  std::vector<uint8_t> output;
  NativeRuntime loop({.unixMicros = [] { return uint64_t{1'000'000}; }},
      [&](std::span<const uint8_t> bytes) { output.insert(output.end(), bytes.begin(), bytes.end()); }, {});
  int loads = 0;
  loop.enablePower({.gate = gate, .load = [&](auto stale) -> PowerConfig::Candidate {
    ++loads;
    std::shared_ptr<CacheDirectory> directory = open();
    require(directory && !stale(), "the attempt did not hold its cache on AC");
    auto built = std::make_shared<std::unique_ptr<Engine>>(loop.prepareEngine(config, cache, executor));
    return {.install = [&, built, directory] {
              serving = directory;
              loop.installEngine(config, std::move(*built), directory->replies().string());
            },
            .beginServing = [&] {
              require(std::this_thread::get_id() != owner && serving, "probation ran before or on the owner");
              serving->beginServing();
              marked.set_value();
              require(resume.get_future().wait_for(5s) == std::future_status::ready, "the owner blocked");
            }};
  }});
  loop.serveStatus(test::readyStatusJson);
  loop.setCompletionNotifier([&] { wakes.signal(); });
  loop.announceReady(protocol::peer::kTestReady);
  for (Power edge : {Power::Battery, Power::Unknown}) {
    gate->observe(Power::AC);
    const unsigned before = wakes.count();
    static_cast<void>(loop.tick());
    wakes.wait(before); // Candidate complete. The owner has not consumed the result.
    gate->observe(edge);
    wakes.until(loop, [&] { return loop.powerSnapshot()->phase == PowerPhase::Suspended; });
    require(!loop.hasEngine() && !serving, "accepted a superseded load");
  }
  gate->observe(Power::AC);
  wakes.until(loop, [&] { return loop.hasEngine(); });
  require(marked.get_future().wait_for(5s) == std::future_status::ready, "no probation after install");
  const bool gated = loop.powerSnapshot()->borrowed && !loop.powerSnapshot()->available &&
                     loop.receive(protocol::peer::serialize(request(1))) &&
                     loop.receive(protocol::peer::serialize(protocol::GpuShareFrame{12, 80}));
  // An edge after acceptance belongs to the installed graph. It must not
  // abandon this directory or briefly publish the superseded AC revision.
  gate->observe(Power::Battery);
  resume.set_value();
  require(gated, "the owner was unavailable or opened admission during probation setup");
  wakes.until(loop, [&] { return loop.powerSnapshot()->phase == PowerPhase::Suspended; });
  require(loop.hasEngine() && images.released(), "discarded or retained the accepted weights");
  gate->observe(Power::AC);
  wakes.until(loop, [&] { return loop.powerSnapshot()->available; });
  int refusals = 0, ready = 0, opened = 0;
  for (const auto &event : protocol::peer::decodeEvents(output)) {
    ready += std::holds_alternative<protocol::ReadyEvent>(event);
    if (const auto *power = std::get_if<protocol::PowerEvent>(&event); power && power->context)
      ++opened;
    if (const auto *error = std::get_if<protocol::ErrorEvent>(&event);
        error && error->requestId == 1 && error->code == "power_recovering")
      ++refusals;
  }
  require(ready == 1 && opened == 1 && refusals == 1, "admission during cache activation");
  require(loop.statusSnapshot().gpuSharePercent == 80, "lost a control request during probation setup");
  require(loads == 3 && serving && serving->coldReason().empty() && !serving->uncleanExit(),
          "two dropped loads looked like consecutive crashes");
  const auto contents = [](const auto &path) {
    const auto bytes = readFile(path);
    return std::string(bytes.begin(), bytes.end());
  };
  require(contents(serving->kvSlots()) == "kv" && contents(serving->stateSlots()) == "state" &&
              contents(serving->replies()) == "replies", "a cancelled candidate lost the cache");
  loop.stopPower();
  serving->close();
}

TEST(PowerShutdownDoesNotPublishACompletedColdCandidate) {
  Wakes wakes;
  auto gate = std::make_shared<PowerGate>([&] { wakes.signal(); });
  gate->observe(Power::Battery);
  bool installed = false;
  std::atomic<bool> discarded = false;
  std::vector<uint8_t> output;
  NativeRuntime loop({.unixMicros = [] { return uint64_t{1'000'000}; }},
      [&](std::span<const uint8_t> bytes) { output.insert(output.end(), bytes.begin(), bytes.end()); }, {});
  loop.enablePower({.gate = gate, .load = [&](auto) -> PowerConfig::Candidate {
    auto candidate = std::shared_ptr<void>(nullptr, [&](void *) { discarded = true; });
    return {.install = [&, candidate] { installed = true; }, .beginServing = [&] { installed = true; }};
  }});
  loop.announceReady(protocol::peer::kTestReady);
  gate->observe(Power::AC);
  const unsigned before = wakes.count();
  static_cast<void>(loop.tick());
  wakes.wait(before);
  loop.stopPower();
  loop.stopPower();
  gate->observe(Power::AC);
  static_cast<void>(loop.tick());
  require(discarded && !installed && !loop.hasEngine() && !loop.powerSnapshot()->available,
          "a completed candidate leaked or was published at shutdown");
}

TEST(PowerColdLoadsArePrivateUntilPublished) {
  Wakes wakes;
  auto gate = std::make_shared<PowerGate>([&] { wakes.signal(); });
  gate->observe(Power::Unknown);
  TestKvStorage storage{32, 4096, 4};
  KvPool pool{storage, 32};
  Cache cache(pool, nullptr, nullptr);
  Executor executor;
  Weights images;
  const auto config = test::engineConfig({.maxContext = 512,
      .weights = WeightResidencyConfig{.weights = &images, .admit = test::admitAll}});
  std::vector<uint8_t> output;
  NativeRuntime loop({.unixMicros = [] { return uint64_t{1'000'000}; }},
      [&](std::span<const uint8_t> bytes) { output.insert(output.end(), bytes.begin(), bytes.end()); }, {});
  int loads = 0;
  bool staleInstalled = false;
  std::atomic<bool> discarded = false;
  loop.enablePower({.gate = gate, .load = [&](auto stale) -> PowerConfig::Candidate {
    if (++loads == 1) {
      auto candidate = std::shared_ptr<void>(nullptr, [&](void *) { discarded = true; });
      gate->observe(Power::Battery);
      require(stale(), "cold loader could not detect supersession");
      return {.install = [&, candidate] { staleInstalled = true; }, .beginServing = [] {}};
    }
    if (loads == 2)
      throw std::runtime_error("load stopped");
    auto built = std::make_shared<std::unique_ptr<Engine>>(loop.prepareEngine(config, cache, executor));
    return {.install = [&, built] { loop.installEngine(config, std::move(*built), "/temporary/replies"); },
            .beginServing = [] {}};
  }});
  loop.serveStatus(test::readyStatusJson);
  loop.setCompletionNotifier([&] { wakes.signal(); });
  loop.announceReady(protocol::peer::kTestReady);
  require(loop.receive(protocol::peer::serialize(protocol::GpuShareFrame{12, 80})) &&
              loop.receive(protocol::peer::serialize(request(1))) && !loop.hasEngine() && !loads,
          "an unknown source loaded the graph");
  gate->observe(Power::AC);
  static_cast<void>(loop.tick());
  wakes.until(loop, [&] { return loop.powerSnapshot()->phase == PowerPhase::Suspended; });
  require(!loop.hasEngine() && !staleInstalled && discarded, "published or retained a stale graph");
  gate->observe(Power::AC);
  wakes.until(loop, [&] { return loop.powerSnapshot()->phase == PowerPhase::Failed; });
  for (int i = 0; i < 10; ++i)
    static_cast<void>(loop.tick());
  require(!loop.hasEngine() && loads == 2 && !loop.millisecondsUntilNextWakeup(), "a permanent failure spun");
  gate->observe(Power::Unknown);
  gate->observe(Power::AC);
  wakes.until(loop, [&] { return loop.powerSnapshot()->available; });
  require(loads == 3 && loop.hasEngine() && loop.statusSnapshot().gpuSharePercent == 80,
          "fresh AC did not publish the prepared graph and share");
  int ready = 0, opened = 0;
  for (const auto &event : protocol::peer::decodeEvents(output)) {
    ready += std::holds_alternative<protocol::ReadyEvent>(event);
    if (const auto *power = std::get_if<protocol::PowerEvent>(&event); power && power->context) {
      require(power->context == 512 && power->repliesFile == "/temporary/replies", "wrong live capabilities");
      ++opened;
    }
  }
  require(ready == 1 && opened == 1, "duplicate Ready or stale opening");
  loop.stopPower();
  gate->observe(Power::AC);
  require(!loop.powerSnapshot()->available, "admission opened during shutdown");
}

} // namespace
