# 基于时序交流概率潮流的输电网连续越限与节点爬坡不足风险评估

## 摘要（Abstract）

## 关键词（Keywords）

## 引言（Introduction）

高比例风电与光伏并入环网输电系统后，气象锋面与云团移动会在相邻调度时段内引起多场站有功出力的同步大幅偏离，场站按给定功率因数、恒电压控制或无功限幅规则运行时还会伴随无功注入或端电压状态变化。输电网跨时段运行安全校核需要评估三类时间耦合风险问题。第一类问题为同一母线电压幅值或同一支路与输电断面指定端潮流在相邻时段连续越过同侧运行限值，并在给定观察窗口内累积越限时长 [@RefQA01; @RefTS17]。第二类问题为给定日前计划基准运行方式下，输电断面指定端跨时段实际有功变化超过允许爬坡限值，或平衡机组承担的未计划有功爬坡超出扣除计划爬坡后的剩余调节裕度 [@RefRF02; @RefRF20]。第三类问题为非平衡源荷母线的未计划净负荷爬坡超出单节点交流可行爬坡筛查端点，或在全网多节点同期随机扰动下分别与指定受检时段的关联支路过载、局部低电压或平衡机组爬坡越限同期发生 [@RefRF18; @RefRF19]。上述三类问题的发生概率与严重程度同时取决于源荷跨时段尾部依赖结构与交流潮流非线性传递关系 [@RefRF17]。

准静态时间序列分析沿给定源荷序列依序求解稳态交流潮流并更新调压控制状态 [@RefQA01; @RefTS17]。为减少长序列中的完整潮流求解次数，向量量化方法保留原始时序位置而以少量代表工况的潮流解替换原工况结果 [@RefQA02]，线性灵敏度方法利用功率注入与控制状态对电压的一阶偏导数近似序贯电压响应 [@RefQA03]，拉格朗日多项式插值方法利用相邻前序工况构造电压初值并结合前推回代潮流减少迭代次数 [@RefQA08]。在输电网小概率过载评估中，结合高斯过程代理与越限阈值附近精确交流潮流重算的筛选机制能够大幅削减单断面完整交流潮流调用次数 [@RefB01; @RefB02]。面向跨时段连续越限与多时段爬坡校核时，直接开展序贯蒙特卡洛仿真仍需对大量配对轨迹逐时段求解交流潮流 [@RefPC07; @RefF01]，代表工况替换与固定点一阶灵敏度在运行限值附近的近似偏差则可能使估计越限概率偏高或偏低，并改变相邻时段越限的起止判定。

随机过程与马尔可夫状态转移方法将源荷序列的时间统计关系传递至电网状态变量。向量自回归滑动平均模型可结合固定运行点一阶交流近似或直流潮流导出电压与支路潮流的滞后协方差及平均过载持续时间 [@RefTS01; @RefTS15]，广义动态因子模型通过提取公共动态因子生成风电与负荷相关轨迹 [@RefTS06]。有限状态马尔可夫链与频率持续时间法可由状态概率、一步或多步状态转移矩阵结合潮流灵敏度计算跨越限值的频率、平均持续时长及相邻两时段同时越限概率 [@RefPC01; @RefTS14; @RefTS03]。在输电网重载与大幅波动工况下，直流潮流忽略了无功潮流与节点电压幅值变化，固定运行点一阶交流线性化保留了电压与无功的一阶响应，仍未计及电压压降与有功损耗的二阶曲率项以及无功触限引发的 PV 节点转为 PQ 节点约束切换 [@RefA03; @RefMT04; @RefMT06]；有限离散状态划分对越限阈值两侧的分辨粒度及对极端重尾状态的保留能力，也直接制约相邻时段联合尾概率的计算精度。

时空轨迹抽样与数据驱动时序随机潮流方法从多场站历史观测构建多时段不确定性传播链路。非可分离时空协方差函数刻画随场站空间组合变化的线性时滞相关，本身并不蕴含尾部依赖，搭配高斯 Copula 抽样时在相关系数绝对值小于一条件下渐近尾部依赖系数仍为零 [@RefSC01; @RefTS04; @RefSC03]；有限自由度 t Copula 可表征多场站尾部的同步极端偏离 [@RefTS16]，由生成轨迹获取电网跨时段联合风险仍需逐时调用交流潮流或额外构建高精度多时段潮流代理。稳健高斯过程时序随机潮流模型由配对的功率注入与同步电压相量量测训练回归映射，并显式定义了不同测试输入之间的预测协方差 [@RefTS12]，分位数回归结合概率潮流方法检验了同一时刻多支路电流的同时越限 [@RefD04]。在规划与预想运行方式校核中通常缺少全网同步电压相量历史量测，且既有数据驱动时序潮流研究主要验证逐时节点电压边缘预测精度，尚未针对同一轨迹配对时段的电压联合尾部及相邻时段连续越限概率开展解析求值。

计及网络约束的爬坡灵活性研究已建立多时段供需匹配与可送达性优化模型 [@RefRF01; @RefRF17]。Fang 等在多时段调度优化中同时纳入风荷时空相关性、按上下调方向区分的机组响应策略与输电线路可送达性约束 [@RefRF20]，Awadalla 与 Bouffard 通过逆优化在净需求空间刻画受输电与爬坡限制的可行灵活性域 [@RefRF18]，Song 等构建了计及输电网络灵活性传递能力的机会约束经济调度模型 [@RefRF19]，Riaz 与 Mancarella 基于交流最优潮流定义了配电资源聚合端口在热稳与电压约束下的节点运行包络 [@RefRF04]。将上述灵活性概念引入时序交流概率潮流开展风险评估时，须明确区分单平衡稳态潮流下的内生爬坡量、单节点固定基准筛查与多节点同期越限诊断。在非平衡 PV 与 PQ 母线上，未计划有功净注入爬坡由输入序列相对于日前计划基准直接确定，全网交流有功损耗跨时段变化连同非平衡母线未计划净有功偏差共同汇入平衡母线有功出力。既有基于直流潮流的灵活性评估尚未在统一时序交流概率潮流模型下解析计算输电断面与平衡机组的爬坡越限风险、固定基准下的单节点爬坡筛查指标以及同期扰动下节点大幅爬坡与支路过载或平衡越限的同现概率 [@RefRF03; @RefRF20]。

节点电压直角坐标下的交流潮流二次表达为解析传播跨时段不确定性提供了代数基础 [@RefCN15; @RefTS08]。在完整电压坐标下，节点有功无功、电压幅值平方、支路指定端有功无功及电流幅值平方均为纯实二次型；消去固定平衡母线坐标或采用带均值子空间重构电压后，上述电气量统一保持含二次项、一次项和常数项的实二次仿射形式，且高斯随机向量下多个二次型的联合分布具有特征函数积分表达 [@RefCN15; @RefTS08]。将该框架由单时段配电网高斯混合传播拓展至输电网时序概率潮流与爬坡风险评估，需要解决三项关键问题。第一，需在仅给定配对源荷功率序列与单平衡母线规则下，建立区分 PV 稳压状态与 PV 节点转为 PQ 节点限幅状态的二阶局部电压映射 [@RefMT04; @RefMT06]，以减少完整交流潮流求解次数并控制电压重建误差。第二，覆盖完整天气过程的多时段全网电压直接拼接会使待估散布矩阵维数随节点数和时段数成倍扩大，在有限历史轨迹样本下易引发秩亏，按互不重叠短时间窗独立建模则会丢失窗口交界处的跨时段相关性并低估累计越限时长方差；在覆盖完整天气过程的目标电气量关联电压坐标子空间或主成分子空间内采用特征值下界正则化拟合多元 Student-t 混合模型，可在保证各分量散布矩阵正定的前提下通过各分量的独立自由度与全过程共享随机尺度刻画跨时段尾部同现结构 [@RefMT05; @RefTS10; @RefTS11]，其在工程限值附近的联合尾部精度可与同样本同子空间的高斯混合模型直接对比检验。第三，需在给定的单平衡稳态运行规则下统一跨时段连续越限、窗口累计越限时长、单节点爬坡筛查与多节点同期越限诊断的事件定义，确保解析积分结果与配对轨迹完整交流潮流基准核对同一事件。

