pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x8c2f75d90bef28a8, 0x7045a4688eac00c3 },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    firmware_type: FirmwareType,
};

pub const FirmwareType = enum(u64) {
    x86bios = 0,
    efi32 = 1,
    efi64 = 2,
    sbi = 3,
    _,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
