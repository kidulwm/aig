# TRAPS — the failures that cost real days, with the symptom that identifies each

Ordered by how likely you are to hit them. Every entry has a symptom you can actually see, because a
trap you cannot recognise is not advice, it is folklore.

## 1. The wrong compiler, wearing a plausible error

**Symptom:** `error: no build.zig file found` in a tree full of `.gsi` files. Or: a `std` API "does not
exist" that plainly does.

**Cause:** you ran `zig` from PATH (0.17.0, not ours) instead of `~/dev/AIG/aig/kig-out/bin/kig`.

**Fix:** `which kig; ~/dev/AIG/aig/kig-out/bin/kig version` → `0.17.1-dev.34+939515b9d`. A missing std
API in this house is a TOOLCHAIN event, not a code problem. Do not rewrite code to satisfy the wrong
compiler.

## 2. An aro-only compiler cannot compile C

**Symptom:** `error: aro does not support compiling C objects yet` on every `.c` in the tree
(`*_shim.c`), in both Debug and ReleaseSafe.

**Cause:** the compiler was built by the quick path, with no Clang. Nothing that links a C shim can be
built until the compiler is rebuilt with LLVM.

**Probe — separate toolchain from code with one line:**

    printf 'int f(void){return 7;}\n' > /tmp/t.c
    ~/dev/AIG/aig/kig-out/bin/kig build-obj /tmp/t.c -OReleaseSafe   # "aro does not support..." => COMPILER
    /usr/local/bin/zig build-obj /tmp/t.c -OReleaseSafe              # ~2 KB object          => code is fine

**Fix:** rebuild with the seed and `-Denable-llvm` (`BUILD.md` §"Building the compiler"), keep the old
binary beside it, re-probe C before believing the build.

`-O2` is not valid for `build-obj`; use `-OReleaseSafe` or the probe fails with "unrecognized
optimization mode" and looks like a second problem.

## 3. The seed is the whole ballgame

**Symptom:** twenty minutes into a compiler link, `unable to build libunwind:
ZigCompilerNotBuiltWithLLVMExtensions`.

**Cause:** the seed itself was built without LLVM extensions. Only the official zig binary works as a
seed.

**Check before you write a limit into the law:**
`SEED env | grep -E 'version|lib_dir'` — an official seed reports its own `lib/`; an orphaned copy
reports `/lib/zig` and a different version string.

## 4. `git add -A` after a build commits the cache

**Symptom:** a commit with hundreds of cache files, absolute paths, and a publish gate going red on a
tree that looked clean.

**Cause:** `.kig-cache/` (or `.gsi-cache/`, `zig-pkg/`) was not ignored. This has bitten twice in one
session in two different repos.

**Fix:** gitignore `.kig-cache/`, `.gsi-cache/`, `kig-out/`, `gsi-out/`, `zig-out/`, `zig-pkg/`, and
check `git ls-files | grep -c cache` before every commit. Build, then add, then count.

## 5. A `build.gsi` in a vendored directory is a phantom project root

**Symptom:** building a subdirectory builds something unexpected, or a `@import` resolves to a stranger's
copy of a module.

**Cause:** the runner searches **upward** for `build.gsi` (and `build.kig`, `build.aig`, `build.zig`). Any
directory holding one is a project root — including `lib/` if a library module happens to be called
`build`.

## 6. Renaming a vendored file falsifies a sha pin

**Symptom:** "same bytes as the compositor" claims stop being checkable.

**Cause:** the house pins vendored copies by sha256 (e.g. `pill_skin`, `dm` across compositor, browser,
media and games). A rename is cheap; a *silent content change* is what the pin exists to catch. Move
vendored files only in ONE paired commit across every holder, re-cutting the pin from the origin's bytes
in the same commit.

## 7. Symlinks are renames too, and their targets are not

**Symptom:** after a sweep, a link dangles.

**Cause:** `git mv` moves the link, not the text it points at. Any sweep over filenames must visit links.

## 8. `stat` does not follow symlinks, so a 10 MB binary reports "3 bytes"

**Symptom:** `/usr/local/bin/kidulwm` on the drive measures 3 bytes and looks corrupt.

**Cause:** it is a symlink to the real compositor binary `ksm`. `stat -c %s` reports the link's target
path length.

**Fix:** `stat -Lc '%s %n'` and `readlink -f`. Install onto the resolved target. Same class of mistake:
`od -c <unknown file>` without `-N 64` dumps gigabytes into your terminal — always `od -N 64`.

## 9. A Debug binary on the drive

**Symptom:** the deployed binary is 35–39 MB and "works".

**Cause:** a bare `kig build` is Debug. Everything shipped is `-Doptimize=ReleaseSafe`.

**Verify on the target, not from memory:**
`sudo readelf -S /mnt/ksd/usr/local/bin/<name> | grep -c '\.debug_'` → 0 for a stripped ReleaseSafe.

## 10. `Text file busy`

**Symptom:** `cp` onto a running binary fails with "Text file busy".

**Fix:** copy to `<name>.new` and `mv` over it — an atomic rename leaves the running inode alone until
the session restarts. Never `rm` the running binary.

## 11. The drive is read-only and its mount is guarded

**Symptom:** `mkdir: cannot create directory … Read-only file system`, then `HOST GUARD` on the remount.

**Fix:** name the LABEL, or the guard refuses:
`sudo mount -o remount,rw LABEL=KSD-root /mnt/ksd`, deploy, then
`sudo mount -o remount,ro LABEL=KSD-root /mnt/ksd`. Archive what you replace before you replace it.

## 12. Measuring nothing and calling it success

**Symptom:** "built fine" or "pushed fine" with no number behind it.

**Fix:** quote the artefact. `sha256sum` for bytes, `git rev-list --count '@{u}..HEAD'` for pushes,
`rc=0` plus the summary line for builds, a grep count for logs. Sizes are a rumour; errors that were
piped away are not evidence of anything.
