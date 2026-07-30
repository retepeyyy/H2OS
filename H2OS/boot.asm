; boot.asm - H2OS Gerçek Bootloader
; NASM ile derle: nasm -f bin boot.asm -o boot.bin

[bits 16]
[org 0x7c00]

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7c00
    sti

    ; Ekranı temizle
    mov ax, 0x0003
    int 0x10

    ; H2OS logosu
    mov si, msg_boot
    call print

    ; A20 etkinleştir
    call enable_a20

    ; Protected Mode'a geç
    call enter_pm

    ; Kernel'i yükle
    call load_kernel

    ; Kernel'e atla
    jmp 0x1000:0x0000

print:
    lodsb
    or al, al
    jz .done
    mov ah, 0x0e
    int 0x10
    jmp print
.done:
    ret

enable_a20:
    mov ax, 0x2401
    int 0x15
    ret

enter_pm:
    cli
    lgdt [gdt_desc]
    mov eax, cr0
    or eax, 1
    mov cr0, eax
    jmp 0x08:pmode

load_kernel:
    mov ah, 0x02
    mov al, 20
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, 0
    mov bx, 0x1000
    mov es, bx
    mov bx, 0x0000
    int 0x13
    ret

[bits 32]
pmode:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov esp, 0x90000
    jmp 0x08:0x1000

gdt_start:
    dd 0x00000000
    dd 0x00000000
    dw 0xffff
    dw 0x0000
    db 0x00
    db 0x9a
    db 0xcf
    db 0x00
    dw 0xffff
    dw 0x0000
    db 0x00
    db 0x92
    db 0xcf
    db 0x00
gdt_end:

gdt_desc:
    dw gdt_end - gdt_start - 1
    dd gdt_start

msg_boot db "H2OS v3.0 Bootloader", 0x0d, 0x0a
         db "Yukleniyor...", 0x0d, 0x0a, 0x00

times 510-($-$$) db 0
dw 0xaa55