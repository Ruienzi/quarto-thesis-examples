# Quarto 学位论文写作 · 示例库

学位论文不是一个人闷头写完的文件，而是**学生、导师、AI 三方协同的产物**——学生搭结构、导师批注把关、AI 辅助生成与排错，而承载这一切的，正是这份文档本身：它是三方协同的**接口**，所有动作都留在文档里，可追溯、可复核。

本示例库演示这个「协同接口」怎么搭、怎么跑：**Quarto** 提供一源多态与语义化的技术基础，**WorkBuddy** 提供 AI 协同的技术支持。跑通下面的示例，你会看见一种新的写作方式——想弄懂它背后的方法与边界，读教材《Quarto 学位论文写作》。

教材正文里的代码是**展示型**的（用 `{{r}}` 双花括号，只高亮不执行）；本仓库把它们**组装成能跑的工程**——你不必自己改花括号、拼文件、找数据。

> **一句话用法**：从「一、你是谁、卡在哪」找到你的入口，再从 `01-hello-thesis/` 开始按顺序跑；每关都有可核对的产出。

---

## 一、你是谁、卡在哪

先按你的身份和痛点找入口，不必从第一关读起：

| 你是谁 | 你的痛点 | 怎么解 | 该跑哪个示例 | 书哪一章 |
|---|---|---|---|---|
| 文科生 | 怕装环境、怕命令行 | WorkBuddy 帮你诊断环境、解释报错；Quarto 一源出 HTML＋DOCX | `00-start/` `01-hello-thesis/` | 第 4 章 |
| 文科生 | 不会写图表代码 | WorkBuddy 帮你写/改 R 代码；改数据，图跟着变 | `03-data-charts/` | 第 6 章 |
| 理科生 | 框架散、表达弱 | WorkBuddy 帮你搭框架、润色表达；规范排版＋盲审版 | `02-thesis-skeleton/` | 第 7、8 章 |
| 两科 | 怕 AI 使用不合规 | 十字段声明＋审计留痕，导师可查 | `ai-audit-report/` | 第 2、16 章 |
| 两科 | 想让论文机器可读 | 语义埋点＋可追溯语义链 | `04-semantic-chain/` | 第 9–11 章 |

---

## 二、三方如何通过一份文档协同

每个示例都回答一个问题：**学生、导师、AI 各自在这份文档里留下了什么？**

| 示例 | 学生留下 | 导师留下 | AI 留下 | 书 |
|---|---|---|---|---|
| `01-hello-thesis/` | 第一份文档结构 | 可审的初稿 | WorkBuddy 辅助的起步 | 第 4 章 |
| `02-thesis-skeleton/` | 论文骨架 | 规范的审阅结构 | 框架建议 | 第 7、8 章 |
| `03-data-charts/` | 可复现图表 | 可复核的数据证据 | 帮你写/改 R 代码 | 第 6 章 |
| `ai-audit-report/` | 十字段声明 | **可查的 AI 使用审计** | 留痕与三态判定 | 第 2、16 章 |
| `04-semantic-chain/` | 语义埋点 | 可追溯的语义链 | 机器可读的语义层 | 第 9–11 章 |

看这张表你会发现一种新的论文形态：**导师能复核 AI 做了什么，文档能同时被人和机器读**——这是传统写作方式里没有的。

---

## 三、给导师

想知道学生用了多少 AI、用在哪儿、能否复核？看 `ai-audit-report/` 与 `04-semantic-chain/`——文档把 AI 的每一次参与都留了痕，你可以**按证据复核**，而不是凭感觉。

---

## 四、先读边界

