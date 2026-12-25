# BUILD — `build.gsi`, the artefacts, and what the runner actually does

## What the runner looks for

Verbatim from the compiler (`lib/compiler/Maker.zig`):

    fatal("no build.gsi, build.kig, build.aig or build.zig found, in the current directory or any
           parent directories")

So `build.gsi` is the house word, and the three older marks still resolve — a tree swept by an earlier
name keeps building. It searches upward, which is why a stray `build.gsi` in a parent directory can make
a subdirectory build as part of something you did not intend.

## The guard, and why it is line 5

```zig
pub fn build(b: *std.Build) void {
    if (!@hasDecl(std, "k")) @panic("build refused: not Kig (see docs/law/KIG.md)");
```

Kig carries `std.k`; upstream Zig does not. The line is a **panic, not a comment**, because a comment
cannot stop a wrong compiler. A build that cannot be reproduced must not be produced.

## Anatomy of a house `build.gsi`

```zig
const std = @import("std");

pub fn build(b: *std.Build) void {
    if (!@hasDecl(std, "k")) @panic("build refused: not Kig");
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const exe = b.addExecutable(.{
        .name = "name",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.gsi"),
            .target = target,
            .optimize = optimize,
        }),
    });
    b.installArtifact(exe);                       // this is what puts it in the artefact dir

    const run = b.step("run", "build and run");
    run.dependOn(&b.addRunArtifact(exe).step);

    const t = b.addTest(.{ .name = "name-test", .root_module = <a module> });
    b.step("test", "the proof").dependOn(&b.addRunArtifact(t).step);
}
```

Rules the house follows:

- every binary the system runs is built with `-Doptimize=ReleaseSafe`;
- every repo with logic exposes a `test` step, and a change is not "made" until it is run;
- a C dependency arrives through `b.addTranslateC(...)` + `.link_libc = true`, never a hand-written
  binding that can drift;
- nothing is installed by hand into `/usr/local/bin` from a build tree until it is hash-compared with
  what the build produced (see `BUILDING-ON-IT.md` §Deploy).

## Profiles, and the one that ships

    kig build                          # Debug — bigger, slower, different failure modes
    kig build -Doptimize=ReleaseSafe   # THE profile. everything deployed is this.

A Debug binary on the drive looks plausible at 35–39 MB and is wrong. Verify the profile on the target,
not in your memory:

    sudo readelf -S /mnt/ksd/usr/local/bin/<binary> | grep -c '\.debug_'   # 0 means stripped of debug

## Artefacts: `kig-out/bin` today, `gsi-out` by law

Today a build installs into `kig-out/bin` and caches in `.kig-cache` — including builds made from
`.gsi` sources, because the *tool's* names are cut 2 of the rename (see `WHY.md` §"Why the tool still
says kig"). The law's target names are `gsi-out` and `.gsi-cache`.

**Gitignore both, today and after.** A build followed by `git add -A` commits the cache, which carries
absolute paths and lands in a public repo as a leak. Ensure the repo's `.gitignore` carries at least:

    .kig-cache/
    .gsi-cache/
    kig-out/
    gsi-out/
    zig-out/
    zig-pkg/

and check after every build-then-add: `git ls-files | grep -c 'kig-cache\|gsi-cache'` must be 0.

## Building the compiler itself

Rarely, and only with a seed that has LLVM compiled in. From `kidulgames/docs/law/KIG.md` §4:

    ZIG_GLOBAL_CACHE_DIR=$HOME/.cache/zig-seed ~/dev/tools/zig-0.17.0/zig build \
      -Denable-llvm -Dconfig_h=build-llvm/config.h -Doptimize=ReleaseSafe -Dno-langref=true -j$(nproc)

~20 minutes on 16 cores. Keep the previous binary beside it (`kig-out/bin/kig.aro-only-<date>`) until
the new one passes the C probe in `TRAPS.md`, because an aro-only build of the compiler cannot compile C
at all and the compositor is full of C shims.

## Proving a build is the build

    ~/dev/AIG/aig/kig-out/bin/kig build -Doptimize=ReleaseSafe --summary all
    sha256sum kig-out/bin/<name>          # compare with what is deployed, not with a memory of it

A hash is the only claim about bytes that survives a copy. Sizes are a rumour: two different builds of
the same source can differ by a handful of bytes and look identical in `ls -l`.
