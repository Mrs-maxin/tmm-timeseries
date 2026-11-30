# 时序交流概率潮流与爬坡风险数学推导

按中文稿模型与方法的四节次序，从给定源荷轨迹求得节点电压，建立覆盖完整天气过程的多时段子空间分布，再由电气量的二次表达计算越限和爬坡风险。保留两节点源荷、电压及圆盘条件积分推导，作为二维反演的理论和数值参照。

## 交流潮流二次表达与局部电压映射（Quadratic-Affine AC Power Flow Representation and Local Voltage Mapping）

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

采用稳压及限幅状态与电压偏差方向相容的互补稳态规则。稳压状态要求 $\underline Q_{i,t}^G\le Q_{i,t}^G\le\overline Q_{i,t}^G$ 且 $U_i=(V_{i,t}^{\mathrm{set}})^2$，上限限幅状态要求 $Q_{i,t}^G=\overline Q_{i,t}^G$ 且 $U_i\le (V_{i,t}^{\mathrm{set}})^2$，下限限幅状态要求 $Q_{i,t}^G=\underline Q_{i,t}^G$ 且 $U_i\ge (V_{i,t}^{\mathrm{set}})^2$，等号边界处按统一容差确定状态。多台机组触限时同步更新对应方程，若已限幅母线的端电压偏差违反上述方向不等式，则释放限幅并复核能否恢复稳压状态；完整交流潮流参照同样逐节点核查上述无功限值、端电压偏差方向与所选连续运行解分支 [@RefMT04]。

对时段 $t$ 的给定平衡相量与方程组合 $\varrho$，在训练典型运行域内用完整交流潮流求得指定连续运行解分支上的代表解 $\bar x$ 及对应设定 $\bar u$，以下略去代表量的时段与状态下标。记 $K_\varrho=\partial_xF_{\varrho,t}(\bar x)$，$H_{\varrho,j}$ 为第 $j$ 个左侧二次函数对 $x$ 的 Hessian 矩阵。令 $\mathcal H_\varrho[h,h]$ 的第 $j$ 个元素为 $h^{\mathsf T}H_{\varrho,j}h$。当轨迹位于同一连续运行解分支且连接 $\bar x$ 与真实解的邻域内逆雅可比范数一致有界时，对节点方程展开并按设定增量的阶次比较各项，得到

$$
h=K_\varrho^{-1}(u_{\varrho,t}-\bar u),\qquad
\widetilde x_t=\bar x+h-\tfrac12 K_\varrho^{-1}\mathcal H_\varrho[h,h].
$$

一阶项满足线性增量方程，二阶项抵消该增量在节点方程中产生的二次残差，方程余项严格由三阶与四阶项组成，固定状态域内的局部电压截断误差为 $O(\|u_{\varrho,t}-\bar u\|^3)$；发生状态切换后采用新状态的方程和代表解 [@RefMT06]。

代表运行点预先筛选满足雅可比最小奇异值 $\sigma_{\min}(K_\varrho)\ge\underline\sigma_K>0$。在候选解接收阶段，联合标幺值归一化的方程残差容差 $\varepsilon_P$、$\varepsilon_Q$、$\varepsilon_U$、训练工况标定的设定增量信赖域半径 $\|u_{\varrho,t}-\bar u\|_2\le\delta_{\varrho,t}$ 及互补状态不等式作为局部解接收规则。若稳压状态的无功上下限余量小于预设余量 $\varepsilon_{\mathrm{sw}}$，或限幅状态的电压幅值平方偏差绝对值小于 $\varepsilon_U$ 或符号不相容，则复核限幅与稳压恢复状态。若新状态具备满足奇异值下界的代表解且通过上述接收规则，接收新状态的局部解；超出信赖域、残差超限、互补状态多解不确定或缺少新状态代表解时，用同一设定重算完整交流潮流并核对互补条件与连续运行解分支。

逐轨迹和时段登记原输入、使用的求解方式、归一化残差、限幅母线及限幅方向。记全部尝试轨迹数为 $n_{\mathrm{all}}$，全部 $W$ 个时段均在指定连续运行解分支上有效收敛的全过程有效轨迹集合为 $\mathcal S_{\mathrm{proc}}$，轨迹数为 $n_{\mathrm{proc}}$；仅要求特定事件 $E$ 所涉时段有效的轨迹集合记为 $\mathcal S_E\supseteq\mathcal S_{\mathrm{proc}}$，轨迹数为 $n_E$。全过程模型拟合与配对交流潮流参照比较统一在 $\mathcal S_{\mathrm{proc}}$ 上计算，以保证模型与参照对应同一有效样本条件；另行报告 $n_{\mathrm{proc}}/n_{\mathrm{all}}$、$n_E/n_{\mathrm{all}}$、$\mathcal S_E$ 上的参照频率以及全样本频率上下界。单初值求解数值未收敛时段单列登记，经多初值或连续潮流跟踪复核仍未求得解的时段登记为指定连续运行解分支上未求得解。

### 局部电压映射的推导及状态核对

消去平衡母线固定坐标后，将第 $j$ 个方程左侧的实二次仿射函数记为 $x^{\mathsf T}A_jx+2b_j^{\mathsf T}x+c_j$。雅可比矩阵第 $j$ 行为 $2(A_j\bar x+b_j)^{\mathsf T}$，Hessian 矩阵为 $H_{\varrho,j}=2A_j$。对于电压增量 $h+\chi$，其中 $\chi$ 为二阶项，二次方程的余项有以下闭式表达。

$$
\begin{aligned}
F_{\varrho,t}(\bar x+h+\chi)-\bar u
&=K_{\varrho}h+K_{\varrho}\chi+\tfrac12\mathcal H_\varrho[h,h]
+\mathcal H_\varrho[h,\chi]+\tfrac12\mathcal H_\varrho[\chi,\chi],\\
K_{\varrho}h&=u_{\varrho,t}-\bar u,\qquad
K_\varrho\chi=-\tfrac12\mathcal H_\varrho[h,h].
\end{aligned}
$$

这里 $\mathcal H_\varrho[h,\chi]_j=h^{\mathsf T}H_{\varrho,j}\chi$。在固定限幅状态及同一连续运行解分支邻域内，若逆雅可比范数在连接 $\bar x$ 与真实解 $x_t$ 的邻域上一致有界，$h$ 与 $\chi$ 的量级分别为 $\|u_{\varrho,t}-\bar u\|$ 与其平方，代入后方程残差仅含三阶与四阶项，由隐函数定理所得局部逆映射满足 $\|x_t-\widetilde x_t\|=O(\|u_{\varrho,t}-\bar u\|^3)$。代表点的连续运行解分支、信赖域半径 $\delta_{\varrho,t}$ 及最小奇异值阈值 $\underline\sigma_K$ 由训练工况确定并登记，计划平衡相量不同时采用其对应运行域。

对稳压节点，以 $Q_{i,t}^{G}-\underline Q_{i,t}^G$ 和 $\overline Q_{i,t}^G-Q_{i,t}^{G}$ 检查无功裕度。若任一裕度非正或进入预设容差范围，则检查限幅状态。对限幅节点，同时检查无功方程残差和端电压偏差方向，当 $U_i>(V_{i,t}^{\mathrm{set}})^2+\varepsilon_U$ 出现在上限限幅或 $U_i<(V_{i,t}^{\mathrm{set}})^2-\varepsilon_U$ 出现在下限限幅时，释放该节点无功钳位以核查能否恢复稳压。候选状态反复切换、存在多个容差内状态或连续运行解分支无法唯一确定时，用完整交流潮流解并逐节点复核上述互补不等式判定。平衡母线保留相量设定，其发电机无功超限按运行结果登记。在单节点可行集内，平衡机组无功限值同时约束可行性。

