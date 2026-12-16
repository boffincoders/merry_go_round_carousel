#!/usr/bin/env bash
# Runs the tests with coverage and writes coverage/badge.json, which the
# README's coverage badge reads from the website (a shields.io endpoint).
set -euo pipefail
cd "$(dirname "$0")/.."

flutter test --coverage
percent="$(awk -F'[:,]' '
  /^SF:/ { inlib = ($2 ~ /lib\//) }
  /^DA:/ && inlib { total++; if ($3 > 0) hit++ }
  END { if (total == 0) exit 1; printf "%.1f", hit * 100 / total }
' coverage/lcov.info)"
color="$(awk -v p="$percent" 'BEGIN { print (p + 0 >= 90 ? "brightgreen" : p + 0 >= 75 ? "yellow" : "red") }')"
printf '{"schemaVersion":1,"label":"coverage","message":"%s%%","color":"%s"}\n' \
  "$percent" "$color" > coverage/badge.json
echo "Coverage of lib/: $percent%"
