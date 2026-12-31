"""The admission boundary precedes every HTTP success byte."""

import json
import os
import queue
import threading
from unittest import mock

from dev.tests import native_peer
from dev.tests.server_fixtures import (
    READY,
    FakeFactory,
    FakeRuntime,
    FakeTokenizer,
    HarnessTestCase,
    Plan,
    chat_body,
    engine_ready,
    judgment_body,
    request_body,
    wait_until,
)
from install import clients, launcher
from server import protocol as wire
from server import runtime as engine
from server import server as api

BATTERY = "Local inference is paused while this Mac is on battery. Connect to power or use another model."
OPENAI = ("/v1/chat/completions", "/v1/completions", "/v1/responses")


def body_for(path, stream):
    if path == "/v1/judgments":
        return judgment_body()
    if path == "/v1/systemone":
        return {
            "model": "test-model",
            "state": {},
            "questions": {"claim": {"type": "noul", "criteria": {}}},
        }
    if path == "/v1/completions":
        return {"model": "test-model", "prompt": "hello", "stream": stream}
    return request_body(path, stream=stream)


class HeldAfterAdmission(FakeRuntime):
    """Only the test can unlock the generation. An expired test never produces success."""

    def __init__(self, *plans):
        super().__init__(*plans)
        self.power = wire.PowerEvent(wire.PowerState.AVAILABLE, 128, 1)
        self.unlock = threading.Event()

    def _run(self, call):
        call.emit(wire.AcceptedEvent(call.request_id))
        if not self.unlock.wait(15):
            call.complete(error=TimeoutError("test failed to release an admitted call"))
            return
        super()._run(call)


