# 符号及单位

潮流方程中的电压、电流、有功、无功和阻抗采用统一基准下的标幺值。实际有功和无功分别按基准容量换算为 MW 和 MVAr。爬坡量与期望灵活性缺额统一用 MW 表示，爬坡速率用 MW/h 表示。符号按推导的四节排列。

## 交流潮流与局部映射

| 符号 | 定义 | 单位或维数 |
| --- | --- | --- |
| $\mathcal B,n,i,j,0$ | 母线集合、母线数、一般母线编号及唯一平衡母线编号。$j$ 也用于方程或样本编号。 | 无量纲。 |
| $\ell,m,i(\ell,m),\mathcal I,m_\ell,\eta_\ell$ | 支路编号、支路计量端、该端母线、输电断面支路集合、断面所选计量端及方向符号。 | 编号或集合，$\eta_\ell\in\{-1,1\}$。 |
| $t,a,b,h$ | 调度时段、时段对的首末时段和滞后时段数。局部映射中的 $h$ 另指一阶电压增量。 | 时段编号或时段数。一阶电压增量为 p.u.。 |
| $\mathrm{da},\mathrm{set},\mathrm{oth},G,\mathrm{AC},\mathrm{in}$ | 日前计划基准、设定值、已知的其余源荷分量、发电机出力、完整交流潮流及输入轨迹的标记。 | 下标或上标。 |
| $S_{\mathrm B}$ | 统一基准容量。 | MVA。 |
| $P_i,Q_i,N_i$ | 节点净有功注入、净无功注入及净负荷。$N_i=-P_i$。 | p.u.。 |
| $P_{\ell m},Q_{\ell m},P_{\mathcal I},P_{\mathrm{loss}}$ | 支路指定端有功与无功、输电断面指定端有功和全网交流有功损耗。 | p.u.。 |
| $V_i,V_{i,t}^{\mathrm{set}},I_{\ell m}$ | 节点电压相量、设定电压幅值及支路端电流相量。 | p.u.。 |
| $U_i,J_{\ell m}$ | 节点电压幅值平方与支路端电流幅值平方。 | $\mathrm{p.u.}^2$。 |
| $\underline V_i,\overline V_i,\overline I_{\ell m},\overline S_{\ell m}$ | 母线电压幅值上下限、支路端电流幅值上限及视在功率上限。 | p.u.。 |
| $Q_i^{\mathrm{oth}},Q_i^G,\underline Q_i^G,\overline Q_i^G$ | 除受控机组外的净无功注入、受控机组无功出力及其上下限。单节点筛查中以 $g$ 标识机组。 | p.u.。 |
| $\boldsymbol V_t,\boldsymbol e_t,\boldsymbol f_t,v_t$ | 完整节点相量向量、实部向量、虚部向量及按实部在前的完整直角坐标。 | 电压为 p.u.。前三个向量各 $n$ 维，$v_t$ 为 $2n$ 维。 |
| $v_t^0,E,d,x_t$ | 写入固定平衡相量的完整向量、其余坐标的嵌入矩阵、非平衡坐标数及非平衡母线电压向量。 | $v_t^0$ 为 $2n$ 维，$E\in\mathbb R^{2n\times d}$，$d=2(n-1)$，$x_t$ 为 $d$ 维。电压量为 p.u.。 |
| $Y,G,B,y_{\ell m},g_{\ell m},b_{\ell m}$ | 节点导纳矩阵及其实部和虚部，支路端电流导纳行及其实部和虚部。 | p.u.。前三个为 $n\times n$，后三个为 $1\times n$。 |
| $h_i,a_i,b_i$ | 节点索引的单位向量、电压实部及虚部选取向量。 | 分别为 $n$、$2n$、$2n$ 维。 |
| $c_i,d_i,c_{\ell m},d_{\ell m}$ | 从完整电压中求取节点及支路端电流实部和虚部的系数向量。 | $2n$ 维，系数由标幺导纳构成。 |
| $M,M_{P_i},M_{Q_i},M_{U_i},M_{P_{\ell m}},M_{Q_{\ell m}},M_{J_{\ell m}},M_{\mathcal I},M_{\mathrm{loss}}$ | 完整电压坐标中的实对称二次型矩阵，依次对应通用输出、节点有功、节点无功、电压幅值平方、支路端有功、支路端无功、支路端电流幅值平方、断面有功及全网损耗。 | $2n\times2n$。系数单位由对应输出单位除以电压坐标单位的平方得到。 |
| $\operatorname{sym}(M),g,T,z$ | 矩阵对称化、完整电压的固定部分、从所用坐标到完整电压的矩阵及所用坐标向量。 | $g$ 为 $2n$ 维，$T$ 为 $2n\times d$ 或 $2n\times r$，$z$ 为 $d$ 或 $r$ 维。电压及得分为 p.u.。 |
| $q,A,b,c$ | 查询的实二次仿射函数、二次矩阵、一次项向量和常数。一次项写作 $2b^{\mathsf T}z$。 | $A$ 随坐标维数为方阵，$b$ 与 $z$ 同维。系数单位分别为输出单位除以电压平方、除以电压及输出单位。 |
| $\varrho,\mathcal V_\varrho,\mathcal L_\varrho^\pm,\mathcal Q$ | 稳压与无功限幅方程组合、稳压母线集、无功限幅母线集及原有 PQ 母线集。 | 状态标记或集合。 |
| $F_{\varrho,t},u_{\varrho,t},\bar x,\bar u,\widetilde x_t$ | 节点潮流方程左侧、方程右侧、代表运行点电压与设定量及局部映射电压。 | 各为 $d$ 维。方程行分别采用有功、无功或电压幅值平方单位。 |
| $K_\varrho,H_{\varrho,j},\mathcal H_\varrho,\chi$ | 局部映射的雅可比矩阵、各方程的 Hessian 矩阵、按行构成的二阶双线性项及二阶电压增量。 | $K_\varrho,H_{\varrho,j}$ 为 $d\times d$，$\mathcal H_\varrho,\chi$ 为 $d$ 维。导数单位由方程行与电压单位确定。 |
| $\varepsilon_P,\varepsilon_Q,\varepsilon_U,\varepsilon_{\mathrm{sw}}$ | 有功、无功、电压幅值平方残差容差及稳压状态的无功限值余量容差。 | $\varepsilon_P,\varepsilon_Q,\varepsilon_{\mathrm{sw}}$ 为相应 p.u.，$\varepsilon_U$ 为 $\mathrm{p.u.}^2$。 |
| $n_{\mathrm{all}},n_{\mathrm{fail}},n_{\mathrm{event}}$ | 全部尝试轨迹数、事件结果未知的轨迹数及已观察到事件的轨迹数。 | 条或次。 |

