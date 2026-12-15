pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0xb40ddb48fb54bac7, 0x545081493f81ffb7 },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    device_tree_blob: *anyopaque,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
