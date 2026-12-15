pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x98e094fc7e76e979, 0xee8d8775c54e1d1f },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    format: Format,
    size: u64,
    address: *anyopaque,
};

pub const Format = enum(u64) {
    tcg_1_2 = 1,
    tcg_2 = 2,
    _,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
