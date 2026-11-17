# Coverage Ledger: Battery Contract and Splash 1.7.3 Capabilities

**Feature**: `004-upstream-173-battery-parity`

**Created**: 2026-11-25

**Status**: Pre-implementation mapping. No test, review, gate or physical validation has been executed for this migration.

## 1. How to Read This Ledger

- **Battery source**: `contracts/battery-88ddfcf8.md`, the complete verbatim Battery commit message. The `B00…B22` line ranges in the source table count that artifact's title as line 1.
- **Upstream source**: the 1.7.3 capability groups `U01…U08` identified by the recorded commit subjects. The subjects identify coverage groups; they do not by themselves establish precise implementation contracts.
- **Verified incompatibilities**: `E01…E03`, the source-level examples supplied by the external reviewer. They are examples, not an exhaustive inventory.
- **Requirement IDs**: the stable IDs in `spec.md`. The coverage ledger maps requirements, not test names.
- **Positive observation**: the behavior or assertion that must be observed if the requirement is satisfied.
- **Negative observation**: the forbidden outcome, dropped payload, weakened predicate or unsafe state that the evidence must also exclude.
- **Acceptance/evidence method**: the kind of source evidence, deterministic test, assertion comparison, gate or physical observation needed later. It is not a claim that the evidence exists now.
- **Source status**:
  - `CONTRACT` — binding behavioral obligation from the Battery artifact.
  - `HISTORICAL-EVIDENCE` — prior accepted evidence, usable as a regression source only.
  - `UPSTREAM-CAPABILITY` — target 1.7.3 behavior that must be preserved.
  - `UNRESOLVED-SOURCE` — exact source/assertion evidence must be established by external investigation.
  - `DEFERRED-PRODUCT` — acceptance scope depends on a material Clarify question.
- An `UNRESOLVED-SOURCE` or `DEFERRED-PRODUCT` marking does not relax the contract. The behavioral obligation remains in force until source-grounded evidence or an explicit human decision resolves the point; neither status is a waiver.
- No row may be satisfied by "warm recovery works" or "the tests pass". Every row needs an assertion-level or source-level witness.
- No future test, review, gate or physical observation is claimed as already executed.

## 2. Summary

| Area | Kind | Requirement count | Coverage rows | Primary status |
|------|------|-------------------|---------------|----------------|
| B00–B22 | Battery behavioral contract | 134 | 93 | `CONTRACT`; some `HISTORICAL-EVIDENCE` |
| U01–U08 | Upstream 1.7.3 capability preservation | 16 | 8 | `UPSTREAM-CAPABILITY` + `UNRESOLVED-SOURCE` |
| E01–E03 | Verified semantic incompatibilities | 10 | 3 | `CONTRACT` + `UNRESOLVED-SOURCE` |
| GOV | Migration governance and gates | 16 | 12 | `CONTRACT` / process |
| NFR | Cross-cutting non-functional requirements | 8 | 8 | `CONTRACT` |
| **Total** | | **184** | **124** | |

The 184 total requirements are 176 functional requirements plus 8 non-functional requirements. The `GOV` requirements are not part of the B/U/E behavioral mapping but remain individually testable. The behavioral B/U/E subtotal is 160 requirements.

## 3. Battery Contract Coverage (B00–B22)

### B00 — Ownership hierarchy and prohibited simplifications

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B00-01`, `FR-B00-02` | Lines 3–19: central contract; retained stratum includes WriteBehind; recovery cannot rebuild identities | Process generation outlives the retained graph; retained graph outlives disposable residency; Battery removes only disposable; AC rebuilds only disposable around the same retained graph; WriteBehind intent survives | No collapse of the three strata; no retained graph destruction or rebuild; no loss of WriteBehind intent or cache/KV identity | Ownership/lifetime assertions; two-cycle retained-graph identity test; source review | `CONTRACT` |
| `FR-B00-03`, `FR-B00-04` | Lines 21–26: prohibited simplifications | Battery does not restart the child; no new generation; warm recovery reuses the retained RuntimeResources graph rather than reconstructing it | No child replacement; no wholesale RuntimeResources destruction; no warm reconstruction of the retained base | PID/generation assertions; resource-identity assertions; negative source review | `CONTRACT` |
| `FR-B00-05`, `FR-B00-06` | Lines 21–26: ModelResidency placement, Engine embedding, ReadyEvent meaning, old-prompt replay | ModelResidency stays outside the permanent retained base; Engine is owned only while published; ReadyEvent is shell readiness; recovery does not replay the user prefix | No permanent Engine embedding; no ReadyEvent-as-inference-readiness; no preserved-prefix replay | Ownership tests; status assertions; prefix-replay negative test | `CONTRACT` |

### B01 — Process generation and inference lifecycle

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B01-01`, `FR-B01-02` | Lines 30–40: one ReadyEvent per generation; repeated cycles; inference toggles | Exactly one ReadyEvent per generation across repeated AC → Battery → AC; inference readiness toggles without another event; only child failure creates a new generation | No second ReadyEvent; no second handshake; no child replacement attributable to Battery | ReadyEvent count; PID continuity; repeated-cycle test | `CONTRACT` |
| `FR-B01-03` | Lines 37–40: ReadyEvent shell semantics | A model-less generation is valid; ReadyEvent means the protocol/control shell exists | ReadyEvent does not imply Engine, RuntimeModel, ModelResidency or inference readiness | Model-less startup test; status assertions | `CONTRACT` |
| `FR-B01-04` | Lines 46–49: process-local identity and SlotFile backing | SlotFile-owned backing/workers and process-local scratch identity survive the boundary | No new-child reconstruction of process-local state | Retained identity test; SlotFile ownership source review | `CONTRACT` |
| `FR-B01-05` | Lines 51–52: no second recovery handshake | Dynamic lifecycle state is reported through status | No "recovery ready" handshake or protocol event | Protocol/status assertion; negative event test | `CONTRACT` |

