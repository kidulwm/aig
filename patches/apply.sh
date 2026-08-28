#!/bin/bash
# aig patch application -- idempotent
# Applies patches/SERIES to the pinned upstream tree, then links a/ into
# lib/std/a so `const a = @import("a");` resolves.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "aig: applying patch series..."
while IFS= read -r line; do
    [ -z "$line" ] && continue
    case "$line" in \#*) continue;; esac
    p="${line%%#*}"; p="${p// /}"
    [ -z "$p" ] && continue
    if git apply --check "patches/$p" >/dev/null 2>&1; then
        git apply "patches/$p"
        echo "  applied: $p"
    else
        echo "  skip (already applied or n/a): $p"
    fi
done < patches/SERIES

# a/ namespace -> lib/std/a (symlink so edits in ./a are live for builds)
mkdir -p lib/std
if [ ! -e lib/std/a ]; then
    ln -s ../../a lib/std/a
    echo "  linked: lib/std/a -> ../../a"
fi
echo "aig: done."
