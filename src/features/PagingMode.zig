pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x95c1a0edab0944cb, 0xa4e5cb3842f7488a },
    revision: u64 = 0,
    response: ?*Response = null,
    mode: Mode = default,
    /// Request revision 1+
    max_mode: Mode = max,
    /// Request revision 1+
    min_mode: Mode = min,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    mode: Mode,
};

/// Paging mode values for the compilation target architecture.
pub const Mode = switch (arch) {
    .x86_64 => x86_64.Mode,
    .aarch64 => aarch64.Mode,
    .riscv64 => riscv64.Mode,
    .loongarch64 => loongarch64.Mode,
    else => unreachable,
};

pub const default: Mode = switch (arch) {
    .x86_64 => x86_64.default,
    .aarch64 => aarch64.default,
    .riscv64 => riscv64.default,
    .loongarch64 => loongarch64.default,
    else => unreachable,
};

pub const min: Mode = switch (arch) {
    .x86_64 => x86_64.min,
    .aarch64 => aarch64.min,
    .riscv64 => riscv64.min,
    .loongarch64 => loongarch64.min,
    else => unreachable,
};

pub const max: Mode = switch (arch) {
    .x86_64 => x86_64.max,
    .aarch64 => aarch64.max,
    .riscv64 => riscv64.max,
    .loongarch64 => loongarch64.max,
    else => unreachable,
};

pub const x86_64 = struct {
    pub const Mode = enum(u64) {
        @"4lvl" = 0,
        @"5lvl" = 1,
        _,
    };

    pub const default: @This().Mode = .@"4lvl";
    pub const min: @This().Mode = .@"4lvl";
    pub const max: @This().Mode = .@"5lvl";
};

pub const aarch64 = struct {
    pub const Mode = enum(u64) {
        @"4lvl" = 0,
        @"5lvl" = 1,
        _,
    };

    pub const default: @This().Mode = .@"4lvl";
    pub const min: @This().Mode = .@"4lvl";
    pub const max: @This().Mode = .@"5lvl";
};

pub const riscv64 = struct {
    pub const Mode = enum(u64) {
        sv39 = 0,
        sv48 = 1,
        sv57 = 2,
        _,
    };

    pub const default: @This().Mode = .sv48;
    pub const min: @This().Mode = .sv39;
    pub const max: @This().Mode = .sv57;
};

pub const loongarch64 = struct {
    pub const Mode = enum(u64) {
        @"4lvl" = 0,
        _,
    };

    pub const default: @This().Mode = .@"4lvl";
    pub const min: @This().Mode = .@"4lvl";
    pub const max: @This().Mode = .@"4lvl";
};

const arch = switch (@import("builtin").target.cpu.arch) {
    .x86_64, .aarch64, .riscv64, .loongarch64 => |supported| supported,
    else => @compileError("Architecture not supported by limine boot protocol"),
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
