/*
 * JimLang OS - Minimal Kernel
 * Entry point and initialization
 */

#include "vga.h"
#include "types.h"
#include "string.h"
#include "idt.h"
#include "keyboard.h"
extern char keyboard_buffer[];
extern int buffer_read_pos;
extern int buffer_write_pos;
#define KEYBOARD_BUFFER_SIZE 256
#include "ports.h"

// Multiboot information structure (basic version)
struct multiboot_info {
    uint32_t flags;
    uint32_t mem_lower;
    uint32_t mem_upper;
    uint32_t boot_device;
    uint32_t cmdline;
    uint32_t mods_count;
    uint32_t mods_addr;
} __attribute__((packed));

// Kernel panic function
void panic(const char* message) {
    vga_set_color(VGA_COLOR_WHITE, VGA_COLOR_RED);
    vga_print("\n\n*** KERNEL PANIC ***\n");
    vga_print(message);
    vga_print("\nSystem halted.");

    // Halt the CPU
    while(1) {
        asm volatile("cli; hlt");
    }
}

// Convert integer to string
void itoa(int num, char* str, int base) {
    int i = 0;
    bool is_negative = false;

    if (num == 0) {
        str[i++] = '0';
        str[i] = '\0';
        return;
    }

    if (num < 0 && base == 10) {
        is_negative = true;
        num = -num;
    }

    while (num != 0) {
        int rem = num % base;
        str[i++] = (rem > 9) ? (rem - 10) + 'A' : rem + '0';
        num = num / base;
    }

    if (is_negative) {
        str[i++] = '-';
    }

    str[i] = '\0';

    // Reverse string
    int start = 0;
    int end = i - 1;
    while (start < end) {
        char temp = str[start];
        str[start] = str[end];
        str[end] = temp;
        start++;
        end--;
    }
}

// Forward declaration
void shell(void);

// Simple command handler
void handle_command(const char* cmd) {
    if (strcmp(cmd, "help") == 0) {
        vga_set_color(VGA_COLOR_LIGHT_CYAN, VGA_COLOR_BLACK);
        vga_print("Available commands:\n");
        vga_print("  help    - Show this help message\n");
        vga_print("  clear   - Clear the screen\n");
        vga_print("  echo    - Echo back input\n");
        vga_print("  version - Show OS version\n");
        vga_print("  mem     - Show memory info\n");
        vga_print("  reboot  - Reboot the system\n");
    } else if (strcmp(cmd, "clear") == 0) {
        vga_clear();
    } else if (strcmp(cmd, "version") == 0) {
        vga_set_color(VGA_COLOR_LIGHT_GREEN, VGA_COLOR_BLACK);
        vga_print("JimLang OS Version 0.2.0\n");
        vga_print("Built with keyboard support!\n");
    } else if (strcmp(cmd, "reboot") == 0) {
        vga_set_color(VGA_COLOR_LIGHT_RED, VGA_COLOR_BLACK);
        vga_print("Rebooting...\n");
        // Pulse the CPU reset line
        asm volatile("cli");
        uint8_t temp;
        do {
            temp = inb(0x64);
            if (temp & 0x01) inb(0x60);
        } while (temp & 0x02);
        outb(0x64, 0xFE);
        asm volatile("hlt");
    } else if (strlen(cmd) > 0) {
        vga_set_color(VGA_COLOR_LIGHT_RED, VGA_COLOR_BLACK);
        vga_print("Unknown command: ");
        vga_set_color(VGA_COLOR_WHITE, VGA_COLOR_BLACK);
        vga_print(cmd);
        vga_print("\nType 'help' for available commands.\n");
    }
}

// Simple shell loop

// Main kernel entry point
void kernel_main(uint32_t magic, struct multiboot_info* mbi) {
    // Initialize VGA driver
    vga_init();

    // Display welcome banner
    vga_set_color(VGA_COLOR_LIGHT_CYAN, VGA_COLOR_BLACK);
    vga_print("========================================\n");
    vga_print("       JimLang OS - Version 0.2.0      \n");
    vga_print("========================================\n\n");

    // Check if we were booted by a Multiboot bootloader
    vga_set_color(VGA_COLOR_LIGHT_GREEN, VGA_COLOR_BLACK);
    if (magic != 0x2BADB002) {
        panic("Invalid magic number! Not booted via Multiboot.");
    }
    vga_print("[OK] Multiboot verified\n");

    // Display memory information
    if (mbi->flags & 0x01) {
        char mem_str[32];
        vga_print("[OK] Memory detected: ");
        itoa(mbi->mem_lower, mem_str, 10);
        vga_print(mem_str);
        vga_print(" KB (lower) + ");
        itoa(mbi->mem_upper, mem_str, 10);
        vga_print(mem_str);
        vga_print(" KB (upper)\n");
    }

    vga_print("[OK] VGA driver initialized\n");

    // Initialize interrupts
    vga_print("[OK] Initializing IDT...\n");
    idt_init();
    vga_print("[OK] IDT initialized\n");

    // Initialize keyboard
    vga_print("[OK] Initializing keyboard...\n");
    keyboard_init();
    vga_print("[OK] Keyboard initialized\n");

    vga_print("[OK] Kernel initialization complete\n");

    // Display welcome message
    vga_set_color(VGA_COLOR_LIGHT_BROWN, VGA_COLOR_BLACK);
    vga_print("\nWelcome to JimLang OS!\n");
    vga_print("A minimal operating system for the JimLang programming language.\n");

    vga_set_color(VGA_COLOR_WHITE, VGA_COLOR_BLACK);
    vga_print("System Status: Running with keyboard support\n");

    // Start shell
    shell();

    // Should never reach here
    while(1) {
        asm volatile("hlt");
    }
}

void shell(void) {
    char command[256];

    vga_set_color(VGA_COLOR_LIGHT_GREEN, VGA_COLOR_BLACK);
    vga_print("\n=== JimLang Shell ===\n");
    vga_print("Type 'help' for available commands.\n\n");

    vga_set_color(VGA_COLOR_WHITE, VGA_COLOR_BLACK);

    while(1) {
        vga_set_color(VGA_COLOR_LIGHT_CYAN, VGA_COLOR_BLACK);
        vga_print("jimlang> ");
        vga_set_color(VGA_COLOR_WHITE, VGA_COLOR_BLACK);

        keyboard_readline(command, sizeof(command));
        handle_command(command);
    }
}
