# 关 2｜骨架成型（第 7、8 章）

**对应教材**：第 7 章（一源多态、`reference-doc`、盲审）、第 8 章（引文、裸 `@`）。
**路径**：A、B、C 都要跑。**路径 A 不装 R**——本关只有配置和 Markdown。

## 跑

```bash
# 三种格式
quarto render

# 盲审匿名版（作者变成「匿名」）
quarto render --profile anonymous
```

## 通过标准

- [ ] HTML／PDF／DOCX 三份成品都生成（PDF 需 TinyTeX，缺则跳过，见教材 4.3）；
- [ ] 第一章的 `@fig-demo`／`@tbl-demo` 在正文里显示为正确编号，不是原样的 `@fig-demo`；
- [ ] `--profile anonymous` 后作者显示「匿名」，普通版显示「示例作者」；
- [ ] 参考文献页列出 `@demo2026`，不是原样引用键。

## 模板从这里取（不复制、外链）

本仓库**不含** Word 参考模板与国标 CSL。去 [`quarto-thesis-template`](https://github.com/Ruienzi/quarto-thesis-template) 取这两个文件，在本目录**新建 `templates/` 目录**后放进去，再按教材第 7、8 章在 `_quarto.yml` 里声明。取用步骤见那边的 README。

> 本关的 `references.bib` 是**虚构占位条目**，只为演示引用机制，不可检索、不可引用。换成你自己的真实文献。

## 自检

机器可判定的部分（CSL 三格式声明、裸 `@`、`.bib` 类型码）用模板仓的 `check.py` 扫一遍：

```bash
python3 path/to/quarto-thesis-template/check.py .   # Windows 上 python3 不可用时把 python3 换成 python
```

> 注意：`--profile anonymous` 渲染会覆盖 `_book/` 里的普通版产物。看完匿名版后重跑一次 `quarto render`（或 `quarto render --to html`），把 `_book/` 恢复成普通版，免得随后打开看到的是匿名版。

## 下一步

- 库内：路径 A 到此可止步论文主体；想做可复现图表进 `../03-data-charts/`。
- 想深入：骨架为何这样搭、一源多态与盲审版的完整方法，见教材第 7、8 章。
