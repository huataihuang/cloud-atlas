.. _macos_nvim_alias:

=======================
macOS中设置nvim alias
=======================

macOS和Linux不同，没有 ``/etc/alternatives`` 来管理命令软链接的标准，并且 ``/usr/bin/vi`` 和 ``/usr/bin/vim`` 是受系统完整性保护(SIP, System Integrity Proteciton)锁死的二进制文件，所以即使有 ``root`` 权限也不能直接rm ``/usr/bin`` 目录下文件以及添加软链接。

- 比较简洁且优雅的方式是采用Shell运行时劫持，针对zsh修订 ``~/.zshrc`` :

.. literalinclude:: macos_nvim_alias/zshrc
   :caption: 配置 ``~/.zshrc`` 添加nvim的alias

- 配置完成执行立即生效:

.. literalinclude:: macos_nvim_alias/source
   :caption: 配置生效

配置说明
=========

- ``if command -v nvim`` 判断，即使系统没有通过 :ref:`homebrew` 安装了 :ref:`nvim` ，也能够平滑回退到系统原生的 ``vi``
- 补全对齐：使用 ``comdef`` 劫持zsh的补全树，这样在终端输入 ``vi [Tab]`` 能够跳出的高亮补全菜单完全走 ``nvim`` 的逻辑

  - ``comdef`` 是zsh内置的高级补全系统(Completion System)提供的一个核心函数，但是如果补全引擎(compinit)没有加载的话，会不能识别 ``compdef`` 关键字，所以这里增加一个判断 ``compdef`` 是否加载并初始化

- ``~/.zshrc`` vs. ``~/.zprofile`` :

  - ``~/.zprofile`` 仅在登录 Shell（Login Shell）启动时读取一次，适合放置 PATH 等环境变量
  - **Alias 不会被子进程继承** 每次打开新的终端标签页或分屏（如在 ``iTerm2`` 或 ``tmux`` 中）都会启动一个新的交互式 :ref:`shell` (Interactive Shell)，只有放在 ``~/.zshrc`` 中才能确保每次都生效

- 临时调用系统原生的 ``vi`` : 如果某些极端情况下需要用回系统自带的 ``/usr/bin/vi`` ，只需在命令前加反斜杠跳过别名即可

.. literalinclude:: macos_nvim_alias/vi
   :caption: 临时使用系统原生 ``vi``

- ``alias`` **仅在交互式终端中有效** ，所以某些外部工具(如 :ref:`git` , ``crontab`` 或 ``sudo -e`` )需要调用编辑器，则它们读取的是 ``EDITOR`` / ``VISUAL`` 环境变量，所以上述配置中设置了 ``export EDITOR="nvim"``

参考
======

- gemini
