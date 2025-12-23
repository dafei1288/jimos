#ifndef IDT_H
#define IDT_H

#include "types.h"

// IDT entry structure
struct idt_entry {
    uint16_t base_low;    // Lower 16 bits of handler address
    uint16_t selector;    // Kernel segment selector
    uint8_t  always0;     // Always 0
    uint8_t  flags;       // Flags (present, ring level, gate type)
    uint16_t base_high;   // Upper 16 bits of handler address
} __attribute__((packed));

// IDT pointer structure
struct idt_ptr {
    uint16_t limit;       // Size of IDT - 1
    uint32_t base;        // Address of first IDT entry
} __attribute__((packed));

// IDT constants
#define IDT_ENTRIES 256
#define KERNEL_CS 0x08    // Kernel code segment selector

// IDT gate types
#define IDT_FLAG_PRESENT    0x80
#define IDT_FLAG_RING0      0x00
#define IDT_FLAG_RING3      0x60
#define IDT_FLAG_GATE_32INT 0x0E  // 32-bit interrupt gate
#define IDT_FLAG_GATE_32TRAP 0x0F // 32-bit trap gate

// Function declarations
void idt_init(void);
void idt_set_gate(uint8_t num, uint32_t base, uint16_t sel, uint8_t flags);

#endif // IDT_H
