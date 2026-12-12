.. _oclp_macos_26:

==============================================
使用OCLP(OpenCore Legacy Patcher)安装macOS 26
==============================================

我在 :ref:`oclp_macos` 默认能够从OCLP的 ``Create macOS Installer`` 选项中安装 ``macOS 15 Sequoia`` ，但是没有最新的 ``macOS 26 Tahoe`` 。

我想尝试一下是否能够强制安装 macOS 26，所以改为如下方式:

准备工作
=========

- :ref:`mist`

.. literalinclude:: oclp_macos_26/mist_download
   :caption: 使用MIST下载macOS Installer 26.7.3

我发现 OCLP 在寻找本机已经下载的Instatller时，只会在 ``/Applications/`` 目录下寻找，所以把下载的Installer移动到 ``/Applications/`` 目录下:

.. literalinclude:: oclp_macos_26/mv_installer
   :caption: 把下载的Installer移动到 ``/Applications/`` 目录下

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

启动与安装
============

- 将 U 盘插回 :ref:`mbp15_late_2013`
- 开机按住 Option (⌥) 键
- 首先选择图标为 OpenCore 的 "EFI Boot"
- 然后屏幕会闪一下，再次出现启动菜单，此时选择 "Install macOS Tahoe"
