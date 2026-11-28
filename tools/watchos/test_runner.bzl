"""A runner for `watchos_unit_test` that runs a test bundle in the watchOS simulator.

rules_apple's own watchOS runner only fails (its xctestrunner hard-codes iOS), so the watchOS
simulator tests (WATCH_SIMULATOR_TESTS in scripts/modules.py) take this one. It runs a hostless
bundle with the simulator's `xctest` agent through `simctl spawn`, which runs Swift Testing's tests
as well as XCTest's, in a simulator of `device_type` on watchOS `os_version`, created the first
time and left booted for later runs (test_runner.template.sh).

The test runs with the Xcode Bazel builds with (`--xcode_version`, or the one `xcode-select`
names), as rules_apple's iOS runner does: `XCODE_VERSION_OVERRIDE` in its execution environment
makes Bazel set `DEVELOPER_DIR` to that Xcode, so the agent, the runtime and the bundle's SDK agree.
"""

load("@build_bazel_apple_support//xcode:providers.bzl", "XcodeVersionInfo", "XcodeVersionPropertiesInfo")
load("@rules_apple//apple:providers.bzl", "apple_provider")

def _watchos_simulator_test_runner_impl(ctx):
    xcode_config = ctx.attr._xcode_config
    xcode_version = str(xcode_config[XcodeVersionInfo].xcode_version() or "")
    if not xcode_version:
        fail("No Xcode version in the build's Xcode configuration (_xcode_config): is Xcode installed and selected?")

    # As rules_apple's iOS runner reads default_ios_sdk_version; getattr for Bazels whose
    # apple_common still carries the provider.
    properties = getattr(apple_common, "XcodeProperties", None) or XcodeVersionPropertiesInfo
    os_version = ctx.attr.os_version or str(xcode_config[properties].default_watchos_sdk_version or "")
    if not os_version:
        fail("The configured Xcode names no watchOS SDK; set os_version on {}".format(ctx.label))

    # The test rule fills the template's other placeholders (the bundle, the environment) with
    # its own expand_template, so only the simulator's are filled here.
    ctx.actions.expand_template(
        template = ctx.file._template,
        output = ctx.outputs.test_runner_template,
        substitutions = {
            "%(device_type)s": ctx.attr.device_type,
            "%(os_version)s": os_version,
        },
    )
    return [
        apple_provider.make_apple_test_runner_info(
            execution_environment = {"XCODE_VERSION_OVERRIDE": xcode_version},
            execution_requirements = {"requires-darwin": ""},
            test_runner_template = ctx.outputs.test_runner_template,
        ),
        DefaultInfo(),
    ]

watchos_simulator_test_runner = rule(
    implementation = _watchos_simulator_test_runner_impl,
    doc = "Runs a hostless `watchos_unit_test` bundle in a watchOS simulator of `device_type` and `os_version`.",
    attrs = {
        "device_type": attr.string(
            mandatory = True,
            doc = "The simulator's device type, as `xcrun simctl list devicetypes` names it.",
        ),
        "os_version": attr.string(
            doc = "The simulator's watchOS version, as `xcrun simctl list runtimes` names it (`27.2`). " +
                  "Empty, the default, takes the watchOS SDK of the Xcode Bazel builds with.",
        ),
        "_template": attr.label(
            default = Label("//tools/watchos:test_runner.template.sh"),
            allow_single_file = True,
        ),
        "_xcode_config": attr.label(
            default = configuration_field(
                name = "xcode_config_label",
                fragment = "apple",
            ),
        ),
    },
    fragments = ["apple"],
    outputs = {"test_runner_template": "%{name}.sh"},
)
