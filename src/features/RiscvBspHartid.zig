pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x1369359f025525f9, 0x2ff2a56178391bb6 },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    bsp_hartid: u64,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
