#!/usr/bin/env python3
"""Build report/Курсовая_Гордов_БПИ24-02.docx from report/sections/*.md
using ..\Шаблон_оформления_курсовой_работы.docx and СТО 7.5.04-2019 rules.
"""

from __future__ import annotations

import glob
import os
import re
import sys
from pathlib import Path
from typing import Iterable

import docx
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn
from docx.shared import Cm, Pt, RGBColor
from PIL import Image


ROOT_DIR = Path(__file__).resolve().parent.parent
TEMPLATE_PATH = ROOT_DIR.parent / "Шаблон_оформления_курсовой_работы.docx"
SECTIONS_DIR = ROOT_DIR / "report" / "sections"
OUTPUT_PATH = ROOT_DIR / "report" / "Курсовая_Гордов_БПИ24-02.docx"

FONT_MAIN = "Liberation Serif"
FONT_CODE = "Courier New"
COLOR_BLACK = RGBColor(0, 0, 0)

# Regex for inline markdown tokens: **bold**, *italic*, `code`, [text](url)
INLINE_TOKEN_RE = re.compile(
    r"(\*\*[^*]+?\*\*|\*[^*]+?\*|`[^`]+?`|\[[^\]]+?\]\([^)]+?\))"
)

# Regex for Latin words/identifiers (excluding URLs)
URL_RE = re.compile(r"https?://\S+")
LATIN_TOKEN_RE = re.compile(r"([A-Za-z][A-Za-z0-9_.\-/+#]*[A-Za-z0-9]|[A-Za-z]{2,})")


def set_run_font(
    run,
    name: str = FONT_MAIN,
    size_pt: float = 14.0,
    bold: bool | None = None,
    italic: bool | None = None,
    color: RGBColor = COLOR_BLACK,
) -> None:
    run.font.name = name
    run.font.size = Pt(size_pt)
    if bold is not None:
        run.bold = bold
    if italic is not None:
        run.italic = italic
    run.font.color.rgb = color
    rPr = run._r.get_or_add_rPr()
    rFonts = rPr.find(qn("w:rFonts"))
    if rFonts is None:
        rFonts = OxmlElement("w:rFonts")
        rPr.insert(0, rFonts)
    for attr in ("w:ascii", "w:hAnsi", "w:cs", "w:eastAsia"):
        rFonts.set(qn(attr), name)


def add_formatted_runs(
    paragraph,
    text: str,
    size_pt: float = 14.0,
    base_bold: bool = False,
    base_italic: bool = False,
    italicize_latin: bool = True,
) -> None:
    """Parse inline markdown (**bold**, *italic*, `code`, [text](url)) and
    italicize Latin words/identifiers per СТО 7.5.04-2019 п. 7.1.5.
    """
    parts = INLINE_TOKEN_RE.split(text)
    for part in parts:
        if not part:
            continue
        if part.startswith("**") and part.endswith("**"):
            inner = part[2:-2]
            _emit_latin_aware(
                paragraph,
                inner,
                size_pt=size_pt,
                bold=True,
                italic=base_italic,
                italicize_latin=italicize_latin,
            )
        elif part.startswith("*") and part.endswith("*"):
            inner = part[1:-1]
            r = paragraph.add_run(inner)
            set_run_font(r, FONT_MAIN, size_pt, bold=base_bold, italic=True)
        elif part.startswith("`") and part.endswith("`"):
            inner = part[1:-1]
            has_latin = bool(re.search(r"[A-Za-z]", inner))
            r = paragraph.add_run(inner)
            set_run_font(
                r,
                FONT_MAIN,
                size_pt,
                bold=base_bold,
                italic=True if (italicize_latin and has_latin) else base_italic,
            )
        elif part.startswith("[") and "](" in part and part.endswith(")"):
            m = re.match(r"^\[([^\]]+)\]\(([^)]+)\)$", part)
            if m:
                label, url = m.group(1), m.group(2)
                if label == url or url.startswith("http"):
                    r = paragraph.add_run(label)
                    set_run_font(r, FONT_MAIN, size_pt, bold=base_bold, italic=base_italic)
                else:
                    _emit_latin_aware(
                        paragraph,
                        label,
                        size_pt=size_pt,
                        bold=base_bold,
                        italic=base_italic,
                        italicize_latin=italicize_latin,
                    )
        else:
            _emit_latin_aware(
                paragraph,
                part,
                size_pt=size_pt,
                bold=base_bold,
                italic=base_italic,
                italicize_latin=italicize_latin,
            )


