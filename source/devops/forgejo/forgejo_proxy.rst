.. _forgejo_proxy:

===================
Forgejo代理配置
===================

在 :ref:`migrate_github_to_forgejo` 会遇到防火长城对数据同步的干扰，所以需要构建一个基于 :ref:`shadowsocks` 的VPN代理( :ref:`sing-box` 可以快速启动客户端设置)。

在 :ref:`forgejo_in_podman_rootless` 启动的容器， ``127.0.0.1`` 指的是容器自身而不是 :ref:`alpine_linux` 宿主机。这里可以使用 :ref:`podman` 默认提供的 ``host.containers.internal`` 来指向宿主机。

.. note::

   必须确保宿主机上代理服务开启了 **允许局域网连接** 监听 ``0.0.0.0`` ，否则只会监听 ``127.0.0.1`` 并拒绝来自容器网段的连接。

方案一: ``docker-compose.yaml`` 中配置代理环境变量
=====================================================

直接在 ``services.server.environment`` 添加标准代理环境变量，Forgejo内部的Go HTTP客户端和底层调用的 :ref:`git` 命令都会自动识别:

.. literalinclude:: forgejo_proxy/docker-compose.yaml
   :caption: 设置全局代理环境变量，直接配置 ``docker-compose.yaml``

.. note::

   如果代理是 ``socks5`` ，则将上述配置协议头改为 ``socks5h://host.containers.internal:1082``

方案二: 仅在 ``app.ini`` 中配置应用级代理
===========================================

.. note::

   我采用这个方法

如果不希望容器内所有进程都走代理，只想让 Forgejo 的迁移和镜像同步功能使用代理，可以编辑 ``app.ini`` (对于 :ref:`forgejo_in_podman_rootless` 案例，位于 ``/home/admin/docs/podman/forgejo/custom/conf/app.ini`` )

.. literalinclude:: forgejo_proxy/app.ini
   :caption: 配置Forgejo应用使用代理

然后重启 :ref:`forgejo_in_podman_rootless` 的容器

观察 :ref:`migrate_github_to_forgejo` 同步数据时容器 ``forgejo`` 的日志: ``podman logs -f forgejo`` ，以及同步时是否出现报错

通过代理同步连接reset
------------------------

我在执行 :ref:`migrate_github_to_forgejo` 时，由于仓库较大，同步时通过代理出现报错:

.. literalinclude:: forgejo_proxy/reset_error
   :caption: 通过代理同步连接被断开
   :emphasize-lines: 1,6

通过代理采用 HTTP/1.1 比 HTTP/2 进行大规模clone时稳定得多，所以这里可以尝试强制容器内的git采用HTTP/1.1协议:

- 登录到容器内部或者对于 :ref:`forgejo_in_podman_rootless` 用户目录 ``/var/lib/gitea/git`` 实际已经映射到host主机(也可以手工在该目录下增加 ``.gitconfig`` 配置)

.. literalinclude:: forgejo_proxy/gitconfig
   :caption: 全局配置git
