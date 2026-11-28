#!/bin/bash
# Runs a tvOS, visionOS or watchOS test bundle in the simulator (tools/simulator/test_runner.bzl):
# inside its host app when the test names one, else with the simulator's xctest agent. The
# placeholders are filled twice: the simulator's by the runner rule, the rest by the test rule.
set -euo pipefail

device_type="%(device_type)s"
platform="%(platform)s"
os_version="%(os_version)s"
platform_name="%(platform_name)s"
platform_directory="%(platform_directory)s"
runtime_name="%(runtime_name)s"
test_bundle_path="%(test_bundle_path)s"
test_host_path="%(test_host_path)s"
test_env="%(test_env)s"
test_env_inherit=%(test_env_inherit)s

# The runner's execution environment names Bazel's Xcode (XCODE_VERSION_OVERRIDE), and Bazel sets
# DEVELOPER_DIR from it, so xcodebuild, the agent and the runtime are that Xcode's, not
# xcode-select's.
if [[ -z "${DEVELOPER_DIR:-}" ]]; then
  echo "error: DEVELOPER_DIR isn't set; run this through bazel test, which sets it from the build's Xcode" >&2
  exit 1
fi

work="$(mktemp -d "${TEST_TMPDIR:-${TMPDIR:-/tmp}}/simulator_test.XXXXXX")"
trap 'rm -rf "$work"' EXIT

# Copies a bundle Bazel built (a directory, or a zip of one: an .ipa's app sits under Payload/) into
# the work directory, writable, as the agent and xcodebuild write beside it, and prints its path.
unpack() {
  local path="$1" extension="$2"
  # Not named `*.$extension`, which the search below would find first.
  local into="$work/unpacked-$extension"
  mkdir "$into"
  if [[ "$path" == *."$extension" ]]; then
    cp -cRL "$path" "$into"
  else
    unzip -qq -d "$into" "$path"
  fi
  local bundle
  bundle="$(find "$into" -maxdepth 2 -name "*.$extension" -type d -print -quit)"
  mv "$bundle" "$work"
  bundle="$work/$(basename "$bundle")"
  chmod -R u+w "$bundle"
  echo "$bundle"
}
bundle="$(unpack "$test_bundle_path" xctest)"
bundle_name="$(basename "$bundle" .xctest)"
host=""
if [[ -n "$test_host_path" ]]; then
  host="$(unpack "$test_host_path" app)"
fi

runtime="com.apple.CoreSimulator.SimRuntime.${runtime_name}-${os_version//./-}"
if ! xcrun simctl list runtimes | grep -F -- "- $runtime" | grep -vq unavailable; then
  echo "error: the $platform_name $os_version simulator runtime isn't installed, and the $platform_name tests run on it." >&2
  echo "Install it with \`xcodebuild -downloadPlatform $platform_name\` (Xcode at $DEVELOPER_DIR)." >&2
  exit 1
fi

# One simulator per device type and version, made the first time and left booted, as rules_apple's
# reused iOS simulator is, so later runs neither create nor boot it. Named after both, so a change to
# either makes a new one rather than reusing the old.
name="bazel-${platform}-test-${device_type//[^A-Za-z0-9]/-}-${os_version}"
udid_of() {
  # Empty, not a failure, before the simulator exists.
  xcrun simctl list devices "$platform_name $os_version" \
    | { grep -F "    $name (" || true; } \
    | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/' \
    | head -n 1
}

# Finding, creating and booting it is one step under a lock, as other Bazel servers (other
# worktrees, scripts/mutate.py's copy) run these tests at the same time and would otherwise each
# create a simulator of the same name. The lock is flock(2)'s, through lockf on a descriptor this
# shell holds, so the kernel drops it when the shell exits, however it exits: there is no stale lock
# to time out. Its file sits in the user's temporary directory, which every server's tests share
# and Bazel's darwin sandbox lets them write. One lock for every platform: creating and booting
# simulators at once is what loads the machine. The wait is bounded by more than a first boot takes.
lock_root="$(getconf DARWIN_USER_TEMP_DIR)"
lock_file="${lock_root%/}/bazel-simulator-test.lock"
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

