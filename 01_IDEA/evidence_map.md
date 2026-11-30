# 证据索引

| 证据编号 | 结论 | 当前依据 | 状态 |
| --- | --- | --- | --- |
| E01 | C1 | [两节点圆盘条件积分与反演等价证明](derivation.md#首时段条件分布及两种反演的等价证明)、[合成源荷输入](../data/case2bus/source_load.csv)及[算例入口](../TMMTimeseries_case2bus.m)。算例入口生成 `result/case2bus/run_manifest.json`、`period_voltages.csv` 和 `paired_voltages.csv`。 | 给定同一四维电压分布的反演等价性已由理论推导支持。MATLAB 数值核对待完成。 |
| E02 | C2 | [二阶局部电压映射推导](derivation.md)及 [N05 全过程混合建模验证](../tests/block_tmm_weather/n05_coupled_block_tmm_report.md)。 | IEEE 14 节点合成过程核对了 4,200 个系统时段的电压映射和限幅状态。真实天气过程的联合尾部精度尚待验证。 |
| E03 | C3 | [实二次仿射反演与窗口累计越限时长推导](derivation.md)。 | 已推导给定分布的矩恒等式。反演数值误差及配对完整潮流对比尚未验证。 |
| E04 | C4 | [断面爬坡、平衡机组缺额、单节点筛查及同期越限推导](derivation.md)。 | 已建立事件及参照公式。可行端点、爬坡重构与联合概率尚待输电网算例检验。 |

## 前期项目记录

相邻的 AQPPF_TMM 项目已有两节点及三节点的时序推导、四时段 IEEE 33 节点的合成场景结果。来源为原项目的 `01_IDEA/spatiotemporal_analytic_acppf_derivation_20261030.md`、`01_IDEA/case33_four_period_tail_protocol_20261104.md` 及 `01_IDEA/evidence_map.md`。四时段对比保持逐时源荷分布并匹配目标滞后相关系数，使用预先定义的下尾分位阈值。上述记录作为本项目立项参考，输电网多时段结果按本项目独立算例重新计算登记。
