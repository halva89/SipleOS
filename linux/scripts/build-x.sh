#!/bin/bash
# Build Xorg, Mesa (swrast), XFCE, kitty
set -e

BUILD="${SIPLEOS_BUILD:-$HOME/sipleos-build}"
SRC="$BUILD/sources"
ROOTFS="$BUILD/rootfs"
JOBS=$(nproc)

echo "=== Xorg server ==="
# For now — placeholder. In full LFS this would build:
# xorg-server, xorgproto, libX11, libxcb, mesa (llvmpipe), etc.
# We use a scripted approach with pacman in chroot.
#
# Since we plan pacman as primary PM, we can install XFCE via:
#   pacman -S xfce4 xfce4-goodies kitty xorg-server xorg-xinit mesa

echo "Xorg/XFCE/Kitty will be installed post-boot via pacman"
echo "For initial build, XFCE is prepared in rootfs from binary packages"

# --- Xorg minimal from source (or skip for now) ---
mkdir -p "$ROOTFS/etc/X11"
cat > "$ROOTFS/etc/X11/xorg.conf" << 'EOF'
Section "Device"
    Identifier  "VirtIO-GPU"
    Driver      "modesetting"
EndSection

Section "Screen"
    Identifier  "Screen0"
    Device      "VirtIO-GPU"
EndSection
EOF

# --- .xinitrc for XFCE ---
cat > "$ROOTFS/root/.xinitrc" << 'EOF'
#!/bin/sh
exec startxfce4
EOF
chmod +x "$ROOTFS/root/.xinitrc"

# --- kitty terminfo ---
mkdir -p "$ROOTFS/usr/share/terminfo"
# kitty ships its own terminfo; we'll install it from package

echo "=== X11 setup prepared ==="