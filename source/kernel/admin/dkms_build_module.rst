.. _dkms_build_module:

=========================
DKMS编译自定义内核模块
=========================

在 :ref:`nvidia_gpu_fan_control` 中使用了一个补丁过的内核模块源代码 ``it87`` ，每次从升级内核软件包，都要手工运行编译和安装内核模块是很繁琐的。 :ref:`dkms` (Dynamic Kernel Module Support) 正是为解决这类"内核树外模块(Out-of-tree module)"在每次内核升级后需手工重编译的问题而设计的。

- 安装DKMS与编译依赖:

.. literalinclude:: dkms/apt_install
   :caption: :ref:`apt` 安装 ``dkms`` 软件包和编译依赖

- 将 ``it87`` 源代码放到 ``/usr/src/`` 目录下:

DKMS 默认从 ``/usr/src/<模块名>-<版本号>/`` 读取源码。假设将版本定为 1.0(可按实际 tag 或日期命名，目录名需与 dkms.conf 中的 ``PACKAGE_NAME`` 和 ``PACKAGE_VERSION`` 一致)

.. literalinclude:: dkms_build_module/src
   :caption: 将源代码存放到 ``/usr/src/`` 目录下

- 编写 ``/usr/src/it87-1.0/dkms.conf``

源代码中已经包含了一个 ``dkms.conf`` 内容如下:

.. literalinclude:: dkms_build_module/dkms_origin.conf
   :caption: 源代码自带的 ``dkms.conf``

稍微做了一些修订(参考gemini):

.. literalinclude:: dkms_build_module/dkms.conf
   :caption: 修订的 ``dkms.conf``

执行以下验证命令:

- 添加模块:

.. literalinclude:: dkms_build_module/add
   :caption: 添加模块

输出显示:

.. literalinclude:: dkms_build_module/add_output
   :caption: 添加模块的输出信息

- 编译模块:

.. literalinclude:: dkms_build_module/build
   :caption: 编译模块

编译输出

.. literalinclude:: dkms_build_module/build_output
   :caption: 编译模块输出信息

- 安装模块:

.. literalinclude:: dkms_build_module/install
   :caption: 安装模块

安装输出:

.. literalinclude:: dkms_build_module/install_output
   :caption: 安装模块输出信息

- 最后检查dkms安装的模块:

.. literalinclude:: dkms_build_module/status
   :caption: 检查dkms模块状态

状态输出:

.. literalinclude:: dkms_build_module/status_output
   :caption: 检查dkms模块状态
   :emphasize-lines: 1

后续安装升级系统内核模块就会看到自定义补丁的 ``it87`` 内核模块按内核版本自动编译安装。
