# 一条引文的旅程：第 9–11 章贯通示例

> 配套资料｜用《高校图书馆智慧阅读服务用户满意度研究》里的一句话、一个实体标注和一条引文标注，走完第 9 章埋点、第 10 章消费、第 11 章封装的完整链路。
> 目标是**好懂、好操作**：三步跑通，每一步都能看到确定的现象。

## 一、这份资料是什么，不是什么

**是**：一个能跑的最小工程。它把教材三章里散落的代码块落成了真实文件，读者可以打开、修改、重渲染，亲手验证「写作时敲的一行短码，怎样变成机器可读的 JSON-LD」。

**不是**：完整版 matonto。完整实现还有 CSV 索引解析、`sameAs` 权威锚定、三重校验闸门、作者侧 R 包 matontoR 的 13 个函数；本包只保留链路必需的部分和一道 `unmatched` 闸门。`ontology.lua` 为 105 行教学最小版，正文所述的约 300 行实现不在本包中。

**边界声明**：本包演示的是「按 DSI 判据把对应关系 L 做进管线」这一**实施动作的可行性**。一份文档是否真正具备接口性，须由不了解实施条件的读者用异源任务另行判定；本包不下结论。

## 二、目录结构

```
semantic-chain-mini/
├── README.md                     ← 本文件
├── demo.qmd                      ← 第 9 章：两行短码，一段正文
├── _quarto.yml                   ← 第 11 章：filters: - matonto（挂载扩展）
├── ontology-index.json           ← 第 9 章：2 个实体的最小词典
├── _extensions/
│   └── matonto/
│       ├── _extension.yml        ← 第 11 章：清单（声明贡献了谁、何时运行）
│       ├── mat.lua               ← 第 9 章：实体标注 shortcode（正文完整源码）
│       ├── cite.lua              ← 第 9 章：引文标注 shortcode（正文完整源码）
│       └── ontology.lua          ← 第 10 章：教学最小版 filter（105 行）
└── expected/
    └── graph.jsonld              ← 第 10 章：预期输出，供内容对照（格式可不同）
```

## 三、三步跑通

```bash
cd 04-semantic-chain/semantic-chain-mini   # 在示例库根目录下执行
quarto render demo.qmd
python3 -c "import re,json,pathlib; h=pathlib.Path('_output/demo.html').read_text(encoding='utf-8'); print(json.dumps(json.loads(re.findall(r'<script type=\"application/ld\+json\">(.*?)</script>', h, re.S)[-1]), ensure_ascii=False, indent=2))"
```

第 1 步是进入目录，第 2 步是渲染，第 3 步把 HTML 里内嵌的 JSON-LD 打印出来（Windows 上 `python3` 不可用时换 `python`）。若第三步输出与 `expected/graph.jsonld` 内容一致（语义相等即可，缩进与键序可以不同，不必逐字 diff），链路就通了。引文谓词为 CiTO 的 `cito:hasCitationCharacterization`（教材第 10 章口径）。

> 亲手验证一下「语义写在哪里」：同一份 `demo.qmd` 也能渲染成 Word 和 PDF——`quarto render demo.qmd --to docx`、`quarto render demo.qmd --to pdf`。打开产物会发现，JSON-LD 只在 HTML 里；DOCX 里有标题样式和 `docProps/core.xml` 的题名，PDF 里只有 Info 字典的题名、作者。三者不是「有无语义」，而是语义承载能力不同——语义的家在 `.qmd` 源文件。

每一步应看到的现象：

| 步骤 | 预期现象 |
|---|---|
| 渲染日志 | 出现 `Output created`，无 `unmatched` 警告 |
| `demo.html` 正文 | 文字照常显示，**看不到**任何短码；但源码片段里有 `data-mat`、`data-cite` 属性 |
| `expected/graph.jsonld` | 一个 `DefinedTerm`（智慧阅读服务）＋一条 `cito:Citation`（Wang2023，`supports`） |

> 注意：正文里为了展示短码，写的是三花括号 `{{{< mat ... >}}}`；真正要执行的短码是**双花括号** `{{< mat ... >}}`。本包 `demo.qmd` 用的是后者。这个转义细节是初学者最容易踩的坑。

