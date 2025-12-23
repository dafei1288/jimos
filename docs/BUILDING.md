# JimLang OS 构建指南

本文档详细说明如何在不同平台上构建和运行 JimLang OS。

---

## 目录
- [系统要求](#系统要求)
- [Linux 环境配置](#linux-环境配置)
- [Windows 环境配置](#windows-环境配置)
- [构建步骤](#构建步骤)
- [测试与调试](#测试与调试)
- [常见问题](#常见问题)

---

## 系统要求

### 必需工具
- **NASM** (Netwide Assembler) - 汇编器
- **GCC** - GNU C 编译器 (支持 32 位)
- **GNU ld** - 链接器
- **GNU Make** - 构建工具
- **GRUB** - 引导加载器工具 (grub-mkrescue)
- **xorriso** - ISO 镜像制作工具
- **QEMU** - x86 虚拟机（用于测试）

### 可选工具
- **GDB** - 调试器
- **mtools** - FAT 文件系统工具

---

## Linux 环境配置

### Ubuntu / Debian
```bash
sudo apt-get update
sudo apt-get install -y \
    build-essential \
    nasm \
    qemu-system-x86 \
    grub-pc-bin \
    xorriso \
    mtools \
    gdb
```

### Arch Linux
```bash
sudo pacman -S base-devel nasm qemu grub xorriso mtools gdb
```

### Fedora / RHEL
```bash
sudo dnf groupinstall "Development Tools"
sudo dnf install nasm qemu-system-x86 grub2-tools-extra xorriso mtools gdb
```

### 验证安装
```bash
nasm -version       # 应显示 NASM 版本
gcc --version       # 应显示 GCC 版本
ld --version        # 应显示 GNU ld 版本
qemu-system-i386 --version  # 应显示 QEMU 版本
grub-mkrescue --version     # 应显示 GRUB 版本
```

---

## Windows 环境配置

### 方案一：WSL2 (推荐)

1. 启用 WSL2
```powershell
# 管理员权限运行 PowerShell
wsl --install
wsl --set-default-version 2
```

2. 安装 Ubuntu
```powershell
wsl --install -d Ubuntu
```

3. 在 WSL 中按照 [Linux 环境配置](#linux-环境配置) 进行

### 方案二：MSYS2

1. 下载并安装 MSYS2：https://www.msys2.org/

2. 打开 MSYS2 MINGW64 终端，运行：
```bash
pacman -Syu
pacman -S base-devel mingw-w64-x86_64-gcc nasm \
    mingw-w64-x86_64-qemu mingw-w64-x86_64-grub \
    mingw-w64-x86_64-xorriso
```

3. 将 MSYS2 添加到 PATH（可选）

---

## 构建步骤

### 1. 获取源代码
```bash
cd /d/working/mycode/jimlang-os
```

### 2. 编译内核
```bash
make
```

这将执行以下步骤：
1. 汇编 `boot/boot.asm` → `build/boot.o`
2. 编译所有 `.c` 文件 → `build/*.o`
3. 链接所有目标文件 → `build/jimlang.bin`
4. 创建 GRUB 配置文件
5. 生成可启动 ISO → `jimlang-os.iso`

### 3. 查看构建信息
```bash
make info
```

输出示例：
```
JimLang OS Build System
=======================
Assembly sources: boot/boot.asm
C sources: kernel/kernel.c kernel/string.c drivers/vga.c
Object files: build/boot.o build/kernel/kernel.o ...
Kernel binary: build/jimlang.bin
ISO image: jimlang-os.iso
```

---

## 测试与调试

### 在 QEMU 中运行
```bash
make run
```

这将启动 QEMU 并加载 ISO 镜像。你应该看到：
```
========================================
       JimLang OS - Version 0.1.0
========================================

[OK] Multiboot verified
[OK] Memory detected: ...
[OK] VGA driver initialized
[OK] Kernel initialization complete

Welcome to JimLang OS!
...
```

### 调试模式
```bash
make debug
```

启用 QEMU 调试输出，显示中断、CPU 重置等信息。

### 串口输出
```bash
make run-serial
```

将内核输出重定向到终端（需要在内核中实现串口驱动）。

### 使用 GDB 调试

终端 1 - 启动 QEMU 并等待 GDB：
```bash
qemu-system-i386 -cdrom jimlang-os.iso -s -S
```

终端 2 - 连接 GDB：
```bash
gdb build/jimlang.bin
(gdb) target remote localhost:1234
(gdb) break kernel_main
(gdb) continue
```

---

## 常见构建问题

### 问题：`grub-mkrescue: command not found`

**解决方案**：
```bash
# Ubuntu/Debian
sudo apt-get install grub-pc-bin

# Arch
sudo pacman -S grub
```

### 问题：`xorriso: command not found`

**解决方案**：
```bash
# Ubuntu/Debian
sudo apt-get install xorriso

# Arch
sudo pacman -S libisoburn
```

### 问题：编译器报错 `-m32 not supported`

**原因**：缺少 32 位库支持（在 64 位系统上）

**解决方案**：
```bash
# Ubuntu/Debian
sudo apt-get install gcc-multilib g++-multilib

# Arch
sudo pacman -S lib32-gcc-libs
```

### 问题：链接错误 `cannot find crt*.o`

**原因**：缺少 C 运行时库

**解决方案**：确保使用 `-nostdlib` 和 `-ffreestanding` 标志（已在 Makefile 中配置）

### 问题：QEMU 黑屏或重启

**可能原因**：
1. 内核 panic
2. Multiboot 头损坏
3. 链接器脚本错误

**调试方法**：
```bash
make debug  # 查看详细错误信息
```

---

## 高级选项

### 自定义编译标志

编辑 `Makefile`，修改：
```makefile
CFLAGS := -m32 -ffreestanding -nostdlib -fno-pie -O2 -Iinclude -g
#                                                             ^^ 添加调试符号
```

### 更改优化级别

```makefile
CFLAGS := ... -O0  # 禁用优化（便于调试）
CFLAGS := ... -O2  # 标准优化（推荐）
CFLAGS := ... -O3  # 激进优化
```

### 启用额外警告

```makefile
CFLAGS := ... -Wall -Wextra -Wpedantic -Werror
```

---

## 在真实硬件上测试

⚠️ **警告**：在真实硬件上测试可能导致数据丢失。请自行承担风险。

### 制作可启动 U 盘

1. 识别 U 盘设备：
```bash
lsblk  # 例如：/dev/sdb
```

2. 写入 ISO：
```bash
sudo dd if=jimlang-os.iso of=/dev/sdX bs=4M status=progress
sync
```

3. 从 U 盘启动计算机

### 预期兼容性

- ✅ 大多数 x86 PC（BIOS 模式）
- ✅ 虚拟机（VirtualBox, VMware, QEMU）
- ⚠️ UEFI 系统需要额外配置
- ❌ ARM 设备不支持

---

## 清理构建产物

```bash
make clean  # 删除所有编译输出
```

这将删除：
- `build/` 目录
- `iso/` 目录
- `jimlang-os.iso` 文件

---

## 下一步

成功构建后，阅读以下文档：
- [ARCHITECTURE.md](ARCHITECTURE.md) - 系统架构说明
- [DEVELOPMENT.md](DEVELOPMENT.md) - 开发指南
- [项目根目录 README.md](../README.md) - 项目概览

---

如有问题，请参考 [常见问题](#常见问题) 或在项目 Issue 中提问。
