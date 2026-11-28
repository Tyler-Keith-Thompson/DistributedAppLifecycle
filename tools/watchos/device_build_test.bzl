"""A test that libraries build, and a bundle of them links, for watchOS devices (arm64_32).

`watchos_device_build_test` builds `targets` for `@build_bazel_apple_support//platforms:watchos_arm64_32`
at `minimum_os_version`, and passes once they have built: no simulator runs code for a device, so
the build is the test. A library alone stops at its `.a` and `.swiftmodule`, which never meet the
linker, so `targets` takes a linked target too (the generator passes the watchos_unit_test's
bundle, `<name>WatchSimulator.__internal__.__test_bundle`), and a symbol the device's SDK lacks
fails the test. rules_apple's `watchos_build_test` takes its architectures from `--watchos_cpus`,
which would move every watchOS target of the build to the device (the simulator tests, the
example app) rather than this test alone.
"""

_DEVICE_PLATFORM = str(Label("@build_bazel_apple_support//platforms:watchos_arm64_32"))

# Sets `--platforms` (and the deployment target) alone. rules_apple's rule transitions read the
# watchOS architecture from that platform when `--watchos_cpus` is empty, as it is here, and a
# `select` on the platform's constraints (`@platforms//cpu:arm64_32`, `@platforms//os:watchos`)
# picks the device. `--cpu` stays the Mac's, so a dependency whose `select` reads `cpu` (a
# `config_setting` on `values = {"cpu": ...}`) takes its Mac branch here.
def _device_impl(settings, attr):
    return {
        "//command_line_option:platforms": [_DEVICE_PLATFORM],
        "//command_line_option:watchos_minimum_os": attr.minimum_os_version,
    }

_device = transition(
    implementation = _device_impl,
    inputs = [],
    outputs = ["//command_line_option:platforms", "//command_line_option:watchos_minimum_os"],
)

def _watchos_device_build_test_impl(ctx):
    script = ctx.actions.declare_file(ctx.label.name + ".sh")
    ctx.actions.write(script, "#!/bin/sh\n# The targets built, and linked, for the device; that is the test.\nexit 0\n", is_executable = True)

    # The built files as runfiles, so the test depends on the build of every target.
    built = depset(transitive = [target[DefaultInfo].files for target in ctx.attr.targets])
    return [DefaultInfo(executable = script, runfiles = ctx.runfiles(transitive_files = built))]

watchos_device_build_test = rule(
    implementation = _watchos_device_build_test_impl,
    doc = "Passes once `targets` have built, and the linked ones linked, for a watchOS device (arm64_32) at `minimum_os_version`.",
    attrs = {
        "targets": attr.label_list(
            mandatory = True,
            allow_empty = False,
            cfg = _device,
            doc = "What to build for the device: the libraries, and a target that links them (a test bundle), so the link is tested too.",
        ),
        "minimum_os_version": attr.string(mandatory = True, doc = "The watchOS deployment target, such as `\"11.0\"`."),
    },
    test = True,
)
