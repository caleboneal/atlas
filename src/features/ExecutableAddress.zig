pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x71ba76863cc55f63, 0xb2644a48c516a487 },
    revision: u64,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*Response {
        return self.response;
    }
};

pub const Response = extern struct {
    revision: u64,
    physical_base: u64,
    virtual_base: u64,
};

const common_magic = @import("BaseRevision.zig").common_magic;
