.. _ipad_mini5:

=====================
iPad mini 5
=====================

2025年底剁手了iPad mini 5，原因:

- 想在旅途中能够结合 :ref:`ms_universal_foldable_kb` 实现 :ref:`mobile_work`
- 能够继续使用 :ref:` ipad_pro1` 配套的第一代pencil，实现我的一点点绘画的梦想

iPad mini 5是苹果2019年3月18日推出的古老版本，设计元素还是采用了早期指纹非全面屏样式，确实不如现代全面屏那么靓丽。不过，淘宝二手价格也比较低廉，最入门的无线局域网版本64GB容量只要800RMB。我咬咬牙上了蜂窝256GB版本，考虑到外出能够随时移动联网，使用地图导航。

.. note::

   有点小遗憾，其实 iPad mini 6更为适用: 已经达到了现代化的全面屏设计，处理器规格是2021年的A15仿生，比iPad mini 5整整高了3代，配套pencil二代。唯一的缺点就是价格翻倍了!

硬件规格
===========

- Apple A12 Bionic处理器
- 3 GB LPDDR4X RAM
- 7.9 inches (200 mm) 2048×1536 px (326 ppi) IPS LCD 500-nits Max Brightness (直到2024年iPad mini 7屏幕都是采用LCD)
- 800w像素摄像头(沿用了从2014年iPad Air 2开始的摄像头，所以无法拍摄4k视频)
- 硬件规格依然支持2025年发布的iPadOS 26(不过这是支持的最后一代iPadOS了，明年新版应该不再支持)
- 重量: WiFi版本 300.5g; WiFi+Cellular 308.2g
- 体积: 203.2 x 134.8 x 6.1 mm

如何查看电池健康度
===================

iPad mini 5 的 ``设置 > 电池`` 里没有提供原生的 "电池健康" 菜单(该功能仅限较新的iPad mini A17 Pro 及后续机型)，需要通过 **查看系统分析日志或连接 Mac 电脑软件** 来读取电池健康度与实际电池容量。

不连电脑，直接查系统分析日志(推荐)
------------------------------------

不需要安装任何第三方软件，直接通过系统生成的诊断日志就能看到 **精确的循环次数和剩余容量百分比** :

- **开启分析共享** : 打开 ``设置 > 隐私与安全性 > 分析与改进`` ，确认开启 ``共享 iPad 分析`` 。(如果之前是关闭的，开启后需要正常使用并等待约 24 小时才会生成新的日志文件)。
- **找到最新日志** : 点击进入 ``分析数据`` ，在列表中找到名字以 ``Analytics-2026-...`` 开头、且日期为最新一天的文件并点开。
- **搜索关键字段** :

  - ``last_value_MaximumCapacityPercent`` : 后面的数字就是当前电池健康度百分比(例如 ``86`` 代表 ``86%`` ）。
  - ``last_value_CycleCount`` : 后面的数字就是 **充电循环次数** 。
  - ``last_value_NominalChargeCapacity`` : 当前的实际满电容量( ``mAh`` )，用它除以 5124 也能算出精确的健康比例。

.. note::

   macOS上可以下载第三方 `coconutBattery 4 <https://www.coconut-flavour.com/coconutbattery/>`_ 直观地查看电池容量和健康度、电池循环次数。不过，需要安装第三方软件，我实际没有尝试过。

参考
======

- `Wikepedia: iPad Mini (5th generation) <https://en.wikipedia.org/wiki/IPad_Mini_(5th_generation)>`_
- `Apple Documentation: iPad mini (5th generation) - Technical Specifications <https://support.apple.com/en-us/111904>`_
- `GSMARENA: Apple iPad mini (2019) <https://www.gsmarena.com/apple_ipad_mini_(2019)-9637.php>`_
