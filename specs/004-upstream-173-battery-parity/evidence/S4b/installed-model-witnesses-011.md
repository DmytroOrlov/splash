# S4b installed-model witnesses 011

**HOLD.** The allowed roots contain two records for the same Flash-Next IQ1_M installation. Both manifests reference the same target and draft revisions. All referenced files exist and match the manifest sizes. The target and draft weight files total 59,614,724,936 bytes (55.52 GiB). This Mac has 48 GiB of physical memory, before the OS reserve and runtime allocations. Whole-model execution was not attempted.

| Installation | Repository root | Application Support root |
|---|---|---|
| Flash-Next IQ1_M | Manifest `13996bb63ab3161358614f31906c5388760bc05751cf8ddb80201d003efce230` | Manifest `dbada5b99edf3722bf8ea99352982bb9f1758493d211701a16b2e403536707f0` |
| Qwen3.8-27B-Splash | Dangling snapshot alias | Dangling snapshot alias |
| Qwen3.6-35B-A3B-Splash | Dangling snapshot alias | Dangling snapshot alias |

The older Flash-Next resolved root recorded in S3 evidence has no current manifest. Flash-Next has 256 routed experts. The linked adaptive assertion runs only for the loaded-whole path. Streaming experts selects CostLine and bypasses this assertion. The ANE builder requires a dense FFN projection on every layer, which excludes this MoE installation regardless of available memory.

No witness process was started. No model, build output, or task marker changed. Final source and all four executable and shader inputs still match the applicable successful build. The exact commands and required positive markers are in the [machine-readable inventory](installed-model-witnesses-011.json). They require a complete prepared dense model that fits native admission with four lanes and whose normal startup selects a verified runnable split within the Bootstrap fixture's 35.2 GiB configured cap.
