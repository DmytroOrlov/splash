# S4b populated warm recovery

The native Bootstrap suite seeded a real coded head in the model cache and completed two populated AC → Battery → AC cycles. It asserted one ReadyEvent, the same native loop, retained Cache, KV pool, KV backing, state storage, WriteBehind and resource authority, unchanged retained prefix-page counts and reported state-entry and state-byte counts, and worker disposal in Engine → RuntimeModel → residency order. Both native StartEvent boundaries agreed with the retained head. The restored count comes from matchedPromptTokens, and each request used a different one-token suffix. The native batch counter measured the executed prefill. The original head's block ID and shared state owner survived each handoff without the fixture holding an owning reference.

- recovered request 905 restored 64 tokens and prefilled 1 token.
- recovered request 906 restored 64 tokens and prefilled 1 token.

[Bootstrap run](1795771576725841000-runtime-bootstrap.log)