### B02 — Control readiness and inference readiness

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B02-01`, `FR-B02-02` | Lines 54–60: model-less control-ready; control surfaces available | Control readiness is true while inference readiness is false; status, health, metrics, metadata and models remain observable | No requirement that inference be resident for control readiness; no control outage while model-less | Model-less control test; endpoint assertions | `CONTRACT` |
| `FR-B02-03` | Lines 62–69: do not collapse four concepts | Process alive, control_ready, inference_ready and model_resident are separately observable | No single boolean or lifecycle string conflates them | Status schema/consumer assertions | `CONTRACT` |
| `FR-B02-04`, `FR-B02-05` | Lines 71–74: passive inspection | Reads while suspended return truthful current data without side effects | No weight load, RuntimeResources creation, Engine publication, wait_ready, child replacement or implicit inference availability on read | Passive-read test; residency observation before/after reads | `CONTRACT` |

### B03 — Static ReadyEvent and dynamic context values

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B03-01`, `FR-B03-02` | Lines 79–88: static ceiling and /v1/models | ReadyEvent metadata carries the static configured ceiling before any recovered Engine; /v1/models reports that static capability | No dynamic ReadyEvent; no momentary serving limit in /v1/models | ReadyEvent assertion; /v1/models assertion; recovery with smaller Engine | `CONTRACT` |
| `FR-B03-03`, `FR-B03-06` | Lines 90–104: effective context validation and fail-closed behavior | Inference-ready status has a present, positive effective context within the ceiling and agreeing with the live Engine | No derivation from startup/warmup history; no fallback to a plausible old value; no inference-ready without a live Engine | Context-consistency assertions; malformed/inconsistent negative cases | `CONTRACT` |
| `FR-B03-04`, `FR-B03-10` | Lines 94–97: per-request capacity follows published Engine; truthful attribution | Capacity belongs to the Engine that served the request; adoption updates request telemetry only after exact Engine publication; prefix/state fields reflect actual outcome | No historical ceiling as request limit; no pre-publication update; no misattribution or fabricated missing value | Adopted-Engine capacity test; usage/telemetry assertions; source review | `CONTRACT` |
| `FR-B03-05` | Lines 99–101: prohibited dynamic/duplicate/derived uses | Static and dynamic context remain separate and one-shot | No second ReadyEvent; no static-as-current request limit; no effective context from warmup history | Negative assertions across recovery | `CONTRACT` |
| `FR-B03-07`, `FR-B03-08` | Lines 106–111: framing/schema axes; capacity refusal taxonomy | 16-byte frame header preserved; status schema capabilities preserved; capacity refusals are request-scoped nonretryable ErrorEvents | No 24-byte header or v7 framing restoration; no schema regression; no CapacityExhaustedEvent restoration | Golden frame assertions; refusal taxonomy tests; schema tests | `CONTRACT` |
| `FR-B03-09` | Lines 106–111 and E01: merged StartEvent capability union | Merged StartEvent carries upstream matched-prefix/prefix/state-source/lost-state telemetry and Battery per-request capacity | Neither capability set is dropped; native/Python codecs do not disagree | Shared golden vectors; native/Python round-trip; invalid/incompatible cases | `CONTRACT` + `UNRESOLVED-SOURCE` |

### B04 — Ownership split

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B04-01` | Lines 116–119: retained base contents | Backend, memory governor, Cache/StateCache, KV pool/tier/backing, StateStorage/SlotFiles, SSD readers/directory state and pending WriteBehind remain retained | No expensive model/weight residency in the retained base | Retained-graph inventory; source review | `CONTRACT` |
| `FR-B04-02`, `FR-B04-03` | Lines 121–131: disposable contents, borrowing, destruction order | Disposable owns loaded model/weights, streamed stores, execution bindings and ANE residency; RuntimeModel/Engine borrow it; normal order is Engine → RuntimeModel → ModelResidency | No retained weight residency; no wrong destruction order; no graph destruction while suspended | Ownership/destruction-order tests; ANE/weight release evidence | `CONTRACT` |
| `FR-B04-04` | Lines 133–136: do not re-embed or reconstruct | The split remains; warm recovery reuses the graph | No ModelResidency re-embedding; no retained-base reconstruction on warm recovery | Negative source review; identity assertions | `CONTRACT` |
| `FR-B04-05`, `FR-B04-06` | Lines 138–142: cache identity and same compatible graph | Persistent cache identity derives from combined model layout and KV/state format/scaling; Cache, target/draft layout, WriteBehind and SlotFile state stay attached to the same graph | No build-ID identity; no fresh contents/pointers with different identity | Cache identity test; retained identity across cycles | `CONTRACT` |
| `FR-B04-07` | Lines 138–142: older namespace rule | The compatible current namespace is used | No older build-specific namespace restoration | Namespace/identity assertion; source review | `CONTRACT` |
| `FR-B04-08` | Lines 144–148: Engine not permanently embedded | NativeRuntime is the long-lived shell and owns an Engine only while published | No permanent Engine embedding; no nullable/rebindable references merely for the old shape | Ownership/source review; model-less generation test | `CONTRACT` |

### B05 — Cold Battery startup versus warm suspension

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B05-01` | Lines 155–158: warm candidate | Warm candidate borrows the retained graph and owns only private disposable resources until publication | No retained graph reconstruction; no candidate ownership of the retained graph | Warm-candidate ownership test; graph identity | `CONTRACT` |
| `FR-B05-02`, `FR-B05-03` | Lines 160–173: cold shell and no prebuild | Cold Battery/Unknown starts only the model-less shell; first AC builds RuntimeResources as private recovery work under D01 | No RuntimeResources, ModelResidency, RuntimeModel, Engine, synthetic retained graph, warmup or prefix replay on Battery; no prebuild | Cold-start test; absence assertions; No-preload source review | `CONTRACT` |
| `FR-B05-04` | Lines 175–185: candidate ownership and destruction order | First cold recovery candidate may own RuntimeResources; destruction order is Engine → RuntimeModel → ModelResidency → candidate graph | No Engine borrowing a destroyed candidate graph | Destruction-order test; ownership source review | `CONTRACT` |
| `FR-B05-05`, `FR-B05-06` | Lines 187–191: transfer once and rollback | Successful cold publication transfers the same graph once; refused adoption rolls resources back before destruction | No rebuild after transfer; no half-published/destroyed-state borrow | Transfer identity test; refused-adoption rollback test | `CONTRACT` |
| `FR-B05-07` | Lines 191–194: over-ceiling rejection and retry | Over-ceiling candidate is rejected without admission; resources are reaped; later AC may succeed in the same generation | No admission on over-ceiling; no poisoning of later recovery | Context-ceiling test; later-AC retry test | `CONTRACT` |

