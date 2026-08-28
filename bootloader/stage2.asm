[bits 16]
org 0x8000

start:
    ; --- Загрузка ядра с диска (сектор 10, 32 сектора) в 0x100000 ---
    mov ax, 0xFFFF
    mov es, ax
    mov bx, 0x0010              ; es:bx → 0xFFFF0 + 0x10 = 0x100000

    mov ah, 0x02
    mov al, 32                  ; 32 сектора (16 KB)
    mov ch, 0
    mov cl, 10                  ; сектор 10
    mov dh, 0
    mov dl, 0x80
    int 0x13

    jc disk_error

    ; --- Включение A20 gate ---
    in al, 0x92
    or al, 2
    out 0x92, al

    ; --- Страничные таблицы (identity-map первых 2MB) ---
    ; PML4  → 0x1000, PDPT → 0x2000, PD → 0x3000, PT → 0x4000
    ; Обнуляем через 0x0000:0x1000 → физический 0x1000, 16KB
    cld
    xor ax, ax
    mov es, ax
    mov di, 0x1000
    mov cx, 0x2000              ; 8192 слов = 16384 байта
    rep stosw

    ; PML4[0] = 0x2000 | 0x03
    mov ax, 0x0000
    mov es, ax
    mov word [es:0x1000], 0x2003
    mov word [es:0x1002], 0x0000

    ; PDPT[0] = 0x3000 | 0x03
    mov word [es:0x2000], 0x3003
    mov word [es:0x2002], 0x0000

    ; PD[0] = 0x4000 | 0x03
    mov word [es:0x3000], 0x4003
    mov word [es:0x3002], 0x0000

    ; PT[0..511] = identity-map первых 2MB
    mov di, 0x4000
    mov ebx, 0x00000083         ; present + writable + 4KB page
    mov cx, 512
.pt_loop:
    mov [es:di], ebx
    add ebx, 0x1000
    add di, 8
    loop .pt_loop

    ; --- Загрузка GDT (с 64-bit код-сегментом, L=1) ---
    lgdt [gdt_desc]

    ; --- Long mode ---
    mov eax, cr4
    or eax, 1 << 5              ; CR4.PAE
    mov cr4, eax

    mov eax, 0x1000             ; CR3 = PML4
    mov cr3, eax

    mov ecx, 0xC0000080         ; MSR EFER
    rdmsr
    or eax, 1 << 8              ; EFER.LME
    wrmsr

    mov eax, cr0
    or eax, 0x80000001          ; CR0.PE + CR0.PG
    mov cr0, eax

    ; Дальний прыжок в 64-bit сегмент
    jmp 0x08:lm_entry

disk_error:
    cli
    hlt
    jmp disk_error

[bits 64]
lm_entry:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov rsp, 0x200000

    ; Прыжок в ядро через far return (нельзя jmp seg:off в 64-bit)
    push 0x08
    mov rax, 0x100000
    push rax
    retfq

    cli
    hlt
    jmp $

[bits 32]
gdt_start:
    dq 0x0000000000000000       ; NULL
    dq 0x00AF9A000000FFFF       ; 64-bit Code, L=1
    dq 0x00CF92000000FFFF       ; 32-bit Data
gdt_end:

gdt_desc:
    dw gdt_end - gdt_start - 1
    dd gdt_start