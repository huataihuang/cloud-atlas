.. _unixnu_macos_ios_on_non-apple_arm:

========================================================
使用UniXNU在非苹果ARM64硬件上安装运行iOS和macOS
========================================================

.. note::

   :strike:`目前我没有合适的硬件来实践这个方案，这里仅做记录有待后续找机会实践...`


   从经济和效率角度来说，第三方硬件运行macOS/iOS价值很低(除非研究底层技术):

   苹果的优势在于软硬件一体化，除了在廉价第三方ARM硬件上探索运行 :ref:`macos` 27 / :ref:`ios` 27有价值，以及研究 **XNU 系统** 技术有参考外，苹果的供应链管理以及硬件质量使得第三方硬件相信见拙，无法达到苹果同等价格的硬件水平。

.. warning::

   和gemini讨论后，目前我觉得在芯片荒时期，第三方ARM硬件价格极高，甚至和苹果原厂设备相当，这种第三方ARM硬件运行macOS/iOS不值得追加投入。

   不过，在ARM开发板上运行无头（Headless）KVM 虚拟化环境: 用于底层命令行工具链构建、Darwin/XNU 内核级安全研究以及非 GUI 后端的跨平台 CI/CD 验证，引起我的兴趣，我准备结合我的现有设备，尝试 :ref:`pi_macos` 。