def _emit_latin_aware(
    paragraph,
    text: str,
    size_pt: float,
    bold: bool,
    italic: bool,
    italicize_latin: bool,
) -> None:
    if not italicize_latin or italic:
        r = paragraph.add_run(text)
        set_run_font(r, FONT_MAIN, size_pt, bold=bold, italic=italic)
        return

    # Keep URLs non-italicized; italicize Latin words/identifiers outside URLs
    pos = 0
    for url_m in URL_RE.finditer(text):
        before = text[pos : url_m.start()]
        if before:
            _emit_latin_tokens(paragraph, before, size_pt, bold)
        r = paragraph.add_run(url_m.group(0))
        set_run_font(r, FONT_MAIN, size_pt, bold=bold, italic=False)
        pos = url_m.end()
    tail = text[pos:]
    if tail:
        _emit_latin_tokens(paragraph, tail, size_pt, bold)


def _emit_latin_tokens(paragraph, text: str, size_pt: float, bold: bool) -> None:
    pos = 0
    for m in LATIN_TOKEN_RE.finditer(text):
        if m.start() > pos:
            r = paragraph.add_run(text[pos : m.start()])
            set_run_font(r, FONT_MAIN, size_pt, bold=bold, italic=False)
        r = paragraph.add_run(m.group(0))
        set_run_font(r, FONT_MAIN, size_pt, bold=bold, italic=True)
        pos = m.end()
    if pos < len(text):
        r = paragraph.add_run(text[pos:])
        set_run_font(r, FONT_MAIN, size_pt, bold=bold, italic=False)


def replace_text_in_paragraph(paragraph, replacements: list[tuple[str, str]]) -> None:
    full = paragraph.text
    updated = full
    for old, new in replacements:
        if old in updated:
            updated = updated.replace(old, new)
    if updated == full:
        return
    if paragraph.runs:
        first_run = paragraph.runs[0]
        first_run.text = updated
        for r in paragraph.runs[1:]:
            r.text = ""


def update_template_front_matter(doc: docx.Document) -> None:
    """Update title page and assignment sheet placeholders while preserving layout."""
    title_replacements = [
        ("А.И.\xa0Пахирка", "[ФИО РУКОВОДИТЕЛЯ]"),
        ("А.И. Пахирка", "[ФИО РУКОВОДИТЕЛЯ]"),
        ("БПИ20-01, 161239***", "БПИ24-02, 24151430"),
        ("И.И. Иванов", "В.Т. Гордов"),
        ("2020 г.", "2026 г."),
    ]
    for p in doc.paragraphs[:40]:
        replace_text_in_paragraph(p, title_replacements)

    # Table 0: Title on cover page
    if len(doc.tables) >= 1:
        t0 = doc.tables[0]
        if len(t0.rows) >= 2:
            for p in t0.rows[0].cells[0].paragraphs:
                replace_text_in_paragraph(p, [("Первая строка названия темы", "База данных")])
            for p in t0.rows[1].cells[0].paragraphs:
                replace_text_in_paragraph(p, [("вторая строка названия темы", "«Отдел снабжения»")])

    # Table 1: Assignment sheet (ЗАДАНИЕ)
    if len(doc.tables) >= 2:
        t1 = doc.tables[1]
        assign_replacements = [
            ("Иванову Ивану Ивановичу", "Гордову В.Т."),
            ("БПИ 20-01", "БПИ24-02"),
            ("Первая строка названия темы", "База данных «Отдел снабжения»"),
            ("вторая строка названия темы", ""),
            ("Пахирка А.И., доцент кафедры ИВТ", "[ФИО РУКОВОДИТЕЛЯ]"),
            ("Дата выдачи задания:", "Дата выдачи задания: [ДАТА]"),
            ("Срок сдачи курсовой работы", "Срок сдачи курсовой работы [ДАТА]"),
        ]
        seen_cells = set()
        for row in t1.rows:
            for cell in row.cells:
                tc = id(cell._tc)
                if tc in seen_cells:
                    continue
                seen_cells.add(tc)
                for p in cell.paragraphs:
                    replace_text_in_paragraph(p, assign_replacements)


