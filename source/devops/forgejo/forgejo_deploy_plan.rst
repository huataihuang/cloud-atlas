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

标准 GitOps / CI/CD 流水线闭环
===============================

开发环境采用 :ref:`macos_studio_202612` 精简化 :ref:`mise_macos_dev` :

- **本地开发与静态检查** : 在 :ref:`mbp15_late_2013` 采用 :ref:`nvim` + :ref:`mise` 环境完成代码开发、单元测试和格式化(如 ``cargo test`` 、 ``go test`` 、 ``pytest`` )
- **推送触发** : 执行 ``git push`` 推送代码或打 ``Tag`` 到 Forgejo 仓库
- **CI 构建与镜像发布** : ``Forgejo Runner`` 在 Linux 服务器上拉起多阶段构建( ``Multi-stage Containerfile`` )，编译出纯静态或精简的生产镜像，推送到内置的 ``Forgejo Packages`` (OCI 镜像仓库)
- **CD 自动化部署** : 开发分支（ ``dev`` / ``main`` ）自动部署到测试环境（ ``Staging`` ），语义化版本标签（ ``v*.*.*`` ）触发生产环境（ ``Production`` ）更新，完整复刻标准互联网发布流程。
