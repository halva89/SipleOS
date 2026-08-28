# Сборка SipleOS
param(
    [switch]$Run,
    [switch]$Debug
)

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$CargoHome = "$env:USERPROFILE\.cargo\bin"
$RustupHome = "$env:USERPROFILE\.rustup\toolchains\stable-x86_64-pc-windows-msvc"

# Пути к инструментам
$Cargo = "$CargoHome\cargo.exe"
$Nasm = "nasm"
$LlvmObjcopy = "$RustupHome\bin\llvm-objcopy.exe"
$Qemu = "qemu-system-x86_64"

# 1. Компиляция Stage 1 (MBR)
Write-Host "[1/7] Компиляция Stage 1 (MBR)..." -ForegroundColor Cyan
& nasm -f bin "$ProjectRoot\bootloader\stage1.asm" -o "$ProjectRoot\bootloader\stage1.bin"
if ($LASTEXITCODE -ne 0) { Write-Host "[ERROR] Stage 1 не скомпилирован" -ForegroundColor Red; exit 1 }
Write-Host "[OK] Stage 1: $( (Get-Item "$ProjectRoot\bootloader\stage1.bin").Length ) байт" -ForegroundColor Green

# 2. Компиляция Stage 2 (Bootloader)
Write-Host "[2/7] Компиляция Stage 2 (Bootloader)..." -ForegroundColor Cyan
& nasm -f bin "$ProjectRoot\bootloader\stage2.asm" -o "$ProjectRoot\bootloader\stage2.bin"
if ($LASTEXITCODE -ne 0) { Write-Host "[ERROR] Stage 2 не скомпилирован" -ForegroundColor Red; exit 1 }
Write-Host "[OK] Stage 2: $( (Get-Item "$ProjectRoot\bootloader\stage2.bin").Length ) байт" -ForegroundColor Green

# 3. Компиляция ядра через Cargo (ELF)
Write-Host "[3/7] Компиляция ядра (Rust via Cargo)..." -ForegroundColor Cyan
Remove-Item -Path "$ProjectRoot\kernel\target\x86_64-unknown-none\release\sipleos-kernel.exe" -ErrorAction SilentlyContinue
& $Cargo build --release --manifest-path "$ProjectRoot\kernel\Cargo.toml" 2>&1
if ($LASTEXITCODE -ne 0) { Write-Host "[ERROR] Ядро не скомпилировано" -ForegroundColor Red; exit 1 }

# 4. Конвертация ELF → flat binary
Write-Host "[4/7] Конвертация ядра в flat binary..." -ForegroundColor Cyan
& $LlvmObjcopy -O binary "$ProjectRoot\kernel\target\x86_64-unknown-none\release\sipleos-kernel.exe" "$ProjectRoot\kernel\kernel.bin"
if ($LASTEXITCODE -ne 0) { Write-Host "[ERROR] Конвертация не удалась" -ForegroundColor Red; exit 1 }
Write-Host "[OK] Ядро: $( (Get-Item "$ProjectRoot\kernel\kernel.bin").Length ) байт" -ForegroundColor Green

# 5. Создание диска
Write-Host "[5/7] Создание disk.img..." -ForegroundColor Cyan
Remove-Item -Path "$ProjectRoot\disk.img" -ErrorAction SilentlyContinue
$disk = New-Object byte[] (1474560)  # 1.44 MB
[IO.File]::WriteAllBytes("$ProjectRoot\disk.img", $disk)
Write-Host "[OK] Диск создан" -ForegroundColor Green

# 6. Запись Stage 1, Stage 2, ядра на диск
Write-Host "[6/7] Запись компонентов на диск..." -ForegroundColor Cyan
$img = [IO.File]::OpenWrite("$ProjectRoot\disk.img")

# Stage 1 - сектор 0 (MBR)
$stage1 = [IO.File]::ReadAllBytes("$ProjectRoot\bootloader\stage1.bin")
$img.Write($stage1, 0); $img.Flush()

# Stage 2 - сектор 1 (offset 512)
$stage2 = [IO.File]::ReadAllBytes("$ProjectRoot\bootloader\stage2.bin")
$img.Write($stage2, 512); $img.Flush()

# Ядро - сектор 10 (offset 512*10 = 5120)
$kernel = [IO.File]::ReadAllBytes("$ProjectRoot\kernel\kernel.bin")
$img.Write($kernel, 5120); $img.Flush()
$img.Close()

Write-Host "[OK] Компоненты записаны" -ForegroundColor Green

# 7. Итог
Write-Host "===========================================" -ForegroundColor Cyan
Write-Host "SipleOS - Результат компиляции" -ForegroundColor Cyan
Write-Host "===========================================" -ForegroundColor Cyan
Write-Host "Stage 1: $( (Get-Item "$ProjectRoot\bootloader\stage1.bin").Length ) байт" -ForegroundColor White
Write-Host "Stage 2: $( (Get-Item "$ProjectRoot\bootloader\stage2.bin").Length ) байт" -ForegroundColor White
Write-Host "Ядро:   $( (Get-Item "$ProjectRoot\kernel\kernel.bin").Length ) байт" -ForegroundColor White
Write-Host "===========================================" -ForegroundColor Cyan
Write-Host "disk.img: $( (Get-Item "$ProjectRoot\disk.img").Length ) байт" -ForegroundColor White
Write-Host "===========================================" -ForegroundColor Cyan

if ($Run) {
    Write-Host "[RUN] Запуск QEMU..." -ForegroundColor Yellow
    $qemuArgs = @(
        "-drive", "format=raw,file=$ProjectRoot\disk.img",
        "-m", "512M",
        "-vga", "std",
        "-monitor", "stdio"
    )
    if ($Debug) {
        $qemuArgs += @("-s", "-S")
        Write-Host "[DEBUG] QEMU ожидает GDB на localhost:1234" -ForegroundColor Yellow
    }
    & $Qemu $qemuArgs
}