# The test's environment: the test rule's `env` and the variables `env_inherit` names that are set.
# But for PRODUCT_MODULE_NAME, which is the runner's: the Swift module the bundle's tests are in, which
# Xcode matches a filter's Swift Testing suites against (the bundle's name, the default, matches
# none). scripts/modules.py's generated tests set it in `env`.
environment=()
module="$bundle_name"
if [[ -n "$test_env" ]]; then
  IFS=',' read -r -a pairs <<<"$test_env"
  for pair in "${pairs[@]}"; do
    if [[ "$pair" == PRODUCT_MODULE_NAME=* ]]; then
      module="${pair#*=}"
    else
      environment+=("$pair")
    fi
  done
fi
for variable in "${test_env_inherit[@]:-}"; do
  if [[ -n "$variable" && -n "${!variable+set}" ]]; then
    environment+=("$variable=${!variable}")
  fi
done

# `--test_filter` (TESTBRIDGE_TEST_ONLY), a comma-separated list of `Suite`, `Suite/test()` or an
# XCTest `Class/test`, each optionally after `<Module>.`, and in a hosted run a `-` before an entry
# to skip it.
filters=()
if [[ -n "${TESTBRIDGE_TEST_ONLY:-}" ]]; then
  IFS=',' read -r -a filters <<<"$TESTBRIDGE_TEST_ONLY"
fi

