#!/bin/bash
cd "$(dirname "$0")/.."

qemu-system-x86_64 \
    -drive format=raw,file=disk.img \
    -m 512M \
    -vga std \
    -monitor stdio \
    -s -S

echo "[OK] QEMU запущен с GDB-Server (порт 1234)"
echo "[OK] Отладчик GDB можно подключать через:"
echo "     gdb -ex 'target remote localhost:1234'"
echo "     (GDB должен быть настроен для x86_64)"