pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x9e9046f11e095391, 0xaa4a520fefbde5ee },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    /// 32-bit SMBIOS entry point, or `null` if not present.
    /// Physical for loaded base revisions 3 and 4 only; HHDM virtual otherwise.
    entry_32: ?*anyopaque,
    /// 64-bit SMBIOS entry point, or `null` if not present.
    /// Physical for loaded base revisions 3 and 4 only; HHDM virtual otherwise.
    entry_64: ?*anyopaque,
};

/// `true` when SMBIOS entry point addresses are physical for `loaded_base_revision`.
pub fn addressIsPhysical(loaded_base_revision: u64) bool {
    return loaded_base_revision == 3 or loaded_base_revision == 4;
}

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