def enable_update_fields_on_open(doc: docx.Document) -> None:
    settings = doc.settings.element
    if settings.find(qn("w:updateFields")) is None:
        el = OxmlElement("w:updateFields")
        el.set(qn("w:val"), "true")
        settings.append(el)


def clear_template_body_after_toc(doc: docx.Document) -> None:
    """Keep Title Page, Assignment Sheet, and TOC (elements ending at the TOC sectPr),
    remove all template placeholder body paragraphs/tables, preserving final body sectPr.
    """
    body = doc.element.body
    children = list(body)

    # Find the paragraph containing TOC heading and the sectPr closing the TOC section
    toc_end_idx = None
    in_toc = False
    for idx, child in enumerate(children):
        tag = child.tag.split("}")[-1]
        if tag == "p":
            txt = "".join(child.itertext())
            if "СОДЕРЖАНИЕ" in txt:
                in_toc = True
            if in_toc and child.find(f".//{qn('w:sectPr')}") is not None:
                toc_end_idx = idx
                break

    if toc_end_idx is None:
        raise RuntimeError("Could not locate TOC section boundary in template.")

    # Remove everything after toc_end_idx except the final w:sectPr of w:body
    for child in children[toc_end_idx + 1 :]:
        if child.tag.split("}")[-1] == "sectPr":
            continue
        body.remove(child)


def set_paragraph_sto(
    p,
    align: WD_ALIGN_PARAGRAPH = WD_ALIGN_PARAGRAPH.JUSTIFY,
    first_indent_cm: float = 1.25,
    space_before_pt: float = 0.0,
    space_after_pt: float = 0.0,
    line_spacing: float = 1.0,
    keep_with_next: bool = False,
    page_break_before: bool = False,
) -> None:
    pf = p.paragraph_format
    pf.alignment = align
    pf.first_line_indent = Cm(first_indent_cm)
    pf.left_indent = Cm(0)
    pf.right_indent = Cm(0)
    pf.space_before = Pt(space_before_pt)
    pf.space_after = Pt(space_after_pt)
    pf.line_spacing = line_spacing
    pf.keep_with_next = keep_with_next
    pf.page_break_before = page_break_before


def add_empty_line(doc: docx.Document, size_pt: float = 14.0) -> None:
    p = doc.add_paragraph()
    set_paragraph_sto(p, align=WD_ALIGN_PARAGRAPH.LEFT, first_indent_cm=0.0)
    r = p.add_run("")
    set_run_font(r, FONT_MAIN, size_pt)


def set_table_borders(table) -> None:
    tblPr = table._tbl.tblPr
    borders = parse_xml(
        f'<w:tblBorders {nsdecls("w")}>'
        '<w:top w:val="single" w:sz="4" w:space="0" w:color="000000"/>'
        '<w:left w:val="single" w:sz="4" w:space="0" w:color="000000"/>'
        '<w:bottom w:val="single" w:sz="4" w:space="0" w:color="000000"/>'
        '<w:right w:val="single" w:sz="4" w:space="0" w:color="000000"/>'
        '<w:insideH w:val="single" w:sz="4" w:space="0" w:color="000000"/>'
        '<w:insideV w:val="single" w:sz="4" w:space="0" w:color="000000"/>'
        "</w:tblBorders>"
    )
    existing = tblPr.find(qn("w:tblBorders"))
    if existing is not None:
        tblPr.remove(existing)
    tblPr.append(borders)


def set_row_header_and_nosplit(row, is_header: bool) -> None:
    trPr = row._tr.get_or_add_trPr()
    if is_header and trPr.find(qn("w:tblHeader")) is None:
        trPr.append(OxmlElement("w:tblHeader"))
    if trPr.find(qn("w:cantSplit")) is None:
        trPr.append(OxmlElement("w:cantSplit"))


def set_cell_margins(cell, top_dxa: int = 60, bottom_dxa: int = 60, left_dxa: int = 90, right_dxa: int = 90) -> None:
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = parse_xml(
        f'<w:tcMar {nsdecls("w")}>'
        f'<w:top w:w="{top_dxa}" w:type="dxa"/>'
        f'<w:left w:w="{left_dxa}" w:type="dxa"/>'
        f'<w:bottom w:w="{bottom_dxa}" w:type="dxa"/>'
        f'<w:right w:w="{right_dxa}" w:type="dxa"/>'
        "</w:tcMar>"
    )
    existing = tcPr.find(qn("w:tcMar"))
    if existing is not None:
        tcPr.remove(existing)
    tcPr.append(tcMar)


