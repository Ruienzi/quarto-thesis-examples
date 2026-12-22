# 关 5｜开题报告（第 5 章）

把教材第 5 章的「选题、文献与开题报告」组装成一份**能跑的开题报告**：一份 `.qmd` 源，同时出 DOCX（提交用）与 HTML（汇报用），并内嵌 Mermaid 技术路线图。

> ⚠️ 本示例所有题名、作者、样本量、文献条目均为**教学占位**，不对应真实出版物，不得写入正式论文的参考文献表。

## 跑

> ⚠️ **依赖提醒**：本关含 Mermaid 技术路线图。HTML 里图由浏览器脚本绘制，无额外依赖；**DOCX 里的图须由 headless Chrome 转成 PNG**。本机没有 Chrome／Edge 时，先装轻量版：`quarto install chrome-headless-shell`，否则 DOCX 渲染会整跑失败（`Chrome not found`）。只出 HTML 时无此要求。

```bash
quarto render proposal.qmd            # HTML＋DOCX（DOCX 需 Chrome，见上）
quarto render proposal.qmd --to html  # 只出 HTML，无 Chrome 也能跑
```

产出 `proposal.html` 与 `proposal.docx` 两个文件（`format` 顺序为 html 在前，无 Chrome 时至少先得到 HTML）。

## 通过标准

- [ ] DOCX 与 HTML 均成功生成；
- [ ] 正文两处引用 `[@wang2023satisfaction]`、`[@ke2019reading]` 在参考文献表对应两条目；
- [ ] 技术路线图以 Mermaid 渲染，8 个节点顺序正确；
- [ ] DOCX 是否满足本校开题格式，仍须人工对照模板核校。

## 与教材的差别

教材 5.3 把开题 `.qmd` 写成「展示型框架」（四重反引号包裹，渲染不执行），本工程把它展开为**可执行文件**：填入占位内容、把 Mermaid 从展示改为真正渲染。

## 下一步

- 库内：开题定稿后，进 `../02-thesis-skeleton/` 搭论文骨架。
- 想深入：开题报告的栏目含义、题录核真与文献综述写法，见教材第 5 章。
