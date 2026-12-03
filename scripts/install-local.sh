#!/usr/bin/env bash
# Install this checkout's build as the machine's `imsg` (the copy Tal runs on the mini).
# Homebrew's imsg stays installed and pinned underneath; /opt/homebrew/bin/imsg becomes a wrapper
# that runs the build copied into ~/Library/Application Support/imsg/<version>-<commit>/.
# Messages relaunches with the new bridge helper; tal-watch then restarts Tal's gateway when it's idle.
set -euo pipefail
cd "$(dirname "$0")/.."

make build
. ./version.env
dest="$HOME/Library/Application Support/imsg/fork-${MARKETING_VERSION}-$(git rev-parse --short HEAD)"
rm -rf "$dest"
mkdir -p "$dest"
cp -R bin/imsg bin/imsg-bridge-helper.dylib bin/*.bundle "$dest/"

wrapper=/opt/homebrew/bin/imsg
tmp="$wrapper.new.$$"
printf '#!/bin/bash\nexec "%s/imsg" "$@"\n' "$dest" >"$tmp"
chmod 755 "$tmp"
mv -f "$tmp" "$wrapper"
brew pin imsg 2>/dev/null || true   # a brew upgrade would relink over the wrapper

"$wrapper" launch --force
"$wrapper" --version
