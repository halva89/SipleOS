# Сборка SipleOS Linux Edition

## 1. Установка WSL2

```powershell
# Запустите PowerShell от имени администратора:
wsl --install -d Ubuntu-24.04
```

После установки — **перезагрузите ПК**. Затем:

```powershell
wsl --set-default-version 2
wsl --set-version Ubuntu-24.04 2
```

Проверка:

```powershell
wsl -l -v
```

## 2. Вход в WSL и подготовка

```bash
wsl
```

Внутри WSL:

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y build-essential curl wget git nasm \
  bison flex libelf-dev cpio bc \
  qemu-system-x86-64 xorriso

# Создаём директорию для сборки
mkdir -p ~/sipleos-build
cd ~/sipleos-build
```

## 3. Структура сборки

```
~/sipleos-build/
├── toolchain/     # Кросс-компилятор (на самом деле native, но изолированный)
├── sources/       # Исходники всех пакетов
├── rootfs/        # Монтируемая корневая ФС
├── kernel/        # Ядро Linux
├── packages/      # Сборки отдельных пакетов
├── iso/           # Содержимое ISO
└── output/        # Финальные образы
```

## 4. Этапы сборки

### 4.1. Загрузка исходников

```bash
./scripts/download-sources.sh
```

Список загружаемых пакетов:
- linux-6.x (kernel.org)
- glibc-2.40
- gcc-14.x
- binutils-2.42
- busybox-1.36
- xorg-server (X11)
- xfce4 (пакет: xfce4-session, xfwm4, xfdesktop, xfce4-panel, thunar)
- mesa (software rasterizer — llvmpipe)
- kitty (терминал)
- sudo, bash, coreutils, findutils, grep и т.д.

### 4.2. Сборка тулчейна

```bash
./scripts/build-toolchain.sh
```

Собирается: binutils → gcc (stage1) → glibc → gcc (stage2, full)

### 4.3. Сборка ядра Linux

```bash
./scripts/build-kernel.sh
```

Конфигурация ядра:
- x86_64
- Support for framebuffer (DRM, simpledrm)
- Virtualization drivers (virtio, QEMU)
- Ext4, vfat filesystems
- USB, input (keyboard)
- SMP, preempt

### 4.4. Сборка rootfs

```bash
./scripts/build-rootfs.sh
```

Включает:
- Базовая структура (/bin, /sbin, /etc, /usr, /lib, /var, /home)
- busybox (symlinks для основных утилит)
- glibc (библиотеки)
- etc: fstab, inittab, hostname, passwd, shadow, profile
- init: сначала busybox init, затем systemd или openrc

### 4.5. Xorg и XFCE

```bash
./scripts/build-x.sh       # Xorg, драйверы, mesa
./scripts/build-xfce.sh    # XFCE и зависимости (gtk3, dbus, etc.)
./scripts/build-kitty.sh   # Терминал kitty
```

### 4.6. Упаковка образов

```bash
./scripts/pack-iso.sh      # Загрузочный ISO (BIOS + UEFI)
./scripts/pack-disk.sh     # HDD образ (disk.img)
```

### 4.7. Запуск в QEMU

```bash
# ISO:
qemu-system-x86_64 -cdrom output/sipleos.iso -m 2G -enable-kvm

# Или жёсткий диск:
qemu-system-x86_64 -drive file=output/disk.img,format=raw -m 2G -enable-kvm
```

## 5. Пакетный менеджер (pacman)

Pacman собирается из исходников и настраивается как основной пакетный менеджер.

Вторым можно использовать **fakeroot + dpkg** для распаковки .deb без установки (опционально).

## 6. Сборочное окружение

Все сборки выполняются в изолированной chroot-среде `~/sipleos-build/rootfs` — это гарантирует, что система не засоряется и сборка воспроизводима.