# 证据索引

| 证据编号 | 结论 | 当前依据 | 状态 |
| --- | --- | --- | --- |
| E01 | C1 | [合成源荷输入](../data/case2bus/source_load.csv)、[算例入口](../TMMTimeseries_case2bus.m)及[交流方程与概率推导](derivation.md)。执行后生成 `result/case2bus/run_manifest.json`、`period_voltages.csv` 和 `paired_voltages.csv`。 | 已核对两节点公式、数据和调用关系；二次仿射反演对照与 MATLAB 运行待验证。 |
| E02 | C2 | [研究目的](story.md)分阶段验证第 2 项与待扩充的输电网局部电压映射及短时间窗正定 Student-t 混合推导。 | 理论起草准备就绪，代码尚未实现，尚未验证。 |
| E03 | C3 | [研究目的](story.md)分阶段验证第 3 项与待扩充的一维、二维实二次仿射反演及窗口累计越限时长推导。 | 理论起草准备就绪，代码尚未实现，尚未验证。 |
| E04 | C4 | [研究目的](story.md)第 3 条范围边界与待扩充的输电断面爬坡越限、单节点筛查区间及多节点同期越限诊断推导。 | 事件定义与核验口径已确定，代码尚未实现，尚未验证。 |

## 前期项目记录

相邻的 AQPPF_TMM 项目已有两节点及三节点的时序推导、四时段 IEEE 33 节点的合成场景结果。来源为原项目的 `01_IDEA/spatiotemporal_analytic_acppf_derivation_20261030.md`、`01_IDEA/case33_four_period_tail_protocol_20261104.md` 及 `01_IDEA/evidence_map.md`。四时段对比保持逐时源荷分布并匹配目标滞后相关系数，使用预先定义的下尾分位阈值。上述记录作为本项目立项参考，输电网多时段结果按本项目独立算例重新计算登记。
