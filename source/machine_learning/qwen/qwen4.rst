.. _qwen4:

=============
Qwen4
=============

Qwen 4 系列（继 ``Qwen3.8-Flash-Next`` 架构预览之后，于 2026 年 11 月中旬推出旗舰 ``Qwen4-Max`` ，并在 12 月初正式发布首批开源模型 ``Qwen4-35B-A3B`` ）在注意力机制、稀疏 MoE 与缓存/状态分离上做了大幅重构。

Qwen 4 核心技术
================

- 混合注意力架构: ``Gated DeltaNet`` + ``Qwen Sparse Attention (QSA)``

传统全注意力(Full Attention)的KV Cache会随着上下文长度线性膨胀，长上下文下显存和带宽压力极大。Qwen 4延续并固化了 ``Qwen3.8-Flash-Next`` 的混合层设计:

  - 多数层采用 ``Gated DeltaNet`` (线性/状态空间式注意力): 每处理一个token更新固定大小的循环状态(Recurrent State)， **状态体积不随上下文长度线性增长** ，显著压低长窗口下的KV显存占用。
  - 少数层采用 ``Qwen Sparse Attention(QSA)`` : 保留全局回溯能力，但通过小型索引器(Indexer，例如按照token分组聚合key)只挑选最相关的局部/历史位置读取少量KV行，而不是每一步都全量扫描整个历史KV Cache。

- 稀疏MoE + 层间N-gram嵌入(PLE) + MTP投机解码

  - 极低激活比(Sparse MoE): 例如 ``Qwen4-35B-A3B`` 总参数约35B(含约20.5B Per-Layer N-gram Embedding/PLE参数，总计约56B级)，但每个token仅激活约3.8B主干参数(256路由专家)；旗舰 ``Qwen4-Max`` 高达2.4T总参数，每个token仅激活约71B。
  - PLE(Per-Layer N-gram Embedding)与外挂卸载: 层间N-gram词表体积较大，但在推理引擎(如 :ref:`vllm` )中支持将N-gram Embedding卸载到主机CPU内存( ``cpu_offload`` )，节省宝贵的GPU显存
  - MTP(Multi-Token Prediction): 内置多Token预测草稿头，单步克并行草拟多个候选token再由主干校验，在算力富余或低并发场景下能明显提升解码吞吐。

- "分离缓存"与分级卸载(KV Cache Offloading/Disaggregation)

现代推理引擎( :ref:`vllm` ``OffloadingConnector`` )

参考
======

- gemini