1. **教学示例，不是学校模板。** 本仓库所有文件名、人名、学号、DOI、数据与 git 提交均为**演示占位**，不可引用、不可当作真实论文或学校指定模板提交。最终版式以你所在学校规定为准。
2. **模板另仓，本仓库不复制。** 通用 Word 参考模板、国标 CSL、自检脚本在 [`quarto-thesis-template`](https://github.com/Ruienzi/quarto-thesis-template)，本仓库只链接、不拷贝，避免版本漂移。
3. **工具帮你把过程留清楚，不替你判断。** 示例里的语义层、审计三态、检查清单都是**实施产出**，不证明论文合规、不证明方法成立、不产出任何一致性结论。
4. **三个复用示例以随书为母本。** `04-semantic-chain/` 下的 `semantic-chain-mini/`、`semantic-thesis-demo/` 与 `ai-audit-report/` 的**源码母本在教材随书 `quarto-semantics/examples/`**，本仓库只保留随版快照；如需改动请回母本，勿在本仓库内修改，避免双副本漂移。

---

## 五、示例地图（核心集与可选集）

> 目录名前的数字只是**排序锚点**，不是学习顺序；按书本章节学习，请直接查第六节「与教材章节对照」。

| 目录 | 对应章节 | 你做什么 | 通关产出 | 集合 |
|---|---|---|---|---|
| `00-start/` | 第 4 章 | 读三档路径卡，判断 A／B／C | 知道自己该装什么、跑到哪 | 核心 |
| `01-hello-thesis/` | 第 4 章 | 最小文档，一源出 HTML＋DOCX | 两个成品文件 | 核心 |
| `02-thesis-skeleton/` | 第 7、8 章 | 骨架、配置、三格式、盲审 profile | 三格式输出＋匿名版 | 核心 |
| `03-data-charts/` | 第 6 章 | 用配套数据跑第 6 章全部图表操作 | 三线表＋公式＋图，改数据图跟着变 | 核心 |
| `04-semantic-chain/` | 第 9–11、14 章 | 语义链埋点→消费→封装，比对预期输出 | `expected/graph.jsonld` 全通过 | 可选 |
| `05-proposal/` | 第 5 章 | 开题报告一源出 DOCX＋HTML | 开题报告＋技术路线图 | 可选 |
| `06-defense/` | 第 12 章 | 答辩演示（四段式 revealjs） | 可放映的幻灯片 | 可选 |
| `ai-audit-report/` | 第 2、16 章 | AI 使用留痕与报告生成 | 一份可查的审计报告 | 可选 |
| `skills/` | 第 11、15、16 章 | 教学示范技能（非正式主本） | 一条可复用的语义化指令 | 可选 |

**核心三步即可走完**——读完第 8 章的读者跑完 01–03 就够；04 与其余留给路径 B、C。

---

## 六、与教材章节对照

| 教材章节 | 对应目录 | 说明 |
|---|---|---|
| 第 4 章 环境搭建与第一个文档 | `00-start/`、`01-hello-thesis/` | 路径 A 到此不装 R |
| 第 5 章 选题·文献·开题 | `05-proposal/` | 开题报告与 Mermaid 技术路线图 |
| 第 6 章 数据与图表 | `03-data-charts/` | `survey.csv`／`survey.xlsx` 在此补齐 |
| 第 7 章 一源多态与模板 | `02-thesis-skeleton/` | `reference-doc` 指向外部模板仓 |
| 第 8 章 引文与裸 `@` | `02-thesis-skeleton/`、`scripts/` | 检查脚本来自模板仓 |
| 第 9–11 章 语义扩展链 | `04-semantic-chain/semantic-chain-mini/` | 含 Lua filter 与预期输出 |
| 第 12 章 答辩 revealjs | `06-defense/` | 四段式答辩演示 |
| 第 14 章 八步流水线 | `04-semantic-chain/semantic-thesis-demo/` | 六章教学示范论文 |
| 第 2、16 章 + 附录 D｜AI 留痕 | `ai-audit-report/` | 十字段声明与审计报告 |
| 第 11、15、16 章｜SKILL 与语义化 | `skills/semantic-annotation-demo/` | 教学示范，非正式主本 |

> **贯穿案例与三条案例线**：本库与教材共用一条贯穿主线和两条辅助线——**智慧阅读服务**（贯穿主线，第 5→6→9–11→14/16 章）、**中性通用示例**（工具教学，第 4/7/8 章）、**农机真实语料**（真实数据实测，第 14 章 14.9 节）。跑示例时不必把三者当成同一案例；跟着「智慧阅读服务」这条主线，能看全「选题—数据—语义化—成文」的完整流程。

---

## 七、怎么跑

先把仓库弄到本地（二选一）：

```bash
git clone https://github.com/Ruienzi/quarto-thesis-examples.git
cd quarto-thesis-examples
```

不用 Git 时：在 GitHub 仓库页点 **Code → Download ZIP**，解压后进入解压出的 `quarto-thesis-examples` 文件夹（路径 A 读者用这种方式即可）。

```bash
# 一键核验：关 1、2、4-mini、5（HTML）、6（需 quarto）＋关 3（另需 R）；
# 关 2 的 PDF 需 TinyTeX、关 5 的 DOCX 需 Chrome，缺失时自动 SKIP 不报 FAIL；
# 不含 semantic-thesis-demo 与 ai-audit-report（各有自己的 README）
bash scripts/verify-all.sh

# 或逐关手动跑（01、03 无 _quarto.yml，命令必须带文件名，
# 无参 quarto render 会静默无产物、不报错）
cd 01-hello-thesis && quarto render index.qmd
cd ../02-thesis-skeleton && quarto render
cd ../03-data-charts && quarto render index.qmd
```

每一关的 `README.md` 都写了「通过标准」——产物长什么样、去哪核对。前一关没过，不要进下一关。

> 在环境或代码上卡住时，不必自己死磕——把报错原文直接贴给 WorkBuddy，它会帮你诊断并给出改法。

---

## 八、依赖

| 路径 | 必装 | 可选 |
|---|---|---|
| **A**（论文主体） | Quarto ≥ 1.11（教材基线 1.11.9，本库以 1.11.10 实测）、VS Code／RStudio 的视图按钮 | TinyTeX（关 2 出 PDF）；Chrome 或 `chrome-headless-shell`（关 5 的 Mermaid 转 DOCX，见 `05-proposal/README.md`）——**不需要 R、不需要 Python** |
| **B**（可复现图表） | A＋R（教材以 4.6.1 验证；更旧版本未实测）、`tidyverse`／`knitr`／`readxl`／`flextable` | TinyTeX（出 PDF） |
| **C**（源头语义化） | B＋`matonto` 扩展（本仓 `04-semantic-chain/` 内已带；关 4 两个项目渲染本身只需 Quarto） | `matontoR` R 包（[外部仓](https://github.com/Ruienzi/matontoR)，本仓不复制；不用 R 可手工／Python 替代，见教材 13.3） |

> `matontoR` 工具包与通用模板仓均为**外链**，本仓库不含其代码。`matontoR` 安装（先装 `remotes`：`install.packages("remotes")`）：`remotes::install_github("Ruienzi/matontoR", subdir = "matontoR")`——`subdir` 不能省，R 包在仓库子目录里。`ai-audit-report/` 另需 R 包 `yaml` 与 `knitr`，见其 README。通用模板见 [quarto-thesis-template](https://github.com/Ruienzi/quarto-thesis-template)。

---

## 九、想系统掌握？读全书

每个示例只演示一种**最小用法**，让你「看见」一种新的写作方式；它为何这样设计、还有哪些方法、边界在哪里，教材《Quarto 学位论文写作》有系统讲解。

建议的路径：**跑通你关心的示例 → 对「文档作为协同接口」产生兴趣 → 读对应章节**，把「怎么做」升级为「为什么」。

---

## 十、开放性：这个库会持续生长

第一版可能**有问题、不全面、需要迭代**——这是设计内的状态，不是缺陷。

- 想看「已经做了什么、还没做什么、哪些不完整」→ [`ROADMAP.md`](ROADMAP.md)
- 想看「每次结构演进的来龙去脉」→ [`CHANGELOG.md`](CHANGELOG.md)
- 发现问题、想贡献 → 在 GitHub 提 **issue** 或 **PR**；尤其欢迎补充「一、你是谁、卡在哪」里尚未覆盖的身份与痛点场景。

---

## 十一、许可与声明

- 本仓库自建文件（路径卡、三个核心工程、数据、脚本、示范技能）：CC BY-SA 4.0。
- 复用的 `semantic-chain-mini/`／`semantic-thesis-demo/`／`ai-audit-report/` 沿用各目录内既有声明；人名、DOI、数据与提交均为演示占位。
- `matonto` 扩展与 `quarto-thesis-template` 的许可与署名，以各自仓库为准。
- 教材正文的授权另行决定，不在本仓库范围。
