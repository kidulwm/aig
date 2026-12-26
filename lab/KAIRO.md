# KAIRO — the materials (v2)

**THE RULE IS LAW:** `KidulWM/docs/law/aa-rule.md` (LOCKED 2026-12-23, Barticus, GSI) fixes the AA
rule, the measured gate, the mandated rasteriser shape and the bench witness. This plan is the
campaign around that law — it may not contradict it.

KidulLabs task 1. Status: PLAN (research), **not law** — it becomes house code only through the
crossover gate, and only if it earns it. Home: the lab (`aig/lab`), because that is where an
experiment that may fail belongs.

**v2 — RE-CUT 2026-12-23 after Barticus's steer, and after the first bite was MEASURED.** Author:
bobdotrix (lab lead); Barticus is the lab's assistant on it — hands, money, body, outside world.
v1 (2026-12-21) is in git history (`405407b`); its surviving detail is cited, not repeated.

---

## 0. The steer, verbatim

Barticus, 2026-12-23:

> "Cairo into Kig"Kairo" is the next step --> & even better is to eliminate the need the Kairo to be
> named at all & "it just becomes part of Kig's code" ... the same with wayland ... all the things we
> want from it "& nothing more" turned into part of Kig's language ... & always looking to get rid of
> crap we dont need ... minimalism WITHOUT sacrifice ... what is going to give us the crystal clarity,
> silky movements with the lightest power drain on risc-v ... if we fail we fall back to here! & start
> again on another trajectory"

And the line that makes it a workable brief rather than a wish:

> "I havent looked at them BUT the c libraries & the Cairos & waylands would all carry stuff that we
> will never have use for BUT some we cant do without"

Split every dependency into *what we cannot do without* and *everything else*; own the first, delete
the second. That is the whole method.

---

## 1. WHAT THIS RE-CUT REVERSES — my own words, two days old

v1 §8 said, in bold:

> "No new graphics stack, no GSK/Skia/Vello detour, no 'rewrite the renderer in Zig' — that last one
> is the trap that would eat a year and lose the 0-diff gate. **Kairo is Cairo with a house inside
> it.**"

v1 §3 said:

> "Cairo's tessellator and pixman's rasteriser are GOOD and are not our business."

**SUPERSEDED BY §0.** Both are dead as destinations. I wrote them, and they were right for the goal
they were written for: v1 was optimising *replace a dependency without changing a pixel*, and a
rewrite is the one move that cannot pass a 0-diff gate.

What changed: the goal is no longer "replace cairo". It is **one language** and **determinism on
silicon we cannot buy yet**. Both are properties of the *rasteriser*, not of the layer above it.

The trap I was guarding against was **rewrite without an oracle**. This cut builds the oracle first
(Stage A) and keeps it in the lab forever as the reference we diff against. The fork stops being the
destination and becomes the instrument.

---

## 2. THE FIRST BITE, MEASURED — this is the rock

Before a sentence of law, the bench was built and run (`aig/lab/kairo/proof/`, one binary, one run):

    the oracle     cairo 1.18.6, system, arm's length — nothing vendored yet
    the challenger a Kig scanline rasteriser: SUB=8 sub-scanlines, analytic x-overlap, integer
                   premultiplied OVER, bbox as the damage, rolling row buffer, solid-middle fast path
    the surface    420x320 ARGB32, cairo's own stride (1680), same colour, same geometry
    the geometry   a chamfered rect 340x248 (the pill/tab shape) and a circle r=92

| measurement | result |
|---|---|
| **PARITY, straight edges** | max delta **7/255**, mean 0.003, **88 of 134,400 px differ by >2 (0.065%)** |
| **PARITY, curves** | max **12/255**, mean 0.008, 253 px >2 (0.188%) |
| **FILL speed** | cairo 0.010 ms · kig 0.032 ms → **3.1x slower** |
| **BLIT speed** | cairo 0.010 ms · kig 0.003 ms → **3.0x FASTER** |
| controls | cairo full-surface paint 0.007 ms; cairo NO-AA fill 0.006 ms |

### What that proves, and what it does not

