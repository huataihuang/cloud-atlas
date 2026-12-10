.. _update_samsung_pm9a1_firmware_on_linux:

==============================================
在Linux环境中更新三星PM9A1 NVMe存储firmware
==============================================

几年前 :ref:`update_samsung_pm9a1_firmware` 没有成功，非常沮丧。不过，随着 :ref:`llm` 能力越来越强，原本费尽心机的搜索、验证、对比的工作，现在通过gemini能够非常轻易和快捷的完成。并且，大语言模型的综合判断能力极强，我发现当前(2026年底)通过gemini能够轻松找到合适的升级 :ref:`samsung_pm9a1` 的firmware，也为我解决一直困扰我的在 :ref:`macos` 平台无法正常工作(读写时trim导致性能崩溃)问题。

早期firmware缺陷说明
=====================

早期的固件（如 ``GXA7301Q`` / ``GXA7401Q`` 等 OEM 早期版本）中，三星 PM9A1 处理 **NVMe Dataset Management** (即 ``TRIM`` / ``Deallocate`` )指令时存在微码缺陷。这导致了它在 macOS 和 Linux 上的截然不同的表现:

- **在 macOS 上会卡死 / 极度缓慢** : macOS 的 APFS 文件系统在删除或覆盖数据块时，倾向于同步（即时）下发 TRIM 指令，并且 I/O 队列超时容忍度较低。一旦 PM9A1 的早期固件在处理连续或碎片化的 TRIM 请求时发生内部控制器阻塞（GC 与 TRIM 锁死），整个 NVMe 队列就会陷入停滞，表现为系统彩虹球转圈、极高的 I/O Wait，甚至触发 macOS 的内核 panic 或掉盘。
- **在 Linux 上性能影响不明显** : Linux 默认不会在每次文件删除时同步发送即时的 discard（即挂载参数默认不开启 ``-o discard`` ），而是采用异步周期性批量 TRIM（通常通过 systemd 的 ``fstrim.timer`` 每周运行一次 ``fstrim -av`` ）。这使得Linux避开了实时阻塞，即日常高并发读写时完全不触发有缺陷的 TRIM 路径，PM9A1 的 PCIe 4.0 顺序和随机读写性能可以正常满血释放。

不过，为了能够让这块 :ref:`samsung_pm9a1` 在 :ref:`macos` 上正常使用，也为了确保大量重负载读写不触发异常，还是强烈建议升级到推荐的 **彻底修复版本** :

.. csv-table:: 三星通用 OEM 渠道PM9A1 NVMe存储(型号后缀 ``-00A00`` / ``-00B00`` / ``-00B07`` )
   :file: update_samsung_pm9a1_firmware_on_linux/pm9a1.csv
   :widths: 10,30,30,30
   :header-rows: 1

- 版本演进说明:

  - ``7301Q`` / ``7401Q`` : 早期出厂固件，存在明显的 SLC 缓存回收（Foreground GC）与 TRIM 阻塞问题，在 macOS 频繁下发同步 TRIM 时极易导致 I/O 队列卡死。
  - ``7601Q`` / ``7701Q`` : 主要修复了高占用率下的写入掉速和 TRIM 延迟，但部分批次仍存在 SMART 02 项（Media and Data Integrity Errors）计数异常增长的隐患。
  - ``7801Q`` / ``7802Q`` : 三星针对 PM9A1（与零售版 980 PRO 的 5B2QGXA7 同期）发布的完整修复版，同时解决了 TRIM/GC 阻塞与异常掉盘/报错问题。

更新firmware获取方法
======================

.. figure:: ../../../_static/linux/storage/nvme/pm9a1_firemware.png

   三星PM9A1存储firmware版本升级列表

根据官方文档(见上图)，我的 :ref:`samsung_pm9a1` 型号 **SAMSUNG MZVL21T0HCLR-00B00** 最佳升级版本是 ``GXA7801Q``

三星官网不公开提供 OEM 散片盘的单独固件下载（戴尔、惠普、联想官网发布的安装包仅限各自定制后缀如 ``-00BD1`` 、 ``-00BL2`` ，不能用于 ``-00B00`` ）。通用版 ``-00B00`` 的 GXA7801Q 固件主要来自以下技术社区与固件库归档：

- HDDGuru 固件库 `files.hddguru.com <https://files.hddguru.com>`_ 的 ``/Firmware updates/Samsung/SSD DRIVES/PM9A1/`` 目录下直接收录了 ``GXA7801Q.zip`` （约 1.87 MB）等各版本归档文件。注意，该升级包内有一个pdf文档提供了版本升级说明，也包括上图"三星PM9A1存储firmware版本升级列表"

- Reddit `Samsung SSD PM9A1-00A00-00B00-00B07 Firmware Update 29/12/2022 <https://www.reddit.com/r/pcmasterrace/comments/zyix9i/samsung_ssd_pm9a100a0000b0000b07_firmware_update/>`_

.. note::

   我的升级实践采用了 HDDGuru 固件库 `files.hddguru.com <https://files.hddguru.com>`_ 提供的 ``GXA7801Q.zip``

