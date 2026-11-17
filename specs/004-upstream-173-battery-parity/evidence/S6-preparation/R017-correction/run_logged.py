#!/usr/bin/env python3
"""Run one R017 command synchronously, preserving combined output and metadata."""

import hashlib
import json
import os
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[5]
EVIDENCE = Path(__file__).resolve().parent
SOURCES = [
    "server/backend.py",
    "server/frontend.py",
    "dev/tests/server_fixtures.py",
    "dev/tests/server/test_status_contract.py",
    "dev/tools/check_architecture.py",
    "dev/tests/tools/test_architecture.py",
    "dev/tests/server/test_runtime.py",
    "dev/tests/engine/runtime_bootstrap_test.mm",
]
REMOVE = [
    "MAKEFLAGS",
    "MFLAGS",
    "MAKELEVEL",
    "MAKEOVERRIDES",
    "GNUMAKEFLAGS",
    "MTL_SHADER_VALIDATION",
    "SPLASH_INSTALLED_RECOVERY_MODEL",
    "SPLASH_BOOTSTRAP_FOCUS",
    "SPLASH_COLD_CONTEXT_ONLY",
    "SPLASH_COLD_CANCEL_ONLY",
    "SPLASH_T053_ONLY",
    "SPLASH_BLOCKED_GATE_FAILURE",
]


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> int:
    label = sys.argv[1]
    argv = sys.argv[2:]
    env = os.environ.copy()
    removed = {}
    for key in REMOVE:
        if key in env:
            removed[key] = env.pop(key)
    native = (ROOT / "build/splash").resolve()
    env["SPLASH_TEST_NATIVE_BINARY"] = str(native)
    overrides = {"SET": {"SPLASH_TEST_NATIVE_BINARY": str(native)}, "REMOVED": removed}
    log_path = EVIDENCE / f"{label}.log"
    start = datetime.now(timezone.utc)
    with log_path.open("wb") as log:
        completed = subprocess.run(
            argv,
            cwd=ROOT,
            env=env,
            stdout=log,
            stderr=subprocess.STDOUT,
            check=False,
        )
    end = datetime.now(timezone.utc)
    record = {
        "label": label,
        "argv": argv,
        "cwd": str(ROOT),
        "started_utc": start.isoformat(),
        "ended_utc": end.isoformat(),
        "exit_code": completed.returncode,
        "log": log_path.name,
        "log_sha256": sha256(log_path),
        "source_sha256": {name: sha256(ROOT / name) for name in SOURCES},
        "environment": overrides,
    }
    (EVIDENCE / f"{label}.json").write_text(json.dumps(record, indent=2) + "\n")
    print(json.dumps(record["exit_code"]))
    return completed.returncode


if __name__ == "__main__":
    raise SystemExit(main())