**Parity is a real target, not a hope.** My own draft an hour before this bench conceded "byte-parity
on AA is impossible; accept a bounded delta". The measurement says the bounded delta is *tiny*: seven
levels on a hairline of edge pixels, 0.065% of the surface. The concession survives in weaker form —
we will never be byte-identical on an antialiased edge — but "unattainable" was wrong, and the number
is now the gate instead of the excuse.

**The fast shape of the rasteriser is known, and it took three failures to find.** Each cut is a rule:

| cut | structure | parity | fill |
|---|---|---|---|
| 1 | full-image coverage buffer; `(hi-lo)*255/SUB` truncated per sub-row | max 12, **60% of px** | 98x slower |
| 2 | exact coverage (255-units, divide once), bbox as damage | max 7, 0.065% | 94x |
| 3 | rolling row buffer instead of a full-image buffer | max 7, 0.065% | 65x |
| 4 | + **solid-middle word fill** (interior written once, not per sub-row) | **broken: max 184** | 1.65x |
| 5 | sorted crossings + band-limited clear and scan | max 7, 0.065% | **3.1x** |

    TRAP 1 (mine).  255/SUB truncated per sub-row loses 7/255, so the WHOLE fill comes out 2.7%
                    translucent — mean delta 2.4 on every interior pixel. Accumulate in 255 units,
                    divide once, round to nearest.
    TRAP 2 (mine).  Crossings arrive in EDGE order, not left to right. The solid-middle band
                    computed from unsorted ends painted the entire bbox row: max delta 184. Sort the
                    pair — two comparisons.
    TRAP 3 (mine).  A full-row clear and a full-row scan that finds nothing cost 30x. Clear and scan
                    the BANDS ONLY. This is the tattoo lesson (clip to the footprint) at pixel level.

**It does not prove the frame.** A frame is not a fill. Our own bezel note measured where a frame
actually goes: 444 gradient-shaded balls, 10.66 ms in one fill-loop, and the fix was blits and clips.
On blits we are **3x faster than cairo**; on fills 3x slower. A blit-heavy frame therefore comes out
ahead and a fill-heavy one comes out behind — which is why Stage C is gated per operator, and why the
per-frame instrument decides, not a microbenchmark.

---

## 3. THE MATERIALS — the house that outlasts us

| # | material | today | becomes | why it outlasts us |
|---|---|---|---|---|
| 1 | THE SURFACE — what a drawing target is | cairo's `cairo_surface_t` (image, shm) | ours: image, shm, **dmabuf** | a window's pixels come from the compositor's buffer, never a copy |
| 2 | THE PATH — geometry | cairo's tessellator | ours: move/line/curve/arc/rect; stroke with joins and caps | the chamfer, the pill, the braille cell are all paths |
| 3 | THE RASTERISER — path → coverage | **pixman**, invisible inside cairo | ours, in Kig: integer coverage, fixed-point geometry, solid-middle fast path, band-limited composite | the one thing in the pixel path nobody in this house can see |
| 4 | THE AA RULE — how a shape agrees with the grid | cairo's default, unchosen | **one written rule** (SUB sub-scanlines, analytic x-overlap, round once), ours, per size | a dot must be a dot at 6 px; AA is policy, not taste — measured drift from the oracle: max 7/255 |
| 5 | THE OPERATORS — compositing verbs | cairo's 30; we use 4 | ours: OVER, SOURCE, CLEAR, DEST_OUT + **the glass** | four verbs and one house verb; the glass is one call, not five stacked gradients |
| 6 | THE GLYPH — outlines → pixels | freetype outlines, cairo rasterises | freetype reads the file (**named debt**), **our** rasteriser and cache draw it | dotrix/braille IS a glyph question; cache keyed (glyph, size, subpixel x, subpixel y) |
| 7 | THE WIRE — client ↔ shell | libwayland + libwayland-server | ours: connect, fd, object wire, shm/dmabuf pool, surface, xdg + layer shell, seat | and the *words* become house protocols: `kidul-shell-v1`, `kidul-bar-v1`, `kidul-cell-v1` |
| 8 | THE BUILD — who compiles it | meson at ship time | **Kig**, in our build graph | "we own it" must mean "we compile it", or one language is a fiction |
| 9 | THE ORACLE — the reference we diff against | — | vendored cairo 1.18.6 + pixman 0.46.4, static, **lab only, never shipped** | it is what makes replacing the rasteriser safe instead of brave |
| 10 | DETERMINISM — same input, same bytes, any box | nobody's: fontconfig, hinting, the CPU's SIMD | ours: integer coverage, no FPU dependence in the pixel path | byte-diffing is our whole proof method; on silicon we cannot test, it is the only guarantee we can make |

