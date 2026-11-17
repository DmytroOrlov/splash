runtime: preserve warm state across battery suspension

Battery suspension is deliberately not a process restart and not a second form
of cold startup. The useful state lives across several ownership layers that do
not have the same lifetime, and collapsing those layers makes the feature look
simpler while silently destroying the property it exists to preserve.

The central contract is:

    control/process generation
        outlives
    retained cache/KV/state graph
        outlives
    ModelResidency + RuntimeModel + Engine

Battery removes the last residency stratum while keeping the first two alive.
AC reconstructs the disposable stratum around the retained graph in the same
native generation. The retained stratum includes WriteBehind persistence intent;
recovery is not allowed to rebuild Cache, KV/state backing or their identities.

Several tempting simplifications are therefore incorrect. Restarting the child,
destroying all RuntimeResources, keeping ModelResidency inside the retained base
graph, keeping Engine permanently embedded in NativeRuntime, treating
ReadyEvent as current inference readiness, or replaying the old prompt during
recovery all produce superficially simpler code but break warm recovery in
different ways.

Preserve the following invariants when modifying this code.

Process generation and inference lifecycle are different things
---------------------------------------------------------------

The native process and FdTransport remain alive across intentional
AC -> Battery -> AC transitions, including repeated cycles. There is exactly
one ReadyEvent per process generation, not one per Engine publication.

ReadyEvent means that the protocol/control shell exists. It does not mean that
an Engine, RuntimeModel, ModelResidency, or inference-ready model is currently
resident. inference_ready may transition true -> false -> true many times
inside one generation without another ReadyEvent.

Only an actual child failure creates a new process generation and therefore a
new ReadyEvent. Battery suspension must never be implemented by killing or
replacing the child.

This distinction is required for more than protocol neatness. Retained state
contains process-local identity and SlotFile-owned backing/workers; some of the
useful backing is intentionally scratch/process-local and cannot be recovered by
starting a new child and reconstructing objects with similar values.

Do not introduce a second "recovery ready" handshake. Dynamic lifecycle state
belongs to status, not to the one-shot generation handshake.

Control readiness and inference readiness are intentionally independent
-----------------------------------------------------------------------

A model-less native process can be control-ready while inference-ready is false.

That state is valid and important: status, health, metrics, model metadata and
other control-plane requests remain observable while model residency is absent.

Do not collapse:

    process alive
    control_ready
    inference_ready
    model_resident

into one boolean.

Status/readiness inspection must remain passive. Reading /ready, /status,
/health, /metrics or /v1/models while suspended must not load weights, recreate
RuntimeResources, publish an Engine, call wait_ready(), replace the process, or
otherwise make inference available as a side effect.

The static ReadyEvent and dynamic context values have different meanings
----------------------------------------------------------------------

There are deliberately three related but non-interchangeable context values.

ReadyEvent maxContextTokens is the static configured/pre-residency capability
ceiling for the process generation. It exists before the recovered Engine may
exist and does not change when recovery resolves a smaller memory-plan context.
The control handshake remains one-shot even when that ceiling differs from
what a later Engine can actually serve.

/v1/models likewise reports that static configured capability, not the
momentary serving limit.

lifecycle/status effective_context_tokens is the current authoritative serving
context. An inference-ready status is invalid unless this value is present,
positive, within the configured ceiling, and agrees with the live Engine.

StartEvent capacityTokens is per-request telemetry and must follow the currently
published Engine, not the historical ReadyEvent ceiling. Engine adoption
therefore updates NativeRuntime's request-telemetry context only after that
exact Engine is successfully published.

Do not make ReadyEvent dynamic, emit another ReadyEvent after recovery, derive
effective context from historical startup/warmup data, or use the static model
capability as the current request limit.

Malformed or internally inconsistent inference-ready context data must fail
closed rather than falling back to a plausible-looking old value.

Wire framing and status schemas remain separate compatibility axes. The
migration retains the 16-byte wire frame header, advances the coordinated
native/Python protocol codecs to v12 for StartEvent.capacityTokens, and
preserves status schema v6. Historical v7 framing, a 24-byte header and
removed event fields are not restored. Capacity refusals are request-scoped
nonretryable ErrorEvents, not the retired CapacityExhaustedEvent.

The ownership split is intentional
----------------------------------

RuntimeResources is the retainable base graph after startup ownership has been
split. It retains MetalBackend and MemoryGovernor, Cache/StateCache, KV
pool/tier/backing, StateStorage and SlotFiles, SSD readers and directory state,
and the pending WriteBehind persistence work.

