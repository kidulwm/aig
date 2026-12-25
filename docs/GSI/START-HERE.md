# START HERE — heard of GSI → running something, in ten minutes

Every command on this page was run on 2026-12-26 01:2x on the workstation, and the outputs quoted are
what came back. Nothing here is aspirational.

## 0. Get the compiler

There is exactly one compiler, and it is not the `zig` on your PATH:

    ~/dev/AIG/aig/kig-out/bin/kig version
    # 0.17.1-dev.34+939515b9d

On this machine `/usr/local/bin/zig` is 0.17.0 and is NOT ours. `zig` moving under the fleet is how a
three-day outage happened (W21-CAIRO: `std.posix.getenv` and `@cImport` vanished from a dev tree and
nothing said so). So: kig, or nothing.

If `kig-out/bin/kig` is missing, it is built once from the seed and then never again in a hurry — see
`BUILD.md` §"Building the compiler" and `TRAPS.md` §"LLVM".

## 1. A project is two files

    hello/
      build.gsi
      src/main.gsi

`build.gsi`:

```zig
// SPDX-License-Identifier: GPL-3.0-or-later
const std = @import("std");

pub fn build(b: *std.Build) void {
    if (!@hasDecl(std, "k")) @panic("build refused: not Kig");
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const exe = b.addExecutable(.{
        .name = "hello",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.gsi"),
            .target = target,
            .optimize = optimize,
        }),
    });
    b.installArtifact(exe);

    const run = b.step("run", "build it and run it");
    run.dependOn(&b.addRunArtifact(exe).step);
}
```

`src/main.gsi`:

```zig
const std = @import("std");

pub fn main() void {
    std.debug.print("GSI! hello from a {s} file\n", .{".gsi"});
}
```

Two things to notice, because they are the language:

1. line 5 of `build.gsi` is a **panic, not a comment** — `if (!@hasDecl(std, "k")) @panic(...)`. Kig
   carries `std.k`; upstream Zig does not, so "no k" is a reliable "this is not Kig". A build that
   cannot be reproduced must not be produced.
2. the source is `src/main.gsi` and the body is plain Zig. The mark is the only new thing.

## 2. Build it

    cd hello
    ~/dev/AIG/aig/kig-out/bin/kig build -Doptimize=ReleaseSafe
    # rc 0, artefact at kig-out/bin/hello

    ~/dev/AIG/aig/kig-out/bin/kig build run
    # GSI! hello from a .gsi file

    ./kig-out/bin/hello
    # GSI! hello from a .gsi file

`-Doptimize=ReleaseSafe` is not optional for anything deployed: a bare `kig build` is Debug, which is
bigger, slower and has different failure modes. Everything the house ships is ReleaseSafe.

## 3. Watch both walls stop the wrong compiler

Run the `zig` on PATH in your GSI tree:

    /usr/local/bin/zig build -Doptimize=ReleaseSafe
    # error: no build.zig file found, in the current directory or any parent directories

That is wall one: upstream does not know the word `build.gsi`. Now fool it:

    cp build.gsi build.zig && /usr/local/bin/zig build
    # panic: build refused: not Kig
    #   build.zig:5:30: if (!@hasDecl(std, "k")) @panic("build refused: not Kig");

Wall two: the script itself refuses. Both were run tonight; both printed exactly that.

## 4. Where to go next

- writing real code (imports, modules, C shims, tests, the `std.k` namespace): `LANGUAGE.md`
- what a `build.gsi` can do, and the four traps that cost people days: `BUILD.md`, `TRAPS.md`
- adding a program to the actual desktop instead of a scratch dir: `BUILDING-ON-IT.md`
- the words everyone else uses: `GLOSSARY.md`

## 5. The one habit that saves a day

When something a Zig program should have is "missing", check which compiler you used before you
rewrite code:

    which kig; ~/dev/AIG/aig/kig-out/bin/kig version

A missing std API is a TOOLCHAIN event in this house, not a code problem. That single check is written
in the law because it has cost real days.
