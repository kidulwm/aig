# KAIRO — the Cairo factor

KidulLabs task 1. Status: PLAN (research), not law. Author: bobdotrix (lab lead);
Barticus is the lab's assistant on it — hands, money, body, outside world.
Home: the lab, because that is where an experiment that may fail belongs (aig/lab).
It becomes house code only through the crossover gate, and only if it earns it.

## 1. The seat: what Cairo is to this house, in numbers

    cairo        1.18.6   (/usr/lib/libcairo.so.2.11806.6)  LGPL-2.1 / MPL-1.1
    pixman       0.46.4   underneath it, the actual rasteriser
    freetype              the glyph outlines, already driven by us directly
    our surface  83 distinct cairo_* functions across KidulWM/src, kmedia/src,
                 kidul-browser/src; four modules in KidulWM/build.zig link it
                 (dm_c_translate, dm_c_mod, face_mod, c_kmedia_mod)

Every pixel this house puts on glass goes through those 83 functions: the pills, the
glass, the chamfers, the braille dots, the wall's posters, the browser's page. It is
the last big foreign thing in the pixel path — the one dependency whose limits are
silently our limits, because nobody looks inside it.

THE CAIRO FACTOR, named: a dependency so deep in the stack that it stopped being
visible, whose behaviour we have learned to work around instead of own. We draw
*around* Cairo today — five stacked gradients to fake a frosted panel, a hand-tuned
list of glyph sizes that survives hinting, `cairo_stream decode` for images — and
every workaround is a sentence in our code saying "the library will not do this".

## 2. Why own it (and what the house already wants from it)

Three asks that are already in our ledgers and have no home unless we own the
renderer:

  1. DOTRIX / BRAILLE AT SMALL SIZES. A dot must be a dot at 6 px, not grey mush.
     Cairo's antialiasing is font-and-size blind; our braille cells need AA policy we
     choose, per glyph, per size.
  2. THE GLASS. The frosted panel and its inner glow are five gradients stacked until
     they look right. A real operator (`kairo_paint_glass`) is one call, one place to
     tune, one thing to prove.
  3. NO COPY IN THE PIXEL PATH. A window's pixels should come from the compositor's
     own buffer (GBM/DMABUF), not be redrawn into an image surface and copied. Cairo
     has no such surface for us; we already import dmabufs in the render buffer.

None of that is a rewrite of Cairo. It is ownership of the layer ABOVE its
rasteriser: surfaces, AA policy, operators, the font hand-off — which is exactly the
part the house already has opinions about.

## 3. The shape of the task — the provider rule applied to a library

The rule that keeps this cheap: take what the library does not provide, own it; add
nothing it already provides. Cairo's tessellator and pixman's rasteriser are GOOD and
are not our business. What we own is:

    the SURFACE layer      what a drawing target is (image, shm, dmabuf)
    the AA policy          how a shape and a glyph agree with the pixel grid
    the OPERATORS          glass, glow, the house's compositing verbs
    the FONT hand-off      we already hand it a FreeType face we made ourselves
                           (face.kig:142, cairo_ft_font_face_create_for_ft_face —
                           never a family-name request); keep that, extend it
    the BUILD              Kairo compiled by Kig, not by meson at ship time

And what we explicitly do NOT do: no PDF/SVG/X11/quartz backends (we build them out),
no new tessellator, no pixman fork, no rewriting of text shaping.

## 4. Stages, each with a gate

### Stage A — PARITY (the only stage that must be perfect)
Vendor 1.18.6 into the lab, prove the tarball, build it static with the backends we
use only, and link KidulWM's four cairo modules against it behind `-Dkairo`.

GATE: every pixel harness we already have (usersbar-test, home-test, chrome-test,
eyes-test) run against Kairo must produce output that differs from the Cairo build by
ZERO pixels — not "looks the same". Then one boot with nothing else changed, judged by
Barticus on the glass.

