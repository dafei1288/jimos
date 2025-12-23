; JimLang OS Bootloader
; Multiboot-compliant bootloader for GRUB2
; 32-bit x86 protected mode

; Multiboot header constants
MBALIGN  equ  1 << 0                    ; align loaded modules on page boundaries
MEMINFO  equ  1 << 1                    ; provide memory map
FLAGS    equ  MBALIGN | MEMINFO         ; Multiboot 'flag' field
MAGIC    equ  0x1BADB002                ; 'magic number' lets bootloader find the header
CHECKSUM equ -(MAGIC + FLAGS)           ; checksum of above, to prove we are multiboot

; Declare a multiboot header that marks the program as a kernel
section .multiboot
align 4
    dd MAGIC
    dd FLAGS
    dd CHECKSUM

; Reserve stack space (16KB)
section .bss
align 16
stack_bottom:
resb 16384                              ; 16 KiB
stack_top:

; The kernel entry point
section .text
global _start
extern kernel_main

_start:
    ; Set up the stack
    mov esp, stack_top

    ; Push multiboot info (for later use)
    ; EAX contains magic value
    ; EBX contains physical address of multiboot info structure
    push ebx
    push eax

    ; Call the kernel main function
    call kernel_main

    ; If kernel_main returns, halt the CPU
    cli                                 ; Disable interrupts
.hang:
    hlt                                 ; Halt the CPU
    jmp .hang                           ; Infinite loop (in case of NMI)

; Size of the kernel (for debugging)
section .data
global kernel_start
global kernel_end
kernel_start: dd _start
kernel_end: dd $
