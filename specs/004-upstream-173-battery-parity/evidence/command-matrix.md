# Command approval matrix

| Command | State |
|---|---|
| make check / make test / Git-dependent architecture and full repository targets | operator-only |
| Focused native binaries and direct compile commands | not approved |
| Python unittest | not approved |
| swift test --package-path app --no-parallel | not approved |

Allowed states are operator-only, approved Git-free agent command, and not approved. Exact commands are approved before the owning slice executes. No command is approved here. make -n is not a Git-safety proof.
