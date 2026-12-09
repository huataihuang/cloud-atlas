.. _podman_proxy:

=========================
Podman 代理设置
=========================

podman进程代理
=================

podman默认是读取系统代理环境变量 ``HTTP_PROXY`` / ``HTTPS_PROXY`` 来完成 ``podman pull`` 的

- 配置 ``~/.profile`` 设置一键代理开关:

.. literalinclude:: podman_proxy/profile
   :caption: 设置代理开关

但是需要注意的是，这个代理设置仅对Host主机上的podman进程有作用，也就是能够解决podman从 ``dockerhub.io`` 下载镜像的问题，但是不能解决 ``podman build`` 命令时容器内部系统的代理问题。

持久化配置Host主机上podman进程代理
====================================

上述通过脚本一键切换代理对于终端用户来说很方便，但是有时候需要让没有使用终端的服务(脚本)调用podman也能通过代理拉取镜像，例如 :ref:`forgejo_cicd_go` 实践中，Forgejo是一个后台服务，当执行action时构建容器是没有shell这种环境变量的，就需要给podman启动时有一个配置文件来设置好代理。

现在较新版本的podman(我这里的案例是rootless模式运行)，使用 ``~/.config/containers/containers.conf`` 配置文件来给podman启动时自动设置好环境变量:

.. literalinclude:: podman_proxy/containers.conf
   :caption: 为podman引擎设置代理(高亮部分)
   :language: bash
   :emphasize-lines: 1-7

上述配置解析:

  - ``[engine] env`` 设置了Podman引擎在启动及执行 ``pull`` , ``push`` , ``build`` 时会自动加载这组环境变量，不受 ``forgejo-runner`` 非登录后台运行环境的影响。
  - ``NO_PROXY`` 排除内网: 这里设置 ``.internal`` 可以在访问内网的私有仓库，例如 ``git.cloud-atlas.internal`` 直接走内网，不会经过代理
  - ``[containers] http_proxy = false`` (防止污染容器): 因为默认情况下Podman会把宿主机的代理变量自动透传进新建的容器内部(而容器无法之际连通 ``127.0.0.1`` 的代理端口)

.. note::

   这里的socks5代理是通过 :ref:`sing-box` 连接 :ref:`shadowrocket_ss` Docker容器实现的。

容器内部代理
=============

解决的思路当然也是采用Linux标准的环境变量注入，不过，我也想像Host主机一样提供一个快捷键切换

但是，如果直接将 ``export http_proxy=socks5://127.0.0.1:1082`` 直接作为容器内部的环境变量，就会发现代理访问不了。原因是默认情况下容器内部的回环地址 ``127.0.0.1`` 和 Host主机的 回环地址其实不在同一个名字空间。

解决的方法是: :ref:`sing-box` 绑定所有网络接口，而容器内部注入代理设置使用podman内置的一个解析到Host主机的域名(该域名解析默认注入了容器内的 ``/etc/hosts`` 配置) ``host.containers.internal`` 

同样在上文的 ``~/.config/containers/containers.conf`` 配置用于容器内部的代理设置环境变量，和Host主机上engine配置的区别就是使用了宿主机域名 ``host.containers.internal`` :

.. literalinclude:: podman_proxy/containers.conf
   :caption: 为podman创建的容器内部设置代理(高亮部分)
   :language: bash
   :emphasize-lines: 9-18

.. note::

   这里Host主机 :ref:`sing-box` 必须监听局域网接口(Allow LAN)

通过以下命令可以启动一个临时容器，检查环境变量注入及网络连通性:

.. literalinclude:: podman_proxy/check
   :caption: 检查容器内部代理设置以及是否能够连接宿主机代理端口
