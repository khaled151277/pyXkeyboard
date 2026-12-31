#!/bin/sh
# PyXKeyboard post-install script
# Configures SDDM and/or LightDM login screen integration if present,
# and refreshes desktop/icon caches.

SCRIPTS_DIR="/usr/lib/python3/dist-packages/pyxkeyboard/scripts"

# Configure SDDM if installed
if [ -f /usr/share/sddm/scripts/Xsetup ] && [ -f /usr/share/sddm/scripts/Xstop ] && [ -x "$SCRIPTS_DIR/sddm_osk.sh" ]; then
    "$SCRIPTS_DIR/sddm_osk.sh" enable || true
fi

# Configure LightDM if installed
if [ -d /etc/lightdm ] && [ -x "$SCRIPTS_DIR/lightdm_osk.sh" ]; then
    "$SCRIPTS_DIR/lightdm_osk.sh" enable || true
fi

# Refresh desktop database and icon cache
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database /usr/share/applications >/dev/null 2>&1 || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1 && [ -d /usr/share/icons/hicolor ]; then
    gtk-update-icon-cache -q /usr/share/icons/hicolor >/dev/null 2>&1 || true
fi

exit 0
