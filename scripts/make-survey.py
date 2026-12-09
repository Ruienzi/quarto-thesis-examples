#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""生成第 6 章教学示例数据 survey.csv / survey-raw.csv / survey.xlsx。

口径固定（2026-12-10 升级为「智慧阅读服务」四构念版，对应教材第 6 章正文描述）：
- 零真实数据：全部为人工构造的虚构打分，不取自任何真实问卷、学生样例或日志；
- 四构念「高校图书馆智慧阅读服务用户满意度」：
    使用频率 freq（4 题）、服务体验 service（5 题）、信息质量 infoq（4 题）、
    用户满意度 satis（3 题），逐题 1–5 分；
- 原始数据 survey-raw.csv：212 行、22 列 = id + 16 逐题 + duration + 4 背景，
    刻意植入三类缺失（作答时长过短／满意度缺失过半／零星题项缺失）；
- 清洗三步（对应教材 6.8）：① 删 duration 过短 → ② 删满意度缺失过半 → ③ 均值填补；
- 清洗后 survey.csv：200 行、25 列 = id + 16 逐题 + 4 均值 + 4 背景，无缺失、无 duration；
- xlsx 只写一个工作表「清洗后」，中文列名（编号／使用频率／服务体验／信息质量／
    用户满意度／性别／年龄段／年级／专业），对应教材 read_excel(..., sheet="清洗后")；
- 固定种子 20261130，重复运行字节级一致。