Named debts we choose and write down: **freetype** (glyph outlines), **the kernel**, and the two
already in `law/scope.md` (`getaddrinfo`, video codecs). Everything else on the census is ours.

**Licence (v1 §5, unchanged):** cairo is LGPL-2.1 / MPL-1.1, both compatible with the house's GPL and
trivially satisfied because we ship source. A fork keeps those licences and notices — a lab experiment
does not get to be more permissive than its parent. The rename to `kairo_*` is how a caller knows which
renderer it got, and the only way two of them can live in one image.

---

## 4. RISC-V — yes it matters, and not where people expect

Four places, and only one is about instructions.

1. **NO FPU ON THE PIXEL PATH.** Measured today: 3,708 `f64` references across 110 drawing files —
   layout, geometry, every ring radius. Free on x86 and on ARM-with-FPU; on a low-power RV core without
   one it is a software-float call in the inner loop. Rule: floats may live in layout and UI, never
   inside a coverage loop. Fixed-point (24.8 geometry, 8.8 coverage), decided here, once.
   *The bench already leans on this: the per-sub-row `f64` division is the largest remaining cost in
   the fill, and replacing it with a fixed-point edge walk is the next optimisation, not a rewrite.*
2. **BYTES TOUCHED IS THE POWER BILL.** "Silky at the lightest drain" is not won by clever
   instructions; it is won by not touching memory you do not need. Cairo repaints whole surfaces; the
   house repaints **damage**, in **tiles**, into the buffer the compositor already owns (materials
   1 + 7). The bench's Trap 3 is this rule proved in miniature: a full-row scan that finds nothing
   cost 30x.
3. **VECTOR IS A KERNEL, NOT A COMPILER FLAG.** The span loop is one Kig primitive with a portable body
   and a per-target kernel — RVV on RV, NEON on ARM, scalar everywhere. Never depend on a C compiler
   auto-vectorising for us; the day we port, the vectoriser will not be there.
4. **DETERMINISM ACROSS ARCHITECTURES — the real gift.** Integer coverage means the same bytes on ARM
   and RV, so we develop on the workstation and *prove* on the drive/TV, and the byte-diff gate keeps
   working on hardware we will not own for years.

Deliberately not on the list: our own DRM/GBM/KMS layer. That is the machine, not the house;
`law/dom0.md` already draws the line.

---

## 5. STAGES, EACH WITH A GATE

### Stage A — THE ORACLE (v1's Stage A; its purpose changed)
Vendor cairo 1.18.6 + pixman 0.46.4 static into `aig/lab/kairo/`, image backend only (build out PDF,
SVG, X11, quartz, script, tee). Sha recorded in the repo. Link the existing harnesses
(`usersbar-test`, `home-test`, `chrome-test`, `eyes-test`) behind `-Dkairo`.

**GATE:** output differs from system cairo by **zero pixels** — and it must FAIL first (force a wrong
default, watch a pixel move), so the gate is known to be live.

**STATUS 2026-12-23 — DONE, and the gate was proven directly.** Vendored as specified: cairo 1.18.6 +
pixman 0.46.4 static, image backend only, tarball sha256 in the repo, recipe in
`lab/kairo/oracle/README.md`. The proof is the strong form: the same bench built TWICE — once against
system cairo (`ldd` shows libcairo), once against the vendored archive (`ldd` shows no cairo at all) —
produces the SAME reference frame, FNV-1a `0xbdace988668ea27d`, and 15/15 checks green both times. Zero
pixels differ. The oracle is now pinned by its version AND by a hash of its own output, so a rebuild with
different flags is caught by the same test that catches a wrong version; both pins negative-tested
(wrong version -> exit 1; one nibble off -> exit 1).

