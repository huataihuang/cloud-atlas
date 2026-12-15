.. _mise_venv:

==================================
mise的自动Python venv(虚拟环境)
==================================

在改用 ``mise`` 之后，无需再手动执行 ``python -m venv`` 、记路径或每次手动 ``source bin/activate`` 。最优雅的做法是在Sphinx 文档项目根目录创建一个局部的 ``.mise.toml`` ，利用 mise 原生的自动创建/激活虚拟环境（ ``_.python.venv`` ）功能，实现"进入目录自动激活环境、离开目录自动退出"，并一键完成全套扩展安装。

项目级声明式配置(推荐)
========================

- 我撰写Cloud Atlas文档项目采用了 :ref:`sphinx_doc` ，在项目根目录下的 ``source/`` 保留常规的 ``requirements.txt`` (我采用了 source 和 build 目录分离)，将所需的Sphinx 核心与扩展写入项目根目录的 ``requirements.txt`` :

.. literalinclude:: mise_venv/requirements.txt
   :caption: ``source/requirements.txt`` 列出所有需要的Sphinx核心与扩展

- **在项目根目录下** 创建局部 ``.mise.toml`` 自动接管 venv:

.. literalinclude:: mise_venv/mise.toml
   :caption: 在项目根目下创建 ``.mise.toml`` 自动接管venv

- 信任配置并安装依赖: 在终端进入该项目目录，执行信任与依赖安装（ **仅首次需要** ）

.. literalinclude:: mise_venv/pip
   :caption: 信任配置并安装依赖

.. note::

   上述步骤会在 ``.venv`` 子目录下安装 :ref:`virtualenv` 即所有 :ref:`sphinx_doc` 依赖的模块。只要你位于该目录或其任意子目录下， ``mise`` 的 Zsh 钩子会自动将 ``.venv/bin`` 置入 PATH 最前方，此时直接运行 ``pip`` 或 ``make html`` 调用的就是该项目的隔离环境；一旦 ``cd`` 离开该目录，环境自动卸载，绝不污染全局 Python。

   **注意: mise trust 是递归信任目录及所有子目录的**

- 修改项目的 ``.gitignore`` 添加避免 :ref:`virtualenv` 被误提交到git仓库:

.. literalinclude:: mise_venv/gitignore
   :caption: 修改 ``.gitignore``

参考
======

- gemini