UniXNU( `GitHUb: UniXNU/UniXNU <https://github.com/UniXNU/UniXNU>`_ 是一个旨在通过标准 UEFI 在非苹果 ARM64 硬件（如搭载高通骁龙 8 Gen 2 / SM8550 的小米平板 6S Pro）上原生引导并运行 ARM 版 iOS 27 与 macOS 27 的开源项目。

和我之前实践的 :ref:`oclp_macos_26` ( **OCLP（OpenCore Legacy Patcher）** )不同， UniXNU 是通过 **重编译开源的 XNU 内核与构建跨架构 GPU/驱动转换层，让苹果系统在第三方 ARM SoC 上裸机（Bare-metal）启动** 。

UniXNU 的底层技术原理与核心技术栈
==================================

UniXNU 主要攻克了第三方 ARM64 设备运行 XNU 系统的核心壁垒:

- UEFI 引导与设备树桥接（UEFI Loader & Device Tree）

  - 苹果设备使用专有的 iBoot 引导程序并向内核传递二进制格式的 Apple Device Tree (ADT)，而高通等安卓设备默认使用 Android Bootloader（ABL）。
  - UniXNU 依托开源的 EDK2 移植固件（如 uefi-sheng），在第三方设备上模拟标准 UEFI 环境，并将底层硬件寄存器信息转换为 XNU 内核可识别的设备树与 boot_args 启动参数，直接接管控制权并拉起 XNU 内核。

- XNU 内核源码级定制与混合页表（Hybrid Page Tables）

  - 苹果自研 M 系列芯片与 A 系列芯片的 CPU/GPU 均使用 16 KiB 内存页大小（Page Size），而传统 ARM64 硬件（如高通 Adreno GPU 硬件页表和部分外设）长期以 4 KiB 为主。
  - UniXNU 利用苹果开源的 XNU 内核代码 进行编译与底层打补丁（XNU patches），在支持 ARMv8.1+ 硬件切换 16 KiB CPU 页的同时，创新性地实现了 **混合页表机制（16 KiB CPU + 4 KiB GPU）** （CONFIG_XNU_ARM64_16K_PAGES=y），解决了 iOS/macOS 用户态二进制强制依赖 16KB 对齐、但高通 GPU 硬件 MMU 只认 4KB 页的底层冲突。

- 原生 Metal 到高通 Adreno 指令集的直译驱动（NativeMetal）

  - 苹果系统的图形界面（WindowServer / Quartz / SpringBoard）重度依赖专有 Metal 图形 API。早期项目尝试用 metal2vulkan（类似 MoltenVK 的反向转译），但性能损耗大且兼容性差。
  - UniXNU 放弃了 Vulkan 中转，参考 Linux 开源图形栈（Mesa Freedreno / IR3 编译器）的逆向成果，直接编写了 NativeMetal 驱动：将苹果的着色器中间表示 AIR（Apple Intermediate Representation） 直接编译转换（AIR -> NIR -> IR3 -> PM4）为高通 Adreno 740/750 GPU 的原生硬件指令流，实现了高帧率桌面硬件加速。

- 外设驱动重建（DriverKit / IOKit Kexts）

  - 针对高通骁龙平台的显示控制器（DPU 9.0）、触控、音频（AudioReach）及电源管理，UniXNU 基于苹果开源的 IOKit 框架重写了对应的内核驱动组件（如 UniXNU-sm8550-common），使 iOS/macOS 能够直接驱动第三方屏幕、触控和声音。

- 社区经验移植

  - UniXNU 的构建思路吸收了黑苹果（Hackintosh / OpenCore）社区积累多年的 Kext 注入机制、ACPI/设备树属性伪造（DeviceProperties）以及 dyld 共享缓存修补 经验，并将其迁移到了 ARM64 + UEFI 架构上。

.. csv-table:: OCLP（OpenCore Legacy Patcher） vs. UniXNU
   :file: unixnu_macos_ios_on_non-apple_arm/oclp_unixnu.csv
   :widths: 10,45,45
   :header-rows: 1

类似开源项目与技术路线对比
============================

在 UniXNU 出现之前及同期，社区还有几类探索在非苹果硬件运行 ARM 版 iOS/macOS 的项目:

- macOS-DroidVM（虚拟化路线）

  - 原理：在已 Root 的安卓设备（支持 KVM 虚拟化，如部分高通/联发科芯片）上，利用 QEMU / crosvm 启动虚拟机运行 ARM 版 macOS。
  - 与 UniXNU 的关系：UniXNU 的 README 中明确提到其 macOS 27 配置文件（Profile）借鉴了 macOS-DroidVM 的内核与数据种子（Data seed）构建思路。区别在于 DroidVM 跑在安卓 KVM 虚拟机里（图形加速受限），而 UniXNU 是直接刷写 UEFI 裸机启动。

- Project Sandcastle（早期裸机移植先驱）

  - 原理：由 Corellium 团队在 2020 年发布，利用 checkm8 硬件漏洞在 iPhone 7 上运行 Android；虽然方向相反，但其对苹果硬件设备树（ADT）与底层驱动的逆向文档为后续双向移植奠定了基础。

- Renegade Project（安卓刷 Windows on ARM 生态）

  - 原理：专门为高通骁龙 845 / 855 / 8 Gen 2 等设备移植 EDK2 UEFI 固件（如 edk2-porting 社区）以启动 Windows 11 ARM 或 Linux。
  - 与 UniXNU 的关系：UniXNU 直接复用了该社区在骁龙平台上的 EDK2 UEFI 移植成果（uefi-sheng 等），省去了从零编写安卓设备底层 UEFI 固件的巨大工作量。

- QEMU-iOS / Aleph Security 虚拟化研究

  - 原理：通过修改 QEMU 模拟苹果 A 系列芯片外设（AIC 中断控制器、ANS2 存储等）来启动 iOS 内核，主要用于安全研究，无真实 GPU 硬件加速，运行极其缓慢。

UniXNU 的优势、局限性与当前社区进展
=====================================

核心优势
---------

- 真·裸机性能与原生 Metal 加速：区别于虚拟机方案，UniXNU 直接操控 CPU 与 GPU，且自研的 NativeMetal（AIR -> NIR -> IR3 -> PM4）绕过了 Vulkan 转译开销，使得 iOS 27 与 macOS 27 的动画流畅度和 3D 渲染具备极高的可用性。
- 高度模块化架构：项目将平台代码（如 UniXNU-sm8550-common）、具体机型板级包（如 UniXNU-sheng）和系统配置（profiles）解耦，理论上具备向其他高通骁龙（SM8550/SM8650）甚至其他 ARM64 平台扩展的潜力。

明显不足与硬性门槛
---------------------

- 苹果闭源服务（Apple Services）完全不可用：由于没有苹果原厂安全隔区芯片（SEP）和合法的设备硬件证书，iCloud、App Store 登录、iMessage、FaceTime、Apple Pay 等依赖硬件级加密验签的服务全部无法使用（安装软件只能靠侧载 IPA、编译源码或 mise/包管理器等命令行方式）。

- XNU 开源滞后与闭源组件黑盒：苹果每次发布新系统后，往往要过数月才在 GitHub（apple-oss-distributions/xnu）释放对应版本的 XNU 源码；此外，部分闭源内核扩展（如苹果专有文件系统加密、部分网络协议栈）仍需二进制打补丁，稳定性远不如实体 Mac/iPad。

- 硬件适配极度碎片化：目前主要集中在极少数开发者持有的特定机型上（以小米平板 6S Pro / sheng 搭载骁龙 8 Gen 2 为主力验证机），相机、蜂窝基带、指纹识别、休眠唤醒等外设驱动仍有大量缺失。

当前社区进展（截至 2026 年底）
-------------------------------

- 技术里程碑：项目近期刚刚完成了图形栈的重大架构升级——正式弃用旧的 metal2vulkan 后端，将 Adreno740 + NativeMetal 合并为主线默认方案，并打通了 16 KiB CPU + 4 KiB GPU 混合页表，使小米平板 6S Pro 能够流畅引导并运行 macOS 27 与 iOS 27 桌面环境。

- UniXNU 的核心图形驱动 NativeMetal 目前主攻高通 Adreno 740 / 750（对应骁龙 8 Gen 2 / 8 Gen 3），以及部分已有成熟 EDK2 UEFI 固件的早期骁龙 855 / 865 / 888 设备。避开涨价的新款，直接从二手市场淘上一代已停产的老旗舰平板或手机是成本最低的路径：

  - 小米平板 6S Pro（代号 sheng，骁龙 8 Gen 2 / SM8550）—— 官方主力验证机

    - 现状与成本：它是 UniXNU 仓库（UniXNU-sheng）和 uefi-sheng 固件适配最完善、Bug 最少的“标杆设备”，屏幕比例（3:2）也非常适合显示 macOS 桌面，且能同时体验触屏版 iOS 27 和键鼠版 macOS 27。虽然新款涨价，但二手市场（如闲鱼）的成色一般或微瑕机（如轻微划痕、无原装配件）价格依然控制在 1500～1900 元人民币左右。
    - 适合人群：希望少踩底层移植坑、开箱即用体验完整桌面硬件加速的开发者。

  - 二手骁龙 8 Gen 2 手机（如一加 11 / 小米 13 / 红米 K60 Pro）

    - 状与成本：同样搭载 SM8550（Adreno 740），底层共享 UniXNU-sm8550-common 平台代码，且此前在 Renegade Project 社区已有较丰富的 EDK2 UEFI 移植基础。二手市场上的碎屏机或仅主板/电池老化机（外接扩展坞连接显示器使用）仅需 600～1000 元人民币，是体验 UniXNU 裸机运行的最低门槛方案。
    - 高通骁龙 8 Gen 2（SM8550）：基于 ARMv9（Cortex-X3 / A715 / A510） 核心，CPU 硬件 MMU（内存管理单元）原生支持切换 16 KiB 内存页，因此 UniXNU 才能在裸机上直接跑通原生 16 KiB 苹果用户态程序。
    - 局限：需要自行移植或微调对应机型的 UEFI 固件与设备树（DTS），外设驱动（如触控、快充、音频）不如小米平板 6S Pro 完善。

纯低成本开发板与虚拟化方案（无图形或轻量用途）
================================================

如果你的目的不是日常桌面办公，而是为了 **测试 ARM64 macOS 命令行环境、编译或 CI/CD 验证** :

- 瑞芯微 RK3588 / RK3588S 开发板（如香橙派 Orange Pi 5 系列）

  - 原理与成本：虽然 RK3588 集成的是 ARM Mali GPU（目前无法直接跑通针对高通 Adreno 编写的 NativeMetal 硬解），但它的 CPU 性能强劲且内置标准 UEFI 固件支持。配合 Linux KVM 虚拟化，可以极低成本运行无图形加速或软解的 ARM64 macOS 虚拟机；二手或基础版开发板价格通常在 400～700 元人民币 区间。
  - 瑞芯微 RK3588：基于较早的 ARMv8.2（Cortex-A76 + A55） 核心，其 CPU 硬件 MMU 仅支持 4 KiB 和 64 KiB 页表，完全不支持 16 KiB 硬件页表。
  - 裸机启动的驱动门槛：XNU 内核不识别 Linux 的设备树规范，也不自带第三方 SoC 的外设驱动。在裸机模式下，想要让 macOS 挂载硬盘、识别网卡或键盘，必须为 RK3588 的 DesignWare PCIe 控制器、Synopsys DWC3 USB 控制器、eMMC/NVMe 控制器以及 GIC-600 中断控制器 逐一编写或移植 macOS 的 IOKit 内核驱动（Kext）。目前 UniXNU 仓库仅针对高通 SM8550 平台编写了这套驱动（UniXNU-sm8550-common），RK3588 完全是一片空白。

  - 之所以启用Linux KVM虚拟化: 

    - 如果强行在 RK3588 上裸机启动 XNU，必须启用软件模拟 16KB 对齐或重编译整个系统用户态（UniXNU 虽有实验性的 CONFIG_XNU_ARM64_16K_PAGES=n 4K 页补丁，但会导致大量闭源系统框架和第三方 App 崩溃）；而在 KVM 虚拟化 下，QEMU/Hypervisor 可以通过虚拟化中间层模拟标准虚拟硬件（如 Apple Virtualization / VirtIO 设备），规避大量底层内存映射冲突。
    - KVM 虚拟化的“降维打击”：在 RK3588 上先运行成熟的 Linux 系统（所有硬件外设由 Linux 内核完美驱动），再通过 QEMU + KVM 启动 macOS 虚拟机时，QEMU 可以直接向 macOS 暴露标准的 VirtIO 设备（virtio-blk 磁盘、virtio-net 网卡、virtio-gpu 显卡、usb-xhci 控制器）。而现代 ARM64 版 macOS 内核本身就原生内置了苹果官方的 VirtIO 驱动（用于支持 M 系列 Mac 上的 macOS 虚拟机），几乎无需额外开发硬件驱动就能直接认出硬盘和网络。
    - RK3588 搭载的是 ARM Mali-G610 GPU，指令集和架构与高通 Adreno 毫无共同之处，完全无法复用 NativeMetal。既然无论裸机还是虚拟机，RK3588 目前都无法获得 Metal 硬件加速（只能走纯 CPU 软解渲染），那在裸机上折腾驱动就失去了图形性能意义。
    - 在 KVM 虚拟化下，Linux 内核与 KVM 已经接管了物理 GICv3 中断分发和电源管理，只需向虚拟机虚拟出一个干净标准的 vGIC 接口即可让 XNU 内核稳定运行。

- 已 Root 的旧款高通安卓设备 + macOS-DroidVM

  - 原理：如果本来就有支持解锁 Bootloader 且内核开启了 KVM 虚拟化的高通手机或平板（如部分小米、一加旧机型），无需刷写底层 UEFI，直接在安卓系统内通过 KVM 运行 macOS-DroidVM 即可体验 macOS 27，硬件成本为零。

.. csv-table:: 高通骁龙 8 Gen 2（用 UniXNU 裸机） vs. 瑞芯微 RK3588（用 Linux KVM 虚拟化）
   :file: unixnu_macos_ios_on_non-apple_arm/dragon8_rk3588.vsv
   :widths: 10,45,45
   :header-rows: 1

参考
=====

- gemini
