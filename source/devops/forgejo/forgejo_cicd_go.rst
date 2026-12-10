.. _forgejo_cicd_go:

=========================
Forgejo CI/CD go程序
=========================

.. note::

   本文简单记录一个 Hello World 的go程序如何通过Forgejo实现持续集成、持续部署，以便理解生产环境的自动化部署流程。这里仅是一个简单案例，帮助我自己学习理解。

通过Forgejo Actions (内置CI/CD系统)搭配Forgejo Runner，能够实现推送代码后自动完成Go程序的测试、构建容器镜像并重启更新运行容器的完整闭环。

我的实验环境是在"古老的" :ref:`alpine_install_mba11_late_2010` ，采用 :ref:`alpine_podman` 并且采用了Rootless模式。所以在我的环境中，我以Host模式运行Forgejo Runner，以便能够直接调用Host主机的 :ref:`podman` 命令构建镜像和启动服务容器。

工作流架构
=============

- 本地开发机: 修改Go代码 -> ``git push`` 到本地Forgejo
- Forgejo服务端: 接收推送事件 -> 触发仓库的 ``.forgejo/workflows/deploy.yaml`` 工作流
- Forgejo Runner(运行在 :ref:`alpine_linux` 宿主机): 拉取代码 -> 执行 ``go test`` 和 ``go build`` -> 调用 ``podman build`` 打包镜像 -> 替换并重启目标业务容器

Alpine宿主机部署Forgejo Runner
================================

- 安装获取Registration Token:

  - 登录Forgejo( http://127.0.0.1:3000 )，在右上角 ``Site Administration`` (管理后台) -> ``Actions`` -> ``Runners``
  - 点击 ``Create new Runner`` 创建Runner，此时Forgejo会为这个Runner分配一个独一无二的 ``UUID`` 以及 ``Token``

- 在Alpine宿主机上安装 ``forgejo-runner`` (也可以从Forgejo Runner官方发布页面下载二进制程序，我的实践采用发行版提供软件包):

.. literalinclude:: forgejo_cicd_go/install_forgejo-runner
   :caption: 安装 ``forgejo-runner``

- 注册并启动Runner(Host模式):

在普通用户( admin, UID 1000)下创建一个工作目录并注册Runner( **注意标签设置** 为 ``self-hosted:host`` ，表示直接在宿主机执行任务，无需套娃启动Docker/Podman容器):

.. literalinclude:: forgejo_cicd_go/forgejo-runner_register
   :caption: 注册forgejo-runner

注册成功以后，终端会输出提示:

.. literalinclude:: forgejo_cicd_go/forgejo-runner_register_output
   :caption: 注册forgejo-runner成功的信息，当前是前台运行状态

回到Forgejo的WEB页面，检查Rnner的列表可以看到这个runner处于绿色"idle"状态。

- 注册成功以后，可以采用 :ref:`tmux` 在后台运行这个runner

Go示例代码
============

在Forgejo中新建一个名为 ``hello-go`` 的仓库，本地初始化包含以下４个文件:

.. literalinclude:: forgejo_cicd_go/go.mod
   :caption: ``go.mod``

.. literalinclude:: forgejo_cicd_go/main.go
   :caption: ``main.go``
   :language: go

.. literalinclude:: forgejo_cicd_go/main_test.go
   :caption: ``main_test.go``
   :language: go

.. literalinclude:: forgejo_cicd_go/Containerfile
   :caption: ``dockerfile``
   :language: dockerfile

纯 ``git`` 命令CI/CD流水线(不依赖 :ref:`nodejs` )
======================================================

- 在仓库根目录下创建 ``.forgejo/workflows/deploy.yaml`` :

.. literalinclude:: forgejo_cicd_go/deploy.yaml
   :caption: ``.forgejo/workflows/deploy.yaml``
   :language: yaml

说明:

  - ``${{ github.token }}`` 权限: 每次运行Job时，Forgejo会动态生成一个仅对当前流水线有效的临时只读Token，所以无需手动在Secrets中配置任何账号密码，并且任务结束后该Token立即作废
  - ``podman image prune -f`` : 多阶段构建每次都会产生一个临时的 ``<none>`` 中间编译层镜像，所以最后一步自动清理悬空镜像，防止长期迭代占满宿主机磁盘

验证流程
==========

- 在开发容器中提交代码并推送内网Forgejo:

.. literalinclude:: forgejo_cicd_go/push
   :caption: 推送代码

使用浏览器访问 http://127.0.0.1:3000/hello-go/actions 可以观察到4个纯shell步骤依次完成

- 在宿主机上执行 ``podman ps`` 可以看到最后启动了一个运行容器，并通过访问 http://127.0.0.1:8080 可以看到最终的结果页面

异常排查
==========

- 在墙内需要解决 :ref:`podman_proxy` ，注意，这里要解决的是Host主机上 ``podman pull`` docker.io上的镜像

参考
======

- gemini
