#!/usr/bin/env python3
"""Builds ProcessLifecycleExample for wasm32-wasi and runs it under wasmtime, checking that the
process listener its main never names (ProcessEventPrinting's) hears the process start, the
group's graceful shutdown once the program's work has ended, and the exit, and that the process
exits 0.

    python3 scripts/wasi_example.py               # debug
    python3 scripts/wasi_example.py -c release    # release, where the linker strips dead code

WASI can't start a child process, so the test runners `just wasi-test` runs can't run the
executable the way ProcessSignalTests does elsewhere; this runs it from the host instead. Needs what
`just wasi-test` needs (docs/agents/wasm.md), and builds into the same .build/wasm.
"""

import argparse
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "scripts"))
import modules  # noqa: E402
import wasi_test  # noqa: E402

EXECUTABLE = "ProcessLifecycleExample"
# What ProcessEventPrinter writes, one line per event.
EXPECTED = "start\nstop gracefulShutdown\nexit\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("-c", "--configuration", default="debug", choices=["debug", "release"])
    parser.add_argument("--swift", default=modules.SWIFT_TOOLCHAIN)
    parser.add_argument("--timeout", type=int, default=1800, help="seconds for the build")
    args = parser.parse_args()
    env = dict(os.environ)
    # Unset, the manifest declares every target, the executable among them.
    env.pop(f"{modules.PROJECT.upper()}_WASI_TESTS", None)
    build = ["swiftly", "run", "swift", "build", "-c", args.configuration, "--product", EXECUTABLE,
             "--swift-sdk", f"swift-{args.swift}-RELEASE_wasm", "--scratch-path", wasi_test.SCRATCH,
             "--toolset", wasi_test.stack_toolset(), f"+{args.swift}"]
    built = subprocess.run(build, cwd=ROOT, env=env, timeout=args.timeout)
    if built.returncode != 0:
        print(f"{EXECUTABLE} build FAILED")
        return 1
    binary = os.path.join(wasi_test.SCRATCH, args.configuration, f"{EXECUTABLE}.wasm")
    run = ["wasmtime", "run", "-W", f"max-wasm-stack={wasi_test.WASM_STACK}", binary]
    try:
        result = subprocess.run(run, cwd=ROOT, capture_output=True, text=True, timeout=60)
    except subprocess.TimeoutExpired:
        print(f"FAILED: {EXECUTABLE} was still running after 60 s")
        return 1
    if result.stdout != EXPECTED or result.returncode != 0:
        print(f"FAILED: expected {EXPECTED!r} and exit 0, got {result.stdout!r} and exit {result.returncode}")
        if result.stderr:
            print(result.stderr)
        return 1
    print(f"{EXECUTABLE} ({args.configuration}, wasm32-wasi): {result.stdout!r}, exit 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
