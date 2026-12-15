pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x5ceba5163eaaf6d6, 0x0a6981610cf65fcc },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    /// EFI system table address. Physical for loaded base revisions 3 and 4 only;
    /// HHDM virtual otherwise.
    address: *anyopaque,
};

/// `true` when the EFI system table `address` is physical for `loaded_base_revision`.
pub fn addressIsPhysical(loaded_base_revision: u64) bool {
    return loaded_base_revision == 3 or loaded_base_revision == 4;
}

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