主比较指标在全过程有效集合 $\mathcal S_{\mathrm{proc}}$ 上统一计算，事件专用有效集合 $\mathcal S_E$ 上的参照频率另行登记。对任意事件 $E$，令 $n_{\mathrm{fail}}=n_{\mathrm{all}}-n_E$ 为事件结果未知的轨迹数，$n_{\mathrm{event}}$ 为 $\mathcal S_E$ 内已观察到事件的轨迹数，则全尝试样本中的事件频率满足

$$
\frac{n_\mathrm{event}}{n_\mathrm{all}}
\le \text{全样本事件频率}\le
\frac{n_\mathrm{event}+n_\mathrm{fail}}{n_\mathrm{all}}.
$$

将上式中的 $n_E$ 换为 $n_{\mathrm{proc}}$、$n_{\mathrm{event}}$ 换为 $\mathcal S_{\mathrm{proc}}$ 内事件次数，同理给出以全过程有效样本为基准的频率范围，用于分别评估单时段求解失败与跨时段轨迹剔除对稀有事件概率的影响。

## 多时段节点电压的子空间 Student-t 混合建模（Multi-Period Subspace Student-t Mixture Modeling of Bus Voltages）

设调度步长为 $\Delta t$，单位为 h，评估周期包含 $W\ge 2$ 个具有统一调度起点的等间隔时段，覆盖完整天气过程及首尾衔接时段；历时短于 $W\Delta t$ 的天气扰动保留同周期内的前后平稳时段，以维持跨轨迹一致的时段索引 $t\in\{1,\ldots,W\}$。先按独立天气过程块或日期块划分训练集和独立检验集，同一原始时间块及其派生情景均划入同一集合，每条过程保留全部 $W$ 个配对时段及同一轨迹编号。对连续历史序列按预设间隔隔开训练块与检验块，并按独立时间块估计检验统计量的有限样本不确定性。代表运行点、子空间基底、保留维数及混合参数的选择均仅使用训练数据 $\mathcal S_{\mathrm{proc}}$。给定日前计划、阈值或出力约束随季节及典型日方式变化时，按可预先识别的计划方式分别拟合与计算，再按事先指定的方式权重汇总。

含平衡母线坐标的全过程完整电压向量为 $2nW$ 维。将第一节获得的非平衡母线电压按时段依序排列为 $X=[x_1^{\mathsf T},\ldots,x_W^{\mathsf T}]^{\mathsf T}\in\mathbb R^{D_W}$，其中 $D_W=Wd$。令 $\bar X$ 为训练轨迹电压均值，中心化电压为 $\tilde x=X-\bar X$，列正交矩阵 $U_r\in\mathbb R^{D_W\times r}$ 满足 $U_r^{\mathsf T}U_r=I_r$ 且 $1\le r\le D_W$，对应正交投影矩阵 $\Pi=U_rU_r^{\mathsf T}$。任意目标实二次仿射输出关于 $\tilde x$ 可写为 $\tilde x^{\mathsf T}A_{\tilde x}\tilde x+2b_{\tilde x}^{\mathsf T}\tilde x+c_{\tilde x}$。子空间基底 $U_r$ 包含两类统一构造方式。当待评估风险仅涉及指定母线、支路、输电断面及平衡母线时，令 $U_r$ 的列空间同时包含目标输出集合内全部二次项矩阵 $A_{\tilde x}$ 的列空间与一次项向量 $b_{\tilde x}$，满足 $\Pi A_{\tilde x}\Pi=A_{\tilde x}$ 且 $\Pi b_{\tilde x}=b_{\tilde x}$，此时全部目标输出的子空间投影误差恒为零；固定平衡相量时平衡母线有功的非平衡二次项为零而仅含一次项 $b_{\tilde x}$，故须计入一次项向量方可精确保留平衡功率。当面向全网高维多时段电压压缩建模时，取训练样本协方差矩阵前 $r$ 个正特征值对应的正交特征向量组成 $U_r$，且 $r$ 不超过训练中心化矩阵的秩。子空间坐标向量与电压重构为

$$
z=U_r^{\mathsf T}(X-\bar X),\qquad
\widehat X=\bar X+U_r z,\qquad
v_t(z)=g_t+T_t z,\quad
g_t=v_t^0+E B_t\bar X,\quad T_t=E B_t U_r.
$$

选择矩阵 $B_t$ 提取全过程内第 $t$ 个时段的非平衡母线坐标。在输电网稳态运行中，维持稳压状态的 PV 母线其直角坐标 $(e_{i,t},f_{i,t})$ 随电压相角变化沿圆弧 $e_{i,t}^2+f_{i,t}^2=(V_{i,t}^{\mathrm{set}})^2$ 移动，因而须完整保留其二维电压坐标以维持关联支路潮流与全网损耗的实二次仿射形式；真实 $U_{i,t}$ 在调压设定值平方 $(V_{i,t}^{\mathrm{set}})^2$ 处具有离散概率质量 $\varpi_{\mathrm{reg},i,t}$，幅值偏离设定值仅发生在无功触限转为 PQ 状态之后。正定子空间连续混合分布会将设定值处的离散质量平滑为宽度受圆弧弦近似、子空间残差及特征值下界 $\lambda_{\min}$ 控制的连续窄峰，故不能用于直接求取调压设定值 $(V_{i,t}^{\mathrm{set}})^2$ 本身的严格不等式概率。输电网电压安全校核的法定运行上下限满足 $\underline V_i<V_{i,t}^{\mathrm{set}}<\overline V_i$ 且与调压设定值保持运行裕度；本文统一在此类与调压设定值严格分离的工程运行限值处评估 PV 母线的单时段越限、连续越限及累计越限时长指标，并在独立检验轨迹上同步报告工程运行限值及其邻近阈值处的概率误差，调压设定值处的严格不等式仅作为边界平滑诊断单列。PQ 母线电压、支路与断面潮流及有功爬坡随源荷注入连续变化，不存在调压设定值处的离散概率质量。

令 $\kappa$ 为混合分量编号，第 $k$ 个分量权重为 $\pi_k>0$，$\sum_k\pi_k=1$。以位置参数 $\mu_k$、正定散布矩阵 $\Sigma_k$ 和分量独立自由度 $\nu_k>0$ 定义多元 Student-t 混合模型。令 $\alpha_k=\nu_k/2$，逆伽马尺度 $s>0$ 的第二个参数采用指数中分子的位置约定。生成过程为每条轨迹先按权重 $\pi_k$ 抽取混合分量 $\kappa=k$，再按自由度 $\nu_k$ 抽取单一随机尺度 $s$，该尺度同时作用于该轨迹的全部 $W$ 个时段 [@RefMT05; @RefTS10; @RefTS11]。

$$
\begin{aligned}
\Pr(\kappa=k)&=\pi_k,\qquad
f_{s\mid k}(s)=\frac{\alpha_k^{\alpha_k}}{\Gamma(\alpha_k)}
s^{-\alpha_k-1}\exp(-\alpha_k/s),\\
z\mid(k,s)&\sim\mathcal N_r(\mu_k,s\Sigma_k),\\
z&\sim\sum_k\pi_k\,t_r(\mu_k,\Sigma_k,\nu_k).
\end{aligned}
$$

