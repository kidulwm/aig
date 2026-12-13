![Kig](assets/aig-logo.png)

# Kig

**Kig is Kidul's Zig** — the compiler the whole KidulWorks system is built with.

Zig, with Z swapped for K. A fork of the **Zig 0.17.0 release tag** (the compiler reports
`0.17.1-dev.<n>`), carrying the house namespace `k/` inside `std` (`std.k.fs`, `std.k.img`, …),
taking `.kig` sources, producing a compiler called `kig` that installs to `kig-out/`.

    kig version                     # 0.17.1-dev.<n>+<sha>
    kig build                       # artefact: kig-out/bin/<your-app>

## Why we own a compiler

One sentence, and it is the whole reason the fork exists:

    upstream must not add or delete what our whole system stands on.

Every organ in KidulWorks — the boot loader, the session daemon, the net daemon, the compositor, the
player, the satellite apps — compiles with Kig on a machine that boots from a drive we control. When
upstream removes `std.process.argsAlloc`, renames an allocator, drops a formatter, or changes what
`main` receives, that is not a style question: it lands in the boot path, in the net daemon, in the
player. A system whose whole promise is *it is ours* cannot sit on a language that moves when someone
else decides.

So the fork pins a **release tag, never a moving branch**. What we build against stays what we build
against until *we* decide otherwise — deliberately, once, with the reason written down. Upstream's
next reorganisation is a thing that happens to someone else's tree.

And the fork is the argument we make for open source, applied one level down: **the more eyes on the
software, the safer it becomes.** A fault in a compiler lands in every binary built with it, so the
eyes that would catch it should be more than the ones upstream happens to have. Our team is everyone
with skill and a working brain. When we find such a fault before upstream does, the workflow is
validated everywhere — the fork stops being "a copy of a compiler" and becomes a second pair of eyes
on the language the system stands on. That cycle is the product, and it is the same reason a kid can
hack this: the source is known, so the fix is never waiting on permission.

## Use it

    export PATH="$PWD/kig-out/bin:$PATH"     # from the root of this tree

    kig build                        # build the tree you are in
    kig build test                   # run its tests
    kig fmt --check .                # format check, Kig's rules
    kig version

Sources are `.kig`. `.zig` and `.aig` are still accepted — the standard library is Zig's, and the old
name is history, not a second language. The five extension-gating sites in the compiler accept all
three; everything else is Kig.

**Do not use the `zig` on `PATH` for Kidul code.** It works, right up until it doesn't, and then it
looks like your source broke. If a std API is suddenly missing, that is a toolchain event: check which
compiler you used before rewriting anything.

## Build it

[`BUILD-KIG.md`](BUILD-KIG.md) is the whole story — prerequisites, the seed binary for the first
build, the LLVM build, and how to verify `k/` is live. About twenty minutes on sixteen cores, most of
it one long link. Once Kig builds once, **Kig builds Kig**: point `PATH` at `kig-out/bin` and rebuild.

    kig-out/bin/kig version                   # 0.17.1-dev.<n>+<sha>
    ldd kig-out/bin/kig | grep -c libLLVM     # 6 LLVM/clang/lld libs on a full build

## What is ours, and what is upstream's

    upstream Zig        MIT, untouched, credited. We do not pretend we wrote a language.
    the Kig layer       GPLv3 — the `k/` namespace, build changes, `patches/`.
    network organs      AGPLv3, in their own repositories.

See [`LICENSING.md`](LICENSING.md). The licence is not housekeeping: "free for kids to hack, and
nobody can take it back" is a licence statement, not a slogan.

## Documentation ownership

Since **2026-12-13** every guide, command, README and `KNOWN_CMDS` in KidulWorks is written for Kig,
not for Zig. Where upstream says *this is how Zig works*, ours says *this is how Kig works*, and where
we have diverged, we name the divergence and the reason. Upstream is **cited, never authority**.

That is a clean break, dated on purpose: a document written before it that says `zig build` or `AIg` is
history. Read it as history. Run `kig`.

## Home

One repository, one fallback:

    https://codeberg.org/kidulkig/kig

`kidulsaig/aig` is the superseded home — kept as an archive surface, never a place to build from.
There is exactly one base-language repository, because a fallback you must choose between is not a
fallback.

## Where this goes next

The base is proven by *running* things, not by compiling them. Order of work: the games first on the
Kig base, then the user-facing apps, and only then a serious look at **Kairo** — a possible frontend,
possibly written in Kig, which if it happens means one codebase to maintain and one to fall back on.
No promises there yet. A frontend designed on an unproven base is a declaration outrunning its
mechanism, and that mistake has been made once already.

---

Upstream Zig, cited not adopted: <https://ziglang.org/> (its own README, release notes and language
reference remain the authority on *Zig*; this tree's authority on *Kig* is `BUILD-KIG.md` and the
`patches/` directory). Language law: `kidulgames/docs/law/KIG.md`.
