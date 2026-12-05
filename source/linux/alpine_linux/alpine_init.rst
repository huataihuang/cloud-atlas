.. _alpine_init:

====================
Alpine Linux初始化
====================

目前我在iPad上使用 :ref:`ish` 作为终端，尝试不使用电脑仅使用iPad来实现移动工作。iSH本质上是 :ref:`qemu` 运行 Alpine Linux，并且是最小化的 ``Mini Root Filesystem`` ，所以安装以后需要做一些初始化工作以方便进一步使用。

另外，在 Vultr 购买了VPS，为了节约系统资源，我选额了Alpine Linux，默认初始化也是一个相对较小的系统

.. _alpine_locale:

alpine linux的locale
=====================

我在 :ref:`forgejo_in_podman_rootless` 发现一个问题，Alpine Linux和常规的基于 ``glibc`` 的发行版(如 :ref:`arch_linux` 或 :ref:`debian` )不同，Alpine Linux使用的轻量级 ``musl`` libc，原生内置了基本的 ``UTF-8`` 字符处理支持，不需要生成或编译 ``locale`` 数据库。所以也就没有常规发行版的 ``locale-gen`` 操作，只需要配置用户的环境变量即可。

- 检查当前内置设置的locale:

.. literalinclude:: alpine_init/default_lang
   :caption: 检查默认配置的语言字符
   :emphasize-lines: 2,4

这个默认配置在 :ref:`forgejo_in_podman_rootless` 初始化WEB页面访问会看到一个 :ref:`javascript` 错误，提示 ``invalid language tag: C`` ，则通过配置客户端环境变量来解决:

.. literalinclude:: alpine_init/locale_profile
   :caption: 通过环境 ``~/.profile`` 设置 ``LANG`` 和 ``LC_ALL``

不过，musl libc 虽然能直接识别 ``en_US.UTF-8`` 并让浏览器正确输出 ``navigator.language = "en-US"`` ，但它本身不包含多语言排序（Collation）或系统级时间格式数据。如果在宿主机的 CLI 工具中需要完整的本地化数据，可以安装 ``musl-locales`` 包（仅按需安装，解决浏览器和 :ref:`forgejo` 报错通常不需要它）

.. literalinclude:: alpine_init/musl-locales
   :caption: 安装 ``musl-locales``

更新系统
===========

结合 ``update & upgrade`` 用于一条命令更新整个系统:

.. literalinclude:: alpine_apk/update_upgrade
   :caption: 一条命令完整更新alpine linux系统

创建用户账号
===============

:ref:`ish` 使用了Alpine Linux的 ``Mini Root Filesystem`` 版本（一个非常微小的系统打包)，默认只有 ``root`` 用户账号，所以执行以下命令创建 ``admin`` 账号:

.. literalinclude:: alpine_init/adduser
   :caption: 添加 ``admin`` 账号

安装应用
===========

- :ref:`alpine_apk` 安装一些必要的 :ref:`devops` 应用:

.. literalinclude:: alpine_init/apk_devops
   :caption: 安装devops需要的一些工具应用(常规安装)

对于 :ref:`ish` 的Alpine Linux因为没有磁盘操作，所以不用安装 ``util-linux``
