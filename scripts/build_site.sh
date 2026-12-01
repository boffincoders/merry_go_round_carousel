#!/usr/bin/env bash
# Builds the website into build/site, with the example app's web build at
# /demo/. Used by .github/workflows/pages.yml; run it locally to preview:
#
#   ./scripts/build_site.sh              # site + demo
#   ./scripts/build_site.sh --skip-demo  # site only
#   python3 -m http.server -d build/site 8000
#
# Environment: SITE_URL (default https://boffincoders.github.io/merry_go_round_carousel/)
set -euo pipefail
cd "$(dirname "$0")/.."

SITE_URL="${SITE_URL:-https://boffincoders.github.io/merry_go_round_carousel/}"
SITE_URL="${SITE_URL%/}/"
BASE_PATH="/${SITE_URL#*://*/}"   # e.g. /merry_go_round_carousel/
version="$(sed -n 's/^version: //p' pubspec.yaml)"
args=(--version "$version" --site-url "$SITE_URL")

if [[ "${1:-}" != "--skip-demo" ]]; then
  (
    cd example
    # The platform folders aren't committed; generate the web one if needed.
    [[ -d web ]] || flutter create --platforms=web .
    desc="A 3D rotating carousel widget for Flutter. Drag, scroll, use the arrow keys or tap a card."
    sed -i.bak "s|<title>.*</title>|<title>Merry-go-round carousel – live demo</title>|; s|content=\"A new Flutter project.\"|content=\"$desc\"|" web/index.html
    rm -f web/index.html.bak
    flutter build web --release --base-href "${BASE_PATH}demo/"
  )
  args+=(--demo example/build/web)
fi

python3 scripts/build_site.py "${args[@]}"
