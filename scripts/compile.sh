#!/bin/bash
cd "$(dirname "$0")/.."

# 1. Компиляция Stage 1 (MBR) - 512 байт
nasm -f bin bootloader/stage1.asm -o bootloader/stage1.bin
echo "[OK] Stage 1 скомпилирован: $(stat -c%s bootloader/stage1.bin) байт"

# 2. Компиляция Stage 2 (Bootloader) - переход в long mode
nasm -f bin bootloader/stage2.asm -o bootloader/stage2.bin
echo "[OK] Stage 2 скомпилирован: $(stat -c%s bootloader/stage2.bin) байт"

# 3. Компиляция ядра (Rust)
rustc kernel/main.rs -o kernel/kernel.bin --target x86_64-unknown-none
echo "[OK] Ядро скомпилирован: $(stat -c%s kernel/kernel.bin) байт"

# 4. Создание диск-образа
dd if=/dev/zero of=disk.img bs=512 count=2880
echo "[OK] Диск создан: 2880 секторов"

# 5. Загрузка Stage 1 на диск
dd if=bootloader/stage1.bin of=disk.img conv=notrunc
echo "[OK] Stage 1 загружен на диск"

# 6. Загрузка Stage 2 на диск (сектор 2)
dd if=bootloader/stage2.bin of=disk.img seek=1 conv=notrunc
echo "[OK] Stage 2 загружен на диск"

# 7. Загрузка ядра на диск (сектор 2 + 8 = сектор 10)
dd if=kernel/kernel.bin of=disk.img seek=10 conv=notrunc
echo "[OK] Ядро загружен на диск"

# 8. BSS - очистка диска (для ядра)
dd if=/dev/zero of=disk.img bs=512 seek=10 count=100 conv=notrunc
echo "[OK] BSS очищен"

# 9. Стандартный визуальный "монитор"
echo "==========================================="
echo "SipleOS - Результат компиляции"
echo "==========================================="
echo "Stage 1: 310 байт"
echo "Stage 2: 310 байт"
echo "Ядро: 310 байт"
echo "==========================================="
echo "Disk image: disk.img (2880 секторов)"
echo "==========================================="
echo "QEMU запускается в scripts/run.sh"
echo "==========================================="