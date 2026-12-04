# Evidence Map

本文件记录可验证研究结论与原始结果文件之间的对应关系。

## 证据登记表

| 证据编号 | 支撑结论编号 | 生成入口 | 原始结果文件 | 证据类型 | 关键指标或数值 | 求解器与配置 | 状态 | 备注 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| E01 | C1 | `TMMTimeseries_case2bus.m`; `tests/run_stage0_numerics.m`; `tests/run_stage1_case2bus.m` | `result/01_consecutive_violation_ramping/case2bus/summary.txt`; `result/01_consecutive_violation_ramping/case2bus/run_manifest.json`; `tests/stage01/stage0_probability_errors.csv`; `tests/stage01/stage0_axis_errors.csv`; `tests/stage01/stage1_summary.csv` | 原理与求积基准核验 | 两节点高电压解最大残差 $3.61\times10^{-15}$ p.u.；$t_5$ 平方工程范围最大相对误差 $3.52\times10^{-15}$；两节点混合连续低电压二维反演与圆盘积分绝对差 $1.89\times10^{-15}$；近轴极限最大绝对误差 $2.05\times10^{-16}$ | 闭式两节点高电压解、`quadgk` 自适应求积、R `CompQuadForm` 1.4.4 Davies 对照 | supported | 已完成理论证明与双精度 MATLAB 数值核验 |
| E02 | C2 | `tests/run_n05_ieee14_weather.m` | `tests/block_tmm_weather/n05_ieee14_summary.csv`; `tests/block_tmm_weather/n05_ieee14_run.json`; `tests/block_tmm_weather/n05_coupled_block_tmm_report.md` | 先导验证与待建正式算例 | IEEE 14 节点先导局部映射电压坐标 RMSE 为 $1.13\times10^{-5}$ p.u.，16,800 个 PV 母线时段限幅状态与完整潮流一致 | MATPOWER 8.1 交流潮流、二阶局部电压映射、正定正则化 EM | running | 先导试验采用分量共同自由度，待建立正式算例入口核验分量独立自由度 |
| E03 | C3 | `tests/stage01_qaf_inversion.m`; `tests/run_stage1_case2bus.m` | `tests/stage01/stage01_numerical_report.md`; `tests/stage01/stage1_detail.csv` | 反演算法与合成过程验证 | 两节点 12 小时过程下加密前后低电压联合概率最大差 $1.67\times10^{-15}$，累计时长方差最大差 $7.11\times10^{-15}$ $\mathrm{h}^2$ | 单位区间有理变换 `quadgk`、单次实对称特征分解 Gil-Pelaez 与极坐标二维反演 | running | 求积收敛已验证，待补充输电网正式算例四项有符号误差分解 |
| E04 | C4 | `01_IDEA/derivation.md` | 待生成 `result/01_consecutive_violation_ramping/` 输电网爬坡与同期越限算例结果 | 正式算例待运行 | 待填 | MATPOWER 交流潮流、局部可行优化与凸松弛外界、一维与二维二次仿射反演 | scaffold | 理论公式已闭合，等待输电网算例实现与验证 |

## 图表证据包

每个正式算例在导出结果与图表后写出 `result/01_consecutive_violation_ramping/<case>/run_manifest.json`，记录入口命令、Git 状态、MATLAB 与平台信息、求解器可见性、配置、输入文件指纹、输出文件及图表证据路径。正式图通过 `TMMTimeseries_utils.plotting.save_figure` 导出至 `result/01_consecutive_violation_ramping/<case>/figures/`，包含 `.fig`、`.png`、`.svg`、`*_plot_data.csv`、`figure_manifest.jsonl` 和 `figure_check_report.md`。

## 结果解释

| 证据编号 | 支持的具体判断 | 工程场景和比较条件 | 论文中可使用的图表或数字 | 需要同步更新的文件 |
| --- | --- | --- | --- | --- |
| E01 | 单位区间有理变换自适应求积、单次特征分解一维反演与带轴可去极限的二维反演在可报告工程概率范围内达到双精度参考精度，并与两节点圆盘条件积分一致 | 两节点单平衡加单 PQ 系统，$z=0.08+\mathrm j0.06$ p.u.，电压下限 0.95 p.u.，可报告概率下限 $p_{\min}=10^{-6}$ | 求积基准最大相对误差与两节点圆盘对照绝对差 | `claims.md`; `TMMTimeseries_note.md` |
| E02 | 代表运行点二阶局部电压映射配合互补限幅核查可在重载切换工况外高精度恢复节点电压直角坐标，全过程单尺度建模避免分块交界爬坡相关性畸变 | IEEE 14 节点 12 小时天气过程先导比较，相同训练样本与 5,000 条 MATPOWER 8.1 完整交流潮流参照轨迹 | 局部映射 RMSE 与限幅一致性作为先导背景，正式正文数值待正式算例生成后填入 | `claims.md`; `TMMTimeseries_note.md` |
| E03 | 数值反演求积误差远小于统计分布拟合误差，TMM 与 GMM 在连续越限及累计时长均值方差上的差异反映了分布族尾部与跨时段高阶结构差异 | 同一全过程有效检验样本集 $\mathcal S_{\mathrm{proc}}$ 上的配对比较 | 待正式输电网算例完成后登记主图与主表 | `claims.md`; `figure_plan.md`; `TMMTimeseries_note.md` |
| E04 | 双时段增广电压二次仿射差分可统一评估输电断面爬坡、计及全网损耗变化之差的平衡机组爬坡不足、日前单节点筛查端点及多节点同期越限概率 | 固定日前计划基准与单平衡稳态规则 | 待正式输电网算例完成后登记 | `claims.md`; `figure_plan.md`; `TMMTimeseries_note.md` |

## 状态约定

| 状态 | 含义 |
| --- | --- |
| scaffold | 模板占位，还没有真实计算 |
| running | 正在计算或已完成先导验证、等待正式算例补充输出 |
| supported | 当前证据支撑对应结论 |
| weakened | 证据只支撑较弱版本的结论 |
| revised | 证据促使结论表述、工程场景或证据状态被修正 |
| archived | 曾经有用，但不再支撑当前论文主线 |
