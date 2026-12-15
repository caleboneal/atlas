pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0xc5e77b6b397e7b43, 0x27637845accdcf3c },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    /// RSDP address. Physical for loaded base revision 3 only; HHDM virtual otherwise.
    address: *anyopaque,
};

/// `true` when the RSDP response `address` is physical for `loaded_base_revision`.
pub fn addressIsPhysical(loaded_base_revision: u64) bool {
    return loaded_base_revision == 3;
}

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
