# 基于时序交流概率潮流的输电网连续越限与节点爬坡风险评估

`TMMTimeseries` 是基于 [project-template-lite](https://github.com/wuhanichina/project-template-lite) 组织的 MATLAB 科研论文项目。当前同步到的上游模板版本为 **2026.11.29**，上游提交哈希为 `64f499b69fe3244381fda5aa12ee6c7007e7fa16`。

## 研究目的与论文组织

本项目面向含单一平衡母线、PV 发电机母线与 PQ 源荷母线的环网输电系统，在给定日前计划基准与单平衡稳态交流潮流规则下，由保留跨时段统计依赖的风电、光伏与负荷配对轨迹构建覆盖完整天气过程的节点电压子空间多元 Student-t 混合模型，无抽样解析计算相邻时段同向连续越限概率、评估窗口累计越限时长以及输电断面爬坡越限与节点爬坡不足及同期越限风险。

当前项目登记的论文目录为 `01_consecutive_violation_ramping`，稿件材料位于 `02_PAPER/01_consecutive_violation_ramping/`，正式结果位于 `result/01_consecutive_violation_ramping/`，写作语料位于 `03_REFERENCE/corpus/01_consecutive_violation_ramping/写作语料.md`。

- 研究目的与路线说明见 [story.md](01_IDEA/story.md) 与 [TMMTimeseries_note.md](TMMTimeseries_note.md)。
- 待验证结论与证据索引见 [claims.md](01_IDEA/claims.md) 与 [evidence_map.md](01_IDEA/evidence_map.md)。
- 四节数学推导与符号定义见 [derivation.md](01_IDEA/derivation.md) 与 [symbols.md](01_IDEA/symbols.md)。
- 中文草稿见 [paper_CN_draft.md](02_PAPER/01_consecutive_violation_ramping/manuscript/paper_CN_draft.md)，文献目录与术语表见 [03_REFERENCE/](03_REFERENCE/README.md)。

## 运行入口

在 MATLAB R2025a 或更新版本中打开项目根目录后，可按论文目录名运行已登记算例。

```matlab
TMMTimeseries("01_consecutive_violation_ramping")
TMMTimeseries_case2bus(pwd, "01_consecutive_violation_ramping")
```

不传参数调用 `TMMTimeseries` 默认运行 `01_consecutive_violation_ramping` 的算例清单 `02_PAPER/01_consecutive_violation_ramping/config/case_list.json`，并将汇总写入 `result/01_consecutive_violation_ramping/project_summary.txt`。求积基准与两节点全过程验证脚本保存在 `tests/`。
