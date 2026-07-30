#!/bin/bash
# LinuxBoot.sh - H2OS Linux ISO Oluşturucu

echo "========================================="
echo "  H2OS v3.0 - Linux ISO Oluşturucu"
echo "========================================="
echo ""

echo "[1/5] NASM kontrol ediliyor..."
if ! command -v nasm &> /dev/null; then
    echo "❌ NASM bulunamadı!"
    echo "sudo apt-get install nasm   # Debian/Ubuntu"
    echo "sudo yum install nasm       # RHEL/CentOS"
    echo "brew install nasm           # Mac"
    exit 1
fi
echo "✅ NASM bulundu"

echo "[2/5] GCC kontrol ediliyor..."
if ! command -v gcc &> /dev/null; then
    echo "❌ GCC bulunamadı!"
    echo "sudo apt-get install gcc   # Debian/Ubuntu"
    exit 1
fi
echo "✅ GCC bulundu"

echo "[3/5] Bootloader derleniyor..."
nasm -f bin boot.asm -o boot.bin
if [ $? -ne 0 ]; then
    echo "❌ Bootloader hatası!"
    exit 1
fi
echo "✅ boot.bin"

echo "[4/5] Çekirdek derleniyor..."
gcc -m32 -ffreestanding -c kernel.c -o kernel.o -nostdlib -nostdinc -fno-stack-protector
if [ $? -ne 0 ]; then
    echo "❌ Kernel hatası!"
    exit 1
fi
echo "✅ kernel.o"

echo "[5/5] Link ediliyor ve imaj oluşturuluyor..."
ld -m elf_i386 -T linker.ld -o kernel.bin kernel.o -nostdlib
if [ $? -ne 0 ]; then
    echo "❌ Link hatası!"
    exit 1
fi
echo "✅ kernel.bin"

# Disket imajı
dd if=/dev/zero of=h2os.img bs=512 count=2880 2>/dev/null
dd if=boot.bin of=h2os.img bs=512 count=1 conv=notrunc 2>/dev/null
dd if=kernel.bin of=h2os.img bs=512 seek=1 conv=notrunc 2>/dev/null
echo "✅ h2os.img"

# ISO oluştur
echo ""
echo "ISO oluşturuluyor..."
mkdir -p iso/boot/grub
cp h2os.img iso/boot/

cat > iso/boot/grub/grub.cfg << 'EOF'
set timeout=5
set default=0
menuentry "H2OS v3.0" {
    multiboot /boot/h2os.img
    boot
}
EOF

if command -v grub-mkrescue &> /dev/null; then
    grub-mkrescue -o H2OS.iso iso/ 2>/dev/null
elif command -v xorriso &> /dev/null; then
    xorriso -as mkisofs -b boot.bin -no-emul-boot -boot-load-size 4 -boot-info-table -o H2OS.iso iso/
else
    echo "⚠️ ISO oluşturulamadı, imaj kullanılabilir"
fi

echo ""
echo "========================================="
echo "✅ BAŞARILI!"
echo "========================================="
echo "📁 Dosyalar:"
echo "   h2os.img  - Disket imajı"
if [ -f H2OS.iso ]; then
    echo "   H2OS.iso  - Boot edilebilir ISO"
fi
echo ""
echo "🚀 ÇALIŞTIR:"
echo "   qemu-system-x86_64 -fda h2os.img"
if [ -f H2OS.iso ]; then
    echo "   qemu-system-x86_64 -cdrom H2OS.iso"
fi
echo "========================================="

# Temizlik
rm -f boot.bin kernel.o kernel.bin
rm -rf iso