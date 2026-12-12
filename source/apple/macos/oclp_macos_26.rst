.. _oclp_macos_26:

==============================================
使用OCLP(OpenCore Legacy Patcher)安装macOS 26
==============================================

我在 :ref:`oclp_macos` 默认能够从OCLP的 ``Create macOS Installer`` 选项中安装 ``macOS 15 Sequoia`` ，但是没有最新的 ``macOS 26 Tahoe`` 。

我想尝试一下是否能够强制安装 macOS 26，所以改为如下方式:

- :ref:`mist`

.. literalinclude:: oclp_macos_26/mist_download
   :caption: 使用MIST下载macOS Installer 26.7.3

我发现 OCLP 在寻找本机已经下载的Instatller时，只会在 ``/Applications/`` 目录下寻找，所以把下载的Installer移动到 ``/Applications/`` 目录下:

.. literalinclude:: oclp_macos_26/mv_installer
   :caption: 把下载的Installer移动到 ``/Applications/`` 目录下

- 启动 OCLP(OpenCore Legacy Patcher) 应用

- 点击 ``Create macOS Installer`` 按钮，然后选择 ``Use existing macOS Installer`` ，此时就会找到已经下载好的 ``macOS Tahoe: 26.7.3`` :

.. figure:: ../../_static/apple/macos/oclp_macos_26.png

   找到了已经下载好的 macOS 26 Installer
