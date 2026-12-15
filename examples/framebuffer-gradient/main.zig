const std = @import("std");
const atlas = @import("atlas");

export var limine_requests_start: atlas.RequestsStartMarker linksection(".limine_requests_start") = .{};
export var limine_requests_end: atlas.RequestsEndMarker linksection(".limine_requests_end") = .{};

export var base_revision: atlas.BaseRevision linksection(".limine_requests") = .init(3);
export var framebuffer_request: atlas.Framebuffer.Request linksection(".limine_requests") = .{};

export fn _start() noreturn {
    if (!base_revision.isSupported()) hang();

    const response = framebuffer_request.getResponse() orelse hang();

    if (response.framebuffer_count < 1) hang();

    for (response.getFramebuffers()) |framebuffer| {
        if (framebuffer.memory_model != .rgb or framebuffer.bpp != 32) {
            continue;
        }

        fb_pattern(framebuffer);
    }

    hang();
}

inline fn hang() noreturn {
    while (true) asm volatile ("cli; hlt");
}

fn fb_channel(value: u8, mask_size: u8, mask_shift: u8) u32 {
    const max: u64 = (@as(u64, 1) << @truncate(mask_size)) - 1;
    return @intCast((value * max / 255) << @truncate(mask_shift));
}

fn fb_pixel(fb: *atlas.Framebuffer.Framebuffer, red: u8, green: u8, blue: u8) u32 {
    const red_mask = fb_channel(red, fb.red_mask_size, fb.red_mask_shift);
    const green_mask = fb_channel(green, fb.green_mask_size, fb.green_mask_shift);
    const blue_mask = fb_channel(blue, fb.blue_mask_size, fb.blue_mask_shift);
    return red_mask | green_mask | blue_mask;
}

fn fb_pattern(fb: *atlas.Framebuffer.Framebuffer) void {
    const fb_ptr: [*]volatile u32 = @ptrCast(@alignCast(fb.address));
    for (0..fb.height) |y| {
        for (0..fb.width) |x| {
            const nX: u8 = @intCast(x * 255 / fb.width);
            const nY: u8 = @intCast(y * 255 / fb.height);
            fb_ptr[y * (fb.pitch / 4) + x] = fb_pixel(fb, 0, nY, nX);
        }
    }
}
