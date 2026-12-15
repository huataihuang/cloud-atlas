.. _macos_nvim_lightweight_ide:

====================================
macOS环境轻量级nvim IDE(当前选择)
====================================

时光荏苒，当初非常繁琐复杂的 ``nvim`` 配置，经过社区不断迭代改进和经验积累，已经可以通过非常精简的方式完成配置(以前花费的大量尝试精力已经灰飞烟灭)。

- 首先(建议)通过 :ref:`mise` 的 :ref:`mise_macos_dev` 方式安装 ``nvim`` ，这样就同时具备了所有开发语言和对应的LSP

- 现在通过一个 **唯一精简** 的 ``~/.config/nvim/init.lua`` 就能够自动完成nvim IDE构建:

.. literalinclude:: macos_nvim_lightweight_ide/init.lua
   :caption: 通过一个主 ``~/.config/nvim/init.lua`` 完成nvim配置
   :language: lua

.. note::

   对于墙内用户，需要先 :ref:`shadowrocket_ss` ，因为 ``nvim`` 需要访问GitHub来安装插件

- 配置以后，启动一次 ``nvim`` 会自动完成 ``git clone`` 插件以及自动配置好 ``nvim`` 。
