"""Real Metal, weights and cache. Only the observer is simulated unless --manual is given.

Run as .venv/bin/python -m dev.tests.battery_real MODEL_DIRECTORY. No HTTP,
model downloads, system power changes or user cache. JSON lines go to stdout.
"""

import argparse
import array
import base64
import ctypes
import hashlib
import json
import os
import select
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

from server import protocol as wire


def check(condition, message):
    if not condition:
        raise RuntimeError(message)


def memory(pid):
    # sys/resource.h rusage_info_v0 on Darwin. The two sizes below are bytes,
    # not counters of allocations or estimates derived from file lengths.
    usage = (ctypes.c_uint64 * 12)()
    call = ctypes.CDLL(None, use_errno=True).proc_pid_rusage
    if call(pid, 0, ctypes.byref(usage)):
        raise OSError(ctypes.get_errno(), "proc_pid_rusage")
    return {"rss": usage[8], "phys_footprint": usage[9]}


def report(kind, **fields):
    print(json.dumps({"sample": kind, **fields}), flush=True)


class Session:
    def __init__(self, args, root):
        self.parser = wire.FrameParser()
        self.ready = 0
        self.buffer = b""
        self.args = args
        self.released = threading.Event()
        self.power = None
        self.pipe = None
        env = {**os.environ, "HOME": str(root), "CFFIXED_USER_HOME": str(root)}
        env.pop("SPLASH_TEST_POWER_PIPE", None)
        env.pop("SPLASH_TEST_INITIAL_POWER", None)
        if not args.manual and not args.control:
            path = root / "power"
            os.mkfifo(path, 0o600)
            self.pipe = os.open(path, os.O_RDWR)
            env.update(
                SPLASH_TEST_POWER_PIPE=str(path),
                SPLASH_TEST_INITIAL_POWER="A" if args.interrupt_start else "B",
            )
        # In the control run the test observer would fail immediately without a FIFO.
        binary = "build/splash" if args.manual else "build/splash-power-test"
        command = [
            binary,
            "serve-native",
            str(args.model),
            str(args.context),
            "auto",
            "0" if args.disk == "off" else str(2 << 30),
            "--idle-release",
            "off",
            "--max-concurrent-requests",
            "2",
            "--verify-rows",
            "all",
        ]
        if args.interrupt_start:
            command.extend(("--ane", "off"))
        if args.expert_memory_gib:
            command.extend(("--expert-memory", str(args.expert_memory_gib << 30)))
        if not args.control:
            command.append("--pause-on-battery")
        if args.disk != "off":
            key = root / "key"
            key.write_bytes(base64.urlsafe_b64encode(os.urandom(32)))
            key.chmod(0o600)
            cache = root / "cache"
            cache.mkdir()
            command.extend(("--persistent-cache", str(key), "--cache-dir", str(cache)))
            if args.disk == "spent":
                command.extend(("--max-cache-disk-writes", "1"))
        self.process = subprocess.Popen(
            command,
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            env=env,
        )
        self.log = threading.Thread(target=self.log_lines, daemon=True)
        self.log.start()

    def log_lines(self):
        for line in self.process.stderr:
            if b"Weights released for power suspension" in line:
                self.released.set()
            sys.stderr.buffer.write(line)
            sys.stderr.flush()

    def close(self):
        self.process.stdin.close()
        try:
            code = self.process.wait(timeout=60)
        except subprocess.TimeoutExpired:
            self.process.terminate()
            self.process.wait(timeout=60)
            raise
        finally:
            if self.pipe is not None:
                os.close(self.pipe)
            self.log.join(timeout=5)
        check(code == 0, f"native exited with {code}")

    def send(self, frame):
        self.process.stdin.write(wire.serialize_message(frame))
        self.process.stdin.flush()

    def event(self, deadline):
        while True:
            if not self.buffer:
                source = self.process.stdout
                if not select.select(
                    [source], [], [], max(0, deadline - time.monotonic())
                )[0]:
                    raise TimeoutError("no native event")
                self.buffer = os.read(source.fileno(), 65536)
                check(self.buffer, "native connection closed")
            step = self.parser.consume(self.buffer)
            check(not step.issue, str(step.issue))
            self.buffer = self.buffer[step.consumed_bytes :]
            if step.frame:
                event = wire.decode_frame(step.frame)
                if isinstance(event, wire.ReadyEvent):
                    self.ready += 1
                    check(self.ready == 1, "second Ready")
                if isinstance(event, wire.PowerEvent):
                    self.power = event
                    check(
                        event.state != wire.PowerState.FAILED, "power recovery failed"
                    )
                return event

    def notice(self, state):
        deadline = time.monotonic() + 300
        while not self.power or self.power.state != state:
            event = self.event(deadline)
            check(isinstance(event, (wire.ReadyEvent, wire.PowerEvent)), repr(event))

    def change(self, source):
        if self.pipe is None:
            action = "Connect AC" if source == "A" else "Unplug AC"
            print(f"{action} now", file=sys.stderr, flush=True)
        else:
            os.write(self.pipe, source.encode("ascii"))

    def status(self):
        self.send(wire.StatusRequestFrame(5678))
        deadline = time.monotonic() + 15
        while True:
            event = self.event(deadline)
            if isinstance(event, wire.StatusJsonEvent):
                return json.loads(event.json)
            check(isinstance(event, wire.PowerEvent), repr(event))

    def sample(self, name, status=None):
        if status is None:
            status = self.status()
        pid = self.process.pid
        power = status.get("power") if self.args.control else status["power"]
        check(
            not power or not power["resource_snapshot_frozen"],
            "resource sample is stale",
        )
        report(
            name,
            pid=pid,
            ready_events=self.ready,
            disk_mode=self.args.disk,
            observer="off"
            if self.args.control
            else "IOKit"
            if self.args.manual
            else "test",
            **memory(pid),
            power=power,
            metal=status.get("memory_actual"),
            weights=status["weights"],
            kv=status.get("kv", {}).get("allocated_bytes"),
            state=status.get("state", {}).get("allocated_bytes"),
            cached_pages=status.get("kv", {}).get("pages_cache"),
            cached_state=status.get("state", {}).get("bytes"),
            ane=status.get("ane_ffn"),
            experts={
                k: (status.get("streamed_experts") or {}).get(k)
                for k in (
                    "cap_bytes",
                    "arena_bytes",
                    "staging_bytes",
                    "resident",
                    "experts",
                )
            }
            if status.get("streamed_experts")
            else None,
            disk={
                k: status.get("disk", {}).get(k)
                for k in (
                    "persistent",
                    "write_budget_bytes",
                    "writes_gated",
                    "written_bytes",
                    "read_bytes",
                )
            },
        )
        return status

    def request(self, ident, tokens, count):
        self.send(
            wire.RequestFrame(
                ident,
                wire.RequestPriority.FOREGROUND,
                time.time_ns() // 1000 + 180_000_000,
                180_000_000,
                count,
                array.array("I", tokens),
                wire.SamplingParameters(),
                1,
                wire.ConstraintMode.NONE,
                (),
                (),
                0,
                wire.RequestFlag.RETURN_PROGRESS
                | wire.RequestFlag.IGNORE_END_OF_SEQUENCE,
                0,
            )
        )

    def interrupt_start(self):
        deadline = time.monotonic() + 120
        progress = self.event(deadline)
        check(isinstance(progress, wire.WarmingEvent), repr(progress))
        self.change("B")
        while True:
            event = self.event(deadline)
            if isinstance(event, wire.ReadyEvent):
                break
            check(isinstance(event, wire.WarmingEvent), repr(event))
            progress = event
        state = self.event(deadline)
        check(
            isinstance(state, wire.PowerEvent)
            and state.state == wire.PowerState.BATTERY,
            f"unexpected initial admission: {state}",
        )
        paused = self.status()
        report(
            "interrupted",
            pid=self.process.pid,
            steps_done=progress.steps_done,
            steps=progress.steps,
            power=paused["power"],
        )
        check(progress.steps_done < progress.steps, "finished warmup on battery")
        check(
            paused["control_ready"]
            and not paused["inference_ready"]
            and paused["effective_context_tokens"] is None
            and not paused["model_resident"]
            and "warmup" not in paused,
            "stale graph",
        )
        self.change("A")
        # Do not send even a status request until the owner reports live capacity.
        self.notice(wire.PowerState.AVAILABLE)
        live = self.status()
        check(self.ready == 1 and live["inference_ready"], "recovery failed")
        check(live["effective_context_tokens"] == self.power.context > 0, "capacity")
        report(
            "recovered",
            pid=self.process.pid,
            ready_events=self.ready,
            context=self.power.context,
        )

    def resume(self, label):
        begin = time.monotonic()
        self.change("A")
        self.notice(wire.PowerState.AVAILABLE)
        elapsed = (time.monotonic() - begin) * 1000
        status = self.sample(label)
        check(
            status["inference_ready"] and self.power.context == self.args.context,
            "restored capacity",
        )
        check(not status["weights"]["released"], "restored without weights")
        if experts := status.get("streamed_experts"):
            check(experts["arena_bytes"] > 0, "expert storage did not return")
        if status["ane_ffn"]["state"] == "split":
            check(
                not status["ane_ffn"]["program_released"], "ANE program did not return"
            )
        if self.args.disk != "off":
            check(
                status["disk"]["persistent"] and self.power.replies_file,
                "no persistent cache",
            )
        report("ac_to_available", ms=elapsed)
        return status

    def cold_start(self):
        if self.args.control:
            deadline = time.monotonic() + 300
            while not self.ready:
                event = self.event(deadline)
                check(
                    isinstance(event, (wire.WarmingEvent, wire.ReadyEvent)), repr(event)
                )
            status = self.sample("control_ac")
            check(
                status["ready"] and "power" not in status, "unexpected power observer"
            )
            return status
        self.notice(wire.PowerState.BATTERY)
        cold = self.sample("cold")
        check(
            self.ready == 1 and not cold["model_resident"] and "warmup" not in cold,
            "cold load",
        )
        self.request(999, [10, 11], 1)
        refused = self.event(time.monotonic() + 5)
        check(
            isinstance(refused, wire.ErrorEvent)
            and refused.code == b"battery_suspended",
            repr(refused),
        )
        return self.resume("first_ac")

    def settled_memory(self):
        # A time series AFTER confirmed release, never a readiness or synchronization condition.
        begin = time.monotonic()
        for offset in (0.1, 1, 3):
            check(
                not select.select(
                    [self.process.stdout],
                    [],
                    [],
                    max(0, begin + offset - time.monotonic()),
                )[0],
                "unexpected native output while suspended",
            )
            report(
                "after_release",
                ms=(time.monotonic() - begin) * 1000,
                **memory(self.process.pid),
            )

    def run(self):
        before = self.cold_start()
        identity = before["identity"]["cache"]
        tokens = [
            100 + ((i * 17 + i // 37) % 2000) for i in range(self.args.prefix_tokens)
        ]
        previous_boundary = 0
        for cycle in range(self.args.cycles + 1):
            check(before["identity"]["cache"] == identity, "changed cache identity")
            self.released.clear()
            pause = not self.args.control and cycle < self.args.cycles
            output, next_refused, started, accepted = [], False, None, self.args.control
            expected = self.args.reply_tokens
            ident = cycle + 1
            self.request(ident, tokens, expected)
            deadline = time.monotonic() + 180
            while True:
                event = self.event(deadline)
                if isinstance(event, wire.AcceptedEvent):
                    check(event.request_id == ident and not accepted, repr(event))
                    accepted = True
                elif isinstance(event, wire.StartEvent):
                    check(
                        event.request_id == ident and accepted and started is None,
                        repr(event),
                    )
                    check(
                        event.capacity_tokens
                        == (0 if self.args.control else self.args.context),
                        "wrong serving capacity",
                    )
                    started = event
                elif isinstance(event, wire.TokensEvent):
                    check(
                        event.request_id == ident and started is not None, repr(event)
                    )
                    first = not output
                    output.extend(event.tokens)
                    if first and pause:
                        self.send(wire.StatusRequestFrame(81))
                elif isinstance(event, wire.StatusJsonEvent):
                    check(event.correlation_id == 81, repr(event))
                    self.sample("before_battery", json.loads(event.json))
                    self.change("B")
                elif isinstance(event, wire.PowerEvent):
                    check(event.state == wire.PowerState.BATTERY and pause, repr(event))
                    self.request(1000 + ident, [10, 11], 1)
                elif isinstance(event, wire.ErrorEvent):
                    check(
                        event.request_id == 1000 + ident
                        and not next_refused
                        and event.code == b"battery_suspended"
                        and not event.retryable,
                        repr(event),
                    )
                    next_refused = True
                elif isinstance(event, wire.DoneEvent):
                    check(
                        event.request_id == ident and len(output) == expected,
                        repr(event),
                    )
                    check(
                        not pause or next_refused,
                        "new refusal arrived after generation",
                    )
                    break
                else:
                    check(isinstance(event, wire.PromptProgressEvent), repr(event))
            if pause:
                # No incoming bytes between Done and the worker reporting the actual physical release.
                check(
                    self.released.wait(timeout=60),
                    "no release after the terminal event",
                )
                owner = time.monotonic() + 10
                while self.status()["power"]["state"] != "suspended":
                    check(time.monotonic() < owner, "release not acknowledged")
            after = self.sample("battery" if pause else "answer")
            prefill = (
                after["scheduler"]["prefill_rows"] - before["scheduler"]["prefill_rows"]
            )
            target = (
                after["draft_context"]["target_prefill_rows"]
                - before["draft_context"]["target_prefill_rows"]
            )
            reuse = dict(
                request=ident,
                prompt=len(tokens),
                prompt_sha256=hashlib.sha256(array.array("I", tokens)).hexdigest(),
                matched=started.matched_prompt_tokens,
                prefix=started.prefix_tokens,
                source=started.state_source.name,
                reuse_end=started.reuse_end.name,
                lost_state=started.lost_state,
                output=len(output),
                scheduler_prefill=prefill,
                target_prefill=target,
            )
            report("inference", refused_before_done=next_refused, **reuse)
            if self.args.control_rows:
                other = self.args.control_rows[cycle]
                for key, value in reuse.items():
                    # A compatible checkpoint can move between tiers.
                    if key != "source":
                        check(
                            value == other[key],
                            f"request {ident} differs from control: {key} {value} vs {other[key]}",
                        )
            check(
                after["identity"]["cache"] == identity and self.ready == 1,
                "cache or generation changed",
            )
            check(
                prefill == len(tokens) - started.matched_prompt_tokens,
                "unexpected prefill work",
            )
            if target:
                check(target == prefill, "unexpected target model prefill work")
            if self.args.disk == "spent":
                check(
                    after["disk"]["writes_gated"] == "budget",
                    "disk write budget did not bind",
                )
            if cycle:
                # 1.9.3 captures the last complete page strictly before the generation prompt.
                # A later reply checkpoint, if available, should match the continuous-AC control.
                check(
                    started.matched_prompt_tokens >= previous_boundary,
                    "a saved prompt prefix was replayed",
                )
            if pause:
                check(
                    after["power"]["releases"] == ident
                    and "last_drain_to_release_ms" in after["power"],
                    "missed the terminal transition",
                )
                check(
                    after["weights"]["released"] and not after["inference_ready"],
                    "battery admission",
                )
                if before.get("streamed_experts"):
                    experts = after["streamed_experts"]
                    check(
                        experts["arena_bytes"] == 0 and experts["resident"] == 0,
                        "expert weights still resident",
                    )
                if after["ane_ffn"]["state"] == "split":
                    check(
                        after["ane_ffn"]["program_released"], "ANE program still loaded"
                    )
                check(
                    after["memory_actual"]["current_bytes"]
                    < before["memory_actual"]["current_bytes"],
                    "Metal memory did not decrease",
                )
                self.settled_memory()
                before = self.resume("restored")
            else:
                before = after
            previous_boundary = (len(tokens) - 1) // 32 * 32
            tokens += output + [
                2500 + 67 * cycle + i for i in range(self.args.suffix_tokens)
            ]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("model", type=Path)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "--control", action="store_true", help="same requests with power handling off"
    )
    parser.add_argument(
        "--against",
        type=Path,
        help="compare prompts, matched states and prefill with --control JSON lines",
    )
    parser.add_argument(
        "--expert-memory-gib",
        type=int,
        help="stream experts through a fixed-size store on MoE models",
    )
    parser.add_argument("--prefix-tokens", type=int, default=4096)
    parser.add_argument("--suffix-tokens", type=int, default=63)
    parser.add_argument("--reply-tokens", type=int)
    mode.add_argument(
        "--manual",
        action="store_true",
        help="start on battery and follow the power prompts",
    )
    mode.add_argument(
        "--interrupt-start",
        action="store_true",
        help="disconnect at the first warming event, then recover on AC with auto context and ANE off",
    )
    parser.add_argument("--disk", choices=("off", "on", "spent"), default="off")
    parser.add_argument("--cycles", type=int, default=2)
    args = parser.parse_args()
    if args.expert_memory_gib is not None:
        check(args.expert_memory_gib > 0, "provide a positive expert memory size")
    if args.reply_tokens is None:
        args.reply_tokens = 129 if args.manual else 65
    check(32 <= args.prefix_tokens <= 32768, "choose 32–32768 input tokens")
    check(1 <= args.suffix_tokens <= 128, "choose 1–128 appended tokens")
    check(1 <= args.reply_tokens <= 256, "choose 1–256 output tokens")
    check(1 <= args.cycles <= 8, "choose 1–8 cycles")
    length = (
        args.prefix_tokens
        + args.cycles * (args.reply_tokens + args.suffix_tokens)
        + args.reply_tokens
    )
    args.context = max(8192, 1 << (length - 1).bit_length())
    if args.interrupt_start:
        args.context = "auto"
    args.control_rows = []
    if args.against:
        check(
            not (args.control or args.interrupt_start), "--against needs a power cycle"
        )
        rows = [json.loads(line) for line in args.against.read_text().splitlines()]
        check(
            rows and rows[0]["sample"] == "control_ac", "need the stdout of --control"
        )
        args.control_rows = [row for row in rows if row["sample"] == "inference"]
        check(
            len(args.control_rows) == args.cycles + 1,
            "different cycle count in control",
        )
    with tempfile.TemporaryDirectory() as directory:
        session = Session(args, Path(directory))
        try:
            if args.interrupt_start:
                session.interrupt_start()
            else:
                session.run()
        finally:
            session.close()


if __name__ == "__main__":
    main()
