#!/bin/bash
# Build, then render the real window offscreen. Fails if a button is not in the window
# or any state fails to render. Needs no hotkey, microphone or permissions.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT=$(mktemp -d)
./build.sh >/dev/null
~/Applications/UnipapersCapture.app/Contents/MacOS/UnipapersCapture --render "$OUT"
test "$(ls "$OUT"/*.png | wc -l | tr -d ' ')" = 6
echo "render-check OK ($OUT)"