ModelResidency owns the disposable LoadedModel/weight images, streamed stores,
execution bindings and optional ANE residency. It is deliberately movable out
of RuntimeResources. RuntimeModel and Engine borrow this stratum while serving.

The normal suspended destruction order is:

    Engine
      -> RuntimeModel
      -> ModelResidency

while RuntimeResources and the retained Cache/KV/state graph remain alive.

Do not put the disposable ModelResidency back inside the permanent
RuntimeResources lifetime merely because the old ownership shape is simpler.
That would retain the weight residency Battery is specifically intended to
release. Do not reconstruct the retained base on warm recovery, either.

Persistent cache identity is derived from the combined model layout and
KV/state format and scaling, rather than the application's build ID. Retained
Cache, target/draft layout, WriteBehind intent and SlotFile-backed state must
stay attached to the same compatible graph across warm recovery. Restoring an
older build-specific namespace rule would unnecessarily discard that reuse.

Likewise, do not keep Engine permanently embedded in NativeRuntime. Engine
borrows valid Cache and Model references; making those references nullable or
rebindable merely to preserve the old ownership shape weakens a useful
invariant. NativeRuntime is instead the long-lived control/protocol shell and
owns an Engine only while inference residency is actually published.

Cold Battery startup and warm Battery suspension are different states
--------------------------------------------------------------------

Do not unify these two cases.

After a normal AC session is suspended, RuntimeResources and the useful
Cache/KV/CompositeState/SlotFile/WriteBehind graph intentionally remain alive.
A valid warm candidate borrows precisely that graph and owns only its private
ModelResidency, RuntimeModel and Engine until publication.

If the process starts while already on Battery or with unknown power, none of
that expensive base graph has been created yet. The process starts only the
model-less control shell:

    no RuntimeResources
    no ModelResidency
    no RuntimeModel
    no Engine
    no synthetic "retained" cache graph
    no recovery warmup/prefix replay

The first valid AC transition from that state constructs RuntimeResources as
private recovery work. It must not prebuild the graph on Battery just to make
the implementation resemble the post-suspend path.

For that first cold recovery only, RecoveryCandidate may temporarily own
RuntimeResources itself. That ownership is not accidental.

Candidate destruction in that case must occur in the order:

    Engine
      -> RuntimeModel
      -> ModelResidency
      -> candidate-owned RuntimeResources

because Engine and RuntimeModel borrow objects from that base graph.

On successful cold publication the same graph is transferred into Bootstrap;
it is not rebuilt again. If NativeRuntime refuses Engine adoption, transferred
resources must be rolled back into the private candidate before that candidate
is destroyed. Do not leave an Engine borrowing Cache from already-destroyed or
half-published resources. A candidate whose resolved Engine context exceeds the
immutable control-shell ceiling is rejected without opening admission; its
resources are retained for orderly reaping, and a later valid AC recovery may
succeed in the same control generation.

Native admission is the correctness boundary
--------------------------------------------

Battery closes the native admission gate before draining begins.

Work that crossed the gate before closure may finish. Work that arrives after
closure must be rejected even if Python still has a briefly stale
inference_ready=true snapshot.

Python readiness is therefore a fail-closed optimization/prefilter, not the
authority that makes inference safe. The shared NativeAdmissionGate is the
final boundary and is held through native Engine submission.

Do not replace native admission with frontend-only gating.

Do not cancel or destroy resources merely because the gate closed: a request
already admitted before closure may still own a model lane, ModelBatchTicket,
restore ticket, command, or state IO. Those borrowers must reach their proper
quiescence boundary before Engine destruction is legal. A cancelled request
holding a restore ticket emits no premature terminal event; after the ticket
drains it emits exactly one cancelled DoneEvent.

Suspension has two independent drain barriers
---------------------------------------------

Engine/request drain and retained-state IO drain are not the same condition.

Engine::idle() is not sufficient evidence that Cache/StateCache preservation
work has completed. Conversely, apparently drained high-level state does not
override NativeRuntime's final knowledge about live tickets, telemetry, masks,
commands or restore ownership.

Destructive release begins only after both:

    Engine/model work is quiescent
    retained-state transfers are quiescent

and NativeRuntime::destroyEngine() is still allowed to refuse destruction if
its lower-level ownership evidence says work remains.

Do not replace this pumpable safe-point protocol with sleeps.

Do not move destruction while holding lifecycle locks. The short revision check
commits entry into destructive release; actual Engine/model/residency destruction
happens without keeping lifecycle/admission locks across expensive destructors.