给定分量 $k$ 后，重构全过程电压的位置向量为 $m_{X,k}=\bar X+U_r\mu_k$，条件协方差为 $sU_r\Sigma_k U_r^{\mathsf T}$。同一分量内的各非退化线性边缘共用自由度 $\nu_k$，不同混合分量通过各自的权重、位置、散布结构与自由度区分平稳运行簇与大幅波动簇，在所选子空间内联合表征相邻时段及跨阶段时段的线性相关与尾部同现；该共尺度结构对短时滞、跨天气阶段及长时滞真实尾部依赖的近似精度由独立交流潮流轨迹分层检验。令 $m_{1,k}=\nu_k/(\nu_k-2)$。在全部正权重分量满足相应矩存在条件时，全过程电压均值 $m_X$ 及协方差为

$$
m_X=\sum_k\pi_k m_{X,k},\qquad
\operatorname{Cov}(\widehat X)=\sum_k\pi_k
\left[m_{1,k}U_r\Sigma_k U_r^{\mathsf T}
+(m_{X,k}-m_X)(m_{X,k}-m_X)^{\mathsf T}\right].
$$

| 所求量 | 对全部正权重分量自由度的充分条件 |
| --- | --- |
| 全过程电压均值。 | $\nu_k>1$。 |
| 全过程电压协方差与纯一次仿射输出二阶矩。 | $\nu_k>2$。 |
| 一般无界实二次仿射输出的一阶绝对矩、对应无界越限损失的期望及条件风险价值。 | $\nu_k>2$。 |
| 一般无界实二次仿射输出的二阶矩及跨时段功率滞后协方差。 | $\nu_k>4$。 |

对训练子空间坐标采用期望极大化估计。每轮按分量密度计算样本的后验分量概率，并由后验伽马分布计算逆尺度与对数逆尺度的期望。用后验分量概率更新权重，用其与逆尺度期望的乘积更新位置和散布。对更新所得散布矩阵作特征值分解，将小于预先给定下界 $\lambda_{\min}>0$ 的特征值置为 $\lambda_{\min}$。据逆尺度后验期望在预设正数区间 $[\nu_{\mathrm{lo}},\nu_{\mathrm{hi}}]$ 内求解各分量自由度的一维条件极大化问题，按约束对数似然比较初值并核对收敛。统一报告一般二次潮流滞后协方差时取 $\nu_{\mathrm{lo}}>4$，仅报告事件概率与一阶越限期望及条件风险价值时可取 $\nu_{\mathrm{lo}}>2$；事件概率及有界指示变量的矩对任意正自由度恒存在。训练阶段同步登记各分量有效样本量 $n_k$、散布特征值下界触发次数及自由度似然曲线，以核查各分量自由度的样本可辨识性。

高斯混合对照在相同天气过程、相同训练子空间坐标和相同子空间基底内估计，采用相同分量数及散布特征值下界，分量参数独立拟合。其表达式为 $z\sim\sum_k\pi_k^{\mathrm G}\mathcal N_r(\mu_k^{\mathrm G},\Sigma_k^{\mathrm G})$。后续对两模型使用同一重构和同一事件定义，在独立检验集的工程限值处比较误差。

### 正定散布与自由度估计

令 $z_j$ 为第 $j$ 条训练轨迹的子空间坐标向量，$n_{\mathrm{tr}}$ 为训练轨迹数。令 $d_{jk}=(z_j-\mu_k)^{\mathsf T}\Sigma_k^{-1}(z_j-\mu_k)$，并记 $t_k(z_j)$ 为第 $k$ 个分量的 $r$ 维 Student-t 密度。当前参数下的后验分量概率和逆尺度后验为

$$
\gamma_{jk}=\frac{\pi_k t_k(z_j)}{\sum_l\pi_l t_l(z_j)},\qquad
s^{-1}\mid z_j,k\sim\operatorname{Gamma}
\left(\frac{\nu_k+r}{2},\frac{\nu_k+d_{jk}}2\right),
$$

其中伽马分布的第二个参数为速率。以 $\psi$ 表示对数伽马函数的导数，有

$$
w_{jk}^{(s)}=\mathbb E[s^{-1}\mid z_j,k]=\frac{\nu_k+r}{\nu_k+d_{jk}},
\qquad
\ell_{jk}^{(s)}=\mathbb E[\log s^{-1}\mid z_j,k]
=\psi\left(\frac{\nu_k+r}{2}\right)-\log\left(\frac{\nu_k+d_{jk}}2\right).
$$

令 $n_k=\sum_j\gamma_{jk}$。权重、位置及未施加特征值下界的散布更新为

$$
\begin{aligned}
\pi_k^{\mathrm{new}}&=n_k/n_{\mathrm{tr}},
&\mu_k^{\mathrm{new}}&=\frac{\sum_j\gamma_{jk}w_{jk}^{(s)}z_j}{\sum_j\gamma_{jk}w_{jk}^{(s)}},\\
S_k&=\frac1{n_k}\sum_j\gamma_{jk}w_{jk}^{(s)}
(z_j-\mu_k^{\mathrm{new}})(z_j-\mu_k^{\mathrm{new}})^{\mathsf T}
=O_k\operatorname{diag}(\lambda_{k1},\ldots,\lambda_{kr})O_k^{\mathsf T},\\
\Sigma_k^{\mathrm{new}}
&=O_k\operatorname{diag}\!\big(\max\{\lambda_{k1},\lambda_{\min}\},\ldots,
\max\{\lambda_{kr},\lambda_{\min}\}\big)O_k^{\mathsf T}.
\end{aligned}
$$

散布更新最小化 $\log\det\Sigma_k+\operatorname{tr}(\Sigma_k^{-1}S_k)$，约束为 $\Sigma_k\succeq\lambda_{\min}I_r$。令 $\Theta_k=\Sigma_k^{-1}$，目标转为 $-\log\det\Theta_k+\operatorname{tr}(\Theta_k S_k)$，约束等价为 $0\prec\Theta_k\preceq\lambda_{\min}^{-1}I_r$。在 $S_k$ 的正交特征坐标 $\widetilde\Theta_k=O_k^{\mathsf T}\Theta_k O_k$ 中，任意可行矩阵的对角元由瑞利商限定在 $(0,\lambda_{\min}^{-1}]$ 内；固定对角元并将非对角元置零后，所得对角矩阵仍满足上界约束、保持与对角特征值矩阵乘积的迹不变，且由 Hadamard 行列式不等式扩大或保持行列式。于是各特征方向退化为一维严格凸优化，唯一极小解给出上述下界截断公式。由于 $\lambda_{\min}>0$，所有保留分量均有严格正定的散布矩阵。

在先前后验量固定时，$\nu_k$ 更新在 $[\nu_{\mathrm{lo}},\nu_{\mathrm{hi}}]\subset(0,\infty)$ 内极大化逆尺度的期望对数密度。内部最优值满足

$$
\log(\nu_k/2)-\psi(\nu_k/2)+1+
\frac{1}{n_k}\sum_j\gamma_{jk}(\ell_{jk}^{(s)}-w_{jk}^{(s)})=0 .
$$

若最大值位于边界，取相应边界值。保留分量需要 $n_k>0$。遇到数值空分量时以其他训练初值重新拟合并登记。高斯对照采用分量后验权重更新位置和散布，以上散布公式取 $w_{jk}^{(s)}=1$，再应用相同特征值下界。

