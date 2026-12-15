const std = @import("std");

pub fn build(b: *std.Build) void {
    const optimize = b.standardOptimizeOption(.{});

    const atlas = b.dependency("atlas", .{}).module("atlas");

    const limine_share = b.option(
        []const u8,
        "limine-share",
        "Path to Limine share directory",
    ) orelse
        b.graph.environ_map.get("LIMINE_SHARE") orelse {
        std.log.err("Set LIMINE_SHARE or pass -Dlimine-share=/path/to/share/limine", .{});
        std.process.exit(1);
    };

    const ovmf_code = b.option([]const u8, "ovmf-code", "Path to OVMF_CODE.fd") orelse
        b.graph.environ_map.get("OVMF_CODE");

    // Limine hands off with FP/SIMD disabled; keep codegen off SSE/AVX.
    const target = b.resolveTargetQuery(.{
        .cpu_arch = .x86_64,
        .os_tag = .freestanding,
        .abi = .none,
        .cpu_features_add = std.Target.x86.featureSet(&.{.soft_float}),
        .cpu_features_sub = std.Target.x86.featureSet(&.{ .mmx, .sse, .sse2, .avx, .avx2 }),
    });

    const kernel = b.addExecutable(.{
        .name = "framebuffer-gradient",
        .root_module = b.createModule(.{
            .root_source_file = b.path("main.zig"),
            .target = target,
            .optimize = optimize,
            .code_model = .kernel,
            .red_zone = false,
            .stack_check = false,
            .single_threaded = true,
            .imports = &.{
                .{ .name = "atlas", .module = atlas },
            },
        }),
        .use_llvm = true,
        .use_lld = true,
    });
    kernel.setLinkerScript(b.path("linker.ld"));
    kernel.entry = .{ .symbol_name = "_start" };
    b.installArtifact(kernel);

    // xorriso/limine write progress to stderr. Zig's Run step treats any captured
    // stderr as a diagnostic and prints "failed command:" even on success, so keep
    // those tools quiet unless they actually fail.
    const iso_cmd = b.addSystemCommand(&.{
        "sh",
        "-c",
        \\set -eu
        \\out="$1"
        \\kernel="$2"
        \\conf="$3"
        \\share="$4"
        \\workdir="$(mktemp -d)"
        \\trap 'rm -rf "$workdir"' EXIT
        \\mkdir -p "$workdir/boot/limine" "$workdir/EFI/BOOT"
        \\cp "$kernel" "$workdir/boot/nyx"
        \\cp "$conf" "$workdir/boot/limine/limine.conf"
        \\cp "$share/limine-bios.sys" "$share/limine-bios-cd.bin" "$share/limine-uefi-cd.bin" "$workdir/boot/limine/"
        \\cp "$share/BOOTX64.EFI" "$workdir/EFI/BOOT/"
        \\if [ -f "$share/BOOTIA32.EFI" ]; then cp "$share/BOOTIA32.EFI" "$workdir/EFI/BOOT/"; fi
        \\xorriso -as mkisofs -R -r -J -b boot/limine/limine-bios-cd.bin \
        \\  -no-emul-boot -boot-load-size 4 -boot-info-table -hfsplus \
        \\  -apm-block-size 2048 --efi-boot boot/limine/limine-uefi-cd.bin \
        \\  -efi-boot-part --efi-boot-image --protective-msdos-label \
        \\  "$workdir" -o "$out" >/dev/null 2>&1
        \\limine bios-install "$out" >/dev/null 2>&1
        ,
        "make-iso",
    });
    const iso = iso_cmd.addOutputFileArg("nyx.iso");
    iso_cmd.addFileArg(kernel.getEmittedBin());
    iso_cmd.addFileArg(b.path("limine.conf"));
    iso_cmd.addArg(limine_share);

    const install_iso = b.addInstallBinFile(iso, "nyx.iso");

    const iso_step = b.step("iso", "Build a Limine bootable ISO");
    iso_step.dependOn(&install_iso.step);

    const run_cmd = b.addSystemCommand(&.{
        "qemu-system-x86_64",
        "-M",
        "q35",
        "-m",
        "128M",
        "-display",
        "gtk",
        "-serial",
        "stdio",
        "-no-reboot",
    });
    run_cmd.stdio = .inherit;

    if (ovmf_code) |code_path| {
        run_cmd.addArgs(&.{
            "-drive",
            b.fmt("if=pflash,unit=0,format=raw,file={s},readonly=on", .{code_path}),
        });
    }

    run_cmd.addArg("-cdrom");
    run_cmd.addFileArg(iso);

    const run_step = b.step("run", "Build Limine ISO and boot it in QEMU");
    run_step.dependOn(&run_cmd.step);
}
