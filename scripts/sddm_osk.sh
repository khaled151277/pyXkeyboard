#!/bin/bash
# PyXKeyboard v1.1.4 - SDDM Login Screen (X11) Helper Script
# Usage:
#   sudo ./scripts/sddm_osk.sh enable   # Enable PyXKeyboard on SDDM login screen
#   sudo ./scripts/sddm_osk.sh disable  # Remove PyXKeyboard from SDDM login screen

set -euo pipefail

XSETUP="/usr/share/sddm/scripts/Xsetup"
XSTOP="/usr/share/sddm/scripts/Xstop"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

START_MARK="# --- PyXKeyboard SDDM OSK START ---"
END_MARK="# --- PyXKeyboard SDDM OSK END ---"

if [[ $EUID -ne 0 ]]; then
    echo "Error: Please run with sudo: sudo $0 ${1:-enable}" >&2
    exit 1
fi

remove_block() {
    local file="$1"
    if [[ -f "$file" ]] && grep -qF "$START_MARK" "$file"; then
        python3 - "$file" "$START_MARK" "$END_MARK" <<'PYEOF'
import sys
path, start_m, end_m = sys.argv[1], sys.argv[2], sys.argv[3]
with open(path, "r", encoding="utf-8") as f:
    lines = f.readlines()
out = []
skip = False
for line in lines:
    if start_m in line:
        skip = True
        continue
    if end_m in line:
        skip = False
        continue
    if not skip:
        out.append(line)
with open(path, "w", encoding="utf-8") as f:
    f.writelines(out)
PYEOF
    fi
}

case "${1:-}" in
    enable)
        if [[ ! -f "$XSETUP" || ! -f "$XSTOP" ]]; then
            echo "Error: SDDM scripts not found in /usr/share/sddm/scripts/" >&2
            exit 1
        fi

        # Backup once
        [[ -f "${XSETUP}.bak" ]] || cp "$XSETUP" "${XSETUP}.bak"
        [[ -f "${XSTOP}.bak" ]] || cp "$XSTOP" "${XSTOP}.bak"

        # Clean any previous block
        remove_block "$XSETUP"
        remove_block "$XSTOP"

        # Prefer installed /usr/bin/pyxkeyboard, otherwise local project script for testing
        if [[ -x "/usr/bin/pyxkeyboard" ]]; then
            LAUNCH_CMD="/usr/bin/pyxkeyboard --greeter"
        elif [[ -f "$PROJECT_DIR/pyxkeyboard.py" ]]; then
            LAUNCH_CMD="python3 \"$PROJECT_DIR/pyxkeyboard.py\" --greeter"
        else
            echo "Error: Neither /usr/bin/pyxkeyboard nor $PROJECT_DIR/pyxkeyboard.py found." >&2
            exit 1
        fi

        # Insert before 'exit 0' in Xsetup if present, else append
        python3 - "$XSETUP" "$START_MARK" "$END_MARK" "$LAUNCH_CMD" <<'PYEOF'
import sys
path, start_m, end_m, cmd = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
block = (
    f"{start_m}\n"
    f"HOME=/tmp/pyxkeyboard-sddm nohup {cmd} >/tmp/pyxkeyboard-sddm.log 2>&1 &\n"
    f"{end_m}\n"
)
with open(path, "r", encoding="utf-8") as f:
    content = f.read()
if "\nexit 0" in content:
    content = content.replace("\nexit 0", f"\n{block}\nexit 0", 1)
elif content.strip().endswith("exit 0"):
    content = block + "\n" + content
else:
    content = content.rstrip() + "\n\n" + block
with open(path, "w", encoding="utf-8") as f:
    f.write(content)
PYEOF

        cat <<EOF >> "$XSTOP"

$START_MARK
pkill -f "pyxkeyboard.*--greeter" || true
rm -rf /tmp/pyxkeyboard-sddm /tmp/pyxkeyboard-sddm.log
$END_MARK
EOF

        chmod +x "$XSETUP" "$XSTOP"
        echo "PyXKeyboard SDDM OSK enabled."
        echo "Launch command: $LAUNCH_CMD"
        echo "To test: log out or restart SDDM (sudo systemctl restart sddm)."
        echo "To revert: sudo $0 disable"
        ;;

    disable)
        remove_block "$XSETUP"
        remove_block "$XSTOP"
        echo "PyXKeyboard SDDM OSK disabled and removed from Xsetup/Xstop."
        ;;

    *)
        echo "Usage: sudo $0 {enable|disable}"
        exit 1
        ;;
esac
