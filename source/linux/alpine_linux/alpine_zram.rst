.. _alpine_zram:

========================
Alpine Linux使用ZRam
========================

我在 :ref:`alpine_sway_mba11_late_2010` 遇到一个问题，虽然我使用 :ref:`luakit` 这种轻量级浏览器，但是稍微多开一些Tab或者加载复杂的页面，就会导致系统OOM Kill掉Luakit的页面(进程)。每当发生OOM，系统会卡很长时间才能恢复，让人不胜烦恼。

解决的方法是采用 :ref:`zram` ，这种技术在现代操作系统如 :ref:`redhat_linux` 已经默认启用，在Alpine Linux中，通过简单配置也能实现。

规划
======

我是在老款MacBook Air上实践，这台 :ref:`mba11_late_2010` 的SATA SSD速度缓慢，频繁换入换出会加速老旧SSD闪存磨损。所以，在本文实践案例中，采用了纯ZRAM方案，而没有采用磁盘Swap。

这种纯ZRAM方案通常在现代轻量级发行版(如Fedora, Android, ChromeOS)默认只使用ZRAM，不创建磁盘Swap。

如果确实在编译大型软件，运行极消耗内存的Docker容器，导致在ZRAM压缩后也无法装下程序，那么才设置一个低优先级Swap文件作为"第二道防线"，结合采用 :ref:`zswap`

安装
=======

- 安装管理工具:

.. literalinclude:: alpine_zram/install
   :caption: 安装zram管理工具

- 配置ZRAM参数，配置文件 ``/etc/conf.d/zram-init`` :

.. literalinclude:: alpine_zram/zram-init
   :caption: 配置文件 ``/etc/conf.d/zram-init``

说明:

  - ``load_on_start=yes`` : 确保启动时加载 ``zram`` 内核模块
  - ``num_devices=1`` : 创建一个ZRAM交换设备(现代Linux内核的单个zram设备已经支持多线程并发压缩，无需按照CPU核心数拆分)
  - ``type0=swap`` : 将第一个设备作为swap交换空间
  - ``size0=...`` : 设置ZRAM的未压缩容量上限，建议设置为物理内存的 ``50%`` 到 ``100%`` 。这个数值是虚拟容量上限，不占用实际内存，只有数据写入时才会按压缩后的大小占用物理内存
  - ``algo0=zstd`` : 推荐压缩算法设置为 ``zstd`` 如果内核报错不支持，可改用默认的 ``lz4`` ， ``zstd`` 压缩率最高，能最大程度省出内存

- 启动服务并设置开机自启:

.. literalinclude:: alpine_zram/rc
   :caption: 使用OpenRC启动zram-init

检查
======

- 运行以下命令检查ZRAM状态:

.. literalinclude:: alpine_zram/zamctl
   :caption: 检查ZRAM

输出显示是 ``zram0`` 设备:

.. literalinclude:: alpine_zram/zamctl_output
   :caption: 检查ZRAM输出信息
   :emphasize-lines: 2

- 检查系统总交换空间:

.. literalinclude:: alpine_zram/free
   :caption: 检查 ``free``

显式4G的zram swap:

.. literalinclude:: alpine_zram/free_output
   :caption: 检查 ``free`` 输出显式zram的swap
   :emphasize-lines: 3

调整 ``sysctl`` 参数
=======================

Linux默认的虚拟内存参数是针对"慢速硬盘Swap"设计的，在纯ZRAM环境下需要修改，否则系统会死扛到触发OOM也不愿积极压缩内存。

- 编辑或创建 ``/etc/sysctl.d/99-zram.conf`` :

.. literalinclude:: alpine_zram/99-zram.conf
   :caption: ``/etc/sysct.d/99-zram.conf`` 调整虚拟内存参数

- 执行以下命令立即加载生效:

.. literalinclude:: alpine_zram/sysctl
   :caption: 加载生效zram配置

兜底防线: ``earlyoom``
========================

在纯ZRAM模式下，一旦连压缩后的内存也塞满的话，内核自带的OOM Killer往往反应国漫，导致整台主机彻底卡死，连SSH也连不上。所以建议安装轻量级的用户态守护进程 ``earlyoom`` ，在内存彻底耗尽前几秒主动杀掉最占用内存的进程以保住系统:

.. literalinclude:: alpine_zram/earlyoom
   :caption: 配置 ``earlyoom``