本文提出一种面向环网输电系统的时序二次仿射交流概率潮流方法，在不引入一次或二次调频控制及事后最优潮流再调度的固定单平衡稳态规则下，解析计算多时段潮流量联合分布、连续越限及爬坡风险指标。本文的主要贡献如下。

1. 提出计及无功限幅状态划分的输电网二阶局部电压映射与覆盖完整天气过程的多时段节点电压子空间 Student-t 混合建模方法。针对给定单平衡母线与配对源荷功率序列的输入条件，联合 PQ 节点功率方程与 PV 节点有功及端电压幅值平方方程推导代表运行点二阶局部电压映射，对跨越发电机无功上下限的工况执行 PV 节点转为 PQ 节点分状态映射或重求完整交流潮流；在目标电气量关联电压坐标子空间或主成分子空间内通过正定正则化估计各分量的散布矩阵与独立自由度，使各混合分量在完整天气过程中共享一个随机尺度，并在按时间块隔离的独立检验轨迹上与同样本、同子空间的高斯混合模型定量对比工程阈值处的联合尾部误差。
2. 建立基于条件高斯尺度混合与一维、二维实二次仿射特征函数反演的多时段潮流量分布、相邻时段连续越限及窗口累计越限时长解析计算方法。保留消去固定坐标与子空间重构产生的一次项和常数项，固定设备、计量端与越限方向，通过外层广义 Gauss-Laguerre 尺度积分嵌套内层特征函数反演求解单时段越限概率、兼容零点概率质量的一般损失分布期望越限量与条件风险价值以及相邻两时段同向连续越限概率；进一步汇总窗口内全部时段对的联合越限概率，导出有界指示变量构成的窗口累计越限时长均值与方差。
3. 建立统一日前计划基准与单平衡稳态规则的输电断面爬坡越限、单节点爬坡不足筛查及多节点同期越限解析诊断方法。利用双时段增广电压二次仿射差分一维反演，直接计算输电断面指定端有功爬坡越限概率以及内生包含全网交流损耗变化的平衡母线未计划有功爬坡不足风险。针对非平衡源荷汇集节点，首先固定其余母线于日前计划基准，在扣除计划爬坡后的两时段交流约束可行集上求取最小与最大允许有功变化端点作为单节点爬坡不足筛查阈值；进而在双时段增广电压模型上用节点有功二次仿射差分重建节点未计划爬坡增量，经二维二次仿射联合反演计算节点大幅爬坡与关联支路过载、局部低电压或平衡机组爬坡越限的同期发生概率，按同一单平衡稳态规则在配对完整交流潮流轨迹上逐项核对电压重建误差与同现概率精度。

## 模型与方法（Model and Method）

### 交流潮流二次表达与局部电压映射（Quadratic-Affine AC Power Flow Representation and Local Voltage Mapping）

设母线集合为 $\mathcal B=\{0,\ldots,n-1\}$，母线 $0$ 为唯一平衡母线。时段 $t$ 的节点净有功注入 $P_{i,t}$ 以节点向网络送出为正，等于该节点总发电减去总用电。净负荷 $N_{i,t}=-P_{i,t}$ 以网络向节点供电为正。节点净无功注入 $Q_{i,t}$ 采用与 $P_{i,t}$ 相同的参考方向。潮流方程统一使用标幺值，功率基准为 $S_{\mathrm B}$。日前计划量以上标 $\mathrm{da}$ 标识。给定网络拓扑和支路参数，计划轨迹与各随机轨迹使用同一平衡母线、节点设定值和无功限幅规则。每一时段在给定源荷注入下求解稳态交流潮流，平衡母线承担净注入偏差及交流有功损耗的变化。调频及事后再调度属于本模型范围之外的控制过程。

| 母线类型 | 已知设定量 | 待求状态量和输出 |
| --- | --- | --- |
| 平衡母线 | 电压幅值及参考相角。 | 净有功和净无功注入由交流潮流确定。 |
| PV 发电机母线 | 净有功注入、设定电压幅值及发电机无功上下限。 | 电压相角与净无功注入待求，并由已知无功分量换算发电机无功出力。 |
| PQ 源荷母线 | 净有功和净无功注入。 | 电压幅值与相角待求。 |

令 $\boldsymbol V_t=\boldsymbol e_t+\mathrm j\boldsymbol f_t$，完整电压坐标为 $v_t=[\boldsymbol e_t^{\mathsf T},\boldsymbol f_t^{\mathsf T}]^{\mathsf T}$。暂略去时标。单位向量 $h_i$ 选择母线 $i$，向量 $a_i=[h_i^{\mathsf T},0]^{\mathsf T}$ 与 $b_i=[0,h_i^{\mathsf T}]^{\mathsf T}$ 分别选择其实部与虚部。若节点导纳矩阵为 $Y=G+\mathrm j B$，则节点电流实部和虚部分别为 $c_i^{\mathsf T}v$ 与 $d_i^{\mathsf T}v$，其中 $c_i^{\mathsf T}=[h_i^{\mathsf T}G,-h_i^{\mathsf T}B]$，$d_i^{\mathsf T}=[h_i^{\mathsf T}B,h_i^{\mathsf T}G]$。定义 $\operatorname{sym}(M)=(M+M^{\mathsf T})/2$。由复功率 $V_i\overline{(Y\boldsymbol V)_i}$ 得到以下三个实对称矩阵 [@RefCN15; @RefTS08]。

$$
\begin{aligned}
M_{P_i}&=\operatorname{sym}(a_i c_i^{\mathsf T}+b_i d_i^{\mathsf T}),&
M_{Q_i}&=\operatorname{sym}(b_i c_i^{\mathsf T}-a_i d_i^{\mathsf T}),\\
M_{U_i}&=a_i a_i^{\mathsf T}+b_i b_i^{\mathsf T},&
(P_i,Q_i,U_i)&=(v^{\mathsf T}M_{P_i}v,\ v^{\mathsf T}M_{Q_i}v,\ v^{\mathsf T}M_{U_i}v).
\end{aligned}
$$

