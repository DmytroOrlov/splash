# S2 — External reviewer authorization

Tasks authorized: T028–T035.
T036–T039 remain independently reviewer-owned.
S1 acceptance is complete.

S2 remains one coherent execution slice.

## Verified source observations

O1: CacheLookup must retain rendersReply and
stateOffloadPending. The actual Cache constructor already
contains upstream window policy; retain external
WriteBehind ownership through RetainedPersistence.

O2: KvTier preserves slotBytes(kv::PageForm) together
with Battery TierIo.

O3/O4: Preserve real KvPageTier explicit instantiation
and host-tier test instantiation; do not replace either
with a new cache or tier family.

O5: Engine deferred writer masks currently lose forced
tokens. Own both vectors, preserve arrival order, and
fence replay by live mask-wait identity and deadline.

O6: Pending state offload is not reusable. Preserve
the KV boundary, truthful lostState, retryable source,
and acquired StateSource across promotion.

O7: Preserve WriteBehind due times, order, quota,
clean-stop flush, and deferral under writer ownership.

## First edit

Resolve Cache.hpp, KvTier.hpp, Engine.hpp and
engine_disk_test.cpp using the external reviewer's
exact executable implementation procedure.

First source:
runtime/engine/Cache.hpp
SHA-256:
20b2b3bb12968a7119e3835ee99174c8493727cd754a317afcfaedbe6351c04e

## Scope

42 G0-owned paths plus five explicit S2 task paths.
See source-inputs.json for exact paths and identities.

writer_authority_test.cpp is an additional read/run
witness, not authorized for editing and not S4a closure.

## Gates

Eight existing independent host test closures and four
additional Battery host test closures are recorded in
gate-commands.json.

The additional closures use existing test stand-ins
where applicable, not newly invented substitutes.

The source-level closure was checked externally.
The isolated Linux writer-authority gate passed.
Full macOS linking and execution remain mandatory.

No Make, full engine archive, Git-dependent expansion,
stale binary, warning suppression, or filtered zero-test
execution is authorized.

## HOLD

Any failed required gate, lost assertion, invalid
ownership transition, stale mask delivery, unauthorized
source modification, unresolved finding, or missing
acceptance evidence blocks S2.

No S3 or later implementation is authorized.

Recorded: 2026-11-26T14:09:26.477664+00:00
