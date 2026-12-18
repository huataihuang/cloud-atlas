.. _mbp15_late_2013_minidp:

============================================
MacBook Pro 15" Late 2013 Mini DisplayPort
============================================

:ref:`oclp_macos_26` 我发现外接显示器有如下现象:

- 使用 ``HDMI`` 接口连接 :ref:`aoc_u28p2g6b` 有显示输出，但是只有30Hz刷新率

.. figure:: ../../_static/apple/macos/mbp15_2013_hdmi_30hz.png

   HDMI接口输出显示只有30Hz刷新率

- 使用 :ref:`thunderbolt` 接口，则靠近电源接口的mDP能检测到显示器但是无显示，而靠近USB接口的mDP则根本检测不到显示器

.. figure:: ../../_static/apple/macos/mbp15_2013_thunderbolt_no_output.png

   :ref:`thunderbolt` 接口检测到显示器但实际无输出

分析排查
==========

HDMI限制30Hz
--------------

- :ref:`aoc_u28p2g6b` 是完全支持60Hz
- :ref:`mbp15_late_2013` 机身 **HDMI 接口（HDMI 1.4）** : 2013 年末款 15 寸 MacBook Pro 机身右侧自带的 HDMI 接口仅支持 HDMI 1.4 协议。受限于 10.2 Gbps 带宽，它在 1080p 下最高支持 60Hz，但在 4K（3840×2160）下硬件上限就是 30Hz
- 即使选择"2K 分辨率" 但是系统后台是 **以 5K 渲染画面后，依然以显示器原生物理分辨率（3840×2160）输出信号给显示器** 。因为物理信号还是 4K，HDMI 1.4 接口依然被锁死在 30Hz。

Mini DisplayPort无输出
-----------------------

:ref:`mbp15_late_2013` 机身左侧有两个 :ref:`thunderbolt` **2** 接口，它们在物理和协议上完全兼容 Mini DisplayPort (DP 1.2):

- AOC U28P2G6B 背面配有标准 DisplayPort (DP) 接口。用一根双向或 mDP 公对 DP 公线材直连后，即可直接开启 60Hz，且完美支持 2K 大小的 HiDPI 缩放
- 2013 款 MacBook Pro 依赖内部雷电控制器复用输出 DP 1.2 信号，信号衰减更明显，普通 mDP 线容易出现“低速通道（识别型号与分辨率）正常，但高速主通道（视频画面传输）链路训练（Link Training）失败”从而黑屏。

验证测试
==========

重启 MacBook Pro，在进入 macOS 之前（或者启动时按住 Option 键进入 macOS Recovery 恢复模式，在恢复模式下 OCLP 的 Root Patch 显卡补丁完全不加载，运行的是苹果原生基础显卡驱动），如果外接显示器依然黑屏无输出，就 100% 排除了 OCLP 软件限制，实锤是线材或显示器接口兼容问题。

:ref:`mbp15_late_2013` 是双显卡版 MacBook Pro，硬件设计是：只要插上任何外接显示器（无论是 HDMI 还是 Thunderbolt/DP），硬件上就会强制切换到 NVIDIA GT 750M 独显输出（集显 Iris Pro 5200 物理上不连接外接端口）。

可能性: 线材引脚兼容（DP_PWR 20 脚供电回路）
--------------------------------------------

部分第三方 mDP 转 DP 线材违规连通了第 20 脚（3.3V 电源脚）。台式机显卡（MI50）对此有完善的过流保护且不受影响，但 MacBook Pro 的 Thunderbolt 2 接口遇到第 20 脚倒灌电压时，会触发保护机制切断高速视频信号输出（甚至直接导致另一个靠近 USB 的雷电口保护性罢工）。

.. note::

   我验证了: 按住option 键启动，看到只有笔记本自带显示屏有输出显示EFI Boot 和 macOS 两个选项，但是插在thunderbolt 口上的外接显示器没有输出。

绿联 mDP 转 DP 线的具体参数
==============================

在电商平台上，绿联（UGREEN）的 Mini DP 转 DP 线通常按协议、线身材质和接口形态分为以下 3 类:

.. csv-table:: 绿联Mini DP 转 DP 线
   :file: mbp15_late_2013_minidp/mdp.csv
   :widths: 20,20,20,40
   :header-rows: 1

合金外壳一体成型，在插入 2013 款 MBP 紧凑的左侧雷电 2 接口时，不会因为塑料外壳偏厚而顶住旁边的接口或电源线，抗电磁干扰能力也更强。

参考
======

- gemini
