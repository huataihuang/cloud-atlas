.. _macos_caffeinate:

=============================
macOS阻止休眠工具caffeinate
=============================

在大型程序编译时，可能需要花费大量时间，此时如果对电脑没有操作，系统会自动锁屏甚至进入睡眠(Sleep)状态。 **仅自动锁屏（关闭显示器）不会导致编译挂起，但如果系统随后进入睡眠（Sleep）状态，编译进程就会被暂停。**

.. note::

   系统进入睡眠（System Sleep）后，系统触发整机休眠，切断对 CPU 和外设的供电以省电。编译任务会 **立即挂起(暂停)** 所有用户进程都会被冻结在内存中，直到唤醒电脑后才会从断点继续执行。

.. warning::

   如果编译过程中涉及网络连接（例如 :ref:`mise` 或 ``ruby-build`` 正在下载源码包或依赖），系统睡眠会导致网络连接断开，唤醒后可能会直接报错中断。

防止长时间编译时系统睡眠
=========================

对于长时间编译，建议在执行命令时配合 macOS 自带的 ``caffeinate`` 命令，强制阻止系统在任务结束前进入睡眠(同时允许显示器正常熄灭省电)

.. literalinclude:: macos_caffeinate/caffeinate
   :caption: 使用 ``caffeinate`` 阻止系统进入睡眠

- ``-i`` 参数: 阻止系统进入空闲睡眠( ``Idle Sleep`` )，但允许屏幕正常关闭和锁屏，既安全又不影响后台编译。
- 自动释放：一旦 ``mise install`` 执行完毕（无论成功还是失败）， ``caffeinate`` 会自动退出，系统恢复原有的节能与睡眠策略。

结合 :ref:`tmux` 使用 ``caffeinate``
========================================

使用以下命令在后台创建一个名为 ``mise-build`` 的 :ref:`tmux` 会话，同时利用 ``caffeinate -i`` 阻止系统睡眠，并将编译日志完整记录到文件中:

.. literalinclude:: macos_caffeinate/tmux
   :caption: tmux + caffeinate

- ``-d -s mise-build`` ：在后台静默创建会话（ **Detached 模式** ），不占用当前终端，也不会因为不小心关闭终端窗口而中断任务。
- ``caffeinate -i`` ：在命令执行期间阻止系统空闲睡眠（允许屏幕正常关闭锁屏），命令结束（无论成功或报错）后自动释放睡眠锁。
- ``> /tmp/mise-ruby.log 2>&1`` ：将标准输出和编译报错信息全部写入 ``/tmp/mise-ruby.log`` 方便随时排查，且任务完成后 tmux 会话会自动退出释放资源。

增加macOS通知
==================

可以直接在 ``tmux`` 命令末尾通过逻辑运算符连接 macOS 自带的 ``osascript`` 命令，实现编译成功或失败时的自动弹窗与声音提醒

.. literalinclude:: macos_caffeinate/tmux_osascript
   :caption: 增加通知功能

- 状态分流（ ``&&`` 与 ``||`` ）： ``&&`` 仅在 mise install 返回状态码 0（完全成功）时触发成功通知；若编译中断或报错（非 0 状态码），则跳过成功提示并执行 ``||`` 后的失败警告。
- 原生通知调用（ ``osascript`` ）：直接调用 macOS 系统的 AppleScript 引擎弹出横幅通知，无需安装任何第三方 CLI 通知工具。
- 内置提示音（ ``sound name`` ）：使用 macOS 系统 ``/System/Library/Sounds/`` 目录下的内置音效， ``Glass`` 为清脆的完成音， ``Basso`` 为低沉的报错提示音（如不需要声音可直接删去 ``sound name "..."`` 部分）。
- 允许通知权限：首次触发 ``osascript`` 通知时，macOS 可能会弹出“Script Editor（脚本编辑器）想要发送通知”的确认框，点击允许即可正常显示横幅；若未看到横幅，可在系统设置的 ``Notifications`` （通知） ->  ``Script Editor`` 中开启横幅提醒。