### B06 — Native admission

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B06-01`, `FR-B06-02` | Lines 199–203: gate before drain; pre/post closure | Gate closes before draining; pre-closure work may finish; post-closure work is rejected despite stale Python true | No post-closure admission; no reliance on Python freshness for safety | Admission-race test; stale-Python prefilter test | `CONTRACT` |
| `FR-B06-03` | Lines 205–209: Python prefilter and native final boundary | Native gate is the final boundary and is held through Engine submission; Python is a fail-closed prefilter | No frontend-only gating | Native submission/gate assertion; source review | `CONTRACT` |
| `FR-B06-04` | Lines 211–214: do not cancel merely because gate closed | Admitted lanes, tickets, restores, commands and state IO are retained through quiescence | No resource cancellation/destruction merely because the gate closed | Quiescence test; borrower lifetime assertions | `CONTRACT` |
| `FR-B06-05` | Lines 214–216: cancelled restore ticket | No premature terminal event; exactly one cancelled DoneEvent after the ticket drains | No early terminal event; no duplicate DoneEvent | Deterministic restore-cancel test; event count | `CONTRACT` |

### B07 — Independent drain barriers

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B07-01`, `FR-B07-02` | Lines 221–226: independent conditions; lower-level evidence | Engine/request drain and retained-state IO drain are separately witnessed; lower-level evidence remains authoritative | No Engine::idle substitution; no high-level state overriding live ticket/telemetry/mask/command/restore evidence | Separate-barrier tests; source-level ownership review | `CONTRACT` |
| `FR-B07-03` | Lines 228–234: both barriers and refusal | Destructive release starts only after both; native destroy may still refuse if work remains | No release on one barrier; no ignoring lower-level refusal | Two-barrier gate test; refusal test | `CONTRACT` |
| `FR-B07-04` | Lines 236–240: no sleeps; no locks across destruction | Pumpable safe-point protocol; destruction outside lifecycle/admission locks | No sleep-based proof; no expensive destruction under locks | Deterministic ordering test; lock-scope review | `CONTRACT` |

### B08 — Resource execution authority

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B08-01`, `FR-B08-02` | Lines 245–249: move-only authority; narrow backend check | Explicit move-only authority with Owner → Worker → Parked → Owner; backend checks a narrow interface | No mutex-as-authority; no engine policy dependency in the backend | Authority transition test; source review | `CONTRACT` |
| `FR-B08-03`, `FR-B08-04` | Lines 251–255: four witnesses | Admission closed, native work drained, retained IO quiescent and callbacks/descendants retired are all independently satisfied | No snapshot, idle call or empty queue substitute | Four-witness deterministic test; negative cases | `CONTRACT` |
| `FR-B08-05` | Lines 257–261: one serial authority owner; owner-only publication | One serial authority owner (a worker or equivalent) handles expensive work; parks with completion envelope; only owner claims/returns/publishes | No construction-context publication; no overlapping authority | Worker/owner handoff test; publication assertions | `CONTRACT` |
| `FR-B08-06` | Lines 260–261: cold/warm token domains | Cold candidate has its own domain; warm candidate borrows retained domain | No cross-domain authority reuse | Authority-domain test | `CONTRACT` |
| `FR-B08-07` | Lines 263–265: completion ordering | Completion, worker-slot release and notification have explicit order; wake alone does not prove slot free | No slot reuse on wake alone | Deterministic ordering test | `CONTRACT` |
| `FR-B08-08` | Lines 265–267: stale disposal serialized | Stale disposal uses same worker, correct graph authority and lifetime order, outside lifecycle lock | No concurrent stale construction/disposal; no destruction under lock | Stale-disposal test; lock-scope review | `CONTRACT` |

### B09 — Power callbacks and disabled mode

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B09-01`, `FR-B09-02` | Lines 272–278: callbacks are observations only | Callback records latest power and wakes the control notifier; policy runs on owner/safe point | No model load/destroy, lifecycle mutation, recovery wait or Metal work in callback | Callback test; source review | `CONTRACT` |
| `FR-B09-03` | Lines 280–282: registration before initial sample | Registration precedes synchronous sample; racing newer callback wins | No late initial record overwriting newer information | Deterministic callback-race test | `CONTRACT` |
| `FR-B09-04` | Lines 284–285: Unknown is not AC | Unknown fails closed | No recovery or native admission on Unknown | Unknown-power test; admission assertion | `CONTRACT` |
| `FR-B09-05` | Lines 287–290: default-off public option and forwarding | `--pause-on-battery` defaults off; launcher, Python, server and native forward it; ordinary startup unchanged | No inference from status/environment/platform/readiness; no Battery observer when absent | CLI propagation test; argv assertions; disabled startup test | `CONTRACT` |
| `FR-B09-06` | Lines 290–291: unrelated policies continue | Memory-pressure, thermal, idle-release and cache policies operate when Battery is disabled | No Battery-triggered or substituted policy behavior | Disabled-mode policy tests; negative status transitions | `CONTRACT` |

### B10 — Recovery construction off the safe point

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B10-01` | Lines 296–300: off-safe-point construction and responsiveness | Recovery builds a private candidate off the native safe point; FdTransport answers status/control and newer intent while loading | No blocking safe point for long model/arena work | Responsive-control test; construction completion test | `CONTRACT` |
| `FR-B10-02`, `FR-B10-03` | Lines 302–312: worker never publishes | Only the native safe point inspects revision, decides currency, transfers residency, publishes Engine, exposes context and opens admission | No worker lifecycle publication, transport write or ReadyEvent | Publication-authority test; source review | `CONTRACT` |
| `FR-B10-04`, `FR-B10-05` | Lines 314–318: no in-flight join; completed join allowed | In-flight worker is never joined from a safe point; completed worker join is permitted | No safe-point join of an in-flight worker | Deterministic responsiveness test; join-state assertions | `CONTRACT` |

### B11 — Stale recovery work

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B11-01` | Lines 323–325: completed candidate is not automatically safe | Newer Battery/Unknown/Shutdown can still win after construction | No adoption merely because the candidate completed | Stale-completion test | `CONTRACT` |
| `FR-B11-02`, `FR-B11-03` | Lines 327–329: worker cancellation check and worker-side destruction | Worker checks cancellation immediately before publication; pre-publication cancellation destroys on that worker | No owner stale queue for a pre-publication cancellation | Worker cancellation test; destruction-thread assertion | `CONTRACT` |
| `FR-B11-04` | Lines 329–332: owner queue and serial reaping | Failed-fence candidate is queued for ordered reaping by the same serial worker; later construction cannot race it | No orphaned stale candidate; no concurrent disposal | Stale-queue test; serialization assertion | `CONTRACT` |
| `FR-B11-05`, `FR-B11-06` | Lines 334–337: reap even when ineligible; destruction outside locks | Lifecycle pump processes completions and reaps on ineligible power; destruction respects token domain and avoids locks | No stale weights/cold graph retained on Battery; no destruction under lifecycle lock | Ineligible-power reap test; lock-scope review | `CONTRACT` |
| `FR-B11-07` | Lines 339–341: both fences | Observation generation and final revision/power fence both protect publication | No reliance on the worker check alone | Revision/power fence test; race injection | `CONTRACT` |

