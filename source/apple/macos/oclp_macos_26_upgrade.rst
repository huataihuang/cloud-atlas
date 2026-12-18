.. _oclp_macos_26_upgrade:

==============================================
OCLP(OpenCore Legacy Patcher)环境macOS 26升级
==============================================

我在2026年12月中旬刚完成 :ref:`oclp_macos_26` ，折腾了好几天才把系统调试到顺手的 :ref:`mise_macos_dev` 。突然发现，12月14日，苹果仅仅在上一版本(26.7.3)发布一个月后，紧跟着又发布了一个安全修复版本26.7.4( `Apple Fixes Over 200 Security Vulnerabilities on Older Macs <https://www.macrumors.com/2026/12/16/apple-fixes-security-vulnerabilities-on-older-macs/>`_ )。

这给我带来的疑虑，对于我这种OCLP补丁注入方式在古老的 :ref:`mbp15_late_2013` 强行安装macOS 26的系统，显然直接安装升级很有可能导致整个系统无法使用。

需要考虑因素
==============

- 安全性收益: 根据 MacRumors 报道，macOS Tahoe 26.7.4 修复了多达 205 个安全漏洞（包括可让应用获取 root 权限的 AirPlay 漏洞，以及可能泄露用户位置的 Wi-Fi 漏洞），同时带来了 Safari 27.3 更新。对于已经停止支持 macOS 27 Golden Gate 的 Intel 机型来说，这类安全更新非常重要。

