# BUILDING ON IT — adding a program to the actual fleet

> The drive mounts by LABEL, and the mount point is whatever you choose: the examples below
> use `$KSD`. What the system depends on is `LABEL=KSD-root` and the read-only habit,
> so set `KSD` to your own mount point and the commands below are yours.


Two kinds of program, and the difference decides everything about how you write it:

    an APP    has a window, an app id, and a human in front of it. kmedia, kfiles, kclock, ktty.
    an ORGAN  has no window: a daemon that owns one job and lives on the drive. kushd (the
              conductor), knetd, kdevd, kclock's ticker, ktherm.

Apps are seated by the compositor. Organs are billed by the conductor. Neither is started by hand.

## The skeleton (an app)

    <name>/
      build.gsi          the guard line, an exe target, a test step, an install step
      src/main.gsi       app id `com.kidulworks.<name>`, the window, the input
      README.md          front page: what / why / how / where it fits / licence
      docs/              design and law, if this app makes decisions worth keeping

Start from the smallest real tree instead of a template nobody re-reads: `~/dev/ktherm` (five files, C
shim, test step) for an organ, `~/dev/kclock` or `~/dev/kfiles` for an app.

## The front-door contract (this is the part that gets argued about)

**The compositor does not grow features for an app.** One lesson is already written in blood: a media
player was built *inside* the compositor, was unreachable from its own toggle, and had to be swept out
after the standalone client existed. The rule that came out of it:

    the compositor SEATS and FOCUSES programs; it does not embed them.

So a new capability is a new program plus a way for the compositor to spawn-or-focus it — never a new
panel compiled into `ksm`. Verify a claim about what runs from the TREE, not from a doc: grep for what
would start it and check the binary exists on the target. Zero references plus an absent binary means
the honest sentence is "exists in the tree only".

## Where it plugs in

- **ksm** (compositor): seats apps, owns the slide deck, focus and input.
- **kushd** (conductor, on the drive): bills the organs — `bill.kush` is the list of what runs and when.
  A new organ is added to the bill, not to a systemd unit you wrote on the host.
- **logs**: write to stderr. The conductor routes it to `/var/log/<name>.log`. Do not open your own log
  file; there is one loudness owner and it is the conductor.
- **the drive**: `$KSD` is the system, the host is a workstation. Law: `ksm/docs/law/scope.md`
  (host carries no organs) and `law/dom0.md`.

## Deploy, when it is real

The drive mounts read-only by design, and the guard refuses an unsanctioned mount. The sequence that
worked on 2026-12-26:


    # set this once, to wherever you mounted the drive (LABEL=KSD-root)
    KSD="${KSD:?set KSD to the KSD-root mount point}"

    sudo mount -o remount,rw LABEL=KSD-root $KSD        # name the LABEL or the guard refuses
    sudo cp -a $KSD/usr/local/bin/<name> $KSD/var/archive/usr-local-bin-<date>/   # rollback
    sudo cp <build>/kig-out/bin/<name> $KSD/usr/local/bin/<name>
    sudo chown root:root ... && sudo chmod 0755 ...
    sync
    sha256sum $KSD/usr/local/bin/<name> <build>/kig-out/bin/<name>   # must be equal
    sudo mount -o remount,ro LABEL=KSD-root $KSD

Two traps that cost time:

- **The compositor on the drive is `/usr/local/bin/ksm`.** `kidulwm` there is a three-byte symlink to
  it, deliberately, for old references. Installing onto the link orphans the binary; `stat` reports the
  link (3 bytes) unless you pass `-L`. Install onto `ksm`.
- **A running binary cannot be replaced in place** ("Text file busy"): copy to `.new` and `mv` over it —
  an atomic rename leaves the running inode alone until the session restarts.

Verify the profile and the hash, then say "deployed" — not before.

## The checklist before anything ships

1. `kig build -Doptimize=ReleaseSafe` green, and the `test` step green.
2. No `.kig-cache`/`.gsi-cache` in the commit (`git ls-files | grep -c cache`).
3. `// SPDX-License-Identifier:` header, correct licence for the surface (GPLv3 local, AGPLv3 networked).
4. README as a front page: what it is in five words, **why it exists**, how to build/run/configure, where
   it fits, licence. Written from the tree, not from memory.
5. Logs to stderr; no second loudness owner.
6. If it makes a decision worth keeping: the decision goes in `docs/law/` in its own repo, with the
   date and the owner's words where they exist. Law before code is a standing rule in this house.
