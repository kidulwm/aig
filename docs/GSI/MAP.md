# MAP — the fleet, where it lives, and what it is for

The table is measured, not remembered: file counts are `git ls-files | wc -l` on 2026-12-26.
Remotes: `origin` = the forge home when one exists, `vault` = the in-house bare mirror.
A clone with `vault` only is a repo that was retired from the forge on purpose — pushing to `origin`
there answers "Cannot find repository", and that is the map working, not a fault.

| repo | files | remotes | what it is |
|---|---:|---|---|
| `ktty` | 5956 | vault | the terminal — a ghostty fork. NOT written in GSI; keeps its own build.zig. |
| `kidulgames` | 904 | vault | the workshop: company template, per-seat dockets, the games. |
| `ksm` | 629 | origin,vault | the compositor — the desktop itself (wlroots 0.20, Zig). Also the house's law and ledger. |
| `kidul-browser` | 161 | vault | browser shell: kbrowser, the kpage renderer, the kweb tier. |
| `kmedia` | 132 | vault | media player app (WALL, expansion) + kplayd, the playback daemon. |
| `kidulkey` | 44 | vault | the signing root (device proofs). |
| `kidul-assets` | 35 | vault | the system asset store: one asset, read by more than one app. |
| `knetd` | 34 | vault | network daemon, Zig + netlink. No NetworkManager, no polkit. |
| `ksound` | 29 | vault | audio. |
| `kbrain` | 28 | vault | kbrain-ui / bobPI — face and input app. |
| `kfiles` | 22 | vault | the file-browser slide. |
| `kushd` | 19 | vault | the conductor: bills and supervises the organs; owns the input allowlist. |
| `kdevd` | 17 | origin,vault | device daemon. |
| `kweather` | 17 | origin,vault | weather organ. |
| `ksignals` | 15 | vault | signals. |
| `kslide-template` | 15 | origin,vault | slide template. |
| `kiduldm` | 13 | origin,vault | the display manager (login). |
| `kboot` | 11 | origin,vault | the bootloader. |
| `kcell` | 10 | origin,vault | cells. |
| `klipd` | 10 | vault | clipboard daemon. |
| `ksd-golden` | 9 | vault | the golden image record. |
| `ksd-kernel` | 9 | vault | kernel list / build. |
| `kpid` | 8 | vault | the PI daemon. |
| `knowledge` | 7 | origin,vault | the public Why Book — the docs a stranger reads. |
| `kvaultd` | 7 | vault | vault daemon. |
| `kclock` | 6 | vault | the wall clock and its ticker. |
| `ktherm` | 5 | vault | thermal organ: the fan curve that leads the heat instead of chasing it. |
| `kchat` | 2 | vault | XMPP chat — users adopt it first. |

## The compiler

`AIG/aig` is the compiler's tree (a Zig fork, pinned). It is not in the table above because it carries
upstream's history and its own `build.zig`; our delta lives in `patches/`. The artefact is
`AIG/aig/kig-out/bin/kig`.

## Where to look for the authoritative map

- `ksm/docs/ops/repo-homes.md` — which repo lives on which forge, every remote name, the GitHub side.
- `ksm/docs/ops/PUSH.md` — the push order and the failure table.
- `ksm/scripts/estate.py` — per-repo head, signature, dirty count, how far the vault and forge really are.
- `ksm/docs/ledger/` — what is next (DOCKETS), the index, and the censuses.

If these disagree with a clone, the clone is right and the doc is stale. Fix the doc.
