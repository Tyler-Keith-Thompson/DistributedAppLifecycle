"""A runner for `tvos_unit_test`, `visionos_unit_test` and `watchos_unit_test` that runs a test bundle in the simulator.

rules_apple's own tvOS, visionOS and watchOS runners only fail (its xctestrunner hard-codes iOS),
so the simulator tests of those platforms (PLATFORM_SIMULATOR_TESTS in scripts/modules.py) take
this one. In a simulator of `device_type` on `os_version` of `platform`, created the first time and
left booted for later runs (test_runner.template.sh), it runs:

- a hosted bundle (one whose test rule names a `test_host`) inside its host app, through an
  xctestrun file and `xcodebuild test-without-building`, as rules_apple's iOS runner does: UIKit
  gives windows a scene only in a running app;
- a hostless bundle with the simulator's `xctest` agent through `simctl spawn`.

Either way Swift Testing's tests run as well as XCTest's.

The test runs with the Xcode Bazel builds with (`--xcode_version`, or the one `xcode-select`
names), as rules_apple's iOS runner does: `XCODE_VERSION_OVERRIDE` in its execution environment
makes Bazel set `DEVELOPER_DIR` to that Xcode, so the agent, the runtime and the bundle's SDK agree.
"""

load("@build_bazel_apple_support//xcode:providers.bzl", "XcodeVersionInfo", "XcodeVersionPropertiesInfo")
load("@rules_apple//apple:providers.bzl", "apple_provider")

# What the runner needs to know of each platform: the Xcode configuration's default SDK version,
# the name `simctl` gives its runtimes (`com.apple.CoreSimulator.SimRuntime.<runtime>-27-2`) and its
# device lists (`-- <name> 27.2 --`), the simulator platform's directory in Xcode, and the name
# `xcodebuild -downloadPlatform` takes.
_PLATFORMS = {
    "tvos": struct(sdk = "default_tvos_sdk_version", runtime = "tvOS", name = "tvOS", directory = "AppleTVSimulator.platform"),
    "visionos": struct(sdk = "default_visionos_sdk_version", runtime = "xrOS", name = "visionOS", directory = "XRSimulator.platform"),
    "watchos": struct(sdk = "default_watchos_sdk_version", runtime = "watchOS", name = "watchOS", directory = "WatchSimulator.platform"),
}

def _simulator_test_runner_impl(ctx):
    platform = _PLATFORMS[ctx.attr.platform]
    xcode_config = ctx.attr._xcode_config
    xcode_version = str(xcode_config[XcodeVersionInfo].xcode_version() or "")
    if not xcode_version:
        fail("No Xcode version in the build's Xcode configuration (_xcode_config): is Xcode installed and selected?")

    # As rules_apple's iOS runner reads default_ios_sdk_version; getattr for Bazels whose
    # apple_common still carries the provider.
    properties = getattr(apple_common, "XcodeProperties", None) or XcodeVersionPropertiesInfo
    os_version = ctx.attr.os_version or str(getattr(xcode_config[properties], platform.sdk) or "")
    if not os_version:
        fail("The configured Xcode names no {} SDK; set os_version on {}".format(platform.name, ctx.label))

    # The test rule fills the template's other placeholders (the bundle, its host, the
    # environment) with its own expand_template, so only the simulator's are filled here.
    ctx.actions.expand_template(
        template = ctx.file._template,
        output = ctx.outputs.test_runner_template,
        substitutions = {
            "%(device_type)s": ctx.attr.device_type,
            "%(os_version)s": os_version,
            "%(platform)s": ctx.attr.platform,
            "%(platform_directory)s": platform.directory,
            "%(platform_name)s": platform.name,
            "%(runtime_name)s": platform.runtime,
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

simulator_test_runner = rule(
    implementation = _simulator_test_runner_impl,
    doc = "Runs a `tvos_unit_test`, `visionos_unit_test` or `watchos_unit_test` bundle, hosted or not, in a simulator of `device_type` and `os_version`.",
    attrs = {
        "device_type": attr.string(
            mandatory = True,
            doc = "The simulator's device type, as `xcrun simctl list devicetypes` names it.",
        ),
        "os_version": attr.string(
            doc = "The simulator's OS version, as `xcrun simctl list runtimes` names it (`27.2`). " +
                  "Empty, the default, takes the platform's SDK of the Xcode Bazel builds with.",
        ),
        "platform": attr.string(
            mandatory = True,
            values = sorted(_PLATFORMS.keys()),
            doc = "The platform the tests run on, as rules_apple names it.",
        ),
        "_template": attr.label(
            default = Label("//tools/simulator:test_runner.template.sh"),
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
