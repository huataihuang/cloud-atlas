.. _migrate_github_to_forgejo:

===============================
迁移GitHub仓库到Forge
===============================

Forge内置了 **仓库迁移** 功能，可以完整导入

生成 GitHub Personal Access Token (PAT)
===============================================

- 访问 `GitHub Personal access tokens <https://github.com/settings/personal-access-tokens>`_ ，选择 ``Tokens(classic`` 类型创建tokens

  - Note：填写用途备注，例如 ``forgejo-migration-and-mirror``
  - Expiration：根据需要设置有效期(如果后续还要长期作为 Push Mirror 同步推送使用，可设为 No expiration 或较长时间，到期前再轮换)
  - Select scopes：仅勾选 repo(其下的子项会自动全选)，无需勾选其他权限，点击底部 Generate token 即可。

.. note::

   建议使用 Tokens(classic)，只需要勾选一个顶层的repo权限，就可以完整覆盖Forgejo迁移所需的全部接口(包括代码clone，wiki，issues，pull requestes，labels，milestones等)。

   而Fine-grained personal access tokens默认只拥有只读元数据权限。如果要迁移纯Git代码，勾选 ``Contents: Read and write`` 即可；但是要完整迁移issues，PR和评论，需要手工注意排查开启十几个独立的细分权限，配置繁琐且容易遗漏。

.. warning::

   为了安全起见，完成仓库迁移后，如果对安全性要求极高，可以把这个 classic Token 删掉，单独为后续的 ``Push Mirror`` 创建一个仅授权单一仓库且只有 ``Contents: Read and write`` 权限的 ``Fine-grained Token`` 。

.. figure:: ../../_static/devops/forgejo/new_migratation.png

   创建仓库迁移

在这里需要填写的是仓库地址，例如: ``https://github.com/huataihuang/cloud-atlas.git`` 以及前面在GitHub网站上创建的 token(classic)，然后勾选需要同步的内容(例如 wiki, issues...)

在采用 :ref:`forgejo_proxy` 之后，可以看到同步开始，但是如果仓库非常大的话，会出现 ``Clone timed out`` ，此时页面以及后台日志会提示:

.. literalinclude:: migrate_github_to_forgejo/time_out
   :caption: 同步超时

- 修订 ``app.ini`` 添加超时配置:

.. literalinclude:: migrate_github_to_forgejo/app_timeout.ini
   :caption: 在 ``app.ini`` 中添加　``git.timeout`` 配置

这里配置的时间单位是秒，所以数值 ``3600`` 代表１小时，这通常能够解决Forgejo同步默认600秒(10分钟)超时的问题。注意，修改以后需要重启Forgejo，并且可能需要清理上次同步失败的残留仓库。
