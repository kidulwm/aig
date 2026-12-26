#!/usr/bin/env bash
# Aig lab gate — the same script locally and in CI, so "it passed here" means something.
#   usage: tools/aig-lab/check.sh [<range>]        default range: <upstream>/main..HEAD
# Exit 0 = clean, 1 = findings. Findings print as  SEV  CODE  ref  detail
set -u
RANGE=${1:-}
if [ -z "$RANGE" ]; then
  base=$(git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>/dev/null || echo origin/main)
  RANGE="$base..HEAD"
fi
finds=0
say() { printf '%-5s %-12s %s\n' "$1" "$2" "$3"; [ "$1" = FAIL ] && finds=$((finds+1)); }

# 1. deleted or added paths, and per-file size, in the range
while IFS=$'\t' read -r status path; do
  [ -n "${path:-}" ] || continue
  case "$status" in
    D) continue;;
  esac
  blob=$(git rev-parse "HEAD:$path" 2>/dev/null) || continue
  size=$(git cat-file -s "$blob" 2>/dev/null || echo 0)
  if [ "$size" -gt 5242880 ]; then
    say FAIL BIG-FILE "$path ($((size/1048576)) MiB)"
  fi
  case "$path" in
    *.zig-cache/*|.zig-cache/*|*.kig-cache/*|.kig-cache/*|*zig-out/*|kig-out/*|.hermes/*|node_modules/*|*.o|*.a|*.so|*.rlib|*.iso|*.img|*.qcow2|*.tar.gz|*.zip|*.pdf)
      say FAIL BAD-PATH "$path";;
  esac
done < <(git diff --name-status "$RANGE" 2>/dev/null | awk -F'\t' '{print $1"\t"$2}')

# 2. added lines: secrets, home paths. The gate's own pattern text is excluded, or it flags itself.
added=$(git diff "$RANGE" -- . ':(exclude)tools/aig-lab/check.sh' 2>/dev/null | grep -aE '^\+' | grep -av '^+++')
scan() {  # scan <code> <regex> <what>
  hits=$(printf '%s\n' "$added" | grep -aEc "$2" || true)
  if [ "${hits:-0}" -gt 0 ]; then say FAIL "$1" "$3 ($hits line(s))"; fi
}
scan SECRET      'gh[ps]_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|BEGIN [A-Z ]*PRIVATE KEY|(password|passwd|secret|token)\s*=\s*["'"'"'][^"'"'"']{8,}' 'credential-shaped string'
scan HOME-PATH   '/home/[A-Za-z][A-Za-z0-9_-]*/'                                    'absolute home path'
scan VAULT       'kidulkey|vaultd?\.toml|age1[0-9a-z]{20,}'                          'vault/root reference'

# 3. licence must survive
if git diff --name-only "$RANGE" 2>/dev/null | grep -qx 'LICENSE'; then
  say FAIL LICENCE 'root LICENSE modified — MIT must stay intact'
fi

# 4. provenance: every commit on a lab branch is either signed by Barticus's key or says who made it
if git rev-parse --abbrev-ref HEAD 2>/dev/null | grep -q '^lab/'; then
  while read -r sha; do
    [ -n "$sha" ] || continue
    sig=$(git log -1 --format='%G?' "$sha")
    agent=$(git log -1 --format='%(trailers:key=Agent,valueonly)' "$sha")
    if [ "$sig" != "G" ] && [ -z "$agent" ]; then
      say FAIL NO-PROVENANCE "$(git log -1 --format='%h %s' "$sha")"
    fi
  done < <(git rev-list "$RANGE" 2>/dev/null)
fi

if [ "$finds" -eq 0 ]; then
  echo "AIG GATE CLEAN  ($RANGE)"
  exit 0
fi
echo "AIG GATE: $finds finding(s) — nothing lands ($RANGE)"
exit 1
