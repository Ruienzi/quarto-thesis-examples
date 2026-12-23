# 关 3｜数据与图表（第 6 章）

**对应教材**：第 6 章全部 22 个实操点中最核心的可执行部分。
**路径**：路径 B、C 才跑（需要 R）。**路径 A 读懂思路即可，不必装 R。**

## 数据说明

`survey.csv`（200 行）与 `data/survey.xlsx`（工作表名「清洗后」）是**人工构造的虚构问卷**，零真实数据：

- 固定随机种子 `20261130`，重复运行字节级一致；
- `survey.csv` 共 25 列：英文构念列（题项 `freq1`… 与均值列 `freq`／`service`／`infoq`／`satisfaction`）＋中文背景列（性别／年龄段／年级／专业）；没有 `age_group`／`gender` 这类英文背景列，背景列就是中文列名。`data/survey.xlsx`「清洗后」表则全为中文列名（使用频率／服务体验／信息质量／用户满意度等）；
- 生成脚本在 `../scripts/make-survey.py`，运行 `python3 ../scripts/make-survey.py` 可重造（Windows 上 `python3` 不可用时换 `python`）。

## 跑

```bash
quarto render index.qmd                       # 默认参数 group=26-35（本目录无 _quarto.yml，命令必须带文件名）
quarto render index.qmd -P group:18-25        # 换分组参数
```

> 本机 R 不在 PATH 时，用绝对路径调用：把 `quarto render index.qmd` 换成设置好 PATH 后执行，或先在终端 `export PATH="/c/Program Files/R/R-4.6.1/bin:$PATH"`（Windows Git Bash）再渲染。

> **Linux/macOS 的 UTF-8 locale 前置**：本关 R 代码含中文标识符（如 `使用频率均值`），R 必须以 UTF-8 locale 启动，否则解析报 parse error。`index.qmd` 的 setup 块会依次尝试 `C.UTF-8`／`zh_CN.UTF-8` 等 locale 名，但若系统 locale 本身不是 UTF-8（如默认 POSIX/C），块内切换可能来不及——渲染前先在终端设 `export LANG=C.UTF-8 LC_ALL=C.UTF-8`（或系统已有的 `zh_CN.UTF-8`）再跑上面的命令。Windows 一般无此问题（setup 块切 `"Chinese"`）。

## 通过标准

- [ ] `index.html`／`index.docx` 生成，正文里出现描述统计表、三线表、Excel 表、柱状图；
- [ ] 图表的数字**来自数据**，不是手写；
- [ ] 把 `survey.csv` 里一个 `satisfaction` 改成 1 或 5，重渲后描述统计、三线表、柱状图都跟着变；
- [ ] `-P group:18-25` 后参数表的人数、均值随分组变化。

## 教材代码与这里的差别

教材第 6 章用 `{{r}}`（双花括号）**展示**代码，渲染时不执行；这里全部改成 `{r}`（单花括号）**执行**。这是全书最需要你动手转换的一处——示例库已经替你转好，照跑即可。

## 下一步

- 库内：路径 A 可去 `../ai-audit-report/` 看留痕，或直接写你自己的论文；路径 B 进 `../04-semantic-chain/` 做语义链；路径 C 再看 `../skills/`。
- 想深入：图表为何这样写、数据与图表的完整方法，见教材第 6 章。
