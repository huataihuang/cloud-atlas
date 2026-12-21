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
   :caption: 网卡和RDMA设备正常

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

性能测试
==========

初期测试性能不及预期
----------------------

- 在检查了 ``ping -c 192.168.100.2`` 验证网络已经通常，就可以开始进行性能测试：

.. literalinclude:: test_connectx_4_lx/ib_write_bw
   :caption: 测试网络性能

输出显示性能并不理想:

.. literalinclude:: test_connectx_4_lx/ib_write_bw_output
   :caption: 测试网络性能性能不佳
   :emphasize-lines: 24,25

这里看到速率 ``5.40 Gb/s`` 甚至连 10GbE 也没有达到

CPU满速和4并发Queueu Pair
---------------------------

- 尝试将cpu频率拉到最高并支持4 个并发 Queue Pair:

.. literalinclude:: test_connectx_4_lx/ib_write_bw_q4
   :caption: 提高主机CPU频率并开启4个队列测试

这次显示只有轻微提高到 6.54Gb/s

.. literalinclude:: test_connectx_4_lx/ib_write_bw_q4_output
   :caption: 提高主机CPU频率并开启4个队列测试
   :emphasize-lines: 36

依然不理想，看来有其他瓶颈

初步分析
----------

由于我的 :ref:`intel_c246` 的 :ref:`nasse_c246` 提供了2个 m.2 接口，我在其中一个m.2接口上使用Qculink转接卡来使用ConnectX-4 Lx，这样可能存在如下限制:

- 很多主板的Qculink或芯片组(PCH)PCIe通道在BIOS初始化时，会默认把设备 ``DevCtl`` 里的 ``MaxReadReq`` (最大读请求字节数)设置为最小值 **128 bytes** (正常服务器/满速主板应为 512 或 4096 bytes)

  - ``ib_write_bw`` 每次发包都要网卡通过 PCIe DMA Read 从主机内存抓取数据
  - 如果 ``MaxReadReq=128 bytes`` ，网卡每读取 128字节就必须发起一次PCIe读请求并等待响应，协议包头和往返延迟会把PCIe 3.0x4的有效单项吞吐卡死在 ``6~7 Gbps``

- (较低可能)网口协商问题: 使用的是 25G DAC 跳线，但某些版本的 ConnectX-4 Lx 固件或线缆 EEPROM 默认自协商在了 10GbE

  - 如果是 10GbE 物理链路，在叠加网卡通过一个Qculink(PCIe 3.0 x4)同时进行满载双向DMA读写(Port 0读内存+Port 1写内存)，芯片组(PCU)转发延迟叠加后就很容易卡在6.5 Gbps左右

- (可能)Qculink物理信号误码引发PCIe链路重传(Replay): Oculink 排线或转接卡如果存在轻微接触不良或信号衰减，PCIe 硬件会自动触发链路层纠错重传（Replay Timer Timeout / Bad TLP），此时 LnkSta 依然显示 8GT/s, Width x4，但实际有效带宽会大幅打折。

排查
-----

- 查看网口实际线上速率(确认是 25000Mb/s 还是 10000Mb/s):

.. literalinclude:: test_connectx_4_lx/ethtool
   :caption: 检查网口协商速率

可以看到输出显示协商速率是正确的 25 Gbps:

.. literalinclude:: test_connectx_4_lx/ethtool_output
   :caption: 网口协商速率是正确的

- 检查 PCIe MaxReadReq 大小与 PCIe 链路错误/重传计数（重点看 MaxReadReq 和 CorrErr）

.. literalinclude:: test_connectx_4_lx/lspci_maxreadreq
   :caption: 检查 PCIe MaxReadReq 大小 与 PCIe 链路错误/重传计数

输出显示

.. literalinclude:: test_connectx_4_lx/lspci_maxreadreq_output
   :caption: 检查 PCIe MaxReadReq 显示 网卡向主机内存发起DMA读取，单次最多向内存索取512字节数据

这里的输出信息解释如下:

- DevCap 与 DevCtl 的区别:

  - DevCap（Device Capabilities，设备能力寄存器 — 只读）: 代表这块 ConnectX-4 Lx 网卡芯片出厂时硬件最高支持的能力上限。例如 ``MaxPayload 512 bytes`` 说明网卡硬件本身最大支持 512 字节的 PCIe 载荷。
  - DevCtl（Device Control，设备控制寄存器 — 可读写）：代表主板 BIOS 和操作系统在启动初始化时，结合整条 PCIe 链路（CPU/芯片组 Root Port + Oculink 转接 + 网卡）的共同上限后，最终协商生效的实际运行参数。

