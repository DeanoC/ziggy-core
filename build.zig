const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // Options for enabling profiling features
    const enable_ztracy = b.option(bool, "enable_ztracy", "Enable Tracy profiler integration") orelse false;
    const enable_ztracy_android = b.option(bool, "enable_ztracy_android", "Enable Tracy profiler on Android") orelse false;
    const enable_wasm_perf_markers = b.option(bool, "enable_wasm_perf_markers", "Enable WebAssembly performance markers") orelse false;

    // Create build options that will be imported by the library
    const build_options = b.addOptions();
    build_options.addOption(bool, "enable_ztracy", enable_ztracy);
    build_options.addOption(bool, "enable_ztracy_android", enable_ztracy_android);
    build_options.addOption(bool, "enable_wasm_perf_markers", enable_wasm_perf_markers);

    // Create the main ziggy-core module
    const ziggy_core_mod = b.addModule("ziggy-core", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    // Add build options as a module dependency
    ziggy_core_mod.addImport("build_options", build_options.createModule());

    // Add ztracy dependency if enabled
    if (enable_ztracy) {
        const ztracy_dep = b.dependency("ztracy", .{
            .target = target,
            .optimize = optimize,
            .enable_ztracy = true,
        });
        ziggy_core_mod.addImport("ztracy", ztracy_dep.module("ztracy"));
    }

    // Library artifact (for linking)
    const lib = b.addLibrary(.{
        .name = "ziggy-core",
        .root_module = ziggy_core_mod,
    });
    b.installArtifact(lib);

    // Tests
    const tests = b.addTest(.{
        .root_module = ziggy_core_mod,
    });

    const run_tests = b.addRunArtifact(tests);
    const test_step = b.step("test", "Run library tests");
    test_step.dependOn(&run_tests.step);

    // Example executable
    const example = b.addExecutable(.{
        .name = "example",
        .root_module = b.createModule(.{
            .root_source_file = b.path("examples/basic.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    example.root_module.addImport("ziggy-core", ziggy_core_mod);
    b.installArtifact(example);

    const run_example = b.addRunArtifact(example);
    const example_step = b.step("example", "Run basic example");
    example_step.dependOn(&run_example.step);
}
