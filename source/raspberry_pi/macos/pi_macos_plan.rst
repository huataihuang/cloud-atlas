.. _pi_macos_plan:

=============================
树莓派5运行无头macOS规划
=============================

和 :ref:`unixnu_macos_ios_on_non-apple_arm` 需要投入资金(购买适合运行的第三发ARM64硬件，如小米6Pro平板)不同，我现在手头就有 :ref:`pi_5` ，能够通过无头（Headless） :ref:`kvm` 虚拟化环境运行 macOS(非图形界面):

- **底层命令行工具链构建**
- Darwin/XNU 内核级安全研究
- **非 GUI 后端的跨平台 CI/CD 验证**

最核心的三大真实用途
======================

- 多平台开源项目的 darwin-arm64 自动化构建与单元测试（CI/CD Runner）

  - 许多开源项目（如 CLI 工具、网络代理、数据库组件、语言编译器等）在发布 Release 时，需要提供原生的 Apple Silicon（darwin-arm64）二进制产物，并在真实的 macOS 内核（Darwin）系统调用环境下跑通单元测试（例如验证 macOS 特有的 kqueue 事件机制、Keychain API 调用、APFS 文件系统特性或 POSIX 权限行为）。

  - 比租用昂贵的云端 Mac 实例（如 AWS EC2 Mac 或 GitHub macOS Runner，按分钟计费且价格高昂），自建一台 ARMv9 开发板跑无头 macOS 虚拟机作为自托管 Runner（如 Forgejo / GitHub Actions），可以 7×24 小时零边际成本运行测试流水线。

- XNU 内核、安全漏洞研究与逆向工程

  - 安全研究人员经常需要在不同版本的 macOS/iOS 内核上进行内核态调试（结合 KDK）、Fuzzing（模糊测试）或漏洞复现。

  - KVM 虚拟化天然支持快照（Snapshot）回滚与 GDB 远程内核调试，一旦系统崩溃或触发 Kernel Panic，秒级恢复快照即可继续测试，无需担心把物理 Mac 刷变砖。

- 验证老旧 Intel Mac 淘汰后的苹果生态命令行工具链兼容性

  - 随着 macOS 27 彻底放弃 Intel 架构，只有老款 Intel Mac 的开发者无法在本地运行最新的 darwin-arm64 专有工具（如新版 Swift 6+ 工具链、Apple Command Line Tools 中的新版 clang/lld 链接器等）。通过 SSH 连入该虚拟机，即可低成本获得最新的 ARM64 Darwin 编译环境。

- 可以胜任的开发场景（纯命令行 / 无界面 / 底层库）

  - 跨平台 CLI 工具与后台服务：使用 Go、Rust、C/C++、Python、Swift（纯命令行 Package）编写的终端工具、守护进程（Daemon）或系统底层库，完全可以通过 SSH 配合 Neovim/VS Code Remote 进行日常开发与原生编译。

  - 无需签名发布的自用二进制：编译出来的 arm64 Mach-O 可执行文件只要做基础的本地临时签名（codesign -s -，即 Ad-hoc 签名），就能直接在本地或其他 Apple Silicon Mac 上运行。

.. note::

   我的目标是将 :ref:`pi_5` 构建成一个 :ref:`Forgejo` 的 Apple Silicon 版 :ref:`macos` runner 环境，能够持续 CI/CD 构建在macOS平台运行的开源命令行软件。例如，编译构建 :ref:`golang` / :ref:`rust` 程序。

.. csv-table:: 树莓派 5(8GB)运行无头 macOS 的硬件适配评估
   :file: pi_macos_plan/hardware.csv
   :widths: 10,30,60
   :header-rows: 1

实际能跑通的 CI/CD 与编译场景
===============================

在树莓派 5（8GB）上成功跑通无头 macOS（4K 页定制版）后:

- 能稳定胜任的任务:

  - 运行精简版 Apple Command Line Tools（无 Xcode 图形包，体积仅约 2～3GB），执行 clang、swiftc、make 编译纯命令行工具。
  - 部署 Go、Rust、Python、Node.js（如通过 mise 管理），作为 Forgejo Runner 或 GitHub Actions 自托管节点，自动化构建并测试 darwin-arm64 命令行二进制文件。
  - 通过 SSH 远程登录执行自动化测试脚本。

- 需要注意的潜在限制:

  - 4K 页兼容性边际问题：由于强行将 macOS 的 16KB 内存页降为 4KB 运行，极少数依赖硬编码 16KB 内存对齐假设的闭源第三方二进制工具可能会出现段错误（Segfault），但开源编译器（Go/Rust/Clang）和标准 CLI 工具通常工作正常。
  - 并发编译内存控制：分配 ``4GB～5GB`` 内存给虚拟机时，编译 Rust 或 C++ 大型项目需将并发任务数限制在 ``-j 2`` （类似旧款 MBP 上的 jobs = 2 策略），避免触发 OOM（内存溢出）。

落地部署路线
==============

- 宿主机精简配置

  - 树莓派 5 安装 64 位精简版无桌面 Linux（如 :ref:`alpine_linux` aarch64 或 :ref:`raspberry_pi_os` Lite），将宿主机自身内存占用压到 200MB 以内，把最大内存留给 KVM。
  - 通过 PCIe 转接板挂载一块空闲的 NVMe SSD 存放虚拟机镜像。

- 构建 4K 页定制版 macOS 镜像:

  - 参考 ``UniXNU`` 的构建配置，开启 ``CONFIG_XNU_ARM64_16K_PAGES=n`` 生成适配 4K 页表架构的 XNU 内核与系统根目录镜像。

- QEMU + KVM 无头启动

  - 在树莓派 5 上通过 ``qemu-system-aarch64 -enable-kvm -cpu host -smp 4 -m 5G -nographic`` 启动虚拟机，全部通过串口控制台和 ``virtio-net`` 转发的 SSH 端口 交互，彻底关闭图形渲染开销。

参考
======

- gemini
