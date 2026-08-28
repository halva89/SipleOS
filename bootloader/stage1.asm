[bits 16]
org 0x7C00

start:
    mov ax, 0
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    ; Чтение Stage 2 с диска (секторы 2-9 → 8 секторов)
    mov ax, 0x0800      ; ES = 0x0800 → буфер по адресу 0x8000
    mov es, ax
    mov bx, 0x0000
    mov ah, 0x02        ; функция чтения
    mov al, 8           ; 8 секторов
    mov ch, 0           ; цилиндр 0
    mov cl, 2           ; начиная с сектора 2
    mov dh, 0           ; головка 0
    mov dl, 0x80        ; первый HDD
    int 0x13

    jc error

    ; Прыжок в Stage 2 (0x0800:0x0000 → 0x8000)
    jmp 0x0800:0x0000

error:
    cli
    hlt
    jmp error

times 510-($-start) db 0
dw 0xAA55