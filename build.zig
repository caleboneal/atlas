const std = @import("std");
const builtin = @import("builtin");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const mod = b.addModule(
        "atlas",
        .{
            .root_source_file = b.path("src/root.zig"),
            .target = target,
            .optimize = optimize,
        },
    );

    const lib = b.addLibrary(.{
        .name = "atlas",
        .root_module = mod,
    });

    const tests = b.addTest(.{ .root_module = mod });
    const test_step = b.step("test", "run unit tests");
    test_step.dependOn(&b.addRunArtifact(tests).step);

    const docs_step = b.step("docs", "Generate HTML documentation");
    const install_docs = b.addInstallDirectory(.{
        .source_dir = lib.getEmittedDocs(),
        .install_dir = .prefix,
        .install_subdir = "docs",
    });
    docs_step.dependOn(&install_docs.step);
}
