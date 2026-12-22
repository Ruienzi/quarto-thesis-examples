# 一键导出《AI 辅助写作履历与合规审计报告》

> 把散落在 `git` 命令行里的过程证据，编译成一份导师与评审「能读、能打印、能放进答辩附录」的成品报告。
> 这是教材《Quarto 学位论文写作》第 2 章 2.5 节「源头留痕，胜过事后检测」的实操落地。

## 三件套

| 文件 | 作用 |
|---|---|
| `ai-audit-rules.yaml` | 白盒规则表（三态判定的依据，对照《指南》第 5/6 条） |
| `ai-audit-functions.R` | R 函数库（读 frontmatter / git log / git diff / 规则判定） |
| `ai-audit-report.qmd` | 报告模板（Quarto 文档，内嵌 R 代码块，渲染即得报告） |

## 契约一：`ai-usage` 元数据 schema

在学位论文主文件（如 `index.qmd`）的 YAML frontmatter 里，用 `ai-usage` 列表声明每一次 AI 使用。字段 = 七要素 + 三个扩展字段：

| 字段 | 必填 | 含义 |
|---|---|---|
| `tool` | ✓ | 工具名称（如 ChatGPT） |
| `version` | ✓ | 版本号（如 4o） |
| `url` | ✓ | 官方网址 |
| `purpose` | ✓ | 具体用途（判定用，见契约三） |
| `stage` | ✓ | 使用环节（判定用，见契约三） |
| `params` | | 参数设置（如 temperature=0.7） |
| `verified` | ✓ | 验证过程（如「人工核对 35 条文献出处」） |
| `mode` | ✓ | 协作模式：资料型 / 启发型 / 表达型 |
| `commit` | | 关联的 git 提交 hash（锚点回链） |
| `scope` | | 覆盖范围（哪一章/哪一节） |

完整示例：

```yaml
---
title: "基于关联数据的农业机械知识资源组织研究"
ai-usage:
  - tool: "ChatGPT"
    version: "4o"
    url: "https://chat.openai.com"
    purpose: "梳理 35 篇文献脉络"
    stage: "文献综述"
    params: "temperature=0.7"
    verified: "人工逐条核对 35 条文献出处"
    mode: "资料型"
    commit: "a1b2c3d"
    scope: "第 2 章 文献综述"
  - tool: "DeepSeek"
    version: "V3"
    url: "https://chat.deepseek.com"
    purpose: "润色 3.2 节表述"
    stage: "论文撰写"
    verified: "人工复核未改动观点"
    mode: "表达型"
    commit: "e4f5g6h"
    scope: "3.2 节"
---
```

## 契约二：git 提交约定

每次让 AI 辅助修改后，**单独提交一次**，提交信息用 `[AI:模式]` 前缀：

```bash
git add chapters/chapter03.qmd
git commit -m "[AI:表达型] 润色 3.2 节表述"
git commit -m "[AI:资料型] 梳理文献综述脉络"
```

脚本据此筛出「AI 提交」，与普通人工提交区分开。**这个「单独提交 + 打前缀」的动作，就是「留痕」本身**——`git log` 即 AI 参与时间线，`git diff` 即人机修改边界。

## 契约三：三态规则表（白盒判定）

脚本把每个声明项的 `stage` + `purpose` 对照 `ai-audit-rules.yaml`，按优先级做三态判定：

| 判定 | 颜色 | 判定条件（按优先级） |
|---|---|---|
| 待确认 | 🟡 | ① `purpose` 命中横切模糊关键词（润色/翻译/改写/降重，各校口径不一） |
| 禁止 | 🔴 | ② `purpose` 命中该环节的「禁止」清单（《指南》第 6 条） |
| 辅助 | 🟢 | ③ `purpose` 命中该环节的「可用」清单（《指南》第 5 条） |
| 待确认 | 🟡 | ④ 规则表未覆盖 |

## 依赖

