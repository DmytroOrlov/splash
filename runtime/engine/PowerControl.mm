#include "engine/PowerControl.hpp"

#include "StderrLine.hpp"
#include "engine/NativeRuntime.hpp"

#include <condition_variable>
#include <exception>
#include <stdexcept>
#include <thread>
#include <utility>

namespace splash::engine {
using protocol::PowerState;

// One producer and one consumer. The result is visible, and the slot free, before the wake.
class PowerControl::Worker final {
public:
  explicit Worker(std::shared_ptr<PowerGate> gate) : gate_(std::move(gate)), thread_([this] { run(); }) {}

  ~Worker() {
    {
      const std::lock_guard lock(mutex_);
      stop_ = true;
    }
    wake_.notify_one();
    thread_.join();
  }

  void start(std::function<void()> work) {
    {
      const std::lock_guard lock(mutex_);
      work_ = std::move(work);
    }
    wake_.notify_one();
  }

  std::optional<std::exception_ptr> take() {
    const std::lock_guard lock(mutex_);
    return std::exchange(result_, {});
  }

private:
  void run() {
    for (;;) {
      std::function<void()> work;
      {
        std::unique_lock lock(mutex_);
        wake_.wait(lock, [&] { return stop_ || work_; });
        if (!work_)
          return;
        work = std::exchange(work_, {});
      }
      std::exception_ptr failure;
      @autoreleasepool {
        try {
          work();
        } catch (...) {
          failure = std::current_exception();
        }
        work = {};
      }
      {
        const std::lock_guard lock(mutex_);
        result_ = failure;
      }
      gate_->wake();
    }
  }

