// kernel.c - H2OS Gerçek Çekirdek
// GCC ile derle: gcc -m32 -ffreestanding -c kernel.c -o kernel.o

#define VIDEO 0xB8000
#define WIDTH 80
#define HEIGHT 25
#define COLOR 0x0F

unsigned short* video = (unsigned short*)VIDEO;
int cx = 0, cy = 0;

void clear() {
    for (int i = 0; i < WIDTH * HEIGHT; i++) {
        video[i] = (COLOR << 8) | ' ';
    }
    cx = 0;
    cy = 0;
}

void putc(char c) {
    if (c == '\n') {
        cx = 0;
        cy++;
        return;
    }
    if (cx >= WIDTH) { cx = 0; cy++; }
    if (cy >= HEIGHT) { clear(); cy = 0; }
    video[cy * WIDTH + cx] = (COLOR << 8) | c;
    cx++;
}

void print(const char* s) {
    for (int i = 0; s[i]; i++) putc(s[i]);
}

unsigned char inb(unsigned short port) {
    unsigned char r;
    __asm__ volatile("inb %1, %0" : "=a"(r) : "dN"(port));
    return r;
}

void outb(unsigned short port, unsigned char data) {
    __asm__ volatile("outb %0, %1" : : "a"(data), "dN"(port));
}

char getc() {
    while (1) {
        if (inb(0x60) != 0) {
            unsigned char sc = inb(0x60) & 0x7F;
            if (sc >= 0x1E && sc <= 0x26) return 'A' + (sc - 0x1E);
            if (sc >= 0x10 && sc <= 0x19) return '0' + (sc - 0x10);
            if (sc == 0x1C) return '\n';
            if (sc == 0x39) return ' ';
        }
    }
}

void shell() {
    char buf[256];
    int idx = 0;
    print("\nH2OS> ");
    
    while (1) {
        char c = getc();
        if (c == '\n') {
            buf[idx] = '\0';
            
            // Komutlar
            if (buf[0] == 'h' && buf[1] == 'e' && buf[2] == 'l' && buf[3] == 'p') {
                print("\nKomutlar:\n  help, clear, ver, sys, reboot\n");
            }
            else if (buf[0] == 'c' && buf[1] == 'l' && buf[2] == 'e' && buf[3] == 'a' && buf[4] == 'r') {
                clear();
            }
            else if (buf[0] == 'v' && buf[1] == 'e' && buf[2] == 'r') {
                print("\nH2OS v3.0 (Build 2026.07.31)");
            }
            else if (buf[0] == 's' && buf[1] == 'y' && buf[2] == 's') {
                print("\nH2OS v3.0 - x86 32-bit Protected Mode");
            }
            else if (buf[0] == 'r' && buf[1] == 'e' && buf[2] == 'b' && buf[3] == 'o' && buf[4] == 'o' && buf[5] == 't') {
                print("\nRebooting...");
                outb(0x64, 0xFE);
            }
            else if (buf[0] != 0) {
                print("\nBilinmeyen: ");
                print(buf);
                print(" ('help' yazin)");
            }
            
            print("\nH2OS> ");
            idx = 0;
        } else {
            putc(c);
            buf[idx++] = c;
        }
    }
}

void kernel_main() {
    clear();
    print("========================================\n");
    print("  H2OS v3.0 - Gercek Isletim Sistemi\n");
    print("  (c) 2026 H2OS Corporation\n");
    print("========================================\n");
    print("Bootloader -> Protected Mode -> Kernel\n");
    print("Sistem basariyla baslatildi!\n");
    shell();
}

void _start() {
    kernel_main();
    while (1) {}
}