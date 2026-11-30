# 证据索引

| 证据编号 | 结论 | 当前依据 | 状态 |
| --- | --- | --- | --- |
| E01 | C1 | [两节点圆盘条件积分与反演等价证明](derivation.md#首时段条件分布及两种反演的等价证明)、[合成源荷输入](../data/case2bus/source_load.csv)及[算例入口](../TMMTimeseries_case2bus.m)。算例入口生成 `result/case2bus/run_manifest.json`、`period_voltages.csv` 和 `paired_voltages.csv`。 | 给定同一四维电压分布的反演等价性已由理论推导支持。MATLAB 数值核对待完成。 |
| E02 | C2 | [二阶局部电压映射与子空间混合建模推导](derivation.md)及 [N05 全过程混合建模先导验证](../tests/block_tmm_weather/n05_coupled_block_tmm_report.md)。 | N05 先导试验采用共同自由度与专用条件积分核对了合成过程电压映射及断面爬坡分位数；正式稿的分量独立自由度、PV 稳压设定值边界与通用二维反演尚待检验。 |
| E03 | C3 | [单位区间自适应尺度求积、实二次仿射反演与累计越限时长推导](derivation.md)。 | 已建立解析公式与坐标轴可去极限；闭式重尾基准、反演容差及同一全过程有效样本集上的配对潮流对比尚待验证。 |
| E04 | C4 | [断面爬坡、平衡机组闭矩形与条件缺额、事前单节点筛查及同期越限推导](derivation.md)。 | 已建立日前事前投影筛查端点界、首时段平衡出力线性观测条件混合及参照公式；输电网算例检验尚待完成。 |

## 前期项目记录

相邻的 AQPPF_TMM 项目已有两节点及三节点的时序推导、四时段 IEEE 33 节点的合成场景结果。来源为原项目的 `01_IDEA/spatiotemporal_analytic_acppf_derivation_20261030.md`、`01_IDEA/case33_four_period_tail_protocol_20261104.md` 及 `01_IDEA/evidence_map.md`。四时段对比保持逐时源荷分布并匹配目标滞后相关系数，使用预先定义的下尾分位阈值。上述记录作为本项目立项参考，输电网多时段结果按本项目独立算例重新计算登记。
