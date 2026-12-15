pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x224ef0460a8e8926, 0xe1cb0fc25f46ea3d },
    revision: u64 = 0,
    response: ?*Response = null,
    /// Requested stack size in bytes (also used for MP processors)
    stack_size: u64,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
