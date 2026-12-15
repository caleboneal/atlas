pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x6b50ad9bf36d13ad, 0xdc4c7e88fc759e17 },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    reset_usec: u64,
    init_usec: u64,
    exec_usec: u64,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
