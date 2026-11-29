.. _mako:

=====================
mako极简通知守护进程
=====================

在 Alpine Linux 的 Sway 环境下， ``mako`` 是专门为 Sway 和 Wayland 打造的极简通知守护进程，不仅体积轻量、原生支持 :ref:`wayland` 协议，而且与 :ref:`alpine_linux` 的设计哲学非常契合。

安装配置
==========

- 软件包安装:

.. literalinclude:: mako/install
   :caption: 安装 ``mako``

说明: ``mako`` (负责接收并显示通知弹窗)、 ``libnotify`` (提供发送测试/脚本通知的 ``notify-send`` 命令) 以及 dbus(进程间通信依赖)

- 确保 :ref:`sway` 是通过 ``dbus-run-session sway`` 启动，如果使用 ``greetd`` 或 ``seatd`` 则正常进入桌面时且其他应用通信正常，则已经自带 ``D-Bus`` 会话。

- 配置 ``~/.config/sway/config`` 添加:

.. literalinclude:: mako/config
   :caption: 配置 ``~/.config/sway/config``

- 自定义外观(可选)

mako 开箱即用，无需配置即可接收系统通知。如果想调整弹窗位置、字体或超时时间，可以创建配置文件 ``~/.config/mako/config`` :

.. literalinclude:: mako/config_mako
   :caption: ``~/.config/mako/config`` 调整mako

- 测试

在终端直接输入 ``mako &`` 临时启动

执行以下命令测试是否出现通知:

.. literalinclude:: mako/test
   :caption: 测试通知

如果成功，则可以调整 :ref:`sway_dwt` 以及 :ref:`bt-keyboard-switcher` 增加通知功能。

声音通知
==========

``mako`` 本身没有内置的音频播放功能，但可以通过在配置文件中绑定外部播放命令（ ``on-notify=exec ...`` ）来实现通知发声。

在 Alpine Linux 中，由于默认没有预装桌面声音主题，需要准备一个音频文件并调用系统的音频播放器来触发声音。

准备音频播放器与提示音
------------------------

- 确认音频服务已运行: 确保已经配置好 :ref:`pipewire` (alpine默认只安装 :ref:`alsa` 但是对于浏览器常推荐使用PipeWire)或 :ref:`pulseaudio` 等音频服务。

在终端运行以下命令查看当前状态

.. literalinclude:: mako/check_audio
   :caption: 检查已经安装的音频包和正在运行的音频进程

.. note::

   在现代 Wayland / Sway 环境中，最推荐安装 pipewire。它比 PulseAudio 更现代、延迟更低，并且完美支持 Wayland 下的屏幕共享音频和蓝牙音频（如 AirPods）。

在 :ref:`alpine_linux` 上可以通过如下命令安装 :ref:`pipewire` (见 :ref:`alpine_sway` ):

.. literalinclude:: ../../alpine_linux/alpine_sway/install_pipewire
   :caption: 安装pipewire以及兼容组件

将当前用户加入 ``audio`` 和 ``video`` 用户组:

.. literalinclude:: ../../alpine_linux/alpine_sway/addgroup
   :caption: 加入audio和video组

在 ``~/.config/sway/config`` 中添加以下自启动命令(PipeWire依赖D-Bus会话):

.. literalinclude:: ../../alpine_linux/alpine_sway/config_pipewire
   :caption: 修订 ``~/.config/sway/config`` 添加启动脚本

配置Mako发声
-------------

- 准备提示音，可以使用PipeWire提供的 ``pw-play`` ，或者 ALSA提供的 ``aplay`` ( ``alsa-utils` 软件包)，或者安装轻量级的 ``mpv`` / ``paplay``

可以安装声音主题包(如 ``sound-theme-freedesktop`` ):

.. literalinclude:: mako/sound-theme-freedesktop
   :caption: 安装 sound-theme-freedesktop

- 配置 ``~/.config/mako/config`` ，利用 ``on-notify`` 事件在收到通知时执行播放命令(注意必须加上 ``&`` 让其在后台运行，避免阻塞通知弹窗):

.. literalinclude:: mako/config_sound
   :caption: 配置收到任何通知时播放声音

也可以配置只在特定通知(如高紧急度或者特定软件)时才发声，可以在配置文件中添加条件规则:

.. literalinclude:: mako/config_sound_critical
   :caption: 仅在紧急时发声

- 在终端中运行以下命令重载 ``mako`` 并测试:

.. literalinclude:: mako/test_sound
   :caption: 测试 ``mako`` 的声音

其他通知服务
=================

- ``dunst`` : 老牌工具，兼容X11/Wayland，规则定制极强，适合需要复杂过滤规则的用户
- ``SwayNC`` : 带侧边栏通知历史中心和快捷开关面板，适合喜欢现代桌面(如 macOS/GNOME)完整控制中心体验的用户
