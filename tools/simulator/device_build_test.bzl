"""A test that libraries build, and a bundle of them links, for tvOS, visionOS or watchOS devices.

`apple_device_build_test` builds `targets` for `platform`'s device (`@build_bazel_apple_support//platforms:`
`tvos_arm64`, `visionos_arm64` or `watchos_arm64_32`) at `minimum_os_version`, and passes once they
have built: no simulator runs code for a device, so the build is the test. A library alone stops at
its `.a` and `.swiftmodule`, which never meet the linker, so `targets` takes a linked target too
(the generator passes the simulator test's bundle, `<name>.__internal__.__test_bundle`), and a
symbol the device's SDK lacks fails the test. rules_apple's `<platform>_build_test` takes its
architectures from `--<platform>_cpus`, which would move every target of that platform in the build
to the device (the simulator tests, the example apps) rather than this test alone.
"""

# Each platform's device, and the option that holds its deployment target. visionOS has no option
# of its own: rules_apple's transitions set `--minimum_os_version` for it.
_DEVICES = {
    "tvos": struct(platform = str(Label("@build_bazel_apple_support//platforms:tvos_arm64")), minimum_os = "//command_line_option:tvos_minimum_os"),
    "visionos": struct(platform = str(Label("@build_bazel_apple_support//platforms:visionos_arm64")), minimum_os = "//command_line_option:minimum_os_version"),
    "watchos": struct(platform = str(Label("@build_bazel_apple_support//platforms:watchos_arm64_32")), minimum_os = "//command_line_option:watchos_minimum_os"),
}

_MINIMUM_OS_OPTIONS = sorted([device.minimum_os for device in _DEVICES.values()])

# Sets `--platforms`, `--apple_platform_type` and the platform's deployment target alone; the other
# platforms' deployment targets keep their values. rules_apple's rule transitions read the
# architecture from that platform when `--<platform>_cpus` is empty, as it is here, and a `select`
# on the platform's constraints (`@platforms//cpu:arm64_32`, `@platforms//os:tvos`) picks the device.
# rules_swift_package_manager builds each package at the deployment target `--apple_platform_type`
# names, so without it a package would take the Mac's (visionOS has no option of its own, so its
# deployment target would be the Mac's 15.0). `--cpu` stays the Mac's, so a dependency whose
# `select` reads `cpu` (a `config_setting` on `values = {"cpu": ...}`) takes its Mac branch here.
def _device_impl(settings, attr):
    device = _DEVICES[attr.platform]
    outputs = {option: settings[option] for option in _MINIMUM_OS_OPTIONS}
    outputs[device.minimum_os] = attr.minimum_os_version
    outputs["//command_line_option:apple_platform_type"] = attr.platform
    outputs["//command_line_option:platforms"] = [device.platform]
    return outputs

_device = transition(
    implementation = _device_impl,
    inputs = _MINIMUM_OS_OPTIONS,
    outputs = ["//command_line_option:apple_platform_type", "//command_line_option:platforms"] + _MINIMUM_OS_OPTIONS,
)

def _apple_device_build_test_impl(ctx):
    script = ctx.actions.declare_file(ctx.label.name + ".sh")
    ctx.actions.write(script, "#!/bin/sh\n# The targets built, and linked, for the device; that is the test.\nexit 0\n", is_executable = True)

    # The built files as runfiles, so the test depends on the build of every target.
    built = depset(transitive = [target[DefaultInfo].files for target in ctx.attr.targets])
    return [DefaultInfo(executable = script, runfiles = ctx.runfiles(transitive_files = built))]

apple_device_build_test = rule(
    implementation = _apple_device_build_test_impl,
    doc = "Passes once `targets` have built, and the linked ones linked, for a `platform` device at `minimum_os_version`.",
    attrs = {
        "minimum_os_version": attr.string(mandatory = True, doc = "The platform's deployment target, such as `\"18.0\"`."),
        "platform": attr.string(
            mandatory = True,
            values = sorted(_DEVICES.keys()),
            doc = "The device's platform, as rules_apple names it.",
        ),
        "targets": attr.label_list(
            mandatory = True,
            allow_empty = False,
            cfg = _device,
            doc = "What to build for the device: the libraries, and a target that links them (a test bundle), so the link is tested too.",
        ),
    },
    test = True,
)
