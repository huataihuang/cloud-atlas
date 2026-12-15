.. _mpv_mbp15_late_2013:

============================================
MacBook Pro 15" Late 2013(macOS 26)运行mpv
============================================

我在 :ref:`mbp15_late_2013` 通过 :ref:`oclp_macos_26` ，由于硬件限制:

- 双显卡配置(NVIDIA GeForce GT 750M 2 GB 与 Intel Iris Pro 1536 MB)均原生支持 H.264(AVC) 硬解，但硬件设计年代早于 H.265 普及，不支持任何形式的 HEVC 硬解

  - NVIDIA GeForce GT 750M(Kepler 架构)：搭载 NVIDIA 第五代 PureVideo HD(VP5)解码引擎，仅支持 ``H.264/AVC`` 、 ``MPEG-2`` 、 ``VC-1 硬解`` ；NVIDIA 直到下一代 Maxwell 架构（GTX 950/960 起）才加入完整 HEVC 硬解。
  - Intel Iris Pro 5200(Haswell 架构)：搭载 Quick Sync Video(Haswell 代)，同样仅原生支持 H.264 硬解；Intel 直到第 6 代 Skylake 处理器才引入 8-bit HEVC 硬解。
  - macOS Tahoe 26.7.3 (OCLP) 下的表现: 在播放 H.264 蓝光原盘时，macOS 的 VideoToolbox 会无缝调用核显或独显硬解(CPU 占用极低)；遇到 H.265/HEVC 视频时，会自动回退到你的 2.3 GHz 四核 Core i7 进行 CPU 软解，播放 1080p HEVC 毫无压力，但高码率 4K HEVC 会有明显发热和风扇噪音。

安装
======

- 安装: 官方下载 `GitHub:MPV <https://github.com/mpv-player/mpv/>`_ `mpv-v0.42.0-macos-15-intel.zip <https://github.com/mpv-player/mpv/releases/download/v0.42.0/mpv-v0.42.0-macos-15-intel.zip>`_ 解压缩后将 ``mpv.app`` 拖入 ``/Applications``

- 在 ``~/.zshrc`` 中加一行别名:

.. literalinclude:: mpv_mbp15_late_2013/zshrc
   :caption: 在 ``~/.zshrc`` 添加 ``mpv`` 别名

配置
=======

- ``~/.config/mpv/mpv.conf``

.. literalinclude:: mpv_mbp15_late_2013/mpv.conf
   :caption: 针对 :ref:`mbp15_late_2013` 优化的 ``mpv.conf``

精简快捷键映射(input.conf)
---------------------------

- ``~/.config/mpv/input.conf`` 

.. literalinclude:: mpv_mbp15_late_2013/input.conf
   :caption: 针对 :ref:`mbp15_late_2013` 优化的 ``input.conf``

