#!/bin/bash
# Pack a bootable ISO image (BIOS + UEFI)
set -e

BUILD="${SIPLEOS_BUILD:-$HOME/sipleos-build}"
KERNEL_D="$BUILD/kernel"
ROOTFS="$BUILD/rootfs"
ISODIR="$BUILD/iso"
OUTPUT="$BUILD/output"
JOBS=$(nproc)

mkdir -p "$ISODIR/boot" "$OUTPUT"

echo "=== Packing bootable ISO ==="

# --- Build initramfs ---
INITRAMFS="$BUILD/initramfs.cpio.gz"
cd "$ROOTFS"
find . | cpio -H newc -o | gzip -9 > "$INITRAMFS"

# --- Copy kernel and initramfs into ISO layout ---
cp "$KERNEL_D/bzImage" "$ISODIR/boot/vmlinuz"
cp "$INITRAMFS" "$ISODIR/boot/initrd.img"

# --- GRUB config ---
mkdir -p "$ISODIR/boot/grub"
cat > "$ISODIR/boot/grub/grub.cfg" << 'EOF'
set timeout=3
set default=0

menuentry "SipleOS Linux" {
    linux /boot/vmlinuz root=/dev/sda1 console=ttyS0 console=tty0 loglevel=3
    initrd /boot/initrd.img
}

menuentry "Safe mode" {
    linux /boot/vmlinuz root=/dev/sda1 console=ttyS0 console=tty0 nomodeset
    initrd /boot/initrd.img
}
EOF

# --- Build ISO with xorriso ---
xorriso -as mkisofs \
    -isohybrid-mbr /usr/lib/ISOLINUX/isohdpfx.bin 2>/dev/null || \
xorriso -as mkisofs \
    -b boot/isolinux/isolinux.bin \
    -c boot/isolinux/boot.cat \
    -no-emul-boot -boot-load-size 4 -boot-info-table \
    -eltorito-alt-boot \
    -e boot/grub/efi.img -no-emul-boot \
    -o "$OUTPUT/sipleos.iso" \
    "$ISODIR" || {
    # Fallback: simple ISO without boot
    echo "Note: GRUB not available, creating data-only ISO"
    genisoimage -o "$OUTPUT/sipleos.iso" "$ISODIR" 2>/dev/null || \
    xorriso -as mkisofs -o "$OUTPUT/sipleos.iso" "$ISODIR"
}

echo "ISO: $OUTPUT/sipleos.iso"