准备工作
===========

- 在Linux系统中安装 ``nvme-cli`` :

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/install_nvme-cli
   :caption: 安装 ``nvme-cli`` 工具包

- 检查当前固件版本:

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/nvme_id-ctl
   :caption: 检查固件版本

输出显示版本如下:

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/nvme_id-ctl_output
   :caption: 固件版本信息
   :emphasize-lines: 2,3

- 检查当前SMART状态:

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/nvme_smart-log
   :caption: 检查SMART状态

输出显示状态如下:

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/nvme_smart-log_output
   :caption: SMART状态信息
   :emphasize-lines: 2,4,16,17

上述关键指标:

  - 健康与寿命： ``critical_warning: 0`` 、 ``available_spare: 100%`` 、 ``percentage_used: 1%`` （1TB 级别写入 16.26 TB 属于很轻度的使用量）。
  - 错误与温度： ``media_errors: 0`` 、 ``num_err_log_entries: 0`` ，当前主控温度 34°C、传感器 2 为 41°C，散热状态良好，没有发生过热降频或警告。
  - 通电与断电记录: ``power_on_hours: 7587`` （约 316 天累计通电）， ``power_cycles: 5070`` ， ``unsafe_shutdowns: 155`` 。

更新firmware
===============

.. warning::

   在刷写 NVMe 控制器固件前，先做好风险隔离：尽管固件更新通常保留数据，但断电或固件包不匹配仍可能引发数据损坏或控制器异常。请务必先备份重要数据!

- 刷写前的状态检查

执行以下命令查看当前固件槽位布局，确认当前活动槽位和可用槽位:

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/nvme_fw-log
   :caption: 查看当前固件槽位布局，确认当前活动槽位和可用槽位

输出信息如下:

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/nvme_fw-log_output
   :caption: 查看当前固件槽位布局，确认当前活动槽位和可用槽位

上述输出显示:

  - **关注字段** : ``afi`` (Active Firmware Info) 显示当前正在使用的固件槽位； ``frs1`` ~ ``frs7`` 显示各槽位对应的固件版本字符串。

- 检查 ``GXA7801Q.zip`` 解压缩以后的文件 ``GXA7801Q_Noformat.bin`` :

``_Noformat`` 后缀名表示 "保留用户数据(不重新格式化命名空间/擦除数据)"，通常在正常情况下不会主动清空用户分区。

检查二进制头部特征字符串: 使用 ``strings`` 或 ``grep`` 查看镜像中是否包含 ``GXA7801Q`` 等可读标识，辅助确认是否为损坏的 HTML/错误页文件（例如下载跳转页被误存为 ``.zip`` 或 ``.bin`` ）

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/strings
   :caption: 检查镜像

输出显示

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/strings_output
   :caption: 检查镜像输出

- 下载 GXA7801Q 固件到控制器缓冲区

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/nvme_fw-download
   :caption: 将固件下载到控制器缓存区

很顺利，正确显示了:

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/nvme_fw-download_output
   :caption: 将固件下载到控制器缓存区 ``成功``

- 提交固件到 slot 2 并设置下次复位/重启激活:

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/nvme_fw-commit
   :caption: 提交固件

也成功了:

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/nvme_fw-commit_output
   :caption: 提交固件成功

这里 ``action`` 有如下参数值可选:

  - 0： 仅将已下载的镜像写入指定槽位，不激活（需后续再执行激活动作）。
  - 1： 将已下载的镜像写入指定槽位，并在下次控制器复位/系统重启时激活。
  - 2： 不写入新镜像，直接将指定槽位标记为在下次复位/重启时激活。
  - 3： 将已下载的镜像写入指定槽位，并立即激活（部分控制器或固件不支持无复位立即激活时，会退化为下次复位/重启生效，或返回不支持立即激活的状态码）。

- **断电几秒后重新开机** 然后执行以下命令核对固件版本与健康状态:

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/check_again
   :caption: 检查核对

.. note::

   我发现更新firmware重启后，似乎 :ref:`samsung_pm9a1` 响应加快，现在被识别成了 ``/dev/nvme0`` ，先于另一块 :ref:`kioxia_exceria_g2` 被识别出。

性能测试验证
================

- 使用 :ref:`fio` 执行顺序读写与混合随机 I/O 测试（示例使用专用测试目录 ``/mnt/pm9a1_test`` ）

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/fio
   :caption: 使用fio压测

- 监测测试期间的温度与健康状态:

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/smart-log
   :caption: 检查健康状态

- 验证 fstrim 稳定性与释放效果: 删除测试文件腾出空间后，执行一次显式 ``fstrim`` 并观察返回字节数与系统日志

.. literalinclude:: update_samsung_pm9a1_firmware_on_linux/fstrim
   :caption: 显式执行fstrim

注意，这里执行 ``fstrim`` 应该非常迅速完成并返回成功(类似 ``/: 81.6 GiB (87624998912 bytes) trimmed`` )

参考
=======

- gemini
