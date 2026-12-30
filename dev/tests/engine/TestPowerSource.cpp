// Linked ahead of libsplash.a only by the real-model power test. No switches in the shipped observer.
#include "engine/PowerSource.hpp"

#include <cerrno>
#include <cstdlib>
#include <fcntl.h>
#include <stdexcept>
#include <sys/stat.h>
#include <thread>
#include <unistd.h>

namespace splash::engine {
namespace {

Power power(char c) { return c == 'A' ? Power::AC : c == 'B' ? Power::Battery : Power::Unknown; }

class TestSource final : public PowerSource {
public:
  explicit TestSource(const std::shared_ptr<PowerGate> &gate) {
    const char *path = std::getenv("SPLASH_TEST_POWER_PIPE");
    struct stat info{};
    if (!path || lstat(path, &info) || !S_ISFIFO(info.st_mode))
      throw std::runtime_error("test power requires a private FIFO");
    fd_ = open(path, O_RDWR | O_CLOEXEC | O_NOFOLLOW);
    if (fd_ < 0)
      throw std::runtime_error("cannot open test power FIFO");
    const char *initial = std::getenv("SPLASH_TEST_INITIAL_POWER");
    gate->observe(initial ? power(*initial) : Power::Unknown, true);
    reader_ = std::thread([fd = fd_, gate] {
      for (;;) {
        char c;
        ssize_t n = read(fd, &c, 1);
        if (n < 0 && errno == EINTR) continue;
        if (n != 1 || !c) return;
        gate->observe(power(c));
      }
    });
  }

  ~TestSource() override {
    char end = 0;
    while (write(fd_, &end, 1) < 0 && errno == EINTR) {}
    reader_.join();
    close(fd_);
  }
private:
  int fd_;
  std::thread reader_;
};

} // namespace

std::unique_ptr<PowerSource> observeSystemPower(std::shared_ptr<PowerGate> gate) {
  return std::make_unique<TestSource>(gate);
}

} // namespace splash::engine
