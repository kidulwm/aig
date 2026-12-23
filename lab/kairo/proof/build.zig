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
    // Relative to this build root, so the tree carries no absolute home path (a published repo must not
    // name an account). Override with -Doracle=<prefix> when the oracle lives elsewhere.
    const ORACLE = b.option([]const u8, "oracle", "prefix of the vendored cairo/pixman oracle") orelse "../oracle/inst";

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
    exe.root_module.addObjectFile(b.path(b.fmt("{s}/lib/libcairo.a", .{ORACLE})));
    exe.root_module.addObjectFile(b.path(b.fmt("{s}/lib/libpixman-1.a", .{ORACLE})));
    b.installArtifact(exe);

    const run = b.addRunArtifact(exe);
    b.step("run", "the parity and speed proof").dependOn(&run.step);
}