- MaxPayload（MPS）与 MaxReadReq（MRRS）:

  - MaxPayload 256 bytes（Maximum Payload Size，最大有效载荷）: 网卡向主机内存发起 **DMA 写入（Memory Write）** 时，单个 PCIe 事务层数据包（TLP）最多携带 256 字节有效数据。这是主流桌面/消费级主板芯片组（PCH）的典型上限（服务器主板通常为 512 字节）。
  - MaxReadReq 512 bytes（Maximum Read Request Size，最大读请求）：网卡向主机内存发起 **DMA 读取（Memory Read）** 时，单次请求最多向内存索取 512 字节数据。虽然没有被压到极端的 128 字节，但在 25Gbps 高吞吐下，512 字节依然偏小（可以通过软件调大到 4096 bytes 来进一步减少 PCIe 请求往返开销）。

- UESta 与 CESta（PCIe 链路错误状态）:

  - UESta（Uncorrectable Error Status，不可纠正错误状态）：如 DLP（数据链路层协议错误）、TLP（畸形包）、CmpltTO（完成超时）等。所有项后面都是 -（减号），说明没有任何致命总线错误。
  - CESta（Correctable Error Status，可纠正错误状态）：如 RxErr（物理层接收误码）、BadTLP / BadDLLP（校验失败触发重传）、Timeout（重传定时器超时）等。所有项后面也全都是 -（减号），这说明 Oculink 排线和转接卡信号质量非常好，没有发生重传降速。

 带宽只有 6.54 Gb/s 原因分析
--------------------------------

- **默认 MaxReadReq 只有 512 bytes + MaxPayload 只有 256 bytes** 加上 Oculink 挂在主板南桥芯片组（PCH）下，CPU 根复合体（Root Complex）的读写延迟较高。
- **默认 TX depth 只有 128** : 在 ``ib_write_bw`` 中，默认每个 QP 的发送队列深度（ ``-t`` ）只有 ``128`` ，无法掩盖 PCH/Oculink 带来的高 PCIe 往返延迟（RTT）。
- 调大 MaxReadReq 到 4096 bytes + 增加队列深度（-t 512） 就能直接突破这个延迟墙。

调整
======

- 用 setpci 在线将网卡两个端口的 MaxReadReq 调大到 ``4096 bytes`` :

.. literalinclude:: test_connectx_4_lx/setpci
   :caption: 将ConnectX-4 Lx的两个PCIe功能的MaxReadReq设置为 ``4096 bytes`` (代码 5xxx)

然后检查验证是否 ``MaxReadReq`` 调整为 ``4096 bytes`` :

.. literalinclude:: test_connectx_4_lx/lspci_maxpayload
   :caption: 检查调整后 ``MaxReadReq`` 是否是 ``4096 bytes``

验证无误:

.. literalinclude:: test_connectx_4_lx/lspci_maxpayload_output
   :caption: 确认 ``MaxReadReq`` 是 ``4096 bytes``
   :emphasize-lines: 2

为什么只能调整 ``MaxReadReq``
-------------------------------

前面通过检查设备的 ``DevCtl`` 可以看到 **默认** ``MaxPayload`` 是 ``256 bytes`` / ``MaxReadReq`` 是 ``512 bytes`` ，那么为何只能调整 ``MaxReadReq`` 而不能调整 ``MaxPayload`` 呢？

- **MaxPayload（最大有效载荷）是全链路强制对齐的物理限制** :

  - 在 PCIe 协议中，上游 Root Port（主板根端口/南桥桥接器）和下游 Endpoint（网卡）的 **MaxPayload 必须严格一致** 。
  - 主流消费级平台(Intel 桌面/移动端芯片组、AMD AM4/AM5 芯片组)的芯片组 ``PCIe 控制器`` (也就是 Oculink 挂载的位置)本身硬件 ``DevCap`` 上限就是 ``256 bytes`` (甚至部分老芯片组只有 128 bytes)。
  - 如果强行用 ``setpci`` 把网卡的 ``MaxPayload`` 改成 ``512 bytes`` ，而上游 ``Root Port`` 依然是 ``256 bytes`` ，一旦网卡发出超过 256 字节的写包(TLP)，上游桥接器会直接判定为 ``MalfTLP`` (畸形数据包)并触发总线错误丢包。

