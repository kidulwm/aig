const std = @import("std");

pub fn build(b: *std.Build) void {
    // THE KIG LAW, even in the lab: one compiler, ours, pinned.
    if (!@hasDecl(std, "k")) @panic("build refused: not Kig (see docs/law/toolchain.md)");

    const target = b.standardTargetOptions(.{});
    const optimize = b.option(std.builtin.Optimize, "optimize", "Optimization mode") orelse .fast;

    const c_mod = b.createModule(.{
        .root_source_file = b.path("cairo_min.kig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    // STAGE A: the oracle is OURS and pinned — cairo 1.18.6 + pixman 0.46.4 built static from the
    // release tarballs, image backend only. No system cairo, no libpng, no freetype, no fontconfig.
    const ORACLE = "/home/dad/dev/aig/lab/kairo/oracle/inst";

    const exe = b.addExecutable(.{
        .name = "proof",
        .root_module = b.createModule(.{
            .root_source_file = b.path("proof.kig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
            .imports = &.{.{ .name = "c", .module = c_mod }},
        }),
    });
    exe.root_module.linkSystemLibrary("c", .{});
    exe.root_module.linkSystemLibrary("m", .{});
    exe.root_module.addObjectFile(.{ .cwd_relative = ORACLE ++ "/lib/libcairo.a" });
    exe.root_module.addObjectFile(.{ .cwd_relative = ORACLE ++ "/lib/libpixman-1.a" });
    b.installArtifact(exe);

    const run = b.addRunArtifact(exe);
    b.step("run", "the parity and speed proof").dependOn(&run.step);
}