$U_i=|V_i|^2$ 为节点电压幅值平方。对支路 $\ell$ 的指定端 $m$，令 $i(\ell,m)$ 为该端母线，端电流以母线流入支路为正。支路模型的端电流导纳行为 $y_{\ell m}=g_{\ell m}+\mathrm j b_{\ell m}$。线路充电导纳、变压器变比和移相均由相应端的导纳行计入。令 $c_{\ell m}^{\mathsf T}=[g_{\ell m},-b_{\ell m}]$，$d_{\ell m}^{\mathsf T}=[b_{\ell m},g_{\ell m}]$，并令 $i=i(\ell,m)$。三个支路输出分别为 $v^{\mathsf T}M_{P_{\ell m}}v$、$v^{\mathsf T}M_{Q_{\ell m}}v$ 和 $v^{\mathsf T}M_{J_{\ell m}}v$，对应的矩阵为

$$
\begin{aligned}
M_{P_{\ell m}}&=\operatorname{sym}(a_i c_{\ell m}^{\mathsf T}+b_i d_{\ell m}^{\mathsf T}),\\
M_{Q_{\ell m}}&=\operatorname{sym}(b_i c_{\ell m}^{\mathsf T}-a_i d_{\ell m}^{\mathsf T}),\\
M_{J_{\ell m}}&=c_{\ell m}c_{\ell m}^{\mathsf T}+d_{\ell m}d_{\ell m}^{\mathsf T}.
\end{aligned}
$$

$J_{\ell m}=|I_{\ell m}|^2$ 为端电流幅值平方。对输电断面 $\mathcal I$，每条支路选定一个计量端 $m_\ell$，$\eta_\ell\in\{-1,1\}$ 将端功率的参考方向换算为断面参考方向。断面有功及全网交流有功损耗的矩阵为

$$
M_{\mathcal I}=\sum_{\ell\in\mathcal I}\eta_\ell M_{P_{\ell m_\ell}},
\qquad
M_{\mathrm{loss}}=\sum_{i\in\mathcal B}M_{P_i}.
$$

全网损耗包括节点导纳模型内的支路及并联元件有功耗散。若断面两侧分别按同一输送方向计量，两侧计量值之差等于该断面所计支路的两端有功注入之和。若变压器变比或并联投切电纳随日前计划按时段给定，上述二次型矩阵相应带时段下标 $t$。

将平衡母线相量写入固定向量 $v_t^0$，用嵌入矩阵 $E$ 将其余母线的 $d=2(n-1)$ 个电压坐标 $x_t$ 恢复至完整坐标，即 $v_t=v_t^0+Ex_t$。对任一时段，在消去平衡母线后取 $g=v_t^0$、$T=E$、$z=x_t$。在后续多时段子空间重构中，$g$ 包含重构均值，$T$ 包含相应时段的重构矩阵，$z$ 为全过程子空间坐标向量。两种情形均满足 $v_t=g+Tz$，故任一上述输出可写为

$$
q(z)=z^{\mathsf T}Az+2b^{\mathsf T}z+c,\qquad
A=T^{\mathsf T}MT,\quad b=T^{\mathsf T}Mg,\quad c=g^{\mathsf T}Mg.
$$

固定平衡母线相量及重构均值通过一次项与常数项进入后续概率计算。功率输出采用 MW 时，将相应三个系数同时乘以 $S_{\mathrm B}$。

为由配对源荷输入求取 $x_t$，按 PV 稳压、上限限幅及下限限幅的母线组合 $\varrho$ 建立节点方程。$\mathcal V_\varrho$ 表示当时稳压的 PV 母线，$\mathcal L_\varrho^+$ 与 $\mathcal L_\varrho^-$ 表示固定于无功上限和下限的母线，$\mathcal Q$ 表示原有 PQ 母线。按固定母线顺序堆叠左侧的 $P_i(x_t)$，$i\ne 0$，以及 $\mathcal Q$ 和 $\mathcal L_\varrho^\pm$ 的 $Q_i(x_t)$ 与 $\mathcal V_\varrho$ 的 $U_i(x_t)$，得到 $F_{\varrho,t}(x_t)=u_{\varrho,t}$。右侧 $u_{\varrho,t}$ 依次取给定净有功、给定净无功、限幅节点净无功及设定电压幅值平方。若 $Q_{i,t}^{\mathrm{oth}}$ 为除受控发电机以外的已知净无功注入，则 $Q^G_{i,t}=Q_i(x_t)-Q_{i,t}^{\mathrm{oth}}$。维持设定电压所需 $Q^G_{i,t}$ 越过上限或下限时，将该节点的方程由 $U_i(x_t)=(V_{i,t}^{\mathrm{set}})^2$ 换为

$$
Q_i(x_t)=Q_{i,t}^{\mathrm{oth}}+\overline Q_{i,t}^{G}\quad\text{或}\quad
Q_i(x_t)=Q_{i,t}^{\mathrm{oth}}+\underline Q_{i,t}^{G}.
$$

采用稳压及限幅状态与电压偏差相容的稳态规则。上限限幅状态要求 $U_i\le (V_{i,t}^{\mathrm{set}})^2$，下限限幅状态要求 $U_i\ge (V_{i,t}^{\mathrm{set}})^2$，等号处可按统一容差确定状态。多个母线限幅时同时更新其方程 [@RefMT04]。

对时段 $t$ 的给定平衡相量与方程组合 $\varrho$，在训练典型运行域内用完整交流潮流求得代表解 $\bar x$ 及对应设定 $\bar u$，以下略去代表量的时段与状态下标。记 $K_\varrho=\partial_xF_{\varrho,t}(\bar x)$，$H_{\varrho,j}$ 为第 $j$ 个左侧二次函数对 $x$ 的 Hessian 矩阵。令 $\mathcal H_\varrho[h,h]$ 的第 $j$ 个元素为 $h^{\mathsf T}H_{\varrho,j}h$。当 $K_\varrho$ 非奇异且轨迹处于该连续解支上时，对节点方程展开并按设定增量的阶次比较各项，得到

$$
h=K_\varrho^{-1}(u_{\varrho,t}-\bar u),\qquad
\widetilde x_t=\bar x+h-\tfrac12 K_\varrho^{-1}\mathcal H_\varrho[h,h].
$$

一阶项满足线性增量方程，二阶项抵消该增量在节点方程中产生的二次残差。固定状态域内的局部截断误差为 $O(\|u_{\varrho,t}-\bar u\|^3)$，状态切换后采用新状态的方程和代表解 [@RefMT06]。

以 $F_{\varrho,t}(\widetilde x_t)-u_{\varrho,t}$ 核对各有功、无功及电压幅值平方方程，分别采用 $\varepsilon_P$、$\varepsilon_Q$、$\varepsilon_U$ 容差。若稳压状态的无功上下限余量小于预设余量 $\varepsilon_{\mathrm{sw}}$，或限幅状态的电压幅值平方偏差绝对值小于 $\varepsilon_U$ 或符号不相容，则复核限幅状态。若新状态有相应代表解且残差和状态判据均通过，接收新状态的局部解。超出代表运行域、雅可比矩阵病态、残差超限、限幅状态不确定或缺少新状态代表解时，用同一设定重算完整交流潮流并核对所选解支。运行电压和支路潮流越限随所求得电压记录。

逐轨迹和时段登记原输入、使用的求解方式、残差、限幅母线及限幅方向。限幅比例以有效时段数为分母，同时报告完整潮流重算比例与未收敛比例，后两者以全部尝试时段数为分母。完整重算仍未收敛的时段单列，含未收敛时段的天气过程轨迹按原轨迹编号登记。概率比较使用各方法均有效的同一批配对轨迹，并报告其占全部尝试轨迹的比例。

