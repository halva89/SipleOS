# SipleOS Linux Edition

**Лёгкая Linux-система с XFCE** — собственный дистрибутив, собираемый из исходников.

## Цель

Построить минимальную, но красивую Linux-систему:
- Ядро: **Linux** (кастомная сборка)
- Пакетный менеджер: **pacman** (Arch-style)
- Графическое окружение: **XFCE**
- Терминал: **kitty**
- Загрузка: **BIOS** (собственный bootloader или GRUB) и **UEFI**

## Структура

```
linux/
├── README.md              # Этот файл
├── docs/                  # Документация
│   └── BUILD.md           # Инструкция по сборке
├── scripts/               # Скрипты сборки
│   ├── build.sh           # Главный сборочный скрипт
│   ├── build-kernel.sh    # Сборка ядра Linux
│   ├── build-toolchain.sh # Сборка тулчейна
│   ├── build-rootfs.sh    # Сборка rootfs
│   └── pack-iso.sh        # Упаковка ISO
├── kernel/                # Конфигурация ядра
│   ├── config             # .config ядра Linux
│   └── patches/           # Патчи
├── rootfs/                # Файловая система
│   ├── skeleton/          # Базовая структура (/etc, /usr, ...)
│   └── packages/          # Скрипты сборки пакетов
└── isomount/              # Монтирование для сборки образа
```

## Установка WSL2 (необходимое для сборки)

```powershell
# Запустить PowerShell от администратора:
wsl --install -d Ubuntu-24.04

# После установки — перезагрузить ПК, затем:
wsl --set-default-version 2

# Войти в WSL:
wsl
```

## Сборка

После настройки WSL:

```bash
cd /mnt/c/Users/halva/Documents/GitHub/SipleOS/linux
./scripts/build.sh
```

## Системные требования

- Windows 10 2004+ / Windows 11
- WSL2 с Ubuntu 24.04
- 10+ GB свободного места
- 8+ GB RAM
- 4+ ядер CPU