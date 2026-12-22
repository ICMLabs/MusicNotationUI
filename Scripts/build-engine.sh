#!/bin/bash
# Builds the abcts engine bundle from a PINNED abcts commit's `src` (not its stale dist),
# using abcts's own esbuild. Never modifies the abcts repo: the source is exported with
# `git archive` into a scratch directory.
#   Scripts/build-engine.sh [abcts-repo] [commit]
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
ABCTS="${1:?usage: Scripts/build-engine.sh <abcts-repo> [commit]}"
COMMIT="${2:-587f69da}"  # the abcts commit in Sources/MusicNotationEngine/Resources/ENGINE-VERSION.txt
OUT="$HERE/Sources/MusicNotationEngine/Resources"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

FULL="$(git -C "$ABCTS" rev-parse --verify "$COMMIT^{commit}")"
git -C "$ABCTS" archive "$FULL" src | tar -x -C "$WORK"
cp "$HERE/Engine/entry.ts" "$WORK/entry.ts"
"$ABCTS/node_modules/.bin/esbuild" "$WORK/entry.ts" --bundle --format=iife --target=es2020 \
  --minify --legal-comments=none --outfile="$OUT/abcts.min.js" --log-level=warning
cp "$HERE/NOTICE" "$OUT/NOTICE.txt"  # minification strips the notices; ship them beside the bundle
printf 'abcts %s\nesbuild %s\n' "$FULL" "$("$ABCTS/node_modules/.bin/esbuild" --version)" > "$OUT/ENGINE-VERSION.txt"
echo "built $(wc -c < "$OUT/abcts.min.js") bytes from abcts $FULL"