## 四、三章怎么对照着读

| 站 | 正文位置 | 本包文件 | 动手看什么 |
|---|---|---|---|
| 第 9 章 · 埋点 | 9.4 `mat`、9.6 `cite`、9.7 落地三步 | `demo.qmd`、`ontology-index.json`、`mat.lua`、`cite.lua` | 短码展开成带 `data-*` 的 `Span`，外观不变；`role` 写人话，`type` 写引用动机 |
| 第 10 章 · 消费 | 10.2 AST、10.3 最小 filter、10.5 映射与输出 | `ontology.lua` | `walk_block` 捡锚点 → 查索引 → role 映射成 schema.org 类型 → 拼成 `@graph` |
| 第 11 章 · 封装 | 11.2 清单与目录、11.3 分工 | `_extension.yml`、`_quarto.yml` | 清单声明两个 shortcode 和一个 `post-quarto` filter；`filters: - matonto` 一句挂载全项目 |

对照的核心问题：**第 9 章写的是什么，第 10 章读的是什么，第 11 章把谁打包给了谁。** 三章不是三个题目，是一条数据的三个时间点。

## 五、两个「故意做错」练习

这两个练习把教材里最抽象的两处门槛变成肉眼可见的现象，建议务必亲手做一遍。

### 练习一：把时机改错

1. 打开 `_extensions/matonto/_extension.yml`，把 `at: post-quarto` 改成 `at: pre-quarto`；
2. 重新渲染，打印 JSON-LD；
3. 观察 `@graph` 变成空数组，短码展开后的 Span 没有被读到。

**为什么**：`pre-quarto` 时 shortcode 还没展开，filter 看不到 `data-mat` / `data-cite`，自然什么也捡不到。改回 `post-quarto` 即恢复。这正对应第 10 章 10.3 的时序说明。

### 练习二：把节点类型写错（静默失败）

1. 打开 `ontology.lua`，把 `Span = function(el)` 改成 `span = function(el)`（小写）；
2. 重新渲染，打印 JSON-LD；
3. 观察渲染**照常成功、不报错**，但 `@graph` 为空，没有任何提示。

**为什么**：Pandoc 遍历 AST 时查表找 `Span`，写成 `span` 就匹配不上，节点被原样跳过。Pandoc 不会为此报错。这正对应第 10 章的 callout：节点类型大小写敏感、静默失败。改回 `Span` 即恢复。

> 做完两个练习，请把文件改回原样，再渲染一次确认与 `expected/graph.jsonld` 一致。

## 六、常见排查

| 现象 | 原因 | 处理 |
|---|---|---|
| 页面原文出现 `{{< mat ... >}}` | 短码没被识别：扩展未挂载或环境不对 | 确认 `_quarto.yml` 含 `filters: - matonto`，且 `_extensions/matonto/` 目录完整 |
| 页面正常但 JSON-LD 为空 | filter 没运行，或时机／节点类型写错 | 先做上面两个练习的反面检查；确认 `at: post-quarto` 与 `Span` 拼写 |
| 日志出现 `unmatched: 某实体` | 标注的名字不在索引里 | 在 `ontology-index.json` 补该实体，或改正短码里的名字 |
| 索引找不到 | `mat-index` 文件名写错，或路径不对 | filter 先找当前文档目录、再找工作目录；确认文件名逐字一致 |
| 想换自己的论文 | 两种改法 | 手敲短码（第 9 章路径），或用 matontoR 的 `annotate()` 批量替换（第 11 章路径）。两条路径产出的短码相同 |

## 七、与全书的关系

- 本包对应教材第三部分第 9–11 章，同时是第 13 章元数据汇总、第 14 章量化评估的上游示意。
- 第 14 章 14.9 的实测跑的是农机语料，与本包的智慧阅读服务不是同一套数据；两者互不替代，教材已明确声明。
- 删除或改动本包不影响教材正文；教材正文里的代码块是展示用的三重花括号转义，不能直接复制来运行。