class BatteryTests(HarnessTestCase):
    def answer(self, harness, path, *, stream=False, key=None):
        connection = harness.connection()
        try:
            headers = {"Content-Type": "application/json"}
            if key:
                headers["Authorization"] = f"Bearer {key}"
            connection.request(
                "POST", path, json.dumps(body_for(path, stream)), headers
            )
            response = connection.getresponse()
            data = response.read()
            self.assertEqual(
                response.getheader("Content-Type"), "application/json", data
            )
            self.assertEqual(int(response.getheader("Content-Length")), len(data))
            return response, json.loads(data)
        finally:
            connection.close()

    def check_pause(self, response, body, code="battery_suspended", message=BATTERY):
        self.assertEqual(response.version, 11)
        self.assertEqual(response.status, 503, body)
        self.assertEqual(response.getheader("x-should-retry"), "false")
        self.assertEqual(response.getheader("Cache-Control"), "no-store")
        self.assertIsNone(response.getheader("Retry-After"))
        self.assertEqual(
            body, {"error": {"message": message, "type": "server_error", "code": code}}
        )

    def test_late_refusal_after_a_keepalive_was_due(self):
        # The reader is still waiting for the result of submit. Force one
        # whole HTTP idle interval to elapse before the engine answers.
        for path in OPENAI + ("/v1/messages",):
            for stream in (False, True):
                with self.subTest(path=path, stream=stream):
                    runtime = FakeRuntime(manual=True)
                    runtime.power = wire.PowerEvent(wire.PowerState.AVAILABLE, 128, 1)
                    harness = self.harness(runtime)
                    original = harness.backend.submit

                    def submit(job):
                        original(job)
                        take = job.events.get
                        waiting = True

                        def get(timeout):
                            nonlocal waiting
                            if waiting:
                                waiting = False
                                runtime.calls[-1].complete(
                                    error=engine.RequestFailed(
                                        1, b"battery_suspended", b"native detail"
                                    )
                                )
                                raise queue.Empty
                            return take(timeout=timeout)

                        job.events.get = get

                    with (
                        mock.patch.object(api, "SSE_KEEPALIVE_SECONDS", 0),
                        mock.patch.object(harness.backend, "submit", submit),
                    ):
                        response, body = self.answer(harness, path, stream=stream)
                    self.assertEqual(len(runtime.calls), 1)
                    self.assertFalse(runtime.calls[0].started)
                    if path == "/v1/messages":
                        self.assertEqual(response.status, 503)
                        self.assertEqual(body["error"]["type"], "overloaded_error")
                        self.assertEqual(body["error"]["message"], BATTERY)
                    else:
                        self.check_pause(response, body)

    def test_confirmed_battery_precedes_even_a_full_queue_and_keeps_existing_sse(self):
        active = Plan([[4]])
        runtime = HeldAfterAdmission(active)
        harness = self.harness(runtime, queue_size=1)
        with mock.patch.object(api, "SSE_KEEPALIVE_SECONDS", 0.01):
            connection, stream = harness.open_stream(
                OPENAI[0], chat_body(stream=True, reasoning_effort="none")
            )
        try:
            self.assertEqual(stream.readline(), b": splash-keepalive\n")
            self.assertFalse(active.started.is_set())
            runtime.power = wire.PowerEvent(wire.PowerState.BATTERY, 0, 1)
            for path in OPENAI:
                for streaming in (True, False):
                    self.check_pause(*self.answer(harness, path, stream=streaming))
            self.assertFalse(runtime.unlock.is_set())
            self.assertFalse(runtime.calls[0].done)
            self.assertEqual(len(runtime.calls), 1)
        finally:
            runtime.unlock.set()
            rest = stream.read()
            connection.close()
        self.assertIn(b"assistant", rest)
        self.assertEqual(rest.count(b"[DONE]"), 1)
        self.assertEqual(runtime.cancel_count, 0)

    def test_usage_carries_the_serving_capacity_beside_the_reuse_boundary(self):
        active = Plan([[4]], matched_tokens=1)
        active.start += (128,)
        runtime = HeldAfterAdmission(active)
        runtime.unlock.set()
        harness = self.harness(runtime)
        response, body = self.answer(harness, OPENAI[0])
        self.assertEqual(response.status, 200, body)
        usage = body["usage"]["prompt_tokens_details"]
        self.assertEqual(usage["capacity_tokens"], 128)
        self.assertEqual(usage["cached_tokens"], 1)
        self.assertEqual(usage["reuse_end"], "prefix_end")

    def test_unknown_and_recovery_have_distinct_reasons_at_both_boundaries(self):
        for state, code, message in (
            (
                wire.PowerState.UNKNOWN,
                "power_source_unknown",
                "Local inference is paused because this Mac's power source is unknown. Connect to power or use another model.",
            ),
            (
                wire.PowerState.RESTORING,
                "power_recovering",
                "Local inference is restoring the model after a power change. Wait for readiness or use another model.",
            ),
            (
                wire.PowerState.FAILED,
                "power_recovery_failed",
                "Local inference could not restore the model after a power change. Check /status or use another model.",
            ),
        ):
            with self.subTest(state=state):
                runtime = FakeRuntime()
                harness = self.harness(runtime)
                runtime.power = wire.PowerEvent(state, 0, 1)
                self.check_pause(
                    *self.answer(harness, OPENAI[2], stream=True), code, message
                )
                self.assertFalse(runtime.calls)
                runtime.power = wire.PowerEvent(wire.PowerState.AVAILABLE, 128, 1)
                failure = engine.RequestFailed(1, code.encode(), b"battery_suspended")
                with mock.patch.object(runtime, "submit", side_effect=failure):
                    self.check_pause(*self.answer(harness, OPENAI[0]), code, message)

    def test_scoring_and_messages_keep_their_dialects(self):
        runtime = FakeRuntime()
        runtime.power = wire.PowerEvent(wire.PowerState.BATTERY, 0, 1)
        harness = self.harness(runtime)
        self.check_pause(*self.answer(harness, "/v1/judgments"))
        for path in ("/v1/messages", "/v1/systemone"):
            response, data = self.answer(harness, path)
            self.assertEqual(response.getheader("x-should-retry"), "false")
            self.assertIsNone(response.getheader("Retry-After"))
            self.assertEqual(response.getheader("Cache-Control"), "no-store")
            self.assertEqual(data["error"]["message"], BATTERY)
            if path == "/v1/messages":
                self.assertEqual(response.status, 503)
                self.assertEqual(data["type"], "error")
                self.assertEqual(data["error"]["type"], "overloaded_error")
            else:
                self.assertEqual(response.status, 529)
                self.assertTrue(response.getheader("x-typesafe-request-id"))
                self.assertEqual(data["error"]["code"], "battery_suspended")
        self.assertFalse(runtime.calls)

    def test_authentication_and_other_failures_keep_their_policy(self):
        runtime = FakeRuntime()
        harness = self.harness(runtime, api_key="secret")
        runtime.power = wire.PowerEvent(wire.PowerState.BATTERY, 0, 1)
        denied, _ = self.answer(harness, OPENAI[0], key="wrong")
        self.assertEqual(denied.status, 401)
        self.assertEqual(denied.getheader("WWW-Authenticate"), "Bearer")
        self.assertIsNone(denied.getheader("x-should-retry"))
        self.check_pause(*self.answer(harness, OPENAI[0], key="secret"))
        runtime.power = wire.PowerEvent(wire.PowerState.AVAILABLE, 128, 1)
        failure = engine.RequestFailed(
            1, b"capacity", BATTERY.encode(), retryable=True, retry_after_seconds=7
        )
        with mock.patch.object(runtime, "submit", side_effect=failure):
            response, body = self.answer(harness, OPENAI[0], key="secret")
        self.assertEqual(response.status, 503, body)
        self.assertEqual(response.getheader("Retry-After"), "7")
        self.assertIsNone(response.getheader("x-should-retry"))
        self.assertNotEqual(body["error"]["code"], "battery_suspended")

    def test_control_discovery_and_counts_do_not_wake_a_cold_shell(self):
        runtime = FakeRuntime()
        runtime.power = wire.PowerEvent(wire.PowerState.UNKNOWN, 0, 1)
        runtime.status_event = native_peer.status_event(
            ready=False, inference_ready=False, control_ready=True, model_resident=False
        )
        harness = self.harness(runtime)
        for path, expected in (
            ("/health", 200),
            ("/ready", 503),
            ("/metrics", 200),
            ("/v1/models", 200),
            ("/status", 200),
        ):
            status, _, payload = harness.request("GET", path)
            self.assertEqual(status, expected, payload)
            if path == "/status":
                snapshot = json.loads(payload)
                self.assertFalse(snapshot["inference_ready"])
                self.assertIsNone(snapshot["effective_context_tokens"])
            if path == "/v1/models":
                model = json.loads(payload)["data"][0]
                self.assertEqual(
                    model["context_length"], runtime.capabilities.max_context_tokens
                )
        for path, body in (
            ("/v1/chat/completions/count_tokens", chat_body()),
            ("/v1/messages/count_tokens", request_body("/v1/messages")),
            ("/v1/memory/release", {}),
            ("/v1/gpu-share", {"percent": 75}),
        ):
            status, _, payload = harness.request("POST", path, body)
            self.assertEqual(status, 200, (path, payload))
        self.assertEqual(runtime.gpu_shares, [75])
        self.assertEqual(runtime.release_calls, 1)
        self.assertFalse(runtime.calls)

    def check_client(self, harness, context, output, fallback="test/cloud#high"):
        status, _, payload = harness.request("GET", "/v1/models")
        self.assertEqual(status, 200, payload)
        models = json.loads(payload)["data"]
        for model in models:
            self.assertEqual(model["max_model_len"], context)
            self.assertEqual(model["context_length"], context)
        args = launcher.parse_args(
            ["opencode", "--port", str(harness.server.server_port)]
        )
        with (
            mock.patch.dict(
                os.environ,
                {"OPENCODE_CONFIG_CONTENT": json.dumps({"fallback": fallback})},
                clear=True,
            ),
            mock.patch.object(
                clients, "find_executable", return_value="/fake/opencode"
            ),
            mock.patch.object(clients, "probe_major_version", return_value=2),
            mock.patch.object(launcher.os, "execvpe") as run,
        ):
            launcher.coding_client(args)
            config = json.loads(run.call_args.args[2]["OPENCODE_CONFIG_CONTENT"])
        self.assertEqual(config["fallback"], fallback)
        provider = config["provider"]["splash"]
        self.assertEqual(
            provider["models"][models[0]["id"]]["limit"],
            {"context": context, "input": context - output, "output": output},
        )

    def test_discovery_and_input_validation_use_the_same_plan(self):
        class Tokens(FakeTokenizer):
            def __call__(self, text, **kwargs):
                return {"input_ids": [101] * 9000}

        runtime = FakeRuntime()
        runtime.power = wire.PowerEvent(wire.PowerState.AVAILABLE, 8192, 1)
        runtime.status_event = native_peer.status_event(
            maximum_context_tokens=8192,
            effective_context_tokens=8192,
            inference_ready=True,
            control_ready=True,
            power={"revision": 1, "state": "ready", "source": "ac"},
        )
        harness = self.harness(
            runtime,
            tokenizer=Tokens(),
            max_context=131072,
            served_model_names=("local",),
        )
        self.assertEqual(harness.request("GET", "/ready")[0], 200)
        snapshot = json.loads(harness.request("GET", "/status")[2])
        self.assertEqual(snapshot["capabilities"]["max_context_tokens"], 131072)
        self.assertEqual(snapshot["effective_context_tokens"], 8192)
        for path in OPENAI[:2]:
            response, body = self.answer(harness, path)
            self.assertEqual(response.status, 400, body)
            self.assertEqual(body["error"]["code"], "context_length_exceeded")
        self.check_client(harness, 8192, 2048)
        self.assertFalse(runtime.calls)

    def test_discovery_keeps_only_this_generations_confirmed_context(self):
        factory = FakeFactory(
            initial_output=native_peer.serialize_event(READY)
            + native_peer.serialize_event(
                wire.PowerEvent(wire.PowerState.BATTERY, 0, 1)
            )
        )
        runtime = engine.MultiplexedRuntime(
            process_factory=factory, pause_on_battery=True
        )
        self.addCleanup(runtime.close)
        self.assertTrue(runtime.wait_ready(1))
        harness = self.harness(runtime)
        self.check_client(harness, 131072, 32768)
        first = factory.processes[0]
        first.send(wire.PowerEvent(wire.PowerState.AVAILABLE, 16384, 2))
        wait_until(lambda: runtime.power.context == 16384)
        self.check_client(harness, 16384, 4096)
        first.send(wire.PowerEvent(wire.PowerState.UNKNOWN, 0, 3))
        wait_until(lambda: runtime.power.state == wire.PowerState.UNKNOWN)
        self.check_client(harness, 16384, 4096, fallback=None)
        # Drive relaunch ourselves so the new cold generation is observable.
        with (
            mock.patch.object(runtime, "on_engine_failure", None),
            mock.patch.object(runtime._crash_trace, "dump"),
        ):
            first.kill()
            self.assertTrue(runtime.wait_ready(1))
        self.check_client(harness, 131072, 32768)
        factory.processes[1].send(wire.PowerEvent(wire.PowerState.AVAILABLE, 8192, 2))
        wait_until(lambda: runtime.power.context == 8192)
        self.check_client(harness, 8192, 2048)
        self.assertEqual(len(factory.processes), 2)

    def test_discovery_keeps_the_serving_limit_until_a_relaunch_is_ready(self):
        factory = FakeFactory(
            initial_output=native_peer.serialize_event(READY)
            + native_peer.serialize_event(
                wire.PowerEvent(wire.PowerState.AVAILABLE, 8192, 1)
            )
        )
        runtime = engine.MultiplexedRuntime(
            process_factory=factory, pause_on_battery=True
        )
        self.addCleanup(runtime.close)
        self.assertTrue(runtime.wait_ready(1))
        harness = self.harness(runtime)
        self.check_client(harness, 8192, 2048)
        # Hold both startup notices so discovery can run between them.
        factory.initial_output = b""
        with (
            mock.patch.object(runtime, "on_engine_failure", None),
            mock.patch.object(runtime._crash_trace, "dump"),
        ):
            factory.processes[0].kill()
            runtime.start()
            wait_until(lambda: runtime.restart_count == 1)
            self.assertFalse(runtime.ready)
            self.check_client(harness, 8192, 2048)
            second = factory.processes[1]
            second.send(engine_ready(8192))
            wait_until(lambda: runtime._ready_message is not None)
            self.assertFalse(runtime.ready)
            self.check_client(harness, 8192, 2048)
            second.send(wire.PowerEvent(wire.PowerState.AVAILABLE, 4096, 1))
            self.assertTrue(runtime.wait_ready(1))
        self.check_client(harness, 4096, 1024)

    def test_discovery_with_fixed_context_and_without_power_control(self):
        for power in (None, wire.PowerEvent(wire.PowerState.AVAILABLE, 8192, 1)):
            runtime = FakeRuntime()
            runtime.power = power
            self.check_client(self.harness(runtime, max_context=8192), 8192, 2048)
            self.assertFalse(runtime.calls)

    def test_old_status_after_power_cycle_cannot_replace_a_newer_sample(self):
        runtime = FakeRuntime()
        harness = self.harness(runtime)
        backend = harness.backend

        def serving(revision):
            runtime.power = wire.PowerEvent(wire.PowerState.AVAILABLE, 92, revision)
            runtime.status_event = native_peer.status_event(
                maximum_context_tokens=92,
                effective_context_tokens=92,
                inference_ready=True,
                power={"revision": revision, "state": "ready", "source": "ac"},
                control_ready=True,
            )
            return runtime.status_event

        delayed = serving(1)
        serving(3)
        self.assertTrue(backend.is_ready())
        with mock.patch.object(runtime, "status", return_value=delayed):
            self.assertFalse(backend.is_ready())
        self.assertEqual(backend.status_snapshot["power"]["revision"], 3)
        runtime.restart_count += 1
        serving(1)
        self.assertTrue(backend.is_ready())
        self.assertEqual(backend.status_snapshot["power"]["revision"], 1)

    def test_cached_or_inconsistent_status_cannot_reopen_the_gate(self):
        runtime = FakeRuntime()
        runtime.power = wire.PowerEvent(wire.PowerState.AVAILABLE, 92, 1)
        runtime.status_event = native_peer.status_event(
            maximum_context_tokens=92,
            effective_context_tokens=92,
            inference_ready=True,
            power={"revision": 1, "state": "ready", "source": "ac"},
            control_ready=True,
        )
        harness = self.harness(runtime)
        self.assertTrue(harness.backend.is_ready())
        self.assertEqual(harness.app.max_context, 92)
        self.assertGreater(harness.app.declared_context, 92)
        with mock.patch.object(runtime, "status", side_effect=TimeoutError):
            self.assertFalse(harness.backend.is_ready())
        for state, context in (
            (wire.PowerState.BATTERY, 0),
            (wire.PowerState.AVAILABLE, 91),
        ):
            runtime.power = wire.PowerEvent(state, context, 1)
            snapshot = harness.app.status()
            self.assertFalse(snapshot["ready"])
            self.assertFalse(snapshot["inference_ready"])
            self.assertIsNone(snapshot["effective_context_tokens"])
