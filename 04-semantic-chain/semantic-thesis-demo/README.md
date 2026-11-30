# semantic-thesis-demo — 完整 worked example

《Quarto 学位论文写作》第 14 章八步流水线与第 16 章 WorkBuddy 协作指引**共用**的配套示范论文。它与 `semantic-chain-mini/` 构成两级配套：

| 包 | 定位 | 内容 |
|---|---|---|
| `semantic-chain-mini/` | 切片 | 两行短码走完埋点 → 消费 → 封装，讲清机制 |
| **`semantic-thesis-demo/`（本包）** | 全篇 | 六章成文论文走完八步流水线，并留下 WorkBuddy 辅助创作的真实痕迹 |

## 是什么，不是什么

- **是**：一篇按论文口吻写成、带真实源头埋点的教学示范论文；正文、索引、扩展、引文、预期输出、协作留痕均为可运行／可核对文件。
- **不是**：一篇学术上成立的真实硕士论文。人名、机构、DOI、数据、统计结果均为教学示例，不可检索、不可引用。真实可复核的 E1/E2/E3 数字在第 14 章 14.9 节（农机语料），与本包是两套数据，不互借数字。
- **不宣称**：本包演示的是「按 DSI 判据把对应关系做进管线、演示实施的可行性」；文档是否真正具备接口性，须由不了解实施条件的读者用异源任务另行判定。
- **留痕边界**：本包记录了 WorkBuddy 真实参与的过程，但只证明过程可查，不证明方法成效，也不替任何人裁决 AI 使用声明的真假。

> 教学示范论文：文中人名（王力、张伟、张敏、李娜、刘洋、周倩、陈华、吴静）、DOI（`10.0000/example.*`）、统计结论均为演示性占位，非真实研究。

## 目录

```
semantic-thesis-demo/
├── README.md                    ✅ 本文件（定位、跑通、八步对应、留痕清单）
├── _quarto.yml                  ✅ 项目配置（book + filters: matonto + bibliography）
├── index.qmd                    ✅ 封面、真实性声明、ai-usage 十字段声明
├── ontology-index.json          ✅ 本体索引（25 实体，含阮冈纳赞同名词歧义案例）
├── references.bib               ✅ 引文库（6 条，首行声明教学示例）
├── _extensions/matonto/         ✅ 复用 mini 的四件套
│   ├── _extension.yml
│   ├── mat.lua
│   ├── cite.lua
│   └── ontology.lua             （105 行教学最小版，保留 unmatched 闸门）
├── expected/
│   ├── graph.jsonld             ✅ 首章预期 JSON-LD（与 14 章路径兼容）
│   └── graphs/                  ✅ 逐章预期输出（01–06 + references）
├── chapters/
│   ├── 01-intro.qmd             ✅ 绪论
│   ├── 02-literature.qmd        ✅ 文献综述
│   ├── 03-method.qmd            ✅ 研究设计（含演示性声明）
│   ├── 04-result.qmd            ✅ 结果与分析（含示例结果表）
│   ├── 05-discussion.qmd        ✅ 讨论
│   ├── 06-conclusion.qmd        ✅ 结论
│   └── references.qmd           ✅ 参考文献页
├── 评审建议_v1.0.md              ✅ WorkBuddy 独立评审（5 项，P0/P1）
└── .workbuddy/
    └── 协作日志.md                ✅ 对话式协作留痕（5 个协作单元）
```

图例：✅ 已落地并可运行。

## 埋点分布（全书 21 处 `mat`、11 处 `cite`）

| 章 | `mat` | `cite` | 本轮要点 |
|---|---|---|---|
| 01 绪论 | 9 | 2 | 九大核心实体首现；`supports` 与 `usesMethodFrom` 两种动机 |
| 02 文献综述 | 5 | 3 | 用户画像、情境感知、推荐算法、信息茧房、量表设计首现 |
| 03 研究设计 | 3 | 2 | 验证性因子分析、效度检验、源头语义化首现；演示性声明 |
| 04 结果与分析 | 2 | 1 | 路径系数、拟合指标首现；示例结果表 |
| 05 讨论 | 1 | 2 | 服务设计启示首现；引用动机经评审由 `disagreesWith` 改为 `extends` |
| 06 结论 | 1 | 1 | 研究局限首现；泛引 `cites` 示例 |

正文里的 `[@key]` 由 citeproc 处理格式；`{{< cite >}}` 短码记录的是**引用动机**，两者分工不同，详见教材 16.3。

## WorkBuddy 协作留痕五件

| 留痕件 | 落点 | 状态 |
|---|---|---|
| 对话式协作日志 | `.workbuddy/协作日志.md` | ✅ 五个协作单元，四要素＋协作过程 |
| 独立评审建议 | `评审建议_v1.0.md` | ✅ 5 项，P0/P1 分层，不直接改 qmd |
| BUDDY 注释与回执 | `04-result.qmd`、`05-discussion.qmd` 各留一条；改前改后见协作日志 | ✅ 两条按授权落实 |
| `ai-usage` 十字段声明 | `index.qmd` frontmatter＋可见声明表 | ✅ 字段齐全 |
| git 提交序列 | 每协作单元一次提交 | ⏳ **未授权提交，本轮缺席**；声明中 `commit=PENDING` 如实留空 |

> 第五件缺席是有意保留的诚实边界：教材第 16 章须写明「本示范的 git 回链尚未生成」，不得伪造提交号。

## 跑通

在本包根目录执行：

```bash
# 1. 渲染全书（8 个文件）
quarto render

# 2. 查看语义层：各章产物在 _book/chapters/*.html，
#    文末 <script type="application/ld+json"> 即逐章 @graph

# 3. 逐项核对
#    expected/graph.jsonld        首章预期
#    expected/graphs/*.jsonld     逐章预期
```

各章 `@graph` 节点数：01＝11、02＝8、03＝5、04＝3、05＝3、06＝2、参考文献＝0。`_quarto.yml` 已声明 `filters: - matonto`，无需手动挂载；若短码照常展开但 JSON-LD 为空，先检查这一行是否被删。

## 与八步流水线的对应

| 步骤 | 正文代码 | 本包对应文件 |
|---|---|---|
| 1 备索引 | 内联 10 实体 JSON | `ontology-index.json`（已扩至 25 实体） |
| 2 稀疏标注 | `annotate()` | 六章正文的 `mat`／`cite` 短码，共 32 处 |
| 3 查漏补全 | `find_unannotated()` / `fix_roles()` | 索引 ↔ 正文求差集 |
| 4 权威化 | `query_authority()` / `write_sameas()` | 索引中阮冈纳赞的 `sameAs` |
| 5 校验 | `verify()` | `ontology.lua` 的 `unmatched` 闸门（实跑零告警） |
| 6 渲染 | `use_matonto_filter()` / `render_semantics()` | `quarto render` |
| 7 跨章图谱 | `extract_graph()` | `expected/graphs/` 七份逐章输出 |
| 8 量化评估 | `evaluate()` | 真实数字见教材 14.9（另一套语料，不互借） |

> 正文 14.3–14.8 的 R 代码块为展示用（只高亮、不执行）。想看真实渲染出来的语义层，请按上面「三步」在本包执行。

## 三格式对照

同一份论文可渲染 `html` / `docx` / `pdf`，但 JSON-LD 只在 HTML 里——`ontology.lua` 用 `RawBlock("html", ...)` 注入，Word／PDF 渲染时这段脚本被静默丢弃。详见教材 13.3。

```bash
quarto render chapters/01-intro.qmd --to docx
quarto render chapters/01-intro.qmd --to pdf
```
