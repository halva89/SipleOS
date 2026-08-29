#!/bin/bash
# Pack a raw disk image (disk.img) with ext4 + GRUB
set -e

BUILD="${SIPLEOS_BUILD:-$HOME/sipleos-build}"
KERNEL_D="$BUILD/kernel"
ROOTFS="$BUILD/rootfs"
OUTPUT="$BUILD/output"

mkdir -p "$OUTPUT"

echo "=== Packing disk image ==="

IMG="$OUTPUT/sipleos.img"
SIZE_MB=2048

# Create empty image
dd if=/dev/zero of="$IMG" bs=1M count=$SIZE_MB status=progress

# Partition: one ext4 partition
echo -e "o\nn\np\n1\n\n\nw" | fdisk "$IMG"

# Setup loop device
LOOP=$(sudo losetup -fP --show "$IMG")
PART="${LOOP}p1"

# Format ext4
sudo mkfs.ext4 -F -L sipleos "$PART"

# Mount and copy rootfs
MNT=$(mktemp -d)
sudo mount "$PART" "$MNT"
sudo cp -a "$ROOTFS"/* "$MNT/"

# Install GRUB
sudo grub-install --root-directory="$MNT" --target=i386-pc "$LOOP" 2>/dev/null || \
echo "Note: GRUB install skipped (install grub-pc if needed)"

# GRUB config
sudo mkdir -p "$MNT/boot/grub"
cat | sudo tee "$MNT/boot/grub/grub.cfg" << 'EOF'
set timeout=3
set default=0
menuentry "SipleOS Linux" {
    linux /boot/vmlinuz root=/dev/sda1 console=ttyS0 console=tty0 loglevel=3
    initrd /boot/initrd.img
}
EOF

sudo cp "$KERNEL_D/bzImage" "$MNT/boot/vmlinuz"

# Initramfs
cd "$ROOTFS"
find . | cpio -H newc -o | gzip > /tmp/initramfs.cpio.gz
sudo cp /tmp/initramfs.cpio.gz "$MNT/boot/initrd.img"

sudo umount "$MNT"
sudo losetup -d "$LOOP"
rmdir "$MNT"

echo "Disk image: $IMG ($SIZE_MB MB)"