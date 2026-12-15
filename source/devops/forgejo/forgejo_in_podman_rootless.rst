.. _forgejo_in_podman_rootless:

===========================================
在podman的rootlesss模式容器中运行forgejo
===========================================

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

.. literalinclude:: forgejo_in_podman_rootless/docker-compose.yaml
   :language: yaml
   :caption: ``docker-compose.yaml``
   :emphasize-lines: 9,10,17

注意，我是在 :ref:`podman` 的Rootless模式运行Forgejo容器，所以上述配置中:

  - 镜像使用 ``forgejo:17-rootless``
  - 卷映射到容器内部的 ``/var/lib/gitea`` 是因为我在后续的初始化页面中发现，默认配置的:

    - :ref:`sqlite` 数据库位于 ``/var/lib/gitea/data/gitea.db``
    - :ref:`git` 仓库根目录位于 ``/var/lib/gitea/git/repositories``
    - :ref:`git-lfs` 根目录位于 ``/var/lib/gitea/git/lfs``

  - 由于在Host主机上使用了uid是 ``1000`` 的 ``admin`` 账号来执行 ``rootless`` 模式的容器，所以目录 ``/home/admin/docs/podman/forgejo`` 用于容器内部的目录映射时，需要允许容器内进程也对应为 ``1000`` 来运行才能创建目录和写数据(注意配置中采用了 ``userns_mode: "keep-id"`` 和 ``user: "1000:1000"``

  - HTTP监听端口 ``3000``
  - SSH服务器端口 ``2222``

- 执行启动:

.. literalinclude:: forgejo_in_podman_rootless/up
   :caption: 启动容器

初始化设置
=============

使用浏览器访问 http://127.0.0.1:3000 ，Forgejo会提供一个初始化设置页面

- 对于 :ref:`alpine_linux` 系统客户端如果使用 :ref:`luakit` 访问，会提示一个 ``language tag`` 错误:

.. literalinclude:: forgejo_in_podman_rootless/invalid_language_tag
   :caption: :ref:`alpine_locale` 默认 ``LC_ALL=C`` 导致 :ref:`javascript` 提示错误

通过 ``~/.profile`` 配置:

.. literalinclude:: ../../linux/alpine_linux/alpine_init/locale_profile
   :caption: 通过环境 ``~/.profile`` 设置 ``LANG`` 和 ``LC_ALL``

- 初始化配置选项会写入 ``/var/lib/gitea/custom/conf/app.ini``

  - 为了方便注册一个系统管理员(admin)，所以初始配置先允许用户自己注册
  - 在Forgejo中， **第一个注册的用户会自动成为管理员(admin)** (注册并登录后，查看右上角头像下拉菜单，如果能看到 Site Administration（管理后台），说明该账号已自动获得管理员权限。)

- 在完成首个用户注册之后，对于自己独立使用的网站，可以关闭注册功能: 修改 ``/var/lib/gitea/custom/conf/app.ini`` 配置:

.. literalinclude:: forgejo_in_podman_rootless/app_disable_registration.ini
   :caption: 关闭注册

然后重启Forge

参考
======

- `Forgejo docs: Installation with Docker <https://forgejo.org/docs/latest/admin/installation/docker/>`_