## 多时段子空间与混合分布

| 符号 | 定义 | 单位或维数 |
| --- | --- | --- |
| $\Delta t,W,D_W,r,\mathcal W$ | 调度时间步长、完整天气过程包含的时段数、全过程电压向量维数、子空间维数及累计越限评估窗口时段集。 | $\Delta t$ 为 h，$\mathcal W\subseteq\{1,\ldots,W\}$，其余为整数。$D_W=Wd$。 |
| $X,\bar X,\widehat X$ | 全过程非平衡电压向量、训练轨迹均值及子空间重构向量。 | $D_W$ 维，p.u.。 |
| $U_r,B_t,g_t,T_t,z$ | 列正交子空间基底矩阵、时段选择矩阵、完整电压固定部分、时段重构矩阵及全过程子空间坐标向量。 | 分别为 $D_W\times r$、$d\times D_W$、$2n$ 维、$2n\times r$、$r$ 维。$g_t,z$ 为 p.u.。 |
| $\kappa,k,\pi_k,\mu_k,\Sigma_k,\nu_k$ | 混合分量随机编号、分量索引、权重、位置、散布和分量独立自由度。 | $\mu_k$ 为 $r$ 维，p.u. 量纲。$\Sigma_k$ 为 $r\times r$，$\mathrm{p.u.}^2$ 量纲。其余无量纲。 |
| $\pi_k^{\mathrm G},\mu_k^{\mathrm G},\Sigma_k^{\mathrm G}$ | 同样本高斯混合模型的权重、位置和协方差矩阵。 | 与对应 Student-t 参数的维数及单位相同。 |
| $s,\alpha_k,m_{1,k},m_{2,k},\omega$ | 全过程共享逆伽马随机尺度、形状及指数分子参数、尺度一阶矩、尺度二阶矩及求积变换 $\omega=\alpha_k/s$。 | 无量纲。 |
| $\Gamma,\psi,\mathcal N_r,t_r,\operatorname{InvGamma},\operatorname{Gamma}$ | 伽马函数、对数伽马函数导数、$r$ 维正态和 Student-t 分布、逆伽马分布与伽马分布。 | 分布参数遵循文中约定。 |
| $m_{X,k},m_X$ | 第 $k$ 个分量及整个混合模型的全过程电压均值。 | $D_W$ 维，p.u.。 |
| $n_{\mathrm{tr}},z_j,t_k(z_j),d_{jk},\gamma_{jk},n_k$ | 训练轨迹数、样本子空间坐标、分量密度、样本平方马氏距离、分量后验权重及后验权重和。 | 子空间坐标为 $r$ 维 p.u.，密度按子空间坐标计量，其他无量纲。 |
| $w_{jk}^{(s)},\ell_{jk}^{(s)}$ | 样本逆尺度及其对数的条件期望。 | 无量纲。 |
| $S_k,O_k,\lambda_{kj},\lambda_{\min},\Theta_k,\widetilde\Theta_k$ | 未施加下界的散布更新、其正交特征向量矩阵、对应特征值、特征值下界、逆散布及其特征坐标矩阵。 | $S_k,O_k,\Theta_k,\widetilde\Theta_k$ 为 $r\times r$。特征值和 $S_k$ 为 $\mathrm{p.u.}^2$，$\Theta_k,\widetilde\Theta_k$ 为 $\mathrm{p.u.}^{-2}$。 |
| $\nu_{\mathrm{lo}},\nu_{\mathrm{hi}},\mathrm{new}$ | 自由度搜索区间下上界及参数更新标记。 | 无量纲。 |

