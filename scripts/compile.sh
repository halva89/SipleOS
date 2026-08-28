#!/bin/bash
cd "$(dirname "$0")/.."

PROJECT_DIR="$(pwd)"
CARGO="/c/Users/halva/.cargo/bin/cargo.exe"
RUSTUP_BIN="/c/Users/halva/.rustup/toolchains/stable-x86_64-pc-windows-msvc/lib/rustlib/x86_64-pc-windows-msvc/bin"
LLVM_OBJCOPY="$RUSTUP_BIN/llvm-objcopy.exe"

# 1. Компиляция Stage 1 (MBR)
nasm -f bin bootloader/stage1.asm -o bootloader/stage1.bin || exit 1
echo "[OK] Stage 1: $(stat -c%s bootloader/stage1.bin) байт"

# 2. Компиляция Stage 2 (Bootloader)
nasm -f bin bootloader/stage2.asm -o bootloader/stage2.bin || exit 1
echo "[OK] Stage 2: $(stat -c%s bootloader/stage2.bin) байт"

# 3. Компиляция ядра через Cargo
export CARGO_HOME="/c/Users/halva/.cargo"
export CARGO_TARGET_X86_64_UNKNOWN_NONE_LINKER="$RUSTUP_BIN/rust-lld.exe"
export RUSTFLAGS="-C link-arg=-Tlayout.ld -C link-arg=-static"
"$CARGO" build --release --manifest-path kernel/Cargo.toml --target x86_64-unknown-none || exit 1
echo "[OK] Ядро (ELF) скомпилировано"

# 4. Конвертация ELF → flat binary
"$LLVM_OBJCOPY" -O binary kernel/target/x86_64-unknown-none/release/sipleos-kernel kernel/kernel.bin || exit 1
echo "[OK] Ядро: $(stat -c%s kernel/kernel.bin) байт"

# 5. Создание диск-образа
dd if=/dev/zero of=disk.img bs=512 count=2880 2>/dev/null
echo "[OK] Диск создан: 2880 секторов"

# 6. Запись Stage 1 (сектор 0)
dd if=bootloader/stage1.bin of=disk.img conv=notrunc 2>/dev/null
echo "[OK] Stage 1 записан"

# 7. Запись Stage 2 (сектор 1)
dd if=bootloader/stage2.bin of=disk.img seek=1 conv=notrunc 2>/dev/null
echo "[OK] Stage 2 записан"

# 8. Запись ядра (сектор 10)
dd if=kernel/kernel.bin of=disk.img seek=10 conv=notrunc 2>/dev/null
echo "[OK] Ядро записано (сектор 10)"

echo "==========================================="
echo "SipleOS - Результат компиляции"
echo "==========================================="
echo "Stage 1: $(stat -c%s bootloader/stage1.bin) байт"
echo "Stage 2: $(stat -c%s bootloader/stage2.bin) байт"
echo "Ядро:   $(stat -c%s kernel/kernel.bin) байт"
echo "==========================================="
echo "disk.img: $(stat -c%s disk.img) байт"
echo "==========================================="
echo "Запуск: scripts/run.sh"
echo "==========================================="