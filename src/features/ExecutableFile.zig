pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0xad97e90e83f1ed67, 0x31eb5d1c5ff23b69 },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    executable_file: *File,
};

const File = @import("File.zig").File;
const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
