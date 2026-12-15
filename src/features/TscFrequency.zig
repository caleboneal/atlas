pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x10f2ee1d87d195e4, 0xf747a2b78f6ddb31 },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    frequency: u64,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
