.. _oclp_macos_26:

==============================================
使用OCLP(OpenCore Legacy Patcher)安装macOS 26
==============================================

.. note::

   必须使用 ``OCLP`` 3.0 以上版本才能安装macOS 26(官方relese明确支持macOS 26)，我之前尝试使用旧版本 ``OCLP`` 2.5.1发现Patcher中没有列出mcaOS 26，我强制通过 :ref:`mist` 下载了macOS Installer 26.7.3来绕过OCLP限制，虽然能够创建安装U盘，但是实际安装过程启动后卡死。

   所以必须先升级到 ``OpenCore-Patcher`` 3.0.0以上(我使用最新发布的 ``3.0.0-rc5`` ，然后通过新版 ``Create macOS Installer`` 才能找到支持的 ``macOS 26 Tahoe`` 版本创建安装U盘。

准备工作
=========

- 全新安装或升级到新版OCLP( 3.0.0 版本及以上): 我的实践是运行下载好的 ``3.0.0-rc.5`` 的 OpenCore-Patcher.pkg，它会自动替换掉 ``/Applications`` 下的 ``2.5.1`` 旧版应用。

制作安装U盘
==============

- 启动 OCLP(OpenCore Legacy Patcher) 应用

- 点击 ``Create macOS Installer`` 按钮，然后选择 ``Use existing macOS Installer`` ，此时就会找到已经下载好的 ``macOS Tahoe: 26.7.3`` :

.. figure:: ../../_static/apple/macos/oclp_macos_26.png

   找到了已经下载好的 macOS 26 Installer

- 插上一个 32GB+ (如果准备安装旧版本macOS可能不需要这么大容量，但是Sonoma和Sequoia的最新版本已经证实需要超过16GB空间)的 U 盘，OCLP 会将镜像写入 U 盘

点击上面 "Select macOS Installer" 对话框中的 "Install macOS Sequoia" 按钮，此时会有安全提示是否允许 ``OpenCore-Patcher`` 访问移动卷，请点击允许 ``OK`` :

.. figure:: ../../_static/apple/macos/allow_access_udisk.png

此时再在弹出的 "Select local disk" 对话框中选择移动U盘( **U盘中所有数据会被抹除** )

.. figure:: ../../_static/apple/macos/select_udisk.png

这里会提示警告数据抹除，点击 ``Yes`` 确认

.. figure:: ../../_static/apple/macos/confirm_udisk.png

这个创建U盘数据的过程时间很长，需要30+分钟，而且我发现最终时长其实取决于最后从网络同步下载文件的时长，我的实践的网络状况(通过梯子)限制，实际耗时大约2小时，所以要非常耐心。

完成后会提示成功，并询问是否在这个U盘上创建OpenCore，如果你就是在本机安装这个新版本macOS，可以选择 "Yes" ，如果你是在其他Mac电脑上安装，就选 "No" ，回到主菜单(就可以在另外的目标主机上执行下一步"构建引导器")。

**由于我就是在本机安装，所以这里选择YES** ( :ref:`mbp15_late_2013` 本机)

.. figure:: ../../_static/apple/macos/install_opencore.png

- 目标选择： **选择 U 盘** （ ``不是硬盘`` ）

.. figure:: ../../_static/apple/macos/select_install_opencore_disk.png

- 会在 U 盘里创建一个 EFI 分区，里面放着伪装 :ref:`mbp15_late_2013` 硬件的配置

.. figure:: ../../_static/apple/macos/efi.png

- 完成以后会提示 "Reboot to apply?" ，如果立即安装就点 "Reboot" ，否则点 "Ignore" 则结束OpenCore安装操作(可以暂时不操作，等下次用这个U盘启动进行安装)

.. figure:: ../../_static/apple/macos/finish.png

为加快系统重启后安装OCLP应用，建议将前面下载的 ``OpenCore-Patcher.pkg`` （3.0.0-rc.5 版本） 和 ``KOK`` 直接复制到 U 盘安装程序以外的空白空间。这样初次安装完macOS 26系统后，就可以立即安装OLCP工具

.. figure:: ../../_static/apple/macos/macos_26_installer_oclp_kok.png

   将 ``OpenCore-Patcher.pkg`` 和 ``KOK`` 软件包都复制到U盘

另外，首次安装后会需要联网(匹配本地资源)打补丁，但是实际访问的服务被防火墙长城阻塞，所以建议准备一个 :ref:`shadowrocket_ss` 通过 :ref:`shadowsocks` 建立好梯子，避免安装失败。

``KOK`` 下载
--------------

.. note::

   这是一个预先准备工作(为安装以后OCLP打补丁准备)，因为安装完成后 ``OpenCore Legacy Patcher`` 的 ``Post-Install Root Patch`` 需要编译驱动，这个步骤依赖于 对应操作系统版本的 ``Kernel_Debug_Kit`` (KOK)。

   如果不提前下载好KOK，直接使用 ``Post-Install Root Patch`` 就会在线下载KOK，但是在墙内网络连接极不稳定，且不支持断点续传，所以会反复失败。

   直接通过GitHub预先下载好KOK，就可以在 ``Post-Install Root Patch`` 之前完成KOK安装，可以省却很多麻烦。

Dortania 团队将苹果官方的 KDK 同步到了 GitHub 仓库 `dortania/KdkSupportPkg <https://github.com/dortania/KdkSupportPkg>`_ ，通过浏览器或者下载工具从GitHub仓库下载(支持断点续传和多线程下载)手动获取对应版本的 KDK，然后直接双击安装到系统指定目录，这样 OCLP 就会跳过下载步骤直接本地读取。

由于我安装的是 macOS 26.7.3 (25G342)，所以下载的是 ``Kernel_Debug_Kit_26.7.3_build_25G342.dmg``

.. note::

   Dortania同步苹果官方KDK可能有一个时间差，我在升级macOS 26.7.5(25G450)时发现比苹果发布macOS 26.7.5大约慢了一天，所以可能需要等待一下才能正确升级。

启动与安装
============

- 将 U 盘插回 :ref:`mbp15_late_2013`
- 开机按住 Option (⌥) 键
- 首先选择图标为 OpenCore 的 "EFI Boot"
- 然后屏幕会闪一下，再次出现启动菜单，此时选择 "Install macOS Tahoe"

.. warning::

   一定要使用 OCLP 3.0 及以上版本(官方明确支持macOS 26 Tahoe)，更早的 ``2.5.1`` 无法正常启动安装

由于首次安装系统没有对应于 :ref:`mbp15_late_2013` 的硬件驱动，所以安装过程系统显示非常缓慢，需要耐心等待和小心键盘鼠标操作。

- 完成安装后，进入系统，首先安装前面准备的 ``Kernel_Debug_Kit_26.7.3_build_25G342.dmg`` 该步骤会将 匹配 ``25G342`` 的KOK安装到 ``/Library/Developer/KDKs/`` 目录
 
- 然后再运行 ``OpenCore Legacy Patcher`` : 点击 ``Post-Install Root Patch`` => ``Start Root Patching``

  - 此时 ``OpenCore Legacy Patcher`` 会自动检测到匹配 25G342 的本地 KDK，直接跳过网络下载，开始挂载、修补内核快照并提示你重启

启动异常处理
--------------

.. note::

   事后复盘，我发现是安装后忘记执行 ``Build and Install OpenCore`` ，之前执行的 ``Build and Install OpenCore`` 是安装到U盘，所以内置的磁盘是没有 ``OpenCore`` 的，完全靠U盘启动没有问题，一旦拔掉U盘就找不到OpenCore没法启动了。

   所以这里重新补一次 ``Build and Install OpenCore`` 并且指定内置硬盘完成。

我在这里遇到了"禁止符号" (圆圈加斜杠) 黑屏显示 ``support.apple.com/mac/startup`` ，是因为 macOS 在重启后绕过了 OpenCore 引导，直接尝试以原生固件启动不受支持的系统，或者打完 Root Patch 后重启时没有重新选中 OpenCore 引导项。

重新用 U 盘的引导进入系统(启动方法和前文相同): 开机并立刻按住 ``Option (⌥)`` 键，选择 U 盘的 EFI Boot 进入 OpenCore 菜单，然后选择内置硬盘上的 ``macOS 26 系统盘`` （注意别选成 Install macOS）启动。

进入桌面后，因为刚才已经打好了 ``Root Patch`` ，显卡和网络应该都正常了，接下来只需把引导固化到硬盘:

- 再次运行 ``OpenCore Legacy Patcher`` ，点击主界面的 ``Build and Install OpenCore`` 

- 弹窗提示选择目标磁盘时，选择 **内置 SSD** ，接着选择该硬盘上的 ``EFI 分区`` （通常是 ``disk0s1`` ），输入开机密码完成写入。

- 设置默认引导(防止以后重启再次跳出禁止符号): 用方向键高亮选中 macOS 系统盘，按住 Control (Ctrl) 键不放（下方的箭头会变成一个圆形旋转箭头），再按回车键。这样以后每次开机都会默认走 OpenCore 引导，不会再出现禁止符号。

安装macOS后优化
=================

在 :ref:`mbp15_late_2013` 上运行 macOS Tahoe (macOS 26) 时，卡顿通常源于老旧 Metal 3802 显卡对新版"液态玻璃（Liquid Glass）"透明特效的渲染压力以及后台索引服务占用了过多的四核 Haswell CPU 与内存资源。

削减界面图形特效(最有效)
-------------------------

macOS 26 引入了大量半透明和高斯模糊的视觉元素，老款核显/Kepler 独显通过补丁模拟这些特性时开销很大。

- **降低透明度与动态效果** ：打开 ``系统设置 -> 辅助功能 -> 显示`` ，开启 ``降低透明度`` 和 ``减弱动态效果`` 。这会直接关掉程序坞、菜单栏和窗口的实时模糊渲染，大幅提升窗口拖动和动画帧率。
- **固定使用独显(仅限双显卡高配版 MacBookPro11,3)** : 机型带有 NVIDIA GT 750M 独显，可以在 ``系统设置 -> 电池 -> 选项`` 中关闭 ``自动切换图形卡（在插电使用时）`` ，避免核显与独显频繁切换导致的掉帧。

关闭高负载后台服务
-------------------

- **限制 Spotlight 聚光灯索引** : 打开 ``系统设置 -> 聚焦（Spotlight）`` ，取消勾选不需要搜索的类别（如邮件、信息、提示、字体等）；并在 搜索隐私 中将外置硬盘或大型代码/虚拟机目录加入排除列表。 
- **关闭 Siri 与 Apple Intelligence 后台进程** : 在 系统设置 -> Siri 中彻底关闭 Siri，减少常驻内存占用。
- **禁用动态壁纸与屏保** : 在 ``系统设置 -> 墙纸`` 和 ``锁定屏幕`` 中，选择一张纯色或静态图片作为壁纸，关闭"显示为屏幕保护程序"的动态航拍视频（动态视频屏保在老显卡上极耗资源）。
- **暂停照片库后台人物/物体识别** : 打开自带的"照片"App 时，如果发现风扇狂转，是因为 ``mediaanalysisd`` 进程正在扫描图库；如果不使用 iCloud 照片同步，建议在 iCloud 设置中关闭照片同步以释放后台算力。

OCLP 与系统底层调优
--------------------

- **关闭 OCLP 启动自检与轮询** : 打开 OpenCore Legacy Patcher -> Settings（设置） -> App Settings，确保没有开启多余的调试日志；进入 Build Settings 检查是否需要关闭 Verbose（跑码） 模式（已关闭可忽略）。
- **清理开机启动项** ：打开 ``系统设置 -> 通用 -> 登录项与扩展`` ，关闭所有非必要的开机自启动软件以及后台允许运行的应用。
- **检查散热与电池状态(防降频)** : 2013 款机型由于硅脂干涸或电池老化鼓包，极易触发 macOS 的内核保护性降频（ ``kernel_task`` 占用率飙升至 ``300%`` 以上）。如果发现即使在桌面待机也很卡，建议用工具查看 CPU 温度；若温度长期超过 ``85°C`` ，清理风扇灰尘并更换散热硅脂能带来比软件优化更明显的提速。

外观调整
============

``macOS 26 Tahoe`` 使用了比前代系统更为明显的圆角，主要是为了配合 Liquid Glass（液态玻璃）视觉语言以及与现代 MacBook 屏幕圆角对齐；虽然系统设置里没有提供修改开关，但可以通过终端写入隐藏配置（改回 Sequoia 的 10pt 经典圆角）或关闭悬浮侧边栏来明显改善视觉观感并减少边缘留白浪费。

- 将窗口圆角恢复为旧版 macOS 的大小(推荐设为 10 或 6)

.. literalinclude:: oclp_macos_26/chang_window_corner
   :caption: 窗口圆角

.. note::

   26 是 macOS 26 默认值，10 是 macOS 15 Sequoia 的经典大小，设为 4 则是极微圆角，设为 0 为直角。

- 关闭"悬浮侧边栏"外观(进一步收紧窗口边距):

.. literalinclude:: oclp_macos_26/disable_float
   :caption: 关闭"悬浮侧边栏"外观

- 使设置生效: 输入以下命令重启访达，并注销（Log Out）再重新登录

.. literalinclude:: oclp_macos_26/kill_finder
   :caption: 重启Finder

- 如果日后想还原成 macOS 26 默认的超大圆角，在终端运行以下两条删除命令后注销重登即可:

.. literalinclude:: oclp_macos_26/restore
   :caption: 恢复 macOS 26 默认外观

另外，在 :ref:`mbp15_late_2013` 使用 macOS Mojave 及更高版本会存在 :ref:`mbp15_late_2013_screen_resolution` 受到macOS **移除了针对 LCD 屏幕红绿蓝子像素的独立渲染优化，全部改用灰度抗锯齿（Grayscale Antialiasing）** 影响，字体清晰度有所下降。
