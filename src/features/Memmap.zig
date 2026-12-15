pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x67cf3d9d378a806f, 0xe304acdfc50c3c62 },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    entry_count: u64,
    entries: [*]*Entry,

    pub fn getEntries(self: *const Response) []*Entry {
        return request.slice(*Entry, self.entries, self.entry_count);
    }
};

pub const Type = enum(u64) {
    usable = 0,
    reserved = 1,
    acpi_reclaimable = 2,
    acpi_nvs = 3,
    bad_memory = 4,
    bootloader_reclaimable = 5,
    executable_and_modules = 6,
    framebuffer = 7,
    reserved_mapped = 8,
    _,
};

pub const Entry = extern struct {
    base: u64,
    length: u64,
    type: Type,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
