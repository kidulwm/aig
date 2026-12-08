# Building aig

aig is the Kidul Zig toolchain: Zig, with Z swapped for A. This document is the whole
story of getting a working `aig` out of this tree on a machine that has never seen it.

## Why it is worth building on aig

Aig is not a fork for the sake of forking. It is a fork because **the more eyes on
the software, the safer it becomes** — the reason we choose open source over closed,
applied one level down, to the compiler itself.

Zig is young and may carry faults nobody has found yet. A fault in a compiler lands
in every binary built with it, so the eyes that would catch it should be more than
the ones upstream happens to have. When we find one of those faults — and the point
is never that we want one in Zig — the day we find it before Zig itself does is the
day our workflow is validated everywhere: the fork stops being "a copy of a compiler"
and becomes a second pair of eyes on the language that the whole system stands on.

Compare the alternative. When a vulnerability lands in a closed system, only the team
that can read the source can fix it, and everyone else waits. Our team is everyone:
anyone with skill and a working brain can read this tree and help find the fix. And
once the maintainers have decided on the fix, the path from decision to patched binary
is measured in seconds — every character of the code is known, the reasoning is the
only slow part, and the change is built, pushed and recorded. That cycle is the product.

So the offer to anyone building on aig is the same one we make for the system it
builds: the code is yours to read, the flaws are yours to find, and a fix is not a
ticket in someone else's queue. Long-term security is not a feature we ship; it is
how many people can see the thing at once.

## Prerequisites

- a C toolchain, `cmake`, and `git`
- **zig 0.17.0 release**, sha-verified, for the first bootstrap only — this is the
  seed. Get it from ziglang.org/download, check the hash, put it on your `PATH`
  ahead of any distro zig.
- LLVM 22 (`llvm-config` on `PATH`) if you want the LLVM backend and C compilation.
  0.17 requires LLVM 22; older LLVM will not link.
- a lot of disk: a full Zig source history is `.git` ≈ 533 MB, and a ReleaseSafe
  build tree adds several GB more.

## Quick build

    ./patches/apply.sh        # the aig layer, idempotent
    zig build                 # produces zig-out/bin/zig

That is the whole quick path. It builds the compiler with the default backend.

If the seed zig and aig are both 0.17.x they will share `~/.cache/zig` and fight over
the same cache entries — the tell is a `builtin.zig had the wrong size ... overwriting`
warning on every other build. Give aig its own cache once:

    export ZIG_GLOBAL_CACHE_DIR=$HOME/.cache/zig-aig

## Full build, with LLVM

    ./patches/apply.sh        # aig layer on (idempotent)
    mkdir -p build-llvm && cd build-llvm && cmake .. \
      -DCMAKE_BUILD_TYPE=Release \
      -DZIG_USE_LLVM_CONFIG=ON \
      -DZIG_SHARED_LLVM=ON -DZIG_STATIC=OFF
    cmake --build . --target zigcpp -j$(nproc)
    cd .. && zig build -Denable-llvm -Dconfig_h=$PWD/build-llvm/config.h \
      -Doptimize=ReleaseSafe -j$(nproc)

~20 minutes on 16 cores. Output: `zig-out/bin/zig`.

Once aig builds once, **aig builds aig** — point `PATH` at `zig-out/bin` and rebuild.
The seed is needed exactly once.

## Verify it works

    zig-out/bin/zig version        # 0.17.1-dev.* — the fork suffix must be there
    zig-out/bin/zig build-exe hello.zig && ./hello

and the a/ namespace must be live:

    const std = @import("std");
    const a = std.a;               // aig: a/ rides inside std
    try a.fs.accessHere("hello.zig", .{ .read = true });

`zig build` installs `a/` into `zig-out/lib/zig/std/a` on its own. If you ever see
"module 'a' not found" or "struct 'fs' has no member named 'cwd'", the install step
or the shim has regressed — both have bitten before, see `a/fs.zig`'s header.

## Pin

- **Pinned base**: Zig 0.17.0 RELEASE source (git tag `0.17.0`, commit
  `afee4225358129f909e01dfaed265dca0977befe` = "Release 0.17.0").
  Re-based 2026-10-28 from the 0.16.0 fork. Never a moving branch.
- **Bootstrap compiler**: a sha-verified 0.17.0 release binary. The release source
  is exactly what the binary claims to be, so seed → fork is a congruent one-hop
  bootstrap.

## Why not master

First attempt (0.16.0 era) pinned master@738d2be9 assuming it == 0.16.0.
Wrong: master had already rolled into 0.17.0-dev and its build.zig
required a stdlib newer than the seed compiler (`.Ignore` StdIo, 3-arg
`openDir(io,…)`). That bootstrap drift is precisely the failure mode aig
exists to kill — so the fork pins the RELEASE tag, never a moving branch.

## Version (fork guard)

0.17.1. Zig refuses to build a fork whose version is not greater than the
tagged ancestor, so the guard bumps BOTH `CMakeLists.txt`
(`ZIG_VERSION_PATCH` → 1) and `build.zig` (`zig_version` → 0.17.1).
The binary reports `0.17.1-dev.<n>+<sha>`.

## Patch series

`./patches/SERIES` (applied idempotently by `apply.sh`):

- **ACTIVE (0.17.0)**:
  - `0001-std-expose-a-namespace.patch` — `lib/std/std.zig`:
    `pub const a = @import("a/a.zig");` (the `a.fs`, `a.img`, … stdlib).
- **OBSOLETE (0.16.0-only — archived, NOT applied to 0.17.0)**:
  - `0002-default-lld-x86_64-glibc-sframe.patch` — 0.17's rewritten
    self-hosted ELF linker links glibc >= 2.39 `.sframe` clean (verified
    glibc 2.44, `build-exe -lc` exit 0). No workaround needed.
  - `0003`/`0004`-sema-*.patch — the 0.16-only `Sema.elemPtrArray`
    panic. The fix lived in the application that tripped it (array-decay on
    `readdir` `d_name`), never in aig. 0.17 does not have the assert.

## Build status

**Works today**: pure-Zig AND C compilation, with the LLVM backend enabled
(LLVM 22.x). Drop-in verified against real Kidul applications: a window-manager
tree and a file browser both build clean under aig.

The `a/` namespace is young: `a.fs` is a stable wrapper over `std.Io.Dir`
(io-explicit, plus a `*Here` convenience layer), and `a.img` is still a
placeholder stub. It grows as the applications need it, and it never changes
name when upstream moves.

## Dogfood gate (before an aig binary ships anywhere)

1. `zig-out/bin/zig version` reports 0.17.1-dev.*
2. The applications it serves build with the produced binary, not just the seed
3. `zig build test` smoke on the `a/` namespace (once a/ grows tests)

## Laws

- The seed compiler is used exactly once. After that, aig builds aig. If the seed
  is ever needed again it is an official sha-verified release binary — never a
  random dev tarball off a branch.
- Upstream pulls are deliberate, manual, and rare. `git fetch` of ziglang/zig into
  this repo is archaeology, not a merge invitation.
- Local work is signed and recorded. Nothing about the workflow depends on a forge
  being reachable; the forge is a publishing surface, not the source of truth.
