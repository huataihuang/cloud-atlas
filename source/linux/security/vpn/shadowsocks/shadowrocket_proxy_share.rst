.. _shadowrocket_proxy_share:

===============================
Shadowrocket代理共享
===============================

Shadowrocket 在 macOS 上可以通过开启「代理共享」在本地监听 HTTP 和 SOCKS5 代理端口(默认通常为 ``1082`` ):

``lazy.nvim`` 等 :ref:`nvim` 插件管理器在后台直接调用系统的 :ref:`git` 命令从GitHub克隆仓库，而终端和 ``git`` 默认不走系统的 TUN/VPN 虚拟网卡，所以配置代理是最直接的解决方法。

Shadowrocket 中开启本地端口
============================

- 在 ``Shadowrocket`` 面板上点击 ``Settings``
- 设置路径是 ``Proxy`` => ``Proxy Share`` => 激活 ``Enable Share`` 开关(默认端口是 ``1082`` ):

.. figure:: ../../../../_static/linux/security/vpn/shadowsocks/shadowrocket_proxy_share.png

客户端设置
============

终端环境变量(临时或全局)
---------------------------

在运行 :ref:`nvim` 前，在终端中设置 ``all_proxy`` (注意使用 ``socks5h://`` 让 DNS 解析也走代理，防止 GitHub 域名被污染):

.. literalinclude:: shadowrocket_proxy_share/env
   :caption: 设置环境变量

仅为 GitHub 配置代理(避免污染其他终端流量)
--------------------------------------------

.. literalinclude:: ../../../../devops/git/git_proxy/git_config_http.proxy_socks5
   :language: bash
   :caption: 全局配置git使用socks5代理

通过设置 :ref:`git` 可以让 :ref:`nvim` 更新或安装插件， ``git`` 会自动通过 Shadowrocket 拉取 GitHub 仓库，无需每次手动 ``export`` 环境变量，也不会影响其他命令的直连。

参考
======

- gemini
