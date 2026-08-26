#!/bin/bash
cd "$(dirname "$0")/.."

qemu-system-x86_64 \
    -drive format=raw,file=disk.img \
    -m 512M \
    -vga std \
    -monitor stdio