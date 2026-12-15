pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x8ebaabe51f490179, 0x2aa86a59ffb4ab0f },
    revision: u64,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*Response {
        return self.response;
    }
};

pub const Response = extern struct {
    revision: u64,
};

const common_magic = @import("BaseRevision.zig").common_magic;