def parse_md_table_row(line: str) -> list[str]:
    stripped = line.strip()
    if stripped.startswith("|"):
        stripped = stripped[1:]
    if stripped.endswith("|"):
        stripped = stripped[:-1]
    return [cell.strip() for cell in stripped.split("|")]


def is_md_table_separator(line: str) -> bool:
    cells = parse_md_table_row(line)
    return bool(cells) and all(re.match(r"^:?-{2,}:?$", c.replace(" ", "")) for c in cells)


def render_table(doc: docx.Document, table_lines: list[str]) -> None:
    rows_data: list[list[str]] = []
    for idx, line in enumerate(table_lines):
        if idx == 1 and is_md_table_separator(line):
            continue
        rows_data.append(parse_md_table_row(line))

    if not rows_data:
        return

    ncols = max(len(r) for r in rows_data)
    nrows = len(rows_data)
    font_size = 11.0 if ncols <= 5 else 10.5

    tbl = doc.add_table(rows=nrows, cols=ncols)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    tbl.autofit = True
    set_table_borders(tbl)

    # Total usable width = 210 - 25 - 15 = 170 mm = 17.0 cm
    tblPr = tbl._tbl.tblPr
    tblW = parse_xml(f'<w:tblW {nsdecls("w")} w:w="9639" w:type="dxa"/>')
    existing_w = tblPr.find(qn("w:tblW"))
    if existing_w is not None:
        tblPr.remove(existing_w)
    tblPr.append(tblW)

    for r_idx, row_vals in enumerate(rows_data):
        row = tbl.rows[r_idx]
        is_hdr = r_idx == 0
        set_row_header_and_nosplit(row, is_header=is_hdr)
        for c_idx in range(ncols):
            val = row_vals[c_idx] if c_idx < len(row_vals) else ""
            cell = row.cells[c_idx]
            cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
            set_cell_margins(cell)
            p = cell.paragraphs[0]
            p.text = ""
            set_paragraph_sto(
                p,
                align=WD_ALIGN_PARAGRAPH.CENTER if is_hdr else WD_ALIGN_PARAGRAPH.LEFT,
                first_indent_cm=0.0,
                space_before_pt=0.0,
                space_after_pt=0.0,
                line_spacing=1.0,
                keep_with_next=is_hdr,
            )
            add_formatted_runs(
                p,
                val,
                size_pt=font_size,
                base_bold=is_hdr,
                italicize_latin=True,
            )


def resolve_image_path(md_path: Path, img_rel: str) -> Path:
    candidate = (md_path.parent / img_rel).resolve()
    if candidate.exists():
        return candidate
    name = Path(img_rel).name
    for folder in ("diagrams/img", "diagram/img"):
        alt = ROOT_DIR / folder / name
        if alt.exists():
            return alt
    raise FileNotFoundError(f"Image not found: {img_rel} (from {md_path})")


def render_image(doc: docx.Document, img_path: Path) -> None:
    with Image.open(img_path) as im:
        w_px, h_px = im.size

    # Fit inside 16.5 cm width x 20.0 cm height
    max_w_cm = 16.5
    max_h_cm = 20.0
    aspect = h_px / max(w_px, 1)
    width_cm = max_w_cm
    height_cm = width_cm * aspect
    if height_cm > max_h_cm:
        height_cm = max_h_cm
        width_cm = height_cm / aspect

    p = doc.add_paragraph()
    set_paragraph_sto(
        p,
        align=WD_ALIGN_PARAGRAPH.CENTER,
        first_indent_cm=0.0,
        space_before_pt=6.0,
        space_after_pt=3.0,
        keep_with_next=True,
    )
    run = p.add_run()
    run.add_picture(str(img_path), width=Cm(width_cm))


