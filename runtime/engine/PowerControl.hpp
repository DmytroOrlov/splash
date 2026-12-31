#pragma once

#include "AwakeClock.hpp"
#include "engine/PowerSource.hpp"
#include "engine/Protocol.hpp"

#include <functional>
#include <memory>
#include <optional>
#include <string>

namespace splash::engine {

class NativeRuntime;
struct EngineRequest;

enum class PowerPhase { Ready, Draining, Releasing, Suspended, Restoring, Failed };

struct PowerSnapshot {
  Observation observed;
  PowerPhase phase;
  bool available;
  bool borrowed;
  std::string failure;
  uint64_t releases;
  uint64_t attempts;
  double lastReleaseMilliseconds;
  double lastRecoveryMilliseconds;
  std::optional<double> lastDrainToReleaseMilliseconds;
};

// A cold load constructs one private graph. Only the owner may install it.
struct PowerConfig {
  struct Candidate {
    std::function<void()> install;      // The owner commits the graph to normal shutdown.
    std::function<void()> beginServing; // Only then may the worker arm persistent cache probation.
  };
  std::shared_ptr<PowerGate> gate;
  std::function<Candidate(std::function<bool()>)> load;
  // Save the last safe status sample before lending the graph to the worker.
  std::function<void()> capture;
  std::function<bool()> healthy;
};

class PowerControl final {
public:
  PowerControl(NativeRuntime &loop, PowerConfig config);
  ~PowerControl();

  void arm();
  void advance();
  // No engine access on the owner during an exclusive loan or callback retirement.
  [[nodiscard]] bool borrowed() const noexcept { return borrowed_; }
  [[nodiscard]] PowerSnapshot snapshot() const;
  [[nodiscard]] std::optional<double> retryAt() const noexcept { return retryAt_; }
  [[nodiscard]] bool serving() const;
  // Returns a refusal on the closed side of the same fence as submit.
  [[nodiscard]] protocol::PowerState submit(EngineRequest request);
  void announce();
  void drained();
  void stop();

private:
  class Worker;
  enum class Task { None, Release, Restore, Load, Activate, Discard, Abandon };
  void start(Task task, std::function<void()> work);
  void finish();
  void fail(Task task, std::exception_ptr error);
  void publish(Observation observed);
  void resume();
  void release();
  void restore(Observation observed);
  [[nodiscard]] bool freeze();
  void thaw();
  [[nodiscard]] protocol::PowerState state(Observation observed) const;

  NativeRuntime &loop_;
  PowerConfig config_;
  PowerPhase phase_;
  std::optional<protocol::PowerEvent> published_;
  Observation attempt_{};
  std::optional<double> retryAt_;
  uint64_t failures_ = 0;
  uint64_t releases_ = 0;
  uint64_t attempts_ = 0;
  std::string failure_;
  double began_ = 0;
  std::optional<AwakeClock::time_point> drained_;
  std::optional<double> pendingDelay_, lastDelay_;
  double releaseMilliseconds_ = 0;
  double recoveryMilliseconds_ = 0;
  bool borrowed_ = false;
  bool stopped_ = false;
  std::weak_ptr<void> callbacks_;
  Task task_ = Task::None;
  PowerConfig::Candidate candidate_;
  // Destroyed before all the state the worker can reach.
  std::unique_ptr<Worker> worker_;
};

} // namespace splash::engine
