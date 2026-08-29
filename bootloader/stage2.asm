[bits 16]
org 0x8000

SERIAL equ 0x3F8

; Макрос serial вывода
%macro sputc 1
    mov dx, SERIAL+5
%%wait:
    in al, dx
    test al, 0x20
    jz %%wait
    mov dx, SERIAL
    mov al, %1
    out dx, al
%endmacro

%macro snewl 0
    sputc 0x0D
    sputc 0x0A
%endmacro

start:
    ; Инициализация serial - 115200 8N1
    mov dx, SERIAL+1
    xor al, al
    out dx, al
    mov dx, SERIAL+3
    mov al, 0x80
    out dx, al
    mov dx, SERIAL
    mov al, 0x01
    out dx, al
    mov dx, SERIAL+1
    xor al, al
    out dx, al
    mov dx, SERIAL+3
    mov al, 0x03
    out dx, al
    mov dx, SERIAL+2
    mov al, 0xC7
    out dx, al
    mov dx, SERIAL+4
    mov al, 0x0B
    out dx, al

    sputc 'S'
    snewl

    ; Загрузка ядра: секторы 11-74 (CHS) → 0x100000
    mov ax, 0xFFFF
    mov es, ax
    mov bx, 0x0010
    mov ah, 0x02
    mov al, 64
    mov ch, 0
    mov cl, 11            ; CHS sector 11 = LBA 10 (seek=10 в dd)
    mov dh, 0
    mov dl, 0x80
    int 0x13
    jnc .k_ok
    sputc 'E'
    snewl
    jmp disk_error
.k_ok:
    sputc 'K'
    snewl

    ; A20
    in al, 0x92
    or al, 2
    out 0x92, al

    ; Обнуление 16KB под page tables
    cld
    xor ax, ax
    mov es, ax
    mov di, 0x1000
    mov cx, 0x2000
    rep stosw

    ; PML4[0] = 0x2003
    mov word [0x1000], 0x2003
    mov word [0x1002], 0x0000

    ; PDPT[0] = 0x3003
    mov word [0x2000], 0x3003
    mov word [0x2002], 0x0000

    ; PD[0] = 0x4003
    mov word [0x3000], 0x4003
    mov word [0x3002], 0x0000

    ; PT[0..511] - identity map первых 2MB
    mov di, 0x4000
    mov ebx, 0x00000083
    mov cx, 512
.pt:
    mov [es:di], ebx
    add ebx, 0x1000
    add di, 8
    loop .pt

    ; VGA 0xB8000 (PT entry 0xB8 → offset 0x4000 + 0xB8*8 = 0x45C0)
    mov dword [0x45C0], 0x000B801B

    sputc 'P'
    snewl

    ; GDT
    lgdt [gdt_desc]
    sputc 'G'
    snewl

    ; === Protected mode (32-bit) ===
    mov eax, cr0
    or eax, 0x00000001
    mov cr0, eax

    ; Переход в 32-bit сегмент
    jmp 0x10:pm_entry

disk_error:
    cli
    hlt
    jmp disk_error

; ============================================================
[bits 32]
pm_entry:
    mov ax, 0x18
    mov ds, ax
    mov ss, ax
    mov esp, 0x200000           ; стек ВЫШЕ ядра на 0x200000

    ; Serial (32-bit)
    pushad
    mov dx, SERIAL+5
.1: in al, dx
    test al, 0x20
    jz .1
    mov dx, SERIAL
    mov al, '3'
    out dx, al
    mov al, 0x0D
    out dx, al
    mov al, 0x0A
    out dx, al
    popad

    ; PAE
    mov eax, cr4
    or eax, 1 << 5
    mov cr4, eax

    ; CR3 = PML4
    mov eax, 0x1000
    mov cr3, eax

    ; EFER.LME
    mov ecx, 0xC0000080
    rdmsr
    or eax, (1 << 8)
    wrmsr

    ; PG → long mode
    mov eax, cr0
    or eax, 0x80000000
    mov cr0, eax

    ; Дальний прыжок в 64-bit сегмент
    jmp 0x08:lm_entry

; ============================================================
[bits 64]
lm_entry:
    mov ax, 0x18
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov rsp, 0x200000

    ; Serial debug
    mov dx, SERIAL+5
.1: in al, dx
    test al, 0x20
    jz .1
    mov dx, SERIAL
    mov al, '6'
    out dx, al
    mov al, 0x0D
    out dx, al
    mov al, 0x0A
    out dx, al

    ; Jump to kernel at 0x100000
    mov rax, 0x100000
    jmp rax

    cli
    hlt
    jmp $

; ============================================================
[bits 32]
gdt_start:
    dq 0x0000000000000000       ; NULL  (0x00)
    dq 0x00AF9A000000FFFF       ; 64-bit Code, L=1 (0x08)
    dq 0x00CF9A000000FFFF       ; 32-bit Code, D=1 (0x10)
    dq 0x00CF92000000FFFF       ; 32-bit Data      (0x18)
gdt_end:

gdt_desc:
    dw gdt_end - gdt_start - 1
    dd gdt_start