.. _test_connectx_4_lx:

=========================================
测试 Mellanox ConnectX-4 Lx 以太网卡
=========================================

我在淘宝上买了一块二手的 Mellanox ConnectX-4 Lx 网卡，另外购买了"万兆通"SPF28+DAC线缆，计划在同一个主机上直接通过线缆直链，这样无需交换机，在主机上使用passthrough网卡给虚拟机，来模拟分布式 :ref:`vllm` 。

检查硬件识别和光模块/DAC 状态
================================

- 检查网卡识别以及PCIe速度

.. literalinclude:: test_connectx_4_lx/lspci
   :caption: 检查网卡识别和PCIe速度

输出显示，由于我当前是通过QucLink连接在m.2接口上，所以物理限速降低到 ``x4`` :

.. literalinclude:: test_connectx_4_lx/lspci_output
   :caption: 检查网卡识别和PCIe速度，显示接口降速为x4

- 安装发行版提供的 ``infiniband-diags`` 等工具( ``infiniband-diags`` 可能是可选的，这个工具包主要 **专门针对 InfiniBand（IB）物理网络与子网（Fabric）拓扑的底层诊断工具集** ，但是我没有InfiniBand交换机，而ConnectX-4 Lx运行在以太网模式RoCEv2，所以只有少数本机状态查询命令可以使用。大部分命令依赖InfiniBand交换机和子网管理器Subnet Manager协议，在以太网/RoCE环境下无法运行)

.. literalinclude:: test_connectx_4_lx/infiniband
   :caption: 安装 ``infiniband-diags`` 工具

- 由于host主机没有安装NVIDIA/Mellanox 官方驱动包（MLNX_OFED / DOCA-Host）自带的专用脚本 ``ibdev2netdev`` ，所以这里用Linux发行版自带的 ``iproute2`` 提供的 ``rdma`` 命令检查映射关系:

.. literalinclude:: test_connectx_4_lx/rdma
   :caption: 检查映射关系

这里可以看到显示了 **网卡驱动和 RDMA 设备已完全正常加载** 以及映射关系:

.. literalinclude:: test_connectx_4_lx/rdma_output
   :capton: 网卡和RDMA设备正常

- 执行以下命令开启网口收发器，并再次检查状态:

.. literalinclude:: test_connectx_4_lx/link_up
   :caption: 启动网卡

此时显示网卡接口 ``LINK_UP`` :

.. literalinclude:: test_connectx_4_lx/link_up_output
   :caption: 网卡状态 ``LINK_UP``

注意，如果这里网卡接口没有出现 ``LINK_UP`` 而是还保持原先的 ``DOWN`` 或者 ``state DOWN physical_state POLLING`` 则说明网卡通电并开始发送侦测信号(POLLING)，但是两端在25G速率或FEC参数上没有自动协商一致。则此时需要关闭自动协商并尝试手动指定速率(先试25G，不行再试10G):

.. literalinclude:: test_connectx_4_lx/link_up_autoneg
   :caption: 设置网卡手动指定速率而不是自动协商

创建独立Network Namespace(ns1)模拟虚拟机测试网络
==================================================

需要隔离网卡的原因(本地路由劫持)
----------------------------------

这块 ``Mellanox ConnectX-4 Lx`` 网卡是一块双口网卡，直接插在一个物理主机上。这里有一个需要关键点是，不能直接为两个网口配置网络IP，而是需要通过创建独立的Network Namespace将其中一块网卡隔离出去再配置IP。因为 **如果不把两个网口隔离开，Linux 内核会直接走内存本地回环（lo），数据包根本不会从物理网口和 DAC 跳线发出去** ，导致测试结果完全失真。

假设在同一台宿主机上直接给两个网口配同网段 IP:

- **enp5s0f0np0** : ``192.168.100.1/24``
- **enp5s0f1np1** : ``192.168.100.2/24``

当执行 ping 192.168.100.2 或跑 ib_write_bw 时，Linux 内核在查路由表（local 路由表优先级最高）时会发现：192.168.100.2 属于本机自己的 IP。

于是内核会直接把数据包丢给内部虚拟的 lo（Loopback）接口在内存里转一圈返回。哪怕此时把 25G DAC 跳线拔掉，测试依然能通且速度极快——这样根本测不出新买的二手网卡光口、收发器和 DAC 线缆是否完好。

通过Network Namespace隔离网卡
-------------------------------

- 创建隔离命名空间 ns1 并移入第二个网口

.. literalinclude:: test_connectx_4_lx/ip_netns
   :caption: 创建隔离命名空间 ns1，并移入 enp5s0f1np1

此时在Host物理主机上执行 ``ip link show`` 就会发现神奇的现象，刚才在物理主机上的 ``enp5s0f1np1`` 消失了，只剩下 ``enp5s0f0np0``

那么，怎么能够看到消失的 ``enp5s0f1np1`` 呢？

有点类似 :ref:`docker` 或者 :ref:`podman` 这样的容器，你需要采用 ``ip`` 命令的子命令 ``netns exec ns1`` 进入到Network Namespace ``ns1`` 才能使用 ``ip link`` 或者 ``ip addr`` 看到这块消失的 ``enp5s0f1np1`` :

.. literalinclude:: test_connectx_4_lx/ip_netns_exec
   :caption: 进入 ``ns1`` 独立的Network Namespace才能查看到在这个ns中的网卡

输出显示出消失的网卡

.. literalinclude:: test_connectx_4_lx/ip_netns_exec_output
   :caption: 进入 ``ns1`` 独立的Network Namespace才能查看到 enp5s0f1np1
   :emphasize-lines: 3

- 配置两侧 IP 和 9000 巨型帧（MTU）

.. literalinclude:: test_connectx_4_lx/ip_addr
   :caption: 配置IP和巨帧

注意，这里配置 ``enp5s0f1np1`` 也是需要进入 ``ns1`` Network Namespace

- 在检查了 ``ping -c 192.168.100.2`` 验证网络已经通常，就可以开始进行性能测试：

.. literalinclude:: test_connectx_4_lx/ib_write_bw
   :caption: 测试网络性能

输出显示性能并不理想:

.. literalinclude:: test_connectx_4_lx/ib_write_bw_output
   :caption: 测试网络性能性能不佳
   :emphasize-lines: 24,25

这里看到速率 ``5.40 Gb/s`` 甚至连 10GbE 也没有达到

- 尝试将cpu频率拉到最高并支持4 个并发 Queue Pair:

.. literalinclude:: test_connectx_4_lx/ib_write_bw_q4
   :caption: 提高主机CPU频率并开启4个队列测试

这次显示只有轻微提高到 6.54Gb/s

.. literalinclude:: test_connectx_4_lx/ib_write_bw_q4_output
   :caption: 提高主机CPU频率并开启4个队列测试
   :emphasize-lines: 36

依然不理想，看来有其他瓶颈:
