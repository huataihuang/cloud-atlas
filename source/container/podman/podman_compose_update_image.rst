.. _podman_compose_update_image:

==========================
Podman compose更新容器镜像
==========================

我在 :ref:`podman_compose_ollama_nvidia_a2` 实践中，采用了 ``docker.io/ollama/ollama:latest`` 镜像。在尝试 :ref:`qwen4` :

.. literalinclude:: podman_compose_update_image/ollama_run
   :caption: ``ollama run`` 运行Qwen4

此时提示Ollama版本过低:

.. literalinclude:: podman_compose_update_image/ollama_run_error
   :caption: ``ollama run`` 运行Qwen4显示版本过低
   :emphasize-lines: 2,3

这个提示是因为 **为容器内当前运行的 ollama 二进制版本过旧，无法解析新版模型** 

更新 ollama 容器
==================

在 :ref:`podman_compose_ollama_nvidia_a2` 配置的 ``docker-compose.yaml`` 中写的是 ``docker.io/ollama/ollama:latest`` ，但是本地镜像缓存(特别是 Podman 下的本地镜像)并不会随 ``podman compose up -d`` 自动从远程仓库拉取更新。

在 ``podman compose`` 模式下，只需只针对 ollama 服务拉取最新镜像并重建该容器，不会影响 ``open-webui`` 、 ``prometheus`` 、 ``grafana`` 或 ``/home/admin/podman/ollama_data`` 下的已下载模型数据。

- 拉取最新的 ollama 镜像:

在 ``docker-compose.yml`` 所在目录执行以下命令，仅更新 ``ollama`` 服务的镜像:

.. literalinclude:: podman_compose_update_image/pull
   :caption: 更新镜像

此时就会看到重新拉取最新的镜像:

.. literalinclude:: podman_compose_update_image/pull_output
   :caption: 更新镜像输出信息

- **确保当前ollama容器已经停止** 重建并启动ollama容器: 使用新镜像重新创建 ollama 容器，同时保持其他服务与挂载卷不变

.. literalinclude:: podman_compose_update_image/up
   :caption: 新镜像重新创建 ollama 容器

.. warning::

   我的实践发现，必须先停止podman当前运行的容器再执行上述命令，否则容器还是使用缓存的旧镜像。即使使用 ``--force-recreate`` 参数也不行(提示容器运行中拒绝替换)

   实际上想想也是，即使docker也是先停止(stop)，并删除(rm)，然后再次启动(start)才能真正替换镜像。 ``podman compose`` 也没有魔法，必须是同样的流程

- 核对容器内 Ollama 版本

.. literalinclude:: podman_compose_update_image/version
   :caption: 检查Ollama版本

.. note::

   我的实践遇到的问题是镜像最然 ``pull`` 下载更新，但是如果没有停止正在运行的 ``ollama`` 容器，则更新会无效。

- **关键操作** 对比运行的容器实际镜像和下载的镜像(需要对比镜像值)

- 最后清理掉旧镜像

.. literalinclude:: podman_compose_update_image/prune
   :caption: 清理旧镜像
