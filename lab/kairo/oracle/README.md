# THE ORACLE — vendored, pinned, and small

The bench in `../proof` does not draw against system cairo any more. It draws against **this**, built from
release tarballs, linked statically, and gated by a hash of its own output.

    cairo    1.18.6
    pixman   0.46.4

    cairo-1.18.6.tar.xz   1c767308174337a74694da0f3ec069c271452163a1ef4540964c50c301f157d4
    pixman-0.46.4.tar.gz  d09c44ebc3bd5bee7021c79f922fe8fb2fb57f7320f55e97ff9914d2346a591c

`src/` (the unpacked trees) and `inst/` (the built libraries) are build products and are not tracked. The
recipe is tracked; that is the rule — the cookbook goes in the house, the kitchen does not.

## Rebuild it from nothing

    cd ~/dev/aig/lab/kairo/oracle && mkdir -p src inst && cd src
    curl -sSLO https://cairographics.org/releases/cairo-1.18.6.tar.xz
    curl -sSLO https://cairographics.org/releases/pixman-0.46.4.tar.gz
    sha256sum *.tar.*            # must match the two lines above; if not, stop

    tar xf pixman-0.46.4.tar.gz && cd pixman-0.46.4
    meson setup build --prefix=../../inst -Ddefault_library=static --buildtype=release \
      -Dtests=disabled -Ddemos=disabled -Dgtk=disabled
    ninja -C build && ninja -C build install
    cd ..

    tar xf cairo-1.18.6.tar.xz && cd cairo-1.18.6
    export PKG_CONFIG_PATH=../../inst/lib/pkgconfig
    meson setup build --prefix=../../inst -Ddefault_library=static --buildtype=release \
      -Dpng=disabled -Dzlib=disabled -Dfreetype=disabled -Dfontconfig=disabled \
      -Dxlib=disabled -Dxcb=disabled -Dxlib-xcb=disabled -Dglib=disabled \
      -Dspectre=disabled -Dsymbol-lookup=disabled -Dtests=disabled -Dlzo=disabled \
      -Dtee=disabled -Dgtk_doc=false
    ninja -C build && ninja -C build install

Two static archives result: `inst/lib/libcairo.a` and `inst/lib/libpixman-1.a`. `proof/build.zig` links
those two by path, plus libc and libm. Nothing else. `ldd` on the bench binary names no cairo and no
pixman — the ruler is inside the test.

## What it deliberately cannot do, and why that is right

No PNG, no zlib, no freetype, no fontconfig, no X, no GLib, no XML, no tee, no LZO. The oracle has to do
exactly one job: turn a path into pixels. Everything else it could do is a dependency that would have to
be trusted, versioned and rebuilt, and none of it can change a span.

Two consequences worth knowing:

- `cairo_surface_write_to_png` does not exist in this build. The bench dumps PPM with its own writer,
  through libc stdio. A diagnostic must not be the reason a dependency comes back.
- There is no text in the oracle yet. Text is measured when the bench has a text rung; until then a glyph
  is not part of the parity story, and pretending otherwise would be a gap dressed as coverage.

## How the bench knows the ruler has not moved

Two pins, both in `proof.kig`:

- `PIN_ORACLE_VER` — `cairo_version_string()` must be exactly `1.18.6`.
- `PIN_FRAME_HASH` — FNV-1a over the raw bytes of the reference frame. `0xbdace988668ea27d` today.

The second is the one that matters. A version number is a claim; a hash of the output is evidence. If
somebody rebuilds cairo with different flags, or the tarball is replaced, or a patch level moves a
rounding, the frame hash changes and the bench fails **before** it reports a single parity number.

    FAIL oracle-bytes: frame hash 0x... != 0x... (the ruler MOVED — re-derive the numbers, do not adjust
    the pin)

That instruction is the whole point of the file. When the ruler moves, the numbers are re-derived and the
law's table is amended in the same commit. The pin is never nudged to make a build green.

## The proof that vendoring changed nothing

The vendored build reproduced every figure the system-linked bench had already measured, to the pixel:

    C1 rect 0 · C2 chamfer 0 · C2 subpixel 0 · C2 64-gon 4 · C3a glass max 5 / 58 px ·
    C3b damage 0 · chamfer AA max 7 / 88 px · circle AA max 12 / 253 px

Same version, same flags in spirit, identical bytes out. That is what makes the vendored oracle usable as
a ruler rather than merely as a second opinion.

Wall-clock is a different matter: on this workstation the load and the powersave governor move the fill
ratio between about 3.0x and 4.4x without a line of code changing. Parity is the gate; time is a signal.
