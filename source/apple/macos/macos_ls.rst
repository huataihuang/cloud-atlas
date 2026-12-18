.. _macos_ls:

======================
macOS的ls命令
======================

macOS自带的 ``ls`` 命令默认没有区分目录和文件，进行不同色彩区分。这是因为macOS自动的是BSD版本的 ``ls`` 命令，需要传递参数 ``-G`` 才能显示色彩区别。

可以在 ``~/.zshrc`` 中配置别名

.. literalinclude:: macos_ls/alias
   :caption: 配置ls的别名

另外一种比 Linux 原生更现代的彩色高亮以及 Nerd Font 文件类型图标，可以直接使用现代替代品 ``lsd`` (通过 :ref:`mise` 安装)。这样在 ``~/.zshrc`` 中配置别名可以如下:

.. literalinclude:: macos_ls/lad_alias
   :caption: 配置lsd的别名