- **MaxReadReq(最大读请求)是"软件/驱动层面的分块策略"**

  - 即使 MaxPayload 只有 256 bytes，当网卡设置 ``MaxReadReq = 4096 bytes`` 时，它只管向内存发 1 个 4096 字节的读请求， **主板内存控制器在返回数据时，会自动在底层把这 4096 字节拆分成 16 个 256 字节的连续完成包（Completion TLP）流水线发回** ，无需网卡反复发起请求并苦等往返延迟。因此修改 MaxReadReq 完全安全且立竿见影。

查看上游 **Root Port** 的 ``MaxPayload`` 上限
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

- 查看 PCIe 树状拓扑，找到 ``05:00.0`` 的上级桥接器编号

.. literalinclude:: test_connectx_4_lx/lspci_tv
   :caption: 查看PCIe树状拓扑

输出可以看到 Mellanox ConnectX-4 Lx 是连接在 ``00:1b.4`` 地址:

.. literalinclude:: test_connectx_4_lx/lspci_tv_output
   :caption: 查看PCIe树状拓扑可以看到 Mellanox ConnectX-4 Lx挂在Intel C246 芯片组（PCH）PCIe Root Port 端口
   :emphasize-lines: 12,13

说明:

  - ``00:1b.4`` : 挂在总线 00 下的 Intel C246 芯片组（PCH）PCIe Root Port 端口。
  - ``-[05]-`` : 由该端口引出的 **Bus 05** 子总线。
  - ``00.0 / 00.1`` : 挂载在 Bus 05 下的网卡两个端口（即 ``05:00.0`` 和 ``05:00.1`` ）。

- 所以对应检查 **PCIe Bridge** 上级桥接器的硬件能力上线 ``DevCap`` 命令如下:

.. literalinclude:: test_connectx_4_lx/lscpi_pcie_bridge
   :caption: 检查PCIe Bridge的DevCap(硬件能力)

输出显示Mellanox ConnectX-4 Lx连接的PCIe Bridge的硬件限制(DevCap)就是 ``256 bytes``

.. literalinclude:: test_connectx_4_lx/lscpi_pcie_bridge_output
   :caption: 检查PCIe Bridge的DevCap(硬件能力)可以看到硬件限制了 ``MaxPayload`` 是 ``256 bytes``

连接在PCIe Bridge上 ``MaxReadReq`` 调整 ``4096 bytes`` 测试
=============================================================

既然已经完成了 ``MaxReadReq`` 修改为 ``4096 bytes`` ，现在就可以再次测试，并且测试 **增大测试队列深度** ( ``-t 512`` ):

.. literalinclude:: test_connectx_4_lx/ib_write_bw_t_512
   :caption: 增大测试队列深度（-t 512）重跑 ib_write_bw

测试结果"出乎意料"，完全没有变化:

.. literalinclude:: test_connectx_4_lx/ib_write_bw_t_512_output
   :caption: 增大测试队列深度（-t 512）重跑 ib_write_bw，结果没有变化
   :emphasize-lines: 36

是什么地方搞错了呢？

因为测试结果显示峰值带宽 ``BW peak[Gb/sec]`` 显示是 ``6.58 Gb/s`` ，非常接近于 **PCIe 3.0 x1 的实际有效吞吐上限** : PCIe 3.0单通道理论速率 ``8 GT/s`` ≈ 985 MB/s，扣除 128b/130b 编码和 TLP 包头开销后，实测极限就是 **800 ~ 850 MB/s，即 6.4 ~ 6.8 Gbps** 。

那么，是不是上游根端口 ``00:1b.4`` 实际只分诶了 ``Width x1`` 呢？ (例如，上游根端口 ``00:1b.4`` 可能因为主板 BIOS 的 HSIO 通道复用限制，如某些 SATA 口、或者其他 4 个 I226-V 网口占用了 PCH 通道，导致 1b.4 控制器组被拆分成 ``x1+x1+x1+x1`` )

- 检查一下 00:1b.4 的 ``LnkSta`` :

.. literalinclude:: test_connectx_4_lx/lspic_lnksta
   :caption: 检查 PCIe Bridge 的实际 ``LnkSta``

