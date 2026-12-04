.. _forgejo_in_podman:

========================
在podman中运行forgejo
========================

除了 :ref:`forgejo_deploy_plan` ，我还设想并在本地笔记本上运行forgejo容器，目标是:

- 不依赖任何网络，在本地开发环境构建一个简单的CI/CD闭环
- 当完成本地开发 :ref:`clang` / :ref:`golang` / :ref:`rust` 等程序之后，通过推送到一个轻量级的CI/CD来实现一个快速的本地容器化部署

我的初步想法是forgejo能够用非常小的资源消耗来实现一个完全自动的部署，并且Host主机可以任意切换平台(Linux/macOS/FreeBSD)。

.. note::

   本文实践在一个古老的 :ref:`alpine_install_mba11_late_2010` ，以验证用非常低的硬件环境来实现CI/CD，验证Forgejo的硬件适配性。

Forgejo官方提供了 :ref:`docker` 容器镜像以及一些容器化工具，我采用 :ref:`alpine_podman` 运行容器。

Docker compose配置
====================

- ``docker-compose.yaml`` 配置如下:

.. literalinclude:: forgejo_in_podman/docker-compose.yaml
   :language: yaml
   :caption: ``docker-compose.yaml``

- 执行启动:

.. literalinclude:: forgejo_in_podman/up
   :caption: 启动容器

参考
======

- `Forgejo docs: Installation with Docker <https://forgejo.org/docs/latest/admin/installation/docker/>`_
