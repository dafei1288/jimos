# JimLang OS

**一个最小化的操作系统，专为运行 JimLang 编程语言而设计**

[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)
[![Architecture](https://img.shields.io/badge/arch-x86-green.svg)]()
[![Status](https://img.shields.io/badge/status-in%20development-yellow.svg)]()

---

## 📖 项目简介

JimLang OS 是一个从零开始构建的教学型操作系统，旨在：
- 提供一个能直接启动进入 JimLang REPL 的运行环境
- 展示操作系统基本原理（引导、内核、驱动）
- 作为学习 OS 开发和编程语言集成的实践项目

### 当前状态

**阶段一**（进行中）：最小内核 + VGA 驱动
- ✅ Multiboot 兼容的 bootloader
- ✅ 32位保护模式内核
- ✅ VGA 文本模式驱动
- ✅ 基础字符串处理函数
- ⏳ 键盘驱动（待实现）
- ⏳ 内存管理（待实现）
- ⏳ JimLang 解释器集成（待实现）

---

## 🚀 快速开始

### 环境要求

#### Linux / WSL
```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install build-essential nasm qemu-system-x86 \
    grub-pc-bin xorriso mtools

# Arch Linux
sudo pacman -S base-devel nasm qemu grub xorriso mtools
```

#### Windows (MinGW/MSYS2)
```bash
pacman -S base-devel nasm mingw-w64-x86_64-gcc \
    mingw-w64-x86_64-grub mingw-w64-x86_64-xorriso
```

### 构建与运行

```bash
# 克隆项目
cd /d/working/mycode/jimlang-os

# 编译内核
make

# 在 QEMU 中运行
make run

# 清理构建产物
make clean
```

### 查看帮助
```bash
make help
```

---

## 📂 项目结构

```
jimlang-os/
├── boot/              # Bootloader 汇编代码
│   └── boot.asm       # Multiboot 引导程序
├── kernel/            # 内核 C 代码
│   ├── kernel.c       # 内核主入口
│   └── string.c       # 字符串处理函数
├── drivers/           # 硬件驱动
│   └── vga.c          # VGA 文本模式驱动
├── include/           # 头文件
│   ├── vga.h
│   ├── types.h
│   └── string.h
├── runtime/           # JimLang 运行时（待开发）
├── scripts/           # 构建辅助脚本
├── docs/              # 文档
├── examples/          # JimLang 示例脚本
├── iso/               # ISO 构建临时目录
├── build/             # 编译输出目录
├── linker.ld          # 链接器脚本
├── Makefile           # 主构建文件
└── README.md          # 本文件
```

---

## 🛠️ 技术栈

- **Bootloader**: GRUB 2 (Multiboot)
- **汇编器**: NASM
- **编译器**: GCC (32-bit cross-compiler)
- **链接器**: GNU ld
- **虚拟机**: QEMU
- **目标平台**: x86 (32-bit protected mode)
- **语言**: 汇编 + C (内核), Java (JimLang 解释器)

---

## 📚 开发路线图

### ✅ 阶段一：环境搭建与验证 (1-2周)
- [x] 创建项目结构
- [x] 编写 Multiboot bootloader
- [x] 实现最小内核 (Hello World)
- [x] VGA 文本驱动
- [x] 构建系统 (Makefile)

### ⏳ 阶段二：核心驱动开发 (2-3周)
- [ ] PS/2 键盘驱动
- [ ] 键盘输入缓冲区
- [ ] 简单的命令行输入
- [ ] 基本内存管理 (kmalloc)

### ⏳ 阶段三：JimLang 集成 (2-3周)
- [ ] GraalVM Native Image 编译 JimLang
- [ ] 或：用 C 重写 JimLang 核心解释器
- [ ] JNI 桥接层
- [ ] 系统调用接口

### ⏳ 阶段四：文件系统 (3-4周)
- [ ] 嵌入式 InitRD (ROM filesystem)
- [ ] 文件读取接口
- [ ] 支持执行 .jim 脚本文件

### ⏳ 阶段五：完整 REPL (2-3周)
- [ ] 交互式命令行
- [ ] 历史记录
- [ ] 多行输入支持
- [ ] 错误处理

### ⏳ 阶段六：优化与发布 (1-2周)
- [ ] 性能优化
- [ ] 完整文档
- [ ] 真机测试
- [ ] 发布可启动 ISO

**预计总时长**: 3-6个月

---

## 🔧 开发指南

### 编译内核
```bash
make              # 生成 ISO 镜像
make info         # 显示构建配置
```

### 调试
```bash
make debug        # 启动 QEMU 调试模式
make run-serial   # 查看串口输出
```

### 在真实硬件上测试
```bash
# 写入 U 盘 (谨慎操作！)
sudo dd if=jimlang-os.iso of=/dev/sdX bs=4M status=progress
sync
```

---

## 📖 学习资源

### 推荐阅读
1. **OSDev Wiki**: https://wiki.osdev.org/
   - [Bare Bones](https://wiki.osdev.org/Bare_Bones) - 最小内核教程
   - [Meaty Skeleton](https://wiki.osdev.org/Meaty_Skeleton) - 完整示例

2. **在线书籍**:
   - [Operating Systems: Three Easy Pieces](https://pages.cs.wisc.edu/~remzi/OSTEP/)
   - [The Little OS Book](https://littleosbook.github.io/)

3. **相关项目**:
   - [SerenityOS](https://github.com/SerenityOS/serenity) - 现代类 Unix OS
   - [ToaruOS](https://github.com/klange/toaruos) - 教学型操作系统

### 视频教程
- YouTube 搜索 "os dev tutorial"
- nanobyte 的操作系统开发系列

---

## ⚠️ 常见问题

### Q: 编译失败，提示找不到 `grub-mkrescue`
**A**: 安装 GRUB 工具：
```bash
# Ubuntu/Debian
sudo apt-get install grub-pc-bin xorriso

# Arch
sudo pacman -S grub xorriso
```

### Q: QEMU 无法启动
**A**: 确保安装了 QEMU：
```bash
sudo apt-get install qemu-system-x86
```

### Q: 如何在 Windows 上开发？
**A**: 推荐使用 WSL2 (Windows Subsystem for Linux) 或 MSYS2。

### Q: 能在真实硬件上运行吗？
**A**: 理论上可以，但目前仅在 QEMU 上测试。真机测试请自行承担风险。

---

## 🤝 贡献指南

欢迎提交 Issue 和 Pull Request！

### 开发流程
1. Fork 本项目
2. 创建特性分支 (`git checkout -b feature/amazing-feature`)
3. 提交更改 (`git commit -m 'Add amazing feature'`)
4. 推送到分支 (`git push origin feature/amazing-feature`)
5. 开启 Pull Request

---

## 📄 开源协议

本项目采用 **Apache License 2.0** 开源协议。详见 [LICENSE](LICENSE) 文件。

---

## 👨‍💻 作者

- **JimLang 语言**: [dafei1288](https://github.com/dafei1288)
- **JimLang OS**: 基于 JimLang 构建的操作系统项目

---

## 🙏 致谢

- [OSDev 社区](https://osdev.org/) 提供的丰富教程
- [GRUB](https://www.gnu.org/software/grub/) 引导加载器
- [QEMU](https://www.qemu.org/) 虚拟化平台

---

## 📞 联系方式

- 项目主页：`/d/working/mycode/jimlang-os`
- JimLang 项目：`/d/working/mycode/jimlang`

---

**注意**: 本项目仍处于早期开发阶段，许多功能尚未实现。欢迎关注开发进展！