对任意实数 $0<p<\nu_k/2$，逆伽马矩为 $\mathbb E[s^p\mid k]=\alpha_k^p\Gamma(\alpha_k-p)/\Gamma(\alpha_k)$。$z-\mu_k=\sqrt{s}\Sigma_k^{1/2}\xi$，所以分量电压 $p$ 阶绝对矩以 $\nu_k>p$ 为充分条件。实二次仿射输出绝对值受常数倍的 $1+\|z\|^2$ 控制，其 $p$ 阶绝对矩以 $\nu_k>2p$ 为充分条件。该结论同样适用于两个二次输出的乘积矩核对。线性或恒定等退化输出可按其实际次数另行核查。

## 相邻时段连续越限与窗口累计越限时长计算（Consecutive Limit Violations and Window Cumulative Violation Duration）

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

极端稀有越限事件主要由大尺度区域 $s\gg 1$ 贡献；若在逆尺度变换 $\omega=\alpha_k/s$ 上采用固定阶数的广义 Gauss-Laguerre 求积，零点右侧的无节点空隙会漏算 $\omega\to 0^+$ 对应的重尾质量。为此引入单位区间有理变换 $\zeta=(1+\sqrt{s})^{-1}\in(0,1)$，即 $s(\zeta)=((1-\zeta)/\zeta)^2$，其雅可比绝对值为 $2(1-\zeta)\zeta^{-3}$。对于任一条件概率 $f_k(s)\in[0,1]$，混合期望化为 $(0,1)$ 上的正常积分

$$
\begin{aligned}
\sum_k\pi_k\mathbb E[f_k(s)\mid k]
&=\sum_k\pi_k\int_0^1 f_k\big(s(\zeta)\big)\,g_k(\zeta)\,\mathrm d\zeta,\\
g_k(\zeta)
&=\frac{2\alpha_k^{\alpha_k}}{\Gamma(\alpha_k)}
\zeta^{\nu_k-1}(1-\zeta)^{-\nu_k-1}
\exp\!\left(-\alpha_k\left(\frac{\zeta}{1-\zeta}\right)^2\right).
\end{aligned}
$$

对任意 $\nu_k>0$，$g_k(\zeta)$ 在 $\zeta\to 0^+$ 处代数可积，在 $\zeta\to 1^-$ 处超指数衰减至零。由于 $0\le f_k(s)\le 1$，对左端点小截断 $\delta_s\in(0,1)$，区间 $(0,\delta_s)$ 上的重尾贡献恒满足闭式不完全伽马分布上界 $\Pr_k(\zeta<\delta_s)=\gamma(\alpha_k,\alpha_k\delta_s^2/(1-\delta_s)^2)/\Gamma(\alpha_k)$，其中 $\gamma(\cdot,\cdot)$ 为下不完全伽马函数。给定工程可报告极小概率下限 $p_{\min}$ 与总数值误差预算，先取 $\delta_s$ 使 $\Pr_k(\zeta<\delta_s)\le\varepsilon_{\mathrm{tail}}\ll p_{\min}$，并在 $[\delta_s,1]$ 内设置按数量级递进的固定分段点以覆盖重尾过渡区，再采用向量化高斯-克朗罗德自适应求积 [@RefMT08] 按停止判据 $\max\{\varepsilon_{\mathrm{abs}}^{(s)},\varepsilon_{\mathrm{rel}}^{(s)}|\hat I_k|\}$ 计算，全部尺度节点 $s(\zeta)$ 仍复用同一次特征分解结果。

在条件分布连续点 $y$，Gil-Pelaez 反演给出

$$
F_{q\mid k,s}(y)
=\tfrac12-\frac1\pi\int_0^\infty
\frac{\operatorname{Im}\!\left[e^{-\mathrm j uy}\phi_{q\mid k,s}(u)\right]}{u}\,\mathrm du.
$$

在连续点可用上述公式计算 $H_t>0$ 的概率。若分量上的 $q$ 为常数，则直接比较该常数与限值。对一般有质量点的分布，严格上限事件使用 $1-F_{Y_t}(y_\star)$，严格下限事件使用 $F_{Y_t}(y_\star^-)$。数值求解分别独立校核外层尺度求积容差、内层频率截断、阻尼参数与损失尾积分上限，并以具有闭式尾概率的一元 Student-t 平方分布、两节点圆盘积分和秩退化一次输出作为解析精度基准；对极小概率设定可报告下限 $p_{\min}$，低于 $p_{\min}$ 的结果按绝对与相对容差界报告，固定高斯尺度下另用 Davies 方法复核。

**越限严重程度。** 定义正部函数 $[x]_+=\max(x,0)$ 与越限损失 $L=[H_t]_+$。记 $\overline F_L(l)=\Pr(L>l)$。对置信水平 $0<\beta<1$，由正部函数的尾积分和一般损失分布的条件风险价值定义，得到 [@RefMT07]。

$$
\mathbb E L=\int_0^\infty\overline F_L(l)\,\mathrm dl,\qquad
\operatorname{CVaR}_\beta(L)=\inf_{\eta\ge0}
\left\{\eta+\frac{\int_\eta^\infty\overline F_L(l)\,\mathrm dl}{1-\beta}\right\}.
$$

最优阈值满足 $F_L(\eta^-)\le\beta\le F_L(\eta)$。在 $\beta\le F_L(0)$ 时，$\eta=0$ 是一个最优解。电压幅值平方下限损失的上界为 $V_\star^2$，因此所有正阶矩和上述风险量均有限。一般无界二次上尾损失在全部正权重分量 $\nu_k>2$ 时具有有限一阶矩，在 $\nu_k>4$ 时具有有限二阶矩。无界二次下尾损失适用相同的充分条件。

设 $V_\star$ 为幅值限值，幅值平方损失与幅值损失满足 $L_{\mathrm{sq}}=(|V|+V_\star)L_{\mathrm{mag}}$。按幅值报告时，计算 $l\ge0$ 处的上限损失尾概率 $\Pr(U>(V_\star+l)^2)$，或计算 $0\le l<V_\star$ 时的下限损失尾概率 $\Pr(U<(V_\star-l)^2)$。下限损失在 $l\ge V_\star$ 时的尾概率为零。对幅值损失的尾概率重新积分。采用电压幅值平方和幅值报告时，单位分别为 $\mathrm{p.u.}^2$ 和 $\mathrm{p.u.}$。幅值上限损失的尾部由电压向量范数控制，在全部正权重分量满足 $\nu_k>1$ 时具有一阶矩，满足 $\nu_k>2$ 时具有二阶矩。

**双时段联合反演。** 对同一天气过程内时段 $a,b$，堆叠其完整电压得到 $[v_a^{\mathsf T},v_b^{\mathsf T}]^{\mathsf T}$。两个带方向的超限量先写为正超限事件并把阈值并入常数项，再分别除以各自的正特征量纲尺度 $\varsigma_1,\varsigma_2>0$，化为同一子空间坐标向量 $z$ 上的无量纲实二次仿射函数 $q_1,q_2$，此变换不改变严格正事件 $\{q_1>0,q_2>0\}$。其条件联合特征函数 $\Phi_{k,s}(u,v)=\mathbb E[\exp(\mathrm j u q_1+\mathrm j v q_2)\mid k,s]$ 由标量特征函数公式在单位频率处代入无量纲组合系数计算，组合系数为

