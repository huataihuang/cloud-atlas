.. _connectx_4_lx_temperature_control:

====================================
Mellanox ConnectX-4 Lx 以太网卡温控
====================================

控制芯片温度
==============

虽然 ConnectX-4 Lx 的绝对功耗不高（典型值约 8W~12W），但它本身是为服务器机箱的高风压强制风道设计的被动散热卡，在普通家用机箱或 Oculink 外置开放环境下缺乏定向气流时，散热片表面温度会迅速升至 65°C~80°C，摸起来就会非常烫手:

- **依赖服务器暴力风道** : ConnectX-4 Lx 芯片的发热量集中在指甲盖大小的 ASIC 核心上，原厂仅配备了一块面积较小的被动铝制散热片，默认假设机箱内有前后贯穿的强力气流（通常要求 ``200+ LFM 风速`` ）持续带走热量。
- **双口同时激活并连接线缆** ：当两个 SFP28 端口都插上线缆并处于 LINK_UP 状态时，内置的 SerDes 收发器和 PHY 芯片处于全速工作状态，比空载时功耗更高。
- 对于网络 ASIC 芯片来说，最高安全结温（Tj Max）通常在 105°C 左右；虽然在个人电脑上无风扇也能正常跑测试(60°C ~ 80°C)，但长期满载建议加装散热；超过 85°C ~ 95°C时，• 过热风险较高，芯片可能触发内部热保护降频（这也会间接影响链路稳定性或吞吐），甚至导致光模块/DAC 寿命缩短。

检测温度
==========

- 使用 sensors(需安装 ``lm-sensors`` )

.. literalinclude:: connectx_4_lx_temperature_control/sensors
   :caption: 通过sensors来查看Mellanox ConnectX-4 Lx的芯片温度

输出可以看到没有加装散热风扇时温度达到67°C

.. literalinclude:: connectx_4_lx_temperature_control/sensors_output
   :caption: Mellanox ConnectX-4 Lx的芯片温度 67°C，最高安全结温（Tj Max）是105°C

- 另外，无需安装软件，页可以直接读取内核 ``hwmon`` 接口:

.. literalinclude:: connectx_4_lx_temperature_control/hwmon
   :caption: 通过内核 ``hwmon`` 接口获取ConnectX-4 Lx温度

降温建议
==========

- 直接加装小风扇：买一个 4cm × 4cm（4010 或 4020）的 5V/12V 静音小风扇，用扎带或耐高温双面胶直接固定在网卡的散热片上吹风，核心温度通常能瞬间从 75°C 降到 45°C 左右。
- 更换老化硅脂：二手淘汰下来的 ConnectX-4 Lx 往往已经服役 5~8 年，原厂散热片底下的导热硅脂大概率已经干硬粉化。如果动手能力允许，拆下两个塑料卡扣清理掉干硅脂，重新涂抹一点普通 CPU 硅脂（如信越 7921 或利民 TF7），散热效率会明显改善。