## 电气量矩、越限概率与累计时长

| 符号 | 定义 | 单位或维数 |
| --- | --- | --- |
| $Y_t,y_\star,\sigma,H_t,I_t$ | 时段电气量、统一运行限值、方向符号、带符号超限量与越限指示变量。 | $Y_t,y_\star,H_t$ 采用输出单位，$\sigma\in\{-1,1\}$，$I_t\in\{0,1\}$。 |
| $\Sigma_{ab,k},\bar v_{t,k},w_t$ | 跨时段完整电压散布块、分量位置及条件中心电压扰动。 | 散布块为 $2n\times2n$，$\mathrm{p.u.}^2$。后两者为 $2n$ 维 p.u.。 |
| $q_{t,k},\tau_{t,k},d_{t,k},m_{t,k},m_t,C_{ab,k}$ | 分量位置处的潮流输出、散布迹项、位置与二次矩阵的乘积、分量潮流均值、混合潮流均值及分量滞后协方差。 | $q_{t,k},\tau_{t,k},m_{t,k},m_t$ 采用输出单位。$d_{t,k}$ 为 $2n$ 维，单位为输出单位除以 p.u.。协方差单位为两输出单位之积。 |
| $L_k,\xi,\tilde\xi,I_r,D_k,Q_k,\Lambda_k,\vartheta_{km},\tilde f_k,q_{0,k}$ | 分量正定散布因子、标准正态向量及其正交旋转向量、$r$ 维单位矩阵、与尺度无关的对称二次矩阵及其正交特征向量矩阵、特征值对角阵与特征值、特征方向一次项向量及分量位置处常数。 | $L_k,I_r,D_k,Q_k,\Lambda_k$ 为 $r\times r$，$\xi,\tilde\xi,\tilde f_k$ 为 $r$ 维。$L_k$ 为 p.u.，$D_k,\vartheta_{km},\tilde f_k,q_{0,k}$ 采用输出单位。 |
| $u,v,\rho,\theta,\phi_{q\mid k,s},\Phi_{k,s},q_1,q_2$ | 一维及二维特征函数的直角与极坐标频率参数，两种条件特征函数与联合反演的两个实二次仿射量。 | 频率为对应输出单位的倒数，角度与特征函数无量纲。 |
| $f_{s\mid k},f_k,\omega_{kj},w_{kj},J_{\mathrm{GL}}$ | 条件尺度密度、待求积的条件概率、广义 Gauss-Laguerre 节点、权重及求积阶数。 | 节点与权重按无量纲尺度定义，阶数为整数。 |
| $\epsilon,\boldsymbol\epsilon,J_{\boldsymbol\epsilon},F_q,F_q(y^-)$ | 单频率及双频率阻尼参数、指数阻尼因子、累积分布函数与其左极限。 | 各阻尼参数与对应输出同单位，指数及分布函数无量纲。 |
| $L,l,\eta,\beta,[\,\cdot\,]_+,\overline F_L$ | 非负损失、损失阈值、变分阈值、置信水平、正部函数及损失尾概率。 | $L,l,\eta$ 采用损失单位，其余无量纲。 |
| $\mathbb E L,\operatorname{CVaR}_\beta(L)$ | 期望越限量与置信水平 $\beta$ 下的条件风险价值。 | 与损失相同。 |
| $V_\star,L_{\mathrm{sq}},L_{\mathrm{mag}}$ | 电压幅值限值、幅值平方越限损失及幅值越限损失。 | 依次为 p.u.、$\mathrm{p.u.}^2$、p.u.。 |
| $p_a,p_{ab},p_{++\mid k,s},T_{\mathrm v}$ | 单时段越限概率、时段对联合越限概率、条件双正事件概率及窗口累计越限时长。 | 概率无量纲，$T_{\mathrm v}$ 为 h，方差为 $\mathrm{h}^2$。 |
| $p_{\mathrm{AC}},p_{\mathrm{map}},p_{\mathrm{proj}},p_{\mathrm{fit}},p_{\mathrm{num}}$ | 完整潮流、局部映射与重算、子空间重构样本的经验概率，以及给定拟合模型的精确概率和数值反演概率。 | 无量纲。 |
| $P_{\mathrm{wind},t},P_{\mathrm{PV},t},P_{\mathrm{load},t}$ 及对应 $Q$ | 两节点算例中的风电、光伏和负荷有功及无功。此处 $\mathrm{PV}$ 标记光伏出力。 | 源荷表为 MW、MVAr，潮流方程为 p.u.。 |
| $z,r,x,S_t,e_t,f_t$ | 两节点既有推导中的线路串联阻抗、电阻、电抗、复功率注入和 PQ 节点电压的实部与虚部。 | p.u.。此处 $z,r,x$ 属于线路模型。 |
| $x_t,X,I_2,V_{\min},D,D_{\min},p_{12}$ | 两节点条件积分中的逐时电压对、四维配对电压、二维单位矩阵、电压幅值下限、圆盘及两时段低电压概率。圆盘符号 $D$ 与 $D_{\min}$ 在该推导中同义。 | $x_t$ 二维，$X$ 四维，电压为 p.u.，概率无量纲。 |
| $f_{1,k},\mu_1,\mu_2,\Sigma_{11},\Sigma_{12},\Sigma_{21},\Sigma_{22}$ | 两节点首时段的分量边缘密度及四维分量位置和散布的两个时段分块。 | 位置二维，散布块为 $2\times2$。密度按二维电压坐标计量。 |
| $\delta,\mu_{2\mid1},\Sigma_{2\mid1}$ | 两节点首时段平方马氏距离、第二时段条件位置与条件基准散布。 | $\delta$ 无量纲，位置为 p.u.，散布为 $\mathrm{p.u.}^2$。 |

