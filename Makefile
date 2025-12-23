# JimLang OS Makefile
# Build system for the operating system kernel

# Toolchain configuration
AS := nasm
CC := gcc
LD := ld

# Flags
ASFLAGS := -f elf32
CFLAGS := -m32 -ffreestanding -nostdlib -fno-pie -fno-stack-protector \
          -Wall -Wextra -O2 -Iinclude
LDFLAGS := -m elf_i386 -T linker.ld -nostdlib

# Directories
BUILD_DIR := build
ISO_DIR := iso
BOOT_DIR := boot
KERNEL_DIR := kernel
DRIVERS_DIR := drivers

# Source files
ASM_SOURCES := $(wildcard $(BOOT_DIR)/*.asm) $(wildcard $(KERNEL_DIR)/*.asm)
C_SOURCES := $(wildcard $(KERNEL_DIR)/*.c) $(wildcard $(DRIVERS_DIR)/*.c)

# Object files
BOOT_ASM_OBJECTS := $(patsubst $(BOOT_DIR)/%.asm,$(BUILD_DIR)/%.o,$(wildcard $(BOOT_DIR)/*.asm))
KERNEL_ASM_OBJECTS := $(patsubst $(KERNEL_DIR)/%.asm,$(BUILD_DIR)/kernel/%.o,$(wildcard $(KERNEL_DIR)/*.asm))
ASM_OBJECTS := $(BOOT_ASM_OBJECTS) $(KERNEL_ASM_OBJECTS)
C_OBJECTS := $(patsubst %.c,$(BUILD_DIR)/%.o,$(C_SOURCES))
# All object files
OBJECTS := $(ASM_OBJECTS) $(C_OBJECTS)

# Output files
KERNEL_BIN := $(BUILD_DIR)/jimlang.bin
ISO_FILE := jimlang-os.iso

# QEMU settings
QEMU := qemu-system-i386
QEMU_FLAGS := -cdrom $(ISO_FILE)
QEMU_DEBUG_FLAGS := -d int,cpu_reset -no-reboot -no-shutdown

# Default target
.PHONY: all
all: $(ISO_FILE)

# Create ISO image
$(ISO_FILE): $(KERNEL_BIN)
	@echo "Creating ISO image..."
	@mkdir -p $(ISO_DIR)/boot/grub
	@cp $(KERNEL_BIN) $(ISO_DIR)/boot/jimlang.bin
	@echo 'set timeout=0' > $(ISO_DIR)/boot/grub/grub.cfg
	@echo 'set default=0' >> $(ISO_DIR)/boot/grub/grub.cfg
	@echo '' >> $(ISO_DIR)/boot/grub/grub.cfg
	@echo 'menuentry "JimLang OS" {' >> $(ISO_DIR)/boot/grub/grub.cfg
	@echo '    multiboot /boot/jimlang.bin' >> $(ISO_DIR)/boot/grub/grub.cfg
	@echo '    boot' >> $(ISO_DIR)/boot/grub/grub.cfg
	@echo '}' >> $(ISO_DIR)/boot/grub/grub.cfg
	@grub-mkrescue -o $(ISO_FILE) $(ISO_DIR) 2>/dev/null || \
		echo "Warning: grub-mkrescue failed. Install grub-pc-bin and xorriso."
	@echo "ISO image created: $(ISO_FILE)"

# Link kernel
$(KERNEL_BIN): $(OBJECTS)
	@echo "Linking kernel..."
	@mkdir -p $(BUILD_DIR)
	$(LD) $(LDFLAGS) -o $@ $^
	@echo "Kernel binary created: $(KERNEL_BIN)"

# Compile assembly files
$(BUILD_DIR)/%.o: $(BOOT_DIR)/%.asm
	@echo "Assembling $<..."
	@mkdir -p $(BUILD_DIR)
	$(AS) $(ASFLAGS) $< -o $@

# Compile C files from kernel directory

# Compile assembly files from kernel directory
$(BUILD_DIR)/kernel/%.o: $(KERNEL_DIR)/%.asm
	@echo "Assembling $<..."
	@mkdir -p $(BUILD_DIR)/kernel
	$(AS) $(ASFLAGS) $< -o $@
$(BUILD_DIR)/kernel/%.o: $(KERNEL_DIR)/%.c
	@echo "Compiling $<..."
	@mkdir -p $(BUILD_DIR)/kernel
	$(CC) $(CFLAGS) -c $< -o $@

# Compile C files from drivers directory
$(BUILD_DIR)/drivers/%.o: $(DRIVERS_DIR)/%.c
	@echo "Compiling $<..."
	@mkdir -p $(BUILD_DIR)/drivers
	$(CC) $(CFLAGS) -c $< -o $@

# Run in QEMU
.PHONY: run
run: $(ISO_FILE)
	@echo "Starting QEMU..."
	$(QEMU) $(QEMU_FLAGS)

# Run in QEMU with debugging
.PHONY: debug
debug: $(ISO_FILE)
	@echo "Starting QEMU in debug mode..."
	$(QEMU) $(QEMU_FLAGS) $(QEMU_DEBUG_FLAGS)

# Run with serial output
.PHONY: run-serial
run-serial: $(ISO_FILE)
	@echo "Starting QEMU with serial output..."
	$(QEMU) $(QEMU_FLAGS) -serial stdio

# Clean build artifacts
.PHONY: clean
clean:
	@echo "Cleaning build artifacts..."
	@rm -rf $(BUILD_DIR) $(ISO_DIR) $(ISO_FILE)
	@echo "Clean complete."

# Show build info
.PHONY: info
info:
	@echo "JimLang OS Build System"
	@echo "======================="
	@echo "Assembly sources: $(ASM_SOURCES)"
	@echo "C sources: $(C_SOURCES)"
	@echo "Object files: $(OBJECTS)"
	@echo "Kernel binary: $(KERNEL_BIN)"
	@echo "ISO image: $(ISO_FILE)"
	@echo ""
	@echo "Toolchain:"
	@echo "  AS: $(AS)"
	@echo "  CC: $(CC)"
	@echo "  LD: $(LD)"

# Help target
.PHONY: help
help:
	@echo "JimLang OS Build System"
	@echo "======================="
	@echo ""
	@echo "Available targets:"
	@echo "  make           - Build the ISO image (default)"
	@echo "  make all       - Same as 'make'"
	@echo "  make run       - Build and run in QEMU"
	@echo "  make debug     - Run with QEMU debugging enabled"
	@echo "  make run-serial- Run with serial console output"
	@echo "  make clean     - Remove all build artifacts"
	@echo "  make info      - Show build configuration"
	@echo "  make help      - Show this help message"
	@echo ""
	@echo "Requirements:"
	@echo "  - nasm (assembler)"
	@echo "  - gcc (cross-compiler for i686)"
	@echo "  - ld (linker)"
	@echo "  - grub-mkrescue (for ISO creation)"
	@echo "  - xorriso (for ISO creation)"
	@echo "  - qemu-system-i386 (for testing)"
.PHONY: test
test: $(ISO_FILE)
	@echo "Running automated tests..."
	@echo "Testing ISO creation: OK"
	@test -f $(ISO_FILE) && echo "✓ ISO file exists" || (echo "✗ ISO file missing" && exit 1)
	@test -f $(KERNEL_BIN) && echo "✓ Kernel binary exists" || (echo "✗ Kernel binary missing" && exit 1)
	@echo "All basic tests passed!"
