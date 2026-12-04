#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <sample-project-dir> [output-dir]" >&2
    echo "Prepare the desired open file, caret position, and Project tree in GoLand first," >&2
    echo "then run this script to snapshot that layout and capture all five theme variants." >&2
    exit 1
fi

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$HERE/../.." && pwd)
PROJECT_DIR=$(realpath "$1")
OUT_DIR=${2:-"$REPO_ROOT/screenshots"}

GOLAND_DIR=$(ls -1d "$HOME/.config/JetBrains"/GoLand* | sort -V | tail -1 | xargs basename)
OPTS="$HOME/.config/JetBrains/$GOLAND_DIR/options"
WS_DIR="$HOME/.config/JetBrains/$GOLAND_DIR/workspace"

BACKUP=$(mktemp -d)
LAF_EXISTED=0
WAS_RUNNING=0
if ps -C goland >/dev/null 2>&1; then
    WAS_RUNNING=1
fi

# Stop GoLand first so on-disk options and workspace snapshots are flushed cleanly.
PIDS=$(ps -C goland -o pid= || true)
if [[ -n "$PIDS" ]]; then
    # shellcheck disable=SC2086
    kill $PIDS
    for _ in $(seq 1 60); do
        ps -C goland >/dev/null || break
        sleep 1
    done
fi
sleep 1

for f in window.state.xml recentProjects.xml colors.scheme.xml settingsSync.xml; do
    if [[ -f "$OPTS/$f" ]]; then
        cp -a "$OPTS/$f" "$BACKUP/$f"
    fi
done
if [[ -f "$OPTS/laf.xml" ]]; then
    LAF_EXISTED=1
    cp -a "$OPTS/laf.xml" "$BACKUP/laf.xml"
fi

WS_SNAPSHOT=""
WS_CACHE_SNAPSHOT=""
PROJECT_ID=""
if [[ -f "$PROJECT_DIR/.idea/workspace.xml" ]]; then
    WS_SNAPSHOT="$BACKUP/project-workspace.xml"
    cp -a "$PROJECT_DIR/.idea/workspace.xml" "$WS_SNAPSHOT"
    PROJECT_ID=$(python3 - "$WS_SNAPSHOT" <<'PYEOF'
import re, sys
s = open(sys.argv[1]).read()
m = re.search(r'<component name="ProjectId" id="([^"]+)"', s)
print(m.group(1) if m else "")
PYEOF
)
fi
if [[ -n "$PROJECT_ID" && -f "$WS_DIR/$PROJECT_ID.xml" ]]; then
    WS_CACHE_SNAPSHOT="$BACKUP/workspace-cache.xml"
    cp -a "$WS_DIR/$PROJECT_ID.xml" "$WS_CACHE_SNAPSHOT"
fi

restore() {
    local pids
    pids=$(ps -C goland -o pid= || true)
    if [[ -n "$pids" ]]; then
        # shellcheck disable=SC2086
        kill $pids 2>/dev/null || true
        for _ in $(seq 1 60); do
            ps -C goland >/dev/null || break
            sleep 1
        done
    fi
    for f in window.state.xml recentProjects.xml colors.scheme.xml settingsSync.xml; do
        if [[ -f "$BACKUP/$f" ]]; then
            cp -a "$BACKUP/$f" "$OPTS/$f"
        fi
    done
    if [[ "$LAF_EXISTED" -eq 1 ]]; then
        cp -a "$BACKUP/laf.xml" "$OPTS/laf.xml"
    else
        rm -f "$OPTS/laf.xml"
    fi
    if [[ -n "$WS_SNAPSHOT" ]]; then
        cp -a "$WS_SNAPSHOT" "$PROJECT_DIR/.idea/workspace.xml"
    fi
    if [[ -n "$WS_CACHE_SNAPSHOT" ]]; then
        cp -a "$WS_CACHE_SNAPSHOT" "$WS_DIR/$PROJECT_ID.xml"
    fi
    rm -rf "$BACKUP"
    if [[ "$WAS_RUNNING" -eq 1 ]]; then
        local bin="${GOLAND_BIN:-}"
        if [[ -z "$bin" ]]; then
            bin=$(command -v goland 2>/dev/null || echo "$HOME/.local/share/JetBrains/Toolbox/apps/goland/bin/goland")
        fi
        if [[ -x "$bin" ]]; then
            setsid "$bin" >/dev/null 2>&1 </dev/null &
        fi
    fi
}
trap restore EXIT

mkdir -p "$OUT_DIR"

for spec in \
    "de.philwo.tokyo-night-islands.night|Tokyo Night|tokyo-night.png" \
    "de.philwo.tokyo-night-islands.storm|Tokyo Night Storm|tokyo-night-storm.png" \
    "de.philwo.tokyo-night-islands.moon|Tokyo Night Moon|tokyo-night-moon.png" \
    "de.philwo.tokyo-night-islands.day|Tokyo Night Day|tokyo-night-day.png" \
    "de.philwo.tokyo-night-islands.light|Tokyo Night Light|tokyo-night-light.png"; do
    IFS='|' read -r tid sname fname <<< "$spec"
    echo "=== Capturing $sname ($fname) ==="
    bash "$HERE/cycle-theme.sh" "$tid" "$sname" "$PROJECT_DIR" "$WS_SNAPSHOT" "$WS_CACHE_SNAPSHOT"
    bash "$HERE/capture.sh" "$OUT_DIR/$fname"
done

echo "Captured all 5 variants into $OUT_DIR"
