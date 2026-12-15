pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x3259399fe7c5f126, 0xe01c1c8c5db9d1a9 },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    entry_count: u64,
    entries: [*]*Params,

    pub fn getEntries(self: *const Response) []*Params {
        return request.slice(*Params, self.entries, self.entry_count);
    }
};

pub const Rotation = enum(u64) {
    rotate_0 = 0,
    rotate_90 = 1,
    rotate_180 = 2,
    rotate_270 = 3,
    _,
};

pub const Params = extern struct {
    canvas: *u32,
    canvas_size: u64,
    ansi_colors: [8]u32,
    ansi_bright_colors: [8]u32,
    default_bg: u32,
    default_fg: u32,
    default_bg_bright: u32,
    default_fg_bright: u32,
    font: *anyopaque,
    font_width: u64,
    font_height: u64,
    font_spacing: u64,
    font_scale_x: u64,
    font_scale_y: u64,
    margin: u64,
    rotation: Rotation,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
