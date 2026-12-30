# Free memory on battery

Turn on **Free memory on battery** in the app's launch settings and restart
the server, or start this build from a checkout with an installed model.

```sh
make -j4
./splash serve --offline --model "$MODEL" --pause-on-battery --idle-release off
```

In a second terminal run `./splash opencode`. Pass the same `--port` to both
commands if the server uses another port. The idle timer and battery setting
are independent. Without `--pause-on-battery`, Splash starts no power observer
and keeps the normal 1.9.3 startup, idle and manual release policies.

- On battery, new inference requests fail immediately. All jobs already
  accepted by the engine, including queued work and streams, can finish.
- The engine releases model memory at the first safe point. If AC returns
  before release starts, the healthy graph can keep serving. After release,
  AC reloads the model automatically, even with an empty queue.
- An unknown power source closes admission until AC is confirmed. Starting on
  battery or unknown power brings up the control server with model metadata
  and the tokenizer. The first AC load builds and warms the model. The
  launcher's normal file preparation still applies. Use `--offline` for
  already installed weights. Unplugging during the first load or warmup
  stops preparation at the next safe boundary. The same process starts the
  control server with inference paused and tries again on AC without a request.
- A power change keeps the server, native process, cache identity and model
  selection. Cancellations, deadlines, shutdown and genuine failures retain
  their normal meanings. Do not expect data already evicted, invalidated or
  lost in an earlier process to return.

## OpenCode

