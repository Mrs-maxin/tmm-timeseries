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

采用稳压及限幅状态与电压偏差相容的稳态规则。上限限幅状态要求 $U_i\le (V_{i,t}^{\mathrm{set}})^2$，下限限幅状态要求 $U_i\ge (V_{i,t}^{\mathrm{set}})^2$，等号处可按统一容差确定状态。多个母线限幅时同时更新其方程 [@RefMT04]。

对时段 $t$ 的给定平衡相量与方程组合 $\varrho$，在训练典型运行域内用完整交流潮流求得代表解 $\bar x$ 及对应设定 $\bar u$，以下略去代表量的时段与状态下标。记 $K_\varrho=\partial_xF_{\varrho,t}(\bar x)$，$H_{\varrho,j}$ 为第 $j$ 个左侧二次函数对 $x$ 的 Hessian 矩阵。令 $\mathcal H_\varrho[h,h]$ 的第 $j$ 个元素为 $h^{\mathsf T}H_{\varrho,j}h$。当 $K_\varrho$ 非奇异且轨迹处于该连续解支上时，对节点方程展开并按设定增量的阶次比较各项，得到

$$
h=K_\varrho^{-1}(u_{\varrho,t}-\bar u),\qquad
\widetilde x_t=\bar x+h-\tfrac12 K_\varrho^{-1}\mathcal H_\varrho[h,h].
$$

一阶项满足线性增量方程，二阶项抵消该增量在节点方程中产生的二次残差。固定状态域内的局部截断误差为 $O(\|u_{\varrho,t}-\bar u\|^3)$，状态切换后采用新状态的方程和代表解 [@RefMT06]。

以 $F_{\varrho,t}(\widetilde x_t)-u_{\varrho,t}$ 核对各有功、无功及电压幅值平方方程，分别采用 $\varepsilon_P$、$\varepsilon_Q$、$\varepsilon_U$ 容差。若稳压状态的无功上下限余量小于预设余量 $\varepsilon_{\mathrm{sw}}$，或限幅状态的电压幅值平方偏差绝对值小于 $\varepsilon_U$ 或符号不相容，则复核限幅状态。若新状态有相应代表解且残差和状态判据均通过，接收新状态的局部解。超出代表运行域、雅可比矩阵病态、残差超限、限幅状态不确定或缺少新状态代表解时，用同一设定重算完整交流潮流并核对所选解支。运行电压和支路潮流越限随所求得电压记录。

逐轨迹和时段登记原输入、使用的求解方式、残差、限幅母线及限幅方向。限幅比例以有效时段数为分母，同时报告完整潮流重算比例与未收敛比例，后两者以全部尝试时段数为分母。完整重算仍未收敛的时段单列，含未收敛时段的天气过程轨迹按原轨迹编号登记。概率比较使用各方法均有效的同一批配对轨迹，并报告其占全部尝试轨迹的比例。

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

这里 $\mathcal H_\varrho[h,\chi]_j=h^{\mathsf T}H_{\varrho,j}\chi$。在固定限幅状态和非奇异解支邻域内，$h$ 与 $\chi$ 的量级分别为 $\|u_{\varrho,t}-\bar u\|$ 与其平方。代入后残差仅含三阶与四阶项。由隐函数定理得到局部逆映射，其二阶展开正是 $\bar x+h+\chi$。代表点的潮流分支、信赖范围及雅可比条件数阈值由训练工况确定并登记，计划平衡相量不同时采用其对应运行域。

对稳压节点，以 $Q_{i,t}^{G}-\underline Q_{i,t}^G$ 和 $\overline Q_{i,t}^G-Q_{i,t}^{G}$ 检查无功裕度。若任一裕度非正或进入预设容差范围，则检查限幅状态。对限幅节点，检查无功方程残差和电压偏差方向。上下限各采用自己的方程组合。候选状态反复切换、存在多个容差内状态且运行解支无法确定时，用完整潮流解判定。平衡母线保留相量设定，其发电机无功超限按运行结果登记。在单节点可行集内，平衡机组无功限值同时约束可行性。

对经验概率以全部有效配对轨迹为分母，另行报告完整潮流重算比例、各状态的限幅比例及未收敛轨迹比例。若有 $n_\mathrm{fail}$ 条轨迹的事件结果未知，在全部 $n_\mathrm{all}$ 条尝试轨迹中已观察到 $n_\mathrm{event}$ 次事件，则可报告全样本事件频率的可能范围。

$$
\frac{n_\mathrm{event}}{n_\mathrm{all}}
\le \text{全样本事件频率}\le
\frac{n_\mathrm{event}+n_\mathrm{fail}}{n_\mathrm{all}}.
$$

该范围按指定事件所需全部时段均有效的标准计算，适用于评估未收敛样本对低概率事件的影响。

## 多时段节点电压的子空间 Student-t 混合建模（Multi-Period Subspace Student-t Mixture Modeling of Bus Voltages）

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

