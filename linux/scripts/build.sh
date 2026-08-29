#!/bin/bash
# SipleOS Linux Edition — сборка всего дистрибутива
set -e

cd "$(dirname "$0")/.."
ROOT="$PWD"
BUILD="$HOME/sipleos-build"

echo "=== SipleOS Linux Build ==="
echo "Build dir: $BUILD"

mkdir -p "$BUILD"/{sources,rootfs,kernel,iso,output,toolchain,packages}

export SIPLEOS_ROOT="$ROOT"
export SIPLEOS_BUILD="$BUILD"

# Проверка необходимых инструментов
for cmd in wget tar make gcc bison flex bc cpio xorriso; do
    if ! command -v "$cmd" &>/dev/null; then
        echo "ERROR: $cmd not found. Install it first."
        exit 1
    fi
done

echo "[1/6] Downloading sources..."
bash "$ROOT/scripts/download-sources.sh"

echo "[2/6] Building toolchain..."
bash "$ROOT/scripts/build-toolchain.sh"

echo "[3/6] Building kernel..."
bash "$ROOT/scripts/build-kernel.sh"

echo "[4/6] Building rootfs..."
bash "$ROOT/scripts/build-rootfs.sh"

echo "[5/6] Building Xorg + XFCE + kitty..."
bash "$ROOT/scripts/build-x.sh"
bash "$ROOT/scripts/build-xfce.sh"
bash "$ROOT/scripts/build-kitty.sh"

echo "[6/6] Packing images..."
bash "$ROOT/scripts/pack-iso.sh"
bash "$ROOT/scripts/pack-disk.sh"

echo "=== Build complete! ==="
echo "ISO:  $BUILD/output/sipleos.iso"
echo "IMG:  $BUILD/output/sipleos.img"