输出显示完全正常，即单通道(Lane)是 ``8GT/s`` (符合PCIe 3.0规范)，带宽是 ``x4`` ，即总共 ``32GT/s`` :

.. literalinclude:: test_connectx_4_lx/lspic_lnksta_output
   :caption: 输出显示 PCIe Bridge 的带宽正常是 PCIe 3.0 x4
   :emphasize-lines: 2

既然PCIe Bridge物理带宽没有问题 ``PCIe 3.0 x4`` ，现在就怀疑数据链路: 同一张双口网卡的 Port 0 和 Port 1 在同一时间满载收发时，数据要经过 ``内存 -> DMI 3.0 -> C246 PCH -> 00:1b.4 -> Oculink -> 网卡`` 然后再原路反向走一遍:

如果主板开启了 Intel ``VT-d`` ( :ref:`iommu` ) 且默认工作在 **严格翻译模式** ，而不是 ``iommu=pt`` 直通模式，那么 **PCH 下的高频 DMA 读写会触发严重的 IOTLB 缓存未命中** ，从而导致吞吐被压死在 6.5 Gbps 左右。

.. note::

   如果不使用 :ref:`kvm` 虚拟化，那么直接在BIOS中关闭 :ref:`intel_vt` (即 :ref:`iommu` )，实际上也能 **彻底绕开硬件 IOMMU 地址翻译和 IOTLB 缓存未命中的开销** ，效果与设置 ``iommu=pt`` 类似，甚至更直接: 因为芯片组的 DMA 重映射单元（DMAR）在硬件层面被完全禁用，PCIe 设备直接访问物理内存地址。

   不过，我的模拟云计算目标是构建虚拟机环境来 Passthrough Mellanox ConnectX-4 Lx 的双网口和2个GPU来模拟分布式 :ref:`vllm` ，所以还是通过设置 ``iommu=pt`` 来解决这个问题。

- 参考 :ref:`iommu_grub_config`

.. literalinclude:: ../../kvm/iommu/iommu_grub_config/grub
   :caption: 修订 ``/etc/default/grub`` 添加 IOMMU 配置

更新Grub并重启:

.. literalinclude:: ../../kvm/iommu/iommu_grub_config/update-grub
   :caption: 更新grub

开启了 ``iommu=pt`` 后测试
----------------------------

重启系统后，先测试 ``cpu频率拉到最高并支持4 个并发 Queue Pair`` (之前测试结果是 ``6.54 Gb/s`` )

.. literalinclude:: test_connectx_4_lx/ib_write_bw_q4
   :caption: 提高主机CPU频率并开启4个队列测试

**AMAZING** 这次吞吐速率显示达到了 ``24 Gb/s`` ， **差不多是没有开启 iommu=pt 的4倍**

.. literalinclude:: test_connectx_4_lx/ib_write_bw_q4_iommu_pt
   :caption: 开启了 ``iommu=pt`` 之后，网络速度大约是未开启前4倍
   :emphasize-lines: 36

**关键点就是 iommu=pt 设置，也就是BIOS开启了Intel VT支持之后，不管有没有实际使用虚拟化，都必须设置这个参数，否则会导致DMA性能大降!!!**

补充测试了一下 PCIe Bridge上 MaxReadReq 调整 4096 bytes 测试，对比性能提升微乎其微:

.. literalinclude:: test_connectx_4_lx/setpci
   :caption: 将ConnectX-4 Lx的两个PCIe功能的MaxReadReq设置为 ``4096 bytes`` (代码 5xxx)

测试 增大测试队列深度 ( ``-t 512`` ):

.. literalinclude:: test_connectx_4_lx/ib_write_bw_t_512
   :caption: 增大测试队列深度（-t 512）重跑 ib_write_bw

结果几乎没有变化，也就是证明关键是 ``iommu=pt`` ，而调整 ``MaxReadReq`` 效果微弱:

.. literalinclude:: test_connectx_4_lx/ib_write_bw_q4_iommu_pt_t_512
   :caption: 增大测试队列深度（-t 512）就无变化
   :emphasize-lines: 36

总结
========

经过一番折腾，得出的结论是:

如果主机启用了 :ref:`intel_vt` 技术，即BIOS开启了 :ref:`iommu` 支持，则必须在Linux内核配置 ``iommu=pt`` 。这个内核配置非常重要，无论是否使用虚拟机，都会影响DMA性能!!!
