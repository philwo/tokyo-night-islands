#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 3 ]]; then
    echo "Usage: $0 <themeProviderId> <schemeName> <projectDir> [workspaceSnapshot] [workspaceCacheSnapshot]" >&2
    exit 1
fi

THEME_ID=$1
SCHEME_NAME=$2
PROJECT_DIR=$(realpath "$3")
WS_SNAPSHOT=${4:-}
WS_CACHE_SNAPSHOT=${5:-}
PROJECT_NAME=$(basename "$PROJECT_DIR")

GOLAND_DIR=$(ls -1d "$HOME/.config/JetBrains"/GoLand* | sort -V | tail -1 | xargs basename)
OPTS="$HOME/.config/JetBrains/$GOLAND_DIR/options"
WS_DIR="$HOME/.config/JetBrains/$GOLAND_DIR/workspace"
LOG="$HOME/.cache/JetBrains/$GOLAND_DIR/log/idea.log"

if [[ -n "${GOLAND_BIN:-}" ]]; then
    BIN="$GOLAND_BIN"
elif command -v goland >/dev/null 2>&1; then
    BIN=$(command -v goland)
elif [[ -x "$HOME/.local/share/JetBrains/Toolbox/apps/goland/bin/goland" ]]; then
    BIN="$HOME/.local/share/JetBrains/Toolbox/apps/goland/bin/goland"
else
    echo "goland binary not found; set GOLAND_BIN" >&2
    exit 1
fi

PIDS=$(ps -C goland -o pid= || true)
if [[ -n "$PIDS" ]]; then
    # shellcheck disable=SC2086
    kill $PIDS
    for _ in $(seq 1 60); do
        ps -C goland >/dev/null || break
        sleep 1
    done
    if ps -C goland >/dev/null; then
        echo "goland did not exit" >&2
        exit 1
    fi
fi
sleep 2

if [[ -n "$WS_SNAPSHOT" && -f "$WS_SNAPSHOT" ]]; then
    cp "$WS_SNAPSHOT" "$PROJECT_DIR/.idea/workspace.xml"
fi

PROJECT_ID=$(python3 - "$PROJECT_DIR/.idea/workspace.xml" <<'PYEOF'
import re, sys
try:
    s = open(sys.argv[1]).read()
    m = re.search(r'<component name="ProjectId" id="([^"]+)"', s)
    print(m.group(1) if m else "")
except FileNotFoundError:
    print("")
PYEOF
)

if [[ -n "$PROJECT_ID" && -n "$WS_CACHE_SNAPSHOT" && -f "$WS_CACHE_SNAPSHOT" ]]; then
    mkdir -p "$WS_DIR"
    cp "$WS_CACHE_SNAPSHOT" "$WS_DIR/$PROJECT_ID.xml"
fi

if [[ -f "$OPTS/window.state.xml" ]]; then
    python3 - "$OPTS/window.state.xml" <<'PYEOF'
import re, sys
p = sys.argv[1]
s = open(p).read()
s = re.sub(r'<frame [^/]*/>', '<frame x="0" y="0" width="1280" height="800" />', s)
open(p, "w").write(s)
PYEOF
fi

python3 - "$OPTS/recentProjects.xml" "$PROJECT_DIR" "$HOME" "$PROJECT_ID" <<'PYEOF'
import re, sys
p, project_dir, home, project_id = sys.argv[1:5]
s = open(p).read()
s = re.sub(r'\s+opened="true"', '', s)
if project_dir.startswith(home + "/"):
    key_val = "$USER_HOME$" + project_dir[len(home):]
else:
    key_val = project_dir
quoted = f'"{key_val}"'
if f'<entry key={quoted}>' in s:
    entries = s.split('<entry key=')
    for i, e in enumerate(entries):
        if e.startswith(quoted):
            e = re.sub(r'<RecentProjectMetaInfo\b', '<RecentProjectMetaInfo opened="true"', e, count=1)
            if re.search(r'<frame [^/]*/>', e):
                e = re.sub(r'<frame [^/]*/>', '<frame x="0" y="0" width="1280" height="800" />', e)
            else:
                e = e.replace('</RecentProjectMetaInfo>', '  <frame x="0" y="0" width="1280" height="800" />\n            </RecentProjectMetaInfo>')
            entries[i] = e
    s = '<entry key='.join(entries)
else:
    ws_attr = f' projectWorkspaceId="{project_id}"' if project_id else ''
    new_entry = f"""        <entry key={quoted}>
          <value>
            <RecentProjectMetaInfo opened="true"{ws_attr}>
              <option name="binFolder" value="$APPLICATION_HOME_DIR$/bin" />
              <option name="colorInfo">
                <RecentProjectColorInfo associatedIndex="3" />
              </option>
              <frame x="0" y="0" width="1280" height="800" />
              <option name="productionCode" value="GO" />
            </RecentProjectMetaInfo>
          </value>
        </entry>
      </map>"""
    s = s.replace('      </map>', new_entry, 1)
s = re.sub(
    r'<option name="lastOpenedProject" value="[^"]*" />',
    f'<option name="lastOpenedProject" value={quoted} />',
    s,
)
open(p, "w").write(s)
PYEOF

cat > "$OPTS/laf.xml" <<EOF
<application>
  <component name="LafManager">
    <laf themeId="$THEME_ID" />
  </component>
</application>
EOF

cat > "$OPTS/colors.scheme.xml" <<EOF
<application>
  <component name="EditorColorsManagerImpl">
    <global_color_scheme name="$SCHEME_NAME" />
  </component>
</application>
EOF

# Prevent Settings Sync from reverting laf.xml/colors.scheme.xml on startup
if [[ -f "$OPTS/settingsSync.xml" ]]; then
    sed -i 's/name="syncEnabled" value="true"/name="syncEnabled" value="false"/' "$OPTS/settingsSync.xml"
fi

OFF=$(stat -c %s "$LOG" 2>/dev/null || echo 0)
setsid "$BIN" >/dev/null 2>&1 </dev/null &

READY_RE="Registered project '${PROJECT_NAME}'|exit dumb mode \\[${PROJECT_NAME}\\]"
for _ in $(seq 1 45); do
    if tail -c +"$OFF" "$LOG" 2>/dev/null | grep -Eq "$READY_RE"; then
        break
    fi
    sleep 2
done
if ! tail -c +"$OFF" "$LOG" 2>/dev/null | grep -Eq "$READY_RE"; then
    echo "timed out waiting for $PROJECT_NAME to load in $LOG" >&2
    exit 1
fi

sleep 10
echo "ready, goland pid: $(ps -C goland -o pid= | tr '\n' ' ')"
