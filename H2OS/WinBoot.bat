@echo off
title H2OS Windows Boot Builder
color 0A
echo =========================================
echo   H2OS v3.0 - Windows ISO Oluşturucu
echo =========================================
echo.

echo [1/4] NASM kontrol ediliyor...
where nasm >nul 2>nul
if errorlevel 1 (
    echo [X] NASM bulunamadi!
    echo.
    echo NASM'i indir: https://www.nasm.us/pub/nasm/releasebuilds/
    echo Kurduktan sonra PATH'e ekleyin.
    pause
    exit /b 1
)
echo [OK] NASM bulundu

echo [2/4] Bootloader derleniyor...
nasm -f bin boot.asm -o boot.bin
if errorlevel 1 (
    echo [X] Bootloader hatasi!
    pause
    exit /b 1
)
echo [OK] boot.bin

echo [3/4] Disket imaji olusturuluyor...
powershell -command "$null = new-item -force h2os.img -type file; $stream = [System.IO.File]::OpenWrite('h2os.img'); $stream.SetLength(512*2880); $stream.Close()"
echo [OK] h2os.img

echo [4/4] Bootloader yaziliyor...
powershell -command "$boot = [System.IO.File]::ReadAllBytes('boot.bin'); $img = [System.IO.File]::OpenWrite('h2os.img'); $img.Write($boot, 0, $boot.Length); $img.Close()"
echo [OK] Bootloader yazildi

echo.
echo =========================================
echo [SUCCESS] h2os.img olusturuldu!
echo =========================================
echo.
echo QEMU ile calistir:
echo   qemu-system-x86_64 -fda h2os.img
echo.
echo Veya VirtualBox:
echo   Yeni VM -> Disket imaji olarak ekle
echo =========================================

pause