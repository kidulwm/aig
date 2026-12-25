# NAMES TO KILL — the last "zig" a person can see

Barticus, 2026-12-25: *"zig-cache is about the last name we need to change — all others that I see seem to be showing kig."*
This is the register for that last one. Written when the browser candy was finished, so it is not lost.

## What is still visible

| what a person types / sees | where it lives | why it is still zig |
|---|---|---|
| `.zig-cache/` (a directory in every project) | the toolchain's own default local cache dir | the compiled-in default is the literal string `.zig-cache`; `kig build` passes it through |
| `~/.cache/zig/` (the global cache) | `--global-cache-dir` default | same: a compiled-in default |
| `zig-out/` | the default install prefix (`--prefix`) | kig already overrides this to `kig-out` in our projects, which is why builds land there while a stale `zig-out/` fossil can still sit beside it — and did (Nov 30 binary in kidul-browser, nearly deployed) |
| `--zig-lib-dir`, `--cache-dir`, `--global-cache-dir` in a failed build's echoed command line | the driver printing the compiled invocation | the driver echoes the underlying flags verbatim; renaming the flags themselves is a much bigger bite than renaming the defaults |

## The shape of the fix (cheapest honest order)

1. **The defaults first.** In the driver: local cache default `.kig-cache`, global cache default
   `~/.cache/kig`, install prefix default `kig-out` (already done by convention). One-line defaults,
   no flag semantics change, and it is what a person actually sees in a project directory.
2. **Then the echo.** When the driver prints the failing command, print the kig spellings
   (`--cache-dir`, `--global-cache-dir` as today) and map them to the underlying flags internally,
   so a person never reads "zig" in an error they have to act on.
3. **Migration, not surprise.** An existing `.zig-cache/` must be either migrated on first run or left
   alone with a note — silently ignoring it would rebuild the world and look like a slowdown.

## Do not

- Do not rename the flags' SEMANTICS while renaming the strings; a cache dir that changes meaning is
  a bug factory.
- Do not delete a project's `.zig-cache/` as part of the rename without saying so in the build output.
