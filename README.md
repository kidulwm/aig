# GSI — the Kidul language

**GSI is the language the whole KidulWorks system is built in.** Zig's grammar and standard library,
the house's own name, mark and compiler — pinned to a release tag we own, so nothing in the system can
move when someone else's tree moves.

    GSI     the language. Sources are `.gsi`, the build file is `build.gsi`.
    gsi     the compiler. Installs to `gsi-out/`.   (pre-cut name `kig` — see "Honest state")
    ksm     the desktop. Not a language, not a compiler.

    gsi build          # every build: mode=safe, checks ON
    gsi version        # 0.17.1-dev.<n>+<sha>

## Start here — the manual

The manual is [`docs/GSI/`](docs/GSI/). It is ours, written in GSI's own vocabulary, and it is the
only authority on this tree:

| you want to                                 | read                                                    |
|---------------------------------------------|---------------------------------------------------------|
| build and run something in ten minutes      | [START-HERE.md](docs/GSI/START-HERE.md)                 |
| know why it is called GSI, not Zig or Kig   | [WHY.md](docs/GSI/WHY.md)                               |
| write a `.gsi` program today                | [LANGUAGE.md](docs/GSI/LANGUAGE.md)                     |
| understand `build.gsi`, profiles, artefacts | [BUILD.md](docs/GSI/BUILD.md)                           |
| add an app or an organ to the fleet         | [BUILDING-ON-IT.md](docs/GSI/BUILDING-ON-IT.md)         |
| fix a build that refuses, trust a machine   | [TRAPS.md](docs/GSI/TRAPS.md)                           |
| decode a house word                         | [GLOSSARY.md](docs/GSI/GLOSSARY.md)                     |
| find which repo does what, where it runs    | [MAP.md](docs/GSI/MAP.md)                               |

If you are an AI or a new contributor and you read one file: **`docs/GSI/START-HERE.md`**. If you read
two, add **`docs/GSI/LANGUAGE.md`**. Everything else is depth.

## Why we own a compiler

One sentence, and it is the whole reason the fork exists:

    upstream must not add or delete what our whole system stands on.

Every organ in KidulWorks — the boot loader, the session daemon, the net daemon, the compositor, the
player, the satellite apps — compiles with GSI on a machine that boots from a drive we control. When
upstream removes `std.process.argsAlloc`, renames an allocator, drops a formatter, or changes what
`main` receives, that is not a style question: it lands in the boot path, in the net daemon, in the
player. A system whose whole promise is *it is ours* cannot sit on a language that moves when someone
else decides.

So the fork pins a **release tag, never a moving branch**. What we build against stays what we build
against until *we* decide otherwise — deliberately, once, with the reason written down.

And the fork is the argument we make for open source, applied one level down: **the more eyes on the
software, the safer it becomes.** A fault in a compiler lands in every binary built with it, so the
eyes that would catch it should be more than the ones upstream happens to have. Our team is everyone
with skill and a working brain. When we find such a fault before upstream does, the workflow is
validated everywhere — the fork stops being "a copy of a compiler" and becomes a second pair of eyes
on the language the system stands on. That cycle is the product, and it is the same reason a kid can
hack this: the source is known, so the fix is never waiting on permission.

## Writing it

Sources are `.gsi`. The compiler also accepts `.zig` and `.aig` because the standard library is Zig's
and vendored code keeps its own marks — compatibility, not identity. Our code is `.gsi`, and one
build file name: `build.gsi`.

**Do not use the `zig` on `PATH` for Kidul code.** It works, right up until it doesn't, and then it
looks like your source broke. If a std API is suddenly missing, that is a toolchain event: check which
compiler you used before rewriting anything. [TRAPS.md](docs/GSI/TRAPS.md) has the full list.

## Build the compiler

[`BUILD-KIG.md`](BUILD-KIG.md) is the whole story — prerequisites, the seed binary for the first
build, the LLVM build, and how to verify `k/` is live. About twenty minutes on sixteen cores, most of
it one long link. Once the compiler builds once, **it builds itself**: point `PATH` at `gsi-out/bin`
and rebuild. (That file keeps its historical name; the content is current.)

    gsi-out/bin/gsi version                   # 0.17.1-dev.<n>+<sha>
    ldd gsi-out/bin/gsi | grep -c libLLVM     # 6 LLVM/clang/lld libs on a full build

## What is ours, and what is upstream's

    upstream Zig        MIT, untouched, credited. We do not pretend we wrote a language.
    the GSI layer       GPLv3 — the `k/` namespace, the build changes, `patches/`.
    network organs      AGPLv3, in their own repositories.

See [`LICENSING.md`](LICENSING.md). The licence is not housekeeping: "free for kids to hack, and
nobody can take it back" is a licence statement, not a slogan. A manual that dropped the Zig sentence
would be hiding our own provenance — so it stays, on every page that states the lineage.

## Where GSI is written down

    docs/GSI/                        the manual — ours, GSI-only
    kidulgames/docs/law/GSI.md       one name; the manual is ours (LOCKED 2026-12-26)
    kidulgames/docs/law/KIG.md       the toolchain law: one compiler, pinned, the mark (kept as record)
    patches/                         what we changed in upstream, and why

Upstream Zig, cited and never authority: <https://ziglang.org/> — its own README, release notes and
language reference remain the authority on *Zig*, which is not this language.

## Honest state, 2026-12-26

**Done:** every house source is `.gsi`; every build graph that owns its build is `build.gsi`; the
compiler was taught to accept `.gsi` first (cut 0, proved).

**Deferred on purpose, and bound to one cut:** the *tool's* names — the `kig` binary, `kig-out/`,
`.kig-cache/`, `std.Kig`, `KIG_*` environment variables. A tree of `.gsi` files is worthless until
the tool accepts them, so the tool learned the mark before it was renamed; its own renaming is the one
cut that needs seed recovery, because it is the only cut that could leave the fleet with no compiler.

Read this page, and the manual, as the vocabulary that cut is leaving with. Where the tool still
answers to the old name, the manual says so once, in `docs/GSI/README.md` under *Honest state* — and nowhere else.

## Where this goes next

The base is proven by *running* things, not by compiling them. Order of work: the games first on the
GSI base, then the user-facing apps, and only then a serious look at a frontend of our own. A frontend
designed on an unproven base is a declaration outrunning its mechanism, and that mistake has been made
once already.
