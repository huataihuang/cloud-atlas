.. _macos_studio_202612:

===========================
macOS工作室(2026年12月)
===========================

2026年12月，我重新开始规划在3台主机上部署分布式 :ref:`gpudirect_rdma` 基础上的 :ref:`vllm` 以及重构 :ref:`ceph` 集群模拟，需要凑出足够的 :ref:`kioxia_exceria_g2` 。借此机会，重新参考 :ref:`macos_studio` 梳理一下精简的开发环境:

:ref:`mbp15_late_2013` 硬件确实太陈旧了，虽然通过 :ref:`oclp_macos` 能够运行其一个接近现代的macOS系统，但是如果在这台古老的笔记本上运行 :ref:`macos_podman` 或者 :ref:`colima` 本质上都是运行基于 :ref:`lima` 的虚拟机，资源消耗虽然可控，但是对孱弱的十三年前的古早硬件，还是觉得过于沉重。

我之前考虑过 :ref:`macos_studio_as_chromebook` 的思路可以借鉴，加上半年前 :ref:`macos_studio` 的软件设置方案，我精简掉在本机运行基于Linux虚拟机的容器开发方案，改为将所有容器部署都标准化为提交 :ref:`forgejo` 仓库，通过CI/CD自动化测试和部署 :ref:`kubernetes` 发布。

这样，本地macOS坚守精简化开发环境，把所有重负载的编译、容器(虚拟化)全部由服务器集群来完成，尽可能模拟互联网公司的规模化集群化运行。

本地部署
===========

- 采用 :ref:`mise` 构建本地开发环境(完全摈弃 :ref:`homebrew` 繁重的安装和编译压力)，日常开发在本地 macOS 中完成
- 项目采用Dockerfile封装，通过 :ref:`git` 提交到 :ref:`forgejo` 中触发自动化 :ref:`linux` 测试环境部署 

  - 采用自动测试工具进行代码覆盖测试
  - 通过测试后采用 :ref:`argo` 自动部署到生产环境

其他
=======

补充一些工具:

- :ref:`mpv_mbp15_late_2013`
- :ref:`macos_cog_music_player`
