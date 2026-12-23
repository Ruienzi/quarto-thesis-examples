# 更新日志 Changelog

记录示例库的结构演进，不只记「改了什么」，也记「为什么」——后者决定读者能否理解这一关为何存在、为何这样改。

格式参考 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.0.0/)，版本遵循语义化（本库第一版从 0.x 起）。

## [0.6.1] - 2026-12-23 —— 关 2 PDF 中文缺字与关 3 locale 修复

### 修复
- 关 2 骨架 `_quarto.yml` 的 pdf 格式补 `documentclass: ctexbook`＋`pdf-engine: xelatex`（教材 7.6 口径）：此前缺省 lualatex 无中文字体，PDF 能生成但中文全部缺字，读者照跑得到中文不可读的 PDF。
- `verify-all.sh` 关 2 新增 PDF 中文抽检（pdftotext 抽文本核标题），只查产物存在查不出缺字；无 pdftotext 时 SKIP 不误报。
- 关 3 补 Linux/macOS UTF-8 locale 说明：README 注明渲染前设 `LANG=C.UTF-8`，`index.qmd` setup 块在 Windows `"Chinese"` 之外依次回退 `C.UTF-8`／`zh_CN.UTF-8`／`en_US.UTF-8`。

## [0.6.0] - 2026-12-22 —— 读者验证后说明书修复

### 变更
- CiTO 谓词同步教材第 10 章：两语义包 `ontology.lua` 与全部 `expected/*.jsonld` 的 `hasCitationType` 改为 `hasCitationCharacterization`。
- 无参 `quarto render` 静默无产物处（00-start 路径 B、03 关、顶层 README）命令改带文件名；04 关「需 R 与 matontoR／三格式／逐字对照」三处口径改正（渲染只需 Quarto、示范只出 HTML、JSON-LD 比内容不比格式）。
- 依赖声明补齐：关 5 Mermaid 转 DOCX 需 Chrome（`quarto install chrome-headless-shell`，format 改 html 在前）；ai-audit 补 `yaml`／`knitr` 依赖与 demo 试跑命令；matontoR 安装前注先装 `remotes`；Quarto 版本下限与 R 验证版本口径写入依赖表。
- `verify-all.sh`：无 TinyTeX 时 PDF 项 SKIP 不报 FAIL、html/docx 分开验、`python3`／`python` 自动探测，并纳入关 5（HTML 必验、DOCX 无 Chrome 时 SKIP）与关 6。
- 顶层 README 补 clone／ZIP 获取步骤；03 关列名描述与数据对齐；02 关注明自建 `templates/` 与匿名渲染后恢复普通版；新增 `scripts/README.md`、`skills/README.md`。

## [0.5.0] - 2026-12-10 —— 统一编号命名（阶段四）

### 变更
- 目录 `ai-audit/` → `ai-audit-report/`，与随书母本 `examples/ai-audit-report/` 同名（消除命名漂移），全库引用同步。
- 示例地图改「按章节标注」：去掉「关」编号列，改「目录 + 对应章节」两列，并加引导语「目录数字是排序锚点、不是学习顺序」；各关 `README.md` 标题补「（第 N 章）」。
- 章节对照表按章节号理顺（第 6 章、第 7 章对调）。

## [0.4.0] - 2026-12-10 —— 打通连贯性（智慧阅读服务四构念）

### 变更
- `scripts/make-survey.py` 从「双构念 7 列简化版」升级为「智慧阅读服务四构念版」：生成 `survey.csv`（25 列、200 行）＋ `survey-raw.csv`（22 列、212 行，含 duration 与三类刻意缺失）＋ `survey.xlsx`（中文列名），内置清洗三步（删时长过短 → 删满意度缺失过半 → 均值填补）。
- `03-data-charts/index.qmd` 列名衔接：`age_group` → `年龄段`、read_excel「满意度」→「用户满意度」并补「服务体验／信息质量」两构念。
- 顶层 `README.md` 章节对照后补「贯穿案例与三条案例线」说明。

## [0.3.0] - 2026-12-10 —— 补覆盖缺口

### 新增
- `05-proposal/`：第 5 章开题报告工程（一份源出 DOCX＋HTML，内嵌 Mermaid 技术路线图）。
- `06-defense/`：第 12 章答辩演示（四段式 revealjs ＋ 演讲者备注 ＋ 逐条显示）。
- `03-data-charts/` 补 6.3 公式与 6.8 cache/freeze 两个实操点。

### 变更
- 顶层 `README.md`「四关地图」更名「示例地图」，纳入 05、06 两关；章节对照表补第 5、12 章。

## [0.2.0] - 2026-12-09 —— 反向导流与开放性

### 新增
- 顶层 `README.md` 立意段：文档 = 学生／导师／AI 三方协同接口，Quarto = 技术基础、WorkBuddy = AI 支持。
- 顶层 `README.md`「你是谁、卡在哪」痛点导航（文科生／理科生 × 五类痛点）。
- 顶层 `README.md`「三方如何通过一份文档协同」表、「给导师」入口、「想系统掌握？读全书」反向导流、「开放性」声明。
- `ROADMAP.md` 与 `CHANGELOG.md`。
- 各关 `README.md`「下一步」补「想深入 → 书第 N 章」反向钩子。

### 变更
- 命名统一：顶层标题「配套示例库」→「示例库」；散落专名「配套仓／配套仓库／配套示例库」→「示例库」。

## [0.1.0] - 2026-12-09 —— 单一事实源

### 变更
- 顶层 `README.md` 边界补第 4 条「快照声明」：`semantic-chain-mini/`、`semantic-thesis-demo/`、`ai-audit-report/` 源码母本在随书 `quarto-semantics/examples/`，本库只留随版快照，改动须回母本。
- 同步 `semantic-thesis-demo` 快照 6 处旧术语 `usesMethodFrom` → `usesMethodIn`。

## [0.0.x] - 更早

- 四关地图（00→04）＋ `ai-audit-report/`、`skills/` 跨关示例成形（本日志开始前的既有基础）。
