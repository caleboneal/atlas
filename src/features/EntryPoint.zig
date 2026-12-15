pub const EntryPoint = *const fn () callconv(.c) void;

pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x13d86c035a1cd3e1, 0x2b0caa89d8f3026a },
    revision: u64 = 0,
    response: ?*Response = null,
    entry: EntryPoint,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
