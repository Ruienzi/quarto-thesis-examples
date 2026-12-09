# 关 1｜最小可跑（第 4 章）

**对应教材**：第 4 章（环境搭建、Markdown 基础、第一个文档）。
**路径**：A、B、C 都要跑。**不需要 R，不需要 Python。**

## 跑

```bash
quarto render index.qmd
```

## 通过标准

- [ ] `index.html` 生成，浏览器打开有标题、列表、表格；
- [ ] `index.docx` 生成，Word 打开内容一致；
- [ ] 两份成品的**内容**相同，**版式**不同——这就是一源多态。

## 卡住了

- `quarto: command not found` → 回到教材 4.3 装 Quarto，装完**重开终端**；
- 只有 HTML 没有 DOCX → 检查元数据区 `format:` 下是否漏了 `docx: default`；
- PDF 想跑但报错 → 本关不要求 PDF；TinyTeX 安装见教材 4.3，可留到关 2。

## 下一步

- 库内：进 `../02-thesis-skeleton/`。
- 想深入：这一关只演示「最小文档」；它为何这样组织、环境与工作流的完整方法，见教材《Quarto 学位论文写作》第 4 章。
