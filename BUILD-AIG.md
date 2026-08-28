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

**Works today**: pure-Zig targets AND C compilation. aig 0.1.1 landed
2026-08-28: LLVM 21.1.8 backend enabled via cmake + clang21
(`/usr/lib/llvm21`), `zig cc` and `build-obj` verified on C sources.
KidulWM's C shims (kimg_shim.c, kmedia_shim.c) compile through it.

**Known bug (RESOLVED 2026-08-29)**: kidulwm panicked in
Sema/InternPool (`elemPtrArray`, InternPool.zig:9926) under aig.
Root cause: upstream zig 0.16.0 bug — `Sema.elemPtrArray`
(Sema.zig:27346) asserts `ptrSize == .one`, but element-indexing into
an array field behind a `[*c]` C pointer routes there with ptrSize
`.c`. Host zig release binaries compile the assert out and survive;
aig's LLVM build keeps it live. Trigger was ONE line in kidulwm's
files_card.zig (`&entry.*.d_name[0]` on a `readdir` result); fixed
with array-decay (`@as([*c]u8, @ptrCast(&entry.*.d_name))`) — same
runtime pointer, Sema-safe path. kidulwm now builds under aig.
Found via swap-variant bisect + Debug-built aig (asserts live, crash
context names the ZIR). Full hunt log: KidulWM HANDOFF session 15.
Policy: not filed upstream — in-house knowledge.

**Patch 0002** (default LLD for x86_64 glibc .sframe): glibc >= 2.39
crt1.o carries .sframe sections with R_X86_64_PC64 relocs that zig
0.16's self-hosted ELF linker rejects. 0002 defaults to LLD + LLVM
backend for libc-linked x86_64 ELF builds. Without it, every Debug
zig+libc exe fails at link on current CachyOS.

## Build

    ./patches/apply.sh        # aig layer on (idempotent)
    # LLVM-enabled (the 0.1.1 default):
    mkdir -p build-llvm && cd build-llvm && cmake .. \
      -DCMAKE_PREFIX_PATH=/usr/lib/llvm21 \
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
