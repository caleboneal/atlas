pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x4b161536e598651e, 0xb390ad4a2f1f303a },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    /// This is a pointer to the same memory as the `string` member of the `ExecutableFile`
    /// structure of the Executable File feature.
    cmdline: [*:0]u8,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
