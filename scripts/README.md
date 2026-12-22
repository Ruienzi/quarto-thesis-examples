# scripts｜核验与数据重造

| 脚本 | 用途 | 依赖 |
|---|---|---|
| `verify-all.sh` | 一键核验关 1、2、3、4-mini、5、6 与数据重造（不含 `semantic-thesis-demo`、`ai-audit-report`，两者各有 README） | Quarto；关 3 另需 R；关 2 PDF 需 TinyTeX、关 5 DOCX 需 Chrome，缺失时自动 SKIP 不报 FAIL |
| `make-survey.py` | 固定种子重造 `03-data-charts/survey.csv` 等教学数据（字节级一致） | Python 3（标准库，零第三方依赖） |

在示例库根目录运行：

```bash
bash scripts/verify-all.sh
python3 scripts/make-survey.py   # Windows 上 python3 不可用时换 python
```

`verify-all.sh` 的 SKIP 不是失败：它表示可选依赖（TinyTeX／Chrome／R／Python）未装，对应项未核验，装好后重跑即可。退出码 0 表示无 FAIL。
