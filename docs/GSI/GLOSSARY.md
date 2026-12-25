# GLOSSARY — the house words, so nobody has to guess

Words are load-bearing here. A feature is named by what it does, not by a code id, and an old name that
survives in a filename is a leftover to be cut, not a second thing.

## The language and the tools

    GSI            the language. Zig's grammar and std, with the house's name and `std.k`.
                   "God Speed Indeed" — said to each other in every session, not an acronym for
                   strangers. Files are `*.gsi`; the build graph is `build.gsi`.
    kig            the compiler: a fork of Zig, pinned. Today's binary is `kig` even though the
                   language is GSI — the tool's own renaming is cut 2 (see WHY.md).
    seed           the official Zig binary used to build the compiler. Only a seed with LLVM
                   compiled in can build the one we ship.
    std.k          the compiler's house namespace (`std.k.fs`, `std.k.img`). Its presence is how a
                   build script knows it is running under Kig.
    one mark       the naming law: one extension for everything we write, no tiers, no per-file
                   judgement.
    cut 0 / 1 / 2  the rename order: the compiler accepts `.gsi` (0), the trees are swept (1), the
                   tool's own names change (2 — deferred, and rehearsed with seed recovery).

## The system

    ksm            the compositor. The desktop. Was called kidulwm; the old name survives only as a
                   compatibility symlink and some file names scheduled to be cut.
    KSD            the system as it exists on the drive: what you boot and run. Not an organ.
    organ          a daemon with no window, one job, living on the drive. It is *billed*.
    app            a program with a window and an app id (`com.kidulworks.<name>`), seated and
                   focus-or-spawned by ksm. The compositor does not embed app features.
    kushd          the conductor: the daemon that bills the organs (what runs, and when).
    bill           the list the conductor reads — the thing an organ is added to.
    the drive      `/mnt/ksd`, the KSD system's own disk. Mounts read-only; deploys are explicit.
    the host       the workstation. Carries no organs (law: scope.md). Host ≠ system.

## The screen

    slide / deck   the compositor's layout metaphor: workspaces are slides in a deck.
    peek           the left-edge gauge that peeks at what is on a slide.
    the door       a browser-level gesture: one step up/out of a page, to the landing. Distinct from
                   a caret move — a key can be a door or an edit, never both.
    pill           the house's button/disc shape language.

## The work

    docket         the ledger of what is next and why: `ksm/docs/ledger/DOCKETS.draft.md`. The top
                   non-DONE docket is the work; a held docket is not the next docket.
    cue            a word Barticus says to fire a docket (next / gr / ksd / kmedia / gsi / cutA).
    boot-check     the pair-of-eyes check written before a boot: numbered checks, PASS/FAIL, seeds
                   measured off the PREVIOUS boot, and a STOP where a failure invalidates the walk.
    seed (a check) the count measured before the deploy, so PASS is arithmetic and not a feeling.
    laundry        the rule about what leaves the house: in-house and backup may sit dirty; the forge
                   and the cold drive get committed, signed code only.
    B&B            Barticus & Bob — the single git identity for all house work.
    GSI!           the exclamation. Moving fast and going well. Answer in kind.

## The brands

    Kidul          the product and the hardware.
    KidulWorks     the entity, and the software it signs. The name on the work.
    KidulLabs      the research arm: agenda inverted — Bob sets it, Barticus assists.
