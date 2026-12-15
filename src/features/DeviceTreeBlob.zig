pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0xb40ddb48fb54bac7, 0x545081493f81ffb7 },
    revision: u64,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*Response {
        return self.response;
    }
};

pub const Response = extern struct {
    revision: u64,
    device_tree_blob: *anyopaque,
};

const common_magic = @import("BaseRevision.zig").common_magic;
