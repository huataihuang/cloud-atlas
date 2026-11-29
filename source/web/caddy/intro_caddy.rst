.. _intro_caddy:

====================
Caddy简介
====================

Caddy 是由开发者 Matt Holt 于 2015 年发起的开源 Web 服务器与反向代理软件，采用 Go 语言编写，以 Apache 2.0 协议开源。它的核心设计目标是"默认安全、零配置 HTTPS、极简运维"。

相比诞生于二十多年前、基于 C 语言与传统静态配置文件的 :ref:`nginx` 或 :ref:`apache` ，Caddy 的架构非常现代化:

- 全自动 HTTPS(默认开启): Caddy 底层集成了自动化证书引擎 CertMagic。只要配置好域名，Caddy 会自动通过 ACME 协议向 Let's Encrypt、ZeroSSL 或 Google Trust Services 申请 TLS 证书、完成域名校验、自动配置加密套件，并在过期前后台无感续期。对于内网域名或 IP，它还能充当本地私有 CA 自动签发内部证书。
- 双层配置架构(Caddyfile + 原生 JSON API):

  - 人工运维时可以使用极其简洁的 Caddyfile(几行代码就能搞定反向代理与压缩)。
  - 在自动化与云原生场景下，Caddy 原生支持通过 ``RESTful JSON API`` 在运行时动态热更新配置，无需重启进程，也不丢失现有连接。

- 单一静态二进制与模块化扩展: 编译后只有一个独立的二进制文件，无外部动态库依赖，跨平台支持极好(Linux、FreeBSD、macOS、Windows 均可直接运行)。所有功能(HTTP、TLS、反向代理、静态文件、日志脱敏、插件等)都是高度解耦的 Go 模块，可通过官方工具 ``xcaddy`` 按需编译进自定义插件。
- 现代协议与集群原生支持: 原生支持 HTTP/1.1、HTTP/2、HTTP/3(QUIC)、TLS 1.3 以及 ECH(Encrypted ClientHello)。此外，多个 Caddy 实例只要指向同一个共享存储后端(如 Redis、PostgreSQL、Consul 或共享文件系统)，就能自动协调证书签发状态，原生构成高可用集群。

.. note::

   Caddy 标注 "属于 ZeroSSL 的项目" : ZeroSSL 是一家专注于 SSL/TLS 证书签发与自动化管理的数字证书颁发机构(CA)与安全服务商(类似于Let's Encrypt)，是Caddy 的主要商业赞助商与商标持有方，接管了 Caddy 和 CertMagic 的项目所有权并资助核心开发。

   虽然 ZeroSSL 是 Caddy 的执行赞助商，且 Caddy 默认将 ZeroSSL 与 Let's Encrypt 并列为两大默认双活证书签发源(一个出故障会自动切换另一个)，但 Caddy 依然保持完全开源(Apache 2.0)，由创始人 Matt Holt 及开源社区核心维护者主导开发，不绑定任何付费商业版本。

参考
======

- `All features of Caddy Web Server <https://caddyserver.com/features>`_
- gemini
