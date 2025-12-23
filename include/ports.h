#ifndef PORTS_H
#define PORTS_H

#include "types.h"

// Port I/O functions for x86

// Read a byte from a port
static inline uint8_t inb(uint16_t port) {
    uint8_t result;
    asm volatile("inb %1, %0" : "=a"(result) : "Nd"(port));
    return result;
}

// Write a byte to a port
static inline void outb(uint16_t port, uint8_t data) {
    asm volatile("outb %0, %1" : : "a"(data), "Nd"(port));
}

// Read a word (2 bytes) from a port
static inline uint16_t inw(uint16_t port) {
    uint16_t result;
    asm volatile("inw %1, %0" : "=a"(result) : "Nd"(port));
    return result;
}

// Write a word to a port
static inline void outw(uint16_t port, uint16_t data) {
    asm volatile("outw %0, %1" : : "a"(data), "Nd"(port));
}

// I/O wait - short delay for old hardware
static inline void io_wait(void) {
    outb(0x80, 0);
}

#endif // PORTS_H
