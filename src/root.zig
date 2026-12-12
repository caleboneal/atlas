//! ## [Limine boot protocol](https://github.com/limine-bootloader/limine-protocol/blob/trunk/PROTOCOL.md) bindings
//!
//! ### General Notes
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
    id: [4]u64 = bootloader_info_request_id,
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

pub const executable_cmdline_request_id: [4]u64 = common_magic ++ .{
    0x4b161536e598651e,
    0xb390ad4a2f1f303a,
};

pub const ExecutableCmdlineRequest = extern struct {
    id: [4]u64 = executable_cmdline_request_id,
    revision: u64,
    response: ?*ExecutableCmdlineResponse,

    pub fn getResponse(self: *const volatile ExecutableCmdlineRequest) ?*ExecutableCmdlineResponse {
        return self.response;
    }
};

pub const ExecutableCmdlineResponse = extern struct {
    revision: u64,
    cmdline: [*:0]u8,
};

pub const firmware_type_request_id: [4]u64 = common_magic ++ .{
    0x8c2f75d90bef28a8,
    0x7045a4688eac00c3,
};

pub const FirmwareTypeRequest = extern struct {
    id: [4]u64 = firmware_type_request_id,
    revision: u64,
    response: *FirmwareTypeResponse,

    pub fn getResponse(self: *const volatile FirmwareTypeRequest) ?*FirmwareTypeResponse {
        return self.response;
    }
};

pub const FirmwareTypeResponse = extern struct {
    revision: u64,
    firmware_type: u64,
};

pub const firmware_type_x86bios = 0;
pub const firmware_type_efi32 = 1;
pub const firmware_type_efi64 = 2;
pub const firmware_type_sbi = 3;

pub const stack_size_request_id: [4]u64 = common_magic ++ .{
    0x224ef0460a8e8926,
    0xe1cb0fc25f46ea3d,
};

pub const StackSizeRequest = extern struct {
    id: [4]u64 = stack_size_request_id,
    revision: u64,
    response: ?*StackSizeResponse,
    /// Requested stack size in bytes
    stack_size: u64,

    pub fn getResponse(self: *const volatile StackSizeRequest) ?*StackSizeResponse {
        return self.response;
    }
};

pub const StackSizeResponse = extern struct {
    revision: u64,
};

pub const hhdm_request_id: [4]u64 = common_magic ++ .{
    0x48dcf1cb8ad2b852,
    0x63984e959a98244b,
};

pub const HddmRequest = extern struct {
    id: [4]u64 = hhdm_request_id,
    revision: u64,
    response: ?*HddmResponse,

    pub fn getResponse(self: *const volatile HddmRequest) ?*HddmResponse {
        return self.response;
    }
};

pub const HddmResponse = extern struct {
    revision: u64,
    offset: u64,
};

pub const framebuffer_request_id: [4]u64 = common_magic ++ .{
    0x9d5827dcd881dd75,
    0xa3148604f6fab11b,
};

