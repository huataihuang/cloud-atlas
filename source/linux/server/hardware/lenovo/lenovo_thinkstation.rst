.. _lenovo_thinkstation:

==========================
联想Lenovo ThinkStation
==========================

.. note::

   本文是我调研和思考组建 :ref:`3d_printing_lab_rax` 的选项，但是我实际最终没有购买，仅作参考。

   我现在选择 :ref:`hp_z8_g4` 通过 **一台工作站** 来实现 ``完全虚拟化/容器化`` 模拟集群。

联想Lenovo ThinkStation系列是非常紧凑的桌面型服务器，其中 **1L 体积的 Tiny 系列 和 3.9L 体积的 Ultra 系列** （宽或深正好适配 10 英寸机架 :ref:`3d_printing_lab_rax` 内部约 222mm~250mm 的空间限制）

.. csv-table:: 联想Lenovo ThinkStation系列对比
   :file: lenovo_thinkstation/thinkstation.csv
   :widths: 10,30,30,30
   :header-rows: 1

.. note::

   我关注 P3 Tiny 主要考虑到能够通过廉价二手设备组装集群，不过很不幸，当前内存价格太贵，实际组装成本可能难以承受。目前放弃!

.. _lenovo_thinkstation_p3_tiny:

ThinkStation P3 Tiny
======================

.. figure:: ../../../../_static/linux/server/hardware/lenovo/thinkstation_pe.avif

   号称 "全球最小的工作站" ThinkStation P3 Tiny Gen 2 (Intel)

1L 超紧凑企业级迷你工作站: 约 1L（179 × 182.9 × 37 mm），最大配置约 1.4 kg，支持 VESA 挂载、免工具拆盖与内存/存储扩展。

联想 ThinkStation P3 Tiny 目前有两代:

- P3 Tiny(一代):

  - 可选第 13/14 代 Intel Core（如 i5-13400T、i7-14700、i9）、DDR5 内存、双 M.2 NVMe、NVIDIA T400 / T1000 等专业卡，最多支持 6 屏输出。

- P3 Tiny Gen 2:

  - 转向 Intel Core Ultra（Series 2，如 Ultra 5 225/235 到 Ultra 9 285）、DDR5 内存、PCIe 5.0 x4 NVMe 支持、Wi-Fi 7（BE200）与蓝牙 5.4，并可选 NVIDIA RTX A1000 8GB 等配置。

联想 ThinkStation P3 Tiny 优缺点:

- 优势：

  - ISV 认证（CAD/BIM/工程软件）、ThinkShield/vPro 企业管理、多屏输出能力强、Linux/Ubuntu 兼容性较好。
  - 体积小巧，一代产品在淘宝、闲鱼上价格低廉，适合堆叠组装HomeLab :ref:`3d_printing_lab_rax` 集群

- 缺点:

  - GPU 扩展受限：独显走定制/专有接口形态，后期不能像塔式机那样随便换卡。
  - 散热与噪音：高负载或配高功耗 CPU/独显时风扇声较明显（实测满载可达约 65 dB 级别），若做静音节点或长期满载，优先考虑带 T 的低功耗型号或合理设功耗墙。
  - 本地 AI 推理上限：受限于小卡显存与功耗，适合轻量推理与编解码，跑大模型仍需依赖更大显存平台。

ThinkStation 迷你工作站
=========================

在二手市场和现役产品线中，ThinkStation 迷你工作站（尤其是集群党最关注的 Tiny 与 Ultra）经历了架构演进:

- 老一代经典（P320 / P330 / P340 Tiny）

  - 平台：Intel 7~10 代酷睿 / Xeon E 系列。
  - 特点：价格极其便宜， **P330 Tiny（8/9代）和 P340 Tiny（10代）依然是 Homelab 性价比极高的 K3s/Proxmox 节点。**
  - 局限：仅支持 DDR4 内存，PCIe 3.0 带宽，部分机型缺乏原生的 2.5GbE/万兆扩展能力。

- 过渡与爆发期（P350 / P360 Tiny 与 P360 Ultra）

  - 平台：Intel 11 代（P350）与 12 代（P360，开始引入大小核架构）。
  - 里程碑：P360 Ultra 首次打破了 1L 机器的散热和供电瓶颈，在 3.9L 体积内塞入了双风扇、全高半长/双槽专业显卡以及原生 2.5GbE + 1GbE 双网口。

- 现役主流与最新代（P3 Tiny Gen 1 / Gen 2）

  - P3 Tiny Gen 1：升级到 13/14 代酷睿，DDR5 内存，双 M.2 PCIe 4.0。
  - P3 Tiny Gen 2 (2025/2026 最新)：搭载 Intel Core Ultra (Series 2, 如 Ultra 5/7/9 200 系列)，最高支持 128GB DDR5-6400 CSODIMM/ECC 内存、PCIe 5.0 SSD，且集成 NPU 与最高 NVIDIA RTX A1000 (8GB) 独显。

性价比选型思路
================

- 最值得玩的特性：隐藏的 PCIe 插槽（万兆网卡 / AI 卡）

  - 与普通消费级迷你主机（ThinkCentre M720q/M920q 同模具）一脉相承，P330/P340/P350/P360/P3 Tiny 主板内部都有一个 PCIe x8/x4 槽位（需配合专用转接卡 Riser Card）。
  - 这意味着可以不插亮机显卡，而是插一张 :ref:`connectx_4_lx.rst` （双口 25GbE SFP28）或 Intel X710/I350 多网口卡，将 3~4 台 Tiny 组成高速 RoCEv2/ :ref:`ceph` 或 :ref:`kubernetes` 节点；或者直接插一张 NVIDIA RTX A400/A1000 做轻量推理节点。

- 性价比选型思路:

  - 如果只是用来跑 K3s、Incus、Forgejo CI/CD 或基础控制面节点，二手市场的 P330 / P340 Tiny（或同模具的 ThinkCentre M920x/M90q，只要带 PCIe 槽）性价比远高于新款 P3 Tiny Gen 2
  - 如果需要 DDR5 大内存、ECC 纠错或较新的核显/NPU，则可以关注 P3 Tiny Gen 1/Gen 2。

参考
======

- gemini
- `知乎: ThinkStation P3 Tiny Workstation 小机机体验 <https://zhuanlan.zhihu.com/p/661359408>`_ 答主给出了拆机的很多视角照片
- `联想ThinkStation P3 Tiny Gen 2评测：一款可以放置在任何地方的工作站 <https://www.storagereview.com/zh-CN/review/lenovo-thinkstation-p3-tiny-gen-2-review-a-workstation-that-fits-anywhere>`_ 评测方废除了详细的参数和测试表格