Resource execution authority moves only across proven quiescence
----------------------------------------------------------------

The retained MetalBackend/MemoryGovernor domain is not made thread-safe by
adding a lock. ResourceDomainLease defines one move-only execution authority
with Owner -> Worker -> Parked -> Owner transitions. MetalBackend checks that
authority through its narrow ResourceAuthority interface; the engine policy
does not become a dependency of the backend.

Before handoff, four independent witnesses must be satisfied: admission is
closed; native requests, commands, tickets, masks, restores and completion
records are drained; retained Cache/StateCache/KV IO is quiescent; and callbacks
or descendant resource borrowers have retired. A snapshot, Engine::idle() or
an empty queue alone cannot substitute for this proof.

One serial ResidencyWorker owns the claimed authority during expensive
physical disposal or construction. It parks authority together with the
CompletionEnvelope; only the native owner can claim and return it, reconcile
revision intent, and publish an Engine. Candidate-owned cold graphs have their
own token domain; warm candidates borrow the retained graph's domain.

Completions, worker-slot release and control notification have explicit
ordering. An Owner wake from a published completion does not prove the worker
slot is free. Stale candidate disposal is serialized on the same worker, using
the correct graph authority and Engine -> RuntimeModel -> residency -> graph
lifetime order. Never destroy such resources while holding the lifecycle lock.

Power callbacks do not own lifecycle transitions
------------------------------------------------

OS power callbacks are observations only.

They record the latest power value and wake the existing FdTransport control
notifier. RuntimeBootstrap applies policy on the native owner/safe-point thread.

Do not load/destroy models, mutate lifecycle ownership, wait for recovery, or
perform Metal work from the IOKit callback.

Notification registration must happen before the synchronous initial sample.
A callback that races ahead of that sample is newer information and must not be
overwritten by a late recordInitial().

Unknown power is not AC. Unknown fails closed and cannot authorize recovery or
native inference admission.

The public --pause-on-battery option defaults off. Launcher, Python serve
options, server and native argument handling forward it without changing the
ordinary upstream startup path. With the option absent, no Battery observer or
Battery-specific suspension is started; ordinary memory-pressure, thermal,
idle-release and cache policies continue to operate.

Recovery construction stays off the native safe-point thread
-------------------------------------------------------------

Model/package loading and model arena allocation can take a long time.
FdTransport must remain responsive to status/control and newer Battery/Shutdown
intent while that work is happening.

Recovery therefore builds a private candidate on a worker.

The worker never owns lifecycle publication, transport writes or the control
ReadyEvent. Only the native safe point may:

    inspect the current lifecycle revision
    decide whether the candidate is still current
    transfer residency into Bootstrap
    publish the Engine into NativeRuntime
    expose the effective context
    finally open inference admission

Do not let the worker publish directly.

Never join an in-flight recovery worker from a safe point. Battery and Shutdown
must remain responsive while loading is still running. Cancellation/revision
checks and the completion wake bring the result back to the owner thread.

Joining an already-completed worker is different and is intentionally allowed.

Stale recovery work must be reaped before lifecycle eligibility returns
-----------------------------------------------------------------------

A stale RecoveryCandidate can own a large model residency or even the whole
private RuntimeResources graph from a cold first-AC build. Completing the build
does not make its adoption safe after Battery, Unknown or Shutdown wins.

The worker checks cancellation immediately before publication. A candidate
cancelled before worker-side publication is destroyed on that worker without
claiming it passed through the Owner's stale-candidate queue. If a completed
candidate reaches the Owner but fails the lifecycle/revision/publication fence,
the Owner queues it for ordered reaping by the same serial worker. A later
construction cannot race that ownership-correct disposal.

The lifecycle pump must process completions and pending reaps even when the
current power intent is no longer eligible for recovery. Returning first would
retain stale weights or a whole cold graph on Battery. Destruction is outside
lifecycle bookkeeping locks and respects the candidate's token domain.

The final worker-side cancellation check is necessary but not sufficient.
Battery can race after that check and before Owner adoption. Both the
observation generation and the final revision/power fence protect publication.

Recovery publication is deliberately two-phase
-----------------------------------------------

Publishing physical residency and opening inference are separate operations.

First, only a current AC revision may transfer the private model/residency
objects, adopt the exact Engine, and publish the newly resolved effective
context. During this phase lifecycle is Recovering and native admission remains
closed.

