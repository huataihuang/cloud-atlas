.. _connectx_4_vpi:

=============================================
Mellanox ConnectX-4 VPI InfiniBand+以太网卡
=============================================

.. note::

   目前我仅购买了 :ref:`connectx_4_lx` 来学习 RoCEv2 ，后续准备再学习 InfiniBand 网络技术，计划再换购 **ConnectX-4 VPI InfiniBand+以太网卡**

HomeLab选择InfiniBand+以太网卡
================================

在HomeLab环境下，最低成本体验原生 InfiniBand (IB) 并结合 :ref:`sr-iov` 模拟多节点集群，不能使用纯以太网版的 :ref:`connectx_4_lx` ，而要选择支持 **VPI (Virtual Protocol Interconnect)** 的双口 QSFP28 网卡。目前(2026年底)，性价比首选 **ConnectX-4 VPI** ( ``MCX456A-ECAT`` )

.. csv-table:: 推荐网卡对比
   :file: connectx_4_vpi/connectx.csv
   :widths: 20,20,20,40
   :header-rows: 1

.. note::

   虽然 ConnectX-3 VPI 价格诱人，但是gemini提示该网卡是老一代硬件:

   - NVIDIA 官方最新版 DOCA / MLNX_OFED 早已移除对 ConnectX-3 的支持（最后支持的 OFED 版本停留在 4.9 LTS）
   - 在现代 Linux 发行版（如 Ubuntu 24.04+、RHEL 9+）上，只能依赖系统内核自带的开源 mlx4_en / mlx4_ib 驱动， **无法使用新版官方工具链、新特性及完整 GPUDirect RDMA 生态** 。
   - 虽然部分型号刷写特定固件后可开启 RoCEv2，但其流控机制较原始，在多节点转发或无专门配置 PFC 的环境下极易出现丢包导致 RDMA 性能断崖式下跌。

VPI 与双口环回的关键点
------------------------

- **务必确认型号后缀包含 VPI** : 一定要认准 MCX456A（CX-4 VPI）或 MCX556A（CX-5 VPI）双口 QSFP28 版本
- **双口环回（Loopback）与子网管理器（Subnet Manager）**

  - 用一根 100G QSFP28 DAC 铜缆 直连两个端口即可让物理层 Link UP
  - 与以太网最大不同： 原生 IB 网络即使只有两口直连，也必须运行子网管理器（opensm）才能把端口状态从 INIT 推进到 ACTIVE，分配 LID（Local ID）后才可通信。

- **SR-IOV 在 InfiniBand 模式下的监控与隔离**

  - 开启 SR-IOV 后，每个 VF 拥有独立的 IB P_Key（Partition Key，类似 VLAN） 与 GUID，配合 NVIDIA 驱动与 Kubernetes sriov-infiniband 配置即可实现容器/VM 间的隔离 RDMA。
  - 监控与维护方面，可以直接使用 ibstat、ibnetdiscover、perfquery、sminfo 配合 Prometheus rdma_exporter 来采集端口误码、丢包及吞吐指标。

``QSFP28`` 及常见高速接口
-----------------------------

**QSFP28** 指的是物理接口/笼子规格（Form Factor），全称是 **Quad Small Form-factor Pluggable 28（四通道 28Gbps 级联接口）** ，它规定的是网卡边缘插槽、光模块、DAC 铜缆和 AOC 有源光缆的机械尺寸与电信号引脚定义。

同一颗 QSFP28 口可以跑不同协议，协议是由网卡固件/驱动和交换机侧协商决定的:

- 走 InfiniBand 协议: 例如 EDR（4 × 25.78Gbps ≈ 100Gb/s）或 HDR（单通道 PAM4 50Gbps，双通道 100G / 四通道 200G，常见于 QSFP56）
- 走以太网协议: 例如 100GbE（4 × 25Gbps NRZ），或者通过 Breakout 分扇线拆成 4 × 25GbE / 2 × 50GbE

.. csv-table:: 常见高速接口对照
   :file: connectx_4_vpi/sfp.csv
   :widths: 20,40,40
   :header-rows: 1

ConnectX-4 VPI(MCX456A-ECAT)
===============================

.. figure:: ../../_static/network/mellanox/connectx_4_vpi.jpg

   ConnectX-4 VPI(MCX456A-ECAT)

.. csv-table:: :ref:`connectx_4_lx` 和 ConnectX-4 VPI (MCX456A-ECAT) 区别
   :file: connectx_4_vpi/connectx_4_vpi_lx.csv
   :widths: 20,40,40
   :header-rows: 1

参考
=======

- gemini