- 由于 2013 款 MacBook Pro 依赖非 Metal / 老款 Metal 显卡驱动补丁（NVIDIA GT 750M / Intel Iris Pro 5200），小版本更新有时会伴随 Kernel Debug Kit (KDK) 变化

  - 检查 `dortania/KdkSupportPkg <https://github.com/dortania/KdkSupportPkg>`_ 确认是否有针对 macOS 26.7.4 的KDK提供下载
  - macOS Tahoe 26.7.4 的正式内部版号（Build Number）是 ``25G429`` ( `Wikipedia: macOS Tahoe <https://en.wikipedia.org/wiki/MacOS_Tahoe>`_ **关于 25G429 的 KDK 说明** :

    - 版号区分：macOS 26 系列的内部版号均以 25 开头（如 26.7.3 为 ``25G342`` ，26.7.4 为 ``25G429`` ）；而以 26 开头的版号（如 ``26C62`` 、 ``26D5036g`` ）属于 macOS 27 系列。
    - **KDK 匹配逻辑** : Apple 并非为每一个纯安全小版本都单独发布全新的 KDK。在执行 Root Patch 时，OCLP 会自动匹配系统中已安装的相同内核大版本 KDK(即 ``25G`` 系列的KDK，例如之前 :ref:`oclp_macos_26` 26.7.3用到的KDK)进行驱动降级与合并。只要 ``/Library/Developer/KDKs/`` 中已经保留了 macOS 26.7.x 的 KDK，离线状态下通常也能直接完成打补丁，无需下载 27.4 的 KDK。

- `OpenCore-Legacy-Patcher Releases <https://github.com/dortania/OpenCore-Legacy-Patcher/releases>`_ 当前最新版本 ``3.0.0-rc.5`` 是2026年10月29日发布。虽然还不是正式版，但是Changelog说明是 "macOS Tahoe support" ，看起来问题不大(目前issues中没有看到关于最新26.7.4的问题)。

准备工作
==========

- 备份关键数据: 确保重要文件已做好 Time Machine 或外部存储备份。
- 保留启动盘与安装包: 之前 :ref:`oclp_macos_26` OCLP 引导 U 盘(以防万一需要从 U 盘的 EFI Boot 应急引导)
- 检查 OCLP 版本: 在 **OpenCore-Patcher** 应用中确认最新版本( ``3.0.0-rc.5`` 或更新正式版)
- (如果需要)预先从 `dortania/KdkSupportPkg <https://github.com/dortania/KdkSupportPkg>`_ 下载好 **KDK** ，这是因为直接通过OCLP在根补丁安装过程中下载KDK极容易失败(受防火墙干扰)

检查环境
---------

根据gemini建议在升级系统前，可以在终端（Terminal）运行以下命令核对当前的系统版本、OCLP 状态及本地已安装的 KDK:

.. literalinclude:: oclp_macos_26_upgrade/pre_check
   :caption: 检查核对当前的系统版本、OCLP 状态及本地已安装的 KDK

我的环境检查输出:

.. literalinclude:: oclp_macos_26_upgrade/pre_check_output
   :caption: 检查核对当前的系统版本、OCLP 状态及本地已安装的 KDK（我的环境输出）
   :emphasize-lines: 6,11

根据上述输出，gemini说明:

- 系统与引导：当前运行的是标准的 26.7.3 (25G342)，OpenCore 引导为较新的 REL-106-2025-11-03（即 OCLP 3.0.0 系列内置版本），支持直接通过系统设置进行 OTA 更新。
- KDK 就绪情况：你的 /Library/Developer/KDKs/ 目录下已经完整安装有 KDK_26.7.3_25G342.kdk。它与 26.7.4 同属 25G 内核大分支，OCLP 在重打补丁时可以直接回退匹配这个本地 KDK，极大降低了断网或下载超时的风险。

实际发现一开始下载升级macOS 26.7.4，OCLP就弹出下载 KDK Build 25G429

.. figure:: ../../_static/apple/macos/oclp_download_kdk.png

- **OCLP 原生支持同分支回退** : OpenCore Legacy Patcher 在设计上考虑到运行 Root Patch 时，如果 **联网** 找不到精确匹配 25G429 的 KDK，它会自动向前匹配同属 25G 分支的本地最高版本 KDK(即已经装好的 ``KDK_26.7.3_25G342.kdk`` )。

我实践发现，实际上 `dortania/KdkSupportPkg <https://github.com/dortania/KdkSupportPkg>`_ 已经发布了 ``Kernel Debug Kit 26.7.4 build 25G429`` ，只不过release实在太多，我最后是通过搜索关键字 ``25G429`` 才找到的，手工完成下载...

也就是说，当 OCLP就弹出下载 KDK Build 25G429 可以手工停止下载(因为通过OCLP下载实在太慢了)，直接从官方仓库下载安装(在系统更新 26.7.4 之前就可以进行)。这样等系统更新到 ``26.7.4`` 重启后，OCLP 会直接识别本地的 25G429 KDK 秒装补丁。

.. note::

   上述输出中，类似UUID的 ``4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102`` 是 OpenCore 引导程序专属的 NVRAM 命名空间 GUID(全局唯一标识符):

   在支持 UEFI 固件的电脑（包括 Intel Mac）中，主板上有一块非易失性内存叫 NVRAM，用来在断电后依然保存启动参数(比如默认启动盘、音量、系统完整性保护 SIP 状态等)。

   为了防止不同厂商或程序写入的变量名互相冲突，UEFI 规范要求每个变量都必须归属于一个特定的 ``GUID`` 命名空间，格式为 ``GUID:变量名`` :

   - ``4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102`` ：这是 Acidanthera 团队（OpenCore 的开发者）为 OpenCore 自定义并硬编码的专属 GUID 命名空间。所有由 OpenCore 注入给操作系统的状态变量都存放在这个名下。
   - ``:opencore-version`` : 是该命名空间下的具体变量名，用来记录当前引导系统启动的 OpenCore 版本号与编译日期( ``REL-106-2025-11-03`` )。
   - ``4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102`` 最早定义在 OpenCore 的官方源码头文件，属于公开的固定常量，全球所有使用 OpenCore 的黑苹果或 OCLP 白苹果机器都共用这一串完全相同的 GUID。
   - 通过 ``nvram -xp`` 或 ``nvram -p`` 可以列出主板 NVRAM 里所有活跃的命名空间与变量键值对，在其中搜索 opencore 就能看到上述 GUID。
 
系统更新
============

- 打开 ``系统设置 -> 通用 -> 软件更新`` ，下载并安装 macOS Tahoe ``26.7.4``
- 安装过程中电脑会自动重启多次。因为 OpenCore 已经接管了引导，通常会自动选中 macOS Installer 并完成安装，期间耐心等待即可，不要强制断电。

重新安装根补丁
================

- (如果需要)先手工安装 **KDK** 这样可以避免 ``Root Patch`` 时长时间的下载以及中断的折腾
- 更新完成进入桌面后，如果 OCLP 没有自动弹窗提示，则手动打开 ``OpenCore-Patcher`` 。

  - 点击 ``Post-Install Root Patch -> Start Root Patching`` 。
  - 补丁安装完成后，按提示 **重启电脑（Reboot）** ，硬件加速与各项功能即恢复正常。

参考
=====

- gemini
