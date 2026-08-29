#!/bin/bash
cd "$(dirname "$0")/.."

# 1. Проверяем, что всё скомпилировано
if ! [ -f bootloader/stage1.bin ]; then
    echo "[ERROR] Stage 1 не скомпилирован. Сначала запусти compile.sh"
    exit 1
fi

if ! [ -f bootloader/stage2.bin ]; then
    echo "[ERROR] Stage 2 не скомпилирован. Сначала запусти compile.sh"
    exit 1
fi

if ! [ -f kernel/kernel.bin ]; then
    echo "[ERROR] Ядро не скомпилирован. Сначала запусти compile.sh"
    exit 1
fi

# 2. Запускаем QEMU
qemu-system-x86_64 \
    -drive format=raw,file=disk.img \
    -m 512M \
    -vga std \
    -serial file:serial.log \
    -monitor stdio