developer="$DEVELOPER_DIR/Platforms/$platform_directory/Developer"
log="$work/test.log"
status=0
if [[ -n "$host" ]]; then
  # Hosted: xcodebuild installs the host, launches it with the bundle injected (XCInjectBundleInto,
  # libXCTestBundleInject), and runs the tests inside it, as rules_apple's iOS runner does.
  host_name="$(basename "$host" .app)"
  escape() {
    local escaped=${1//&/&amp;}
    escaped=${escaped//</&lt;}
    escaped=${escaped//>/&gt;}
    echo "$escaped"
  }
  variables=""
  for pair in "${environment[@]+"${environment[@]}"}"; do
    variables+="<key>$(escape "${pair%%=*}")</key><string>$(escape "${pair#*=}")</string>"
  done
  # The filter goes in the xctestrun file, where Xcode filters Swift Testing's tests too: in
  # `OnlyTestingIdentifiers` and `SkipTestingIdentifiers`, a Swift Testing suite and an XCTest class
  # per entry (the one that doesn't match the test's framework selects nothing), as rules_apple's iOS
  # runner writes them. xcodebuild's `-only-testing` doesn't reach Swift Testing's tests here.
  only_suites="" only_classes="" skip_suites="" skip_classes=""
  for entry in "${filters[@]+"${filters[@]}"}"; do
    skip=false
    if [[ "$entry" == -* ]]; then
      skip=true
      entry="${entry#-}"
    fi
    # Xcode names a test `<Suite>/<test>`, with no module: `Module.Suite` loses it.
    if [[ "${entry%%/*}" == *.* ]]; then
      entry="${entry#*.}"
    fi
    [[ -n "$entry" ]] || continue
    suite="<dict><key>name</key><string>$(escape "${entry%%/*}")</string>"
    class="$suite"
    if [[ "$entry" == */* ]]; then
      suite+="<key>testFunctions</key><array><string>$(escape "${entry#*/}")</string></array>"
      class+="<key>xctestMethods</key><array><string>$(escape "${entry#*/}")</string></array>"
    fi
    if [[ "$skip" == true ]]; then
      skip_suites+="$suite</dict>"
      skip_classes+="$class</dict>"
    else
      only_suites+="$suite</dict>"
      only_classes+="$class</dict>"
    fi
  done
  selection=""
  if [[ -n "$only_suites" ]]; then
    selection+="<key>OnlyTestingIdentifiers</key><dict><key>suites</key><array>$only_suites</array><key>xctestClasses</key><array>$only_classes</array></dict>"
  fi
  if [[ -n "$skip_suites" ]]; then
    selection+="<key>SkipTestingIdentifiers</key><dict><key>suites</key><array>$skip_suites</array><key>xctestClasses</key><array>$skip_classes</array></dict>"
  fi
  arguments=(-xctestrun "$work/tests.xctestrun" -destination "id=$udid" -derivedDataPath "$work/derived_data")
  cat >"$work/tests.xctestrun" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>$bundle_name</key>
  <dict>
    <key>ProductModuleName</key>
    <string>${module//-/_}</string>
    <key>TestBundlePath</key>
    <string>__TESTROOT__/$bundle_name.xctest</string>
    <key>TestHostPath</key>
    <string>__TESTROOT__/$host_name.app</string>
    <key>IsAppHostedTestBundle</key>
    <true/>
    <key>TestingEnvironmentVariables</key>
    <dict>
      <key>DYLD_INSERT_LIBRARIES</key>
      <string>__PLATFORMS__/$platform_directory/Developer/usr/lib/libXCTestBundleInject.dylib</string>
      <key>DYLD_LIBRARY_PATH</key>
      <string>__PLATFORMS__/$platform_directory/Developer/usr/lib</string>
      <key>DYLD_FRAMEWORK_PATH</key>
      <string>$developer/Library/Frameworks</string>
      <key>XCInjectBundleInto</key>
      <string>$(escape "__TESTHOST__/$host_name.app/$host_name")</string>
      $variables
    </dict>
    $selection
  </dict>
  <key>__xctestrun_metadata__</key>
  <dict>
    <key>FormatVersion</key>
    <integer>1</integer>
  </dict>
</dict>
</plist>
EOF
  # pipefail: xcodebuild's status, not tee's.
  xcodebuild test-without-building "${arguments[@]}" 2>&1 | tee "$log" || status=$?
else
  # Hostless: the agent, whose `-XCTest` selector Swift Testing honours too, and which has no way
  # to skip, so a `-` entry is left out, with a note. The environment reaches the process in the
  # simulator as SIMCTL_CHILD_ variables.
  only=()
  for entry in "${filters[@]+"${filters[@]}"}"; do
    if [[ "$entry" == -* ]]; then
      echo "note: a hostless bundle can't skip tests; ignoring --test_filter's $entry" >&2
    elif [[ -n "$entry" ]]; then
      only+=("$entry")
    fi
  done
  selector="All"
  if (( ${#only[@]} )); then
    selector="$(IFS=','; echo "${only[*]}")"
  fi
  child_environment=()
  for pair in "${environment[@]+"${environment[@]}"}"; do
    child_environment+=("SIMCTL_CHILD_$pair")
  done
  # pipefail: the agent's status, not tee's.
  env "${child_environment[@]+"${child_environment[@]}"}" \
    SIMCTL_CHILD_DYLD_LIBRARY_PATH="$developer/usr/lib" \
    SIMCTL_CHILD_DYLD_FALLBACK_FRAMEWORK_PATH="$developer/Library/Frameworks" \
    xcrun simctl spawn "$udid" "$developer/Library/Xcode/Agents/xctest" -XCTest "$selector" "$bundle" \
    2>&1 | tee "$log" || status=$?
fi
if [[ "$status" -ne 0 ]]; then
  echo "error: the tests exited with $status" >&2
  exit "$status"
fi

# A failure the log reports fails the run even when the tests exit 0: a Swift Testing run or test
# that failed or recorded issues (a known issue doesn't count), or an XCTest failure.
if grep -qE "Test run with [0-9]+ tests?.* failed|with [1-9][0-9]* issues?|Executed [0-9]+ tests?, with [1-9][0-9]* failures?|: error: -\[" "$log"; then
  echo "error: the log reports failed tests" >&2
  exit 1
fi
# A bundle that ran nothing passes, as does a crash after the last test finished. Only a run that
# passed counts: Swift Testing's "Test run with N tests … passed", or XCTest's "Executed N tests,
# with 0 failures".
if ! grep -qE "Test run with [1-9][0-9]* tests?.* passed|Executed [1-9][0-9]* tests?, with 0 failures" "$log"; then
  echo "error: no tests ran; is the bundle empty, or every test left out?" >&2
  exit 1
fi
if grep -qE '(^|: )Fatal error:|^libc\+\+abi(\.dylib)?: terminating' "$log"; then
  echo "error: the log holds a crash after the tests reported" >&2
  exit 1
fi
