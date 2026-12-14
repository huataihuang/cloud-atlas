.. _mise_macos_dev:

===========================
mise构建macOS开发环境
===========================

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

.. literalinclude:: mise_macos_dev/
