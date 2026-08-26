[bits 16]
org 0x7C00

start:
    mov ax, 0
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    mov ah, 0x02
    mov al, 8
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, 0x80
    mov es, 0x1000
    int 0x13

    jc error

    push 0x1000
    push 0x0000
    retf

error:
    cli
    hlt
    jmp error

times 510-($-start) db 0
dw 0xAA55