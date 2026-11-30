# 研究结论及状态

| claimId | evidenceId | 可核查陈述 | primaryInnovationAxis | technicalObjectType | noveltyMode | lifecycleStage | manuscriptUse | evidenceState | evidenceBoundary |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| C1 | E01 | 固定平衡母线的两节点交流方程逐时求得高电压解，给定四维电压 Student-t 混合模型时，基于实二次仿射二维特征函数反演所得的两时段连续低电压概率与圆盘条件积分结果一致。 | technical-object | algorithm-solution | one-to-hundred | zero-to-one-first-run | supporting | theory-supported | 给定同一四维电压混合分布及严格低电压事件时，条件积分与特征函数反演的等价性已由理论推导支持。两节点合成轨迹的 MATLAB 数值核对尚待完成。 |
| C2 | E02 | 在含单平衡、PV 与 PQ 母线的输电网中，计及 PV 转 PQ 互补限幅状态核对的代表运行点二阶局部电压映射可由配对源荷序列恢复多时段节点电压直角坐标，并在同时保留目标二次项与一次项的子空间或主成分子空间内构建覆盖完整天气过程的多元 Student-t 混合模型；给定混合分量后，每条过程轨迹的全部时段共用一个随机尺度。 | technical-object | model-formulation | one-to-hundred | zero-to-one-explore | headline | unverified | N05 先导试验采用选定电压加平衡有功投影与分量共同自由度在 IEEE 14 节点合成过程中核对了局部映射，断面爬坡分位误差优于 GMM 而节点与支路连续越限及累计时长方差误差略大于 GMM；正式方法的分量独立自由度、PV 稳压设定值边界与多时滞尾部精度尚待验证。 |
| C3 | E03 | 基于条件高斯尺度混合、单位区间有理变换自适应尺度求积与一维、二维实二次仿射特征函数反演，可在无边界概率质量的阈值处无抽样计算同一设备同向相邻时段连续越限概率及计入评估窗口内全部时段对联合概率的累计越限时长均值与方差。 | technical-object | algorithm-solution | one-to-hundred | zero-to-one-explore | headline | unverified | 需以闭式 Student-t 平方尾概率、圆盘条件积分与秩退化输出检验数值反演误差，并在同一全过程有效样本集上报告相对完整交流潮流参照的有符号四项误差。 |
| C4 | E04 | 在统一日前计划基准与单平衡稳态规则下，由两时段交流约束可行性优化计算日前事前单节点爬坡筛查端点，再由双时段增广电压二次仿射反演比较随机量与给定阈值，同步计算输电断面有功爬坡越限、平衡机组未计划爬坡不足、单节点爬坡筛查指标以及节点大幅爬坡与关联支路过载、局部低电压或平衡机组爬坡速率越限的同期发生概率。 | technical-object | model-formulation | one-to-hundred | zero-to-one-explore | headline | unverified | 单节点端点比较限定为日前计划事前投影筛查指标；二维同期越限须单独核查节点有功二次仿射差分重建误差并与同一有效样本集上的完整交流潮流轨迹核对。 |
