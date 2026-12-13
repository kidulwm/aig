# Building Kig

Kig is the Kidul Zig toolchain: Zig, with Z swapped for K. The compiler reports itself as `kig`,
takes `.kig` source files (and still `.aig`, and `.zig` — the standard library is Zig's), installs
to `kig-out/`, and exposes the house namespace as `std.k`.

This document is the whole story of getting a working `kig` out of this tree on a machine that has
never seen it. Every command below was run in this tree; results are quoted where they matter.

## Why it is worth building on Kig

Kig is not a fork for the sake of forking. It is a fork because **the more eyes on the software, the
safer it becomes** — the reason we choose open source over closed, applied one level down, to the
compiler itself.

Zig is young and may carry faults nobody has found yet. A fault in a compiler lands in every binary
built with it, so the eyes that would catch it should be more than the ones upstream happens to have.
When we find one of those faults — and the point is never that we want one in Zig — the day we find it
before Zig itself does is the day our workflow is validated everywhere: the fork stops being "a copy
of a compiler" and becomes a second pair of eyes on the language that the whole system stands on.

Compare the alternative. When a vulnerability lands in a closed system, only the team that can read
the source can fix it, and everyone else waits. Our team is everyone: anyone with skill and a working
brain can read this tree and help find the fix. And once the maintainers have decided on the fix, the
path from decision to patched binary is measured in seconds — every character of the code is known,
the reasoning is the only slow part, and the change is built, pushed and recorded. That cycle is the
product.

So the offer to anyone building on Kig is the same one we make for the system it builds: the code is
yours to read, the flaws are yours to find, and a fix is not a ticket in someone else's queue.
Long-term security is not a feature we ship; it is how many people can see the thing at once.

## Prerequisites

- a C/C++ toolchain, `cmake`, `git`
- **zig 0.17.0 release**, sha-verified, for the first bootstrap only — this is the **seed**. Get it
  from ziglang.org/download and check the hash. The seed is used exactly once.
- **LLVM 22** (`llvm-config` on `PATH`) for the LLVM backend and C compilation. 0.17 requires
  LLVM 22; older LLVM will not link.
- disk: the source history is large (`.git` ≈ 533 MB) and a ReleaseSafe build tree adds several GB.

The seed **must itself have LLVM extensions compiled in** if you pass `-Denable-llvm`. A seed built
ARO-only (including one produced by this tree without LLVM) dies at
`unable to build libunwind: ZigCompilerNotBuiltWithLLVMExtensions`, twenty minutes into the link.
The official release binary has them. That is the most expensive mistake available here, so it is
stated first.

Give Kig its own cache so the seed and the fork do not fight over `~/.cache/zig` — the tell is a
`builtin.zig had the wrong size ... overwriting` warning on every other build:

    export ZIG_GLOBAL_CACHE_DIR=$HOME/.cache/zig-seed

($ZIG below is the seed binary for the first build, then `kig-out/bin/kig` for every build after.)

## Quick build

    ./patches/apply.sh                 # the Kig layer, idempotent
    $ZIG build --prefix kig-out        # artefact: kig-out/bin/kig

This builds the compiler with the default backend and is enough for pure-Zig work.

## Full build, with LLVM (the one that ships)

    ./patches/apply.sh                 # Kig layer on (idempotent)

    mkdir -p build-llvm && cd build-llvm && cmake .. \
      -DCMAKE_BUILD_TYPE=Release \
      -DZIG_USE_LLVM_CONFIG=ON \
      -DZIG_SHARED_LLVM=ON -DZIG_STATIC=OFF
    cmake --build . --target zigcpp -j$(nproc)

    cd .. && $ZIG build -Denable-llvm -Dconfig_h=$PWD/build-llvm/config.h \
      -Doptimize=ReleaseSafe -Dno-langref=true --prefix kig-out -j$(nproc)

About twenty minutes on 16 cores, almost all of it one long link. Output: **`kig-out/bin/kig`**.

When `-Denable-llvm` is passed the build prints a reminder of the seed requirement. It fires on every
LLVM build, including a healthy one, because build.zig cannot see inside its seed — read it as a
requirement, not a prediction. If the build dies at `libunwind`, the seed is the cause, not the tree.

Once Kig builds once, **Kig builds Kig** — point `PATH` at `kig-out/bin` and rebuild. The seed is
needed exactly once per machine.

### One artefact, no debris

`kig-out/` is the only compiler that lives in this tree. `zig-out/` and `aig-out/` are pre-rename
leftovers, not part of the build; their presence means something stale was restored, never that the
build is healthy.

Editing `build.zig` alone does not cost a relink — a text change there recompiles the build runner
only: measured at **4.5 s**, compiler byte-identical afterwards.

## Verify it works

    kig-out/bin/kig version                    # 0.17.1-dev.<n>+<sha>
    ldd kig-out/bin/kig | grep -c libLLVM      # 6 LLVM/clang/lld libs on a full build
    kig-out/bin/kig build-exe -fllvm --cache-dir ./.cache-probe \
      -femit-bin=./hello hello.kig && ./hello  # llvm-ok

`-fllvm` failing while `version` succeeds means you built without LLVM. Check `ldd`, not the version
string: the version string is the same either way.

And the `k/` namespace must be live:

    const std = @import("std");
    pub fn main() void {
        const k = std.k;      // Kig: k/ rides inside std
        _ = k;
    }

A Kidul repository refuses to build unless it can see that namespace; the guard is
`!@hasDecl(std, "k")` → "build refused: not Kig". If you see "module 'k' not found", the install step
or the `lib/std/k` symlink has regressed.

## Pin

- **Pinned base**: Zig 0.17.0 RELEASE source (git tag `0.17.0`, commit
  `afee4225358129f909e01dfaed265dca0977befe` = "Release 0.17.0"). Never a moving branch.
- **Bootstrap compiler**: a sha-verified 0.17.0 release binary. The release source is exactly what
  the binary claims to be, so seed → fork is a congruent one-hop bootstrap.
- **Version**: 0.17.1 — Zig refuses to build a fork whose version is not greater than the tagged
  ancestor, so the guard bumps BOTH `CMakeLists.txt` (`ZIG_VERSION_PATCH` → 1) and `build.zig`
  (`zig_version` → 0.17.1). The binary reports `0.17.1-dev.<n>+<sha>`.

## Why not master

First attempt (0.16.0 era) pinned master@738d2be9 assuming it == 0.16.0. Wrong: master had already
rolled into 0.17.0-dev and its build.zig required a stdlib newer than the seed compiler (`.Ignore`
StdIo, 3-arg `openDir(io,…)`). That bootstrap drift is precisely the failure mode Kig exists to kill —
so the fork pins the RELEASE tag, never a moving branch.

## Patch series

`./patches/SERIES`, applied in order by `apply.sh`:

- **ACTIVE (0.17.0)**:
  - `0001-std-expose-a-namespace.patch` — `lib/std/std.zig`: `pub const a = @import("a/a.zig");`
    **superseded by 0005**, kept because 0005 applies on top of it.
  - `0005-kig.patch` — the `.aig → .kig` layer: `a/` → `k/`, `pub const k = @import("k/k.kig");`,
    `.kig` accepted at the five extension-gating sites, artefact named `kig`, install to `kig-out`.
    `.aig` stays accepted as the legacy extension so an unswept tree still builds.
- **OBSOLETE (0.16.0-only — archived, NOT applied)**:
  - `0002-default-lld-x86_64-glibc-sframe.patch` — 0.17's rewritten linker links glibc >= 2.39
    `.sframe` clean (verified glibc 2.44, `build-exe -lc` exit 0).
  - `0003` / `0004`-kidulwm-sema-*.patch — the 0.16-only `Sema.elemPtrArray` panic. The fix lived in
    the application that tripped it (array-decay on `readdir` `d_name`), never in the compiler.
    0.17 does not have the assert.

## Build status

**Works today**: pure-Zig AND C compilation with the LLVM backend (LLVM 22.x), verified by a
from-scratch build in an empty tree — no `zig-out`, no `aig-out`, one official seed — producing
`kig-out/bin/kig` that links `libLLVM.so.22.1` and compiles a `-fllvm` probe. Drop-in verified against
real Kidul applications: a window-manager tree and a file browser both build clean.

The `k/` namespace is young: `k.fs` is a wrapper over `std.Io.Dir` (io-explicit, plus a `*Here`
convenience layer), and `k.img` is still a placeholder stub. It grows as the applications need it,
and it never changes name when upstream moves.

## Dogfood gate (before a Kig binary ships anywhere)

1. `kig-out/bin/kig version` reports `0.17.1-dev.*`
2. `ldd kig-out/bin/kig | grep libLLVM` is non-empty, and a `-fllvm` probe runs
3. The applications it serves build with the produced binary, not just the seed
4. `.kig` sources are accepted, and `.aig` still is, so old trees are not stranded

## Laws

- The seed compiler is used exactly once. After that, Kig builds Kig. If the seed is ever needed
  again it is an official sha-verified release binary — never a random dev tarball off a branch.
- The seed must have LLVM extensions when `-Denable-llvm` is passed. That is a property of the
  binary you feed in, not of this tree.
- One artefact per tree: `kig-out/`. Stale `zig-out/` and `aig-out/` are debris.
- Upstream pulls are deliberate, manual, and rare. `git fetch` of ziglang/zig into this repo is
  archaeology, not a merge invitation.
- Local work is signed and recorded. Nothing about the workflow depends on a forge being reachable;
  the forge is a publishing surface, not the source of truth.
