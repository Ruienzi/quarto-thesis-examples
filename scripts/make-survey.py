#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""生成第 6 章教学示例数据 survey.csv / survey.xlsx。

口径固定（对应平台 9# 裁定的"构造样例"精神）：
- 零真实数据：全部为人工构造的虚构打分，不取自任何真实问卷、学生样例或日志；
- 固定种子 20261130，固定行数 200，重复运行字节级一致；
- 列名同时提供教材用到的英文列（freq / satisfaction / age_group）与中文列
  （使用频率 / 满意度 / 性别），使第 6 章各代码块无需改列名即可运行；
- xlsx 只写一个工作表"清洗后"，与教材 read_excel(..., sheet="清洗后") 对应。

运行：python scripts/make-survey.py
输出：03-data-charts/data/survey.csv 与 survey.xlsx
"""

import csv
import random
import zipfile
from pathlib import Path

SEED = 20261130
N = 200
ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "03-data-charts" / "data"

# 虚构取值域——均为教学占位，不代表任何真实调查
AGE_GROUPS = ["18-25", "26-35", "36-45"]
GENDERS = ["男", "女"]


def make_rows():
    rnd = random.Random(SEED)
    rows = []
    for i in range(1, N + 1):
        freq = rnd.randint(1, 5)
        satisfaction = rnd.randint(1, 5)
        age_group = AGE_GROUPS[(i - 1) % len(AGE_GROUPS)]
        gender = GENDERS[i % len(GENDERS)]
        rows.append({
            "id": i,
            "freq": freq,
            "satisfaction": satisfaction,
            "age_group": age_group,
            "性别": gender,
            "满意度": satisfaction,
            "使用频率": freq,
        })
    return rows


def write_csv(rows, path):
    fields = ["id", "freq", "satisfaction", "age_group", "性别", "满意度", "使用频率"]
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
    """写一个只含"清洗后"工作表的最小 xlsx（inlineStr，无 sharedStrings）。"""
    headers = ["编号", "性别", "满意度", "使用频率"]
    sheet_rows = ["".join(
        f'<row r="{ri}">' + "".join(
            cell_xml(f"{col_letter(ci)}{ri}", val)
            for ci, val in enumerate(vals, 1)
        ) + "</row>"
        for ri, vals in enumerate(
            [headers] + [[r["id"], r["性别"], r["满意度"], r["使用频率"]] for r in rows], 1
        )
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


if __name__ == "__main__":
    DATA.mkdir(parents=True, exist_ok=True)
    rows = make_rows()
    # 路径与教材第 6 章代码块逐字一致：csv 在项目根，xlsx 在 data/
    csv_path = DATA.parent / "survey.csv"
    write_csv(rows, csv_path)
    write_xlsx(rows, DATA / "survey.xlsx")
    # 自校验
    check = list(csv.DictReader(csv_path.open(encoding="utf-8")))
    assert len(check) == N, len(check)
    assert check[0]["id"] == "1" and check[-1]["id"] == str(N)
    assert all(1 <= int(r["freq"]) <= 5 and 1 <= int(r["satisfaction"]) <= 5 for r in check)
    with zipfile.ZipFile(DATA / "survey.xlsx") as z:
        assert z.testzip() is None
        assert "清洗后" in z.read("xl/workbook.xml").decode("utf-8")
    print(f"OK: {N} rows -> {csv_path} / {DATA / 'survey.xlsx'}")
