.. _sway_disabe_touchpad:

==============================
Sway环境禁止触摸板
==============================

在 :ref:`sway_dwt` 已经实践了如何在输入时暂时(短暂地)禁止触摸板(以防误触)，并且结合了 :ref:`bt-keyboard-switcher` 设置快捷键来"一键禁止触摸板"。

还有一种常见的情况是使用外接鼠标时，希望完全禁止触摸板:

- 方法一: 采用 :ref:`sway_dwt` 中使用的快捷键来"一键禁止触摸板"

.. literalinclude:: sway_dwt/config_disable_touchpad
   :caption: 在sway配置中加入切换激活触控板配置

- 方法二: 配置Sway在接入外部鼠标的时候自动禁止触摸板:

.. literalinclude:: sway_disabe_touchpad/sway_config_disable_touchpad
   :caption: 配置为"接入外部鼠标的时候自动禁止触摸板"

- 方法三: 简单粗暴直接在配置中禁止触摸板:

.. literalinclude:: sway_disabe_touchpad/sway_config_disable_touchpad_all
   :caption: 简单粗暴直接在配置中禁止触摸板
