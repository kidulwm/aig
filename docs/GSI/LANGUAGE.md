# LANGUAGE — how to write a .gsi program

GSI is Zig. Same grammar, same standard library, plus `std.k`. If you know Zig you already know 95% of
this file; read §"The four differences" and skip the rest.

## The four differences

1. **The extension.** Our sources are `*.gsi`. The build graph is `build.gsi`.
2. **`std.k`.** The compiler carries a `k/` namespace (`std.k.fs`, `std.k.img`, …) for what the house
   ships, and its presence is how a build script knows it is being run by Kig at all.
3. **The guard line** in every `build.gsi` (see `BUILD.md`).
4. **One compiler.** `~/dev/AIG/aig/kig-out/bin/kig`. Never `zig` from PATH.

Everything else — types, comptime, error unions, `defer`, `errdefer`, allocators, `@import`, `@cImport`
— behaves as Zig does, because it is Zig.

## A file, in full

```zig
// SPDX-License-Identifier: GPL-3.0-or-later
//! One-line purpose. Then WHY, in the owner's reasoning where it exists — this house documents
//! decisions, not just behaviour.

const std = @import("std");

pub fn main() void {
    std.debug.print("GSI! hello from a {s} file\n", .{".gsi"});
}
```

House habits worth copying:

- `// SPDX-License-Identifier: GPL-3.0-or-later` as line 1 of every source. Local tooling is GPLv3;
  AGPLv3 only where something answers over the wire (knetd, kbrain).
- The `//!` header says what the file is and *why it exists*, including the measurement or the
  instruction that made it necessary. A future reader has the code; what they cannot recover is the
  reasoning.
- `std.debug.print` writes to stderr. Organs log to stderr and let the conductor route it to
  `/var/log/<name>.log`; a program that opens its own log file fights the one loudness owner.

## Imports

Imports carry **no extension**:

```zig
const std = @import("std");
const loop = @import("loop");        // another module in the build graph
```

So renaming a file is a *filename* change plus a `build.gsi` path change, not an import change — unless
somebody spelled the extension out (`@import("foo.zig")`), which is the one form a sweep must catch.

## Modules, C shims, and a real build

The smallest tree that shows all three at once is `~/dev/ktherm` (5 files). Its `build.gsi` translates a
C header and hands it to the module:

```zig
const c = b.addTranslateC(.{
    .root_source_file = b.path("src/c_import.h"),
    .target = target,
    .optimize = optimize,
});

const mod = b.createModule(.{
    .root_source_file = b.path("src/main.gsi"),
    .target = target,
    .optimize = optimize,
    .link_libc = true,
});
mod.addImport("c", c.createModule());
const exe = b.addExecutable(.{ .name = "ktherm", .root_module = mod });
b.installArtifact(exe);
```

C is available (`addTranslateC`, `link_libc`), and the compiler that builds C is not the quick one — see
`TRAPS.md` §LLVM before you believe a C error.

## Tests

Tests live beside the code as `test "…"` blocks, and a real build exposes them as a step:

```zig
const t = b.addTest(.{ .name = "x-test", .root_module = mod_copy });
const step = b.step("test", "run the unit tests");
step.dependOn(&b.addRunArtifact(t).step);
```

    kig build test        # silent and rc 0 on success

A house rule from the same law that named the language: a change that is not proved is not made. The
repo's own `test` step is the proof, and it must be run in the same commit window as the change.

## App identity

A desktop app's app id is `com.kidulworks.<name>` (e.g. `com.kidulworks.kmedia`), read out of the app's
`main.gsi`. Names are behaviour-first: `kmedia`, `kclock`, `ktty`, `kfiles` — the `k` is the house, the
rest is what it does. The compositor's predecessor name `kidulwm` is retired; it is **ksm**.

## What you may not do

- Do not add a second compiler to a repo, and do not "just try" the PATH `zig`.
- Do not vendor upstream code and rename it. Vendored files stay `*.zig`, byte-identical; `kidulgames`
  pins its copies of `pill_skin`/`dm` by sha256 and a renamed copy would quietly falsify the claim that
  games and compositor draw with the same bytes.
- Do not put a build.gsi in a vendored directory: the runner treats any directory holding one as a
  project root.
