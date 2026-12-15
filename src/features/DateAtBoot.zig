pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x502746e184c088aa, 0xfbc5ec83e6327893 },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    /// The UNIX timestamp, in seconds, taken from the system RTC, representing the date and time
    /// of boot.
    timestamp: i64,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
