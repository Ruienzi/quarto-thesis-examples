# ai-audit-functions.R
# 《AI 辅助写作履历与合规审计报告》R 函数库
# 依赖：yaml（仅一个）；其余 base R
#
# 设计要点：
# 1. 代码保持纯 ASCII，中文内容一律从 ai-audit-rules.yaml 或论文 frontmatter 读入
#    （规避 Windows 上 knitr 对硬编码中文字面量的转义）；文件读取统一
#    readLines(encoding="UTF-8") + yaml.load，避免 locale 相关的编码问题；
# 2. git 输出只取「hash / 日期 / 增删数字」三类 ASCII 内容，中文走 frontmatter。

# 安全取字段：缺失返回 NA 字符
get_field <- function(x, name) {
  v <- x[[name]]
  if (is.null(v)) NA_character_ else as.character(v)
}

# --- 提取 qmd 文件的 YAML frontmatter（--- 之间的部分）---
extract_frontmatter <- function(file) {
  txt <- readLines(file, encoding = "UTF-8", warn = FALSE)
  dashes <- which(trimws(txt) == "---")
  if (length(dashes) < 2) return(list())
  yaml::yaml.load(paste(txt[(dashes[1] + 1):(dashes[2] - 1)], collapse = "\n"))
}

# --- 读 frontmatter 的 ai-usage ---
read_ai_usage <- function(thesis_qmd) {
  if (!file.exists(thesis_qmd)) {
    stop("找不到论文主文件：", thesis_qmd)
  }
  fm <- extract_frontmatter(thesis_qmd)
  u <- fm[["ai-usage"]]
  cols <- c("tool", "version", "url", "purpose", "stage",
            "params", "verified", "mode", "commit", "scope")
  if (is.null(u) || length(u) == 0) {
    return(setNames(data.frame(matrix(nrow = 0, ncol = length(cols)),
                              stringsAsFactors = FALSE), cols))
  }
  rows <- lapply(u, function(x) {
    vapply(cols, function(nm) get_field(x, nm), character(1))
  })
  out <- as.data.frame(do.call(rbind, rows), stringsAsFactors = FALSE)
  names(out) <- cols
  out
}

# --- 读规则表 ---
read_rules <- function(rules_file) {
  txt <- paste(readLines(rules_file, encoding = "UTF-8", warn = FALSE),
               collapse = "\n")
  yaml::yaml.load(txt)
}

# --- 三态判定（白盒）：返回 ASCII 状态码 assist / forbid / ambiguous ---
judge_ai_usage <- function(usage, rules) {
  if (nrow(usage) == 0) {
    usage$verdict <- character(0)
    return(usage)
  }
  amb <- rules$ambiguous_keywords
  stages <- rules$stages
  verdict <- character(nrow(usage))
  for (i in seq_len(nrow(usage))) {
    st <- usage$stage[i]
    pu <- ifelse(is.na(usage$purpose[i]), "", usage$purpose[i])
    # ① 横切模糊项 → ambiguous
    if (any(vapply(amb, function(k) grepl(k, pu, fixed = TRUE), logical(1)))) {
      verdict[i] <- "ambiguous"; next
    }
    # ② 找 stage 对应规则
    hit <- Filter(function(s) identical(s$stage, st), stages)
    if (length(hit) == 0) { verdict[i] <- "ambiguous"; next }
    h <- hit[[1]]
    # ③ 禁止
    if (any(vapply(h$forbid, function(k) grepl(k, pu, fixed = TRUE), logical(1)))) {
      verdict[i] <- "forbid"; next
    }
    # ④ 辅助
    if (any(vapply(h$assist, function(k) grepl(k, pu, fixed = TRUE), logical(1)))) {
      verdict[i] <- "assist"; next
    }
    verdict[i] <- "ambiguous"
  }
  usage$verdict <- verdict
  usage
}

# --- 从 commit hash 取提交日期（ASCII，无编码问题）---
commit_date <- function(repo_path, hash) {
  if (is.na(hash) || !nzchar(hash)) return(NA_character_)
  out <- tryCatch(
    system2("git", c("-C", repo_path, "show", "-s", "--format=%ci", hash),
            stdout = TRUE),
    error = function(e) character(0)
  )
  if (length(out) == 0) return(NA_character_)
  out[1]
}

# --- 从 commit hash 取增删行数（数字，无编码问题）---
commit_diff <- function(repo_path, hash) {
  if (is.na(hash) || !nzchar(hash)) return(c(added = NA, deleted = NA))
  out <- tryCatch(
    system2("git", c("-C", repo_path, "show", "--numstat", "--format=", hash),
            stdout = TRUE),
    error = function(e) character(0)
  )
  if (length(out) == 0) return(c(added = 0, deleted = 0))
  added <- 0; deleted <- 0
  for (line in out) {
    p <- strsplit(line, "\t", fixed = TRUE)[[1]]
    if (length(p) < 2) next
    a <- suppressWarnings(as.numeric(p[1]))
    d <- suppressWarnings(as.numeric(p[2]))
    if (is.na(a)) a <- 0
    if (is.na(d)) d <- 0
    added <- added + a
    deleted <- deleted + d
  }
  c(added = added, deleted = deleted)
}

# --- 汇总：组装报告所需全部数据 ---
build_report <- function(repo_path, thesis_qmd, rules_file) {
  rules <- read_rules(rules_file)
  usage <- read_ai_usage(file.path(repo_path, thesis_qmd))
  usage <- judge_ai_usage(usage, rules)

  if (nrow(usage) == 0) {
    usage$date <- character(0)
    usage$added <- integer(0)
    usage$deleted <- integer(0)
  } else {
    dates <- vapply(usage$commit, function(h) commit_date(repo_path, h),
                    character(1))
    diffs <- t(vapply(usage$commit, function(h) commit_diff(repo_path, h),
                      numeric(2)))
    usage$date <- dates
    usage$added <- diffs[, 1]
    usage$deleted <- diffs[, 2]
  }
  list(rules = rules, usage = usage)
}

# --- 状态码 → 徽标（从 rules$labels 读取，规避硬编码中文）---
verdict_badge <- function(v, labels) {
  m <- labels$verdict_badge
  unname(vapply(v, function(x) ifelse(x %in% names(m), m[[x]], x), character(1)))
}
