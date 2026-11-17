# Source stability and gate evidence

Capture a sorted path/SHA-256 manifest of Makefile, splash, runtime, server, install, app sources/tests, dev source/tests/tools before and after each gate and full sequential validation. Exclude only generated build outputs and separately recorded evidence; do not exclude source tests. Record exact command, actual exit code, skip reason, timestamp, sourceManifest and artifactPath. No pipeline-masked failures or inferred binaries. If hashes change, the affected gate evidence is invalidated and must be reconciled.
