[bits 32]
org 0x8000

start:
    ; Включение A20
    in al, 0x92
    or al, 2
    out 0x92, al

    ; Настройка GDT
    lgdt [gdt_desc]

    ; Переход в long mode
    mov eax, cr0
    or eax, 0x80000000
    mov cr0, eax

    ; Вызов kmain
    extern kmain
    call kmain

    ; Бесконечный цикл
    jmp $

; GDT для long mode
gdt_start:
    dq 0x0000000000000000
    dq 0x00AF9A000000FFFF
    dq 0x00CF92000000FFFF
gdt_end:

gdt_desc:
    dw gdt_end - gdt_start - 1
    dd gdt_start