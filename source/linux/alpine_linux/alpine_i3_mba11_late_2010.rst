.. _alpine_i3_mba11_late_2010:

=====================================================
MacBook Air 11" Late 2010安装Alpine Linux的i3桌面
=====================================================

.. warning::

   本文的尝试最终失败，从 ``wayland+sway`` 切换到 ``xorg+i3wm`` 并没有解决 ``nouveau`` 驱动在老旧的 ``GeForce 20M`` 上屏幕边缘(右侧)波纹的抖动的问题。也就是说，只要使用 ``nouveau`` 显示驱动都会存在这个问题。

   所以我还是返回使用 :ref:`alpine_sway_mba11_late_2010`

我最初在 :ref:`alpine_sway_mba11_late_2010` ，但是发现一个非常头疼的问题: 现代的 :ref:`wayland` 上运行 :ref:`sway` 对这种非常陈旧的闭源硬件系统存在缺陷，因为 ``nouveau`` 开源驱动虽然持续开发，但是对于早期封闭硬件 ``GeForce 320M`` 支持不佳，会导致显示屏幕边缘有水纹波动。按照gemini的解释是， :ref:`wayland` ( :ref:`sway` )把窗口管理、合成与部分显示输出调度揉在同一个合成器中，对较老显卡的 DRM/KMS 与 Wayland 协议支持要求较齐；在部分老硬件上更容易出现合成器与驱动配合不顺畅导致的画面撕裂、卡顿或边缘抖动。

而早期的 ``Xorg（X11） + i3 / Openbox`` 走的是更传统的 X11 显示路径：Xorg 负责底层显示输出与驱动交互，i3 或 Openbox 专注窗口布局与快捷键管理，整体结构成熟、对老硬件的兼容性往往更直接，也更容易针对单块输出设备调整同步与渲染选项。

安装
======

:ref:`alpine_linux` 提供了一个自动化安装脚本 ``setup-xorg-base`` ，该脚本会安装 ``xorg-server`` , ``xf86-input-libinput`` , ``xinit`` , ``eudev`` , ``mesa-dri-gallium`` 并且会自动配置 ``eudev`` :

.. literalinclude:: alpine_i3_mba11_late_2010/setup-xorg-base
   :caption: 使用 ``setup-xorg-base`` 自动完成安装Xorg底座

- 安装 :ref:`i3` :

.. literalinclude:: alpine_i3_mba11_late_2010/i3
   :caption: 安装 i3wm 与日常操作所需的小工具

- Xorg依赖的驱动实际上和 :ref:`alpine_sway_mba11_late_2010` 是一样的，也对于 :ref:`nvidia_gpu` 同样使用 ``Nouveau`` ，这个 ``nouveau`` 是内核模块，现在已经不需要独立安装，而是通过内核软件包安装，并只要配置加载就可以了

检查 ``nouveau`` 模块属于哪个软件包:

.. literalinclude:: alpine_i3_mba11_late_2010/nouveau
   :caption: 检查 ``nouveau`` 是哪个软件包提供的
   :emphasize-lines: 2,7,8

- 配置 ``~/.xinitrc`` :

.. literalinclude:: alpine_i3_mba11_late_2010/xinitrc
   :caption: 配置 ``~/.xinitrc``

使用
========

发现直接运行 :ref:`luakit` 会导致桌面冻结没有响应: gemini提示是因为底层 ``WebKitGTK`` 默认使用硬件合成与DMABUF，在X11 下尝试创建 GLX/EGL 硬件合成上下文时，老旧 nouveau 驱动容易卡死在驱动同步或像素缓冲上。

- 强制关闭 WebKitGTK 的硬件合成与 DMABUF 方式运行 :ref:`luakit` :

.. literalinclude:: alpine_i3_mba11_late_2010/luakit
   :caption: 强制关闭 WebKitGTK 的硬件合成与 DMABUF

果然这种方式能够在X11环境下正常使用 luakit 



参考
=======

- gemini
- `Alpine Linux: Xorg <https://wiki.alpinelinux.org/wiki/Xorg>`_
- `Alpine Linux: NVIDIA <https://wiki.alpinelinux.org/wiki/NVIDIA>`_
