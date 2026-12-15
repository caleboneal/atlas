pub const common_magic: [2]u64 = .{ 0xc7b1dd30df4c8b88, 0x0a82e883a194f07b };

/// Highest base revision specified by the protocol.
pub const latest: u64 = 6;

const magic0: u64 = 0xf9562b2d5c95a6c8;
const magic1: u64 = 0x6a7b384944536bdc;

/// Base revision tag: three `u64`s on an 8-byte aligned boundary.
///
/// Layout matches `LIMINE_BASE_REVISION(N)`:
/// 1. magic (`magic[0]`)
/// 2. magic / loaded revision (`magic[1]`) — bootloaders supporting base revision 3+
///    overwrite this with the base revision actually used to load the executable
/// 3. requested revision (`revision`) — set to 0 if the requested revision is supported
pub const BaseRevision = extern struct {
    magic: [2]u64 = .{ magic0, magic1 },
    revision: u64 = latest,

    pub fn init(revision: u64) BaseRevision {
        return .{ .revision = revision };
    }

    /// `true` when the bootloader supports the requested base revision
    /// (`LIMINE_BASE_REVISION_SUPPORTED`).
    pub fn isSupported(self: *const volatile BaseRevision) bool {
        return self.revision == 0;
    }

    /// `true` when `magic[1]` was overwritten with the loaded base revision
    /// (`LIMINE_LOADED_BASE_REVISION_VALID`). Only meaningful for bootloaders that
    /// support base revision 3 or greater.
    pub fn isLoadedRevisionValid(self: *const volatile BaseRevision) bool {
        return self.magic[1] != magic1;
    }

    /// Base revision the bootloader actually used (`LIMINE_LOADED_BASE_REVISION`).
    /// Only meaningful when `isLoadedRevisionValid` is `true`.
    pub fn loadedRevision(self: *const volatile BaseRevision) u64 {
        return self.magic[1];
    }
};

test "base revision helpers" {
    const std = @import("std");

    var tag: BaseRevision = .{ .revision = latest };
    try std.testing.expect(!tag.isSupported());
    try std.testing.expect(!tag.isLoadedRevisionValid());

    tag.revision = 0;
    tag.magic[1] = 5;
    try std.testing.expect(tag.isSupported());
    try std.testing.expect(tag.isLoadedRevisionValid());
    try std.testing.expectEqual(@as(u64, 5), tag.loadedRevision());
}
