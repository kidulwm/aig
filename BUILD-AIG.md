# Building aig

## Pin

- **Source**: official zig 0.16.0 release tarball
  (`https://ziglang.org/download/0.16.0/zig-0.16.0.tar.xz`,
  22,503,260 bytes)
- **Bootstrap compiler**: host `zig 0.16.0` (CachyOS package
  `zig-0.16.0-1.1`, cachyos-extra-v4). The release source is exactly the
  source the host binary claims to be, so host → fork is a congruent
  one-hop bootstrap. After the first aig build lands, aig builds aig.

## Why not master

First attempt pinned master@738d2be9 assuming it == 0.16.0. Wrong:
master had already rolled into 0.17.0-dev and its build.zig requires
stdlib newer than host 0.16.0 (`.Ignore` StdIo, 3-arg `openDir(io,…)`).
That bootstrap drift is precisely the failure mode aig exists to kill —
so the fork pins the RELEASE source, never a moving branch.

## Build status

**Works today**: pure-Zig targets. Bootstrap proven 2026-08-28: host zig
0.16.0 → this release source → zig 0.16.0 binary; KidulWM built with it
produced a binary byte-identical to the in-service host build.

**Gap**: C compilation. Plain `zig build` produces a compiler whose C
frontend is aro, and 0.16's aro refuses standalone `.c` objects
("aro does not support compiling C objects yet"). Everything with C
shims needs the LLVM backend: kimg_shim.c, kmedia_shim.c, all @cImport
cairo/wayland/BlueZ usage — i.e. most of the Kidul tree beyond the
compositor core.

**LLVM enablement path** (milestone aig 0.1.1): install cmake, run the
cmake configure against clang21 (`/usr/lib/llvm21`, LLVM 21.1.8 —
exact version zig 0.16 requires; system `llvm` 22.x is unusable), then
`zig build -Denable-llvm -Dconfig_h=<generated>`. cmake produces the
config.h that build.zig's addCmakeCfgOptionsToExe consumes. ~2h job,
queued for a fresh-session pass, not a 2am tack-on.

## Build

    ./patches/apply.sh        # aig layer on (idempotent)
    zig build -Doptimize=ReleaseSafe -j$(nproc)

Full compiler build: ~30-60 min on 16 cores / 62GB. Output:
`zig-out/bin/zig`, installed as `aig` downstream.

## Dogfood gate (before aig ships anywhere)

1. `zig-out/bin/zig version` reports 0.16.0 (+ aig suffix patch, later)
2. Full Kidul tree builds with the produced binary:
   KidulWM, kbrain, ksignals, kfiles, kbrowser, knetd
3. `zig build test` smoke on aig's own a/ namespace (once a/ grows tests)

## Laws

- Host zig is the bootstrap seed exactly once. After that, aig builds
  aig. If the seed is ever needed again, it's the CachyOS package —
  never a random dev tarball.
- Upstream pulls are deliberate, manual, and rare. `git fetch` of
  ziglang/zig into this repo is archaeology, not a merge invitation.
