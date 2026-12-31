#pragma once

#include <atomic>
#include <cstdint>
#include <functional>
#include <memory>
#include <utility>

namespace splash::engine {

enum class Power { Unknown, Battery, AC };

struct Observation {
  Power source = Power::Unknown;
  uint64_t revision = 0;
  bool operator==(const Observation &) const = default;
};

// The source and revision are one atomic value. IOKit never waits behind request validation,
// allocation or an owner/worker lock. The engine's final read orders admission against observation.
class PowerGate final {
public:
  explicit PowerGate(std::function<void()> wake) : wake_(std::move(wake)) {}

  void observe(Power source, bool initial = false) {
    auto previous = current_.load();
    for (;;) {
      const auto value = static_cast<uint64_t>(source);
      if ((previous & kMask) == kStopped || (previous && (initial || (previous & kMask) == value)))
        return;
      if (current_.compare_exchange_weak(previous, ((previous & ~kMask) + 4) | value)) {
        wake();
        return;
      }
    }
  }

  [[nodiscard]] Observation read() const noexcept {
    const auto value = current_.load();
    const auto source = value & kMask;
    return {source == kStopped ? Power::Unknown : static_cast<Power>(source), value >> 2};
  }

  void stop() noexcept { current_.fetch_or(kStopped); }
  void wake() const {
    if ((current_.load() & kMask) != kStopped)
      wake_();
  }

private:
  static constexpr uint64_t kMask = 3, kStopped = 3;
  static_assert(std::atomic<uint64_t>::is_always_lock_free);
  std::atomic<uint64_t> current_{0};
  std::function<void()> wake_;
};

// Destruction unregisters notifications and joins the observer before the control shell goes away.
class PowerSource {
public:
  virtual ~PowerSource() = default;
};

[[nodiscard]] std::unique_ptr<PowerSource> observeSystemPower(std::shared_ptr<PowerGate> gate);

} // namespace splash::engine
