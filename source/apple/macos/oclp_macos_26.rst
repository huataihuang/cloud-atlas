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

.. note::

   为加快系统重启后安装OCLP应用，建议将前面下载的 ``OpenCore-Patcher.pkg`` （3.0.0-rc.5 版本）直接复制到 U 盘安装程序以外的空白空间。这样初次安装完macOS 26系统后，就可以立即安装OLCP工具。

   另外，首次安装后会需要联网(匹配本地资源)打补丁，但是实际访问的服务被防火墙长城阻塞，所以建议准备一个 :ref:`shadowrocket_ss` 通过 :ref:`shadowsocks` 建立好梯子，避免安装失败。

启动与安装
============

- 将 U 盘插回 :ref:`mbp15_late_2013`
- 开机按住 Option (⌥) 键
- 首先选择图标为 OpenCore 的 "EFI Boot"
- 然后屏幕会闪一下，再次出现启动菜单，此时选择 "Install macOS Tahoe"