### 多时段节点电压的子空间 Student-t 混合建模（Multi-Period Subspace Student-t Mixture Modeling of Bus Voltages）

设调度步长为 $\Delta t$，单位为 h，完整天气过程包含 $W\ge 2$ 个等间隔调度时段。先按独立天气过程块或日期块划分训练集和独立检验集，同一原始时间块及其派生情景均划入同一集合，每条过程保留全部 $W$ 个配对时段及同一轨迹编号。对连续历史序列按预设间隔隔开训练块与检验块，并按独立时间块估计检验统计量的有限样本不确定性。代表运行点、子空间基底、保留维数及混合参数的选择均仅使用训练数据。给定日前计划、阈值或出力约束随季节及典型日方式变化时，按可预先识别的计划方式分别拟合与计算，再按事先指定的方式权重汇总。

含平衡母线坐标的全过程完整电压向量为 $2nW$ 维。将第一节获得的非平衡母线电压按时段依序排列为 $X=[x_1^{\mathsf T},\ldots,x_W^{\mathsf T}]^{\mathsf T}\in\mathbb R^{D_W}$，其中 $D_W=Wd$。令 $\bar X$ 为训练轨迹电压均值，列正交矩阵 $U_r\in\mathbb R^{D_W\times r}$ 满足 $U_r^{\mathsf T}U_r=I_r$ 且 $1\le r\le D_W$。子空间基底 $U_r$ 包含两类统一构造方式。当待评估风险仅涉及指定母线、支路及输电断面时，直接取该组目标电气量的二次型矩阵在 $W$ 个时段内所引用的非平衡电压坐标单位向量组成 $U_r$，此时目标电气量的子空间投影误差恒为零；当面向全网高维多时段电压压缩建模时，取训练样本协方差矩阵前 $r$ 个正特征值对应的正交特征向量组成 $U_r$，且 $r$ 不超过训练中心化矩阵的秩。子空间坐标向量与电压重构为

$$
z=U_r^{\mathsf T}(X-\bar X),\qquad
\widehat X=\bar X+U_r z,\qquad
v_t(z)=g_t+T_t z,\quad
g_t=v_t^0+E B_t\bar X,\quad T_t=E B_t U_r.
$$

选择矩阵 $B_t$ 提取全过程内第 $t$ 个时段的非平衡母线坐标。采用主成分降维时，对原轨迹中保持稳压的 PV 母线逐时核对重构电压幅值平方残差 $U_i(v_t(z))-(V_{i,t}^{\mathrm{set}})^2$，对限幅记录核对无功等式及限幅方向，结合训练数据中的方程残差与目标事件变化选定维数 $r$，随后在独立轨迹上登记残差及超容差比例。重构保持仿射形式，PV 约束偏差纳入子空间重构误差。完整交流潮流中的稳压及限幅状态用于误差参照。采用全秩子空间散布矩阵时，映射到原多时段电压坐标的分量散布秩为 $r$。

令 $\kappa$ 为混合分量编号，第 $k$ 个分量权重为 $\pi_k>0$，$\sum_k\pi_k=1$。以位置参数 $\mu_k$、正定散布矩阵 $\Sigma_k$ 和分量独立自由度 $\nu_k>0$ 定义多元 Student-t 混合模型。令 $\alpha_k=\nu_k/2$，逆伽马尺度 $s>0$ 的第二个参数采用指数中分子的位置约定。每个混合分量在完整天气过程的全部 $W$ 个时段上共享同一个随机尺度 $s$ [@RefMT05; @RefTS10; @RefTS11]。

$$
\begin{aligned}
\Pr(\kappa=k)&=\pi_k,\qquad
f_{s\mid k}(s)=\frac{\alpha_k^{\alpha_k}}{\Gamma(\alpha_k)}
s^{-\alpha_k-1}\exp(-\alpha_k/s),\\
z\mid(k,s)&\sim\mathcal N_r(\mu_k,s\Sigma_k),\\
z&\sim\sum_k\pi_k\,t_r(\mu_k,\Sigma_k,\nu_k).
\end{aligned}
$$

给定分量后，重构全过程电压的位置为 $m_{X,k}=\bar X+U_r\mu_k$，条件协方差为 $sU_r\Sigma_k U_r^{\mathsf T}$。不同混合分量以各自的权重、散布结构与自由度 $\nu_k$ 区分平稳天气过程与含锋面或云团冲击的重尾天气过程；同一分量内共享尺度同时作用于全部 $W$ 个时段，跨时段散布块完整保留相邻及跨阶段时段的线性相关与联合重尾结构。令 $m_{1,k}=\nu_k/(\nu_k-2)$。在相应矩条件下，全过程电压均值 $m_X$ 及协方差为

$$
m_X=\sum_k\pi_k m_{X,k},\qquad
\operatorname{Cov}(\widehat X)=\sum_k\pi_k
\left[m_{1,k}U_r\Sigma_k U_r^{\mathsf T}
+(m_{X,k}-m_X)(m_{X,k}-m_X)^{\mathsf T}\right].
$$

| 所求量 | 对全部正权重分量自由度的充分条件 |
| --- | --- |
| 全过程电压均值。 | $\nu_k>1$。 |
| 全过程电压协方差。 | $\nu_k>2$。 |
| 一般无界实二次仿射输出的一阶绝对矩、对应无界越限损失的期望及条件风险价值。 | $\nu_k>2$。 |
| 一般无界实二次仿射输出的二阶矩及跨时段功率滞后协方差。 | $\nu_k>4$。 |

对训练子空间坐标采用期望极大化估计。每轮按分量密度计算样本的后验分量概率，并由后验伽马分布计算逆尺度与对数逆尺度的期望。用后验分量概率更新权重，用其与逆尺度期望的乘积更新位置和散布。对更新所得散布矩阵作特征值分解，将小于预先给定下界 $\lambda_{\min}>0$ 的特征值置为 $\lambda_{\min}$。据逆尺度后验期望在预设正数区间内求解各分量自由度的一维条件极大化问题，按约束似然比较初值并核对收敛。分量数、特征值下界和自由度搜索区间随训练配置登记。若拟合自由度低于表中某项报告条件，则按相应电气量的结构核查矩存在性。事件概率及有界指示变量的矩可在任意正自由度下计算。

高斯混合对照在相同天气过程、相同训练子空间坐标和相同子空间基底内估计，采用相同分量数及散布特征值下界，分量参数独立拟合。其表达式为 $z\sim\sum_k\pi_k^{\mathrm G}\mathcal N_r(\mu_k^{\mathrm G},\Sigma_k^{\mathrm G})$。后续对两模型使用同一重构和同一事件定义，在独立检验集的工程限值处比较误差。

### 相邻时段连续越限与窗口累计越限时长计算（Consecutive Limit Violations and Window Cumulative Violation Duration）

固定设备、计量端、限值和越限方向。令 $Y_t$ 为在第 $t$ 个时段计算的有功、无功、电压幅值平方或电流幅值平方，运行限值记为 $y_\star$。统一用 $H_t=\sigma(Y_t-y_\star)$ 表示带方向的超限量，上限取 $\sigma=1$，下限取 $\sigma=-1$。越限事件为 $H_t>0$，等于限值时计为未越限。电压及电流幅值的限值先平方，再代入相应的二次表达。

