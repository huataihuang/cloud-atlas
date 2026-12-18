.. _astro_startup:

=================
Astro快速起步
=================

准备
=======

- :ref:`nodejs` v22.23.4或更高版本
- 文本编辑器 - 官方通过 `Official Astro extension <https://marketplace.visualstudio.com/items?itemName=astro-build.astro-vscode>`_ 支持 :ref:`vscode`
- 终端程序 - Astro通过命令行CLI访问

安装
=======

CLI wizard安装
-----------------

.. note::

   不需要预先创建空目录，wizard会自动交互创建该目录

- 通过 ``npm`` 创建:

.. literalinclude:: astro_startup/npm
   :caption: ``npm`` 方式创建 Astro 项目

我这里为了构建自己定制的 ``cloud-atlas.dev`` 网站，采用最干净的 Astro 骨架（基础路由、最小布局与配置）的 ``minimal`` 模版

.. literalinclude:: astro_startup/npm_output
   :caption: ``npm`` 方式创建 Astro 项目

上述脚手架会自动生成配置，其中 ``tsconfig.json`` 设置了 :ref:`typescript` ，现在astro默认会启用typescript，所以还需要在目录下安装 ``typescript`` 开发依赖:

.. literalinclude:: astro_startup/npm_typescript
   :caption: 补充安装typescript开发依赖

.. note::

   如果不安装 ``typescript`` 组件，那么尝试编辑 ``astro.config.mjs`` 会提示错误:

   .. literalinclude:: astro_startup/typescript_dependency
      :caption: 提示缺少 typescript 依赖

   另外，这里特别指定安装 ``typescript@5`` 是因为当前默认安装的 ``typescript 7`` 会继续提示错误

   .. literalinclude:: astro_startup/typescript_version
      :caption: 提示 typescript 7报错

   而现在 :ref:`nvim` :ref:`vscode` 都集成 但是JS版本TypeScript LSP(依赖 ``tsserver`` 架构)， **Astro 官方 VS Code 插件** ( ``astro-vscode`` )底层同样依赖传统 JS 语言服务接口来解析 .astro 文件中的模板、Frontmatter 和组件 Props 类型。

   为了起步阶段简化不折腾，我回退采用 ``typescript@5`` ，后续看社区 Astro 官方插件与 TypeScript 7 生态 情况再升级。

   安装typescript之后，执行:

   .. literalinclude:: astro_startup/tsc
      :caption: 检查typescript版本

   输出显示

   .. literalinclude:: astro_startup/tsc_output
      :caption: 检查typescript版本可以看到是5.9.3

.. note::

   在 :ref:`mise_macos_dev` 中增加 Astrojs Language Server，安装以后执行 ``which astro-ls`` 可以找到这个LSP

- 启动验证:

.. literalinclude:: astro_startup/run
   :caption: 开发模式运行

参考
========

- `Install Astro <https://docs.astro.build/en/install-and-setup/#install-from-the-cli-wizard>`_
