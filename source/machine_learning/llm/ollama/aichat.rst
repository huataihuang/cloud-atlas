.. _aichat:

==================================
AIChat: All-in-one LLM CLI Tool
==================================

选择
=====

- `tgpt <https://github.com/aandrew-me/tgpt>`_ 使用go开发，功能丰富但不支持历史记录
- `oterm <https://github.com/ggozad/oterm>`_ 使用python开发，安装方便且非常像 open-webui 的终端程序，支持导航和历史记录，但是资源消耗稍多
- ``aichat`` 使用Rust开发，速度快功能丰富，支持历史记录，内置小型web，并且提供了 :ref:`alpine_linux` 的 **musl库版本二进制程序**

安装
=======

- 从 `GitHub: sigoden/aichat <https://github.com/sigoden/aichat>`_ 的Release下载平台对应的二进制程序，对于 :ref:`alpine_linux` ，我下载使用 ``aichat-v0.30.0-x86_64-unknown-linux-musl.tar.gz``

WEB使用
=========

``aichat`` 自带内置极简网页模式:

.. literalinclude:: aichat/serve
   :caption: 启动aichat的WEB模式

如果是首次运行 ``aichat`` 会通过交互命令引导生成配置文件，以我在 :ref:`podman_compose_ollama_nvidia_a2` 实践为例填写:

.. literalinclude:: aichat/config_interact
   :caption: 交互方式填写生成配置
   :emphasize-lines: 3,4,5,7,8

生成的配置文件保存在 ``/home/admin/.config/aichat/config.yaml``

此时，使用浏览器访问 ``http://127.0.0.1:8000/playground`` 就可以看到一个非常简洁的，适合轻量级浏览器 :ref:`luakit` 使用的界面，能够以交互方式使用，避免了 ``open-webui`` 复杂的UI导致低端硬件的问题。

终端使用 ``aichat``
======================

``aichat`` 的真正威力是在终端使用获得类似浏览器的体验

参考
=====

- gemini
- `GitHub: sigoden/aichat <https://github.com/sigoden/aichat>`_
