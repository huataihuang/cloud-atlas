.. _iterm2_tmux:

=====================
iTerm2 结合 tmux
=====================

在 :ref:`mise_macos_dev` 安装了 :ref:`tmux` 和 ``iTerm2`` ，配置 ``~/.tmux.conf`` 进行定制:

.. literalinclude:: iterm2_tmux/tmux.conf
   :caption: ``~/.tmux.conf`` 设置 ``tmux`` 适配 ``iTerm2``

- 配置说明:

  - ``set -g mouse off`` 关闭了鼠标滚动tmux屏幕，这样就能够完全由 ``iTerm2`` 原生处理鼠标事件，双击鼠标选择单词，三击鼠标选择一行: 鼠标选择高亮后自动复制到剪贴板
  - ``setw -g mode-keys vi`` 在 ``Ctrl+b [`` 下启用vi的上下键滚动屏幕( ``j`` / ``k`` )
  - ``Ctrl+b |`` 和 ``Ctrl+b -`` 提供左右和上下分屏功能； ``Ctrl+b`` 结合 ``hjkl`` 方向键实现分屏切换 

字体
=======

在使用 :ref:`macos_nvim_lightweight_ide` 配置中 ``nvim-web-devicons`` （文件树图标）和 ``lualine`` 状态栏，它们会用到特殊字形图标。所以要给iTerm2配置能够正确显示 Neovim（neo-tree 和 lualine）的文件夹及语言图标的字体:

下载并安装 Nerd Font 字体
----------------------------

- `Nerd Fonts 官方下载页 <https://www.nerdfonts.com/font-downloads>`_ 找到 ``JetBrainsMono Nerd Font`` （或 ``Hack Nerd Font`` ，这两款在代码渲染和图标对齐上最稳定）并点击 Download

- 双击解压下载的 .zip 文件，解压已有有96个ttf字体，实际 **只需安装其中 4 个核心等宽字体** :

  - JetBrainsMonoNerdFontMono-Regular.ttf（常规字重，最核心）
  - JetBrainsMonoNerdFontMono-Bold.ttf（粗体，用于高亮关键字与状态栏）
  - JetBrainsMonoNerdFontMono-Italic.ttf（斜体，用于注释与参数高亮）
  - JetBrainsMonoNerdFontMono-BoldItalic.ttf（粗斜体）

.. note::

   如果你不喜欢代码注释显示成斜体，甚至只装 Regular 和 Bold 这 2 个文件就完全够用了。
