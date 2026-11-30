# Quarto 学位论文写作 · 配套示例库

教材《Quarto 学位论文写作》的可运行配套资料。教材正文里的代码是**展示型**的（用 `{{r}}` 双花括号，只高亮不执行）；本仓库把它们**组装成能跑的工程**——你不必自己改花括号、拼文件、找数据。

> **一句话用法**：从 `00-start/` 判断你走哪条路径，然后从 `01-hello-thesis/` 开始按顺序跑；每关都有可核对的产出。

---

## 一、先读三条边界

1. **教学示例，不是学校模板。** 本仓库所有文件名、人名、学号、DOI、数据与 git 提交均为**演示占位**，不可引用、不可当作真实论文或学校指定模板提交。最终版式以你所在学校规定为准。
2. **模板另仓，本仓库不复制。** 通用 Word 参考模板、国标 CSL、自检脚本在 [`quarto-thesis-template`](https://github.com/Ruienzi/quarto-thesis-template)，本仓库只链接、不拷贝，避免版本漂移。
3. **工具帮你把过程留清楚，不替你判断。** 示例里的语义层、审计三态、检查清单都是**实施产出**，不证明论文合规、不证明方法成立、不产出任何一致性结论。

---

## 二、四关地图（核心集与可选集）

| 关 | 目录 | 你做什么 | 通关产出 | 集合 |
|---|---|---|---|---|
| **0** | `00-start/` | 读三档路径卡，判断 A／B／C | 知道自己该装什么、跑到哪 | 核心 |
| **1** | `01-hello-thesis/` | 最小文档，一源出 HTML＋DOCX | 两个成品文件 | 核心 |
| **2** | `02-thesis-skeleton/` | 骨架、配置、三格式、盲审 profile | 三格式输出＋匿名版 | 核心 |
| **3** | `03-data-charts/` | 用配套数据跑第 6 章全部图表操作 | 三线表＋公式＋图，改数据图跟着变 | 核心 |
| **4** | `04-semantic-chain/` | 语义链埋点→消费→封装，比对预期输出 | `expected/graph.jsonld` 全通过 | 可选 |
| **跨关** | `ai-audit/` | AI 使用留痕与报告生成 | 一份可查的审计报告 | 可选 |
| **跨关** | `skills/` | 教学示范技能（非正式主本） | 一条可复用的语义化指令 | 可选 |

**核心三关即可走完**——读完第 8 章的读者跑完关 1–3 就够；关 4 与跨关留给路径 B、C。

---

## 三、与教材章节对照

| 教材章节 | 对应目录 | 说明 |
|---|---|---|
| 第 4 章 环境搭建与第一个文档 | `00-start/`、`01-hello-thesis/` | 路径 A 到此不装 R |
| 第 7 章 一源多态与模板 | `02-thesis-skeleton/` | `reference-doc` 指向外部模板仓 |
| 第 6 章 数据与图表 | `03-data-charts/` | `survey.csv`／`survey.xlsx` 在此补齐 |
| 第 8 章 引文与裸 `@` | `02-thesis-skeleton/`、`scripts/` | 检查脚本来自模板仓 |
| 第 9–11 章 语义扩展链 | `04-semantic-chain/semantic-chain-mini/` | 含 Lua filter 与预期输出 |
| 第 12、14 章 答辩与八步流水线 | `04-semantic-chain/semantic-thesis-demo/` | 六章教学示范论文 |
| 第 2、16 章 + 附录 D｜AI 留痕 | `ai-audit/` | 十字段声明与审计报告 |
| 第 11、15、16 章｜SKILL 与语义化 | `skills/semantic-annotation-demo/` | 教学示范，非正式主本 |

---

## 四、怎么跑

```bash
# 一键跑四关（需 quarto；关 3、4 另需 R／filter）
bash scripts/verify-all.sh

# 或逐关手动跑
cd 01-hello-thesis && quarto render
cd ../02-thesis-skeleton && quarto render
cd ../03-data-charts && quarto render
```

每一关的 `README.md` 都写了「通过标准」——产物长什么样、去哪核对。前一关没过，不要进下一关。

---

## 五、依赖

| 路径 | 必装 | 可选 |
|---|---|---|
| **A**（论文主体） | Quarto、VS Code／RStudio 的视图按钮 | 无——**不需要 R、不需要 Python** |
| **B**（可复现图表） | A＋R 4.6.x、`tidyverse`／`knitr`／`readxl`／`flextable` | TinyTeX（出 PDF） |
| **C**（源头语义化） | B＋`matonto` 扩展（本仓 `04-semantic-chain/` 内已带） | `matontoR` R 包（[外部仓](https://github.com/Ruienzi/matontoR)，本仓不复制） |

> `matontoR` 工具包与通用模板仓均为**外链**，本仓库不含其代码。

---

## 六、许可与声明

- 本仓库自建文件（路径卡、三个核心工程、数据、脚本、示范技能）：CC BY-SA 4.0。
- 复用的 `semantic-chain-mini/`／`semantic-thesis-demo/`／`ai-audit-report/` 沿用各目录内既有声明；人名、DOI、数据与提交均为演示占位。
- `matonto` 扩展与 `quarto-thesis-template` 的许可与署名，以各自仓库为准。
- 教材正文的授权另行决定，不在本仓库范围。
