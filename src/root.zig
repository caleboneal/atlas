//! ## General Notes
//!
//! The "executable" is the kernel or otherwise the freestanding application being loaded by the
//! Limine boot protocol compliant bootloader.
//!
//! The Limine boot protocol does not enforce any specific executable binary format to use, though
//! ELF is strongly recommended.
//!
//! Only 64-bit, Little Endian machines are supported or will be supported in the future.
//!
//! All pointers are 64-bit wide. All non-NULL pointers point to the object with the Higher Half
//! Direct Map (HHDM) offset already added to them, unless otherwise noted.
//!
//! Unless explicitly specified otherwise, pointer fields in response structures, and elements of
//! pointer arrays returned in responses, are non-NULL.
//!
//! Strings passed in or returned by protocol structures are 0-terminated ASCII strings unless
//! otherwise noted.
//!
//! Bits in request flags fields not defined by this specification are reserved and must be set to
//! zero by executables. Bits in response flags fields not defined by this specification are
//! reserved and should be ignored by executables.
//!
//! All responses and associated data structures are placed in bootloader-reclaimable memory
//! regions.
//!
//! The ABIs the Limine protocol uses and expects the executable to comply with are as follows:
//!
//!  -  x86-64: System V ABI without FP/SIMD
//!  -  aarch64: AAPCS64 without FP/SIMD
//!  -  riscv64: LP64 (soft-float)
//!  -  loongarch64: LP64S (soft-float)
//!
//! The executable can internally use FP/SIMD, but when interfacing with the Limine boot protocol,
//! the above are the expected ABIs.
//!
//! ## Placing requests
//!
//! Requests, markers, and the base revision tag must be 8-byte aligned in the loaded image.
//! Export them into the conventional Limine linker sections so the bootloader can find them:
//!
//! ```zig
//! export var limine_requests_start: atlas.RequestsStartMarker align(8) linksection(atlas.requests_start_section) = .{};
//! export var limine_requests_end: atlas.RequestsEndMarker align(8) linksection(atlas.requests_end_section) = .{};
//! export var base_revision: atlas.BaseRevision align(8) linksection(atlas.requests_section) = .init(atlas.latest_base_revision);
//! export var memmap_request: atlas.Memmap.Request align(8) linksection(atlas.requests_section) = .{};
//! ```
//!
//! Your linker script should `KEEP` these sections (commonly `.limine_requests_start`,
//! `.limine_requests`, `.limine_requests_end`). Declare requests as `export var` (or otherwise
//! referenced) so they are not discarded. Use `getResponse` (or otherwise volatile-load the
//! request's `response` field) — the bootloader writes that pointer before transferring control.

/// Linker section for Limine requests and the base revision tag.
pub const requests_section = ".limine_requests";
/// Linker section for the requests start delimiter.
pub const requests_start_section = ".limine_requests_start";
/// Linker section for the requests end delimiter.
pub const requests_end_section = ".limine_requests_end";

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

const base_revision = @import("features/BaseRevision.zig");
pub const common_magic = base_revision.common_magic;
pub const BaseRevision = base_revision.BaseRevision;
/// Highest base revision specified by the protocol.
pub const latest_base_revision = base_revision.latest;

pub const request = @import("request.zig");

pub const BootloaderInfo = @import("features/BootloaderInfo.zig");
pub const ExecutableCmdline = @import("features/ExecutableCmdline.zig");
pub const FirmwareType = @import("features/FirmwareType.zig");
pub const StackSize = @import("features/StackSize.zig");
pub const Hhdm = @import("features/HHdm.zig");
pub const Framebuffer = @import("features/Framebuffer.zig");
pub const PagingMode = @import("features/PagingMode.zig");
pub const Mp = @import("features/Mp.zig");
pub const RiscvBspHartid = @import("features/RiscvBspHartid.zig");
pub const Memmap = @import("features/Memmap.zig");
pub const EntryPoint = @import("features/EntryPoint.zig");
pub const File = @import("features/File.zig");
pub const ExecutableFile = @import("features/ExecutableFile.zig");
pub const Module = @import("features/Module.zig");
pub const Rsdp = @import("features/Rsdp.zig");
pub const Smbios = @import("features/Smbios.zig");
pub const EfiSystemTable = @import("features/EfiSystemTable.zig");
pub const TpmEventLog = @import("features/TpmEventLog.zig");
pub const EfiMemmap = @import("features/EfiMemmap.zig");
pub const DateAtBoot = @import("features/DateAtBoot.zig");
pub const ExecutableAddress = @import("features/ExecutableAddress.zig");
pub const DeviceTreeBlob = @import("features/DeviceTreeBlob.zig");
pub const BootloaderPerformance = @import("features/BootloaderPerformance.zig");
pub const X86_64KeepIommu = @import("features/X86_64KeepIommu.zig");
pub const TscFrequency = @import("features/TscFrequency.zig");
pub const FlantermFbInitParams = @import("features/FlantermFbInitParams.zig");
pub const Entropy = @import("features/Entropy.zig");

comptime {
    _ = switch (@import("builtin").target.cpu.arch) {
        .x86_64, .aarch64, .riscv64, .loongarch64 => {},
        else => @compileError("Architecture not supported by limine boot protocol"),
    };
}

const std = @import("std");

test {
    std.testing.refAllDecls(@This());
    inline for (.{
        base_revision,
        BootloaderInfo,
        ExecutableCmdline,
        FirmwareType,
        StackSize,
        Hhdm,
        Framebuffer,
        PagingMode,
        Mp,
        RiscvBspHartid,
        Memmap,
        EntryPoint,
        File,
        ExecutableFile,
        Module,
        Rsdp,
        Smbios,
        EfiSystemTable,
        TpmEventLog,
        EfiMemmap,
        DateAtBoot,
        ExecutableAddress,
        DeviceTreeBlob,
        BootloaderPerformance,
        X86_64KeepIommu,
        TscFrequency,
        FlantermFbInitParams,
        Entropy,
    }) |feature| {
        std.testing.refAllDecls(feature);
    }
}