- Quarto ≥ 1.11、R（教材以 4.6.1 验证）、`git`（读提交历史）；
- R 包两个：`yaml`（读 frontmatter 与规则表）、`knitr`（报告表格）。先在 R 里装：`install.packages(c("yaml", "knitr"))`。缺 `yaml` 时渲染会直接报缺包。

## 用法

先用自带样例试跑（在本目录执行，样例论文在 `demo/thesis.qmd`）：

```bash
quarto render ai-audit-report.qmd -P repo_path:. -P thesis_qmd:demo/thesis.qmd
```

`repo_path:.` 指向本目录所在的 git 仓库（clone 下来的示例库即可；用 ZIP 解压、没有 `.git` 时提交时间线为空，声明表与三态判定仍可看）。试跑通了，再换成你自己的论文仓库：

```bash
quarto render ai-audit-report.qmd -P repo_path:/path/to/thesis -P thesis_qmd:index.qmd
```

> 注意：模板默认参数 `thesis_qmd: index.qmd` 在本目录并不存在，直接无参 `quarto render ai-audit-report.qmd` 会失败——必须按上面带参数跑。

- `repo_path`：学位论文仓库路径（含 `.git`）；
- `thesis_qmd`：论文主文件（相对 `repo_path`，用于读 frontmatter 的 `ai-usage`）。

渲染产出 `ai-audit-report.html`（或 `--to pdf` 出 PDF），即可打印作答辩附录。

## ⚠️ 一个诚实的边界

**本报告是「留痕的整理」，不是「检测的替代」。**

`git log` 只能证明「提交了」，不能证明「这次提交真是 AI 生成的」——提交信息是作者自己写的。本报告做的是：把你**声称的过程**编译成可读、可打印、可审计的成品，但过程本身是否真实，仍依赖作者的诚信声明。

它和「检测」的根本区别：**检测在事后猜真假（且标准不一），本报告在源头做留痕（且规则白盒）**。脚本不猜作者真假，只把「作者自己声明的用途」对照规则表显式标色——作者诚实声明「我用 AI 生成了综述正文」，脚本就会红灯标出「落在禁止区」。

## Windows 编码注意事项

报告在 **UTF-8 locale 环境**（macOS / Linux / 已开启 UTF-8 的 Windows）下渲染，中文完全正常。若在 Windows 且未开启 UTF-8，R 代码块输出的中文会显示为 `<U+XXXX>` 转义——这是 R 在非 UTF-8 locale 下的固有局限，**不影响脚本逻辑与判定结果**，仅影响中文显示。

**根治方法**（二选一）：

1. 开启 Windows 的「Beta 版：使用 Unicode UTF-8 提供全球语言支持」（控制面板 → 区域 → 管理 → 更改系统区域设置 → 勾选后重启）；
2. 改用 macOS / Linux 渲染。

> 说明：本脚本的 R 代码保持纯 ASCII，中文一律从 `ai-audit-rules.yaml` 与论文 frontmatter 读入，正是为了在 UTF-8 环境下可移植、可复现。判定结果（`assist` / `forbid` / `ambiguous` 状态码）不受编码影响。

---

## 入仓边界（示例库补充说明）

- **三态只判落区、不判真假**：`assist`／`forbid`／`ambiguous` 是过程留痕，不构成合规裁决，判定权在校方与答辩委员会。
- **占位化**：报告里的 commit 与 URL 均为虚构占位，不指向真实提交或私有仓库地址（平台 9# 裁定口径）。原目录 `demo/.git` 含真实提交历史，**示例库未复制**。
- **同源自检不作外部效用判定**：正式一致性结论须两名真人独立双标；本示例只演示流程。
- **完整 R 包外链**：见公开仓 [`aiAuditR`](https://github.com/Ruienzi/aiAuditR)，本目录只放教学示例，不复制包体。

---

## 下一步

- 想深入：AI 留痕为何这样设计、合规边界与方法，见教材第 2、16 章与附录 D。
