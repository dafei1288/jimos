#!/usr/bin/env bash
# Quick build test for Phase 2

set -e

echo "========================================"
echo "  JimLang OS Phase 2 - Build Test"
echo "========================================"
echo ""

cd "$(dirname "$0")/.."

echo "Step 1: Cleaning previous build..."
make clean
echo ""

echo "Step 2: Building with keyboard support..."
make
echo ""

echo "Step 3: Checking generated files..."
if [ -f "jimlang-os.iso" ]; then
    echo "✓ ISO file created successfully"
    ls -lh jimlang-os.iso
else
    echo "✗ ISO file not found!"
    exit 1
fi

if [ -f "build/jimlang.bin" ]; then
    echo "✓ Kernel binary created successfully"
    ls -lh build/jimlang.bin
else
    echo "✗ Kernel binary not found!"
    exit 1
fi

echo ""
echo "Step 4: Listing new object files..."
echo "Kernel objects:"
ls -1 build/kernel/*.o 2>/dev/null || echo "  (none)"
echo ""
echo "Driver objects:"
ls -1 build/drivers/*.o 2>/dev/null || echo "  (none)"
echo ""

echo "========================================"
echo "✓ Build successful!"
echo ""
echo "Run with: make run"
echo ""
echo "Test commands in QEMU:"
echo "  - Type 'help' to see available commands"
echo "  - Type 'version' to check version"
echo "  - Type 'clear' to clear screen"
echo "  - Press Ctrl+C to exit QEMU"
echo "========================================"