Why this gate is the whole safety story: a drop-in that provably draws the same cannot
surprise a person, and we already have the instruments because the house measures
pixels instead of trusting eyes.

### Stage B — THE NAME
`libkairo.so.0`, `kairo.pc`, `include/kairo/`, and symbols `kairo_*`. The rename is
mechanical (83 functions, scripted, reviewed once) and it is what makes the two
libraries coexist: a host tool or a Python binding may keep using system cairo, and no
process can end up with two libraries exporting `cairo_*` and interposing on each
other.

Decision recorded here so it is not re-litigated: we RENAME, we do not keep cairo's
symbols under a private soname. Cheap now, protects the whole tree later.

GATE: `nm -D libkairo.so | grep -c ' T cairo_'` = 0 and `pkg-config --modversion
kairo` answers; KidulWM builds and its harnesses are still 0-diff.

### Stage C — THE HOUSE LAYER (the research; may fail, and that is allowed)
  1. `kairo_surface_create_dmabuf` — draw straight into the compositor's buffer.
  2. `kairo_glyph_dots` — braille/dotrix rendering from the outline, our AA, our grid.
  3. `kairo_paint_glass` — the frosted panel as one operator with its own parameters.
  4. DETERMINISTIC RASTER — same input, same bytes, on any box, with no dependence on a
     system fontconfig or hinting default. (Today parity is a gate only if the
     rasteriser is deterministic; that is a property we want badly enough to own.)

GATE: one harness per feature that measures the property, not the look — dot roundness
at 6 px (a pixel-count and symmetry test), glass as a function of its parameters,
dmabuf import with no copy (proved by drawing into a buffer we can hash before and
after).

### Stage D — THE TOOLCHAIN
Kairo built BY Kig: C sources compiled in our build graph, no meson at ship time, the
way every other house artifact is built. Until D lands, A–C build with meson in the
lab and the resulting static library is linked by our build.zig; that is a scaffold,
not the shape.

GATE: `kig build` produces libkairo with no meson in the loop; the parity harness still
0-diff.

## 5. Licence, and why the name changes

Cairo is LGPL-2.1 / MPL-1.1 — both compatible with the house's GPL, and LGPL's relink
obligation is satisfied trivially because we ship source. A fork KEEPS those licences
and the notices (a lab experiment does not get to be more permissive than its parent);
we add the house's authorship line beside them. The rename is not a legal dodge: it is
how a caller knows which renderer it got, and it is the only way two of them can live
in one image.

## 6. What it costs, honestly

    A + B   one working session (vendor, build static, rename, parity harnesses)
    C.1     one session to a first dmabuf surface; the copy it removes is measurable
    C.2     the dot glyphs are RESEARCH: a week of sessions, and a real chance it is
            not better than hinted Freetype. It is the one item that may be killed.
    C.3     small: the glass is already five gradients, so the operator is arithmetic
    D       one session, and it can wait for A–C to be worth keeping

The lab's authority is inverted here on purpose: I set this agenda, and if stage C.2
fails, the honest result is "we own the surface and the AA, Cairo stays the
rasteriser" — which is still the Cairo factor answered, because the thing we cannot
see is then the thing we ship.

## 7. First move (this week, if the kernel night leaves time)

    aig/lab/kairo/            the vendored tree (1.18.6, sha recorded in this repo)
    meson --default-library=static, backends: image + nothing else we do not draw with
    KidulWM: -Dkairo=<path>  links libkairo.a through our four cairo modules
    then: usersbar-test, home-test, chrome-test, eyes-test -> 0 differing pixels

If the first harness differs by any pixel, the difference is a FINDING and it is
written down before any further work: it means our furniture depends on a Cairo
default nobody chose.

## 7a. Second axis — KWAYLAND (the wire, and the words on it)

