<div align="center">
<img src="doc/aig-logo.png" alt="aig" width="420">
</div>

# AIg — the Kidul Zig toolchain

> Z swapped for A. Everything else stays. The compiler that builds our
> machines should be owned by the same people who own the machines.

## What this is

`aig` is a pinned fork of the Zig compiler (official **0.16.0 release
source**, `ziglang.org/download/0.16.0/zig-0.16.0.tar.xz`) maintained by
B&B / ratukidultech for the Kidul stack:
KidulWM, kbrain, ksignals, kfiles, kbrowser, knetd, and every satellite
that follows.

It is not a new language. Every `.zig` file is a valid aig program and
always will be in the 0.x series.

## Why it exists

1. **Ownership.** Bootloader: ours. WM: ours. Daemons: ours. Distro:
   swappable, kernel + pacman only. The compiler was the last outside
   dependency deciding whether our tree builds on any given morning
   (`std.fs` -> `std.Io.Dir` mid-release, six build errors, an evening
   gone). No more. Upstream moves do not exist here. Updates happen
   when WE pull, deliberately, never by surprise.
2. **The receipt.** This toolchain is co-written with AI assistance,
   and the name says so. The code is the only personality we grade.

## Rules (locked)

- **No syntax changes in aig 0.x.** Parser untouched. 1.0 ships
  patch-and-library changes only.
- Patch discipline: every deviation from upstream lives as a file in
  `patches/`, applied by `patches/apply.sh`, listed in
  `patches/SERIES`. Never edited in-place without a patch file.
- Our additions live in the `a/` stdlib namespace (`a.fs`, `a.img`,
  ...). Import via `const a = @import("a");`.
- Pin: zig 0.16.0 RELEASE source tarball. Git history from ziglang/zig
  master is retained for archaeology, but the aig working base is the
  release tree. See BUILD-AIG.md for the bootstrap law (host zig seeds
  once, then aig builds aig).

## Layout

    aig/            upstream zig self-hosted source (pinned)
    patches/        aig patch series + apply.sh
    a/              a-namespace stdlib extensions (apply.sh links into lib/std/a)
    doc/aig-logo.png  project mark

## Build

See BUILD-AIG.md. In short: host zig 0.16.0 builds this fork directly
from source; the produced `zig` binary is then renamed/installed as
`aig`, and the whole Kidul tree is dogfooded against it before
anything ships.

## Upstream

Zig is a general-purpose programming language and toolchain by the Zig
Software Foundation — https://ziglang.org/. This repo pins the 0.16.0
release source; the upstream project deserves the credit for
everything below the a/ layer.

## License

GPLv3 for the aig layer (patches/, a/, docs here). Upstream Zig
retains its own MIT license and copyright — see LICENSE.zig. Our
additions are GPLv3 so any improvement to our stack flows back.