**多时段潮流量的矩。** 在全过程子空间模型中令 $\Sigma_{ab,k}=T_a\Sigma_kT_b^{\mathsf T}$ 为时段 $a$ 与 $b$ 的完整电压散布块，$\bar v_{t,k}=g_t+T_t\mu_k$ 为时段位置。对两个输出 $Y_a=v_a^{\mathsf T}M_a v_a$ 和 $Y_b=v_b^{\mathsf T}M_b v_b$，定义

$$
q_{t,k}=\bar v_{t,k}^{\mathsf T}M_t\bar v_{t,k},\qquad
\tau_{t,k}=\operatorname{tr}(M_t\Sigma_{tt,k}),\qquad
d_{t,k}=M_t\bar v_{t,k}.
$$

条件均值为 $q_{t,k}+s\tau_{t,k}$。给定 $k,s$ 时，中心高斯电压扰动的三阶矩为零，四阶矩按二阶矩的配对展开。因此，给定 $k,s$ 的潮流协方差为

$$
2s^2\operatorname{tr}(M_a\Sigma_{ab,k}M_b\Sigma_{ba,k})
+4s\,d_{a,k}^{\mathsf T}\Sigma_{ab,k}d_{b,k}.
$$

令 $m_{2,k}=\nu_k^2/[(\nu_k-2)(\nu_k-4)]$。分别代入尺度的一阶矩 $m_{1,k}$ 和二阶矩 $m_{2,k}$，再计入两个条件均值随共享尺度的协变，得到分量均值 $m_{t,k}$ 和协方差 $C_{ab,k}$。

$$
\begin{aligned}
m_{t,k}&=q_{t,k}+m_{1,k}\tau_{t,k},\\
C_{ab,k}
&=2m_{2,k}\operatorname{tr}(M_a\Sigma_{ab,k}M_b\Sigma_{ba,k})
 +4m_{1,k}d_{a,k}^{\mathsf T}\Sigma_{ab,k}d_{b,k}\\
&\quad +(m_{2,k}-m_{1,k}^2)\tau_{a,k}\tau_{b,k},\\
m_t&=\sum_k\pi_k m_{t,k},\\
\operatorname{Cov}(Y_a,Y_b)
&=\sum_k\pi_k\big[C_{ab,k}+(m_{a,k}-m_a)(m_{b,k}-m_b)\big].
\end{aligned}
$$

$C_{ab,k}$ 的前两项由跨时段散布块决定。第三项来自尺度变化引起的两个条件均值的联动，在 $\Sigma_{ab,k}=0$ 时仍可存在。总协方差还包含分量均值的差异。高斯混合取 $m_{1,k}=m_{2,k}=1$。当 $b=a+h$ 时，以上表达给出滞后 $h$ 的功率协方差，无需假设过程内各时段平稳。

**单时段特征函数与反演。** 任取实二次仿射输出 $q(z)=z^{\mathsf T}Az+2b^{\mathsf T}z+c$。对第 $k$ 个分量取与尺度无关的正定散布分解 $\Sigma_k=L_kL_k^{\mathsf T}$，给定尺度 $s>0$ 时有 $z=\mu_k+\sqrt{s}L_k\xi$，其中 $\xi\sim\mathcal N_r(0,I_r)$。定义实对称矩阵 $D_k=L_k^{\mathsf T}AL_k$，作一次正交特征分解 $D_k=Q_k\Lambda_kQ_k^{\mathsf T}$，记特征值为 $\Lambda_k=\operatorname{diag}(\vartheta_{k1},\ldots,\vartheta_{kr})$，并令 $\tilde f_k=Q_k^{\mathsf T}L_k^{\mathsf T}(A\mu_k+b)=[\tilde f_{k1},\ldots,\tilde f_{kr}]^{\mathsf T}$ 及 $q_{0,k}=q(\mu_k)$。沿正交特征方向对标准正态密度逐维配方积分得到 [@RefTS08]

$$
\phi_{q\mid k,s}(u)
=\mathbb E[e^{\mathrm j u q}\mid k,s]
=\exp(\mathrm j u q_{0,k})\prod_{m=1}^r
(1-2\mathrm j u s\vartheta_{km})^{-1/2}
\exp\!\left(-\frac{2u^2 s\tilde f_{km}^2}{1-2\mathrm j u s\vartheta_{km}}\right).
$$

每个因子的被开方数实部恒为 $1$，逐项取主值平方根即满足自 $u=0$ 处的连续解析延拓且不产生相位跳变。每个混合分量仅需执行一次 $r\times r$ 实对称特征分解，即可在全部尺度求积节点 $s$ 与全部积分频率 $u$ 上以 $O(r)$ 标量运算求取条件特征函数。该表达完整保留一次项与常数项作用，适用于半正定、不定和退化的二次项矩阵。

令 $\omega=\alpha_k/s$，则 $\omega$ 的密度为 $\omega^{\alpha_k-1}e^{-\omega}/\Gamma(\alpha_k)$。对于任一条件概率 $f_k(s)$，先在固定尺度下反演，再以广义 Gauss-Laguerre 求积计算混合概率。$\omega_{kj}$ 与 $w_{kj}$ 为按权函数 $\omega^{\alpha_k-1}e^{-\omega}$ 构造的第 $j$ 个节点与权重，$J_{\mathrm{GL}}$ 为求积阶数。

$$
\sum_k\pi_k\mathbb E[f_k(s)\mid k]
=\sum_k\frac{\pi_k}{\Gamma(\alpha_k)}
\int_0^\infty f_k(\alpha_k/\omega)\omega^{\alpha_k-1}e^{-\omega}\,\mathrm d\omega
\ \simeq\
\sum_k\frac{\pi_k}{\Gamma(\alpha_k)}
\sum_{j=1}^{J_{\mathrm{GL}}}w_{kj}f_k(\alpha_k/\omega_{kj}).
$$

在条件分布连续点 $y$，Gil-Pelaez 反演给出

$$
F_{q\mid k,s}(y)
=\tfrac12-\frac1\pi\int_0^\infty
\frac{\operatorname{Im}\!\left[e^{-\mathrm j uy}\phi_{q\mid k,s}(u)\right]}{u}\,\mathrm du.
$$

在连续点可用上述公式计算 $H_t>0$ 的概率。若分量上的 $q$ 为常数，则直接比较该常数与限值。对一般有质量点的分布，严格上限事件使用 $1-F_{Y_t}(y_\star)$，严格下限事件使用 $F_{Y_t}(y_\star^-)$。数值反演采用频率截断并提高积分精度，固定高斯尺度下可另行采用适用于该平方和表示的 Davies 方法核对。

**越限严重程度。** 定义正部函数 $[x]_+=\max(x,0)$ 与越限损失 $L=[H_t]_+$。记 $\overline F_L(l)=\Pr(L>l)$。对置信水平 $0<\beta<1$，由正部函数的尾积分和一般损失分布的条件风险价值定义，得到 [@RefMT07]。

$$
\mathbb E L=\int_0^\infty\overline F_L(l)\,\mathrm dl,\qquad
\operatorname{CVaR}_\beta(L)=\inf_{\eta\ge0}
\left\{\eta+\frac{\int_\eta^\infty\overline F_L(l)\,\mathrm dl}{1-\beta}\right\}.
$$

