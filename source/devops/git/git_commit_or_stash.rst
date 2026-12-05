.. _git_commit_or_stash:

=======================
Git提交变更或放弃变更
=======================

当我在不同的主机上修改我的git仓库文件时，有时候会因为忘记及时提交修改，而在另外一台主机上基于以前的提交做了变更修改并提交了仓库。此时 ``git pull`` 会出现合并冲突提示:

.. literalinclude:: git_commit_or_stash/git_error
   :caption: 修改冲突导致无法git pull

这种情况下，需要决定:

- 本地修改的文件是否要继续提交
- 本地修改的文件是否要放弃提交(回滚)
- **推荐** Stash修改内容(本地保留变更，以便后续合并到主干)

方法一:提交修改的文件
=========================

如果能确定本地文件可以提交覆盖远程文件，则执行:

.. literalinclude:: git_commit_or_stash/commit
   :caption: commit本地修改过的文件

此时如果直接执行 ``git push`` 会被远程仓库拒绝，因为git会发现远程仓库有本地没有的新提交(也就是之前　``git pull`` 想要拉取的更新)。为防止提交把别人的提交覆盖调，git会中断推送，并提示 ``Updates were rejected because the remote contains work that you do not have locally`` (更新被拒绝，因为远程仓库包含你本地尚不存在的提交)。

此时完整的流程必须在 ``commit`` 之后、 ``push`` 之前 **再执行一次 git pull** 。如果远程和你修改的同一个文件的同一位置，就会提示手工解决冲突，解决以后再次执行 ``add`` 和 ``commit`` 。

只有解决了冲突之后执行 ``git push`` ，由于本地已经包含了远程的最新代码， ``git`` 才会允许推送。

方案二:放弃本地文件修改
=========================

.. warning::

   只有 **百分百确定** 本地文件修改已经没用不需要保留，才能使用这个方法

- 预览特定文件的改动，查看修改:

.. literalinclude:: git_commit_or_stash/diff
   :caption: 检查特定文件的修改

.. note::

   如果已经运行过 ``git add`` 将文件加入了暂存去，则需要改成:

   .. literalinclude:: git_commit_or_stash/diff_staged
      :caption: 对比暂存区中文件的修改

如果上述对比确认本地修改内容不需要保留，则使用 ``git checkout`` 或 ``git restore`` 将本地文件修改内容抛弃:

.. literalinclude:: git_commit_or_stash/git_restore
   :caption: 恢复本地文件的之前状态

此外，如果本地有很多修改过的文件，想要 **一次性都放弃修改** ，可以执行 ``git reset`` :

.. literalinclude:: git_commit_or_stash/git_reset
   :caption: 完全放弃本地所有修改

.. warning::

   ``git reset --hard`` 会 **一键清空** 所有本地未提交的修改，把整个项目恢复到最近一次提交时的状态。这个命令要 **谨慎使用** 。

方案三:stash暂存本地修改
==========================

.. note::

   使用 ``git stash`` 是 **最安全稳妥的选择** ，能够完整保留本地修改并顺利拉取远程更新。

- 暂存本地修改:

.. literalinclude:: git_commit_or_stash/stash
   :caption: 暂存本地修改

此时会提示:

.. literalinclude:: git_commit_or_stash/stash_output
   :caption: 提示暂存本地修改成功

- 现在就可以无阻碍地拉取远程主干的最新更新:

.. literalinclude:: git_commit_or_stash/pull
   :caption: 拉取远程主干更新

拉取时会提示哪些文件更新，不会再报之前的错误

- 恢复刚才的本地修改:

.. literalinclude:: git_commit_or_stash/pop
   :caption: 将暂存的修改重新取出应用到最新代码上

此时有两种情况:

- 情况Ａ: 没有冲突，终端直接输出 ``Dropped refs/stash@{0}`` ，没有出现 ``CONFLICT`` ，此时 ``git`` 会自动合并

- 情况B: 发生代码冲突

.. literalinclude:: git_commit_or_stash/conflict
   :caption: 代码冲突
   :emphasize-lines: 2

- 使用编辑器打开 ``source/linux/alpine_linux/alpine_sway.rst`` 可以看到类似如下内容:

.. literalinclude:: git_commit_or_stash/conflict_src
   :caption: 代码冲突内容

- 手动删除 ``<<<<<<< Updated upstream`` , ``=======`` 和 ``>>>>>>> Stashed changes`` 这三行标记， **保留最终想要的内容并保存文件** 。

- 因为发生冲突时 ``git stash pop`` 不会自动删除暂存记录，所以解决冲突以后需要手动运行一次清理命令:

.. literalinclude:: git_commit_or_stash/drop
   :caption: 手动清理自动暂存记录

输出显式清理了stash标记:

.. literalinclude:: git_commit_or_stash/drop_output
   :caption: 手动清理自动暂存记录的输出信息

- 检查文件内容无误之后，将合并好的最终版本提交到远程仓库:

.. literalinclude:: git_commit_or_stash/push_final
   :caption: 最终版本推送

参考
=======

- `Git commit your changes or stash them before you can merge Solution <https://careerkarma.com/blog/git-commit-your-changes-or-stash-them-before-you-can-merge/>`_
