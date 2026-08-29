#!/bin/bash
# Download all source packages for SipleOS Linux
set -e

SRC="${SIPLEOS_BUILD:-$HOME/sipleos-build}/sources"
mkdir -p "$SRC"

LINUX_VER="6.10"
LINUX_PATCH="10"
BINUTILS_VER="2.42"
GCC_VER="14.2.0"
GLIBC_VER="2.40"
BUSYBOX_VER="1.36.1"
PACMAN_VER="6.1.0"
XFCE_VER="4.18"

declare -A pkgs
pkgs[linux]="https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-${LINUX_VER}.${LINUX_PATCH}.tar.xz"
pkgs[binutils]="https://ftp.gnu.org/gnu/binutils/binutils-${BINUTILS_VER}.tar.xz"
pkgs[gcc]="https://ftp.gnu.org/gnu/gcc/gcc-${GCC_VER}/gcc-${GCC_VER}.tar.xz"
pkgs[glibc]="https://ftp.gnu.org/gnu/glibc/glibc-${GLIBC_VER}.tar.xz"
pkgs[busybox]="https://busybox.net/downloads/busybox-${BUSYBOX_VER}.tar.bz2"
pkgs[pacman]="https://archlinux.org/pacman/pacman-${PACMAN_VER}.tar.xz"

cd "$SRC"
for name in "${!pkgs[@]}"; do
    url="${pkgs[$name]}"
    archive="${url##*/}"
    if [ ! -f "$archive" ]; then
        echo "Downloading $name ($archive)..."
        wget -q --show-progress "$url"
    else
        echo "Already have $archive"
    fi
done

echo "All sources downloaded to $SRC"