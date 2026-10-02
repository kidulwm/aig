<div align="center">
<img src="doc/aig-logo.png" alt="aig" width="420">
</div>

# aig — the Kidul Zig toolchain

> Z swapped for A. Everything else stays.

A pinned, reproducible fork of the Zig compiler, maintained for the Kidul
system stack. `aig` is **not a new language**: every `.zig` file is a valid
aig program, and it will remain so through the 0.x series.

## The name

`aig` is `zig` with the Z swapped for an A — and the capital `AI` is
deliberate. It separates the `AI` from the `g`, so the name reads *AI-gen*:
AI-generated. This toolchain is co-built with AI assistance, and the name
declares it openly. The work is graded on its code, not its authorship.

## Why aig exists

The Kidul stack owns everything from the bootloader up — window manager,
daemons, applications. The compiler was the last outside dependency that
could decide whether the tree built on any given morning (a mid-release
`std.fs` → `std.Io.Dir` migration cost six build errors and an evening).
aig removes that surprise: upstream moves do not enter this tree until the
maintainers pull them deliberately.

## What aig provides

- **A pinned base.** The official Zig 0.16.0 release source — never a moving
  branch. Git history from upstream is retained for archaeology, but the
  working base is the release tree.
- **Patch discipline.** Every deviation from upstream is a file in
  `patches/`, listed in `patches/SERIES`, applied idempotently by
  `patches/apply.sh`. Nothing is edited in place without a patch file, so
  upstream can be re-synced without losing local work.
- **A stable extension namespace.** Local additions live in `a/`
  (`a.fs`, `a.img`, ...) and are imported as `const a = @import("a");`.
  This is where the Kidul tree gets a stable surface across upstream
  churn — APIs that never change names and never move.
- **A self-hosting build.** The host Zig 0.16.0 seeds the fork exactly once;
  after that, aig builds aig.

## Layout

```
./                  upstream Zig self-hosted source (pinned)
patches/            aig patch series + apply.sh
a/                  a-namespace stdlib extensions
doc/aig-logo.png    project mark
```

## Build

```
./patches/apply.sh   # apply the aig layer (idempotent)

# LLVM-enabled build (the default):
mkdir -p build-llvm && cd build-llvm && cmake .. \
  -DCMAKE_PREFIX_PATH=/usr/lib/llvm21 \
  -DCMAKE_BUILD_TYPE=Release \
  -DZIG_USE_LLVM_CONFIG=ON \
  -DZIG_SHARED_LLVM=ON -DZIG_STATIC=OFF
cmake --build . --target zigcpp -j$(nproc)
cd .. && zig build -Denable-llvm -Dconfig_h=$PWD/build-llvm/config.h \
  -Doptimize=ReleaseSafe -j$(nproc)
```

Full compiler build is roughly 20 minutes on 16 cores. The output binary
`zig-out/bin/zig` is installed as `aig` downstream. See `BUILD-AIG.md` for
the complete bootstrap law, the LLVM configuration, and the dogfood gate
every aig build must pass before shipping.

## Upstream

Zig is a general-purpose programming language and toolchain by the Zig
Software Foundation — https://ziglang.org/. This repository pins the 0.16.0
release source. Everything below the `a/` layer is upstream's work and
upstream's credit.

## License

- **The aig layer** (`patches/`, `a/`, and the documentation here) is
  **GPLv3** — any improvement to the Kidul stack flows back.
- **Upstream Zig** retains its own MIT license and copyright. See
  `LICENSE.zig`.