$$
A(u,v)=uA_1+vA_2,\qquad
b(u,v)=ub_1+vb_2,\qquad c(u,v)=uc_1+vc_2.
$$

无量纲化后 $(u,v)$ 同属纯数频率空间；沿任一固定频率射线 $(u,\pm v)=\rho(\cos\theta,\pm\sin\theta)$，矩阵 $L_k^{\mathsf T}(A_1\cos\theta\pm A_2\sin\theta)L_k$ 的特征分解在全部射线频率 $\rho>0$ 与全部尺度节点 $s(\zeta)$ 上复用。令 $\boldsymbol\epsilon=(\epsilon_1,\epsilon_2)$ 为两个正的阻尼参数，记 $J_{\boldsymbol\epsilon}(u,v)=e^{-\epsilon_1u-\epsilon_2v}$。当两个事件在零阈值边界处均无概率质量时，条件联合概率为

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

二维被积函数在坐标轴及原点处具有有限可去极限，在坐标轴邻域直接采用下文导出的闭式偏导表达式可避免相近实部相减引发的有效数字抵消。用指数阻尼的正弦积分表示两个事件的符号函数，再展开两个指示变量的乘积即可得到上式；即使 $(q_1,q_2)$ 的联合分布退化，只要各自受检阈值处无概率质量，上式依然成立。若其中一个函数恒为常数，则先按严格不等式判定该常数事件，再计算另一事件的边缘概率。每个双时段分布均从同一个全过程联合模型提取。通过改变符号与平移限值，同式可计算任意方向组合，分量与尺度按前述自适应求积计算。

令 $p_a=\Pr(H_a>0)$，$p_{ab}=\Pr(H_a>0,H_b>0)$。令 $b=a+1$ 得相邻时段同向连续越限概率。$p_a>0$ 时，后时段在前时段已越限条件下的越限概率为 $p_{ab}/p_a$。

### 高斯矩与反演公式的推导

令 $w_t=v_t-\bar v_{t,k}$。给定 $k,s$，输出可展开为 $Y_t=q_{t,k}+2d_{t,k}^{\mathsf T}w_t+w_t^{\mathsf T}M_tw_t$，且 $\mathbb E[w_aw_b^{\mathsf T}\mid k,s]=s\Sigma_{ab,k}$。线性项与二次项的交叉矩为中心高斯三阶矩，故为零。两个二次项的乘积期望经四阶高斯矩配对产生三项。其中同一时段内配对的一项等于二次项条件均值的乘积，另两项均为 $s^2\operatorname{tr}(M_a\Sigma_{ab,k}M_b\Sigma_{ba,k})$。条件协方差由此得到。随后分别对共享尺度与分量编号应用全协方差公式。该推导允许完整电压的分量散布奇异，因为条件电压由正定子空间分布仿射生成。

为推导特征函数，令 $\tilde\xi=Q_k^{\mathsf T}\xi\sim\mathcal N_r(0,I_r)$，将 $z=\mu_k+\sqrt{s}L_k Q_k\tilde\xi$ 代入二次仿射函数，得到 $q=q_{0,k}+2\sqrt{s}\tilde f_k^{\mathsf T}\tilde\xi+s\tilde\xi^{\mathsf T}\Lambda_k\tilde\xi$。乘以标准高斯密度后，积分中的指数是

$$
\mathrm j u q_{0,k}-\tfrac12\tilde\xi^{\mathsf T}(I_r-2\mathrm j u s\Lambda_k)\tilde\xi+2\mathrm j u\sqrt{s}\tilde f_k^{\mathsf T}\tilde\xi .
$$

沿对角阵 $\Lambda_k$ 的 $r$ 个独立坐标逐维配方积分，第 $m$ 维二次项系数 $1-2\mathrm j u s\vartheta_{km}$ 的实部恒为 $1$，主值平方根在实轴上处处连续并在零频率处取 $1$。对一维和二维正超限事件，使用下式。

$$
\frac{2}{\pi}\int_0^\infty e^{-\epsilon u}\frac{\sin(ux)}u\,\mathrm du
=\frac{2}{\pi}\arctan(x/\epsilon)
\ \xrightarrow[\epsilon\downarrow0]{}\ \operatorname{sgn}(x).
$$

给定 $k,s$ 时，二次仿射输出具有有限绝对矩。在正的 $\epsilon$ 下可交换条件期望与阻尼积分。按 $(1+\operatorname{sgn}x)/2$ 表示无边界质量的严格正事件指示变量，并用 $2\sin(uq_1)\sin(vq_2)=\cos(uq_1-vq_2)-\cos(uq_1+vq_2)$ 展开乘积。阻尼符号函数有统一上界，故可在条件期望中取极限。对二维被积函数的坐标轴可去极限，设 $D_{k,1}=Q_k\Lambda_{k,1}Q_k^{\mathsf T}$，记 $\widetilde D_{k,2}=Q_k^{\mathsf T}L_k^{\mathsf T}A_2 L_k Q_k$、$\tilde f_{k,2}=Q_k^{\mathsf T}L_k^{\mathsf T}(A_2\mu_k+b_2)$、$W_u=(I_r-2\mathrm j u s\Lambda_{k,1})^{-1}$ 及 $\eta_u=2\mathrm j u\sqrt{s}W_u\tilde f_{k,1}$，由复高斯一次与二次矩立得

$$
\begin{aligned}
\lim_{v\downarrow 0}\frac{\operatorname{Re}\Phi_{k,s}(u,-v)-\operatorname{Re}\Phi_{k,s}(u,v)}{uv}
&=-\frac{2}{u}\operatorname{Re}\!\left.\frac{\partial\Phi_{k,s}(u,v)}{\partial v}\right|_{v=0},\\
\left.\frac{\partial\Phi_{k,s}(u,v)}{\partial v}\right|_{v=0}
&=\mathrm j\Phi_{k,s}(u,0)\Big[q_{0,2}+2\sqrt{s}\tilde f_{k,2}^{\mathsf T}\eta_u
+s\big(\eta_u^{\mathsf T}\widetilde D_{k,2}\eta_u+\operatorname{tr}(\widetilde D_{k,2}W_u)\big)\Big],
\end{aligned}
$$

$u\downarrow 0$ 时互换下标 $1,2$，$(u,v)\downarrow(0,0)$ 时极限为 $2\mathbb E[q_1q_2\mid k,s]$。数值实现将阻尼因子 $J_{\boldsymbol\epsilon}(u,v)$ 与未乘阻尼的无奇异核分开相乘，仅在随当前尺度 $s$ 和内层求积容差收缩的极窄轴邻域内启用轴极限替换以控制泰勒余项。若需计算带等号的二维分布函数，在恒定分量上按包含等号的事件直接比较。高斯混合模型在每个分量取 $s=1$，并省去尺度积分。

