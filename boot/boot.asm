; JimLang OS Bootloader
MBALIGN  equ  1 << 0
MEMINFO  equ  1 << 1
FLAGS    equ  MBALIGN | MEMINFO
MAGIC    equ  0x1BADB002
CHECKSUM equ -(MAGIC + FLAGS)

section .multiboot
align 4
    dd MAGIC
    dd FLAGS
    dd CHECKSUM

section .bss
align 16
stack_bottom:
resb 16384
stack_top:

section .text
global _start
extern kernel_main

align 4
gdt_start:
    dq 0x0000000000000000
    dq 0x00CF9A000000FFFF
    dq 0x00CF92000000FFFF
gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

_start:
    cli
    
    ; Save multiboot parameters FIRST
    mov edi, eax    ; Save magic
    mov esi, ebx    ; Save mbi pointer
    
    ; Load GDT
    lgdt [gdt_descriptor]
    
    ; Reload segments
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    
    ; Far jump to reload CS
    jmp 0x08:.reload_cs

.reload_cs:
    ; Set up stack
    mov esp, stack_top
    
    ; Restore and push multiboot parameters
    push esi        ; EBX (mbi)
    push edi        ; EAX (magic)
    
    ; Call kernel
    call kernel_main
    
    cli
.hang:
    hlt
    jmp .hang