### B12 — Two-phase recovery publication

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B12-01`, `FR-B12-04` | Lines 346–358: separate phases; no optimistic combine | Physical publication and admission opening are distinct operations | No single "publish and mark ready" operation | Two-phase publication test; admission observation | `CONTRACT` |
| `FR-B12-02` | Lines 348–351: phase one | Current AC revision transfers private residency, adopts exact Engine and publishes effective context; state Recovering; admission closed | No admission before phase two | Phase-one assertions; admission check | `CONTRACT` |
| `FR-B12-03`, `FR-B12-05` | Lines 353–361: final fence and Battery race | Final revision/power fence opens admission; Battery between phases keeps it closed; normal suspension can release the published residency | No gate open on stale AC; no un-releasable published residency | Battery-between-phases test | `CONTRACT` |
| `FR-B12-06` | Lines 363–365: effective context source | Effective context comes from the recovered Engine | No startup-report or ReadyEvent derivation | Context-source assertion | `CONTRACT` |

### B13 — Newer AC racing destructive release

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B13-01`, `FR-B13-06` | Lines 370–395: three physical boundaries; actual progress | Branches reflect drain, started disposal and committed release; incomplete release never becomes Ready | No optimism from the latest power label; no Ready on incomplete release | Three-branch deterministic tests | `CONTRACT` |
| `FR-B13-02` | Lines 373–378: pre-disposal AC | Drain is cancelled; existing admission reopens; exact Engine/RuntimeModel/graph intact; no destroy/reload; pre-Battery work drains | No needless destroy/reload; no blocking admitted work | Pre-disposal AC test | `CONTRACT` |
| `FR-B13-03` | Lines 380–382: disposal started | Admission stays closed; worker outcome reconciled; Engine under destruction is not reused | No reuse of an Engine under destruction | Mid-disposal AC test | `CONTRACT` |
| `FR-B13-04` | Lines 384–390: release committed and stale publication | Stale Suspend publication rejected; model-less Suspended; ordinary revision-fenced recovery rebuilds | No admission on destroyed objects; no synchronous resurrection; no stranded Draining | Post-detachment AC test | `CONTRACT` |
| `FR-B13-05` | Lines 388–390: prohibited outcomes | Newer AC eventually recovers through the ordinary path | No stale publication, no resurrection, no admission on destroyed objects | Negative assertions across the three branches | `CONTRACT` |

### B14 — Terminal Shutdown

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B14-01`, `FR-B14-02` | Lines 399–403: terminal Shutdown | Shutdown supersedes all phases; later power cannot reopen; stale candidates cannot override; completed work cannot become residency | No power reopen; no stale adoption; no post-Shutdown publication | Shutdown-in-each-phase test; terminal-state assertion | `CONTRACT` |
| `FR-B14-03`, `FR-B14-04` | Lines 405–409: teardown order | Recovery intent invalidated before worker wait; observer teardown before Bootstrap teardown | No reversed teardown; no callback outliving lifecycle | Teardown-order test; source review | `CONTRACT` |

### B15 — Retained-state reuse

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B15-01`, `FR-B15-06` | Lines 414–428: actual reuse, not structural survival; approved retention scope (Clarify 2026-11-25 Q1) | Compatible requests after recovery actually resume from the retained graph; every retained-state mechanism (shared-head, reply, progress-checkpoint, composite and GDN state, window-tail) that survives its ordinary upstream lifetime policies remains reusable after Battery recovery; structural preservation alone is not accepted | No structural-only retention; no repeated minute-long prefix prefill; no Battery-specific invalidation, retirement or eviction policy; no categorical exclusion of any retained-state mechanism from warm-recovery parity; no cold fallback substituting for proven compatible reuse | Two-instance shared-retained-Cache proof; token accounting; deterministic positive and negative evidence for every materially distinct retained-state mechanism; source review of lifetime, compatibility and reclaim semantics | `CONTRACT` |
| `FR-B15-02` | Lines 414–417: repeated cycles and identities | More than one cycle preserves Cache, KV, StateCache, WriteBehind and resource-domain identities | No fresh contents/pointers with lost identity | Two-cycle identity test; source manifest | `CONTRACT` |
| `FR-B15-03` | Lines 419–420: matching prefix, boundary and cached-state representation | Matching KV prefix, CompositeState/GDN/draft boundary and applicable cached-state representation reused; only uncached suffix prefilled; compatible retained boundaries are required | No full-prefix prefill; no mismatched boundary reuse; no reuse on an incompatible boundary or a conflated exact-running versus compressed cached-state representation | Restored-vs-executed token count; boundary and representation assertion; compatible/incompatible state cases | `CONTRACT` |
| `FR-B15-04`, `FR-B15-05` | Lines 422–424; operator D01/D02 scoped change | Private cold-first bounded upstream startup with exclusive Full scratch in both passes; warm resolved placement/base calibration and ANE decisions retained, eligible adaptive relearning | No user-prefix replay, full-context warmup, external/surviving temporary requests, user-backing writes, warm calibration scratch or stale record replacement | T067/T068/T070: cold-first persisted-state and cancellation/retirement tests; warm placement drift, zero-free pages, base-table and mode witnesses; native suffix-only proof; D06 only transfers the two installed-model executions to T092 | `CONTRACT` |

