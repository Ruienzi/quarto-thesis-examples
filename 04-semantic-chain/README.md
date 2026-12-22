# 关 4｜语义链与全篇示范（第 9–11、14 章，可选）

**对应教材**：第 9–11 章（埋点→消费→封装）、第 14 章（八步流水线）。
**路径**：路径 C 必跑；路径 B 可选看。**需 R？** 两个项目渲染都只需 Quarto（无 R 代码块）；`matontoR` 是作者侧批量标注的可选工具，渲染不依赖它（见下「边界」第 3 条）。

## 两个项目

| 目录 | 用途 | 通过标准 |
|---|---|---|
| `semantic-chain-mini/` | 一条引文走完埋点→JSON-LD 的最小链路 | 渲染后 JSON-LD 与 `expected/graph.jsonld` 内容一致（语义相等，格式可不同，不必逐字 diff） |
| `semantic-thesis-demo/` | 六章教学示范论文，第 14 章八步与第 16 章协作共用 | HTML 渲染成功（`_quarto.yml` 只声明 html），逐章 JSON-LD 与 `expected/graphs/` 内容一致 |

## 跑

```bash
cd semantic-chain-mini && quarto render demo.qmd
# 比对渲染产物中的 JSON-LD 与 expected/graph.jsonld（比内容，不比格式）

cd ../semantic-thesis-demo && quarto render
# 逐章比对 expected/graphs/*.jsonld
```

## 边界（务必先读）

1. **均为教学示范，人名、DOI、数据与提交均为演示占位**，不可引用、不可外推。
2. 本目录**不证明**「文档具备接口性」，只演示「按 DSI 判据把对应关系 L 做进管线」这一实施动作。是否成立须由异源任务另行判定。
3. `matonto` 扩展已随示例带来（教学最小版）；完整 `matontoR` R 包在[外部仓](https://github.com/Ruienzi/matontoR)，**本仓不复制**。安装（先 `install.packages("remotes")`）：`remotes::install_github("Ruienzi/matontoR", subdir = "matontoR")`（`subdir` 不能省）。不用 R 时作者侧批量与校验可用手工或 Python 替代（教材 13.3 非 R 路径）。
4. 示例来自教材配套 `examples/`，已剔除 `_output/`、`.quarto/`、`_book/` 等渲染缓存与真实 git 提交历史。

## 下一步

- 库内：看 `../ai-audit-report/` 的 AI 留痕，或 `../skills/` 的教学示范技能。
- 想深入：语义链为何这样设计、源头语义化的完整方法与边界，见教材第 9–11 章。
