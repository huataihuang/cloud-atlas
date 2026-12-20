.. _astro_blog:

==========================
Astro搭建博客(教程摘要)
==========================

Astro官方提供了一个通过 `Astro docs: 搭建一个博客(教程) <https://docs.astro.build/zh-cn/tutorial/0-introduction/>`_ 来快速了解Astro的使用方法。

.. note::

   本文仅仅是我学习过程的一个笔记，没有什么价值，请直接看原文

启动 Astro 设置向导
====================

- 终端执行 ``create astro`` 设置向导

.. literalinclude:: astro_startup/npm
   :caption: 创建项目

.. literalinclude:: astro_startup/npm_typescript
   :caption: 补充安装typescript开发依赖

- 运行:

.. literalinclude:: astro_startup/run
   :caption: 开发模式运行

首页修订
===========

第一个修订的是 ``src/pages/index.astro`` ，简单修改文本就可以看到WEB页面随之修改

Astro 页面(page)
===================

在 ``src/pages/`` 目录中，创建 ``about.astro`` (可以先将 ``index.astro`` 复制为 ``about.astro`` 然后进行修改)

一旦 ``src/pages/about.astro`` 编辑好，就可以通过 http://lcoalhost:4321/about 访问到这个修订过的页面

添加导航链接
--------------

现在有 ``index.astro`` 和 ``about.astro`` 两个页面，为了方便访问，在 ``<h1>`` 标签之前添加HTML页面导航链接

.. literalinclude:: astro_blog/about.astro
   :caption: 导航
   :emphasize-lines: 1,2

创建你的第一个 .md 文件
--------------------------

- 创建 ``src/pages/posts/`` 目录

- 在新的 ``/posts/`` 文件夹中添加一个新的（空）文件 ``post-1.md`` 以及案例内容如下:

.. literalinclude:: astro_blog/post-1.txt
   :language: markdown
   :caption: 第一个.md文件 ``src/pages/posts/post-1.md``

现在访问 ``localhost:4321/posts/post-1`` 就可以看到页面

.. note::

   ``.md`` 文件顶部的信息，在代码块内，称为 frontmatter。此数据（包括标签和文章图像）是 Astro 可以使用的有关你的文章的信息。

继续添加 .md 文件
------------------

- 在 ``src/pages/posts/`` 目录添加 ``post-2.md`` 和 ``post-3.md``

.. literalinclude:: astro_blog/post-2.txt
   :language: markdown
   :caption: 第二个.md文件 ``src/pages/posts/post-2.md``

.. literalinclude:: astro_blog/post-3.txt
   :language: markdown
   :caption: 第三个.md文件 ``src/pages/posts/post-3.md``

- 修订 ``blog.astro`` 添加3个blog文章的链接

.. literalinclude:: astro_blog/blog.astro
   :caption: 修订 ``blog.astro`` 添加链接
   :emphasize-lines: 19-21

添加「关于你」的动态内容
--------------------------

- 修改 ``about.astro`` ，在 frontmatter **代码栅栏** 添加一行JavaScript:

.. literalinclude:: astro_blog/about_js.js
   :language: javascript
   :caption: frontmatter **代码栅栏** 添加JS

.. note::

   Frontmatter(前置元数据/前置脚本区): 指位于文件最顶部、夹在两道 ``---`` 代码栅栏之间的区域。在传统的 **Markdown/Jekyll/Hugo** 生态里，它通常放 ``YAML 元数据（标题、日期、标签）`` ；在 Astro（ ``.astro`` 文件） 里，它被扩展成了 ``组件脚本(Component Script)`` ，也就是在构建阶段（SSR/SSG 服务端或打包期）运行的 JavaScript/TypeScript 代码。

   代码栅栏(Code Fence): 指用一对连续的三个短横线 ``---`` 包围起来的边界标记，用来把文档或组件文件分隔成不同区块。

- 然后继续修改 ``about.astro`` ，将原先HTML中静态的Astro标题替换为上述JS的const 变量 **不可重新赋值的绑定** (常被称为“常量”，但更准确地说，是标识符与初始值之间的引用关系不能改，而不是值本身绝对不可变)

.. literalinclude:: astro_blog/about_title.astro
   :caption: 修订 "title" 
   :emphasize-lines: 6,12

修订以后可以看到Astro自动更新了页面title和文档中的title: 虽然看来变化极小，但是这种统一变量的方式能够动态修改页面中很多相同的引用。

在Astro中使用JS表达式
----------------------

- 在 ``about.astro`` 中的 frontmatter 的代码栅栏中添加JavaScript的表达式，然后就可以在HTML中使用变量:

.. literalinclude:: astro_blog/about_vars.astro
   :caption: ``about.astro`` 中表达式
   :emphasize-lines: 4-11,33-44

.. note::

   - 编写 Astro 模板非常像编写 HTML，但你可以在其中加入 JavaScript 表达式。
   - Astro 的 frontmatter 脚本只包含 JavaScript。
   - 你可以在你的 ``.astro`` 文件的任何部分使用所有现代的 JavaScript 逻辑运算符、表达式和函数。但是，大括号仅在 HTML 模板主体中是必要的。

在「关于」页面添加样式
------------------------

使用 Astro 的 ``<style></style>`` 标签，你可以为页面上的元素设置样式。你还可以通过给这些标签添加属性和指令，获得更多的样式设置方式。

.. literalinclude:: astro_blog/about_style.astro
   :caption: 添加样式
   :emphasize-lines: 5-14,18,22

css变量
~~~~~~~~~

Astro 的 ``<style>`` 标签还可以使用 ``define:vars={ {...} }`` 指令引用 ``frontmatter`` 中的任何变量。你可以在代码围栏中定义变量，然后在样式标签中将其用作 CSS 变量使用。

- "全局样式"

Astro 组件
============

``src/components/`` 目录 来容纳 ``.astro 文件`` ，它们会被用来生成 HTML 代码，但不会成为网站上的新页面。

.. literalinclude:: astro_blog/Navigation.astro
   :caption: ``src/components/Navigation.astro``

然后在页面，例如 ``index.astro`` 中引用这个组件

.. literalinclude:: astro_blog/index_navigation.astro
   :caption: 在 ``index.astro`` 中引用组件

参考
======

- `Astro docs: 搭建一个博客(教程) <https://docs.astro.build/zh-cn/tutorial/0-introduction/>`_
- gemini