def render_code_block(doc: docx.Document, code_lines: list[str]) -> None:
    for idx, line in enumerate(code_lines):
        p = doc.add_paragraph()
        set_paragraph_sto(
            p,
            align=WD_ALIGN_PARAGRAPH.LEFT,
            first_indent_cm=0.0,
            space_before_pt=2.0 if idx == 0 else 0.0,
            space_after_pt=4.0 if idx == len(code_lines) - 1 else 0.0,
            line_spacing=1.0,
        )
        p.paragraph_format.left_indent = Cm(0.5)
        r = p.add_run(line if line else " ")
        set_run_font(r, FONT_CODE, 10.0, bold=False, italic=False)


def process_markdown_files(doc: docx.Document, md_files: list[Path]) -> dict[str, int]:
    stats = {"h1": 0, "h2": 0, "tables": 0, "figures": 0, "listings": 0, "paragraphs": 0}
    first_h1 = True

    for md_path in md_files:
        lines = md_path.read_text(encoding="utf-8").splitlines()
        i = 0
        n = len(lines)
        while i < n:
            line = lines[i]
            stripped = line.strip()

            # Skip blank lines and horizontal rules
            if not stripped or stripped == "---":
                i += 1
                continue

            # Fenced code block
            if stripped.startswith("```"):
                i += 1
                code_lines: list[str] = []
                while i < n and not lines[i].strip().startswith("```"):
                    code_lines.append(lines[i])
                    i += 1
                i += 1  # consume closing ```
                render_code_block(doc, code_lines)
                continue

            # Markdown table
            if stripped.startswith("|") and i + 1 < n and "|" in lines[i + 1]:
                tbl_lines: list[str] = []
                while i < n and lines[i].strip().startswith("|"):
                    tbl_lines.append(lines[i])
                    i += 1
                render_table(doc, tbl_lines)
                add_empty_line(doc)
                stats["tables"] += 1
                continue

            # Image ![alt](path)
            img_m = re.match(r"^!\[([^\]]*)\]\(([^)]+)\)$", stripped)
            if img_m:
                img_path = resolve_image_path(md_path, img_m.group(2))
                render_image(doc, img_path)
                stats["figures"] += 1
                i += 1
                continue

            # Heading 1 (# ...)
            if stripped.startswith("# ") and not stripped.startswith("## "):
                title = stripped[2:].strip()
                p = doc.add_paragraph(style="Heading 1")
                p.text = ""
                set_paragraph_sto(
                    p,
                    align=WD_ALIGN_PARAGRAPH.CENTER
                    if not re.match(r"^\d+", title)
                    else WD_ALIGN_PARAGRAPH.LEFT,
                    first_indent_cm=0.0 if not re.match(r"^\d+", title) else 1.25,
                    space_before_pt=0.0,
                    space_after_pt=12.0,
                    keep_with_next=True,
                    page_break_before=not first_h1,
                )
                first_h1 = False
                add_formatted_runs(p, title, size_pt=14.0, base_bold=True, italicize_latin=False)
                stats["h1"] += 1
                i += 1
                continue

            # Heading 2 (## ...)
            if stripped.startswith("## ") and not stripped.startswith("### "):
                title = stripped[3:].strip()
                p = doc.add_paragraph(style="Heading 2")
                p.text = ""
                set_paragraph_sto(
                    p,
                    align=WD_ALIGN_PARAGRAPH.LEFT,
                    first_indent_cm=1.25,
                    space_before_pt=12.0,
                    space_after_pt=12.0,
                    keep_with_next=True,
                )
                add_formatted_runs(p, title, size_pt=14.0, base_bold=True, italicize_latin=False)
                stats["h2"] += 1
                i += 1
                continue

            # Heading 3 (### ...)
            if stripped.startswith("### "):
                title = stripped[4:].strip()
                p = doc.add_paragraph()
                set_paragraph_sto(
                    p,
                    align=WD_ALIGN_PARAGRAPH.LEFT,
                    first_indent_cm=1.25,
                    space_before_pt=6.0,
                    space_after_pt=6.0,
                    keep_with_next=True,
                )
                add_formatted_runs(p, title, size_pt=14.0, base_bold=True, italicize_latin=True)
                i += 1
                continue

            # Captions: Таблица / Листинг / Рисунок
            if re.match(r"^(\*\*)?Таблица\s+[А-ЯA-Z0-9]+\.\d+", stripped):
                cap = stripped.strip("*")
                p = doc.add_paragraph()
                set_paragraph_sto(
                    p,
                    align=WD_ALIGN_PARAGRAPH.LEFT,
                    first_indent_cm=0.0,
                    space_before_pt=6.0,
                    space_after_pt=3.0,
                    keep_with_next=True,
                )
                add_formatted_runs(p, cap, size_pt=12.0, base_bold=False, italicize_latin=False)
                i += 1
                continue

            if re.match(r"^(\*\*)?Листинг\s+[А-ЯA-Z0-9]+\.\d+", stripped):
                cap = stripped.strip("*")
                p = doc.add_paragraph()
                set_paragraph_sto(
                    p,
                    align=WD_ALIGN_PARAGRAPH.LEFT,
                    first_indent_cm=0.0,
                    space_before_pt=6.0,
                    space_after_pt=3.0,
                    keep_with_next=True,
                )
                add_formatted_runs(p, cap, size_pt=12.0, base_bold=False, italicize_latin=False)
                stats["listings"] += 1
                i += 1
                continue

            if re.match(r"^(\*)?Рисунок\s+[А-ЯA-Z0-9]+\.\d+", stripped):
                cap = stripped.strip("*")
                p = doc.add_paragraph()
                set_paragraph_sto(
                    p,
                    align=WD_ALIGN_PARAGRAPH.CENTER,
                    first_indent_cm=0.0,
                    space_before_pt=3.0,
                    space_after_pt=12.0,
                )
                add_formatted_runs(p, cap, size_pt=12.0, base_bold=False, italicize_latin=False)
                i += 1
                continue

            # Bullet list (- item or * item) -> short dash (–) per СТО
            if re.match(r"^[-*]\s+", stripped):
                item_text = "– " + re.sub(r"^[-*]\s+", "", stripped)
                p = doc.add_paragraph()
                set_paragraph_sto(
                    p,
                    align=WD_ALIGN_PARAGRAPH.JUSTIFY,
                    first_indent_cm=1.25,
                    space_before_pt=0.0,
                    space_after_pt=0.0,
                )
                add_formatted_runs(p, item_text, size_pt=14.0, italicize_latin=True)
                stats["paragraphs"] += 1
                i += 1
                continue

            # Regular paragraph
            p = doc.add_paragraph()
            set_paragraph_sto(
                p,
                align=WD_ALIGN_PARAGRAPH.JUSTIFY,
                first_indent_cm=1.25,
                space_before_pt=0.0,
                space_after_pt=0.0,
            )
            add_formatted_runs(p, stripped, size_pt=14.0, italicize_latin=True)
            stats["paragraphs"] += 1
            i += 1

    return stats


