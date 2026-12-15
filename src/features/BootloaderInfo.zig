pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0xf55038d8e2a1202f, 0x279426fcf5f59740 },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    name: [*:0]u8,
    version: [*:0]u8,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