  std::shared_ptr<PowerGate> gate_;
  std::mutex mutex_;
  std::condition_variable wake_;
  bool stop_ = false;
  std::function<void()> work_;
  std::optional<std::exception_ptr> result_;
  std::thread thread_;
};

PowerControl::PowerControl(NativeRuntime &loop, PowerConfig config)
    : loop_(loop), config_(std::move(config)),
      phase_(loop.core_ ? PowerPhase::Ready : PowerPhase::Suspended),
      worker_(std::make_unique<Worker>(config_.gate)) {}

PowerControl::~PowerControl() { stop(); }

void PowerControl::stop() {
  if (std::exchange(stopped_, true))
    return;
  config_.gate->stop();
  worker_.reset();
  candidate_ = {};
  // Restore the ordinary completion path for the shutdown flush. Retained callbacks can
  // outlive the loop through the cache; their final release must not call a stopped owner.
  if (loop_.core_)
    loop_.core_->setCompletionNotifier(loop_.notifier_);
  borrowed_ = false;
}

void PowerControl::arm() {
  if (!loop_.core_ || !loop_.notifier_)
    return;
  // A ticket can report ready just before its last notification runs. Removing the roots below lets
  // the final copy (including callbacks copied to child tasks) wake the owner after it retires.
  struct Callbacks {
    std::shared_ptr<PowerGate> gate;
    ~Callbacks() { gate->wake(); }
  };
  // If AC cancelled a drain, callbacks from the previous arm are still part of this graph.
  auto group = callbacks_.lock();
  if (!group) {
    group = std::make_shared<Callbacks>(config_.gate);
    callbacks_ = group;
  }
  loop_.core_->setCompletionNotifier([group, wake = loop_.notifier_] { wake(); });
}

bool PowerControl::freeze() {
  if (!borrowed_) {
    if (!loop_.telemetry_.empty() || !loop_.pendingMasks_.empty() || !loop_.core_->powerQuiescent())
      return false;
    if (config_.capture)
      config_.capture();
    borrowed_ = true;
    loop_.core_->setCompletionNotifier({});
  }
  return callbacks_.expired();
}

void PowerControl::thaw() {
  borrowed_ = false;
  arm();
  loop_.applyGpuShare();
}

PowerState PowerControl::state(Observation observed) const {
  if (observed.source == Power::Battery)
    return PowerState::Battery;
  if (observed.source != Power::AC)
    return PowerState::Unknown;
  if (phase_ == PowerPhase::Failed && observed == attempt_)
    return PowerState::Failed;
  if (phase_ != PowerPhase::Ready)
    return PowerState::Restoring;
  // AC can overtake the preceding notification before the owner runs. Only a
  // resident graph may skip recovery on this new AC revision.
  if (published_ && published_->revision != observed.revision && !loop_.core_->weightsHeld())
    return PowerState::Restoring;
  return PowerState::Available;
}

bool PowerControl::serving() const { return state(config_.gate->read()) == PowerState::Available; }

PowerSnapshot PowerControl::snapshot() const {
  const auto observed = config_.gate->read();
  return {observed, phase_, state(observed) == PowerState::Available, borrowed_, failure_, releases_,
          attempts_, releaseMilliseconds_, recoveryMilliseconds_, lastDelay_};
}

PowerState PowerControl::submit(EngineRequest request) {
  const PowerState current = state(config_.gate->read());
  if (current != PowerState::Available)
    return current;
  if (config_.healthy && !config_.healthy())
    throw std::runtime_error("cannot submit to an unhealthy engine");
  Observation decision;
  if (!loop_.core_->submitIf(std::move(request), [&] {
        decision = config_.gate->read();
        return state(decision) == PowerState::Available;
      }))
    return state(decision);
  // Preserve the decision at the admission boundary, even if another edge preceded Accepted.
  publish(decision);
  return PowerState::Available;
}

void PowerControl::announce() { publish(config_.gate->read()); }

void PowerControl::publish(Observation observed) {
  if (stopped_ || !loop_.ready_)
    return;
  const PowerState current = state(observed);
  if (published_ && published_->revision == observed.revision && published_->state == current &&
      published_->repliesFile == loop_.repliesFile_)
    return;
  const protocol::PowerEvent event{current, current == PowerState::Available ? loop_.config_.engine.maxContext : 0,
                                   observed.revision, loop_.repliesFile_};
  if (loop_.send(event))
    published_ = event;
}

void PowerControl::start(Task task, std::function<void()> work) {
  task_ = task;
  worker_->start(std::move(work));
}

void PowerControl::drained() {
  if (config_.gate->read().source != Power::AC)
    drained_ = AwakeClock::now();
}

void PowerControl::release() {
  if (!freeze())
    return;
  const bool stale = phase_ == PowerPhase::Restoring;
  phase_ = PowerPhase::Releasing;
  began_ = loop_.monotonicMilliseconds();
  start(Task::Release, [this, stale, drained = std::exchange(drained_, {})] {
    // AC may save the serving graph up to this boundary. A stale restore was never published.
    if (!stale && config_.gate->read().source == Power::AC)
      return;
    logLine("Power: releasing weights");
    pendingDelay_ = drained ? std::optional{millisecondsSince(*drained)} : std::nullopt;
    if (!loop_.core_->releaseWeights(Engine::ReleaseReason::Battery))
      throw std::logic_error("battery release lost its idle engine");
  });
}

void PowerControl::resume() {
  if (config_.healthy && !config_.healthy())
    throw std::runtime_error("the restored engine is unhealthy");
  if (config_.gate->read() != attempt_) {
    release();
    return;
  }
  if (borrowed_)
    thaw();
  const double now = loop_.monotonicMilliseconds();
  loop_.core_->startIdleClock(now);
  phase_ = PowerPhase::Ready;
  drained_.reset();
  recoveryMilliseconds_ = now - began_;
  failure_.clear();
  failures_ = 0;
  logLine("Power: inference ready");
}

void PowerControl::fail(Task task, std::exception_ptr error) {
  // Only a refused allocation leaves an installed WeightMemory safe to retry. Any other
  // failure of restore() follows the normal engine failure path, even on a newer power edge.
  std::string detail;
  bool temporary = false;
  try {
    std::rethrow_exception(error);
  } catch (const metal::MetalAllocationError &refusal) {
    detail = refusal.what();
    temporary = true;
  } catch (const std::exception &failure) {
    if (task == Task::Restore)
      throw;
    detail = failure.what();
  } catch (...) {
    if (task == Task::Restore)
      throw;
    detail = "unknown model recovery failure";
  }
  if (config_.gate->read() != attempt_) {
    phase_ = PowerPhase::Suspended;
    return;
  }
  failure_ = std::move(detail);
  logLine("Power recovery failed: ", failure_);
  phase_ = PowerPhase::Failed;
  // At most one timed retry per AC observation. A new AC edge starts its own attempt.
  if (++failures_ == 1 && temporary)
    retryAt_ = loop_.monotonicMilliseconds() + 1000.0;
}

void PowerControl::finish() {
  auto result = worker_->take();
  if (!result)
    return;
  const Task task = std::exchange(task_, Task::None);
  if (*result) {
    if (task != Task::Load && task != Task::Restore)
      std::rethrow_exception(*result);
    fail(task, *result);
    if (task == Task::Restore)
      start(Task::Abandon, [this] { loop_.core_->abandonPowerRestore(true); });
    return;
  }
  switch (task) {
  case Task::Release:
    if (loop_.core_->weightsHeld()) {
      phase_ = PowerPhase::Draining;
      thaw();
      break;
    }
    releaseMilliseconds_ = loop_.monotonicMilliseconds() - began_;
    lastDelay_ = pendingDelay_;
    ++releases_;
    phase_ = PowerPhase::Suspended;
    thaw();
    break;
  case Task::Abandon:
    if (phase_ != PowerPhase::Failed)
      phase_ = PowerPhase::Suspended;
    thaw();
    break;
  case Task::Load: {
    auto candidate = std::exchange(candidate_, {});
    if (config_.gate->read() != attempt_) {
      start(Task::Discard, [candidate = std::move(candidate)] {});
      break;
    }
    if (!candidate.install || !candidate.beginServing)
      throw std::logic_error("incomplete cold load on current power");
    candidate.install();
    // From this point the graph survives further edges. Keep admission closed and
    // status available while the worker closes the startup claim and syncs the marks.
    if (config_.capture)
      config_.capture();
    borrowed_ = true;
    start(Task::Activate, std::move(candidate.beginServing));
    break;
  }
  case Task::Activate:
    thaw();
    resume();
    break;
  case Task::Discard:
    phase_ = PowerPhase::Suspended;
    break;
  case Task::Restore:
  case Task::None:
    break;
  }
}

void PowerControl::restore(Observation observed) {
  if (phase_ != PowerPhase::Restoring) {
    if (loop_.core_ && !freeze())
      return;
    if (attempt_ != observed)
      failures_ = 0;
    failure_.clear();
    attempt_ = observed;
    ++attempts_;
    began_ = loop_.monotonicMilliseconds();
    phase_ = PowerPhase::Restoring;
    if (!loop_.core_) {
      start(Task::Load, [this, observed] {
        candidate_ = config_.load([gate = config_.gate, observed] { return gate->read() != observed; });
      });
      return;
    }
    // A writer wakes the loop itself. Its thread is joined by the next restore or abandon on the worker.
    loop_.core_->setCompletionNotifier(loop_.notifier_);
  }
  if (loop_.core_->weightsWriting())
    return;
  if (observed != attempt_) {
    if (loop_.core_->weightsHeld())
      release();
    else
      start(Task::Abandon, [this] { loop_.core_->abandonPowerRestore(false); });
  } else if (loop_.core_->weightsHeld()) {
    resume();
  } else {
    const double now = loop_.monotonicMilliseconds();
    start(Task::Restore, [this, now] { loop_.core_->restorePowerWeights(now); });
  }
}

void PowerControl::advance() {
  if (stopped_)
    return;
  if (task_ != Task::None)
    finish();
  const auto observed = config_.gate->read();
  if (task_ != Task::None) {
    announce();
    return;
  }
  if (phase_ == PowerPhase::Ready && state(observed) != PowerState::Available)
    phase_ = PowerPhase::Draining;
  if (phase_ == PowerPhase::Restoring) {
    restore(observed);
  } else if (observed.source != Power::AC) {
    retryAt_.reset();
    if (!loop_.core_) {
      phase_ = PowerPhase::Suspended;
    } else if (phase_ != PowerPhase::Suspended) {
      phase_ = PowerPhase::Draining;
      if (loop_.core_->weightsHeld()) {
        release();
      } else if (loop_.core_->idle()) {
        if (!loop_.core_->weightsSnapshot().restoring) {
          phase_ = PowerPhase::Suspended;
        } else if (freeze()) {
          phase_ = PowerPhase::Releasing;
          start(Task::Abandon, [this] { loop_.core_->abandonPowerRestore(false); });
        }
      }
    }
    // A pending prefetch of an already released graph may be waiting for old callbacks.
    if (phase_ == PowerPhase::Suspended && borrowed_)
      thaw();
  } else if (phase_ == PowerPhase::Draining && loop_.core_->weightsHeld()) {
    if (borrowed_)
      thaw();
    if (config_.healthy && !config_.healthy())
      throw std::runtime_error("cannot resume an unhealthy engine");
    drained_.reset();
    phase_ = PowerPhase::Ready;
  } else if (phase_ != PowerPhase::Ready &&
             (phase_ != PowerPhase::Draining || loop_.core_->idle()) &&
             (phase_ != PowerPhase::Failed || observed != attempt_ ||
              (retryAt_ && loop_.monotonicMilliseconds() >= *retryAt_))) {
    retryAt_.reset();
    // A due retry can still be behind an outstanding cache write or callback.
    // Keep draining a partial demand restore until we actually take it over.
    if (phase_ == PowerPhase::Failed)
      phase_ = PowerPhase::Suspended;
    restore(observed);
  }
  announce();
}

} // namespace splash::engine