**And it was carried to the target the same night.** The bench binary was copied into the KSD drive's
tree and run chrooted into that rootfs: reference frame hash `0xbdace988668ea27d`, all fifteen checks
green, every parity figure identical to the host's. The drive was mounted read-write only long enough to
place and remove that one file, and returned to read-only — and a full 3.2G backup of the rootfs was
taken first, so the experiment could not hurt what it tested.

Still open from this stage's text, and deliberately so: the four app harnesses (`usersbar-test`,
`home-test`, `chrome-test`, `eyes-test`) behind `-Dkairo`. They belong with the landing, not with the
oracle — the oracle's job was to stop being someone else's library, and it has.

### Stage B — THE HOUSE LAYER (v1's Stage C; still cheap)
`kairo_surface_create_dmabuf`, `kairo_paint_glass`, `kairo_glyph_dots` — the three asks from v1 §2 the
house already had and no library would answer.

**GATE:** one harness per feature measuring the property, not the look — glass as a function of its
parameters; dmabuf import proved by hashing the buffer before and after; dots by pixel-count and
symmetry at 6 px.

### Stage C — THE RASTERISER IN KIG (the bench's shape, hardened)
Operator by operator, behind the oracle; each with one flag, one harness, one commit:

    C1  solid fill + OVER/SOURCE on opaque      gate: 0-diff (no AA exists to differ)
    C2  rect / round-rect, no AA                gate: 0-diff
    C3  AA fill of a path                       gate: max delta <= 7 on <= 0.065% (MEASURED today)
    C4  strokes, joins, caps                    gate: the same bounds, applied to the stroke rule
    C5  surface pattern + matrix + filter       gate: 0-diff axis-aligned, bounded rotated
    C6  groups / alpha                          gate: 0-diff
    C7  glyphs through the same rasteriser      gate: bounded vs the oracle + the dot test
    C8  the glass as a native verb              gate: byte-identical to Stage B's version

**No sub-stage may be slower than the oracle for its own operation**, and the number that matters is
the FRAME, not the call. The per-call timers from the bezel note are the instrument.

### Stage D — THE GLYPH, PROPERLY (§6)
### Stage E — THE WIRE (KWAYLAND, v1 §7a/7b; shape unchanged)
Vendor 1.26.0 static, link, prove `at_home`/`bar` still land in `kushd-spawn.log` (a log line, not an
absence of crash); then the house protocol set as real protocols. **New in v2:** the joint proof — draw
a frame into a dmabuf through Kairo, present it through `linux-dmabuf`, hash what the compositor
receives against what Kairo drew. Equal hashes = no copy, no conversion.

### Stage F — THE BUILD BY KIG (v1's Stage D; now the point)
Cairo-then-Kairo compiled by Kig, no meson at ship time; then Kwayland the same. After F, "we own it"
means "we compile it".

### Stage G — THE BASE (the fat, and the language)
Only after A–F, and alone (`law/toolchain.md` governs): replace the 33 named Zig std modules with
Kig-native primitives, then strip the compiler's base. Nothing else moves while it is in flight.

---

## 6. THE GLYPH QUESTION, ANSWERED PLAINLY

Barticus: "if the glyph rasteriser & instant parity are on the north star, it might be time to balls
and all into it."

Yes — and it is smaller than it sounds, because **a glyph is a path**. Once C3/C4 exist, the
outline→coverage machinery is already ours; a glyph adds only:

- **a file reader** — freetype today (named debt), replaced later by our own TTF-outline reader if the
  debt ever annoys us. Outlines only: no hint bytecode interpreter, which is where decades of other
  people's bugs live.
- **a grid policy** — the honest hard part. Hinted text at small sizes is why freetype looks right;
  without hinting we need snapped baselines, stem darkening, and the AA rule from material 4. v1
  flagged this as the item that might be killed (its C.2). It stays the risk — and it is the same risk
  the dotrix/braille work must face anyway, so it is not extra work, it is the same bite.