运行：python scripts/make-survey.py
输出：03-data-charts/survey.csv、03-data-charts/data/survey-raw.csv、survey.xlsx
"""

import csv
import random
import zipfile
from pathlib import Path

SEED = 20261130
N_RAW = 212        # 原始行数
N_CLEAN = 200      # 清洗后行数
N_SHORT = 8        # 作答时长过短的行数（被清洗规则 ① 删除）
N_SATIS_MISS = 4   # 满意度缺失过半的行数（被清洗规则 ② 删除）
DURATION_MIN = 60  # 作答时长下限（秒），低于则判「过短」

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "03-data-charts" / "data"

# 四个构念及其题项数（顺序与教材第 6 章第 64 行一致）
CONSTRUCTS = [
    ("freq", 4),      # 使用频率
    ("service", 5),   # 服务体验
    ("infoq", 4),     # 信息质量
    ("satis", 3),     # 用户满意度
]

AGE_GROUPS = ["18-25", "26-35", "36-45"]
GRADES = ["大一", "大二", "大三", "大四", "研一", "研二", "研三"]
MAJORS = ["文科", "理科", "工科", "经管", "医学", "其他"]
GENDERS = ["男", "女"]

# 逐题列名与均值列名（清洗后顺序）
ITEM_COLS = [f"{name}{j}" for name, n in CONSTRUCTS for j in range(1, n + 1)]
# 均值列名：满意度构念的逐题前缀为 satis，但均值列名为 satisfaction（与教材正文第 64 行一致）
MEAN_COLS = ["freq", "service", "infoq", "satisfaction"]
MEAN_OF = {"freq": "freq", "service": "service", "infoq": "infoq", "satis": "satisfaction"}
BG_COLS = ["性别", "年龄段", "年级", "专业"]
RAW_FIELDS = ["id"] + ITEM_COLS + ["duration"] + BG_COLS
CLEAN_FIELDS = ["id"] + ITEM_COLS + MEAN_COLS + BG_COLS


def make_raw_rows():
    """生成原始数据：212 行，含 duration 与三类刻意缺失。"""
    rnd = random.Random(SEED)
    # 用固定种子选出被删行，保证可复现且各不重叠
    short_ids = set(rnd.sample(range(1, N_RAW + 1), N_SHORT))
    rest = [i for i in range(1, N_RAW + 1) if i not in short_ids]
    satis_miss_ids = set(rnd.sample(rest, N_SATIS_MISS))

    rows = []
    for i in range(1, N_RAW + 1):
        row = {"id": i}
        for name, n in CONSTRUCTS:
            for j in range(1, n + 1):
                col = f"{name}{j}"
                if i in satis_miss_ids and name == "satis":
                    row[col] = ""          # 满意度缺失过半：satis 三题全缺
                else:
                    row[col] = rnd.randint(1, 5)

        if i in short_ids:
            row["duration"] = rnd.randint(20, 55)   # 过短（< 60 秒）
        else:
            row["duration"] = rnd.randint(60, 600)

        row["性别"] = GENDERS[i % 2]
        row["年龄段"] = AGE_GROUPS[(i - 1) % len(AGE_GROUPS)]
        row["年级"] = GRADES[(i - 1) % len(GRADES)]
        row["专业"] = MAJORS[(i - 1) % len(MAJORS)]
        rows.append(row)

    # 零星缺失：非被删行随机植入约 2% 题项缺失，供「均值填补」演示；
    # 但 satis 题最多缺 1 题（否则会被清洗规则 ② 误删）。
    for r in rows:
        if r["id"] in short_ids or r["id"] in satis_miss_ids:
            continue
        satis_missing = 0
        for name, n in CONSTRUCTS:
            for j in range(1, n + 1):
                if rnd.random() < 0.02:
                    col = f"{name}{j}"
                    if name == "satis":
                        if satis_missing >= 1:
                            continue
                        satis_missing += 1
                    r[col] = ""
    return rows


def clean(rows):
    """清洗三步：删时长过短 → 删满意度缺失过半 → 均值填补，并计算均值列。"""
    # ① 删 duration 过短
    kept = [r for r in rows if r["duration"] >= DURATION_MIN]
    # ② 删满意度缺失过半（satis 三题缺两题及以上）
    def satis_missing_count(r):
        return sum(1 for j in (1, 2, 3) if r.get(f"satis{j}") == "")
    kept = [r for r in kept if satis_missing_count(r) < 2]
    # 复制一份，避免后续填补/删除污染原始数据（原始数据仍要落盘）
    kept = [dict(r) for r in kept]
    # ③ 对剩余缺失以列均值填补
    for col in ITEM_COLS:
        vals = [float(r[col]) for r in kept if r[col] != ""]
        mean_val = sum(vals) / len(vals)
        for r in kept:
            if r[col] == "":
                r[col] = str(round(mean_val, 2))
    # 计算四个均值列（round 2 位）
    for r in kept:
        for name, n in CONSTRUCTS:
            vals = [float(r[f"{name}{j}"]) for j in range(1, n + 1)]
            r[MEAN_OF[name]] = str(round(sum(vals) / n, 2))
    # 清洗后不含 duration（作答时长）列
    for r in kept:
        r.pop("duration", None)
    return kept


def write_csv(rows, path, fields):
    with path.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields, lineterminator="\n")
        w.writeheader()
        w.writerows(rows)


def col_letter(n):
    s = ""
    while n:
        n, r = divmod(n - 1, 26)
        s = chr(65 + r) + s
    return s


def xml_escape(s):
    return (str(s).replace("&", "&amp;").replace("<", "&lt;")
            .replace(">", "&gt;").replace('"', "&quot;"))


def cell_xml(ref, value):
    if isinstance(value, (int, float)) and not isinstance(value, bool):
        return f'<c r="{ref}"><v>{value}</v></c>'
    return f'<c r="{ref}" t="inlineStr"><is><t>{xml_escape(value)}</t></is></c>'


def write_xlsx(rows, path):
    """写一个只含「清洗后」工作表的最小 xlsx（中文列名，四构念均值 + 背景）。"""
    headers = ["编号", "使用频率", "服务体验", "信息质量", "用户满意度",
               "性别", "年龄段", "年级", "专业"]
    body = [[r["id"], r["freq"], r["service"], r["infoq"], r["satisfaction"],
             r["性别"], r["年龄段"], r["年级"], r["专业"]] for r in rows]
    sheet_rows = ["".join(
        f'<row r="{ri}">' + "".join(
            cell_xml(f"{col_letter(ci)}{ri}", val)
            for ci, val in enumerate(vals, 1)
        ) + "</row>"
        for ri, vals in enumerate([headers] + body, 1)
    )]

    parts = {
        "[Content_Types].xml": (
            '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
            '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
            '<Default Extension="xml" ContentType="application/xml"/>'
            '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
            '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
            '</Types>'
        ),
        "_rels/.rels": (
            '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
            '</Relationships>'
        ),
        "xl/workbook.xml": (
            '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
            'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
            '<sheets><sheet name="清洗后" sheetId="1" r:id="rId1"/></sheets></workbook>'
        ),
        "xl/_rels/workbook.xml.rels": (
            '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
            '</Relationships>'
        ),
        "xl/worksheets/sheet1.xml": (
            '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
            '<sheetData>' + "".join(sheet_rows) + '</sheetData></worksheet>'
        ),
    }
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        for name, content in parts.items():
            z.writestr(name, content.encode("utf-8"))


def _verify(raw_rows, clean_rows):
    assert len(raw_rows) == N_RAW, len(raw_rows)
    assert len(clean_rows) == N_CLEAN, len(clean_rows)
    # 清洗后无缺失、无 duration 列
    for r in clean_rows:
        assert "duration" not in r
        for col in ITEM_COLS + MEAN_COLS:
            assert r[col] != "", (r["id"], col)
    # 均值列 = 逐题均值（抽查首行）
    r0 = clean_rows[0]
    for name, n in CONSTRUCTS:
        vals = [float(r0[f"{name}{j}"]) for j in range(1, n + 1)]
        assert abs(float(r0[MEAN_OF[name]]) - round(sum(vals) / n, 2)) < 0.01, name
    # 被删的 12 行确实不在了：原始 id 里 duration<60 或 satis 缺≥2 者
    removed = {r["id"] for r in raw_rows} - {r["id"] for r in clean_rows}
    assert len(removed) == N_SHORT + N_SATIS_MISS, len(removed)


if __name__ == "__main__":
    DATA.mkdir(parents=True, exist_ok=True)
    raw_rows = make_raw_rows()
    clean_rows = clean(raw_rows)
    _verify(raw_rows, clean_rows)

    # 路径与教材第 6 章代码块逐字一致：csv 在项目根，raw/xlsx 在 data/
    write_csv(raw_rows, DATA / "survey-raw.csv", RAW_FIELDS)
    write_csv(clean_rows, DATA.parent / "survey.csv", CLEAN_FIELDS)
    write_xlsx(clean_rows, DATA / "survey.xlsx")

    # 自校验：可复现性与文件完整性
    for p in (DATA / "survey-raw.csv", DATA.parent / "survey.csv"):
        check = list(csv.DictReader(p.open(encoding="utf-8")))
        assert len(check) == N_RAW if "raw" in p.name else len(check) == N_CLEAN
    with zipfile.ZipFile(DATA / "survey.xlsx") as z:
        assert z.testzip() is None
        assert "清洗后" in z.read("xl/workbook.xml").decode("utf-8")
    print(f"OK: raw={N_RAW} -> clean={N_CLEAN}")
    print(f"    {DATA.parent / 'survey.csv'}")
    print(f"    {DATA / 'survey-raw.csv'}")
    print(f"    {DATA / 'survey.xlsx'}")