Only after a final revision/power fence confirms that the same AC intent is
still current may inference_ready become true and the admission gate open.

Do not combine those phases into one optimistic "publish and mark ready"
operation. Battery can arrive after physical adoption but before the final
gate-opening decision.

The native gate must remain closed in that race; normal subsequent suspension
will release the just-published residency.

A recovery Engine's effective context comes from that Engine itself. Startup
reports and ReadyEvent describe historical/static configuration and are not a
valid source for recovered serving capacity.

A newer AC intent can race with destructive Battery release
-----------------------------------------------------------

The native lifecycle must distinguish three physical boundaries, not merely
the latest AC or Battery label.

If Battery has closed admission and entered Draining, but destructive disposal
has not begun, a newer AC observation may cancel the drain. The exact published
Engine, RuntimeModel and retained graph are still intact. Reopen their existing
admission and return to Ready; do not needlessly destroy and reload them. Work
admitted before Battery continues to drain normally. This is an intentional
exception to the rule that a completed physical release requires recovery.

If destructive disposal has started but has not produced a complete receipt,
keep admission closed and reconcile the worker outcome. A newer AC observation
cannot authorize reuse of an Engine whose destruction may be in progress.

If Battery release already committed physical detachment/destruction, but a
newer AC observation arrives before the stale Suspend-complete publication,
reject that stale publication. Reconcile the physical, model-less state as
closed Suspended and use the ordinary revision-fenced recovery path to rebuild
residency around the retained graph. Do not reopen admission on destroyed
objects, resurrect them synchronously, or leave the newer AC revision stranded
in Draining.

These branches reflect actual disposal progress, not optimism about a power
value. A started or incomplete release never becomes Ready merely because AC
was observed.

Shutdown is terminal
--------------------

Shutdown supersedes Draining, Suspended and Recovering.

Later power observations cannot reopen it, stale candidates cannot override it,
and completed private recovery work must not become residency merely because it
finished after shutdown won.

Bootstrap teardown first invalidates recovery intent, then waits for its worker.
Power observer teardown happens before Bootstrap teardown so OS callbacks cannot
outlive the lifecycle object they wake.

Do not reverse that ordering.

Warm recovery means retained-state reuse, not quick model reload
---------------------------------------------------------------

The retained graph is useful only if compatible requests after recovery
actually resume from it. This must remain true across more than one
Battery -> AC cycle, with the same Cache, KV, StateCache, WriteBehind and
resource-domain identities, not just pointers with fresh contents.

A compatible request must reuse the matching retained KV prefix together with
its CompositeState/GDN/draft boundary and prefill only the uncached suffix.

Rebuilding ModelResidency and RuntimeModel and doing bounded model-only
preparation is expected. Replaying the preserved user prefix, issuing a
synthetic recovery prompt, or performing full-context warmup is not.

A system that structurally preserves Cache objects but then repeats the
minute-long prefix prefill has not preserved the important warm-recovery
property.

Restore failures are transactional and destination-local
---------------------------------------------------------

A retained disk state is an immutable source. Failure to restore that source
into one destination request does not prove the source itself is bad.

Corrupt or truncated payload, cancellation, failed IO, verification failure, or
destination failure must never publish partially restored destination state.

FileRestore deliberately verifies the payload before commit and makes
finish/cancel terminal ordering linearizable. Successful state is committed
once; cancellation that wins before the terminal commit prevents publication.

Do not weaken the payload integrity check or make "read completed" equivalent to
"state is publishable".

If a destination restore fails, that request may bypass the retained state and
continue cold. The retained immutable source remains available for a later
attempt unless the source itself has been proven invalid.

Do not discard the retained source merely to simplify cold fallback.

Pending offload is not published warm state
-------------------------------------------

An asynchronous StateCache offload has a subtle intermediate state: StateCache
owns the transfer and its disk object for accounting, but the disk write has not
yet succeeded.

That object must not be obtainable as a reusable CompositeStateLease while
writing is still in flight.

Do not "fix" this by pretending the entry does not exist. The pending entry is
still required for transfer ownership, quota/accounting and completion
processing. The restriction belongs at acquisition/publication semantics, not
at internal ownership.

If the asynchronous write fails, the failed disk publication is discarded while
the matching KV boundary remains. A later lookup can therefore correctly
report:

    retained KV boundary
    no CompositeState
    lostState = true

and cold-fallback without corrupting the original valid Qwen source or the
later retry path.

Python lifecycle cache has two ordering domains
-----------------------------------------------

Lifecycle revision orders status inside one native process generation.

