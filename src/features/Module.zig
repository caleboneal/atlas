pub const required = 1 << 0;
pub const compressed = 1 << 1;

pub const InternalModule = extern struct {
    path: [*:0]const u8,
    string: [*:0]const u8,
    flags: u64,
};

pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x3e7e279702be32af, 0xca1c4f3bd1280cee },
    revision: u64 = 0,
    response: ?*Response = null,

    // Request revision 1
    internal_module_count: u64 = 0,
    internal_modules: ?[*]*InternalModule = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    module_count: u64,
    modules: [*]*File,

    pub fn getModules(self: *const Response) []*File {
        return request.slice(*File, self.modules, self.module_count);
    }
};

const File = @import("File.zig").File;
const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
