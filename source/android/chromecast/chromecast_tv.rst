.. _chromecast_tv:

=============================
Chromecast with Google TV
=============================

Google针对流媒体推出的 ``Chromecast`` 设备提供了两款:

- Chromecast with Goolge TV $44.99
- Chromecast $29.99

Chromecast with Google TV:

- Amlogic S905D3G 处理器
- 2GB内存 + 8GB存储
- WiFi规格: 802.11 a/b/g/n/ac
- 内置多平台流媒体播放软件，支持主流的流媒体平台，如Netflex, HBO 等
- 支持软件升级
- 支持4K HDR(需要电视机内置支持高贷款数字内容保护HDCP 2.2才能支持4K内容)

.. note::

   我在淘宝上购买了 ``Chromecast with Google TV`` ，2022年5月底售价是385元

Chromecast with Google TV
==============================

.. figure:: ../../_static/android/chromecast/chromecast_tv.png
   :scale: 50

使用简便，仅仅插上HDMI显示接口以及电源，连上WiFi就可以使用(当然需要翻墙)

.. figure:: ../../_static/android/chromecast/chromecast_tv_using.png
   :scale: 50

使用Chromecast
==============

- :ref:`chromecast_init`
- :ref:`chromecast_work`

2026年12月补充
=================

`LineageOS for Chromecast with Google TV (4K) <https://wiki.lineageos.org/devices/sabrina/>`_ 显示社区已经将Android 17移植到了Chromecast设备。但是，很不幸，这款 **Chromecast with Google TV (4K)没有官方提供的Bootloader解锁** ，所以参考 `GitHub: oddsolutions/sabrina-unlock <https://github.com/oddsolutions/sabrina-unlock>`_ 就可以看到，只有非常早期的软件版本(2021年2月之前)存在可被利用的漏洞，才能实现解锁。

也就是说，我2022年5月购买的Chromecast设备已经无法解锁Bootloader，也就无法刷入社区的最新Android版本了。

目前唯一可玩的是，原厂 Google TV (可采用官方系统升级)直接侧载应用:

- 采用 **开源多协议接收端** ``PhairPlay`` 来实现 ``AirPlay（macOS / iPhone）+ Android + Linux 投屏``

  - 原生支持 AirPlay 2（macOS / iPhone 直接镜像和投屏）、Miracast、UPnP/DLNA，以及 Google Cast 生态。
  - 可以实现4K 高帧率桌面镜像，受限于软解/硬解配合，可能会有轻微延迟，1080p 60fps 体验会更流畅
  - Linux端 VLC（播放 -> 渲染器）走 DLNA/UPnP 投送到 PhairPlay

- 继续采用 :ref:`chromecast_work` 方案

  - 以 :ref:`termux` 为核心的 SSH 工作流，使用 :ref:`ssh` , :ref:`mosh` 和 :ref:`tmux` 连接到远程服务器开发和维护工作

- Android环境没有 ``ShadowRocket`` (仅支持苹果生态)，但是可以使用 :ref:`sing-box` for Android，是开源社区的官方客户端，推荐使用

参考
=======

- `Google Strore Chromecast specs <https://store.google.com/us/product/chromecast_specs?hl=en-US>`_
- `How to Use Chromecast Without WiFi in 2022: Keep Casting When Your Connection Drops <https://www.cloudwards.net/how-to-use-chromecast-without-wifi/>`_ 需要单独开坑
