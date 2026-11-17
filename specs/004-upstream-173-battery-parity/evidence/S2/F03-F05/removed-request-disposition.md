# Deferred replay: removed-request disposition

Engine.cpp::tick processes deferred terminal outcomes and deferred
mask replay before holds/age and every sweepTerminal call.

The only request-table erase sites are submit's replacement of an
already-finalized ID and sweepTerminal. submit inserts the replacement
within the same owner operation; sweepTerminal is after deferred replay.

During an active writer interval tick returns before sweeping.
cancel defers the end; ordinary settle marks the record finalized or
pending, rather than erasing the record.

Therefore, in the serial non-reentrant Engine owner path, cancellation
cannot create a missing-table-entry interleaving before deferred replay.
ID replacement remains protected by the monotonic mask-wait identity.

Retain the defensive requests_.find/end guard: if no record exists,
continue occurs before predicate evaluation or provideMask.

The missing-table-entry guard is supported by source inspection, not
by an independently executed absent-entry stimulus. No branch coverage
is fabricated. Cancellation and replaced/consumed waits are covered by
real tests. No production scheduler or private request-table seam is
introduced to manufacture an impossible serial-owner interleaving.

Independent close-hold must accept or reject this disposition.
