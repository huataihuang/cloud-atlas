.. _connectx_4_lx:

=================================
Mellanox ConnectX-4 Lx 以太网卡
=================================

技术规格
===========

我的选择
==========

我在构思自己的HomeLAB网络对比二手设备，最终选择了 ``Mellanox迈络思MCX4121A-ACAT 10/25G双口网卡 ConnectX-4L`` :

- 售价279元
- 25G双口: 可以通过回环自连来实现无需交换机模拟出25G支持RoCEv2网络
- 最终规划采用Mesh组网3台主机，无需昂贵的交换机就模拟实现复杂的RDMA网络: 验证 :ref:`gpudirect_rdma`

参考
========

- `ConnectX-4 Lx Cost-effective Ethernet Adapter Solution <https://www.nvidia.com/en-in/networking/ethernet/connectx-4-lx/>`_ NVIDIA官方ConnectX-4 Lx资料