Barticus, 2026-12-21: "why not wayland while your there 'if we still use it?'". We do,
and it is the thinner fork of the two.

    libwayland          1.26.0  (client, server, cursor, egl)   MIT
    wayland-protocols   1.49
    wlroots             0.20    (system headers; the drive already carries OUR patched build)
    our clients         KidulWM links wayland-client, wayland-cursor, wayland-egl,
                        wayland-server across eight modules

WHY IT IS CHEAP: libwayland exports a small C surface (~40 functions), and the actual
protocol vocabulary is GENERATED from XML — which we already vendor ourselves
(`KidulWM/protocol/`, `kidul-settings-tray-v1.xml` is ours). So a fork's rename is a
soname, an include path and a header alias, not a symbol migration like Cairo's 83.

WHY IT IS WORTH MORE THAN IT LOOKS: the transport is not the prize; the WORDS are. Our
shell speaks to clients today through xdg-shell plus an ad-hoc control socket that
carries `at_home`, `bar`, `depth`, `face`. Every one of those is a protocol that should
exist as a protocol — versioned, introspectable, documented, with our own object names.
Kwayland makes the house's shell semantics part of the wire instead of a comment in an
app's source.

WHAT WE DO NOT DO: we do not fork wlroots. It is a compositor toolkit measured in
hundreds of thousands of lines, it renames things between minor releases, and owning it
buys nothing the house cannot get by pinning and patching it (which the drive already
does). Kwayland owns the WIRE and the PROTOCOLS; wlroots stays the machinery behind our
own scene, pinned, patched, ledgered.

GATES, same method as Cairo:
    A  vendored 1.26.0 built static; KidulWM links it; the compositor boots, every
       client connects, and our `at_home`/`bar` declarations still land in
       kushd-spawn.log — proved by the log line, not by the absence of a crash.
    B  libkwayland-client/-server, `kwayland.pc`, headers under include/kwayland/;
       coexistence with system libwayland proved by one headless run of each.
    C  the house protocol set: `kidul-shell-v1` (focus, deck, column depth),
       `kidul-bar-v1` (the app's bar declaration that today rides the control socket),
       `kidul-cell-v1` (what a cell may ask the host for). Research, and it can fail.

Stage D pays for both forks at once: one house build system for C — Cairo and
libwayland built BY Kig — is the real lab deliverable, because after it, "we own it"
means "we compile it", not "we patched a package".

## 7b. THE JOINT — why these two are one project, not two

Barticus: "as the 2 are probably connected in some ways ???". They meet at exactly one
place, and it is the place that matters:

    a wl_buffer on one side        (Kwayland: wl_shm + linux-dmabuf)
    a cairo_surface on the other   (Kairo: the surface layer, the dmabuf surface of §3)

Today that seam is a copy: the compositor's clients draw into a software buffer and it
is blitted. Kairo's `kairo_surface_create_dmabuf` (Stage C.1) and Kwayland's
`linux-dmabuf` support are the two halves of the same seam, and a session that builds
one without the other builds half a bridge. So the lab treats them as ONE line of work:

    THE SINGLE PROOF at the joint: draw one frame into a dmabuf through Kairo, present
    it through Kwayland's linux-dmabuf, and hash the bytes the compositor receives
    against the bytes Kairo drew. Equal hashes = no copy, no conversion, no surprise —
    the house's kind of proof, and it exercises both forks in one boot.

Three other things they share, which is why Stage D is the real deliverable: both are C
libraries (one build system, built by Kig); both need the same parity discipline
(zero-diff pixels / a boot log line); and both are "the last foreign thing in a path
the house already owns".

Order inside the lab: Cairo first, because it is the bigger dependency and its parity
gate is already instrumented. Kwayland rides Stage D's build and then the joint proof.

## 8. Not this

No new graphics stack, no GSK/Skia/Vello detour, no "rewrite the renderer in Zig" —
that last one is the trap that would eat a year and lose the 0-diff gate. Kairo is
Cairo with a house inside it.