最优阈值满足 $F_L(\eta^-)\le\beta\le F_L(\eta)$。在 $\beta\le F_L(0)$ 时，$\eta=0$ 是一个最优解。电压幅值平方下限损失的上界为 $V_\star^2$，因此所有正阶矩和上述风险量均有限。一般无界二次上尾损失在全部正权重分量 $\nu_k>2$ 时具有有限一阶矩，在 $\nu_k>4$ 时具有有限二阶矩。无界二次下尾损失适用相同的充分条件。

设 $V_\star$ 为幅值限值，幅值平方损失与幅值损失满足 $L_{\mathrm{sq}}=(|V|+V_\star)L_{\mathrm{mag}}$。按幅值报告时，计算 $l\ge0$ 处的上限损失尾概率 $\Pr(U>(V_\star+l)^2)$，或计算 $0\le l<V_\star$ 时的下限损失尾概率 $\Pr(U<(V_\star-l)^2)$。下限损失在 $l\ge V_\star$ 时的尾概率为零。对幅值损失的尾概率重新积分。采用电压幅值平方和幅值报告时，单位分别为 $\mathrm{p.u.}^2$ 和 $\mathrm{p.u.}$。幅值上限损失的尾部由电压向量范数控制，在全部正权重分量满足 $\nu_k>1$ 时具有一阶矩，满足 $\nu_k>2$ 时具有二阶矩。

**双时段联合反演。** 对同一天气过程内时段 $a,b$，堆叠其完整电压得到 $[v_a^{\mathsf T},v_b^{\mathsf T}]^{\mathsf T}$。两个实二次仿射函数 $q_1,q_2$ 由这对电压的同一子空间坐标向量 $z$ 计算。其条件联合特征函数 $\Phi_{k,s}(u,v)=\mathbb E[\exp(\mathrm j u q_1+\mathrm j v q_2)\mid k,s]$ 由标量特征函数公式在单位频率处代入组合系数计算，组合系数为

$$
A(u,v)=uA_1+vA_2,\qquad
b(u,v)=ub_1+vb_2,\qquad c(u,v)=uc_1+vc_2.
$$

沿任一固定频率射线 $(u,\pm v)=\rho(\cos\theta,\pm\sin\theta)$，矩阵 $L_k^{\mathsf T}(A_1\cos\theta\pm A_2\sin\theta)L_k$ 的特征分解在全部射线频率 $\rho>0$ 与全部尺度节点 $s$ 上复用。将所求两个事件均写为正超限事件，并把各阈值计入常数项。令 $\boldsymbol\epsilon=(\epsilon_1,\epsilon_2)$ 为两个正的阻尼参数，记 $J_{\boldsymbol\epsilon}(u,v)=e^{-\epsilon_1u-\epsilon_2v}$。当两个事件的边界均无概率质量时，条件联合概率为

$$
\begin{aligned}
p_{++\mid k,s}
&=\tfrac14+
\lim_{\boldsymbol\epsilon\downarrow0}\frac{1}{2\pi}
\int_0^\infty
\frac{e^{-\epsilon_1u}\operatorname{Im}\Phi_{k,s}(u,0)
+e^{-\epsilon_2u}\operatorname{Im}\Phi_{k,s}(0,u)}{u}\,\mathrm du\\
&\quad+\lim_{\boldsymbol\epsilon\downarrow0}\frac{1}{2\pi^2}
\int_0^\infty\!\int_0^\infty J_{\boldsymbol\epsilon}(u,v)
\frac{\operatorname{Re}\Phi_{k,s}(u,-v)-\operatorname{Re}\Phi_{k,s}(u,v)}{uv}
\,\mathrm dv\,\mathrm du .
\end{aligned}
$$

用指数阻尼的正弦积分表示两个事件的符号函数，再展开两个指示变量的乘积即可得到该式。正定子空间散布下，非恒定二次仿射函数在给定阈值处无概率质量。若一个函数恒定，则先按严格不等式判定该事件，再计算另一事件的边缘概率。每个双时段分布均从同一个全过程联合模型提取。通过改变符号与平移限值，同式可计算任意方向组合，分量与尺度按前述方式积分。

令 $p_a=\Pr(H_a>0)$，$p_{ab}=\Pr(H_a>0,H_b>0)$。令 $b=a+1$ 得相邻时段同向连续越限概率。$p_a>0$ 时，后时段在前时段已越限条件下的越限概率为 $p_{ab}/p_a$。

**两节点连续低电压等价性。** 在固定平衡母线相量的两节点系统中，设 $X=(e_1,f_1,e_2,f_2)^{\mathsf T}$ 服从给定的四维电压混合分布，且各分量散布正定。两个低电压超限量为 $V_{\min}^2-X^{\mathsf T}\operatorname{diag}(I_2,0)X$ 与 $V_{\min}^2-X^{\mathsf T}\operatorname{diag}(0,I_2)X$。取 $D_{\min}=\{x\in\mathbb R^2:\|x\|_2<V_{\min}\}$。两个事件的边界为圆周且概率为零，故二维反演给出 $X\in D_{\min}\times D_{\min}$ 的概率。将同一分布的联合密度在 $D_{\min}\times D_{\min}$ 上积分，并以首时段电压为条件，得到

$$
p_{12}=\sum_k\pi_k\int_{D_{\min}} f_{1,k}(u)\,
\Pr(x_2\in D_{\min}\mid x_1=u,k)\,\mathrm du .
$$

这是两节点圆盘条件积分。其与特征函数反演在同一四维电压分布、同一电压限值和相同严格不等式下相等。两种数值计算的差异由积分近似产生。电压混合分布相对于源荷轨迹经交流潮流得到的电压分布的误差另用配对完整交流潮流检验。

**窗口累计越限时长。** 对全过程时段集内的任意评估窗口 $\mathcal W\subseteq\{1,\ldots,W\}$，取 $\mathcal W=\{1,\ldots,W\}$ 即覆盖完整天气过程。令 $I_t=\mathbf1\{H_t>0\}$，$T_{\mathrm v}=\Delta t\sum_{t\in\mathcal W} I_t$。由 $I_t^2=I_t$ 及 $\mathbb E[I_a I_b]=p_{ab}$，得到

$$
\begin{aligned}
\mathbb E T_{\mathrm v}&=\Delta t\sum_{t\in\mathcal W} p_t,\\
\operatorname{Var}(T_{\mathrm v})&=(\Delta t)^2\left[
\sum_{t\in\mathcal W} p_t(1-p_t)
+2\sum_{a,b\in\mathcal W,\,a<b}(p_{ab}-p_a p_b)\right].
\end{aligned}
$$

该方差计入评估窗口 $\mathcal W$ 内全部 $|\mathcal W|(|\mathcal W|-1)/2$ 个时段对的联合越限概率。由于 $0\le T_{\mathrm v}\le |\mathcal W|\Delta t$，两个矩对任意正自由度均存在。以上关系对给定概率模型成立。把数值反演得到的概率代入时，积分误差通过各项传递到时长均值及方差。

