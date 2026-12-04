#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <output.png>" >&2
    exit 1
fi

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
OUT=$1
TARGET_W=${TARGET_W:-1920}
TARGET_H=${TARGET_H:-1200}

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

ID=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$HERE/focus-resize-goland.js" "focus-goland-$RANDOM")
qdbus6 org.kde.KWin "/Scripting/Script$ID" org.kde.kwin.Script.run
qdbus6 org.kde.KWin "/Scripting/Script$ID" org.kde.kwin.Script.stop
sleep 2

spectacle -a -b -n -o "$TMP/raw.png"
sleep 1

read -r RAW_W RAW_H < <(identify -format "%w %h\n" "$TMP/raw.png")
echo "raw: ${RAW_W}x${RAW_H}"

CROP_X=$(( (RAW_W - TARGET_W) / 2 ))
CROP_Y=$(( (RAW_H - TARGET_H) / 2 ))
if (( CROP_X < 0 || CROP_Y < 0 )); then
    echo "raw capture (${RAW_W}x${RAW_H}) is smaller than target (${TARGET_W}x${TARGET_H})" >&2
    exit 1
fi

magick "$TMP/raw.png" -crop "${TARGET_W}x${TARGET_H}+${CROP_X}+${CROP_Y}" +repage "$OUT"
identify "$OUT"
magick "${OUT}[1x1+900+300]" txt: | tail -1
