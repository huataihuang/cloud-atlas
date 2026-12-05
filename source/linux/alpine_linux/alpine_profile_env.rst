.. _alpine_profile_env:

=================================
Alpine Linux的profile和环境变量
=================================

我在使用Alpine Linux时，特别是默认 ``ash`` (实际上是 :ref:`busybox` 的软链接)，我发现我配置在 ``~/.profile`` 中的 ``export XXX`` 是有效的，但是 ``alias XXX`` 却完全没有效果。咨询了gemini:

在Alpine Linux中，默认的 ``/bin/ash`` 是基于 :ref:`busybox` 实现的POSIX shell。 ``~/.profile`` 不生效的最常见原因是 **当前终端启动的是Non-login shell(非登录shell)** ，而 ``/bin/ash`` 只有在Login Shell(登录shell)模式下才会自动读取 ``~/.profile`` 。

.. note::

   通过图形界面 :ref:`wayland` 终端模拟器直接打开的终端、在当前直接输入 ``ash`` 启动的子shell、或者某些 ``su`` (不带 ``-`` 参数)切换用户的方式，默认都是Non-login Shell。

在Alpine Linux中， ``/bin/ash`` 读取配置完全取决于它的启动模式:

.. csv-table:: Alpine Linux的/bin/ash读取配置顺序
   :file: alpine_profile_env/profile.csv
   :widths: 10,30,60
   :header-rows: 1

为保证无论是 :ref:`ssh` 登录还是桌面打开终端(Non-login)都能正常加载环境变量和别名，官方推荐的做法是使用 ``~/.profile`` + ``ENV`` 变量 + ``~/.ashrc`` 的组合:

- 在 ``~/.profile`` 中导出环境变量并指定 ``ENV`` ，即 ``~/.profile`` 中设置 **全局环境变量** ，并通过 ``export ENV`` 告诉交互式shell去加载 ``~/.ashrc`` :

.. literalinclude:: alpine_sway_mba11_late_2010/profile_sway
   :caption: 指定ENV
   :emphasize-lines: 16

- 并设置 ``~/.ashrc`` :

.. literalinclude:: alpine_sway_mba11_late_2010/ashrc
   :caption: 在 ``~/.ashrc`` 中配置 ``alias``
