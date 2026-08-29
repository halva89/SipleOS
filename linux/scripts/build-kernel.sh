#!/bin/bash
# Build Linux kernel with custom config
set -e

BUILD="${SIPLEOS_BUILD:-$HOME/sipleos-build}"
SRC="$BUILD/sources"
ROOTFS="$BUILD/rootfs"
KERNEL_D="$BUILD/kernel"
JOBS=$(nproc)

LINUX_DIR=$(ls -d "$SRC/linux-"* 2>/dev/null | head -1)
if [ -z "$LINUX_DIR" ]; then
    echo "Extracting kernel sources..."
    cd "$SRC"
    tar xf "$SRC"/linux-*.tar.xz
    LINUX_DIR=$(ls -d "$SRC/linux-"* | head -1)
fi

cd "$LINUX_DIR"

# Apply default config for x86_64 + custom tweaks
if [ ! -f .config ]; then
    echo "=== Configuring kernel ==="
    # Base config
    make ARCH=x86_64 defconfig

    # Enable needed features
    ./scripts/config --enable CONFIG_FB
    ./scripts/config --enable CONFIG_DRM
    ./scripts/config --enable CONFIG_DRM_SIMPLEDRM
    ./scripts/config --enable CONFIG_FRAMEBUFFER_CONSOLE
    ./scripts/config --enable CONFIG_EXT4_FS
    ./scripts/config --enable CONFIG_VFAT_FS
    ./scripts/config --enable CONFIG_VIRTIO
    ./scripts/config --enable CONFIG_VIRTIO_PCI
    ./scripts/config --enable CONFIG_DRM_VIRTIO_GPU
    ./scripts/config --enable CONFIG_VIRTIO_BLK
    ./scripts/config --enable CONFIG_VIRTIO_NET
    ./scripts/config --enable CONFIG_SERIAL_8250
    ./scripts/config --enable CONFIG_SERIAL_8250_CONSOLE
    ./scripts/config --enable CONFIG_INPUT_KEYBOARD
    ./scripts/config --enable CONFIG_KEYBOARD_ATKBD
    ./scripts/config --enable CONFIG_USB
    ./scripts/config --enable CONFIG_USB_XHCI_HCD
    ./scripts/config --enable CONFIG_USB_EHCI_HCD
    ./scripts/config --enable CONFIG_SOUND
    ./scripts/config --enable CONFIG_SND
    ./scripts/config --enable CONFIG_PREEMPT
    ./scripts/config --enable CONFIG_SMP
    ./scripts/config --enable CONFIG_DEVTMPFS
    ./scripts/config --enable CONFIG_DEVTMPFS_MOUNT
    ./scripts/config --enable CONFIG_TMPFS
    ./scripts/config --enable CONFIG_TMPFS_POSIX_ACL
    ./scripts/config --enable CONFIG_POSIX_MQUEUE
    ./scripts/config --enable CONFIG_SYSFS

    # Disable module support (monolithic kernel for simplicity)
    ./scripts/config --disable CONFIG_MODULES
    ./scripts/config --set-val CONFIG_MODULES n
fi

echo "=== Building kernel ==="
make ARCH=x86_64 -j$JOBS

# Copy artifacts
mkdir -p "$KERNEL_D"
cp arch/x86/boot/bzImage "$KERNEL_D/bzImage"
cp arch/x86_64/boot/compressed/vmlinux.bin "$KERNEL_D/" 2>/dev/null || true

echo "=== Kernel built ==="
echo "Kernel: $KERNEL_D/bzImage"
file "$KERNEL_D/bzImage"