### B16 — Transactional restore

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B16-01` | Lines 433–434: immutable source | Source remains immutable and valid when one destination fails | No source invalidation from a single destination failure | Restore-failure test; source retryability assertion | `CONTRACT` |
| `FR-B16-02`, `FR-B16-03`, `FR-B16-04` | Lines 436–443: no partial publication; verify/commit; no weakened integrity | Payload verified before commit; finish/cancel terminal ordering linearizable; state committed once; cancellation before commit prevents publication | No partial destination publication; no weakened integrity check; no read-completed-as-publishable | Corrupt/truncated/cancel/failed-IO tests; commit-count assertion | `CONTRACT` |
| `FR-B16-05`, `FR-B16-06` | Lines 445–449: cold fallback and source retention | Destination failure may go cold; source remains available for later; no source discard | No loss of retryable source; no source discard merely for cold fallback | Cold-fallback test; later-retry test | `CONTRACT` |

### B17 — Pending offload and WriteBehind

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B17-01`, `FR-B17-04` | Lines 455–462, 452–477: pending state not reusable/published | Pending offload is not obtainable as a reusable CompositeStateLease and is not published while writing | No pending object handed out as warm state | Pending-offload lookup test; publication assertion | `CONTRACT` |
| `FR-B17-02` | Lines 462–467: internal ownership retained | Pending entry remains owned for transfer, quota/accounting and completion | No pretending the entry does not exist | Ownership/accounting assertion; source review | `CONTRACT` |
| `FR-B17-03` | Lines 469–477: failed write semantics | Failed write discards failed publication; KV boundary remains; lookup reports `lostState = true`; cold fallback succeeds; original source/retry intact | No corruption of original source or retry path; no false warm state | Failed-write test; lookup/status assertion | `CONTRACT` |
| `FR-B17-05` | Target upstream durable-state behavior; historical `003` requirements as regression evidence; approved retention scope (Clarify 2026-11-25 Q1) | Due times, publication order, budget behavior, counters, clean-stop flush, ordinary retirement and ordinary reclaim remain compatible with target upstream; due work runs under owner authority and is deferred under worker authority without loss, retiming or reordering until authority returns; otherwise valid retained persistence intent is not discarded or invalidated by Battery suspension | No drop, re-time or re-order; no execution under worker authority; no lost clean-stop flush; no second scheduling contract; no Battery-specific persistence, retirement or reclaim policy discarding valid intent | WriteBehind scheduling regression; clean-stop flush test; owner/worker authority test; retirement/reclaim source review | `CONTRACT` + `HISTORICAL-EVIDENCE` + `UPSTREAM-CAPABILITY` |

### B18 — Python lifecycle cache ordering

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B18-01`, `FR-B18-02` | Lines 480–486: two ordering domains | Lifecycle revision orders status within a generation; process generation orders across replacement; fresh child may restart lower | No revision-only ordering across restarts | D03 single validated backend snapshot and Frontend consumer test; generation/revision matrix | `CONTRACT` |
| `FR-B18-03`, `FR-B18-04`, `FR-B18-05` | Lines 488–503: stale completion prevention | Old-generation completions discarded; lower-revision completions ignored within generation; stale AC/Battery overwrite prevented | No stale AC reopening newer Battery; no stale Battery reclosing newer AC; no rejection of fresh child numbering | Out-of-order status test; generation-change test | `CONTRACT` |

### B19 — Python status freshness

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B19-01` | Lines 506–508: bounded freshness, no push | Existing status request/response with bounded freshness | No unsolicited lifecycle push | Status freshness test; protocol observation | `CONTRACT` |
| `FR-B19-02` | Lines 508–511: expired/missing closes admission | Expired or missing lifecycle closes Python admission and schedules exactly one passive refresh | No admission on stale/missing state; no refresh storm | D03 one backend snapshot consumed by Frontend; freshness-expiry test; refresh-count assertion | `CONTRACT` |
| `FR-B19-03` | Lines 511–515: suspended refresh | Suspended generation refreshed at bounded rate; ordinary traffic discovers AC without manual polling | No busy polling; no manual `/status` requirement | Passive-refresh test; request-count bound | `CONTRACT` |
| `FR-B19-04` | Lines 517–521: no wait_ready on inference false | Control generation remains alive; no second handshake | No `wait_ready()` merely because inference readiness dropped | Python lifecycle test; handshake count | `CONTRACT` |
| `FR-B19-05` | Lines 521–524: fail-closed and native authority | Native admission remains final; malformed/missing/inconsistent status fails closed | No stale Python true as authority | Malformed-status test; native refusal test | `CONTRACT` |

### B20 — Status describes physical ownership

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B20-01`, `FR-B20-02` | Lines 527–533: physical ownership; absence separate from retained accounting | Model-less status reports absence of ModelResidency/RuntimeModel/model telemetry separately from retained Cache/KV/state | No lifecycle-string-as-proof; no collapsed reporting | Detached-status test; schema/consumer assertions | `CONTRACT` |
| `FR-B20-03` | Lines 535–537: no fabricated live metrics | Missing model telemetry is reported as absent | No historical startup metrics presented as live | Model-less metrics test | `CONTRACT` |
| `FR-B20-04` | Lines 539–541: ready validation | Inference-ready validates physical Engine, effective context agreement and safe model health | No ready without validation | Status validation matrix | `CONTRACT` |
| `FR-B20-05` | Lines 539–541: observation only | Status remains passive and does not derive readiness from warmup history | No lifecycle execution on status; no warmup-report-derived readiness | Passive-read test; source review | `CONTRACT` |

### B21 — Compatibility and regression evidence

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B21-01`, `FR-B21-02`, `FR-B21-03` | Lines 546–553: assertion-level reconciliation; surviving predicates; changed contracts | Both unions reconciled assertion by assertion; surviving predicates include pending-restore cancellation, FD revision fencing, one ReadyEvent, fail-closed invalid context, two populated cycles and Python startup/no-premature-wire; changed contracts have rationale and replacement assertions | No name/count-only proof; no weakened/deleted/newly skipped assertion; no unresolved case at Convergence | Assertion comparison; test-union table; reviewer sign-off | `HISTORICAL-EVIDENCE` + `CONTRACT` |
| `FR-B21-04` | Lines 555–557: locales and skips | Explicit `en_US`/`de_DE` locales and literal expected strings; optional skips documented | No production-formatter-derived expectations; no undocumented skip | Swift tests; skip inventory | `HISTORICAL-EVIDENCE` |
| `FR-B21-05` | Lines 557–559: physical evidence distinction | Physical session establishes required physical outcomes under FR-GOV-10 | No substitution for assertion-level/concurrency proofs | Evidence separation review | `HISTORICAL-EVIDENCE` |
| `FR-B21-06` | Lines 561–568: source manifest and full gates | Source manifest stable across sequential gates; actual exit codes and skip reasons recorded; no native-binary inference from command counts | No pipeline masking; no inferred native binaries; no historical counts as thresholds | Gate logs; source manifest; exit-code audit | `HISTORICAL-EVIDENCE` + `CONTRACT` |

