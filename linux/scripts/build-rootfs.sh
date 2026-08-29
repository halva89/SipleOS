#!/bin/bash
# Build minimal rootfs: busybox + glibc + skeleton + init
set -e

BUILD="${SIPLEOS_BUILD:-$HOME/sipleos-build}"
SRC="$BUILD/sources"
ROOTFS="$BUILD/rootfs"
JOBS=$(nproc)

echo "=== Setting up rootfs skeleton ==="
# Clean rootfs but keep existing libs from toolchain
for d in bin sbin etc dev proc sys tmp home root usr/bin usr/sbin usr/lib var/log var/run; do
    mkdir -p "$ROOTFS/$d"
done

# Minimal /etc files
cat > "$ROOTFS/etc/fstab" << 'EOF'
# /dev/sda1  /  ext4  defaults  0  0
proc  /proc  proc  defaults  0  0
sysfs /sys   sysfs defaults  0  0
devtmpfs /dev devtmpfs defaults  0  0
tmpfs /tmp   tmpfs  defaults  0  0
EOF

cat > "$ROOTFS/etc/hostname" << 'EOF'
sipleos
EOF

cat > "$ROOTFS/etc/passwd" << 'EOF'
root:x:0:0:root:/root:/bin/sh
EOF

cat > "$ROOTFS/etc/shadow" << 'EOF'
root::12000:0:99999:7:::
EOF

cat > "$ROOTFS/etc/group" << 'EOF'
root:x:0:
users:x:1000:
EOF

cat > "$ROOTFS/etc/inittab" << 'EOF'
::sysinit:/etc/init.d/rcS
::respawn:/bin/sh
::ctrlaltdel:/sbin/reboot
EOF

mkdir -p "$ROOTFS/etc/init.d"
cat > "$ROOTFS/etc/init.d/rcS" << 'EOF'
#!/bin/sh
mount -a
echo "SipleOS Linux — welcome!"
EOF
chmod +x "$ROOTFS/etc/init.d/rcS"

# --- Build busybox ---
BUSYBOX_DIR=$(ls -d "$SRC/busybox-"* 2>/dev/null | head -1)
if [ -z "$BUSYBOX_DIR" ]; then
    tar xf "$SRC"/busybox-*.tar.bz2 -C "$SRC"
    BUSYBOX_DIR=$(ls -d "$SRC/busybox-"* | head -1)
fi

cd "$BUSYBOX_DIR"
if [ ! -f .config ]; then
    make defconfig
    # Static build for simplicity
    make menuconfig 2>/dev/null || true
fi

echo "=== Building busybox ==="
make -j$JOBS
make CONFIG_PREFIX="$ROOTFS" install

# --- Bash (if not busybox shell) ---
# For now busybox sh is enough; bash can be added later

echo "=== RootFS skeleton done ==="
echo "RootFS at: $ROOTFS"