固定尺度 $s$ 时，对角形式直接将 $q$ 写成加权独立非中心卡方变量、零特征值方向的独立正态项与常数之和。对非零特征值 $\vartheta_{km}$ 及该方向的一次项坐标 $\tilde f_{km}$，配方项为 $s\vartheta_{km}(\tilde\xi_m+\tilde f_{km}/(\sqrt{s}\vartheta_{km}))^2-\tilde f_{km}^2/\vartheta_{km}$。该形式给出 Davies 复核所需的非中心参数和常数。反演精度校验分别改变左端点截断 $\delta_s$、分段点、外层自适应求积容差、内层积分上限、积分容差与阻尼量，并在一元 Student-t 平方闭式尾概率、两节点圆盘积分和秩退化输出上逐级复核。文献依据为 [Gil-Pelaez 的反演公式](https://doi.org/10.1093/biomet/38.3-4.481)、[Davies 的平方和分布算法](https://doi.org/10.2307/2346911)、[QUADPACK 求积例程](https://netlib.org/quadpack/dqk21.f)及向量化自适应求积算法 [@RefMT08]。

### 两节点教学算例的既有推导

#### 源荷轨迹

同一 `trajectoryId` 的两个时段使用同一源荷轨迹。节点有功、无功净注入为

$$
P_t=P_{\mathrm{wind},t}+P_{\mathrm{PV},t}-P_{\mathrm{load},t},
\qquad
Q_t=Q_{\mathrm{wind},t}+Q_{\mathrm{PV},t}-Q_{\mathrm{load},t}.
$$

潮流方程使用由基准容量换算的标幺注入。真实数据应保留风、光、荷设备的无功测量或计算依据。

#### 两节点交流电压

设平衡节点复电压为 1 p.u.，线路串联阻抗为 $z=r+\mathrm j x$，PQ 节点复电压为 $V_t=e_t+\mathrm j f_t$。采用节点向线路注入为正的约定，节点复功率满足

$$
S_t=P_t+\mathrm j Q_t=V_t\overline{(V_t-1)/z}.
$$

乘以 $\overline z$ 后得 $\overline z S_t=|V_t|^2-V_t$。因此

$$
f_t=-\operatorname{Im}(\overline z S_t),\qquad
e_t=\frac{1+\sqrt{1+4[\operatorname{Re}(\overline zS_t)-f_t^2]}}{2}.
$$

判别式为非负时取加号对应的高电压解，并用原交流功率方程核对残差。电压实部和虚部按轨迹组成 $X=(e_1,f_1,e_2,f_2)^\mathsf T$。令 $x_t=(e_t,f_t)^\mathsf T$，则 $|V_t|^2=x_t^\mathsf T x_t$，其增广矩阵分别为 $\operatorname{diag}(I_2,0)$ 和 $\operatorname{diag}(0,I_2)$。

#### 给定联合电压模型后的概率

设 $X$ 服从有限 Student-t 混合模型，分量参数为 $\pi_k,\mu_k,\Sigma_k,\nu_k$。令 $D=\{x:\lVert x\rVert_2<V_{\min}\}$。两个时段的电压均低于限值的概率为

$$
p_{12}=\sum_k\pi_k\int_D f_{1,k}(u)\Pr(x_2\in D\mid x_1=u,k)\,\mathrm du.
$$

第 $k$ 个分量中，第二时段的条件位置为
$\mu_2+\Sigma_{21}\Sigma_{11}^{-1}(u-\mu_1)$。令
$\delta=(u-\mu_1)^\mathsf T\Sigma_{11}^{-1}(u-\mu_1)$，则条件尺度为
$\frac{\nu_k+\delta}{\nu_k+2}(\Sigma_{22}-\Sigma_{21}\Sigma_{11}^{-1}\Sigma_{12})$，
自由度为 $\nu_k+2$。固定第二时段的虚部后，实部的允许区间概率由一元条件 Student-t CDF 求得，余下坐标做数值积分。标准多元 Student-t 分量的共同随机尺度也影响联合概率。

时间独立对照取两个完整逐时边缘概率的乘积。条件概率 $\Pr(x_2\in D\mid x_1\in D)$ 在首时段事件概率为正时由 $p_{12}/\Pr(x_1\in D)$ 求得。给定电压模型后的表达与源荷经交流潮流诱导的真实概率分别核对。

### 首时段条件分布及两种反演的等价证明

在两节点教学算例中，将第 $k$ 个四维分量的位置与散布按 $x_1$、$x_2$ 分块。其中 $\mu_1,\mu_2,\Sigma_{11},\Sigma_{12},\Sigma_{21},\Sigma_{22}$ 在本段均对应同一分量 $k$。给定 $s$ 时，用高斯条件分布得到第二时段条件位置 $\mu_{2\mid1}=\mu_2+\Sigma_{21}\Sigma_{11}^{-1}(u-\mu_1)$，条件协方差为 $s\Sigma_{2\mid1}$，其中 $\Sigma_{2\mid1}=\Sigma_{22}-\Sigma_{21}\Sigma_{11}^{-1}\Sigma_{12}$。首时段二维观测将尺度后验更新为

$$
s\mid x_1=u,k\ \sim\
\operatorname{InvGamma}\left((\nu_k+2)/2,(\nu_k+\delta)/2\right),
\qquad
\delta=(u-\mu_1)^{\mathsf T}\Sigma_{11}^{-1}(u-\mu_1).
$$

对该后验尺度积分，恢复原圆盘积分所用的条件 Student-t 分布，其自由度为 $\nu_k+2$，其散布为 $(\nu_k+\delta)\Sigma_{2\mid1}/(\nu_k+2)$。固定第二时段虚部 $f_2=y$ 时，实部区间为 $(-\sqrt{V_{\min}^2-y^2},\,\sqrt{V_{\min}^2-y^2})$，对 $-V_{\min}<y<V_{\min}$ 的条件虚部边缘密度积分即可求取圆盘概率。

对每个 $k,s$，二维特征函数反演给出两个圆盘指示变量乘积的条件期望。先对 $s$ 积分并按分量求和，得整体圆盘事件概率。按 $x_1$ 先条件化时，由同一非负联合密度和条件概率作用于同一积分域，积分次序可交换，遂得到保留的圆盘条件积分。两种路径使用同一给定四维模型，因此 $p_{12}$ 和首时段边缘概率为正时的后时段条件概率均相等。等价性支持 C1 的理论部分。E01 的 MATLAB 数值核对以现有两节点入口和配对数据为准。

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

对同一全过程有效检验样本集 $\mathcal S_{\mathrm{proc}}$ 定义完整交流潮流经验概率 $p_{\mathrm{AC}}$、使用局部映射与必要重算得到的经验概率 $p_{\mathrm{map}}$ 和使用子空间重构电压得到的经验概率 $p_{\mathrm{proj}}$。令 $p_{\mathrm{fit}}$ 为给定所拟混合分布的精确事件概率，$p_{\mathrm{num}}$ 为数值反演结果。有符号四项误差分解恒等式为

$$
p_{\mathrm{num}}-p_{\mathrm{AC}}
=(p_{\mathrm{num}}-p_{\mathrm{fit}})
+(p_{\mathrm{fit}}-p_{\mathrm{proj}})
+(p_{\mathrm{proj}}-p_{\mathrm{map}})
+(p_{\mathrm{map}}-p_{\mathrm{AC}}).
$$

上式右端四项带正负号，彼此可能部分抵消，故须逐项报告绝对值与符号；相邻求积精度配置之差仅作为数值收敛诊断，第一项的尾部真值精度通过闭式解析基准及两节点圆盘条件积分独立核对。第二项同时包含分布族近似偏差与独立检验集有限样本统计波动，按独立时间块报告不确定性；同时满足 $\Pi A_{\tilde x}\Pi=A_{\tilde x}$ 与 $\Pi b_{\tilde x}=b_{\tilde x}$ 时第三项恒为零。条件概率在分母可辨识时分别核对分子与分母，并报告分母事件的样本数。

## 输电断面爬坡越限与节点爬坡不足评估（Transmission Interface Ramp Violation and Nodal Ramping Shortage Assessment）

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

若模型将首时段出力作为给定值，则当 $U_0^+<U_0^-$ 时剩余允许区间为空、总不足概率取 $1$，当 $U_0^-\le U_0^+$ 时按 $R_0>U_0^+$ 和 $R_0<U_0^-$ 的一维尾概率求取上下调不足概率。若首时段出力由随机模型生成且观测到 $G_{0,a}=g_{0,a}^{\mathrm{obs}}$，因固定平衡相量满足 $a_0^{\mathsf T}E=0$ 与 $b_0^{\mathsf T}E=0$，有 $E^{\mathsf T}M_{P_0}E=0$，故 $G_{0,a}(z)=\beta_{0,a}^{\mathsf T}z+\gamma_{0,a}$ 为子空间坐标 $z$ 的纯一次仿射函数；当 $r>1$ 且 $\beta_{0,a}\ne 0$ 时，按多元 Student-t 混合对线性等式观测的封闭性质直接更新条件分量权重、自由度 $\nu_k+1$ 及条件正定子空间分布 [@RefTS11]，再对 $U_0^\pm(g_{0,a}^{\mathrm{obs}})$ 执行一维反演；当 $r=1$ 且 $\beta_{0,a}\ne 0$ 时观测唯一确定子空间坐标并直接判定事件，当 $\beta_{0,a}=0$ 时先核查观测值与常数 $\gamma_{0,a}$ 相容后再采用无条件分布。若仅考核爬坡速率，直接用 $B_0^+,B_0^-$ 及 $R_0$ 的一维分布。首时段出力随机且同时考核末时段出力限值时，设

$$
Z_0^+=\max\{R_0-B_0^+,\ G_{0,b}-\overline G_{0,b}\},\qquad
Z_0^-=\max\{B_0^--R_0,\ \underline G_{0,b}-G_{0,b}\}.
$$

各向不足概率为 $\Pr(Z_0^\pm>0)$，期望灵活性缺额为 $\mathbb E\big[[Z_0^\pm]_+\big]=\int_0^\infty\Pr(Z_0^\pm>l)\,\mathrm dl$，单位为 MW。对任一方向，将最大值内两个实二次仿射量的上限事件取并集，以两个边缘尾概率之和减去第三节的联合尾概率求值。当 $B_0^+<B_0^-$ 或 $\overline G_{0,b}<\underline G_{0,b}$ 时闭矩形为空、任一方向不足概率为 $1$；否则令 $F_{R_0,G_{0,b}}$ 为 $(R_0,G_{0,b})$ 的二维分布函数，闭矩形 $[B_0^-,B_0^+]\times[\underline G_{0,b},\overline G_{0,b}]$ 内无不足概率由带左极限的四项容斥式 $F_{R_0,G_{0,b}}(B_0^+,\overline G_{0,b})-F_{R_0,G_{0,b}}((B_0^-)^-,\overline G_{0,b})-F_{R_0,G_{0,b}}(B_0^+,(\underline G_{0,b})^-)+F_{R_0,G_{0,b}}((B_0^-)^-,(\underline G_{0,b})^-)$ 给出，任一方向发生不足的概率为 $1$ 减去该闭矩形概率。首时段出力越限按首时段运行状态单列。对于无界缺额，使用第三节的损失矩条件。

**固定计划基准下的单节点爬坡筛查。** 选非平衡母线 $i$，在两个时段各叠加一个以 MW 计的净负荷增量 $\delta_t$，净有功注入相应改为 $P_{i,t}^{\mathrm{da}}-\delta_t/S_{\mathrm B}$。该增量采用固定无功的输入设定。其余非平衡母线的源荷设定保持日前计划。PV 发电机仍按同一稳压及无功限幅规则响应，平衡机组仍承担全网净注入和交流有功损耗的变化。令 $d_{g,t}=G_{g,t}-G_{g,t}^{\mathrm{da}}$ 为机组 $g$ 的出力偏离量，$\mathcal G$ 为受出力、爬坡或无功限值约束的机组集合。两时段交流约束可行集 $\mathcal F_i$ 由下列条件共同定义。

- 对 $t\in\{a,b\}$，满足第一节的交流节点方程、平衡电压、PV 稳压与互补限幅条件及指定连续运行解分支。对 $j\ne0,i$ 取 $P_{j,t}=P_{j,t}^{\mathrm{da}}$。除按 PV 规则求得的受控无功外，各节点无功源荷设定保持日前计划。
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

在非空可行集上统一按日前计划事前筛查口径允许 $(\delta_a,\delta_b)$ 在 $\mathcal F_i$ 内共同变化，求取投影端点 $B_i^-=\inf_{\mathcal F_i}(\delta_b-\delta_a)$ 与 $B_i^+=\sup_{\mathcal F_i}(\delta_b-\delta_a)$。可行局部优化结果为全局投影范围的内侧估计，凸松弛问题提供下端点的下界与上端点的上界；由指示函数与正部函数关于阈值的单调性，可行局部端点给出的筛查概率和期望缺额均为全局端点对应指标的上界，松弛外界给出的结果均为下界。登记两端点的求解状态、约束残差与松弛外界。非凸可行集的投影内部仍可能存在不可行空隙，空集与未取得有限端点的情形单列。事前上、下方向筛查概率由 $\Pr(R_i>B_i^+)$ 与 $\Pr(R_i<B_i^-)$ 给出，相应期望缺额为 $\mathbb E\big[[R_i-B_i^+]_+\big]$ 与 $\mathbb E\big[[B_i^--R_i]_+\big]$。这些指标限定为其余节点固定在日前计划时的事前单节点端点筛查指标；若在日内运行中评估已知首时段节点偏差 $\delta_a=\delta_a^{\mathrm{obs}}$ 后的条件筛查风险，则可行集端点与需求侧爬坡分布均须同时以该观测偏差为条件，不属于本文日前事前筛查指标范围。用配对输入轨迹计算节点爬坡，采用电压模型反演时则使用下文的节点爬坡重构量并核对其误差。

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
| 平衡机组爬坡速率越限。 | 将从首时段 $a$ 至末时段 $b$ 的速率检验登记在 $\tau=b$，事件为 $R_0>B_0^+$ 或 $R_0<B_0^-$。 |

每行的两个事件均由同一双时段电压向量上的实二次仿射函数定义。把给定方向与阈值写入两个超限量的系数，利用第三节联合特征函数计算 $p_{i,q}=\Pr(E_i\cap E_q)$。若需进一步评估节点事件 $E_i$ 与计及末时段出力上限的平衡上调不足并集 $\{Z_0^+>0\}$ 同时发生，可分别由二维反演计算 $p_{i,R}=\Pr(E_i\cap\{R_0>B_0^+\})$ 与 $p_{i,G}=\Pr(E_i\cap\{G_{0,b}>\overline G_{0,b}\})$，直接给出精确上下界 $\max\{p_{i,R},p_{i,G}\}\le\Pr(E_i\cap\{Z_0^+>0\})\le\min\{p_i,p_{i,R}+p_{i,G}\}$；下调方向同理，三事件交集的精确求值则需三维正象限积分。若 $p_i=\Pr(E_i)>0$，则 $\Pr(E_q\mid E_i)=p_{i,q}/p_i$。同时报告该方向的节点阈值与第二事件的时段。同现概率衡量同一输入轨迹中的联合风险。

在独立检验集的全过程有效轨迹集合 $\mathcal S_{\mathrm{proc}}$ 上，记轨迹数为 $n_{\mathrm{ev}}=n_{\mathrm{proc}}$，由输入直接计算 $R_i^{\mathrm{in}}=S_{\mathrm B}(\Delta N_i^{\mathrm{in}}-\Delta N_i^{\mathrm{da}})$，再以逐时完整交流潮流判断第二事件。对第 $j$ 条有效轨迹，以 $e_{ij}=\widehat R_{ij}-R_{ij}^{\mathrm{in}}$ 计算节点爬坡重建误差。排除恒定无误差的平衡母线固定坐标，用完整交流潮流非平衡电压 $x_{t,j}^{\mathrm{AC}}$ 核对重构非平衡电压 $\widehat x_{t,j}$，同步登记受检母线与支路电气量的重构误差，并用输入轨迹和完整潮流的事件指示变量计算联合概率参照。

$$
\begin{aligned}
p_{i,q}^{\mathrm{ref}}&=\frac1{n_{\mathrm{ev}}}\sum_{j=1}^{n_{\mathrm{ev}}}
\mathbf1\{E_{ij}^{\mathrm{in}}\}\mathbf1\{E_{qj}^{\mathrm{AC}}\},\\
e_{i,q}^{p}&=p_{i,q}^{\mathrm{num}}-p_{i,q}^{\mathrm{ref}},\\
e_{i,q}^{\mathrm{cond}}&=
\frac{p_{i,q}^{\mathrm{num}}}{p_i^{\mathrm{num}}}
-\frac{p_{i,q}^{\mathrm{ref}}}{p_i^{\mathrm{ref}}},\\
\mathrm{RMSE}_{x_t}&=\left(\frac1{d\,n_{\mathrm{ev}}}\sum_{j=1}^{n_{\mathrm{ev}}}
  \|\widehat x_{t,j}-x_{t,j}^{\mathrm{AC}}\|^2\right)^{1/2},\\
\mathrm{RMSE}_{R_i}&=\left(\frac1{n_{\mathrm{ev}}}\sum_{j=1}^{n_{\mathrm{ev}}}e_{ij}^2\right)^{1/2}.
\end{aligned}
$$

条件概率误差在两项分母均为正时计算，其中 $p_i^{\mathrm{num}}$ 与 $p_i^{\mathrm{ref}}$ 分别由节点事件的边缘反演及输入轨迹的事件指示变量平均值给出。单独将参照中的节点事件换为由同一轨迹的重构电压计算的事件，其余条件保持相同，用两次联合概率之差量化节点爬坡重建对事件的影响。随后按第三节的方法核对完整联合概率与条件概率及其有限样本不确定性。

### 平衡机组余量与成对检验

以 $G_{0,b}=G_{0,a}+\Delta G_0^{\mathrm{da}}+R_0$ 代入剩余出力端点，直接得到 $R_0-U_0^+=Z_0^+$，$U_0^--R_0=Z_0^-$。例如上调方向在损失阈值 $l\ge0$ 处满足

$$
\begin{aligned}
\Pr(Z_0^+>l)
&=\Pr(R_0>B_0^++l)+\Pr(G_{0,b}>\overline G_{0,b}+l)\\
&\quad-\Pr(R_0>B_0^++l,\ G_{0,b}>\overline G_{0,b}+l).
\end{aligned}
$$

下调方向将两事件改为 $R_0<B_0^--l$ 与 $G_{0,b}<\underline G_{0,b}-l$。这两式给出概率及期望缺额的共同计算方式。当观测到首时段出力 $G_{0,a}=g_{0,a}^{\mathrm{obs}}$ 且 $r>1,\beta_{0,a}\ne 0$ 时，令 $\mu_{g,k}=\beta_{0,a}^{\mathsf T}\mu_k+\gamma_{0,a}$、$\sigma_{g,k}^2=\beta_{0,a}^{\mathsf T}\Sigma_k\beta_{0,a}$ 及 $\delta_{g,k}=(g_{0,a}^{\mathrm{obs}}-\mu_{g,k})^2/\sigma_{g,k}^2$，取列正交基 $V_\perp\in\mathbb R^{r\times(r-1)}$ 张成 $\beta_{0,a}$ 的正交补空间 [@RefTS11]，则 $z=\mu_{k\mid g}+V_\perp\tilde z$ 的条件混合参数显式为

$$
\begin{aligned}
\pi_{k\mid g}&=\frac{\pi_k\,t_1(g_{0,a}^{\mathrm{obs}};\mu_{g,k},\sigma_{g,k}^2,\nu_k)}
{\sum_l\pi_l\,t_1(g_{0,a}^{\mathrm{obs}};\mu_{g,l},\sigma_{g,l}^2,\nu_l)},&
\mu_{k\mid g}&=\mu_k+\frac{g_{0,a}^{\mathrm{obs}}-\mu_{g,k}}{\sigma_{g,k}^2}\Sigma_k\beta_{0,a},\\
\tilde z\mid(\kappa=k,\,G_{0,a}=g_{0,a}^{\mathrm{obs}})
&\sim t_{r-1}\!\big(0,\ \widetilde\Sigma_{k\mid g},\ \nu_k+1\big),&
\widetilde\Sigma_{k\mid g}&=\frac{\nu_k+\delta_{g,k}}{\nu_k+1}V_\perp^{\mathsf T}
\!\left(\Sigma_k-\frac{\Sigma_k\beta_{0,a}\beta_{0,a}^{\mathsf T}\Sigma_k}{\sigma_{g,k}^2}\right)V_\perp .
\end{aligned}
$$

由严格柯西不等式，$\widetilde\Sigma_{k\mid g}$ 为严格正定矩阵，可直接代入第三节的一维反演求取条件不足概率与条件期望缺额。

若全局下端点与上端点分别为 $B_i^-,B_i^+$，可行局部解所给上下端点分别记为 $B_{i,\mathrm{loc}}^-,B_{i,\mathrm{loc}}^+$，松弛外界记为 $B_{i,\mathrm{out}}^-,B_{i,\mathrm{out}}^+$。则

$$
B_{i,\mathrm{out}}^-\le B_i^-\le B_{i,\mathrm{loc}}^-,
\qquad
B_{i,\mathrm{loc}}^+\le B_i^+\le B_{i,\mathrm{out}}^+ .
$$

同一方向用外侧阈值比较所得的筛查概率与期望灵活性缺额均为对应全局端点指标的下界，用可行局部端点比较所得的筛查概率与期望灵活性缺额均为上界。投影内的不可行空隙须用另行可行性计算识别。

对节点爬坡误差，令 $e_{P_i,t}=q_{P_i,t}(z)-P_{i,t}^{\mathrm{in}}$，则同一轨迹的精确误差关系为

$$
e_{ij}=-S_{\mathrm B}\big(e_{P_i,b,j}-e_{P_i,a,j}\big).
$$

两个时段的误差随符号相抵或叠加。以完整潮流非平衡电压为参照，对每个时段用 $\widehat x_{t,j}-x_{t,j}^{\mathrm{AC}}$ 核对重构坐标，并在相同轨迹上检查第二事件对应的电流、电压或平衡机组爬坡量。若仅替换节点事件，经验联合概率的绝对变化不超过节点事件判定改变的比例。改变应发生于输入爬坡量与阈值的距离不超过该轨迹绝对爬坡重建误差的样本。该关系可检查越限边界附近的误差影响。
