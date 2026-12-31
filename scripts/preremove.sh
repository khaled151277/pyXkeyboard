#!/bin/sh
# PyXKeyboard pre-remove script
# Cleanly removes SDDM and/or LightDM login screen integration.

SCRIPTS_DIR="/usr/lib/python3/dist-packages/pyxkeyboard/scripts"

if [ -x "$SCRIPTS_DIR/sddm_osk.sh" ]; then
    "$SCRIPTS_DIR/sddm_osk.sh" disable || true
fi

if [ -x "$SCRIPTS_DIR/lightdm_osk.sh" ]; then
    "$SCRIPTS_DIR/lightdm_osk.sh" disable || true
fi

exit 0
