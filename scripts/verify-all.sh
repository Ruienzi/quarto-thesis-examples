#!/usr/bin/env bash
# 一键核验（关 1、2、3、4-mini、5、6 与数据重造；不含 semantic-thesis-demo、ai-audit-report，
# 两者各有 README 与通过标准）。用法：bash scripts/verify-all.sh
# 关 1、2、4-mini、5(HTML)、6 只需 Quarto；关 3 需 R 在 PATH；
# 关 2 的 PDF 需 TinyTeX/TeX，缺失时 SKIP 不报 FAIL；关 5 的 DOCX 需 Chrome
# （Mermaid 转 PNG），无 Chrome 时 SKIP 并提示安装命令，HTML 仍照常核验。
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
PASS=0
FAIL=0
SKIP=0

check() {
  local label="$1"; shift
  echo "===== $label ====="
  if "$@"; then echo "PASS: $label"; PASS=$((PASS+1)); else echo "FAIL: $label"; FAIL=$((FAIL+1)); fi
}

skip() {
  echo "SKIP: $1"
  SKIP=$((SKIP+1))
}

run_in() {
  local dir="$1"; shift
  ( cd "$ROOT/$dir" && "$@" )
}

# python3 优先，python 回退（Windows 常见只有 python）
PYTHON=""
if command -v python3 >/dev/null 2>&1; then PYTHON="python3";
elif command -v python >/dev/null 2>&1; then PYTHON="python"; fi

# TeX 探测：PATH 上的引擎，或 TinyTeX 的常见安装位置
has_tex() {
  command -v xelatex >/dev/null 2>&1 || command -v lualatex >/dev/null 2>&1 \
    || command -v pdflatex >/dev/null 2>&1 \
    || ls "$HOME"/.TinyTeX/bin/*/xelatex >/dev/null 2>&1 \
    || ls "$HOME"/AppData/Roaming/TinyTeX/bin/*/xelatex.exe >/dev/null 2>&1
}

echo "配套示例库一键核验｜$(date '+%Y-%m-%d %H:%M')"
echo "Quarto: $(quarto --version 2>/dev/null || echo '未安装')"

check "关1 最小文档" run_in 01-hello-thesis quarto render index.qmd
check "关1 HTML+DOCX 双出" bash -c 'test -f "01-hello-thesis/index.html" && test -f "01-hello-thesis/index.docx"'

# 关 2 html/docx 分开验：整跑时 PDF 失败会连带 DOCX 不生成，且分格式渲染会清理
# 其他产物，故每种格式渲染后立即核对产物，不等全部跑完再查。
check "关2 骨架 HTML" run_in 02-thesis-skeleton quarto render --to html
check "关2 HTML 产物" bash -c 'test -f "02-thesis-skeleton/_book/index.html"'
check "关2 骨架 DOCX" run_in 02-thesis-skeleton quarto render --to docx
check "关2 DOCX 产物" bash -c 'test -f "02-thesis-skeleton/_book/示例学位论文骨架.docx"'
if has_tex; then
  check "关2 骨架 PDF" run_in 02-thesis-skeleton quarto render --to pdf
  check "关2 PDF 产物" bash -c 'ls "02-thesis-skeleton/_book/"*.pdf >/dev/null 2>&1'
  # 只查产物存在查不出中文缺字（缺 ctex 配置时 PDF 照样生成、中文全是 �），
  # 故抽文本核中文标题；无 pdftotext 时 SKIP 并提示，不误报 FAIL。
  if command -v pdftotext >/dev/null 2>&1; then
    check "关2 PDF 中文可读" bash -c 'pdftotext "02-thesis-skeleton/_book/"*.pdf - 2>/dev/null | grep -q "示例学位论文骨架"'
  else
    skip "关2 PDF 中文抽检（未检测到 pdftotext，装 poppler 后可抽检中文是否缺字）"
  fi
else
  skip "关2 PDF（未检测到 TinyTeX/TeX；需要 PDF 时先 quarto install tinytex）"
fi
check "关2 匿名 profile" run_in 02-thesis-skeleton quarto render --profile anonymous --to html
check "关2 匿名生效" bash -c 'grep -q "匿名" "02-thesis-skeleton/_book/index.html"'
check "关2 匿名无作者名" bash -c '! grep -q "示例作者" "02-thesis-skeleton/_book/index.html"'
# 匿名渲染覆盖了 _book/，恢复普通版，免得读者随后打开看到匿名版
run_in 02-thesis-skeleton quarto render --to html >/dev/null 2>&1 || true

if command -v Rscript >/dev/null 2>&1; then
  check "关3 数据与图表" run_in 03-data-charts quarto render index.qmd
  check "关3 图表产物" bash -c 'test -f "03-data-charts/index.html" && ls "03-data-charts"/index_files/figure-html/*.png >/dev/null 2>&1'
else
  skip "关3（Rscript 不在 PATH，见 00-start/README.md 的路径 B）"
fi

check "关4 语义链 mini" run_in 04-semantic-chain/semantic-chain-mini quarto render demo.qmd
check "关4 JSON-LD 产出" bash -c 'grep -q "application/ld+json" "04-semantic-chain/semantic-chain-mini/_output/demo.html" && grep -q "cito:hasCitationCharacterization" "04-semantic-chain/semantic-chain-mini/_output/demo.html"'

check "关5 开题 HTML" run_in 05-proposal quarto render proposal.qmd --to html
check "关5 HTML 产物" bash -c 'test -f "05-proposal/proposal.html"'
# 关 5 DOCX 需 Chrome 把 Mermaid 转 PNG；失败且报错指向 Chrome 时 SKIP，不算示例坏了
echo "===== 关5 开题 DOCX ====="
if run_in 05-proposal quarto render proposal.qmd --to docx > /tmp/verify-05-docx.log 2>&1 \
   && test -f "05-proposal/proposal.docx"; then
  echo "PASS: 关5 开题 DOCX"; PASS=$((PASS+1))
elif grep -qi "chrome" /tmp/verify-05-docx.log; then
  skip "关5 DOCX（未检测到 Chrome；装 quarto install chrome-headless-shell 后重跑，HTML 已核验）"
else
  cat /tmp/verify-05-docx.log
  echo "FAIL: 关5 开题 DOCX"; FAIL=$((FAIL+1))
fi

check "关6 答辩演示" run_in 06-defense quarto render defense.qmd
check "关6 revealjs 产物" bash -c 'test -f "06-defense/defense.html" && grep -qi "reveal" "06-defense/defense.html"'

if [ -n "$PYTHON" ]; then
  check "数据可重造" bash -c 'cd "$0" && "$1" scripts/make-survey.py >/dev/null && test -f 03-data-charts/survey.csv' "$ROOT" "$PYTHON"
else
  skip "数据可重造（未检测到 python3/python）"
fi

echo "-----"
echo "通过 $PASS 项，失败 $FAIL 项，跳过 $SKIP 项（跳过均为可选依赖缺失，见上 SKIP 说明）。"
echo "注：报 reg.exe 被拦截是 Quarto 的非必要调用，不影响产物。"
[ "$FAIL" -eq 0 ]
