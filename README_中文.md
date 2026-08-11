# 论文图件计算与绘图伪代码包

版本：1.0.0（2026年8月4日）

对应论文：*Climate Outweighs Anthropogenic Impacts in Shaping Yangtze Planktonic and Benthic Biodiversity under Protection Initiative*。

本包用于公开说明论文主图和附图中能够追溯到现有分析脚本的计算与绘图流程。所有 `.pseudo.R` 和 `.pseudo.py` 文件均为**不可直接执行的伪代码**，其目的在于保留可核验的方法信息，包括数据流、统计检验、模型类型、固定调优超参数、随机种子、交叉验证、变量变换和绘图规则。

本包不包含原始站点观测数据、私人路径或Word文档处理脚本，也不应被描述为“一键复现包”。如果需要完整运行，还必须获得授权数据、最终核验的中间结果、可执行源代码以及固定版本的软件环境。

## 已包含的图件

- 主图：Fig. 1b-d、Fig. 2、Fig. 3a-c、Fig. 4、Fig. 5。
- 附图：Fig. S1、S11、S12、S13、S14、S18。

## 未包含的图件

Fig. 1a、Fig. 3d-f、Fig. 6、Figs. S2-S10、Figs. S15-S17没有可靠、可对应最终图件的科学计算或绘图源代码，因此没有根据最终图片外观反向编造伪代码。详细说明见 [`documentation/FIGURE_CODE_AUDIT.md`](documentation/FIGURE_CODE_AUDIT.md)。

## PET与模型口径

- 气候变量统一写为**潜在蒸散发（potential evapotranspiration, PET）**。
- Fig. 5沿用原分析选定的类群特异算法和固定调优超参数。
- 浮游动物SVR使用近似KernelSHAP；重新随机近似时，低重要性变量的排序可能轻微波动。最终成图顺序应以论文使用的已核验SHAP汇总表为准。
- Fig. S18使用相同的117个完整样点、相同算法、固定调优超参数，以及相同的5次重复5折交叉验证划分。
- PET正交化仅在训练折拟合，再应用到对应验证折。
- 分组置换重要性在每个验证折内对整个气候变量组或实测人为变量组联合置换30次。
- Fig. S18的95%区间是5次重复估计的描述性区间，不是总体推断性置信区间。

## 阅读顺序

1. [`documentation/FIGURE_CODE_INDEX.md`](documentation/FIGURE_CODE_INDEX.md)：图件与伪代码对应关系。
2. [`documentation/DATA_DICTIONARY.md`](documentation/DATA_DICTIONARY.md)：变量、单位和数据结构。
3. [`documentation/WORKFLOW_OVERVIEW.md`](documentation/WORKFLOW_OVERVIEW.md)：分析流程。
4. [`documentation/VALIDATION_NOTES.md`](documentation/VALIDATION_NOTES.md)：数值核验和重跑差异。
5. [`documentation/PUBLIC_RELEASE_NOTES.md`](documentation/PUBLIC_RELEASE_NOTES.md)：公开范围和限制。

本包中的伪代码与说明文档采用知识共享署名4.0国际许可协议（CC BY 4.0）。在适当署名、提供许可协议链接并说明是否作出修改的前提下，允许转载、改编和再利用。详细条款见 [`LICENSE.md`](LICENSE.md)，引用格式见 [`documentation/CITATION.md`](documentation/CITATION.md)。
