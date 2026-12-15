.. _obsidian_icloud_sync:

============================
Obsidian通过iCloud同步
============================

Obsidian支持通过iCloud云盘同步，这是在 :ref:`macos` / :ref:`ios` 平台最方便的同步方式，无需自己搭建同步服务器，也不依赖Obsidian官方服务器(无需登陆注册)。

Apple ID 开启 iCloud 云盘
--------------------------

- macOS 的 系统设置 ( ``System Settings`` ) > 点击顶部的 ``Apple ID`` > 进入 iCloud

  - 确保 iCloud 云盘 ( ``iCloud Drive`` ) 已开启

Obsidian存储Vault到iCloud
---------------------------

- 在Obsidian中创建Vault需要位于 ``iCloud`` 的 ``Obsidian`` 目录下，创建一个Vault的同名目录

恢复iCloud同步Obsidian
------------------------

当重新安装macOS之后，重新安装Obsidian之后，需要重新恢复同步:

- 打开 访达 ( ``Finder`` )，在左侧边栏点击 **iCloud 云盘**
- 找到名为 ``Obsidian`` 的文件夹（里面包含之前创建的同步笔记库文件夹）

  - 如果文件夹或内部文件旁边有 **云朵下载图标** ，说明数据还在云端
  - 右键点击笔记库文件夹，选择 ``现在下载`` ( ``Download Now`` )，等待所有笔记以及隐藏的 ``.obsidian`` 配置文件夹（包含插件、主题和快捷键设置）完全下载到本地

.. figure:: ../../../_static/devops/docs/obsidian/obsidian_icloud_download.png

   选择 ``现在下载`` ( ``Download Now`` )

.. figure:: ../../../_static/devops/docs/obsidian/icluod_sync.png

   点击 ``iCoud Drive`` 上的 ``i`` 图标可以看到同步进度

- 打开重新安装好的 Obsidian

  - 选择 “打开本地仓库” ( ``Open folder as vault`` ) 旁边的 ``打开`` ( ``Open`` ) 按钮。（注意: **不要点击“创建新仓库”，以免覆盖或生成空文件夹** ）
  - 在弹出的访达窗口中，导航到 ``iCloud 云盘 > Obsidian`` ，选中原来的笔记库文件夹，点击 **打开**

.. figure:: ../../../_static/devops/docs/obsidian/obsidian_open_vault.png

   "打开本地仓库" ( ``Open folder as vault`` )
