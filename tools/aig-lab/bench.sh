#!/usr/bin/env bash
# The Aig bench: take a branch, put it in a jail, and see whether it still compiles the house.
#
#   tools/aig-lab/bench.sh <ref> [--canary REPO ...] [--keep]
#
# What it proves  (and what it does not):
#   TIER 2 smoke   the branch's own lib/ (std + k/) still compiles and links a program, using the
#                  PINNED compiler. Catches the whole "no module named 'root'", stdlib-breakage class
#                  in seconds. It says NOTHING about a change to src/ — that needs --full.
#   TIER 3 canary  the same lib builds real house repos, so a stdlib change that only breaks the
#                  system it ships with is caught before a merge, not after a boot.
#   --full         bootstrap the compiler from the branch with the seed (heavy; nightly, not per-push).
#
# Rules the bench keeps:
#   - the jail is a `git archive` of the ref: no .git, no build debris, no way for an experiment to
#     reach into the dev tree.
#   - the pinned compiler is never rebuilt here and never overwritten.
#   - every jail is wiped on pass. A failure keeps its jail and prints the path, because the tree is
#     the evidence.
set -u
AIG=${AIG:-$HOME/dev/aig}
KIG=${KIG:-$AIG/kig-out/bin/kig}
BENCH=${BENCH:-$HOME/lab-bench}
[ $# -ge 1 ] || { echo "usage: $0 <ref> [--canary REPO ...] [--keep]" >&2; exit 2; }
ref=$1; shift
keep=0; canaries=()
while [ $# -gt 0 ]; do
  case "$1" in
    --keep) keep=1 ;;
    --canary) shift; canaries+=("$1") ;;
    *) canaries+=("$1") ;;
  esac
  shift
done
[ ${#canaries[@]} -eq 0 ] && canaries=(kfiles)

say() { printf '%s\n' "$*"; }
fail=0

say "BENCH ref=$ref"
say "      compiler=$KIG  ($("$KIG" version 2>&1 | head -1))"
say "      jail=$BENCH"

jail="$BENCH/$(printf '%s' "$ref" | tr '/:' '__')"
rm -rf "$jail"; mkdir -p "$jail"
git -C "$AIG" archive "$ref" | tar -x -C "$jail" || { say "REFUSED cannot archive $ref"; exit 1; }
say "      archived $(find "$jail" -type f | wc -l) files"

# ---- tier 2: the branch's own lib compiles a program --------------------------------------------
out="$jail/.bench"
mkdir -p "$out"
if "$KIG" build-exe "$jail/lab/bench-hello.zig" --zig-lib-dir "$jail/lib" \
      -femit-bin="$out/hello" > "$out/smoke.log" 2>&1; then
  if "$out/hello" > /dev/null 2>&1; then
    say "SMOKE  PASS  branch lib/ compiles and runs a program"
  else
    say "SMOKE  FAIL  built but the binary did not run"; fail=1
  fi
else
  say "SMOKE  FAIL  branch lib/ does not compile"; tail -12 "$out/smoke.log" | sed 's/^/       /'; fail=1
fi

# ---- tier 3: real repos still build ---------------------------------------------------------------
# `kig build` HAS NO --zig-lib-dir (only build-exe does), and Zig finds std at the EXE's ../lib/zig.
# So the canary runs a BUNDLE: a copy of the pinned compiler beside a symlink to the branch's lib.
# Copy, not symlink, for the binary — /proc/self/exe resolves the symlink back to the pinned tree and
# the bundle would silently use the WRONG std, which is the exact failure this tier exists to catch.
mkdir -p "$out/compiler/bin" "$out/compiler/lib"
cp -f "$KIG" "$out/compiler/bin/kig" || { say "CANARY SKIP  could not copy the compiler"; canaries=(); }
ln -sfn "$jail/lib" "$out/compiler/lib/zig"
krun="$out/compiler/bin/kig"
if [ ${#canaries[@]} -gt 0 ] && ! "$krun" version > /dev/null 2>&1; then
  say "CANARY FAIL  the bundled compiler does not run"; fail=1; canaries=()
fi

for repo in "${canaries[@]}"; do
  src="$HOME/dev/$repo"
  [ -f "$src/build.zig" ] || { say "CANARY $repo  SKIP (no build.zig)"; continue; }
  dst="$jail/canary/$repo"
  mkdir -p "$dst"
  git -C "$src" archive HEAD | tar -x -C "$dst" || { say "CANARY $repo  SKIP (archive failed)"; continue; }
  if ( cd "$dst" && ZIG_GLOBAL_CACHE_DIR="$out/gc-$repo" "$krun" build \
         --cache-dir "$out/lc-$repo" ) > "$out/$repo.log" 2>&1; then
    say "CANARY $repo  PASS  builds against this branch's lib"
  else
    say "CANARY $repo  FAIL"; grep -a -m3 -E 'error' "$out/$repo.log" | sed 's/^/       /'; fail=1
  fi
  rm -rf "$dst" "$out/gc-$repo" "$out/lc-$repo"
done

# ---- --full: bootstrap the compiler from the branch (nightly, not per-push) ----------------------
if [ "${AIG_BENCH_FULL:-0}" = "1" ]; then
  seed=${SEED:-$HOME/dev/tools/zig-0.17.0/zig}
  conf=$AIG/build-llvm/config.h
  if [ ! -x "$seed" ] || [ ! -f "$conf" ]; then
    say "FULL   SKIP  needs a seed compiler ($seed) and $conf"
  else
    say "FULL   building the branch's own compiler with the seed — this is the 20-minute tier"
    if ( cd "$jail" && ZIG_GLOBAL_CACHE_DIR="$out/gc-full" "$seed" build -Denable-llvm \
           -Dconfig_h="$conf" -Doptimize=ReleaseSafe -Dno-langref=true \
           --prefix "$jail/kig-full" -j"$(nproc)" ) > "$out/full.log" 2>&1; then
      if "$jail/kig-full/bin/kig" version > /dev/null 2>&1; then
        say "FULL   PASS  the branch builds a working compiler"
      else
        say "FULL   FAIL  built, but the compiler does not run"; fail=1
      fi
    else
      say "FULL   FAIL"; tail -12 "$out/full.log" | sed 's/^/       /'; fail=1
    fi
  fi
fi

if [ "$fail" -eq 0 ]; then
  if [ "$keep" -eq 1 ]; then say "VERDICT PASS (jail kept: $jail)"; else rm -rf "$jail"; say "VERDICT PASS"; fi
else
  say "VERDICT FAIL (jail kept for evidence: $jail)"
fi
exit "$fail"
