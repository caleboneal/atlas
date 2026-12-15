/// On x86-64, if firmware has already enabled x2APIC and bit 0 is clear, the bootloader will try to
/// disable x2APIC before handoff. If the MP request is present and x2APIC cannot be disabled, the
/// bootloader will fail to boot the executable.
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
/// The `reserved` and `reserved1` fields of `Info` are reserved for bootloader use. Executables
/// must not modify them; parked application processors use the `reserved` field internally,
/// including to hold the bootloader-provided stack pointer.
pub const Request = extern struct {
    id: [4]u64 = common_magic ++ .{ 0x95a67b819a1b857e, 0xa0b61b723b6a73e0 },
    revision: u64 = 0,
    response: ?*Response = null,
    /// Bit 0: Enables x2APIC, if possible (x86-64 only)
    flags: u64 = 0,

    pub fn getResponse(self: *const volatile Request) ?*const volatile Response {
        return request.response(self);
    }
};

pub const request_x86_64_x2apic = (1 << 0);
pub const response_x86_64_x2apic = (1 << 0);

pub const Response = switch (arch) {
    .x86_64 => extern struct {
        revision: u64,
        flags: u32,
        bsp_lapic_id: u32,
        cpu_count: u64,
        cpus: [*]*Info,

        pub fn getCpus(self: *const @This()) []*Info {
            return request.slice(*Info, self.cpus, self.cpu_count);
        }
    },
    .aarch64 => extern struct {
        revision: u64,
        flags: u64,
        bsp_mpidr: u64,
        cpu_count: u64,
        cpus: [*]*Info,

        pub fn getCpus(self: *const @This()) []*Info {
            return request.slice(*Info, self.cpus, self.cpu_count);
        }
    },
    .riscv64 => extern struct {
        revision: u64,
        flags: u64,
        bsp_hartid: u64,
        cpu_count: u64,
        cpus: [*]*Info,

        pub fn getCpus(self: *const @This()) []*Info {
            return request.slice(*Info, self.cpus, self.cpu_count);
        }
    },
    .loongarch64 => extern struct {
        revision: u64,
        flags: u64,
        bsp_phys_id: u64,
        cpu_count: u64,
        cpus: [*]*Info,

        pub fn getCpus(self: *const @This()) []*Info {
            return request.slice(*Info, self.cpus, self.cpu_count);
        }
    },
    else => unreachable,
};

pub const Info = switch (arch) {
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

/// Initially NULL; the executable publishes an entry point with an atomic store.
pub const GotoAddress = ?*const fn (*Info) callconv(.c) void;

const arch = switch (@import("builtin").target.cpu.arch) {
    .x86_64, .aarch64, .riscv64, .loongarch64 => |supported| supported,
    else => @compileError("Architecture not supported by limine boot protocol"),
};

const common_magic = @import("BaseRevision.zig").common_magic;
const request = @import("../request.zig");
