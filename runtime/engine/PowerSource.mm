#include "engine/PowerSource.hpp"

#include "StderrLine.hpp"

#include <IOKit/ps/IOPowerSources.h>

#include <future>
#include <thread>

namespace splash::engine {
namespace {

Power sample() noexcept {
  CFTypeRef info = IOPSCopyPowerSourcesInfo();
  if (!info)
    return Power::Unknown;
  CFStringRef type = IOPSGetProvidingPowerSourceType(info);
  Power power = Power::Unknown;
  if (type && CFEqual(type, CFSTR(kIOPMACPowerKey)))
    power = Power::AC;
  else if (type && CFEqual(type, CFSTR(kIOPMBatteryPowerKey)))
    power = Power::Battery;
  CFRelease(info);
  return power;
}

void changed(void *context) noexcept {
  static_cast<PowerGate *>(context)->observe(sample());
}

class SystemPowerSource final : public PowerSource {
public:
  explicit SystemPowerSource(const std::shared_ptr<PowerGate> &gate) {
    std::promise<CFRunLoopRef> registered;
    auto result = registered.get_future();
    thread_ = std::thread([gate, registered = std::move(registered)]() mutable {
      CFRunLoopSourceRef source = IOPSNotificationCreateRunLoopSource(changed, gate.get());
      if (!source) {
        registered.set_value(nullptr);
        return;
      }
      CFRunLoopRef loop = CFRunLoopGetCurrent();
      CFRetain(loop);
      CFRunLoopAddSource(loop, source, kCFRunLoopDefaultMode);
      registered.set_value(loop);
      CFRunLoopRun();
      CFRunLoopRemoveSource(loop, source, kCFRunLoopDefaultMode);
      CFRelease(source);
    });
    loop_ = result.get();
    if (!loop_) {
      thread_.join();
      logLine("Power notifications unavailable. Inference stays paused until Splash is restarted.");
      gate->observe(Power::Unknown, true);
      return;
    }
    // A notification after registration may have beaten the initial sample.
    gate->observe(sample(), true);
  }

  ~SystemPowerSource() override {
    if (!loop_)
      return;
    // Also works when stop races the observer's first turn of the run loop.
    CFRunLoopRef loop = loop_;
    CFRunLoopPerformBlock(loop, kCFRunLoopDefaultMode, ^{ CFRunLoopStop(loop); });
    CFRunLoopWakeUp(loop);
    thread_.join();
    CFRelease(loop);
  }

private:
  CFRunLoopRef loop_ = nullptr;
  std::thread thread_;
};

} // namespace

std::unique_ptr<PowerSource> observeSystemPower(std::shared_ptr<PowerGate> gate) {
  return std::make_unique<SystemPowerSource>(gate);
}

} // namespace splash::engine
