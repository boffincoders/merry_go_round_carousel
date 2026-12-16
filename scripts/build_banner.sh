#!/usr/bin/env bash
# Renders website/assets/banner/banner.html to screenshots/banner.png, the
# image at the top of the README. Needs Google Chrome and a network
# connection for the fonts.
set -euo pipefail
cd "$(dirname "$0")/.."

CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
[[ -x "$CHROME" ]] || { echo "Google Chrome not found; set CHROME to its path" >&2; exit 1; }

profile="$(mktemp -d)"
trap 'rm -rf "$profile"' EXIT

"$CHROME" --headless=new --user-data-dir="$profile" --hide-scrollbars \
  --default-background-color=00000000 --force-device-scale-factor=2 \
  --window-size=1200,340 --virtual-time-budget=8000 \
  --screenshot="$PWD/screenshots/banner.png" \
  "file://$PWD/website/assets/banner/banner.html" >/dev/null 2>&1
echo "Wrote screenshots/banner.png"
