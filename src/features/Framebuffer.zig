pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x9d5827dcd881dd75, 0xa3148604f6fab11b },
    revision: u64 = 0,
    response: ?*Response = null,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const Response = extern struct {
    revision: u64,
    /// How many framebuffers are present
    framebuffer_count: u64,
    framebuffers: [*]*Framebuffer,

    pub fn getFramebuffers(self: *const Response) []*Framebuffer {
        return request.slice(*Framebuffer, self.framebuffers, self.framebuffer_count);
    }
};

pub const MemoryModel = enum(u8) {
    rgb = 1,
    _,
};

pub const Rotation = enum(u64) {
    rotate_0 = 0,
    rotate_90 = 1,
    rotate_180 = 2,
    rotate_270 = 3,
    _,
};

pub const Framebuffer = extern struct {
    address: *anyopaque,
    width: u64,
    height: u64,
    pitch: u64,
    /// Bits per pixel
    bpp: u16,
    memory_model: MemoryModel,
    red_mask_size: u8,
    red_mask_shift: u8,
    green_mask_size: u8,
    green_mask_shift: u8,
    blue_mask_size: u8,
    blue_mask_shift: u8,
    unused: [7]u8,
    edid_size: u64,
    edid: ?*anyopaque,

    // Response revision 1
    mode_count: u64,
    modes: [*]*VideoMode,

    // Response revision 2
    upright_rotation: Rotation,

    /// Response revision 1+.
    pub fn getModes(self: *const Framebuffer) []*VideoMode {
        return request.slice(*VideoMode, self.modes, self.mode_count);
    }
};

pub const VideoMode = extern struct {
    pitch: u64,
    width: u64,
    height: u64,
    bpp: u16,
    memory_model: MemoryModel,
    red_mask_size: u8,
    red_mask_shift: u8,
    green_mask_size: u8,
    green_mask_shift: u8,
    blue_mask_size: u8,
    blue_mask_shift: u8,
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