pub const FramebufferRequest = extern struct {
    id: [4]u64 = framebuffer_request_id,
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

pub const paging_mode_request_id: [4]u64 = common_magic ++ .{
    0x95c1a0edab0944cb,
    0xa4e5cb3842f7488a,
};

pub const PagingModeRequest = extern struct {
    id: [4]u64 = paging_mode_request_id,
    revision: u64,
    response: ?*PagingModeResponse,
    mode: u64,
    max_mode: u64,
    min_mode: u64,

    pub fn getResponse(self: *const volatile PagingModeRequest) ?*PagingModeResponse {
        return self.response;
    }
};

pub const PagingModeResponse = extern struct {
    revision: u64,
    mode: u64,
};

pub const paging_mode_x86_64_4lvl = 0;
pub const paging_mode_x86_64_5lvl = 1;

pub const paging_mode_x86_64_default = paging_mode_x86_64_4lvl;
pub const paging_mode_x86_64_min = paging_mode_x86_64_4lvl;

pub const paging_mode_aarch64_4lvl = 0;
pub const paging_mode_aarch64_5lvl = 1;

pub const paging_mode_aarch64_default = paging_mode_aarch64_4lvl;
pub const paging_mode_aarch64_min = paging_mode_aarch64_4lvl;

pub const paging_mode_riscv_sv39 = 0;
pub const paging_mode_riscv_sv48 = 1;
pub const paging_mode_riscv_sv57 = 2;

pub const paging_mode_riscv_default = paging_mode_riscv_sv48;
pub const paging_mode_riscv_min = paging_mode_riscv_sv39;

pub const paging_mode_loongarch_4lvl = 0;

pub const paging_mode_loongaarch_default = paging_mode_loongarch_4lvl;
pub const paging_mode_loongaarch_min = paging_mode_loongarch_4lvl;

pub const mp_request_id: [4]u64 = common_magic ++ .{
    0x95a67b819a1b857e,
    0xa0b61b723b6a73e0,
};

pub const request_x86_64_x2apic = (1 << 0);

/// On x86-64, if firmware has alread enabled x2APIC and bit 0 is clear, the bootloader will try to
/// disable x2APIC before handoff. If the MP request is present and x2APIC cannot be disabled, the
/// bootlaoder wil faile to boot the executable.
///
/// The presence of this request will prompt the bootloader to bootstrap the secondary processors.
/// This will not be done if this request is not present.
///
/// If this request is supported, even on single-processor systems, a response will be provided,
/// containing only the bootstrap processor's entry.
///
/// To release an application processor, initialise any data it must observe, including
/// `extra_argument`, then publish the entry point with an atomic store to `goto_address` using
/// release semantics or stronger. A sequentially consistent store is sufficient. The parked
/// processor observes this store with acquire semantics before jumping to the entry point.
///
/// The `reserved` and `reserved1` field of `MpInfo` are reserved for bootloader use. Executables
///  must not modify them; parked application processors use the `reserved` field internally,
/// including to hold the bootloader-provided stack pointer
pub const MpRequest = extern struct {
    id: [4]u64 = mp_request_id,
    revision: u64,
    response: ?*MpResponse,
    /// Bit 0: Enables x2APIC, if possible (x86-64 only)
    flags: u64,

    pub fn getResponse(self: *const volatile MpRequest) ?*MpResponse {
        return self.response;
    }
};

pub const MpResponse = switch (arch) {
    .x86_64 => extern struct {
        revision: u64,
        flags: u32,
        bsp_lapic_id: u32,
        cpu_count: u64,
        cpus: [*]*MpInfo,
    },
    .aarch64 => extern struct {
        revision: u64,
        flags: u64,
        bsp_mpidr: u64,
        cpu_count: u64,
        cpus: [*]*MpInfo,
    },
    .riscv64 => extern struct {
        revision: u64,
        flags: u64,
        bsp_hartid: u64,
        cpu_count: u64,
        cpus: [*]*MpInfo,
    },
    .loongarch64 => extern struct {
        revision: u64,
        flags: u64,
        bsp_phys_id: u64,
        cpu_count: u64,
        cpus: [*]*MpInfo,
    },
    else => unreachable,
};

pub const MpInfo = switch (arch) {
    .x86_64 => extern struct {
        processor_id: u32,
        lapic_id: u32,
        reserved: u64,
        goto_address: GotoAddress,
        extra_argument: u64,
    },
    .aarch64 => extern struct {
        processor_id: u32,
        reserved1: u32,
        mpidr: u64,
        reserved: u64,
        goto_address: GotoAddress,
        extra_argument: u64,
    },
    .riscv64 => extern struct {
        processor_id: u64,
        hartid: u64,
        reserved: u64,
        goto_address: GotoAddress,
        extra_argument: u64,
    },
    .loongarch64 => extern struct {
        processor_id: u64,
        phys_id: u64,
        reserved: u64,
        goto_address: GotoAddress,
        extra_argument: u64,
    },
    else => unreachable,
};

pub const GotoAddress = *const fn (*MpInfo) callconv(.c) void;

pub const riscv_bsp_hartid_request_id: [4]u64 = common_magic ++ .{
    0x1369359f025525f9,
    0x2ff2a56178391bb6,
};

pub const RiscvBspHartidRequest = extern struct {
    id: [4]u64 = riscv_bsp_hartid_request_id,
    revision: u64,
    response: ?*RiscvBspHartidResponse,

    pub fn getResponse(self: *const volatile RiscvBspHartidRequest) ?*RiscvBspHartidResponse {
        return self.response;
    }
};

pub const RiscvBspHartidResponse = extern struct {
    revision: u64,
    bsp_hartid: u64,
};

pub const memmap_request_id: [4]u64 = common_magic ++ .{
    0x67cf3d9d378a806f,
    0xe304acdfc50c3c62,
};

pub const MemmapRequest = extern struct {
    id: [4]u64 = memmap_request_id,
    revision: u64,
    response: ?*MemmapResponse,

    pub fn getResponse(self: *const volatile MemmapRequest) ?*MemmapResponse {
        return self.response;
    }
};

pub const MemmapResponse = extern struct {
    revision: u64,
    entry_count: u64,
    entries: [*]*MemmapEntry,
};

pub const memmap_usable = 0;
pub const memmap_reserved = 1;
pub const memmap_acpi_reclaimable = 2;
pub const memmap_acpi_nvs = 3;
pub const memmap_bad_memory = 4;
pub const memmap_bootloader_reclaimable = 5;
pub const memmap_executable_and_modules = 6;
pub const memmap_framebuffer = 7;
pub const memap_reserved_mapped = 8;

pub const MemmapEntry = extern struct {
    base: u64,
    length: u64,
    type: u64,
};

pub const entry_point_request_id: [4]u64 = common_magic ++ .{
    0x13d86c035a1cd3e1,
    0x2b0caa89d8f3026a,
};

pub const EntryPoint = *const fn () callconv(.c) void;

pub const EntryPointRequest = extern struct {
    id: [4]u64 = entry_point_request_id,
    revision: u64,
    response: ?*EntryPointResponse,
    entry: EntryPoint,

    pub fn getResponse(self: *const volatile EntryPointRequest) ?*EntryPointResponse {
        return self.response;
    }
};

pub const EntryPointResponse = extern struct {
    revision: u64,
};

pub const executable_file_request_id: [4]u64 = common_magic ++ .{
    0xad97e90e83f1ed67,
    0x31eb5d1c5ff23b69,
};

pub const ExecutableFileRequest = extern struct {
    id: [4]u64 = executable_file_request_id,
    revision: u64,
    response: ?*ExecutableFileResponse,

    pub fn getResponse(self: *const volatile ExecutableFileRequest) ?*ExecutableFileResponse {
        return self.response;
    }
};

pub const ExecutableFileResponse = extern struct {
    revision: u64,
    executable_file: *File,
};

pub const module_request_id: [4]u64 = common_magic ++ .{
    0x3e7e279702be32af,
    0xca1c4f3bd1280cee,
};

pub const internal_module_required = 1 << 0;
pub const internal_module_compressed = 1 << 1;

pub const InternalModule = extern struct {
    path: [*:0]u8,
    string: [*:0]u8,
    flags: u64,
};

pub const ModuleRequest = extern struct {
    id: [4]u64 = module_request_id,
    revision: u64,
    response: ?*ModuleResponse,

    pub fn getResponse(self: *const volatile ModuleRequest) ?*ModuleResponse {
        return self.response;
    }
};

pub const ModuleResponse = extern struct {
    revision: u64,
    module_count: u64,
    modules: [*]*File,
};

pub const rsdp_request_id: [4]u64 = common_magic ++ .{
    0xc5e77b6b397e7b43,
    0x27637845accdcf3c,
};

pub const RsdpRequest = extern struct {
    id: [4]u64 = rsdp_request_id,
    revision: u64,
    response: ?*RsdpResponse,

    pub fn getResponse(self: *const volatile RsdpRequest) ?*RsdpResponse {
        return self.response;
    }
};

pub const RsdpResponse = extern struct {
    revision: u64,
    address: *anyopaque,
};

pub const smbios_request_id: [4]u64 = common_magic ++ .{
    0x9e9046f11e095391,
    0xaa4a520fefbde5ee,
};

pub const SmbiosRequest = extern struct {
    id: [4]u64 = smbios_request_id,
    revision: u64,
    response: ?*SmbiosResponse,

    pub fn getResponse(self: *const volatile SmbiosRequest) ?*SmbiosResponse {
        return self.response;
    }
};

pub const SmbiosResponse = extern struct {
    revision: u64,
    entry_32: *anyopaque,
    entry_64: *anyopaque,
};

pub const efi_system_table_request_id: [4]u64 = common_magic ++ .{
    0x5ceba5163eaaf6d6,
    0x0a6981610cf65fcc,
};

pub const EfiSystemTableRequest = extern struct {
    id: [4]u64 = efi_system_table_request_id,
    revision: u64,
    response: ?*EfiSystemTableResponse,

    pub fn getResponse(self: *const volatile EfiSystemTableRequest) ?*EfiSystemTableResponse {
        return self.response;
    }
};

pub const EfiSystemTableResponse = extern struct {
    revision: u64,
    address: *anyopaque,
};

pub const tpm_event_log_request_id: [4]u64 = common_magic ++ .{
    0x98e094fc7e76e979,
    0xee8d8775c54e1d1f,
};

pub const TpmEventLogRequest = extern struct {
    id: [4]u64 = tpm_event_log_request_id,
    revision: u64,
    response: ?*TpmEventLogResponse,

    pub fn getResponse(self: *const volatile TpmEventLogRequest) ?*TpmEventLogResponse {
        return self.response;
    }
};

pub const TpmEventLogResponse = extern struct {
    revision: u64,
    format: u64,
    size: u64,
    address: *anyopaque,
};

pub const tpm_event_log_format_tcg_1_2 = 1;
pub const tpm_event_log_format_tcg_2 = 2;

pub const efi_memmap_request_id: [4]u64 = common_magic ++ .{
    0x7df62a431d6872d5,
    0xa4fcdfb3e57306c8,
};

pub const EfiMemapRequest = extern struct {
    id: [4]u64 = efi_memmap_request_id,
    revision: u64,
    response: ?*EfiMemapResponse,

    pub fn getResponse(self: *const volatile EfiMemapRequest) ?*EfiMemapResponse {
        return self.response;
    }
};

pub const EfiMemapResponse = extern struct {
    revision: u64,
    memmap: *anyopaque,
    memmap_size: u64,
    desc_size: u64,
    desc_version: u64,
};

pub const date_at_boot_request_id: [4]u64 = common_magic ++ .{
    0x502746e184c088aa,
    0xfbc5ec83e6327893,
};

pub const DateAtBootRequest = extern struct {
    id: [4]u64 = date_at_boot_request_id,
    revision: u64,
    response: ?*DateAtBootResponse,

    pub fn getResponse(self: *const volatile DateAtBootRequest) ?*DateAtBootResponse {
        return self.response;
    }
};

pub const DateAtBootResponse = extern struct {
    revision: u64,
    /// The UNIX timestamp, in seconds, taken from the system RTC, representing the date and time
    /// of boot.
    timestamp: i64,
};

pub const executable_address_request_id: [4]u64 = common_magic ++ .{
    0x71ba76863cc55f63,
    0xb2644a48c516a487,
};

pub const ExecutableAddressRequest = extern struct {
    id: [4]u64 = executable_address_request_id,
    revision: u64,
    response: ?*ExecutableAddressResponse,

    pub fn getResponse(self: *const volatile ExecutableAddressRequest) ?*ExecutableAddressResponse {
        return self.response;
    }
};

pub const ExecutableAddressResponse = extern struct {
    revision: u64,
    physical_base: u64,
    virtual_base: u64,
};

pub const device_tree_blob_request_id: [4]u64 = common_magic ++ .{
    0xb40ddb48fb54bac7,
    0x545081493f81ffb7,
};

pub const DeviceTreeBlobRequest = extern struct {
    id: [4]u64 = device_tree_blob_request_id,
    revision: u64,
    response: ?*DeviceTreeBlobResponse,

    pub fn getResponse(self: *const volatile DeviceTreeBlobRequest) ?*DeviceTreeBlobResponse {
        return self.response;
    }
};

pub const DeviceTreeBlobResponse = extern struct {
    revision: u64,
    device_tree_blob: *anyopaque,
};

pub const bootloader_performance_request_id: [4]u64 = common_magic ++ .{
    0x6b50ad9bf36d13ad,
    0xdc4c7e88fc759e17,
};

pub const BootloaderPerformanceRequest = extern struct {
    id: [4]u64 = bootloader_performance_request_id,
    revision: u64,
    response: ?*BootloaderPerformanceResponse,

    pub fn getResponse(
        self: *const volatile BootloaderPerformanceRequest,
    ) ?*BootloaderPerformanceResponse {
        return self.response;
    }
};

pub const BootloaderPerformanceResponse = extern struct {
    revision: u64,
    reset_usec: u64,
    init_usec: u64,
    exec_usec: u64,
};

pub const x86_64_keep_iommu_request_id: [4]u64 = common_magic ++ .{
    0x8ebaabe51f490179,
    0x2aa86a59ffb4ab0f,
};

pub const X86_64KeepIommuRequest = extern struct {
    id: [4]u64 = x86_64_keep_iommu_request_id,
    revision: u64,
    response: ?*X86_64KeepIommuResponse,

    pub fn getResponse(self: *const volatile X86_64KeepIommuRequest) ?*X86_64KeepIommuResponse {
        return self.response;
    }
};

pub const X86_64KeepIommuResponse = extern struct {
    revision: u64,
};

pub const tsc_frequency_request_id: [4]u64 = common_magic ++ .{
    0x10f2ee1d87d195e4,
    0xf747a2b78f6ddb31,
};

pub const TscFrequencyRequest = extern struct {
    id: [4]u64 = tsc_frequency_request_id,
    revision: u64,
    response: ?*TscFrequencyResponse,

    pub fn getResponse(self: *const volatile TscFrequencyRequest) ?*TscFrequencyResponse {
        return self.response;
    }
};

pub const TscFrequencyResponse = extern struct {
    revision: u64,
    frequency: u64,
};

pub const flanterm_fb_init_params_request_id: [4]u64 = common_magic ++ .{
    0x3259399fe7c5f126,
    0xe01c1c8c5db9d1a9,
};

pub const FlantermFbInitParamsRequest = extern struct {
    id: [4]u64 = flanterm_fb_init_params_request_id,
    revision: u64,
    response: ?*FlantermFbInitParamsResponse,

    pub fn getResponse(
        self: *const volatile FlantermFbInitParamsResponse,
    ) ?*FlantermFbInitParamsRequest {
        return self.response;
    }
};

pub const FlantermFbInitParamsResponse = extern struct {
    revision: u64,
    entry_count: u64,
    entires: [*]*FlantermFbInitParams,
};

pub const flanterm_fb_rotate_0 = 0;
pub const flanterm_fb_rotate_90 = 1;
pub const flanterm_fb_rotate_180 = 2;
pub const flanterm_fb_rotate_270 = 3;

pub const FlantermFbInitParams = extern struct {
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
    rotation: u64,
};

pub const entropy_request_id: [4]u64 = common_magic ++ .{
    0x65ea80255d5682c5,
    0x9117240723f493eb,
};

pub const EntropyRequest = extern struct {
    id: [4]u64 = entropy_request_id,
    revision: u64,
    response: ?*EntropyResponse,
    value_count: u64,

    pub fn getResponse(self: *const volatile EntropyRequest) ?*EntropyResponse {
        return self.response;
    }
};

pub const EntropyResponse = extern struct {
    revision: u64,
    value_count: u64,
    values: [*]u64,
};

pub const Uuid = extern struct { a: u32, b: u16, c: u16, d: [8]u8 };

pub const media_type_generic = 0;
pub const media_type_optical = 1;
pub const media_type_tftp = 2;

pub const File = extern struct {
    revision: u64,
    address: *u64,
    size: u64,
    path: [*:0]u8,
    string: [*:0]u8,
    media_type: u32,
    unused: u32,
    tftp_ipv4: [4]u8,
    tftp_port: u32,
    partition_index: u32,
    mbr_disk_id: u32,
    gpt_disk_uuid: Uuid,
    gpt_part_uuid: Uuid,
    part_uuid: Uuid,
};

const arch = switch (builtin.target.cpu.arch) {
    .x86_64, .aarch64, .riscv64, .loongarch64 => |supported| supported,
    else => @compileError("Architecture not supported by limine boot protocl"),
};

const builtin = @import("builtin");
const std = @import("std");

test {
    std.testing.refAllDecls(@This());
}
