section .text

extern keyboard_handler

global irq1
irq1:
    pushad
    
    call keyboard_handler
    
    mov al, 0x20
    out 0x20, al
    
    popad
    iret
