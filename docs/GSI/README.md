# GSI — the language B&B speak

**GSI is Zig's grammar and standard library wearing the house's own name.** Files are `*.gsi`, the
build graph is `build.gsi`, the library is the `std` that ships with the compiler, which adds a `std.k`
namespace for what we ship. The name is *God Speed Indeed* — the words we say to each other every session, not an acronym to
explain to a stranger.

One line, if you only read one: **`.gsi` is the door, `@hasDecl(std, "k")` is the lock, and `gsi build`
is the key** — bare, no flags; the house build is `safe`, checks on.

---

## Sixty seconds, from cold

    ls ~/dev/AIG/aig/kig-out/bin/kig            # the compiler. pinned. ours.
    ~/dev/AIG/aig/kig-out/bin/kig version       # 0.17.1-dev.34+939515b9d (2026-12-26)

    mkdir hello && cd hello && mkdir src
    # build.gsi and src/main.gsi exactly as in START-HERE.md
    ~/dev/AIG/aig/kig-out/bin/kig build run     # GSI! hello from a .gsi file

Run that with the `zig` that is on PATH instead and it refuses twice: once because upstream cannot see
a `build.gsi` at all, and once — if you rename the file to fool it — because the build script's own
first line stops it. That is the whole design in one paragraph: the base cannot be swapped by accident.

---

## Read this when

| you want to                                  | read                                            |
|----------------------------------------------|-------------------------------------------------|
| build and run something, in ten minutes      | [START-HERE.md](START-HERE.md)                  |
| know why it is called GSI and not Zig, Kig   | [WHY.md](WHY.md)                                |
| write a `.gsi` program today                 | [LANGUAGE.md](LANGUAGE.md)                      |
| understand `build.gsi`, profiles, artefacts  | [BUILD.md](BUILD.md)                            |
| add an app or an organ to the fleet          | [BUILDING-ON-IT.md](BUILDING-ON-IT.md)          |
| fix a build that refuses, or trust a machine | [TRAPS.md](TRAPS.md)                            |
| decode a house word (ksm, organ, bill, seat) | [GLOSSARY.md](GLOSSARY.md)                      |
| find which repo does what, and where it runs | [MAP.md](MAP.md)                                |
| the ruling itself, in the owner's words      | `kidulgames/docs/law/GSI.md`                    |

The law is two files, both real: `kidulgames/docs/law/GSI.md` (one name — GSI; the manual is ours; Zig
named as the ancestor) and `kidulgames/docs/law/KIG.md` §1 (one compiler, pinned). This folder is the front door to them, kept
short on purpose — a front door that takes an hour is a wall.

---

## The three words you must not confuse

    GSI   the language. What a person writes, and what this folder is about.
    kig   the compiler. Still wears the old name (see "Honest state" below).
    ksm   the compositor. The house's desktop. Not a language and not a compiler.

---

## Honest state, 2026-12-26

**Done, in the trees:** every house source is `.gsi` (176 files finished tonight across nine trees that
the first sweep missed, 531 references rewritten), every house build graph that owns its build is
`build.gsi`, and every touched tree was rebuilt `ReleaseSafe` from the renamed sources.

**Deferred on purpose, and bound to one cut:** the *tool's* names — the `kig` binary, `kig-out`,
`.kig-cache`, `std.Kig`, `KIG_*` environment variables. A tree of `.gsi` files is worthless until the
tool accepts them, so the tool was taught to accept `.gsi` FIRST (cut 0, done and proved), and the
tool's own renaming is cut 2, which must be rehearsed with seed recovery because it is the only cut
that can leave the fleet with no compiler. Until it runs, artefacts still land in `kig-out/bin`,
including the ones built from `.gsi` sources. That is not drift; it is the cut order in the law.

**Not ours, not touched:** vendored upstream stays `*.zig` byte-identical. `ktty` IS written in GSI —
704 `.gsi` sources — and what remains `.zig` inside it (498 files) is all vendored packages under
`zig-pkg/` plus the upstream `pkg/` arms we do not build. Saying otherwise would be a lie with a
filename.
