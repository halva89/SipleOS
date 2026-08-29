#!/bin/bash
# Build XFCE and dependencies from source
set -e

BUILD="${SIPLEOS_BUILD:-$HOME/sipleos-build}"
ROOTFS="$BUILD/rootfs"

echo "=== XFCE ==="
# In a full LFS build, this would build:
# - gtk3, gdk-pixbuf, pango, cairo, glib, atk
# - exo, garcon, libxfce4ui, libxfce4util, xfconf
# - thunar, xfce4-panel, xfce4-session, xfwm4, xfdesktop
#
# For now we prepare the structure and will use pacman in chroot.

mkdir -p "$ROOTFS/usr/share/xfce4"
mkdir -p "$ROOTFS/etc/xdg/xfce4"

# Default XFCE panel config
mkdir -p "$ROOTFS/etc/xdg/xfce4/panel"
cat > "$ROOTFS/etc/xdg/xfce4/panel/default.xml" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-panel" version="1.0">
  <property name="panels" type="array">
    <value type="int" value="1"/>
    <property name="panel-1" type="empty">
      <property name="position" type="string" value="p=6;x=0;y=0"/>
      <property name="length" type="int" value="100"/>
      <property name="size" type="int" value="30"/>
      <property name="plugin-ids" type="array">
        <value type="int" value="1"/>
        <value type="int" value="2"/>
        <value type="int" value="3"/>
      </property>
    </property>
  </property>
</channel>
EOF

echo "=== XFCE structure prepared ==="