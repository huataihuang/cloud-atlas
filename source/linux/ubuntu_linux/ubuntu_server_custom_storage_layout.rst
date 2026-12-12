.. _ubuntu_server_custom_storage_layout:

====================================================
Ubuntu Server自定义磁盘分布(Custom storage layout)
====================================================

规划
======

在 :ref:`ubuntu_server` Subiquity 安装器使用了固定磁盘分区设计:

- UI 界面中刻意隐藏了 ``fat32`` 格式化选项，一旦创建第一个分区就会强制自动生成 1.049G（1075MB）的 ESP 分区

  - 这意味着 ``/boot/efi`` 分区是固定大小的，对于不使用 ``fwupd`` 推送BIOS固件更新，临时空间需求很小，感觉非常浪费

- 由于我仅安装Ubuntu系统，并且会注意维护清理无用的内核，所以我还希望能够将默认的 ``/boot`` **2GB** 空间缩减到 **1GB**

.. csv-table:: 实际空间占用分析与精简建议
   :file: ubuntu_server_custom_storage_layout/boot.csv
   :widths: 10,40,10,40
   :header-rows: 1

操作
======

但是 Subiquity 安装器界面不提供调整 ``EFI`` 分区的选项，所以需要手工在 ``ctrl+alt+F2`` 的终端窗口完成 :ref:`parted` 操作:

.. literalinclude:: ubuntu_server_custom_storage_layout/parted
   :caption: 手工完成分区和格式化操作
   :language: bash

说明
======

- Ubuntu 26.04 的 ``/boot`` 分区完全可以使用 xfs(Ubuntu 26.04 自带的 GRUB 2 引导程序已经内置了 xfs.mod 驱动模块)，但并不推荐，建议首选 ext4: ``/boot`` 分区使用 ``ext4`` 保证引导层的最大兼容性、最低维护成本与空间利用率。

.. csv-table:: 1GB 独立 /boot 分区下 ext4 与 xfs 对比
   :file: ubuntu_server_custom_storage_layout/ext4_xfs.csv
   :widths: 20,40,40
   :header-rows: 1

- 现代 Linux 发行版（包括 Ubuntu 26.04）的 ``mkfs.xfs`` 已默认开启 ``ftype=1`` 在目录项（Directory Entry）中记录文件类型信息（d_type），这是 Docker/Podman/containerd 使用 overlay2 存储驱动的硬性前提。