- mpv 默认已有一套完善的键盘操作(方向键快进/调音量、Space 暂停、f 全屏、j 切字幕、# 切音轨)，上述配置增加了一些高频实用键位:

.. literalinclude:: mpv_mbp15_late_2013/keys
   :caption: 增加快捷键

验证
--------

- 执行以下命令检查配置:

.. literalinclude:: mpv_mbp15_late_2013/check_config
   :caption: 检查配置

输出类似(一定要确保没有报错信息):

.. literalinclude:: mpv_mbp15_late_2013/check_config_output
   :caption: 检查配置没有错误

配置说明
==========

``mpv.conf`` 核心配置解析(基础、画质与缓存)
---------------------------------------------

- 1. 通用基础与播放进度记忆

  - 断点续播: ``save-position-on-quit=yes`` 会在关闭窗口时自动记录播放位置、音轨及字幕状态，并统一存放在 ``watch-later-directory=~/.local/state/mpv/watch_later`` 目录下，避免污染主目录。
  - 音量与截图: ``volume=100`` 设定默认满音量， ``volume-max=130`` 允许在遇到声音偏小的片源时软件增益至 130%；截图统一以无损 png 格式保存至桌面。

- 2. 蓝光原盘 / MKV 音轨与字幕优先级

  - 多语言自动匹配: ``alang`` 与 ``slang`` 按顺序优先选择中文（含简繁标签 ``chs/cht/sc/tc`` ），其次英文与日文，省去播放多音轨蓝光 MKV 时手动切换的麻烦。
  - 外挂字幕渲染: ``sub-auto=fuzzy`` 支持自动加载文件名模糊匹配的外挂字幕，配合 44 号字号与 2.0 像素描边保证在 Retina 屏上的清晰度。

- 3. 硬件保护与低负载缩放（针对 Haswell 核显/独显）

  - 轻量渲染管线：启用内置 ``profile=fast`` 预设，并将放大算法（scale/cscale）设为开销极低的 ``bilinear`` ，缩小算法（dscale）设为兼顾锐度的 ``mitchell`` ，大幅减轻老款 GPU 的着色器负载与风扇噪音。
  - 时钟同步基准: ``video-sync=audio`` 以音频时钟作为主基准同步画面，在连接高延迟无线音箱时稳定性远高于显示器刷新率重采样模式。

- 4. 局域网 NAS 与高码率蓝光原盘缓存

  - 大容量解复用器缓冲: 强制开启 ``cache=yes`` ，分配 512MiB 前向预读缓存( ``demuxer-max-bytes`` )与 128MiB 回退缓存(demuxer-max-back-bytes)，提前缓冲 60 秒内容。
  - SMB 吞吐优化: ``stream-buffer-size=4MiB`` 增大底层文件流读取块大小，有效消除 macOS 通过 Finder 挂载 SMB 共享播放 30GB+ 蓝光原盘时的网络微抖动卡顿。

- 5. 在线视频流优化(yt-dlp 硬解保护)

  - 编码过滤策略: ``ytdl-format`` 中的 ``[height<=?1080][vcodec^=avc]`` 强制优先拉取 1080p 及以下的 H.264（AVC）视频流。这能精准避开主流网站默认下发的 VP9 与 AV1 编码，确保 :ref:`mbp15_late_2013` 全程走硬件解码而非高功耗 CPU 软解。
  - 排序加速: ``ytdl-raw-options`` 指示 yt-dlp 直接按 ``1080p -> H.264 -> AAC`` 优先级排序解析，缩短起播等待时间。

- 6. 平台专属隔离配置(macOS vs Linux)

  - ``[macos]`` 专属区块：通过 ``profile-cond=os == "macos"`` 自动触发。使用 ``hwdec=videotoolbox-copy`` 调用 Apple 硬解并安全拷贝帧缓冲，避免 OCLP 环境下双显卡切换出现花屏； ``macos-force-dedicated-gpu=no`` 禁止 mpv 唤醒高功耗的 NVIDIA GT 750M 独显，强制由更省电的 Intel Iris Pro 5200 核显负责界面渲染； ``vd-lavc-threads=6`` 与 ``framedrop=vo`` 为四核八线程 i7 软解本地 4K HEVC 留出 2 个线程给系统响应，并在峰值码率时丢弃非关键渲染帧以保音画同步。
  - ``[linux]`` 专属区块：通过 ``profile-cond=os == "linux"`` 自动触发。 ``gpu-context=auto`` 在 Sway/Wayland 下自动协商原生 Wayland 后端，同时保持 macOS 预解析零报错； ``hwdec=auto-safe`` 启用安全的 VAAPI 硬件解码， ``ao=pipewire,pulse,alsa`` 优先对接 Alpine Linux 默认的 PipeWire 音频服务。

- 7. 无线音频设备自动延迟校准

  - 无感状态恢复：两个无线区块均声明了 ``profile-restore=copy`` ，一旦断开无线设备或切回笔记本内置扬声器， ``audio-delay`` 会自动归零，不会影响本地有线播放。
  - AirPlay 与蓝牙区分： ``[airplay-homepod]`` 匹配 coreaudio 下的 AirPlay 设备，自动将音频提前 2.00 秒以抵消 AirPlay 协议缓冲； ``[bluetooth-audio]`` 同时兼容 Linux 下的 bluez 与 macOS 下的 Bluetooth 关键字，自动提前 0.20 秒消除蓝牙编码延迟。

参考
======

- gemini
