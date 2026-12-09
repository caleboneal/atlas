//! Limine boot protocol bindings
//! https://github.com/limine-bootloader/limine-protocl/blob/trunk/PROTOCOL.md

pub const common_magic: [2]u64 = .{ 0xc7b1dd30df4c8b88, 0x0a82e883a194f07b };

pub const RequestsStartMarker = extern struct {
    marker: [4]u64 = .{
        0xf6b8f4b39de7d1ae,
        0xfab91a6940fcb9cf,
        0x785c6ed015d3e316,
        0x181e920a7852b9d9,
    },
};

pub const RequestsEndMarker = extern struct {
    marker: [2]u64 = .{ 0xadc0e0531bb10d03, 0x9572709f31764c62 },
};

pub const BaseRevision = extern struct {
    magic: [2]u64 = .{ 0xf9562b2d5c95a6c8, 0x6a7b384944536bdc },
    revision: u64,

    pub fn init(revision: u64) BaseRevision {
        return .{ .revision = revision };
    }

    /// After Limine processes the request, `revision` is set to 0 on success.
    pub fn isSupported(self: *const volatile BaseRevision) bool {
        return self.revision == 0;
    }
};

pub const bootloader_info_request_id: [4]u64 = common_magic ++ .{
    0xf55038d8e2a1202f,
    0x279426fcf5f59740,
};

pub const BootloaderInfoRequest = extern struct {
    id: [4]u64,
    revision: u64,
    response: ?*BootloaderInfoResponse = null,

    pub fn getResponse(self: *const volatile BootloaderInfoRequest) ?*BootloaderInfoResponse {
        return self.response;
    }
};

pub const BootloaderInfoResponse = extern struct {
    revision: u64,
    name: [*:0]u8,
    version: [*:0]u8,
};

pub const framebuffer_request_id: [4]u64 = common_magic ++ .{
    0x9d5827dcd881dd75,
    0xa3148604f6fab11b,
};

pub const FramebufferRequest = extern struct {
    id: [4]u64,
    revision: u64,
    response: ?*FramebufferResponse = null,

    pub fn getResponse(self: *const volatile FramebufferRequest) ?*FramebufferResponse {
        return self.response;
    }
};

pub const FramebufferResponse = extern struct {
    revision: u64,
    framebuffer_count: u64,
    framebuffers: [*]*Framebuffer,
};

pub const framebuffer_rgb = 1;
pub const framebuffer_rotate_0 = 0;
pub const framebuffer_rotate_90 = 1;
pub const framebuffer_rotate_180 = 2;
pub const framebuffer_rotate_270 = 3;

pub const Framebuffer = extern struct {
    address: *anyopaque,
    width: u64,
    height: u64,
    pitch: u64,
    /// Bits per pixel
    bpp: u16,
    memory_model: u8,
    red_mask_size: u8,
    red_mask_shift: u8,
    green_mask_size: u8,
    green_mask_shift: u8,
    blue_mask_size: u8,
    blue_mask_shift: u8,
    unused: [7]u8,
    edid_size: u64,
    edid: ?*anyopaque,

    // Response Revision 1
    mode_count: u64,
    modes: [*]*VideoMode,

    // Response Revision 2
    upright_rotation: u64,
};

pub const VideoMode = extern struct {
    pitch: u64,
    width: u64,
    height: u64,
    bpp: u16,
    memory_model: u8,
    red_mask_size: u8,
    red_mask_shift: u8,
    green_mask_size: u8,
    green_mask_shift: u8,
    blue_mask_size: u8,
    blue_mask_shift: u8,
};

test {
    std.testing.refAllDecls(@This());
}

const std = @import("std");
