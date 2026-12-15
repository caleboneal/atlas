pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x65ea80255d5682c5, 0x9117240723f493eb },
    revision: u64,
    response: ?*Response = null,
    value_count: u64,

    pub fn getResponse(self: *const volatile Request) ?*Response {
        return self.response;
    }
};

pub const Response = extern struct {
    revision: u64,
    value_count: u64,
    values: [*]u64,
};

const common_magic = @import("BaseRevision.zig").common_magic;
