#!/usr/bin/env bash
# JimLang OS Environment Check Script
# Verifies that all required tools are installed

set -e

echo "======================================"
echo "JimLang OS Environment Check"
echo "======================================"
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check function
check_tool() {
    local tool=$1
    local package=$2
    local min_version=$3

    echo -n "Checking for $tool... "

    if command -v "$tool" &> /dev/null; then
        local version=$($tool --version 2>&1 | head -n1)
        echo -e "${GREEN}✓${NC} Found: $version"
        return 0
    else
        echo -e "${RED}✗${NC} Not found"
        echo "  Install with: $package"
        return 1
    fi
}

# Track errors
ERRORS=0

# Check essential tools
echo "=== Essential Tools ==="
check_tool "nasm" "sudo apt-get install nasm" || ((ERRORS++))
check_tool "gcc" "sudo apt-get install build-essential" || ((ERRORS++))
check_tool "ld" "sudo apt-get install binutils" || ((ERRORS++))
check_tool "make" "sudo apt-get install make" || ((ERRORS++))

echo ""
echo "=== ISO Creation Tools ==="
check_tool "grub-mkrescue" "sudo apt-get install grub-pc-bin" || ((ERRORS++))
check_tool "xorriso" "sudo apt-get install xorriso" || ((ERRORS++))

echo ""
echo "=== Testing Tools ==="
check_tool "qemu-system-i386" "sudo apt-get install qemu-system-x86" || ((ERRORS++))

echo ""
echo "=== Optional Tools ==="
check_tool "gdb" "sudo apt-get install gdb" || echo "  (Optional, for debugging)"

echo ""
echo "======================================"

# Check GCC 32-bit support
echo -n "Checking GCC 32-bit support... "
cat > /tmp/test32.c << EOF
int main() { return 0; }
EOF

if gcc -m32 /tmp/test32.c -o /tmp/test32 2>/dev/null; then
    echo -e "${GREEN}✓${NC} Available"
    rm -f /tmp/test32.c /tmp/test32
else
    echo -e "${RED}✗${NC} Not available"
    echo "  Install with: sudo apt-get install gcc-multilib"
    ((ERRORS++))
    rm -f /tmp/test32.c
fi

# Summary
echo ""
echo "======================================"
if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed!${NC}"
    echo "You can now build JimLang OS with: make"
    exit 0
else
    echo -e "${RED}✗ $ERRORS check(s) failed${NC}"
    echo ""
    echo "Install missing dependencies and run this script again."
    echo ""
    echo "Quick install (Ubuntu/Debian):"
    echo "  sudo apt-get update"
    echo "  sudo apt-get install build-essential nasm qemu-system-x86 \\"
    echo "      grub-pc-bin xorriso mtools gcc-multilib gdb"
    exit 1
fi
