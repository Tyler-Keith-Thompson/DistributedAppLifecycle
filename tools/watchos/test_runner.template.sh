#!/bin/bash
# Runs a hostless watchOS test bundle in the simulator (tools/watchos/test_runner.bzl). The
# placeholders are filled twice: the simulator's by the runner rule, the rest by watchos_unit_test.
set -euo pipefail

device_type="%(device_type)s"
os_version="%(os_version)s"
test_bundle_path="%(test_bundle_path)s"
test_env="%(test_env)s"
test_env_inherit=%(test_env_inherit)s

# The runner's execution environment names Bazel's Xcode (XCODE_VERSION_OVERRIDE), and Bazel sets
# DEVELOPER_DIR from it, so the agent and the runtime are that Xcode's, not xcode-select's.
if [[ -z "${DEVELOPER_DIR:-}" ]]; then
  echo "error: DEVELOPER_DIR isn't set; run this through bazel test, which sets it from the build's Xcode" >&2
  exit 1
fi

work="$(mktemp -d "${TEST_TMPDIR:-${TMPDIR:-/tmp}}/watchos_test.XXXXXX")"
trap 'rm -rf "$work"' EXIT

if [[ "$test_bundle_path" == *.xctest ]]; then
  cp -cRL "$test_bundle_path" "$work"
else
  unzip -qq -d "$work" "$test_bundle_path"
fi
bundle="$(find "$work" -maxdepth 1 -name '*.xctest' -type d -print -quit)"
# Bazel's outputs are read-only, and the agent writes beside the bundle.
chmod -R u+w "$bundle"

runtime="com.apple.CoreSimulator.SimRuntime.watchOS-${os_version//./-}"
if ! xcrun simctl list runtimes | grep -F -- "- $runtime" | grep -vq unavailable; then
  echo "error: the watchOS $os_version simulator runtime isn't installed, and the watchOS tests run on it." >&2
  echo "Install it with \`xcodebuild -downloadPlatform watchOS\` (Xcode at $DEVELOPER_DIR)." >&2
  exit 1
fi

# One simulator per device type and version, made the first time and left booted, as rules_apple's
# reused iOS simulator is, so later runs neither create nor boot it. Named after both, so a change to
# either makes a new one rather than reusing the old.
name="bazel-watchos-test-${device_type//[^A-Za-z0-9]/-}-${os_version}"
udid_of() {
  # Empty, not a failure, before the simulator exists.
  xcrun simctl list devices "watchOS $os_version" \
    | { grep -F "    $name (" || true; } \
    | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/' \
    | head -n 1
}

# Finding, creating and booting it is one step under a lock, as other Bazel servers (other
# worktrees, scripts/mutate.py's copy) run these tests at the same time and would otherwise each
# create a simulator of the same name. The lock is flock(2)'s, through lockf on a descriptor this
# shell holds, so the kernel drops it when the shell exits, however it exits: there is no stale lock
# to time out. Its file sits in the user's temporary directory, which every server's tests share
# and Bazel's darwin sandbox lets them write. The wait is bounded by more than a first boot takes.
lock_root="$(getconf DARWIN_USER_TEMP_DIR)"
lock_file="${lock_root%/}/bazel-watchos-simulator.lock"
exec 9>>"$lock_file"
if ! lockf -s -t 600 9; then
  echo "error: waited 600s for the simulator lock ($lock_file); another run is stuck creating or booting it" >&2
  exit 1
fi
# Each command under the lock closes the descriptor (`9>&-`): one that outlived a killed run would
# otherwise hold the lock on its own.
udid="$(udid_of 9>&-)"
if [[ -z "$udid" ]]; then
  udid="$(xcrun simctl create "$name" "$device_type" "$runtime" 9>&-)"
fi
# Boots it unless it is booted already, and waits until it has.
xcrun simctl bootstatus "$udid" -b >/dev/null 9>&-
# Closing the descriptor releases the lock: the tests themselves share the booted simulator.
exec 9>&-

# The test's environment reaches the process in the simulator as SIMCTL_CHILD_ variables.
child_env=()
if [[ -n "$test_env" ]]; then
  IFS=',' read -r -a pairs <<<"$test_env"
  for pair in "${pairs[@]}"; do
    child_env+=("SIMCTL_CHILD_$pair")
  done
fi
for variable in "${test_env_inherit[@]:-}"; do
  if [[ -n "$variable" && -n "${!variable+set}" ]]; then
    child_env+=("SIMCTL_CHILD_$variable=${!variable}")
  fi
done

# `--test_filter` (TESTBRIDGE_TEST_ONLY), a comma-separated list, is the agent's `-XCTest` selector,
# which Swift Testing honours too: `Module.Suite`, `Module.Suite/test()`, or an XCTest `Class/test`.
# The agent has no way to skip, so an entry starting with `-` is left out, with a note.
selector="All"
if [[ -n "${TESTBRIDGE_TEST_ONLY:-}" ]]; then
  only=()
  IFS=',' read -r -a entries <<<"$TESTBRIDGE_TEST_ONLY"
  for entry in "${entries[@]}"; do
    if [[ "$entry" == -* ]]; then
      echo "note: the watchOS simulator can't skip tests; ignoring --test_filter's $entry" >&2
    elif [[ -n "$entry" ]]; then
      only+=("$entry")
    fi
  done
  if (( ${#only[@]} )); then
    selector="$(IFS=','; echo "${only[*]}")"
  fi
fi

platform="$DEVELOPER_DIR/Platforms/WatchSimulator.platform/Developer"
log="$work/test.log"
status=0
# pipefail: the agent's status, not tee's.
env "${child_env[@]+"${child_env[@]}"}" \
  SIMCTL_CHILD_DYLD_LIBRARY_PATH="$platform/usr/lib" \
  SIMCTL_CHILD_DYLD_FALLBACK_FRAMEWORK_PATH="$platform/Library/Frameworks" \
  xcrun simctl spawn "$udid" "$platform/Library/Xcode/Agents/xctest" -XCTest "$selector" "$bundle" \
  2>&1 | tee "$log" || status=$?
if [[ "$status" -ne 0 ]]; then
  echo "error: the tests exited with $status" >&2
  exit "$status"
fi

# A failure the log reports fails the run even when the agent exits 0: a Swift Testing run or test
# that failed or recorded issues (a known issue doesn't count), or an XCTest failure.
if grep -qE "Test run with [0-9]+ tests?.* failed|with [1-9][0-9]* issues?|Executed [0-9]+ tests?, with [1-9][0-9]* failures?|: error: -\[" "$log"; then
  echo "error: the log reports failed tests" >&2
  exit 1
fi
# A bundle that ran nothing passes the agent, as does a crash after the last test finished. Only a
# run that passed counts: Swift Testing's "Test run with N tests … passed", or XCTest's "Executed N
# tests, with 0 failures".
if ! grep -qE "Test run with [1-9][0-9]* tests?.* passed|Executed [1-9][0-9]* tests?, with 0 failures" "$log"; then
  echo "error: no tests ran; is the bundle empty, or every test left out?" >&2
  exit 1
fi
if grep -qE '(^|: )Fatal error:|^libc\+\+abi(\.dylib)?: terminating' "$log"; then
  echo "error: the log holds a crash after the tests reported" >&2
  exit 1
fi
