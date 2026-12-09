const std = @import("std");
const builtin = @import("builtin");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const atlas = b.addModule(
        "atlas",
        .{
            .root_source_file = b.path("src/root.zig"),
            .target = target,
            .optimize = optimize,
        },
    );

    const tests = b.addTest(.{ .root_module = atlas });
    const test_step = b.step("test", "run unit tests");
    test_step.dependOn(&b.addRunArtifact(tests).step);
}