### B22 — The desired property

| Requirement IDs | Contract source | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-B22-01` | Lines 572–580: desired property | Battery releases expensive residency; process and useful process-local warm state survive; AC rebuilds only disposable around the same state | No cosmetic simplification that breaks the property | End-to-end lifecycle + physical evidence | `CONTRACT` |
| `FR-B22-02` | Lines 582–593: physical observations | One native PID across AC → Battery → AC; residency released; model-sized mapped region gone; retained graph present; actual reused tokens observed | No privileged or unavailable measurement claimed; no substitution of deterministic proof for physical fact | Operator-run Apple Silicon validation | `CONTRACT` + `HISTORICAL-EVIDENCE` |
| `FR-B22-03`, `FR-B22-04` | Lines 595–599: regression definition and priority | Behavioral property takes precedence over cleaner-looking structures | No child restart, second ReadyEvent, prefix replay, premature admission, stale-status regression, pending-state publication or retryable-source loss | Regression matrix; source review | `CONTRACT` |

## 4. Upstream Capability Preservation (U01–U08)

| ID | Capability group | Requirement IDs | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|---|
| `U01` | 1.6.2: quoted control tokens remain text; memory-wall decode progress; SSD cache quota/accounting | `FR-U01-01`, `FR-U01-02` | Upstream 1.6.2 behaviours and assertions pass on the merged tree | No control-token injection; no stalled decode; no quota/accounting regression | Upstream suites; targeted tokenizer/decode/cache tests | `UPSTREAM-CAPABILITY` + `UNRESOLVED-SOURCE` |
| `U02` | 1.7.0: draft trees with prompt lookup; cost-selected steps; int8 cached GDN states | `FR-U02-01`, `FR-U02-02` | Tree verification, lookup proposals, cost selection and int8-state behaviour are preserved; a compatible int8 cached-state representation surviving ordinary lifetime policies is reusable after Battery recovery | No lost draft rows, lookup proposals or forced tokens; no state-format regression; no conflation of the exact running-state representation with a compressed cached-state representation; an incompatible or insufficiently backed representation is refused, not reused | Upstream decode tests; merged mask tests; positive and negative cached-state compatibility/reuse cases; state round-trip | `UPSTREAM-CAPABILITY` + `UNRESOLVED-SOURCE` |
| `U03` | 1.7.1: pipelined ANE prefill; concurrency 1–8; shared-head state; faster starts; int8 MoE prefill; Flint/Qwen3.8-Flash-Next MLX | `FR-U03-01`, `FR-U03-02` | Mechanisms remain present and operational; concurrency and ANE paths are not serialized or bypassed; ordinary shared-prompt-head state retains its upstream reuse and persistence semantics across suspension | No lost ANE pipeline, lane count, shared-head state or int8 prefill path; no Battery-specific discard, reclassification or bypass of otherwise reusable shared-head state | Upstream tests; configuration matrix; shared-head reuse/persistence assertions; source review | `UPSTREAM-CAPABILITY` + `UNRESOLVED-SOURCE` |
| `U04` | 1.7.2: Inkling-2-Mini with draft; faster decode/prefill; head checkpoints and long-reply state; Q8_0 int8 prefill | `FR-U04-01`, `FR-U04-02` | Model loads/serves; draft and state retention work; precision boundaries match upstream; progress checkpoints keep ordinary disposable retirement and reclaim; reply states keep their opportunistic classification, promotion-to-kept eligibility and reuse semantics | No lost checkpoint/reply state; no unapproved precision regression; no Battery-driven prohibition or broadening of reply-state promotion; no indefinite retention demanded of disposable checkpoints | Upstream model tests; checkpoint retirement/reclaim tests; reply classification/promotion and reuse tests | `UPSTREAM-CAPABILITY` + `UNRESOLVED-SOURCE` |
| `U05` | 1.7.3: Inkling-2-Mini images; MLX conversions; 24 GB support | `FR-U05-01`, `FR-U05-02` | Text, vision, MLX and 24 GB configurations match upstream | No forced text-only; no lost vision tower; no image decode regression | Upstream image/vision tests; MLX matrix | `UPSTREAM-CAPABILITY` + `UNRESOLVED-SOURCE` |
| `U06` | M5 one-lane start and 16-row draft-pair gate scratch | `FR-U06-01`, `FR-U06-02` | One-lane starts and scratch sizing work on the narrow M5 configuration | No start failure or scratch overflow | Upstream start tests; M5 configuration | `UPSTREAM-CAPABILITY` + `UNRESOLVED-SOURCE` |
| `U07` | Long conversations incl window-tail reclamation pinned by states | `FR-U07-01`, `FR-U07-02` | Long conversations reach the context limit; tails are reclaimed; lanes resume correctly; retained window-tail pin counts remain correct; ordinary upstream-authorized eviction releases the appropriate pins and permits eligible page reclamation | No premature `capacity_exhausted`; no permanently pinned tails; no state reuse authorized by an insufficient or incompatible KV tail; no unbounded pin retention | Upstream long-context tests; deterministic memory-pressure test; pin-count and reclamation assertions; insufficient-tail refusal cases | `UPSTREAM-CAPABILITY` + `UNRESOLVED-SOURCE` |
| `U08` | Wire/telemetry compatibility and complete draft-tree mask data | `FR-U08-01`, `FR-U08-02` | Both telemetry sets and full mask data, including forced tokens, work together | No field loss; no dropped forced tokens; no one-sided validation | Golden vectors; native/Python peers; negative mask tests | `UPSTREAM-CAPABILITY` + `CONTRACT` + `UNRESOLVED-SOURCE` |

## 5. Verified Semantic Incompatibilities (E01–E03)

| ID | Conflict | Requirement IDs | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|---|
| `E01` | Wire compatibility: upstream StartEvent prefix/state telemetry versus Battery per-request capacity | `FR-E01-01`, `FR-E01-02`, `FR-E01-03`, `FR-E01-04` | Merged StartEvent carries both capability sets; native/Python codecs, peers and fixtures agree; 16-byte framing and schema capabilities preserved; capacity correct; invalid data rejected; incompatible versions handled | No field loss; no schema regression; no historical numbering restoration; no capacity fabrication | Shared golden vectors; native/Python round-trip; invalid/incompatible cases | `CONTRACT` + `UNRESOLVED-SOURCE` |
| `E02` | Forced-token delivery through native admission and Engine | `FR-E02-01`, `FR-E02-02`, `FR-E02-03` | Mask words and forced tokens are forwarded through the complete native admission, Engine lifetime, cancellation and ownership path | No dropped forced tokens; no one-call-site-only fix; no ownership regression | Source-level path review; non-empty forced-token test; cancellation test | `CONTRACT` + `UNRESOLVED-SOURCE` |
| `E03` | Deferred writer masks retain only words and replay without forced tokens | `FR-E03-01`, `FR-E03-02`, `FR-E03-03` | Deferred payload retains words and forced tokens; replay passes both; lifetime/cancellation preserved; negative assertion detects dropped forced tokens | No partial deferred payload; no replay to a gone request; no closure from automatic-merge success alone | Source-level deferral/replay review; deferred forced-token negative test | `CONTRACT` + `UNRESOLVED-SOURCE` |

## 6. Migration Governance and Gates (GOV)

| Requirement IDs | Gate / obligation | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|---|
| `FR-GOV-01`, `FR-GOV-02` | Complete inventory and conflict disposition | All 154 changed paths and relevant dependencies accounted for; 34 unmerged paths and 102 records dispositioned; auto-merged files semantically checked | No unclassified path; no "merged cleanly therefore compatible"; no 104-overlap-as-conflict-count claim | Source-grounded inventory; per-path evidence; reviewer sign-off | process `CONTRACT` |
| `FR-GOV-03`, `FR-GOV-04` | Bidirectional traceability and assertion-level union | Every Battery/upstream guarantee maps to assertions and evidence; negative predicates preserved; changed contracts rationalized | No blanket coverage; no name/count-only proof; no unresolved convergence case | Coverage audit; assertion comparison; reviewer sign-off | process `CONTRACT` |
| `FR-GOV-05` | Clarify versus source inspection | Material product/compatibility questions go to the human; technical questions go to external source review | No invented product answers; no delegation of unresolved decisions to an implementation agent | Clarify record; source-inspection log | process `CONTRACT` |
| `FR-GOV-06` | Slice sizing and coherence | Slices are dependency-coherent and suitable for one run by the named agent capability; no oversized batch or fragmented micro-slice | Final boundaries not fixed in Specify; no architectural decision delegated | Plan/Tasks review | process `CONTRACT` |
| `FR-GOV-07` | Analyze gate | Analyze passes before implementation | No implementation while Analyze is incomplete or failing | Analyze report | process `CONTRACT` |
| `FR-GOV-08` | Per-slice reviews, all applicable gates and HOLD closure | Each slice has source evidence, first edit, assertions, targeted tests, independent external source-level review and separate slice-review; findings are corrected, then a slice-close HOLD limited to changed areas and open findings is satisfied; every applicable Spec Kit gate, including optional gates, is satisfied or has explicit human approval for being skipped/unavailable; the actual invocation mechanism is established during planning | No slice proceeds with an open finding or missing review; no slice is treated as closed before its slice-close HOLD; no optional gate silently omitted; no invented command name or claim that slice-close-hold tooling is installed; an unavailable required review capability blocks implementation authorization | Review records; slice-close HOLD record; gate inventory; human approval record for any skip or unavailability | process `CONTRACT` |
| `FR-GOV-09` | Convergence and full repository gates | Complete test union and all applicable gates pass with actual exit codes, skip reasons and source stability; no masked exit | No pipeline masking; no partial gate reported as full | Gate logs; source manifest; exit-code audit; D04 verified alias equivalence; D05 resolved architecture count and separate allowance decision; D06 both actual T092 witnesses before Convergence/G5 | process `CONTRACT` |
| `FR-GOV-10` | Physical Apple Silicon validation with the approved representative matrix (Clarify 2026-11-25 Q2) | Representative matrix organized by materially distinct state-retention and recovery mechanisms covers actual GDN/composite-state warm recovery, windowed-KV/state-tail behavior, objective release of expensive model residency, same-process-generation continuity, actual retained-prefix/state reuse with suffix-only prefill and repeated Battery/AC cycles; a configuration covers multiple mechanisms only with source evidence and recorded observations; direct facts distinguished from deterministic proofs | No Cartesian-product requirement; no materially distinct mechanism left without coverage or an approved exclusion; no unproven multi-mechanism coverage credit; no waiver of upstream/Battery test assertions; no privileged or unavailable claim; no substitution of deterministic proof for physical fact; no numerical performance SLA | Operator session archive; mechanism-coverage matrix mapped to source evidence and observations; deterministic evidence kept separate | process `CONTRACT` |
| `FR-GOV-11` | Human approval for exceptions | Every skipped gate, exception or reduced requirement has explicit approval with scope and rationale | No skipped gate reported as pass; no historical count as threshold | Approval record | process `CONTRACT` |
| `FR-GOV-12`, `FR-GOV-14` | Git and authoring boundary | During artifact authoring, writes stay in the feature directory; no production/test/build/historical-spec edits; no Git operations; no downstream commands | No branch/index/rebase changes; no indirect Git via scripts; no Clarify/Plan/Tasks/Analyze/Implement/slice-review/Convergence | File audit; operator confirmation | process `CONTRACT` |
| `FR-GOV-13` | HOLD and finding closure | Phase-specific pre-implementation, slice and final acceptance HOLD close only after their applicable gates | No circular dependency on post-implementation evidence; no closure by assertion, passing binary or historical evidence alone | HOLD register; evidence audit | process `CONTRACT` |
| `FR-GOV-15`, `FR-GOV-16` | Deferred technical decisions | Protocol version/layout and architecture/slice boundaries are deferred to source-grounded planning | No Specify-stage selection of version, layout, architecture or final slices | Plan review; decision log | process `CONTRACT` |

## 7. Cross-Cutting Non-Functional Requirements

| Requirement ID | Required positive observation | Required negative observation | Acceptance/evidence method | Source status |
|---|---|---|---|---|
| `NFR-001` | Correctness takes precedence; unproven warm paths use a correct colder/slower path | No silent change to output semantics, sampling, batching, attribution, cancellation or retry | Correctness review; negative-path tests | `CONTRACT` |
| `NFR-002` | Race-sensitive behavior has deterministic synchronization or explicit state/ownership observation | No arbitrary sleep used as proof of ordering, closure, teardown, retry or handoff | Race-test review; timing-delay inventory | `CONTRACT` |
| `NFR-003` | Evidence records actual exit codes, skip reasons, source manifests and commands | No masked exit code; no historical count presented as current validation | Gate log audit; manifest comparison | `CONTRACT` |
| `NFR-004` | Admission, context, capacity, protocol, restore, offload and lifecycle checks fail closed | No fallback to a plausible stale value; no partial publication | Negative/boundary test matrix | `CONTRACT` |
| `NFR-005` | Stable IDs and bidirectional traceability | No untraceable claim or blanket category reference | Coverage audit | `CONTRACT` |
| `NFR-006` | Upstream correctness and performance mechanisms preserved; no new numerical SLA invented | No historical timing used as a new target or pass threshold | Upstream mechanism review; performance-evidence review | `CONTRACT` |
| `NFR-007` | All artifacts in English; writes limited to the feature directory | No writes outside the permitted directory; no non-English artifact | File audit | `CONTRACT` |
| `NFR-008` | Historical evidence is used as regression obligation only | No historical pass presented as this migration's validation | Evidence-separation review | `CONTRACT` |

## 8. Coverage Totals and Open Status

| Metric | Value |
|--------|-------|
| Battery categories | 23 (`B00`–`B22`) |
| Battery requirements | 134 |
| Battery coverage rows | 93 |
| Upstream capability groups | 8 (`U01`–`U08`) |
| Upstream requirements | 16 |
| Upstream coverage rows | 8 |
| Verified incompatibility groups | 3 (`E01`–`E03`) |
| Incompatibility requirements | 10 |
| Incompatibility coverage rows | 3 |
| Governance requirements | 16 |
| Governance coverage rows | 12 |
| Non-functional requirements | 8 |
| Non-functional coverage rows | 8 |
| **Total requirements** | **184** |
| **Total coverage rows** | **124** |

### Requirement and Row Counts by Category

| Category | Requirements | Coverage rows |
|----------|--------------|---------------|
| B00 | 6 | 3 |
| B01 | 5 | 4 |
| B02 | 5 | 3 |
| B03 | 10 | 6 |
| B04 | 8 | 6 |
| B05 | 7 | 5 |
| B06 | 5 | 4 |
| B07 | 4 | 3 |
| B08 | 8 | 6 |
| B09 | 6 | 5 |
| B10 | 5 | 3 |
| B11 | 7 | 5 |
| B12 | 6 | 4 |
| B13 | 6 | 5 |
| B14 | 4 | 2 |
| B15 | 6 | 4 |
| B16 | 6 | 3 |
| B17 | 5 | 4 |
| B18 | 5 | 2 |
| B19 | 5 | 5 |
| B20 | 5 | 4 |
| B21 | 6 | 4 |
| B22 | 4 | 3 |
| U01 | 2 | 1 |
| U02 | 2 | 1 |
| U03 | 2 | 1 |
| U04 | 2 | 1 |
| U05 | 2 | 1 |
| U06 | 2 | 1 |
| U07 | 2 | 1 |
| U08 | 2 | 1 |
| E01 | 4 | 1 |
| E02 | 3 | 1 |
| E03 | 3 | 1 |
| GOV | 16 | 12 |
| NFR | 8 | 8 |
| **Total** | **184** | **124** |

### Unresolved Source/Evidence Points

The following are explicitly unresolved at Specify. They are technical investigation items for the external reviewer and later source-grounded inventory; they are not product decisions and must not be invented by an implementation agent.

- Exact merged protocol version and field layout for E01, including how the StartEvent union carries both telemetry sets while keeping the 16-byte frame header.
- Exact native admission path and all mask/forced-token lifetime points for E02 and E03.
- Complete inventory of automatically merged semantic incompatibilities beyond the verified examples.
- Exact mapping from each `U01`–`U08` commit subject to its upstream source/API and assertion set.
- Exact retained-versus-disposable graph membership in the 1.7.3 ownership shape.
- Exact current repository gate commands, suite counts, skip reasons and source-manifest method.
- Exact assertion-level dispositions and replacement assertions for the historical Battery and upstream test unions.
- Exact dependency-coherent slice boundaries and first executable edits.

### Material Product/Compatibility Decisions Resolved by Clarify

- **Q1 — Retention scope** (resolved 2026-11-25): Preserve every retained-state mechanism's upstream lifetime, compatibility, retirement, eviction, reclaim and reuse semantics. Battery introduces no additional invalidation policy. Compatible retained state must be reused; cold fallback is allowed only for genuinely unavailable, invalid, incompatible, unsafe or normally evicted state. Every materially distinct mechanism requires deterministic positive and negative evidence.
- **Q2 — Physical validation coverage** (resolved 2026-11-25): Use a representative Apple Silicon matrix covering materially distinct retention and recovery mechanisms, including GDN/composite-state reuse and windowed-KV/state-tail behavior. All remaining supported families, formats and execution paths retain their deterministic obligations; the exact matrix belongs to later source-grounded planning.

These decisions resolve the former `DEFERRED-PRODUCT` dispositions. Rows that still require source investigation remain marked `UNRESOLVED-SOURCE`.
