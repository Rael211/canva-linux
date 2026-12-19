#!/bin/sh
# Removes what install.sh added. Your Canva settings in ~/.config/Canva are kept; delete that folder yourself if you want.
set -eu
rm -rf "${DEST:-$HOME/.local/opt/canva}"
rm -f "${XDG_DATA_HOME:-$HOME/.local/share}/applications/canva.desktop"
echo "Canva removed."