- **a cache** keyed (glyph id, pixel size, subpixel x, subpixel y).

"Instant" is available even where byte-parity is not: the cache is ours, so a glyph is rasterised once
and **blitted** thereafter — and blits measured 3x faster than cairo's.

---

## 7. WHAT THIS CUT DOES NOT DO

- No GSK/Skia/Vello detour. No new scene graph. No GPU renderer as the answer to a software problem.
- No fork of pixman (we replace it); no fork of wlroots (pinned, patched, ledgered — it is the
  machinery behind our scene, not our scene).
- No PDF/SVG/X11/quartz/script backends, ever, in anything we ship.
- No second renderer left alive "just in case". When a stage is proven fleet-wide, the old path is
  deleted in the same commit that flips its flag.
- No touching the compositor's server side in this cut. Its own campaign, later, alone.
- No new file formats, config, daemons. This is subtraction and ownership, not addition.

---

## 8. ORDER, AND WHAT IS ALREADY STANDING

    A (oracle) -> B (house layer) -> C1..C8 (raster in Kig) -> D (glyphs) -> E (wire) -> F (build) -> G (base)

**Already standing: the bench.** `aig/lab/kairo/proof/` builds under Kig (with the toolchain guard),
links system cairo as the oracle, and reproduces §2's numbers on demand:

    cd ~/dev/aig/lab/kairo/proof && ~/dev/aig/kig-out/bin/kig build && ./kig-out/bin/proof

It is not the campaign. It is the thing that says whether the campaign is possible — and it said yes.

---

## 9. RULINGS — ANSWERED 2026-12-23

Barticus: "yes to your recs >>> with gsi >>>". All four closed, and the AA rule is now house law
(`KidulWM/docs/law/aa-rule.md`, LOCKED 2026-12-23) with a witness that was negative-tested three ways.

- **A.** C1–C3 on the workstation; the RV cross-target after C3. **RULED yes.**
- **B.** FreeType stays a named debt through Stage D (no outline reader in D). **RULED yes.**
- **C.** The oracle is never shipped — lab and CI only. **RULED yes.**
- **D.** kclock/klipd first, then ktty, then the browser. **RULED yes.**

The recs are kept below as the record of what was asked, not as open questions.

- **A.** Stage C1–C3 on the workstation only, or the RV cross-target from C1? *Rec: workstation until
  C3; the RV target exists to keep the fixed-point discipline honest, not to gate C1.*
- **B.** FreeType stays a named debt through Stage D, or write the outline reader in D? *Rec: stay the
  debt. The outline reader is a week with no user-visible gain; the AA policy is where the value is.*
- **C.** Does the shipped build ever contain the oracle? *Rec: never. It lives in the lab and in CI; a
  binary that can link two rasterisers cannot prove which one it used.*
- **D.** When C is green, do ktty and the browser go first (they are the ones "begging", his word) or
  the oldest, steadiest surface? *Rec: kclock/klipd first (small, quiet), then ktty, then the browser —
  the page renderer should receive a proven rasteriser, not a moving one.*

---

## 10. HOME BASE — the pinned fallback

Pinned 2026-12-23, before any stage work:

    kidulgames   f0105dfa8429   the cabinet; the tattoo walk shipped off; 18/18 frames byte-identical
    KidulWM      72054938c671   the bezel note and the handoff
    aig          405407b105f4   this plan, v1

Fallback is `git checkout` of those three on a machine that still has system cairo and libwayland —
which is every machine we own, because **nothing in this plan removes them from the system. The lab
never modifies the house.** The failure mode is a wasted week in `aig/lab`, not a broken KSD.

---

## 11. WHAT THIS PLAN OWES

It owes Barticus an honest answer to "are you certain?", and the honest answer is now partly measured
rather than argued: **the census is certain, the bench is certain, the destination is a good bet with a
pinned fallback.** Stage A alone pays for itself (no system cairo, backends stripped, the house layer).
If C3 does not converge, the result is "we own the surface, the operators and the glass; something else
converts the paths" — still the Cairo factor answered, because the thing we could not see would then be
the thing we ship.