Process generation orders status across child replacement.

Do not use lifecycle revision alone across process restarts: a replacement child
may legitimately begin again at a lower revision.

Conversely, inside the same generation, a delayed lower-revision status
completion must never overwrite a newer Battery or AC lifecycle snapshot.

Every asynchronous status request captures the child generation that issued it.
A completion from an old generation is discarded even if it arrives after a
replacement child is already live.

Within the current generation, lower lifecycle revisions are ignored.

This is what prevents both:

    stale AC completion reopening a newer Battery state
    stale Battery completion reclosing a newer AC recovery

while still permitting a fresh child to restart its lifecycle numbering.

Python status freshness is bounded and fail-closed
--------------------------------------------------

Python intentionally does not receive an unsolicited lifecycle push.

It uses the existing status request/response path with bounded freshness.
Expired or missing lifecycle state closes Python admission and schedules one
passive refresh. A suspended generation is refreshed at the same bounded rate
so ordinary traffic can discover AC recovery without requiring the user to poll
/status manually.

Do not turn this into busy polling.

Do not call wait_ready() merely because inference_ready became false: the
control generation is still alive and another handshake is neither expected nor
correct.

A stale Python true value is tolerable only because native admission remains
the final correctness boundary. Malformed, missing or inconsistent
inference-ready context/status must fail closed.

Status must describe physical ownership, not infer it
-----------------------------------------------------

Lifecycle strings alone are not proof that memory was released.

Detached/model-less status deliberately reports the absence of ModelResidency,
RuntimeModel and model telemetry separately from the retained Cache/KV/state
accounting.

Do not fabricate live Engine/model metrics from the historical startup report
while residency is absent.

Likewise, when lifecycle claims inference-ready, status validates that the
physical Engine exists, the effective context agrees with it, and model health
is safe. Do not derive current readiness from the old warmup report.

The status path is observation, not lifecycle execution.

Compatibility and regression evidence are part of the migration
----------------------------------------------------------

The upstream test union is not proved merely by passing a binary or preserving
a test name. The historical Battery suite was reconciled assertion by assertion
against the evolved native and Python APIs: 36 flagged historical cases are
accounted for as 19 preserved, 10 source-verified changed contracts and 7
repaired-and-verified cases, with none unresolved. Surviving predicates include
pending-restore cancellation outcomes, real FD revision fencing, one ReadyEvent,
fail-closed invalid-context adoption, two populated retained-state recovery
cycles, and Python startup/no-premature-wire behavior.

Swift number and duration tests use explicit en_US/de_DE locales with literal
expected strings rather than expectations computed by the production formatter.
Optional client/fish test skips remain documented. The accepted physical
Apple Silicon session is supporting evidence, not a replacement for independent
assertion-level and concurrency proofs.

The final 704-file working-tree source manifest was byte-identical before and
after the sequential full gates. Both make check and make test exited 0 with
1,489 Python tests and eight skips; make check also ran 61 passing Swift tests.
Both prescribed Ruff gates passed. Native suites completed. The clean baseline
had 1,468 Python tests and eight skips; distinct native binaries cannot be
inferred from the final count of printed native commands. Full logs, source
manifest and per-gate comparison live under
specs/003-upstream-battery-parity/evidence/final-20261113/.

Why these constraints matter
----------------------------

The desired property is not merely "requests fail on Battery and work again on
AC".

The property is:

    Battery releases the expensive model/runtime residency
    while the native process and useful process-local warm state survive,
    and AC can rebuild only the disposable residency around that same state.

The accepted operator-run Apple Silicon session observed one native PID across
AC -> Battery -> AC, with expensive Engine/RuntimeModel/model residency released,
the model-sized mapped-file region disappearing, and the retained Cache/KV/state
graph remaining. Approximately 22.36 GB was released. The warmed request took
about 66.7 seconds initially; after recovery, 27,840 matched prompt tokens
were reused and the serving request returned in about three seconds.

Those observations establish useful warm recovery rather than mere structural
survival. They do not claim privileged powermetrics, independently captured raw
ReadyEvent counts or intermediate responses absent from the physical record;
those boundaries are supported separately by deterministic tests where possible.

When simplifying this code, preserve that behavioral property first. A change
that makes the ownership graph, lifecycle state machine, status protocol or
recovery worker look cleaner but causes a child restart, second ReadyEvent,
retained-prefix replay, premature admission, stale-status regression, pending
state publication, or loss of the retryable source is a regression even if all
objects can eventually be reconstructed.