对同一配对检验样本定义完整交流潮流经验概率 $p_{\mathrm{AC}}$、使用局部映射与必要重算得到的经验概率 $p_{\mathrm{map}}$ 和使用子空间重构电压得到的经验概率 $p_{\mathrm{proj}}$。令 $p_{\mathrm{fit}}$ 为给定所拟混合分布的精确事件概率，$p_{\mathrm{num}}$ 为数值反演结果。则

$$
p_{\mathrm{num}}-p_{\mathrm{AC}}
=(p_{\mathrm{num}}-p_{\mathrm{fit}})
+(p_{\mathrm{fit}}-p_{\mathrm{proj}})
+(p_{\mathrm{proj}}-p_{\mathrm{map}})
+(p_{\mathrm{map}}-p_{\mathrm{AC}}).
$$

通过改变求积阶数、反演频率上限和积分容差估计第一项，并在两节点采用圆盘条件积分核对。其余各项分别检验分布拟合、子空间重构与局部映射；采用目标电气量关联电压坐标子空间时第三项恒为零。经验概率含有限样本误差，按独立时间块报告不确定性。条件概率在分母可辨识时分别核对分子与分母，并报告分母事件的样本数。

### 输电断面爬坡越限与节点爬坡不足评估（Transmission Interface Ramp Violation and Nodal Ramping Shortage Assessment）

**输电断面与平衡机组爬坡。** 取相邻时段 $a,b=a+1$，并令 $\Delta Y=Y_b-Y_a$。若时段输出用第一节的实二次仿射函数表示，则 $\Delta Y$ 的矩阵、一次项向量和常数分别为 $A_b-A_a$、$b_b-b_a$ 和 $c_b-c_a$。直接在两时段完整电压上计算时，差分的二次矩阵为 $\operatorname{diag}(-M_a,M_b)$，随后按第二节将双时段电压映射到全过程子空间坐标 $z$。

输电断面指定端实际有功爬坡为 $R_{\mathcal I}=S_{\mathrm B}\Delta P_{\mathcal I}$，单位为 MW。设允许上、下调爬坡量分别为 $R_{\mathcal I}^{+},R_{\mathcal I}^{-}\ge0$。若限值以 MW/h 给定，先乘以 $\Delta t$。按第三节的一维反演求 $R_{\mathcal I}$ 的分布，上、下方向的越限概率分别为 $1-F_{R_{\mathcal I}}(R_{\mathcal I}^{+})$ 和 $F_{R_{\mathcal I}}((-R_{\mathcal I}^{-})^-)$。

令 $P_0$ 为平衡母线净有功注入，$P_{\mathrm{loss}}=\sum_iP_i$ 为全网交流有功损耗。平衡母线的未计划爬坡增量 $R_0$ 为

$$
\begin{aligned}
R_0&=S_{\mathrm B}(\Delta P_0-\Delta P_0^{\mathrm{da}})\\
&=S_{\mathrm B}(\Delta P_{\mathrm{loss}}-\Delta P_{\mathrm{loss}}^{\mathrm{da}})
-S_{\mathrm B}\sum_{i\ne0}(\Delta P_i-\Delta P_i^{\mathrm{da}})\\
&=S_{\mathrm B}(\Delta P_{\mathrm{loss}}-\Delta P_{\mathrm{loss}}^{\mathrm{da}})
+\sum_{i\ne0}R_i,\qquad
R_i=S_{\mathrm B}(\Delta N_i-\Delta N_i^{\mathrm{da}}).
\end{aligned}
$$

$R_i$ 取正时表示节点净负荷增加形成的未计划上调需求。设平衡母线上除平衡机组以外的净有功量按日前计划给定。令 $G_{0,t}=G_{0,t}^{\mathrm{da}}+S_{\mathrm B}(P_{0,t}-P_{0,t}^{\mathrm{da}})$ 为平衡机组有功出力，单位为 MW，则 $G_{0,t}$ 与 $R_0=\Delta G_0-\Delta G_0^{\mathrm{da}}$ 均为 $z$ 的实二次仿射函数。实际与计划全网有功损耗跨时段变化之差直接进入机组未计划爬坡。以二次仿射差分扣除已知计划爬坡，按一维反演求取 $R_0$ 的分布。

设平衡机组上、下调爬坡速率限值分别为 $\rho_0^+,\rho_0^-$，单位为 MW/h，末时段有功出力限值为 $\underline G_{0,b}$ 和 $\overline G_{0,b}$。扣除计划爬坡后，剩余速率限值折算为功率变化端点 $B_0^+=\rho_0^+\Delta t-\Delta G_0^{\mathrm{da}}$ 和 $B_0^-=-\rho_0^-\Delta t-\Delta G_0^{\mathrm{da}}$。计及实际首时段出力后，剩余允许区间的上下端点为

$$
\begin{aligned}
U_0^+(G_{0,a})&=\min\{\rho_0^+\Delta t,\ \overline G_{0,b}-G_{0,a}\}-\Delta G_0^{\mathrm{da}},\\
U_0^-(G_{0,a})&=\max\{-\rho_0^-\Delta t,\ \underline G_{0,b}-G_{0,a}\}-\Delta G_0^{\mathrm{da}}.
\end{aligned}
$$

若模型将首时段出力作为给定值，则按 $R_0>U_0^+$ 和 $R_0<U_0^-$ 的一维尾概率求取上下调不足概率。若首时段出力由随机模型生成且随后观测到，则采用与该观测对应的条件分布。若仅考核爬坡速率，直接用 $B_0^+,B_0^-$ 及 $R_0$ 的一维分布。首时段出力随机且同时考核末时段出力限值时，设

$$
Z_0^+=\max\{R_0-B_0^+,\ G_{0,b}-\overline G_{0,b}\},\qquad
Z_0^-=\max\{B_0^--R_0,\ \underline G_{0,b}-G_{0,b}\}.
$$

各向不足概率为 $\Pr(Z_0^\pm>0)$，期望灵活性缺额为 $\mathbb E\big[[Z_0^\pm]_+\big]=\int_0^\infty\Pr(Z_0^\pm>l)\,\mathrm dl$，单位为 MW。对任一方向，将最大值内两个实二次仿射量的上限事件取并集，以两个边缘尾概率之和减去第三节的联合尾概率求值。任一方向发生不足的概率为区间 $[B_0^-,B_0^+]$ 与 $[\underline G_{0,b},\overline G_{0,b}]$ 所确定的二维矩形外概率，矩形内概率由二维分布函数求得。首时段出力越限按首时段运行状态单列。对于无界缺额，使用第三节的损失矩条件。

**固定计划基准下的单节点爬坡筛查。** 选非平衡母线 $i$，在两个时段各叠加一个以 MW 计的净负荷增量 $\delta_t$，净有功注入相应改为 $P_{i,t}^{\mathrm{da}}-\delta_t/S_{\mathrm B}$。该增量采用固定无功的输入设定。其余非平衡母线的源荷设定保持日前计划。PV 发电机仍按同一稳压及无功限幅规则响应，平衡机组仍承担全网净注入和交流有功损耗的变化。令 $d_{g,t}=G_{g,t}-G_{g,t}^{\mathrm{da}}$ 为机组 $g$ 的出力偏离量，$\mathcal G$ 为受出力、爬坡或无功限值约束的机组集合。两时段交流约束可行集 $\mathcal F_i$ 由下列条件共同定义。

