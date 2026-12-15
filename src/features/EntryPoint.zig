pub const EntryPoint = *const fn () callconv(.c) void;

pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x13d86c035a1cd3e1, 0x2b0caa89d8f3026a },
    revision: u64,
    response: ?*Response = null,
    entry: EntryPoint,

    pub fn getResponse(self: *const volatile Request) ?*Response {
        return self.response;
    }
};

pub const Response = extern struct {
    revision: u64,
};

const common_magic = @import("BaseRevision.zig").common_magic;
