#include "keyboard.h"
#include "ports.h"
#include "vga.h"

char keyboard_buffer[KEYBOARD_BUFFER_SIZE];
int buffer_read_pos = 0;
int buffer_write_pos = 0;

static const char scancode_to_ascii[128] = {
    0,  27, '1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '-', '=', '\b',
    '\t', 'q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p', '[', ']', '\n',
    0,    'a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', ';', '\'', '`',
    0,    '\\', 'z', 'x', 'c', 'v', 'b', 'n', 'm', ',', '.', '/', 0,
    '*',  0,   ' ', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
};

void keyboard_init(void) {
    buffer_read_pos = 0;
    buffer_write_pos = 0;
}

void keyboard_handler(void) {
    uint8_t scancode = inb(KEYBOARD_DATA_PORT);
    
    if (scancode & 0x80) return;  // Ignore releases
    
    char ascii = scancode_to_ascii[scancode];
    if (ascii != 0) {
        int next = (buffer_write_pos + 1) % KEYBOARD_BUFFER_SIZE;
        if (next != buffer_read_pos) {
            keyboard_buffer[buffer_write_pos] = ascii;
            buffer_write_pos = next;
        }
    }
}

bool keyboard_has_input(void) {
    return buffer_read_pos != buffer_write_pos;
}

char keyboard_getchar(void) {
    while (!keyboard_has_input()) {
        asm volatile("pause");  // Hint to CPU this is a spin-wait loop
    }
    char c = keyboard_buffer[buffer_read_pos];
    buffer_read_pos = (buffer_read_pos + 1) % KEYBOARD_BUFFER_SIZE;
    return c;
}

void keyboard_readline(char* buffer, int max_len) {
    int pos = 0;
    while (pos < max_len - 1) {
        char c = keyboard_getchar();
        if (c == '\n') {
            vga_putchar('\n');
            break;
        } else if (c == '\b') {
            if (pos > 0) {
                pos--;
                vga_putchar('\b');
                vga_putchar(' ');
                vga_putchar('\b');
            }
        } else if (c >= 32 && c <= 126) {
            buffer[pos++] = c;
            vga_putchar(c);
        }
    }
    buffer[pos] = '\0';
}
