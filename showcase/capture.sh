#!/usr/bin/env bash
# Showcases the rice by cycling through shell UI states and screenshotting each.
# Usage: ./capture.sh   (images land in showcase/images/)
# Only includes states actually enabled in the end4-pC config
# (sidebar/cheatsheet/widget-overlay loaders are inactive).
set -euo pipefail

QSCONFIG="${QSCONFIG:-end4-pC}"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/images"
MON="$(hyprctl activeworkspace -j | jq -r '.monitor')"
mkdir -p "$DIR"

# evdev keycodes
SUPER=125 ESC=1 TAB=15 V=47 PERIOD=52

press() {
    ydotool key "$SUPER:1" "$1:1"
    sleep 0.15
    ydotool key "$1:0" "$SUPER:0"
}

settle() { sleep "${1:-0.8}"; }

qs_close() {
    qs -c "$QSCONFIG" ipc call search close 2>/dev/null || true
    settle 0.9  # layer close animation + focus return
}

capture() {
    settle 0.9  # layer open animation
    grim -o "$MON" "$DIR/$1.png"
    echo "  -> $1.png"
}

echo "capturing on $MON..."

press "$ESC"; settle 0.4; qs_close
capture desktop

press "$TAB";     capture overview;            press "$ESC"; qs_close
press "$V";       capture overview-clipboard;  qs_close
press "$PERIOD";  capture overview-emoji;      qs_close

press "$ESC"
echo "done: $(find "$DIR" -name '*.png' | wc -l) images in $DIR"
