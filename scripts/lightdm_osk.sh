#!/bin/bash
# PyXKeyboard v1.1.4 - LightDM Login Screen (X11) Helper Script
# Usage:
#   sudo ./scripts/lightdm_osk.sh enable   # Enable PyXKeyboard on LightDM login screen
#   sudo ./scripts/lightdm_osk.sh disable  # Remove PyXKeyboard from LightDM login screen

set -euo pipefail

CONF_DIR="/etc/lightdm/lightdm.conf.d"
CONF_FILE="$CONF_DIR/90-pyxkeyboard.conf"
START_SCRIPT="/usr/local/bin/pyxkeyboard-lightdm-start"
STOP_SCRIPT="/usr/local/bin/pyxkeyboard-lightdm-stop"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

if [[ $EUID -ne 0 ]]; then
    echo "Error: Please run with sudo: sudo $0 ${1:-enable}" >&2
    exit 1
fi

case "${1:-}" in
    enable)
        if [[ ! -d "/etc/lightdm" ]]; then
            echo "Error: /etc/lightdm not found. Is LightDM installed?" >&2
            exit 1
        fi

        # Prefer installed /usr/bin/pyxkeyboard, otherwise local project script for testing
        if [[ -x "/usr/bin/pyxkeyboard" ]]; then
            LAUNCH_CMD="/usr/bin/pyxkeyboard --greeter"
        elif [[ -f "$PROJECT_DIR/pyxkeyboard.py" ]]; then
            LAUNCH_CMD="python3 \"$PROJECT_DIR/pyxkeyboard.py\" --greeter"
        else
            echo "Error: Neither /usr/bin/pyxkeyboard nor $PROJECT_DIR/pyxkeyboard.py found." >&2
            exit 1
        fi

        mkdir -p "$CONF_DIR"

        cat <<EOF > "$START_SCRIPT"
#!/bin/sh
HOME=/tmp/pyxkeyboard-lightdm nohup $LAUNCH_CMD >/tmp/pyxkeyboard-lightdm.log 2>&1 &
EOF

        cat <<'EOF' > "$STOP_SCRIPT"
#!/bin/sh
pkill -f "pyxkeyboard.*--greeter" || true
rm -rf /tmp/pyxkeyboard-lightdm /tmp/pyxkeyboard-lightdm.log
EOF

        chmod +x "$START_SCRIPT" "$STOP_SCRIPT"

        cat <<EOF > "$CONF_FILE"
# PyXKeyboard LightDM OSK configuration
[Seat:*]
greeter-setup-script=$START_SCRIPT
session-setup-script=$STOP_SCRIPT
EOF

        echo "PyXKeyboard LightDM OSK enabled."
        echo "Config file: $CONF_FILE"
        echo "Launch command: $LAUNCH_CMD"
        echo "To test: log out or restart LightDM (sudo systemctl restart lightdm)."
        echo "To revert: sudo $0 disable"
        ;;

    disable)
        rm -f "$CONF_FILE" "$START_SCRIPT" "$STOP_SCRIPT"
        echo "PyXKeyboard LightDM OSK disabled and configuration removed."
        ;;

    *)
        echo "Usage: sudo $0 {enable|disable}"
        exit 1
        ;;
esac
