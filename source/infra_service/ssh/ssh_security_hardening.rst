.. _ssh_security_hardening:

=========================
ssh安全加固
=========================

作为运维人员，很多时候不一定注意到安全是系统稳定性的核心。但是随着 :ref:`llm` AI技术对安全的攻防要求提高，我越来越觉得要从一开始就关注基础系统的安全，降低风险。

SSH作为传统的安全服务，默认配置通常已经严密设计提供了很高的安全，不过作为 :ref:`devops` 和 :ref:`security_sre` 角色，关注并加强配置非常重要。

.. note::

   本文记录在 :ref:`freebsd` 服务器实践，Linux环境类似

策略
======

SSH是外部访问的入口，在互联网上不断有安全攻击和试探，调整 ``/etc/ssh/sshd_config``

.. literalinclude:: ssh_security_hardening/sshd_config
   :caption: 加强 /etc/ssh/sshd_config 配置

参考
======

- gemini
