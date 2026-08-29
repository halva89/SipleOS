#!/bin/bash
# Build cross-toolchain: binutils → gcc (stage1) → glibc → gcc (stage2)
set -e

BUILD="${SIPLEOS_BUILD:-$HOME/sipleos-build}"
SRC="$BUILD/sources"
TARGET="$BUILD/toolchain"

ARCH="x86_64-linux-gnu"
PREFIX="$TARGET/cross"
SYSROOT="$BUILD/rootfs"
JOBS=$(nproc)

export PATH="$PREFIX/bin:$PATH"
export SYSROOT="$SYSROOT"

mkdir -p "$PREFIX" "$SYSROOT"

# --- Step 1: binutils ---
if [ ! -f "$PREFIX/bin/$ARCH-ld" ]; then
    echo "=== Building binutils ==="
    cd "$SRC"
    tar xf "${SRC}/binutils-"*.tar.xz --skip-old 2>/dev/null || true
    BDIR="$SRC/build-binutils"
    rm -rf "$BDIR"
    mkdir "$BDIR" && cd "$BDIR"
    ../binutils-*/configure \
        --prefix="$PREFIX" \
        --target="$ARCH" \
        --with-sysroot="$SYSROOT" \
        --disable-nls --disable-werror --enable-shared
    make -j$JOBS
    make install
else
    echo "binutils already built"
fi

# --- Step 2: gcc stage1 (without glibc, only C) ---
if [ ! -f "$PREFIX/bin/$ARCH-gcc" ]; then
    echo "=== Building gcc (stage 1) ==="
    cd "$SRC"
    tar xf "${SRC}/gcc-"*.tar.xz --skip-old 2>/dev/null || true
    BDIR="$SRC/build-gcc-stage1"
    rm -rf "$BDIR"
    mkdir "$BDIR" && cd "$BDIR"
    ../gcc-*/configure \
        --prefix="$PREFIX" \
        --target="$ARCH" \
        --with-sysroot="$SYSROOT" \
        --enable-languages=c \
        --disable-nls --disable-libgomp --disable-libmudflap \
        --disable-libsanitizer \
        --without-headers \
        --with-newlib
    make -j$JOBS all-gcc all-target-libgcc
    make install-gcc install-target-libgcc
else
    echo "gcc stage1 already built"
fi

# --- Step 3: glibc ---
if [ ! -f "$SYSROOT/lib/libc.so.6" ]; then
    echo "=== Building glibc ==="
    cd "$SRC"
    tar xf "${SRC}/glibc-"*.tar.xz --skip-old 2>/dev/null || true
    BDIR="$SRC/build-glibc"
    rm -rf "$BDIR"
    mkdir "$BDIR" && cd "$BDIR"
    ../glibc-*/configure \
        --prefix=/usr \
        --host="$ARCH" \
        --build="$ARCH" \
        --disable-nls \
        --enable-kernel=6.0 \
        --with-headers="$SYSROOT/usr/include" \
        libc_cv_slibdir=/lib
    make -j$JOBS
    make DESTDIR="$SYSROOT" install
else
    echo "glibc already built"
fi

# --- Step 4: gcc stage2 (full with glibc) ---
if [ ! -f "$SYSROOT/usr/bin/gcc" ]; then
    echo "=== Building gcc (stage 2 — full) ==="
    cd "$SRC"
    BDIR="$SRC/build-gcc-stage2"
    rm -rf "$BDIR"
    mkdir "$BDIR" && cd "$BDIR"
    ../gcc-*/configure \
        --prefix=/usr \
        --host="$ARCH" \
        --build="$ARCH" \
        --target="$ARCH" \
        --enable-languages=c,c++ \
        --disable-nls --enable-shared \
        --enable-threads=posix
    make -j$JOBS
    make DESTDIR="$SYSROOT" install
    # Linker sane links
    rm -f "$SYSROOT/usr/bin/ld" 2>/dev/null || true
    ln -sf "$PREFIX/bin/$ARCH-ld" "$SYSROOT/usr/bin/ld"
else
    echo "gcc stage2 already built"
fi

echo "=== Toolchain ready ==="
echo "Cross-compiler: $PREFIX/bin/$ARCH-gcc"
echo "RootFS sysroot: $SYSROOT"