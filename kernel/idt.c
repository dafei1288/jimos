#include "idt.h"
#include "vga.h"
#include "ports.h"

static struct idt_entry idt[IDT_ENTRIES];
static struct idt_ptr idtp;

extern void irq1(void);

void idt_set_gate(uint8_t num, uint32_t base, uint16_t sel, uint8_t flags) {
    idt[num].base_low = base & 0xFFFF;
    idt[num].base_high = (base >> 16) & 0xFFFF;
    idt[num].selector = sel;
    idt[num].always0 = 0;
    idt[num].flags = flags;
}

static void pic_remap(void) {
    outb(0x20, 0x11);
    io_wait();
    outb(0xA0, 0x11);
    io_wait();
    
    outb(0x21, 0x20);
    io_wait();
    outb(0xA1, 0x28);
    io_wait();
    
    outb(0x21, 0x04);
    io_wait();
    outb(0xA1, 0x02);
    io_wait();
    
    outb(0x21, 0x01);
    io_wait();
    outb(0xA1, 0x01);
    io_wait();
    
    outb(0x21, 0xFD);  // Mask all except IRQ1 (keyboard)
    outb(0xA1, 0xFF);  // Mask all on slave
}

void idt_init(void) {
    idtp.limit = (sizeof(struct idt_entry) * IDT_ENTRIES) - 1;
    idtp.base = (uint32_t)&idt;
    
    // Clear IDT
    for (int i = 0; i < IDT_ENTRIES; i++) {
        idt_set_gate(i, 0, 0, 0);
    }
    
    pic_remap();
    
    // Set keyboard interrupt (IRQ1 = INT 33)
    idt_set_gate(33, (uint32_t)irq1, 0x08, 0x8E);
    
    // Load IDT
    asm volatile("lidt %0" : : "m"(idtp));
    
    // Enable interrupts
    asm volatile("sti");
}
