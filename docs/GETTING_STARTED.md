# JimLang OS 快速入门指南

欢迎来到 JimLang OS！本指南将帮助你在 10 分钟内完成第一次构建和运行。

---

## 🚀 三步快速开始

### 第一步：检查环境

```bash
cd /d/working/mycode/jimlang-os
./scripts/check-env.sh
```

如果检查失败，按照提示安装缺失的工具。

### 第二步：构建系统

```bash
make
```

预期输出：
```
Assembling boot/boot.asm...
Compiling kernel/kernel.c...
Compiling drivers/vga.c...
Compiling kernel/string.c...
Linking kernel...
Creating ISO image...
ISO image created: jimlang-os.iso
```

### 第三步：运行测试

```bash
make run
```

你将看到 QEMU 启动并显示：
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

---

## 📁 项目文件清单

```
jimlang-os/
├── boot/boot.asm          ✅ Multiboot 引导程序
├── kernel/
│   ├── kernel.c           ✅ 内核主程序
│   └── string.c           ✅ 字符串工具函数
├── drivers/vga.c          ✅ VGA 文本驱动
├── include/
│   ├── vga.h              ✅ VGA 头文件
│   ├── types.h            ✅ 类型定义
│   └── string.h           ✅ 字符串头文件
├── linker.ld              ✅ 链接器脚本
├── Makefile               ✅ 构建系统
├── README.md              ✅ 项目说明
├── docs/
│   ├── BUILDING.md        ✅ 详细构建指南
│   └── GETTING_STARTED.md ✅ 本文件
└── scripts/
    └── check-env.sh       ✅ 环境检查脚本
```

---

## 🎯 下一步做什么？

### 阶段一已完成 ✅
- [x] 项目结构搭建
- [x] Bootloader 实现
- [x] 最小内核
- [x] VGA 驱动
- [x] 构建系统

### 阶段二：添加键盘支持（下一步）

参考计划中的步骤：
1. 实现 PS/2 键盘驱动
2. 添加键盘中断处理
3. 实现简单的命令行输入

### 修改内核代码

编辑文件：
```bash
vim kernel/kernel.c    # 或使用你喜欢的编辑器
```

重新编译：
```bash
make clean && make run
```

---

## 📚 推荐学习路径

1. **理解当前代码**
   - 阅读 `boot/boot.asm` - 了解启动过程
   - 阅读 `kernel/kernel.c` - 了解内核初始化
   - 阅读 `drivers/vga.c` - 了解驱动编写

2. **学习 OS 开发基础**
   - [OSDev Wiki](https://wiki.osdev.org/)
   - [Bare Bones 教程](https://wiki.osdev.org/Bare_Bones)

3. **开始添加功能**
   - 参考 README.md 中的路线图
   - 按阶段逐步实现

---

## 💡 常用命令

```bash
make            # 编译并生成 ISO
make run        # 在 QEMU 中运行
make debug      # 调试模式运行
make clean      # 清理构建产物
make info       # 查看构建信息
make help       # 查看所有命令
```

---

## 🐛 遇到问题？

1. 查看 [docs/BUILDING.md](BUILDING.md) 的常见问题部分
2. 运行 `./scripts/check-env.sh` 检查环境
3. 确保在项目根目录执行命令

---

## 🎉 成功了！

恭喜你完成了 JimLang OS 的第一次构建！

现在你有了：
- ✅ 一个可启动的操作系统内核
- ✅ 完整的开发环境
- ✅ 清晰的开发路线图

准备好继续开发了吗？让我们开始实现键盘驱动吧！