## 爬坡与联合事件检验

| 符号 | 定义 | 单位或维数 |
| --- | --- | --- |
| $\Delta,\tau,\mathcal G,g$ | 相邻时段差分、预先指定的受检时段、约束涉及的机组集合及机组编号。 | $\Delta Y=Y_b-Y_a$ 与 $Y$ 同单位，其余为索引或集合。 |
| $R_{\mathcal I},R_{\mathcal I}^\pm,R_0,R_i,\widehat R_i,R_i^{\mathrm{in}}$ | 断面实际爬坡与允许爬坡量、平衡母线未计划爬坡、节点未计划净负荷爬坡及其电压重构值和输入计算值。 | MW。 |
| $G_{g,t},\underline G_{g,t},\overline G_{g,t},d_{g,t},\rho_g^\pm$ | 机组有功出力、实际出力上下限、相对日前计划的出力偏离及上下调爬坡速率限值。 | 出力与偏离为 MW，速率限值为 MW/h。 |
| $B_0^\pm,U_0^\pm,Z_0^\pm$ | 扣除计划后的平衡机组速率端点、计及实际首时段出力的剩余区间端点及各向超限量。缺额为 $[Z_0^\pm]_+$。 | MW。 |
| $\delta_t,\mathcal F_i,B_i^\pm,B_{i,\mathrm{loc}}^\pm,B_{i,\mathrm{out}}^\pm,b_i^\pm$ | 两时段单节点净负荷增量、交流约束可行集、投影的全局端点、可行局部端点、松弛外界及联合事件采用的节点阈值。 | 有功增量和端点为 MW。 |
| $E_i,E_q,E_{ij}^{\mathrm{in}},E_{qj}^{\mathrm{AC}},p_i,p_i^{\mathrm{ref}},p_i^{\mathrm{num}},p_{i,q},p_{i,q}^{\mathrm{ref}},p_{i,q}^{\mathrm{num}}$ | 节点爬坡事件、配对越限事件、两事件在参照轨迹上的指示对象、节点事件概率与联合事件概率，以及各自的配对参照和数值反演值。 | 概率无量纲。 |
| $n_{\mathrm{ev}},\widehat v_{t,j},v_{t,j}^{\mathrm{AC}},e_{ij},e_{P_i,t,j},e_{i,q}^p,e_{i,q}^{\mathrm{cond}}$ | 有效检验轨迹数、重构多时段电压、完整交流潮流电压、节点爬坡重构误差、节点净有功注入误差、联合概率误差及条件概率误差。 | 轨迹数为条，电压及注入误差按相应 p.u.，爬坡误差为 MW，概率误差无量纲。 |
| $\mathrm{RMSE}_{v_t},\mathrm{RMSE}_{R_i}$ | 完整电压重构与节点未计划爬坡重构的均方根误差。 | 分别为 p.u. 和 MW。 |
