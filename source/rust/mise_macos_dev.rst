.. _mise_macos_dev:

===========================
mise构建macOS开发环境
===========================

思路
=======

我在 :ref:`oclp_macos_26` 实践中，结合之前 :ref:`macos_studio` 和 :ref:`macos_studio_as_chromebook` 思路，实现一个精简的开发环境:

放弃之前沉重的基于 :ref:`homebrew` 安装开发软件的方法，完全(尽可能)采用 :ref:`mise` 安装开发环境，并且考虑到我的 :ref:`mbp15_late_2013` 硬件性能有限，所以安装尽可能采用二进制软件包安装(避免大量的编译任务以及编译依赖):

- Homebrew 在非原生 macOS 26 上极易触发本地源码编译，这对于老款Haswell 处理器 :ref:`mbp15_late_2013` 编译 LLVM/Python/Ruby 依赖太过沉重
- :ref:`mise` 官方仓库提供了开箱即用的 macOS x86_64 预编译静态包，解压即用，升级只需替换单个文件夹或执行自带的 ``mise self-update``
- :ref:`mise` 采用声明式管理全套语言和工具，只需要全局配置 ``~/.config/mise/config.toml`` 就能够实现核心语言包安装以及相关的CLI和LSP工具(如 rust-analyzer、gopls、pyright、typescript-language-server)，能够让 :ref:`nvim` 拥有完整的IDE级补全与转跳体验

此外，我也放弃了之前在 :ref:`macos_studio` 中本地安装 :ref:`podman` Desktop 或 :ref:`colima` 容器环境，以避免本地虚拟化资源消耗。而将所有的Linux服务器相关工作全部由远程服务器承担，并采用 :ref:`forgejo_deploy_plan` 来实现CI/CD。

配置
======

``mise`` 采用了声明式配置 ``~/.config/mise/config.toml`` :

.. literalinclude:: mise_macos_dev/config.toml
   :caption: 单一配置 ``~/.config/mise/config.toml``
   :language: toml

配置说明
---------

- 当前最推荐新项目和日常开发使用的 Python 版本是 Python 3.14(2025 年 10 月发布，2026年处于活跃 Bug 修复期)
- 当前最推荐新项目和日常开发使用的是 Ruby 4.0(2025 年 12 月发布，2026年处于正常维护阶段)
- LSP

  - ``"npm:@astrojs/language-server" = "latest"`` 是为 :ref:`astro_startup` 添加LSP ``astro-ls`` ；注意，需要同步修订 :ref:`macos_nvim_lightweight_ide` 中nvim的 ``init.lua`` 配置，增加 ``"astro"`` LSP配置以及 ``nvim-treesitter`` 的 ``ensure_installed`` 配置

结合nvim
============

``mise`` 安装了 :ref:`nvim` 并配置 :ref:`macos_nvim_lightweight_ide` :

.. literalinclude:: ../linux/desktop/nvim/macos_nvim_lightweight_ide/init.lua
   :caption: 结合上述 ``mise`` 安装的开发语言设置 :ref:`macos_nvim_lightweight_ide` ``~/.config/nvim/init.lua``
   :language: lua

启动一次 ``nvim`` 自动完成设置

结合tmux
=============

``mise`` 安装了 :ref:`tmux` 所以对应配置 :ref:`iterm2_tmux` ``~/.tmux.conf`` :

.. literalinclude:: ../apple/macos/iterm2_tmux/tmux.conf
   :caption: ``~/.tmux.conf`` 设置 ``tmux`` 适配 ``iTerm2``

自动部署 :ref:`virtualenv` 环境
================================

- :ref:`mise_venv` 

编译报错处理
===============

Makefile.in 和 config.h.in 时间戳
-----------------------------------

编译时会提示缺少 ``automaker`` 和 ``autoheader`` 这种 ``autotools`` 检查错误，实际上是由于 ``make`` 检查 ``Makefile.in`` 和 ``include/config.h.in`` 时间戳，发现时间戳比 ``configure.ac`` 旧，就会试图调用 ``automake`` 或者 ``autoheader`` 重新生成模版。但是系统中没有这些 ``autotools`` 工具导致报错:

.. literalinclude:: mise_macos_dev/automake_error.log
   :caption: ``automake`` 报错

.. literalinclude:: mise_macos_dev/autoheader_error.log
   :caption: ``autoheader`` 报错

解决方法是 ``find`` 一次性刷新所有子目录下的 ``Makefile.in`` 和 ``config.h.in`` 时间戳即可彻底解决，不再触发任何 autotools 检查:

.. literalinclude:: mise_macos_dev/touch
   :caption: 在执行configure之前确保 ``Makefile.in`` 和 ``config.h.in`` 时间戳