This behavior was checked with [DmytroOrlov/opencode at
dceadf8](https://github.com/DmytroOrlov/opencode/tree/dceadf847c7badc5beaa20b00e2f0c614bbfe758).
Choose a provider and a model already configured in that client. For example,
set the top-level `fallback` in your OpenCode config using
`provider/model#variant` and replace the placeholders.

```json
{
  "fallback": "provider/model#variant"
}
```

**The fallback provider receives the context OpenCode sends for that
attempt.** This can include conversation history, code and tool output.
Check that the provider is appropriate for the project. Splash returns a local
error. Only OpenCode can choose a different provider and send a request to it.
`splash opencode` preserves an explicit `fallback`, including `null`. The
[default in this fork](https://github.com/DmytroOrlov/opencode/blob/dceadf847c7badc5beaa20b00e2f0c614bbfe758/packages/core/src/config/fallback.ts)
when the field is omitted is `mlx/qwen3.8-27b#xhigh`, another local model.
Configure a remote fallback explicitly if you want one.

With `--max-context auto`, each launch of `splash opencode` reads the first
model in `/v1/models`. For an 8,192-token plan it sets `limit.context` to
8,192, `limit.input` to 6,144 and `limit.output` to 2,048, even if the model
supports 131,072. This lets the client compact history before the engine
refuses an oversized prompt.

If you start OpenCode during a cold pause, you can use the fallback right
away. After the first successful load, compare `effective_context_tokens`
from `/status` with the context printed by the launcher. If the limit differs,
restart the client with `splash opencode` to pick up the plan. Do the same after an
engine relaunch that shrinks the window. A running client keeps its launch
configuration. A warm pause and resume in the same process keep the budget.

The following results assume a safe attempt before output, no plugin changing
retry policy, and an available distinct reserve. Both HTTP providers in the
test ran on loopback. The local endpoint was Splash, the reserve returned
synthetic SSE and OpenCode used its actual HTTP client and session runner.

| Case | HTTP attempts in order | `RetryScheduled` | Outcome |
| --- | --- | ---: | --- |
| Chat Completions or Responses on battery | Splash 503 → reserve 200 | 0 | One reserve generation succeeds |
| `fallback: null` or the same provider and model, even with a different variant | Splash 503 | 0 | Original refusal |
| Reserve calls a tool on battery | Splash 503 → reserve 200 → Splash 503 | 0 | Tool runs once, next step fails |
| A new user turn after AC and readiness | Splash 200 | 0 | Local answer |

The tool case is an important limitation of
[the client's recovery policy](https://github.com/DmytroOrlov/opencode/blob/dceadf847c7badc5beaa20b00e2f0c614bbfe758/packages/core/src/session/runner/llm.ts).
`DistinctOnly` can choose a reserve for one attempt. A later step can return
to the primary while the reserve is already used for that turn. Check the
tool result before requesting another action. No setting is changed for the
next turn. In separate controls with local provider stubs, a plain 503, a 503
with `Retry-After` and a 429 each scheduled one retry before reserve selection.

## HTTP

A valid new request on confirmed battery gets an HTTP/1.1 response like this
on `/v1/chat/completions`, `/v1/completions` and `/v1/responses`. Both
`stream: true` and `stream: false` use this response. The body has no trailing
newline.

```http
HTTP/1.1 503 Service Unavailable
Content-Type: application/json
Content-Length: 167
x-should-retry: false
Cache-Control: no-store

{"error":{"message":"Local inference is paused while this Mac is on battery. Connect to power or use another model.","type":"server_error","code":"battery_suspended"}}
```

The [client reads the exact value `false` on a failed HTTP response](https://github.com/DmytroOrlov/opencode/blob/dceadf847c7badc5beaa20b00e2f0c614bbfe758/packages/ai/src/schema/errors.ts).
The code identifies the reason. There is no `Retry-After`, successful stream
header, assistant role, ping or SSE byte before the refusal.

| Other power code | Message |
| --- | --- |
| `power_source_unknown` | Local inference is paused because this Mac's power source is unknown. Connect to power or use another model. |
| `power_recovering` | Local inference is restoring the model after a power change. Wait for readiness or use another model. |
| `power_recovery_failed` | Local inference could not restore the model after a power change. Check /status or use another model. |

The same no-retry headers apply to these refusals. Judgments uses the OpenAI
error shape. Messages keeps its Anthropic `overloaded_error` and System One
keeps 529 and its request ID. Authentication still runs first. Ordinary
overload, engine failure and validation retain their own HTTP policies.

## Status

`GET /health` checks the control service. `GET /ready` returns 503 while
inference is closed. `GET /status`, `GET /metrics`, `GET /v1/models`, token
counts and GPU share remain available. Neither `POST /v1/memory/release`
nor `POST /v1/gpu-share` requests a reload. A manual release during an
active job remains busy.

- In battery mode, `/status` keeps the configured ceiling in
  `capabilities.max_context_tokens`. Its `effective_context_tokens` is the
  usable context while ready and `null` during a pause or recovery.
  `/v1/models` reports the last confirmed plan in this native process
  (`max_model_len` and `context_length` on every alias). Before the first
  successful load it reports the ceiling without loading weights.
  A job's prompt usage records the engine's limit as `capacity_tokens`
  alongside `prefix_tokens`, `state_source`, `lost_state` and `reuse_end`.
- `control_ready`, `inference_ready`, `model_resident` and `weights.restoring`
  answer different questions. An ordinary idle release can still accept work
  on AC. A draining engine can still hold weights on battery.
- `power.source` is `ac`, `battery` or `unknown`. `power.revision` orders
  observations in one process. `power.state` runs through `ready`, `draining`,
  `releasing`, `suspended`, `restoring` or `failed`. See `power.error` for a
  recovery failure. A private cold load reports no model metrics until publication.
- `power.resource_snapshot_frozen` marks the last safe sample during a handoff.
  Check `power.releases`, `power.recovery_attempts`, `last_drain_to_release_ms`,
  `last_release_ms` and `last_recovery_ms` under `power`. The drain delay is
  present when there was a finishing job. It includes the wait for remaining
  transfers and callbacks. The recovery timer measures the load attempt.
  Measure memory separately.

## Native lifecycle

This port starts at [Splash 1.9.3](https://github.com/incoai/splash/tree/0f6074d4fb75d46f692ba410fe993916ae7b6cec)
and takes the opt-in behavior from [the 1.7.3 fork](https://github.com/DmytroOrlov/splash/commit/77df03416c747912fe09363ec1d00ac2a01a4ef4).
The warm path changes FR-B00/04 of the earlier migration spec. It keeps the
engine, runtime model and residency handles. Full teardown is a measurement
control only.

1. Register the IOKit source before sampling. The callback records source and
   revision in one atomic word and wakes the owner. A late initial sample
   cannot replace a notification. If registration fails, the source stays
   unknown and the log asks for a restart. Only the loop owner changes
   serving state.
2. The HTTP handler checks for a power refusal before queue admission. Python
   checks again at submission. `Engine::submitIf` checks the source after
   validating the request and before changing any queue. A successful read
   admits that request even if power changes before the scheduler runs.
3. The owner checks progress on both sides of a tick. The last terminal event
   can start a release without another request or an idle tick. It waits for
   engine work, command passes, masks, image work, weight writers, KV and
   state transfers and outstanding copies of the completion callback.
   The last callback's retirement wakes the owner.
4. One worker borrows the idle graph exclusively. It checks for AC again at
   the irreversible boundary. A completed release counts even if a newer
   observation arrived before the owner read the result. Status uses the
   frozen sample until the graph comes back. GPU share changes are retained.
5. `Engine::releaseWeights` uses `WeightResidency` and `ReleasableMemory` for
   images, step scratch, the expert store and the ANE program. Only the
   battery reason avoids the governor's forced release of the prefix cache.
   Compatible KV, GDN and composite checkpoints, window tails, the last
   reply and WriteBehind remain under ordinary memory and disk policy.
   Pressure can still reclaim them. SSD formats, quotas and encryption are
   unchanged.
6. AC drives the existing incremental restore without a synthetic job.
   An obsolete restore waits for its writer and releases partial work.
   Both initial and deferred loads build a private graph for one AC
   revision. A different revision cancels further startup operations and
   warmup steps, even if AC has already returned. Only process shutdown
   interrupts Metal command waits. An obsolete candidate is discarded in
   engine, model, resources order.
7. The owner's last check of the AC revision before installation commits
   the graph to normal shutdown and cache closing. A discarded graph never
   begins SSD crash probation. For a deferred load the worker synchronizes
   the serving and probation markers after installation. Control requests
   remain available and admission stays closed. A power change during this
   step now belongs to the installed graph. The owner checks current AC and
   health again before opening. A refused allocation
   has one timed retry after a second. A new AC edge can retry a failed private
   load or allocation. A corrupt live weight image follows normal engine
   failure supervision.

Protocol 22 extends 1.9.3's protocol 21. The 16-byte header and status schema 9
remain. Both peers must be updated together. One `ReadyEvent` per process
carries the ceiling and any known replies file. In this mode the owner sends
a `PowerEvent` at startup and on changes, including the effective context and
the replies file learned on first AC. These notices replace the earlier
FR-B19 status polling design so HTTP refusals and recovery are prompt with no
idle traffic. Status is fenced by process generation and source revision.
`AcceptedEvent` permits stream keepalives while a job waits for a lane.
`StartEvent` adds capacity to the 1.9.3 reuse fields. The server checks it
against the context at admission even if the Mac is now on battery.

## Measurements on a Mac

One M4 Pro (48 GiB, macOS 26.7.3), Muse Glimmer 1.5 30B Ora GGUF
2.5 bpw, 8,192-token context, two lanes, `--verify-rows all` and
`--idle-release off`. These are observations from a particular run, not
latency bounds. We used real weights, Metal, ANE and storage. A test observer
delivered power changes through a private FIFO. The shipping IOKit observer
was tested separately at startup on AC. Physical unplug, sleep and wake
still need a manual run.

The first cold shell used 1.84 MiB of physical footprint. Its first AC load
took 24.11 s. The two warm cycles below ran in PID 63703 with one
`ReadyEvent`, no SSD cache and no incoming frames between the last terminal
event and the worker's release confirmation. The new refusal arrived before
the old job finished in both cycles.

| Cycle | Terminal to release start | Release duration | Physical MiB before → 3 s after | Metal MiB before → after | KV + state MiB retained | AC to open |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 0.274 ms | 33.4 ms | 11,918 → 1,249 | 11,541 → 981 | 107 + 69 | 3.226 s |
| 2 | 0.326 ms | 35.8 ms | 11,939 → 1,277 | 11,556 → 996 | 107 + 84 | 3.048 s |

The OS charges memory for a while after release. Physical footprint from
`proc_pid_rusage` was still 10,805 and 10,491 MiB in the immediate samples.
The 3-second measurement is taken **after** confirmation. Metal uses
`memory_actual.current_bytes`, the larger of backend allocations and the
device's current allocations. Its total
already includes cache allocations and the 793.5 MiB of ANE split buffers
and surfaces. The split program unloaded and reloaded in both cycles. The
private ANE service's footprint was not measured. RSS alone misses much of
this memory.

Each request added 65 generated tokens and 63 synthetic suffix tokens to the
next prompt. For the 4,224 and 4,352 token prompts, both KV and restored state
matched 4,160 and 4,288 tokens from RAM. The scheduler and target each
processed **64 new prefill rows** per request, just as on continuous AC.
The same result held with a 2 GiB encrypted SSD cache (PID 69884, 79,790,080
bytes written) and when its write budget ran out (PID 72214, 229,376 bytes
written, `writes_gated=budget`). Neither read the prefix from disk. Each
run used one Ready and two cycles. Their respective terminal-to-release
delays were 0.714/0.627 and 11.706/1.758 ms. WriteBehind and retirement
can take longer than in the RAM-only case. An exhausted disk budget can still
cost persistence on exit.

A shorter answer shows why a continuous-AC control matters. For 4,096 input
tokens, 24 output and 65 appended tokens, the next prompt had 4,185 tokens.
Both runs matched 4,096 KV tokens but resumed at the compatible state at
4,064. Both processed 121 rows. A token outside a reusable checkpoint can
require replay even when every retained page survives.

### Full teardown control

In a separate native benchmark (PID 79002, SSD off) the same 1.9.3 builder
served each prompt. At idle after each answer the benchmark destroyed the
whole `ServingRuntime`, drained its autorelease pool and built a fresh one
in the same process. Each new graph announced Ready once. The two teardown
samples gave 262/268 MiB physical after 3 seconds and 0.70 MiB of Metal
allocations. The split and its surfaces went away. Rebuilding to readiness
took 23.50/23.61 s. The in-memory cache also went away, so the next requests
matched zero and processed 4,224/4,352 rows. This measures whole-graph
destruction including the cache. It does not estimate an alternative that
extracts the cache and attaches it to a replacement engine.

Keeping the live graph freed roughly 10.3 GiB of Metal memory, kept the
prefix usable without SSD and cut recovery to about three seconds on this
configuration. It left roughly 1 GiB more resident than teardown. Keeping
the graph also avoids rebinding the memory ledger, step scratch, elastic
pools and deferred writes across engine lifetimes. Only the incremental path
is used in service.

## Reproduce the measurements

Use a supported Mac on AC with an already prepared, readable model directory
(`MODEL_ROOT`, the directory passed to `serve-native`, including the model
manifest). Supply a model with at least 8,192 tokens of context. Close other
GPU workloads and run separately from Metal shader validation. The probe
writes JSON lines to stdout and the native log to stderr. It uses a private
temporary home, cache and encryption key.

```sh
make install-development
make -j4 build/splash build/splash-power-test
.venv/bin/python -m dev.tests.battery_real "$MODEL_ROOT" --interrupt-start
.venv/bin/python -m dev.tests.battery_real "$MODEL_ROOT" --control > build/ac.jsonl
for disk in off on spent; do
  .venv/bin/python -m dev.tests.battery_real "$MODEL_ROOT" --disk "$disk" \
    --against build/ac.jsonl > "build/battery-$disk.jsonl" || break
done
```

For just the startup check, stop after `--interrupt-start`. This uses auto
context, disables ANE and idle release, and switches the test FIFO to battery
on the first warming event. It requires an incomplete warmup, an empty shell
and automatic recovery on AC with one Ready. Add `--expert-memory-gib 16`
for a model that needs that expert store.

`--control` omits the option. The test observer fails if constructed in this
run. The three power runs use a private observer linked into the test binary
alone. `spent` uses a very small write allowance and checks that the budget
limited writes. `--against` compares the prompt hashes, reuse telemetry and
actual prefill rows with the control. Use the same model and token settings
in both runs. To check a longer prompt, pass `--prefix-tokens 16384` to each
command. This raises the test context to 32,768. For the shorter-answer
control, use `--cycles 1 --reply-tokens 24 --suffix-tokens 65`.

For a streaming MoE model, add the same expert limit to both commands. For
example, `--expert-memory-gib 16` requests a 16 GiB store. The probe records
the store's live arena and resident expert count. It checks both are zero
after a release and the arena is back before new inference. The store's cap
and staging size describe its layout. Use the Metal and physical measurements
for memory savings.

For a real cable test, start on battery. The command below uses the shipping
binary and IOKit. Connect power and unplug when prompted. Disconnect promptly
after the first token so the extra request arrives before the generation
ends. The manual test asks for 129 output tokens to allow for reaction time.
Its external AC timer includes that time. Compare with the native
`last_recovery_ms`.

```sh
.venv/bin/python -m dev.tests.battery_real "$MODEL_ROOT" --manual --disk off
```

Look for one PID and one Ready, two releases and restores, a refusal before
each terminal event, matching cache identities, and the prefill deltas for
the same suffix in the control. Compare physical and Metal samples, the KV
and state allocations, and the split's actual state. A stopped or unsupported
split cannot establish ANE unload. A real memory warning, disk damage or
a missing checkpoint can reduce reuse.
