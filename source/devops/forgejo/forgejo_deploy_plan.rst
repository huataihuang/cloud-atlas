.. _forgejo_deploy_plan:

===========================
Forgejo部署规划
===========================

双节点Forgejo
================

在我的Cloud Atlas实践中，考虑采用两个不同的部署Forgejo架构

- 内部Homelab:

  - 使用 :ref:`incus` 运行 :ref:`debian` 容器，负责局域网内部源、容器镜像发布以及面向 :ref:`kubernetes` 集群采用 :ref:`argo-cd` 实现GitOps
  - Forgejo Actions 构建推送镜像 -> 更新 GitOps 清单仓库 -> Argo CD 监听变更并滚动升级 K8s 工作负载

- 外部阿里云:

  - 使用 :ref:`freebsd` 运行对外公开的Git门户和发布节点，实现Cloud Atlas文档自动构建和发布，以及我自己的一些开源项目托管和Release打包

.. csv-table:: Forgejo双节点架构与分工规划
   :file: forgejo_deploy_plan/forgejo_plan.csv
   :widths: 10,45,45
   :header-rows: 1