给定 $k,s$ 时，二次仿射输出具有有限绝对矩。在正的 $\epsilon$ 下可交换条件期望与阻尼积分。按 $(1+\operatorname{sgn}x)/2$ 表示无边界质量的严格正事件指示变量，并用 $2\sin(uq_1)\sin(vq_2)=\cos(uq_1-vq_2)-\cos(uq_1+vq_2)$ 展开乘积。阻尼符号函数有统一上界，故可在条件期望中取极限。若需计算带等号的二维分布函数，在恒定分量上按包含等号的事件直接比较。高斯混合模型在每个分量取 $s=1$，并省去尺度积分。

固定尺度 $s$ 时，对角形式直接将 $q$ 写成加权独立非中心卡方变量、零特征值方向的独立正态项与常数之和。对非零特征值 $\vartheta_{km}$ 及该方向的一次项坐标 $\tilde f_{km}$，配方项为 $s\vartheta_{km}(\tilde\xi_m+\tilde f_{km}/(\sqrt{s}\vartheta_{km}))^2-\tilde f_{km}^2/\vartheta_{km}$。该形式给出 Davies 复核所需的非中心参数和常数。反演收敛核对分别改变求积阶数、积分上限、积分容差与阻尼量。文献依据为 [Gil-Pelaez 的反演公式](https://doi.org/10.1093/biomet/38.3-4.481)、[Davies 的平方和分布算法](https://doi.org/10.2307/2346911)及 [NIST 广义 Gauss-Laguerre 求积](https://dlmf.nist.gov/3.5#v)。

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

对同一配对检验样本定义完整交流潮流经验概率 $p_{\mathrm{AC}}$、使用局部映射与必要重算得到的经验概率 $p_{\mathrm{map}}$ 和使用子空间重构电压得到的经验概率 $p_{\mathrm{proj}}$。令 $p_{\mathrm{fit}}$ 为给定所拟混合分布的精确事件概率，$p_{\mathrm{num}}$ 为数值反演结果。则

$$
p_{\mathrm{num}}-p_{\mathrm{AC}}
=(p_{\mathrm{num}}-p_{\mathrm{fit}})
+(p_{\mathrm{fit}}-p_{\mathrm{proj}})
+(p_{\mathrm{proj}}-p_{\mathrm{map}})
+(p_{\mathrm{map}}-p_{\mathrm{AC}}).
$$

通过改变求积阶数、反演频率上限和积分容差估计第一项，并在两节点采用圆盘条件积分核对。其余各项分别检验分布拟合、子空间重构与局部映射；采用目标电气量关联电压坐标子空间时第三项恒为零。经验概率含有限样本误差，按独立时间块报告不确定性。条件概率在分母可辨识时分别核对分子与分母，并报告分母事件的样本数。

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

### 平衡机组余量与成对检验

以 $G_{0,b}=G_{0,a}+\Delta G_0^{\mathrm{da}}+R_0$ 代入剩余出力端点，直接得到 $R_0-U_0^+=Z_0^+$，$U_0^--R_0=Z_0^-$。例如上调方向在损失阈值 $l\ge0$ 处满足

$$
\begin{aligned}
\Pr(Z_0^+>l)
&=\Pr(R_0>B_0^++l)+\Pr(G_{0,b}>\overline G_{0,b}+l)\\
&\quad-\Pr(R_0>B_0^++l,\ G_{0,b}>\overline G_{0,b}+l).
\end{aligned}
$$

下调方向将两事件改为 $R_0<B_0^--l$ 与 $G_{0,b}<\underline G_{0,b}-l$。这两式给出概率及期望缺额的共同计算方式。若首时段出力为已观测随机量，且模型仅给出 $(G_{0,a},R_0)$ 的联合分布，可用二维反演求取首时段出力区间与 $R_0$ 的联合分布，以同一区间的边缘概率归一化。对精确出力取区间收缩极限时，要求对应的条件分布连续可辨识。

若全局下端点与上端点分别为 $B_i^-,B_i^+$，可行局部解所给上下端点分别记为 $B_{i,\mathrm{loc}}^-,B_{i,\mathrm{loc}}^+$，松弛外界记为 $B_{i,\mathrm{out}}^-,B_{i,\mathrm{out}}^+$。则

$$
B_{i,\mathrm{out}}^-\le B_i^-\le B_{i,\mathrm{loc}}^-,
\qquad
B_{i,\mathrm{loc}}^+\le B_i^+\le B_{i,\mathrm{out}}^+ .
$$

同一方向用外侧阈值比较所得的筛查概率为对应全局端点筛查概率的下界，用可行局部端点比较所得的概率为上界。投影内的不可行空隙须用另行可行性计算识别。

对节点爬坡误差，令 $e_{P_i,t}=q_{P_i,t}(z)-P_{i,t}^{\mathrm{in}}$，则同一轨迹的精确误差关系为

$$
e_{ij}=-S_{\mathrm B}\big(e_{P_i,b,j}-e_{P_i,a,j}\big).
$$

两个时段的误差随符号相抵或叠加。以完整潮流电压为参照，对每个时段用 $\widehat v_{t,j}-v_{t,j}^{\mathrm{AC}}$ 核对重构坐标，并在相同轨迹上检查第二事件对应的电流、电压或平衡机组爬坡量。若仅替换节点事件，经验联合概率的绝对变化不超过节点事件判定改变的比例。改变应发生于输入爬坡量与阈值的距离不超过该轨迹绝对爬坡重建误差的样本。该关系可检查越限边界附近的误差影响。
