#!/bin/bash
# Build kitty terminal
set -e

BUILD="${SIPLEOS_BUILD:-$HOME/sipleos-build}"
SRC="$BUILD/sources"
ROOTFS="$BUILD/rootfs"

echo "=== kitty ==="
# kitty can be built from source (Python + C deps).
# It requires: python3, harfbuzz, freetype, fontconfig, glfw, libxkbcommon, wayland.
#
# For now — placeholder. Will be installed via pacman in chroot.

# kitty.desktop
mkdir -p "$ROOTFS/usr/share/applications"
cat > "$ROOTFS/usr/share/applications/kitty.desktop" << 'EOF'
[Desktop Entry]
Name=Kitty
Comment=Fast, feature-rich terminal
Exec=kitty
Type=Application
Categories=TerminalEmulator;System;
EOF

echo "=== kitty prepared ==="