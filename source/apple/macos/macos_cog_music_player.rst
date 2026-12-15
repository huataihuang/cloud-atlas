.. _macos_cog_music_player:

=============================
macOS平台Cog音乐播放器
=============================

由于在古老的 :ref:`mbp15_late_2013` 上 :ref:`oclp_macos_26` 需要非常仔细分配硬件资源，所以我根据gemini推荐，采用了 `Cog <https://cog.losno.co>`_ 来播放本地音乐:

- 免费开源、持续更新、占用极低(纯原生 Cocoa 界面)，且原生适配 Intel Mac 与 macOS 26
- 支持 FLAC、MP3、M4A 及 CUE 分轨、无间隙播放、ReplayGain 音量增益和独占模式（Exclusive Mode），内置文件树浏览与多标签播放列表

.. _macos_airplay:

macOS环境AirPlay
==================

我最初没有找到 ``Cog`` 界面中的 ``AirPlay`` 控制入口(和iOS平台App不同)，原来 **AirPlay** 是通过macOS 系统的声音输出将 :ref:`homepod_mini` 作为默认音频设备即可:

- **确认网络环境** : 确保 :ref:`mbp15_late_2013` 和 :ref:`homepod_mini` 连接在同一个 Wi-Fi 网络下，且 HomePod 已在苹果 "家庭" App 中完成初始化设置。

- 点击 macOS 顶部菜单栏右上角的 ``控制中心`` => ``音量图标`` 旁边的 ``AirPlay`` 图标

.. figure:: ../../_static/apple/macos/sound_airplay.png

- 输出设备列表中直接点击 HomePod mini 名称(这里是命名的 "卧室")

.. figure:: ../../_static/apple/macos/airplay_switch.png

