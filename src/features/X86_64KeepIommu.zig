pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x8ebaabe51f490179, 0x2aa86a59ffb4ab0f },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
