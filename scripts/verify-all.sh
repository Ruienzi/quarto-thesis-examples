#!/usr/bin/env bash
# 核心关核验（关 1、2、3、4-mini 与数据重造；不含 05、06、semantic-thesis-demo、ai-audit-report）。用法：bash scripts/verify-all.sh
# 关 1、2、4-mini 只需 Quarto；关 3 需 R 在 PATH；关 2 的 PDF 需 TinyTeX。
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
PASS=0
FAIL=0

check() {
  local label="$1"; shift
  echo "===== $label ====="
  if "$@"; then echo "PASS: $label"; PASS=$((PASS+1)); else echo "FAIL: $label"; FAIL=$((FAIL+1)); fi
}

run_in() {
  local dir="$1"; shift
  ( cd "$ROOT/$dir" && "$@" )
}

echo "配套示例库核心关核验｜$(date '+%Y-%m-%d %H:%M')"
echo "Quarto: $(quarto --version 2>/dev/null || echo '未安装')"

check "关1 最小文档" run_in 01-hello-thesis quarto render index.qmd
check "关1 HTML+DOCX 双出" bash -c 'test -f "01-hello-thesis/index.html" && test -f "01-hello-thesis/index.docx"'

check "关2 三格式骨架" run_in 02-thesis-skeleton quarto render
check "关2 三格式产物" bash -c 'test -f "02-thesis-skeleton/_book/index.html" && test -f "02-thesis-skeleton/_book/示例学位论文骨架.docx"'
check "关2 匿名 profile" run_in 02-thesis-skeleton quarto render --profile anonymous
check "关2 匿名生效" bash -c 'grep -q "匿名" "02-thesis-skeleton/_book/index.html"'
check "关2 匿名无作者名" bash -c '! grep -q "示例作者" "02-thesis-skeleton/_book/index.html"'

if command -v Rscript >/dev/null 2>&1; then
  check "关3 数据与图表" run_in 03-data-charts quarto render index.qmd
  check "关3 图表产物" bash -c 'test -f "03-data-charts/index.html" && ls "03-data-charts"/index_files/figure-html/*.png >/dev/null 2>&1'
else
  echo "SKIP: 关3（Rscript 不在 PATH，见 00-start/README.md 的路径 B）"
fi

check "关4 语义链 mini" run_in 04-semantic-chain/semantic-chain-mini quarto render
check "关4 JSON-LD 产出" bash -c 'grep -q "application/ld+json" "04-semantic-chain/semantic-chain-mini/_output/demo.html"'

check "数据可重造" bash -c 'cd "$0" && python scripts/make-survey.py >/dev/null && test -f 03-data-charts/survey.csv' "$ROOT"

echo "-----"
echo "通过 $PASS 项，失败 $FAIL 项。"
echo "注：关 2 的 PDF 需 TinyTeX；报 reg.exe 被拦截是 Quarto 的非必要调用，不影响产物。"
[ "$FAIL" -eq 0 ]
