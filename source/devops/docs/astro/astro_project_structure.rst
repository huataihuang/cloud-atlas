.. _astro_project_structure:

============================
Astro项目结构
============================

在 :ref:`astro_startup` 初始化项目之后，在项目目录下有如下目录结构和文件:

- ``src/*`` 项目源代码(components, pages, styles, images, 等等)
- ``public/*`` 非代码，不需要在Astro构建过程中处理的资源(字体图标等)，这个目录中的文件会原封不动复制到构建目录中
- ``package.json`` 项目清单(manifest)
- ``astro.config.mjs`` Astro配置文件
- ``tsconfig.json`` :ref:`typescript` 配置文件

.. note::

   Astro保留的目录只有 ``src/pages/`` 其他目录可以自由以合适自己的方式重命名和重新组织任何其他目录。不过，Astro社区有一些流行的约定，所以参考社区优秀经验对后续自己维护代码会有帮助。

通常在 ``src/`` 目录源代码目录:

- ``pages``
- ``layouts``
- ``components``
- ``ui``
- ``styles``

Markdown文件可以保存在 ``src/`` 目录中的任何位置，在 ``src/pages/`` 目录下的Markdown文件会自动生成页面

参考
======

- `Astro docs: Project structure <https://docs.astro.build/en/basics/project-structure/>`_
