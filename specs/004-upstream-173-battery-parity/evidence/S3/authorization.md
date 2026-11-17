# S3 — External reviewer authorization

Dependencies: S1 and S2 ACCEPTED.
Authorized implementation: T041–T046.
T047–T050 remain reviewer-owned.

## Verified source evidence

O1: NativeRuntime owns a nullable unique_ptr<Engine>.
O2/O3: NativeRuntime.cpp has a mask forwarding conflict:
upstream forwards forcedTokens through a value member;
Battery uses pointer ownership but loses forcedTokens.
Resolve to core_->provideMask(requestId, maskWords, forcedTokens).

O4: NativeRuntime.hpp refreshCommandLimits uses obsolete
value-member syntax. Require an actual published Engine and
throw on absence. A private candidate refreshes its own Engine
directly, never the shell's nullable published pointer.

O5: started(requestId, const StartFound&, lane) must serialize
matchedPromptTokens, prefixTokens, stateSource and lostState,
together with the actual positive published Engine capacity.

O6/O7: Bootstrap.mm model-less readyEventFor call lacks the
fourth argument. NativeArguments validates lanes against
ExecutionLimits::maximumBatchWidth. runtime/main.mm transfers
arguments.lanes into config.resources.lanes.
Only this call-site correction is authorized in Bootstrap.mm.

O8: preserve process shell, FD transport, control plane and
one ReadyEvent independently of Engine lifetime.

## Shared declaration prerequisite

RuntimeResources.hpp has three actual conflict blocks.
Retain the Battery residency-bearing constructor and optional
modelContext overloads, and the target late ANE declarations.
Use the target one/two-step split-share API through residency_.

The header currently includes the still-conflicted QwenState.hpp.
Replace that include with model/StateLayout.hpp; the existing
ModelFactory.hpp forward-declares QwenStateStorage.
The resources destructor is out of line. No Qwen implementation
or QwenState.hpp correction belongs to S3.

S4b must include QwenState.hpp directly in complete-type consumers
and finish the residency implementation, not restore transitive
coupling merely for Status.

## First edit

The exact hash-checked first edit is supplied in the implementation
prompt. It reconciles NativeRuntime.cpp, NativeRuntime.hpp,
RuntimeResources.hpp and the restricted model-less Ready call.

## Execution

All seven contract binaries plus persistent-cache, whose migrated
test owner is explicitly S3, are mandatory.

Exact source groups and flags are derived from dev/native.mk.
native-lifecycle-focused includes engine_writer_test.cpp through
native_lifecycle_ledger_test.cpp; do not compile it twice.
native-fd-transport links actual PowerSource.mm and FdTransport.cpp.

Host syntax prototypes passed for the reconciled declaration and
native source paths with a Linux clock adaptation.
Actual macOS compilation/linking and execution remain mandatory.

## HOLD criteria

Any unauthorized delta, missing historical assertion, invalid
admission/publication, dropped mask payload, fabricated capacity,
false readiness, duplicate Ready/Done event, failed required gate
or unresolved finding blocks acceptance.

No S4a/S4b implementation. No stubs, stale objects, filtered
zero-test runs, warning suppression, Git or Make.

Both independent reviews remain required.
Finding-scoped close-hold applies only to actual findings.

Recorded: 2026-11-26T16:30:47.695435+00:00