def estimate_pages(doc: docx.Document, stats: dict[str, int]) -> int:
    total_chars = sum(len(p.text) for p in doc.paragraphs)
    # ~1800 chars per A4 page at 14pt Liberation Serif single spacing + tables/figures/listings
    text_pages = total_chars / 1850.0
    table_pages = stats["tables"] * 0.45
    figure_pages = stats["figures"] * 0.55
    front_matter = 3  # Title, Assignment, TOC
    return round(front_matter + text_pages + table_pages + figure_pages)


def main() -> int:
    if not TEMPLATE_PATH.exists():
        print(f"ERROR: Template not found at {TEMPLATE_PATH}", file=sys.stderr)
        return 1

    md_files = sorted(Path(p) for p in glob.glob(str(SECTIONS_DIR / "*.md")))
    if not md_files:
        print(f"ERROR: No markdown files found in {SECTIONS_DIR}", file=sys.stderr)
        return 1

    doc = docx.Document(str(TEMPLATE_PATH))
    update_template_front_matter(doc)
    enable_update_fields_on_open(doc)
    clear_template_body_after_toc(doc)

    stats = process_markdown_files(doc, md_files)
    OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    doc.save(str(OUTPUT_PATH))

    approx_pages = estimate_pages(doc, stats)
    print(f"Built: {OUTPUT_PATH}")
    print(f"  Sections processed : {len(md_files)}")
    print(f"  Chapters / H1      : {stats['h1']}")
    print(f"  Subsections / H2   : {stats['h2']}")
    print(f"  Tables             : {stats['tables']}")
    print(f"  Figures            : {stats['figures']}")
    print(f"  Listings           : {stats['listings']}")
    print(f"  Text paragraphs    : {stats['paragraphs']}")
    print(f"  Approx. page count : ~{approx_pages} pages (incl. front matter & appendices)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
