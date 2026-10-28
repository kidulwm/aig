# Building aig

## Pin

- **Pinned base**: Zig 0.17.0 RELEASE source (git tag `0.17.0`, commit
  `afee4225358129f909e01dfaed265dca0977befe` = "Release 0.17.0").
  Re-based 2026-10-28 from the 0.16.0 fork. Never a moving branch.
- **Bootstrap compiler**: host `zig 0.17.0` — the official, sha-verified
  release binary at `/usr/local/bin/zig` (symlink to
  `/home/dad/dev/tools/zig-0.17.0/zig`, sha `7c61539a…`). Pacman's
  `/usr/bin/zig` (0.16.0) is UNTOUCHED; revert the swap with
  `rm /usr/local/bin/zig`. The release source is exactly what the host
  binary claims to be, so host → fork is a congruent one-hop bootstrap.
  After aig builds once, aig builds aig.

## Why not master

First attempt (0.16.0 era) pinned master@738d2be9 assuming it == 0.16.0.
Wrong: master had already rolled into 0.17.0-dev and its build.zig
required a stdlib newer than host 0.16.0 (`.Ignore` StdIo, 3-arg
`openDir(io,…)`). That bootstrap drift is precisely the failure mode aig
exists to kill — so the fork pins the RELEASE tag, never a moving branch.

## Version (fork guard)

0.17.1. Zig refuses to build a fork whose version is not greater than the
tagged ancestor, so the guard bumps BOTH `CMakeLists.txt`
(`ZIG_VERSION_PATCH` → 1) and `build.zig` (`zig_version` → 0.17.1).
Binary reports `0.17.1-dev.3+55c57cb4f`.

## Patch series

`./patches/SERIES` (applied idempotently by `apply.sh`):

- **ACTIVE (0.17.0)**:
  - `0001-std-expose-a-namespace.patch` — `lib/std/std.zig`:
    `pub const a = @import("a/a.zig");` (the `a.fs`, `a.img`, … stdlib).
- **OBSOLETE (0.16.0-only — archived, NOT applied to 0.17.0)**:
  - `0002-default-lld-x86_64-glibc-sframe.patch` — 0.17's rewritten
    self-hosted ELF linker links glibc >= 2.39 `.sframe` clean (verified
    glibc 2.44, `build-exe -lc` exit 0). No workaround needed.
  - `0003`/`0004-kidulwm-sema-*.patch` — the 0.16-only `Sema.elemPtrArray`
    panic; the fix lived in kidulwm (array-decay on `readdir` `d_name`),
    never in aig. 0.17 does not have the assert.

## Build status

**Works today**: pure-Zig AND C compilation. Re-based to 0.17.0 with the
LLVM backend enabled (Zig 0.17 requires LLVM 22). LLVM 22.1.8 via system
`/usr/bin/llvm-config` (`libLLVM.so.22.1`, `libclang-cpp.so.22.1`).
Drop-in verified: kfiles + a libc link test build clean under aig.

## Build

    ./patches/apply.sh        # aig layer on (idempotent)
    mkdir -p build-llvm && cd build-llvm && cmake .. \
      -DCMAKE_BUILD_TYPE=Release \
      -DZIG_USE_LLVM_CONFIG=ON \
      -DZIG_SHARED_LLVM=ON -DZIG_STATIC=OFF
    cmake --build . --target zigcpp -j$(nproc)
    cd .. && zig build -Denable-llvm -Dconfig_h=$PWD/build-llvm/config.h \
      -Doptimize=ReleaseSafe -j$(nproc)

Full compiler build: ~20 min on 16 cores / 62GB. Output:
`zig-out/bin/zig`, installed as `aig` downstream.

Note: `zig build` does not materialize the `lib/std/a` symlink into
zig-out — after a build, `cp -r a zig-out/lib/zig/std/a` (or the
compiler fails to find `std.a` when compiling C support libs).

## Dogfood gate (before aig ships anywhere)

1. `zig-out/bin/zig version` reports 0.17.1 (fork suffix)
2. Full Kidul tree builds with the produced binary:
   KidulWM, kbrain, ksignals, kfiles, kbrowser, knetd
3. `zig build test` smoke on aig's own a/ namespace (once a/ grows tests)

## Laws

- Host zig is the bootstrap seed exactly once. After that, aig builds
  aig. If the seed is ever needed again, it's the official sha-verified
  release binary in `/home/dad/dev/tools` — never a random dev tarball.
- Upstream pulls are deliberate, manual, and rare. `git fetch` of
  ziglang/zig into this repo is archaeology, not a merge invitation.
- The re-base lives on branch `aig-0.17.0` until it is VM-proven under
  aig and drop-in verified across all repos; only then merge to main.