- 对 $t\in\{a,b\}$，满足第一节的交流节点方程、平衡电压、PV 稳压与限幅条件及指定连续运行解支。对 $j\ne0,i$ 取 $P_{j,t}=P_{j,t}^{\mathrm{da}}$。除按 PV 规则求得的受控无功外，各节点无功源荷设定保持日前计划。
- 对每个 $g\in\mathcal G$，实际有功及无功出力满足上下限。以计划为基准，有功和爬坡约束为
  $$
  \begin{aligned}
  \underline G_{g,t}-G_{g,t}^{\mathrm{da}}&\le d_{g,t}\le\overline G_{g,t}-G_{g,t}^{\mathrm{da}},\\
  -\rho_g^-\Delta t-\Delta G_g^{\mathrm{da}}&\le d_{g,b}-d_{g,a}\le\rho_g^+\Delta t-\Delta G_g^{\mathrm{da}},\\
  \underline Q_{g,t}^{G}&\le Q_{g,t}^{G}\le\overline Q_{g,t}^{G}.
  \end{aligned}
  $$
  已定计划的非平衡机组出力保持给定值。若 $i$ 上的增量来自可调资源，其出力由所选 $\delta_t$ 和给定分配规则确定，并计入该资源的功率与爬坡限制。若 $i$ 上的增量来自负荷，使用给定的负荷调节范围。
- 对两个时段的所有受检母线及支路，要求 $(\underline V_j)^2\le U_{j,t}\le(\overline V_j)^2$，指定受检端满足 $J_{\ell m,t}\le(\overline I_{\ell m})^2$ 及给定的有功上下限。若采用指定端视在功率限值，在可行集中施加 $P_{\ell m,t}^2+Q_{\ell m,t}^2\le(\overline S_{\ell m})^2$。

在非空可行集上计算 $B_i^-=\inf_{\mathcal F_i}(\delta_b-\delta_a)$ 和 $B_i^+=\sup_{\mathcal F_i}(\delta_b-\delta_a)$。极值达到时分别为最小与最大允许未计划有功变化。可行局部优化结果为投影范围的内侧估计，松弛问题提供下端点的下界及上端点的上界。登记两端点的求解状态、约束残差与可获得的全局界。非凸可行集的投影可包含分离区间，空集与未取得有限端点的情形单列。上、下方向筛查概率由 $\Pr(R_i>B_i^+)$ 与 $\Pr(R_i<B_i^-)$ 给出，相应期望缺额为 $\mathbb E\big[[R_i-B_i^+]_+\big]$ 与 $\mathbb E\big[[B_i^--R_i]_+\big]$。这些指标用于其余节点固定在日前计划时的单节点端点筛查。用配对输入轨迹计算节点爬坡，采用电压模型反演时则使用下文的节点爬坡重构量并核对其误差。

**多节点同期随机扰动下的联合事件。** 对源荷按同一轨迹随机变化的非平衡母线，以双时段电压上的节点有功二次仿射差分重建未计划净负荷爬坡。

$$
\widehat R_i(z)=-S_{\mathrm B}\left[
q_{P_i,b}(z)-q_{P_i,a}(z)-\Delta P_i^{\mathrm{da}}\right].
$$

为每项联合事件预先设定节点、爬坡方向、阈值、关联设备、计量端及受检时段 $\tau\in\{a,b\}$。节点事件 $E_i$ 取 $\widehat R_i>b_i^+$ 或 $\widehat R_i<b_i^-$，其中 $b_i^\pm$ 可用指定的爬坡阈值或上述固定基准筛查端点。与节点事件配对时，按以下口径定义第二个事件 $E_q$。

| 配对对象 | 第二个事件 |
| --- | --- |
| 关联支路过载。 | 受检时段 $\tau$ 的预先指定支路端满足 $J_{\ell m,\tau}>(\overline I_{\ell m})^2$，或按给定端有功限值和方向定义越限。 |
| 局部低电压。 | 受检时段 $\tau$ 的预先指定母线满足 $U_{j,\tau}<(\underline V_j)^2$。 |
| 平衡机组爬坡越限。 | 将从首时段 $a$ 至末时段 $b$ 的爬坡检验登记在 $\tau=b$，事件为 $R_0>B_0^+$ 或 $R_0<B_0^-$。 |

每行的两个事件均由同一双时段电压向量上的实二次仿射函数定义。把给定方向与阈值写入两个超限量的系数，利用第三节联合特征函数计算 $p_{i,q}=\Pr(E_i\cap E_q)$。若 $p_i=\Pr(E_i)>0$，则 $\Pr(E_q\mid E_i)=p_{i,q}/p_i$。同时报告该方向的节点阈值与第二事件的时段。同现概率衡量同一输入轨迹中的联合风险。

在独立检验集的同一配对轨迹上，由输入直接计算 $R_i^{\mathrm{in}}=S_{\mathrm B}(\Delta N_i^{\mathrm{in}}-\Delta N_i^{\mathrm{da}})$，再以逐时完整交流潮流判断第二事件。对第 $j$ 条有效轨迹，以 $e_{ij}=\widehat R_{ij}-R_{ij}^{\mathrm{in}}$ 计算节点爬坡重建误差。设有效轨迹数为 $n_{\mathrm{ev}}$。用完整交流潮流电压 $v_{t,j}^{\mathrm{AC}}$ 核对重构电压 $\widehat v_{t,j}$，并用输入轨迹和完整潮流的事件指示变量计算联合概率参照。

$$
\begin{aligned}
p_{i,q}^{\mathrm{ref}}&=\frac1{n_{\mathrm{ev}}}\sum_{j=1}^{n_{\mathrm{ev}}}
\mathbf1\{E_{ij}^{\mathrm{in}}\}\mathbf1\{E_{qj}^{\mathrm{AC}}\},\\
e_{i,q}^{p}&=p_{i,q}^{\mathrm{num}}-p_{i,q}^{\mathrm{ref}},\\
e_{i,q}^{\mathrm{cond}}&=
\frac{p_{i,q}^{\mathrm{num}}}{p_i^{\mathrm{num}}}
-\frac{p_{i,q}^{\mathrm{ref}}}{p_i^{\mathrm{ref}}},\\
\mathrm{RMSE}_{v_t}&=\left(\frac1{2n n_{\mathrm{ev}}}\sum_{j=1}^{n_{\mathrm{ev}}}
  \|\widehat v_{t,j}-v_{t,j}^{\mathrm{AC}}\|^2\right)^{1/2},\\
\mathrm{RMSE}_{R_i}&=\left(\frac1{n_{\mathrm{ev}}}\sum_{j=1}^{n_{\mathrm{ev}}}e_{ij}^2\right)^{1/2}.
\end{aligned}
$$

条件概率误差在两项分母均为正时计算，其中 $p_i^{\mathrm{num}}$ 与 $p_i^{\mathrm{ref}}$ 分别由节点事件的边缘反演及输入轨迹的事件指示变量平均值给出。单独将参照中的节点事件换为由同一轨迹的重构电压计算的事件，其余条件保持相同，用两次联合概率之差量化节点爬坡重建对事件的影响。随后按第三节的方法核对完整联合概率与条件概率及其有限样本不确定性。

## 算例分析（Case Studies）

### 算例设置与误差分解验证（Test Systems and Error Decomposition Setup）

## 结论（Conclusion）

## 参考文献（References）
