#!/usr/bin/env python3
"""Локальный рендер 01_er_conceptual.png и 05_use_case.png через SVG + Chrome headless."""

from __future__ import annotations

import html
import re
import subprocess
import tempfile
from pathlib import Path

from PIL import Image, ImageChops

CHROME_CANDIDATES = [
    r"C:\Program Files\Google\Chrome\Application\chrome.exe",
    r"C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
    r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    r"C:\Program Files\Microsoft\Edge\Application\msedge.exe",
]


def find_browser() -> str:
    for candidate in CHROME_CANDIDATES:
        if Path(candidate).exists():
            return candidate
    raise FileNotFoundError("Не найден Chrome/Edge для локального рендера SVG -> PNG")


def render_svg_to_png(svg_content: str, output_png: Path, win_w: int = 2400, win_h: int = 1800, pad: int = 24) -> None:
    browser = find_browser()
    with tempfile.TemporaryDirectory() as tmp:
        tmp_dir = Path(tmp)
        html_path = tmp_dir / "diagram.html"
        raw_png = tmp_dir / "raw.png"
        html_doc = (
            "<!DOCTYPE html><html><head><meta charset='utf-8'>"
            "<style>html,body{margin:0;padding:0;background:#ffffff;overflow:hidden;}"
            "svg{display:block;}</style></head>"
            f"<body>{svg_content}</body></html>"
        )
        html_path.write_text(html_doc, encoding="utf-8")
        subprocess.run(
            [
                browser,
                "--headless=new",
                "--disable-gpu",
                "--hide-scrollbars",
                "--force-device-scale-factor=2",
                f"--window-size={win_w},{win_h}",
                "--virtual-time-budget=2000",
                f"--screenshot={raw_png}",
                html_path.as_uri(),
            ],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        with Image.open(raw_png) as im:
            rgb = im.convert("RGB")
            bg = Image.new("RGB", rgb.size, (255, 255, 255))
            bbox = ImageChops.difference(rgb, bg).getbbox()
            if bbox:
                crop_box = (
                    max(0, bbox[0] - pad),
                    max(0, bbox[1] - pad),
                    min(rgb.width, bbox[2] + pad),
                    min(rgb.height, bbox[3] + pad),
                )
                rgb = rgb.crop(crop_box)
            output_png.parent.mkdir(parents=True, exist_ok=True)
            rgb.save(output_png, format="PNG")


def parse_er_mmd(mmd_path: Path) -> list[tuple[str, list[tuple[str, str]]]]:
    """Парсит 2-колоночные атрибуты сущностей из 01_er_conceptual.mmd."""
    text = mmd_path.read_text(encoding="utf-8")
    entities: list[tuple[str, list[tuple[str, str]]]] = []
    cur_name: str | None = None
    cur_attrs: list[tuple[str, str]] = []
    for raw in text.splitlines():
        line = raw.strip()
        if not line or line.startswith("%%") or line.startswith("erDiagram"):
            continue
        m_open = re.match(r"^([А-Яа-яЁёA-Za-z0-9_]+)\s*\{$", line)
        if m_open:
            cur_name = m_open.group(1)
            cur_attrs = []
            continue
        if line == "}" and cur_name is not None:
            entities.append((cur_name, cur_attrs))
            cur_name = None
            cur_attrs = []
            continue
        if cur_name is not None:
            parts = line.split()
            if len(parts) != 2:
                raise ValueError(
                    f"В концептуальной диаграмме {cur_name} ожидается ровно 2 токена (тип и название), получено: {line!r}"
                )
            cur_attrs.append((parts[0], parts[1]))
    return entities


def _draw_crows_foot_marker(
    x: float, y: float, dx: float, dy: float, kind: str, stroke: str = "#5A5A6E"
) -> str:
    """Рисует маркер кардинальности Crow's Foot в точке (x, y).
    (dx, dy) — единичный вектор, направленный ОТ сущности ВДОЛЬ линии связи.
    """
    # Перпендикуляр
    px, py = -dy, dx
    out: list[str] = []
    # Защитный штрих-круг на белом фоне при необходимости
    sw = 1.6

    def line(x1: float, y1: float, x2: float, y2: float) -> str:
        return (
            f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" '
            f'stroke="{stroke}" stroke-width="{sw}" stroke-linecap="round"/>'
        )

    def circle(cx: float, cy: float, r: float = 4.6) -> str:
        return (
            f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r:.1f}" '
            f'fill="#ffffff" stroke="{stroke}" stroke-width="{sw}"/>'
        )

    if kind == "||":
        for dist in (7.0, 14.0):
            cx, cy = x + dx * dist, y + dy * dist
            out.append(line(cx - px * 6.5, cy - py * 6.5, cx + px * 6.5, cy + py * 6.5))
    elif kind == "|o":
        bx, by = x + dx * 6.5, y + dy * 6.5
        out.append(line(bx - px * 6.5, by - py * 6.5, bx + px * 6.5, by + py * 6.5))
        cx, cy = x + dx * 15.5, y + dy * 15.5
        out.append(circle(cx, cy, 4.6))
    elif kind == "|{":
        # Лапка в сторону сущности
        tip_x, tip_y = x + dx * 10.5, y + dy * 10.5
        out.append(line(tip_x, tip_y, x + px * 6.5, y + py * 6.5))
        out.append(line(tip_x, tip_y, x - px * 6.5, y - py * 6.5))
        out.append(line(tip_x, tip_y, x, y))
        bx, by = x + dx * 15.0, y + dy * 15.0
        out.append(line(bx - px * 6.5, by - py * 6.5, bx + px * 6.5, by + py * 6.5))
    elif kind == "o{":
        tip_x, tip_y = x + dx * 10.5, y + dy * 10.5
        out.append(line(tip_x, tip_y, x + px * 6.5, y + py * 6.5))
        out.append(line(tip_x, tip_y, x - px * 6.5, y - py * 6.5))
        out.append(line(tip_x, tip_y, x, y))
        cx, cy = x + dx * 17.5, y + dy * 17.5
        out.append(circle(cx, cy, 4.6))
    return "\n".join(out)


def _ortho_path(points: list[tuple[float, float]], r: float = 8.0) -> str:
    if len(points) < 2:
        return ""
    d = [f"M {points[0][0]:.1f} {points[0][1]:.1f}"]
    for i in range(1, len(points) - 1):
        p0 = points[i - 1]
        p1 = points[i]
        p2 = points[i + 1]
        v1x, v1y = p1[0] - p0[0], p1[1] - p0[1]
        v2x, v2y = p2[0] - p1[0], p2[1] - p1[1]
        l1 = (v1x * v1x + v1y * v1y) ** 0.5
        l2 = (v2x * v2x + v2y * v2y) ** 0.5
        if l1 < 1e-3 or l2 < 1e-3:
            continue
        cr = min(r, l1 / 2.0, l2 / 2.0)
        sx, sy = p1[0] - v1x / l1 * cr, p1[1] - v1y / l1 * cr
        ex, ey = p1[0] + v2x / l2 * cr, p1[1] + v2y / l2 * cr
        d.append(f"L {sx:.1f} {sy:.1f} Q {p1[0]:.1f} {p1[1]:.1f} {ex:.1f} {ey:.1f}")
    d.append(f"L {points[-1][0]:.1f} {points[-1][1]:.1f}")
    return " ".join(d)


def _unit_dir(p_from: tuple[float, float], p_to: tuple[float, float]) -> tuple[float, float]:
    vx, vy = p_to[0] - p_from[0], p_to[1] - p_from[1]
    length = (vx * vx + vy * vy) ** 0.5
    if length < 1e-6:
        return (0.0, 1.0)
    return (vx / length, vy / length)


def render_conceptual_er(mmd_path: Path, out_png: Path) -> None:
    entities = dict(parse_er_mmd(mmd_path))
    header_h = 34
    row_h = 24
    type_w = 84
    name_w_default = 166
    font = "'Liberation Sans','Segoe UI',Arial,sans-serif"

    # Индивидуальная ширина второй колонки для идеального прилегания текста
    name_widths: dict[str, int] = {
        "Роль": 168,
        "Пользователь": 162,
        "Подразделение": 168,
        "Категория_ТМЦ": 152,
        "Материал": 176,
        "Поставщик": 162,
        "Заявка_подразделения": 168,
        "Позиция_заявки": 144,
        "Заказ_поставщику": 164,
        "Позиция_заказа": 146,
        "Движение_ТМЦ": 162,
        "Фотография_ТМЦ": 156,
    }

    def box_size(ent: str) -> tuple[int, int]:
        nw = name_widths.get(ent, name_w_default)
        return type_w + nw, header_h + row_h * len(entities[ent])

    # 4-ярусная раскладка (координаты левого верхнего угла каждого блока)
    # Ярус 1: y = 30
    # Ярус 2: y = 215
    # Ярус 3: y = 485
    # Ярус 4: y = 785
    positions: dict[str, tuple[int, int]] = {
        "Роль": (582, 26),
        "Подразделение": (42, 232),
        "Пользователь": (585, 224),
        "Поставщик": (940, 212),
        "Категория_ТМЦ": (1266, 250),
        "Заявка_подразделения": (52, 496),
        "Заказ_поставщику": (650, 488),
        "Материал": (1114, 476),
        "Позиция_заявки": (32, 796),
        "Движение_ТМЦ": (468, 788),
        "Позиция_заказа": (922, 796),
        "Фотография_ТМЦ": (1274, 768),
    }

    rects: dict[str, tuple[int, int, int, int]] = {}
    for name, (x, y) in positions.items():
        w, h = box_size(name)
        rects[name] = (x, y, w, h)

    def pt_top(n: str, frac: float = 0.5) -> tuple[float, float]:
        x, y, w, h = rects[n]
        return (x + w * frac, y)

    def pt_bot(n: str, frac: float = 0.5) -> tuple[float, float]:
        x, y, w, h = rects[n]
        return (x + w * frac, y + h)

    def pt_left(n: str, frac: float = 0.5) -> tuple[float, float]:
        x, y, w, h = rects[n]
        return (x, y + h * frac)

    def pt_right(n: str, frac: float = 0.5) -> tuple[float, float]:
        x, y, w, h = rects[n]
        return (x + w, y + h * frac)

    # 17 связей: (src_marker, dst_marker, polyline_points, label, label_xy)
    relations: list[tuple[str, str, list[tuple[float, float]], str, tuple[float, float]]] = [
        # 1. Роль -> Пользователь
        ("||", "o{", [pt_bot("Роль", 0.5), pt_top("Пользователь", 0.5)], "назначается", (708, 178)),
        # 2. Подразделение -> Заявка_подразделения
        ("||", "o{", [pt_bot("Подразделение", 0.36), (132.7, 420), (132.7, 496)], "формирует", (133, 425)),
        # 3. Пользователь -> Заявка_подразделения
        ("||", "o{", [pt_left("Пользователь", 0.62), (242, rects["Пользователь"][1] + rects["Пользователь"][3] * 0.62), (242, 496)], "оформляет", (242, 425)),
        # 4. Подразделение -> Движение_ТМЦ (через чистый коридор x = 398)
        ("|o", "o{", [pt_right("Подразделение", 0.80), (398, rects["Подразделение"][1] + rects["Подразделение"][3] * 0.80), (398, 728), (500, 728), (500, 788)], "получатель расхода", (398, 560)),
        # 5. Пользователь -> Движение_ТМЦ (вертикальный канал x = 592, огибая Заказ слева!)
        ("||", "o{", [pt_bot("Пользователь", 0.08), (rects["Пользователь"][0] + rects["Пользователь"][2] * 0.08, 430), (548, 430), (548, 788)], "регистрирует", (548, 595)),
        # 6. Пользователь -> Заказ_поставщику
        ("||", "o{", [pt_bot("Пользователь", 0.58), (rects["Пользователь"][0] + rects["Пользователь"][2] * 0.58, 430), (748, 430), (748, 488)], "ведёт", (748, 430)),
        # 7. Поставщик -> Заказ_поставщику
        ("||", "o{", [pt_bot("Поставщик", 0.25), (rects["Поставщик"][0] + rects["Поставщик"][2] * 0.25, 430), (812, 430), (812, 488)], "выполняет", (920, 426)),
        # 8. Пользователь -> Фотография_ТМЦ (верхний-правый обходной коридор над Материалом, x = 1528)
        ("|o", "o{", [pt_bot("Пользователь", 0.86), (rects["Пользователь"][0] + rects["Пользователь"][2] * 0.86, 400), (1522, 400), (1522, 718), (1440, 718), (1440, 768)], "загружает", (1470, 400)),
        # 9. Категория_ТМЦ -> Материал
        ("||", "o{", [pt_bot("Категория_ТМЦ", 0.5), (rects["Категория_ТМЦ"][0] + rects["Категория_ТМЦ"][2] * 0.5, 438), (1244, 438), (1244, 476)], "классифицирует", (1244, 438)),
        # 10. Заявка_подразделения -> Позиция_заявки
        ("||", "|{", [pt_bot("Заявка_подразделения", 0.30), (rects["Заявка_подразделения"][0] + rects["Заявка_подразделения"][2] * 0.30, 796)], "содержит", (126, 735)),
        # 11. Заявка_подразделения -> Движение_ТМЦ
        ("|o", "o{", [pt_bot("Заявка_подразделения", 0.80), (rects["Заявка_подразделения"][0] + rects["Заявка_подразделения"][2] * 0.80, 712), (460, 712), (460, 750), (528, 750), (528, 788)], "основание выдачи", (366, 712)),
        # 12. Заказ_поставщику -> Движение_ТМЦ
        ("|o", "o{", [pt_bot("Заказ_поставщику", 0.25), (rects["Заказ_поставщику"][0] + rects["Заказ_поставщику"][2] * 0.25, 728), (642, 728), (642, 788)], "основание прихода", (682, 728)),
        # 13. Заказ_поставщику -> Позиция_заказа
        ("||", "|{", [pt_bot("Заказ_поставщику", 0.78), (rects["Заказ_поставщику"][0] + rects["Заказ_поставщику"][2] * 0.78, 704), (998, 704), (998, 796)], "содержит", (998, 745)),
        # 14. Материал -> Позиция_заявки (длинный нижний канал под заявками, y = 690)
        ("||", "o{", [pt_bot("Материал", 0.14), (rects["Материал"][0] + rects["Материал"][2] * 0.14, 688), (218, 688), (218, 796)], "включается в", (218, 738)),
        # 15. Материал -> Движение_ТМЦ (y = 708 -> x = 678 -> y = 788)
        ("||", "o{", [pt_bot("Материал", 0.34), (rects["Материал"][0] + rects["Материал"][2] * 0.34, 708), (1120, 708), (1120, 754), (678, 754), (678, 788)], "учитывается в", (830, 754)),
        # 16. Материал -> Позиция_заказа
        ("||", "o{", [pt_bot("Материал", 0.56), (rects["Материал"][0] + rects["Материал"][2] * 0.56, 728), (1088, 728), (1088, 796)], "закупается в", (1126, 762)),
        # 17. Материал -> Фотография_ТМЦ
        ("||", "o{", [pt_bot("Материал", 0.80), (rects["Материал"][0] + rects["Материал"][2] * 0.80, 728), (1362, 728), (1362, 768)], "иллюстрируется", (1345, 726)),
    ]

    # Перерасчитаем аккуратно координаты, чтобы НИ ОДНА линия не пересекала чужую таблицу и не слипалась
    r_role = rects["Роль"]
    r_dept = rects["Подразделение"]
    r_user = rects["Пользователь"]
    r_supp = rects["Поставщик"]
    r_cat = rects["Категория_ТМЦ"]
    r_req = rects["Заявка_подразделения"]
    r_ord = rects["Заказ_поставщику"]
    r_mat = rects["Материал"]
    r_ri = rects["Позиция_заявки"]
    r_mov = rects["Движение_ТМЦ"]
    r_oi = rects["Позиция_заказа"]
    r_ph = rects["Фотография_ТМЦ"]

    # Подстроим x/y связей на основе точных граней блоков
    rel_clean: list[tuple[str, str, list[tuple[float, float]], str, tuple[float, float]]] = [
        # 1. Роль -> Пользователь
        ("||", "o{", [(r_role[0] + r_role[2] / 2, r_role[1] + r_role[3]), (r_user[0] + r_user[2] / 2, r_user[1])],
         "назначается", (r_role[0] + r_role[2] / 2, (r_role[1] + r_role[3] + r_user[1]) / 2)),
        # 2. Подразделение -> Заявка_подразделения
        ("||", "o{", [(r_dept[0] + 84, r_dept[1] + r_dept[3]), (r_dept[0] + 84, r_req[1])],
         "формирует", (r_dept[0] + 84, 412)),
        # 3. Пользователь -> Заявка_подразделения
        ("||", "o{", [(r_user[0], r_user[1] + 92), (r_req[0] + 188, r_user[1] + 92), (r_req[0] + 188, r_req[1])],
         "оформляет", (r_req[0] + 188, 412)),
        # 4. Подразделение -> Движение_ТМЦ (через чистый коридор x = 396)
        ("|o", "o{", [(r_dept[0] + r_dept[2], r_dept[1] + r_dept[3] - 26), (396, r_dept[1] + r_dept[3] - 26), (396, 756), (r_mov[0] + 36, 756), (r_mov[0] + 36, r_mov[1])],
         "получатель расхода", (396, 558)),
        # 5. Пользователь -> Движение_ТМЦ (вертикальный канал x = 552)
        ("||", "o{", [(r_user[0] + 24, r_user[1] + r_user[3]), (r_user[0] + 24, 434), (552, 434), (552, r_mov[1])],
         "регистрирует", (552, 592)),
        # 6. Пользователь -> Заказ_поставщику
        ("||", "o{", [(r_user[0] + 148, r_user[1] + r_user[3]), (r_user[0] + 148, r_ord[1])],
         "ведёт", (r_user[0] + 148, 424)),
        # 7. Поставщик -> Заказ_поставщику
        ("||", "o{", [(r_supp[0] + 64, r_supp[1] + r_supp[3]), (r_supp[0] + 64, 434), (r_ord[0] + 180, 434), (r_ord[0] + 180, r_ord[1])],
         "выполняет", (r_supp[0] + 64, 404)),
        # 8. Пользователь -> Фотография_ТМЦ (правый внешний коридор x = 1528)
        ("|o", "o{", [(r_user[0] + r_user[2], r_user[1] + 114), (888, r_user[1] + 114), (888, 398), (1528, 398), (1528, 728), (r_ph[0] + r_ph[2] - 40, 728), (r_ph[0] + r_ph[2] - 40, r_ph[1])],
         "загружает", (1460, 398)),
        # 9. Категория_ТМЦ -> Материал
        ("||", "o{", [(r_cat[0] + r_cat[2] / 2, r_cat[1] + r_cat[3]), (r_cat[0] + r_cat[2] / 2, 434), (r_mat[0] + 188, 434), (r_mat[0] + 188, r_mat[1])],
         "классифицирует", (r_cat[0] + r_cat[2] / 2, 434)),
        # 10. Заявка_подразделения -> Позиция_заявки
        ("||", "|{", [(r_req[0] + 64, r_req[1] + r_req[3]), (r_req[0] + 64, r_ri[1])],
         "содержит", (r_req[0] + 64, 728)),
        # 11. Заявка_подразделения -> Движение_ТМЦ
        ("|o", "o{", [(r_req[0] + 196, r_req[1] + r_req[3]), (r_req[0] + 196, 726), (r_mov[0] + 116, 726), (r_mov[0] + 116, r_mov[1])],
         "основание выдачи", (310, 726)),
        # 12. Заказ_поставщику -> Движение_ТМЦ
        ("|o", "o{", [(r_ord[0] + 68, r_ord[1] + r_ord[3]), (r_ord[0] + 68, 738), (r_mov[0] + 192, 738), (r_mov[0] + 192, r_mov[1])],
         "основание прихода", (726, 738)),
        # 13. Заказ_поставщику -> Позиция_заказа
        ("||", "|{", [(r_ord[0] + 194, r_ord[1] + r_ord[3]), (r_ord[0] + 194, 712), (r_oi[0] + 68, 712), (r_oi[0] + 68, r_oi[1])],
         "содержит", (940, 712)),
        # 14. Материал -> Позиция_заявки (горизонтальный коридор y = 696, без пересечения с Заказом)
        ("||", "o{", [(r_mat[0] + 34, r_mat[1] + r_mat[3]), (r_mat[0] + 34, 696), (r_ri[0] + 178, 696), (r_ri[0] + 178, r_ri[1])],
         "включается в", (210, 696)),
        # 15. Материал -> Движение_ТМЦ (горизонтальный коридор y = 762 под Заказом)
        ("||", "o{", [(r_mat[0] + 84, r_mat[1] + r_mat[3]), (r_mat[0] + 84, 762), (r_mov[0] + r_mov[2] - 18, 762), (r_mov[0] + r_mov[2] - 18, r_mov[1])],
         "учитывается в", (846, 762)),
        # 16. Материал -> Позиция_заказа
        ("||", "o{", [(r_mat[0] + 144, r_mat[1] + r_mat[3]), (r_mat[0] + 144, 716), (r_oi[0] + 168, 716), (r_oi[0] + 168, r_oi[1])],
         "закупается в", (1126, 738)),
        # 17. Материал -> Фотография_ТМЦ
        ("||", "o{", [(r_mat[0] + 216, r_mat[1] + r_mat[3]), (r_mat[0] + 216, 728), (r_ph[0] + 72, 728), (r_ph[0] + 72, r_ph[1])],
         "иллюстрируется", (1346, 728)),
    ]

    canvas_w = 1575
    canvas_h = 1005
    parts: list[str] = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{canvas_w}" height="{canvas_h}" viewBox="0 0 {canvas_w} {canvas_h}">',
        f'<rect width="{canvas_w}" height="{canvas_h}" fill="#ffffff"/>',
        f'<style>text{{font-family:{font};}}</style>',
    ]

    # 1) Линии связей + маркеры кардинальности
    for m_src, m_dst, pts, _label, _lxy in rel_clean:
        d_str = _ortho_path(pts, r=7.0)
        parts.append(f'<path d="{d_str}" fill="none" stroke="#5A5A6E" stroke-width="1.4"/>')
        dx1, dy1 = _unit_dir(pts[0], pts[1])
        dx2, dy2 = _unit_dir(pts[-1], pts[-2])
        parts.append(_draw_crows_foot_marker(pts[0][0], pts[0][1], dx1, dy1, m_src))
        parts.append(_draw_crows_foot_marker(pts[-1][0], pts[-1][1], dx2, dy2, m_dst))

    # 2) Блоки сущностей (СТРОГО 2 столбца на строку: тип данных | название поля)
    for name, (x, y, w, h) in rects.items():
        attrs = entities[name]
        # Лёгкая тень для чёткости
        parts.append(f'<rect x="{x + 2}" y="{y + 2}" width="{w}" height="{h}" rx="2" fill="#e5e7eb" opacity="0.6"/>')
        # Фон таблицы
        parts.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#ffffff" stroke="#8C74C8" stroke-width="1.35"/>')
        # Шапка
        parts.append(f'<rect x="{x}" y="{y}" width="{w}" height="{header_h}" fill="#ECECFF" stroke="#8C74C8" stroke-width="1.35"/>')
        parts.append(
            f'<text x="{x + w / 2:.1f}" y="{y + header_h / 2 + 5:.1f}" text-anchor="middle" '
            f'font-size="13.5" font-weight="600" fill="#1F2328">{html.escape(name)}</text>'
        )
        # Строки атрибутов — ровно 2 столбца: тип | название поля
        for idx, (attr_type, attr_name) in enumerate(attrs):
            ry = y + header_h + idx * row_h
            bg_fill = "#FFFFFF" if idx % 2 == 0 else "#F4F4FF"
            parts.append(
                f'<rect x="{x}" y="{ry}" width="{type_w}" height="{row_h}" fill="{bg_fill}" stroke="#A593D6" stroke-width="0.9"/>'
            )
            parts.append(
                f'<rect x="{x + type_w}" y="{ry}" width="{w - type_w}" height="{row_h}" fill="{bg_fill}" stroke="#A593D6" stroke-width="0.9"/>'
            )
            parts.append(
                f'<text x="{x + 9}" y="{ry + row_h / 2 + 4.2:.1f}" text-anchor="start" '
                f'font-size="12.0" fill="#333333">{html.escape(attr_type)}</text>'
            )
            parts.append(
                f'<text x="{x + type_w + 10}" y="{ry + row_h / 2 + 4.2:.1f}" text-anchor="start" '
                f'font-size="12.0" fill="#1F2328">{html.escape(attr_name)}</text>'
            )
        # Внешняя чёткая рамка поверх ячеек
        parts.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="none" stroke="#8C74C8" stroke-width="1.4"/>')

    # 3) Подписи связей поверх линий с чистой белой подложкой
    for _m_src, _m_dst, _pts, label, (lx, ly) in rel_clean:
        lw = max(len(label) * 6.8 + 12, 46)
        lh = 18
        parts.append(
            f'<rect x="{lx - lw / 2:.1f}" y="{ly - lh / 2:.1f}" width="{lw:.1f}" height="{lh}" rx="2" fill="#F8F9F2" stroke="#E0E4D0" stroke-width="0.6"/>'
        )
        parts.append(
            f'<text x="{lx:.1f}" y="{ly + 4.0:.1f}" text-anchor="middle" '
            f'font-size="11.5" fill="#2B2E34">{html.escape(label)}</text>'
        )

    parts.append("</svg>")
    svg_str = "\n".join(parts)
    render_svg_to_png(svg_str, out_png, win_w=canvas_w + 40, win_h=canvas_h + 40, pad=18)


def _draw_actor(cx: float, cy: float, label_lines: list[str], font: str) -> str:
    """Рисует UML-актора (стиль awesome/человечек PlantUML)."""
    out = [
        f'<g stroke="#181818" stroke-width="1.6" fill="#F1F1F1">',
        f'<circle cx="{cx:.1f}" cy="{cy - 22:.1f}" r="11.5"/>',
        f'<path d="M {cx - 21:.1f} {cy + 20:.1f} C {cx - 21:.1f} {cy - 7:.1f}, {cx + 21:.1f} {cy - 7:.1f}, {cx + 21:.1f} {cy + 20:.1f} Z"/>',
        f'</g>',
    ]
    ty = cy + 38
    for line in label_lines:
        out.append(
            f'<text x="{cx:.1f}" y="{ty:.1f}" text-anchor="middle" font-family="{font}" '
            f'font-size="13.5" font-weight="500" fill="#181818">{html.escape(line)}</text>'
        )
        ty += 16
    return "\n".join(out)


def _draw_usecase(cx: float, cy: float, rx: float, ry: float, lines: list[str], font: str) -> str:
    out = [
        f'<ellipse cx="{cx:.1f}" cy="{cy:.1f}" rx="{rx:.1f}" ry="{ry:.1f}" '
        f'fill="#F1F1F1" stroke="#181818" stroke-width="1.3"/>'
    ]
    line_h = 15.0
    start_y = cy - (len(lines) - 1) * line_h / 2.0 + 4.3
    for i, line in enumerate(lines):
        out.append(
            f'<text x="{cx:.1f}" y="{start_y + i * line_h:.1f}" text-anchor="middle" '
            f'font-family="{font}" font-size="12.2" fill="#181818">{html.escape(line)}</text>'
        )
    return "\n".join(out)


def _ellipse_edge(cx: float, cy: float, rx: float, ry: float, tx: float, ty: float) -> tuple[float, float]:
    vx, vy = tx - cx, ty - cy
    denom = ((vx / rx) ** 2 + (vy / ry) ** 2) ** 0.5
    if denom < 1e-6:
        return (cx, cy)
    return (cx + vx / denom, cy + vy / denom)


def _open_arrow_head(tx: float, ty: float, fx: float, fy: float, size: float = 10.0) -> str:
    dx, dy = _unit_dir((tx, ty), (fx, fy))
    px, py = -dy, dx
    p1 = (tx + dx * size + px * size * 0.48, ty + dy * size + py * size * 0.48)
    p2 = (tx + dx * size - px * size * 0.48, ty + dy * size - py * size * 0.48)
    return (
        f'<polyline points="{p1[0]:.1f},{p1[1]:.1f} {tx:.1f},{ty:.1f} {p2[0]:.1f},{p2[1]:.1f}" '
        f'fill="none" stroke="#181818" stroke-width="1.35" stroke-linejoin="round"/>'
    )


def _generalization_head(tx: float, ty: float, fx: float, fy: float, size: float = 13.0) -> str:
    dx, dy = _unit_dir((tx, ty), (fx, fy))
    px, py = -dy, dx
    p1 = (tx + dx * size + px * size * 0.56, ty + dy * size + py * size * 0.56)
    p2 = (tx + dx * size - px * size * 0.56, ty + dy * size - py * size * 0.56)
    return (
        f'<polygon points="{tx:.1f},{ty:.1f} {p1[0]:.1f},{p1[1]:.1f} {p2[0]:.1f},{p2[1]:.1f}" '
        f'fill="#ffffff" stroke="#181818" stroke-width="1.4" stroke-linejoin="round"/>'
    )


def render_use_case(out_png: Path) -> None:
    """Рендерит обновлённую UML-диаграмму прецедентов (05_use_case.png):
    - слева: Кладовщик (вверху) и Менеджер по снабжению (внизу);
    - справа: Администратор;
    - внутри системы 3 типа связей UML 2.5: <<include>>, <<extend>>, обобщение (--|>).
    """
    font = "'Liberation Sans','Segoe UI',Arial,sans-serif"
    canvas_w = 1380
    canvas_h = 1120

    # Граница системы
    bx, by, bw, bh = 188, 28, 998, 1062

    # Акторы: (cx, cy, label_lines)
    actors = {
        "Storekeeper": (88, 272, ["Кладовщик"]),
        "Manager": (88, 768, ["Менеджер", "по снабжению"]),
        "Admin": (1292, 540, ["Администратор"]),
    }

    # Прецеденты: id -> (cx, cy, rx, ry, lines)
    # Колонка базовых прецедентов (x = 426) для чистых подходов слева,
    # колонка <<include>> / <<extend>> / обобщения (x = 918) + эксклюзивные админские (x = 918)
    ucs: dict[str, tuple[float, float, float, float, list[str]]] = {
        # Складские (только Кладовщик + Администратор)
        "UC_Receive": (420, 126, 148, 34, ["Приёмка поставки", "по заказу"]),
        "UC_Issue": (420, 224, 148, 34, ["Выдача ТМЦ", "по заявке"]),
        # Общие для всех трёх ролей
        "UC_Movements": (420, 326, 154, 34, ["Работа с журналом", "движения ТМЦ"]),
        "UC_Auth": (420, 428, 148, 32, ["Авторизация", "в системе"]),
        "UC_Reports": (420, 526, 156, 34, ["Формирование", "аналитических отчётов"]),
        "UC_ViewStock": (420, 626, 158, 34, ["Просмотр номенклатуры", "и остатков ТМЦ"]),
        # Закупочно-аналитические (Менеджер + Администратор)
        "UC_Requests": (420, 728, 166, 36, ["Оформление и согласование", "заявок подразделений"]),
        "UC_Orders": (420, 828, 154, 34, ["Формирование заказов", "поставщикам"]),
        "UC_Catalogs": (420, 926, 166, 36, ["Ведение справочников", "(ТМЦ, поставщики, цеха)"]),
        "UC_Charts": (420, 1024, 166, 36, ["Построение графиков", "(с экспортом PNG)"]),
        # Вторая колонка: включаемые / расширяющие / специализированные + эксклюзивные для Администратора
        "UC_RecordMove": (922, 175, 164, 36, ["Регистрация движения ТМЦ", "и пересчёт остатка"]),
        "UC_Invoice": (922, 326, 166, 36, ["Печать первичных накладных", "(HTML / PDF)"]),
        "UC_DbConfig": (922, 428, 160, 34, ["Настройка параметров", "подключения к БД"]),
        "UC_ExportReports": (922, 526, 156, 34, ["Экспорт отчётов", "в HTML и CSV"]),
        "UC_Photos": (922, 626, 166, 36, ["Управление галереей фото", "и импорт по артикулу"]),
        "UC_DeficitOrder": (922, 828, 164, 36, ["Автоформирование заказа", "по дефициту"]),
        "UC_Users": (922, 942, 158, 34, ["Управление пользователями", "и ролями"]),
        "UC_Backup": (922, 1030, 158, 34, ["Резервное копирование БД", "(SQL-дамп)"]),
    }

    parts: list[str] = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{canvas_w}" height="{canvas_h}" viewBox="0 0 {canvas_w} {canvas_h}">',
        f'<rect width="{canvas_w}" height="{canvas_h}" fill="#ffffff"/>',
        f'<style>text{{font-family:{font};}}</style>',
        # Рамка системы
        f'<rect x="{bx}" y="{by}" width="{bw}" height="{bh}" rx="3" fill="#ffffff" stroke="#181818" stroke-width="1.6"/>',
        f'<text x="{bx + bw / 2:.1f}" y="{by + 24:.1f}" text-anchor="middle" font-size="14.5" font-weight="700" fill="#181818">ИС «Отдел снабжения»</text>',
        # Подзаголовок колонки справа для чистоты восприятия? Не нужно, чтобы не перегружать
    ]

    # Вспомогательные функции линий ассоциаций
    def draw_assoc(actor_key: str, uc_key: str, side: str) -> None:
        ax, ay, _ = actors[actor_key]
        cx, cy, rx, ry, _ = ucs[uc_key]
        if side == "left":
            sx, sy = ax + 24, ay - 2
            tx, ty = _ellipse_edge(cx, cy, rx, ry, sx, sy)
            # Для актора слева подходим чистой линией к левой грани эллипса
            parts.append(f'<line x1="{sx:.1f}" y1="{sy:.1f}" x2="{tx:.1f}" y2="{ty:.1f}" stroke="#2A2E35" stroke-width="1.15"/>')
        else:
            sx, sy = ax - 24, ay - 2
            # Чтобы линии от Администратора справа НЕ пересекали эллипсы второй колонки,
            # к базовым прецедентам первой колонки подводим их через чистые горизонтальные шины в зазорах между эллипсами!
            if cx < 650:
                bus_y_map = {
                    "UC_Receive": 126,
                    "UC_Issue": 224,
                    "UC_Movements": 276,
                    "UC_Auth": 380,
                    "UC_Reports": 478,
                    "UC_ViewStock": 576,
                    "UC_Requests": 728,
                    "UC_Orders": 780,
                    "UC_Catalogs": 886,
                    "UC_Charts": 988,
                }
                gap_y = bus_y_map[uc_key]
                # Маршрут: от Администратора -> x=1138 (правый чистый канал внутри рамки) -> y=gap_y -> x=696 -> край эллипса
                # Для прямых (без эллипса напротив): UC_Receive, UC_Issue, UC_Requests
                if uc_key in ("UC_Receive", "UC_Issue", "UC_Requests"):
                    ex = cx + rx
                    p_list = [(sx, sy), (1142, gap_y), (ex, cy)]
                else:
                    # Проходим через чистый межстрочный коридор над/под правым эллипсом
                    ex, ey = _ellipse_edge(cx, cy, rx, ry, cx + rx + 120, gap_y)
                    p_list = [(sx, sy), (1142, gap_y), (674, gap_y), (ex, ey)]
                d_str = _ortho_path(p_list, r=8.0) if uc_key not in ("UC_Receive", "UC_Issue", "UC_Requests") else (
                    f"M {p_list[0][0]:.1f} {p_list[0][1]:.1f} L {p_list[1][0]:.1f} {p_list[1][1]:.1f} L {p_list[2][0]:.1f} {p_list[2][1]:.1f}"
                )
                parts.append(f'<path d="{d_str}" fill="none" stroke="#364152" stroke-width="1.15"/>')
            else:
                tx, ty = _ellipse_edge(cx, cy, rx, ry, sx, sy)
                parts.append(f'<line x1="{sx:.1f}" y1="{sy:.1f}" x2="{tx:.1f}" y2="{ty:.1f}" stroke="#2A2E35" stroke-width="1.2"/>')

    # Скорректируем Y у UC_Receive / UC_Issue для идеально прямой разводки без наезда на UC_RecordMove
    # UC_RecordMove расположен на y=175 (rx=164, ry=36 -> занимаемая зона y=139..211), поэтому:
    # - шина UC_Receive проходит по y=102 (выше UC_RecordMove!)
    # - шина UC_Issue проходит по y=244 (ниже UC_RecordMove!)
    # Перерисуем draw_assoc с обновлёнными чистыми коридорами!
    parts = parts[:4]  # оставим svg, фон, style, рамку + добавим заголовок обратно
    parts.append(f'<text x="{bx + bw / 2:.1f}" y="{by + 25:.1f}" text-anchor="middle" font-size="14.5" font-weight="700" fill="#181818">ИС «Отдел снабжения»</text>')

    gap_y_map = {
        "UC_Receive": 96,
        "UC_Issue": 250,
        "UC_Movements": 278,
        "UC_Auth": 380,
        "UC_Reports": 478,
        "UC_ViewStock": 576,
        "UC_Requests": 728,
        "UC_Orders": 776,
        "UC_Catalogs": 886,
        "UC_Charts": 986,
    }

    # 1) Ассоциации левых акторов (прямые линии без пересечения рамки сверху/снизу)
    left_assocs = {
        "Storekeeper": ["UC_Receive", "UC_Issue", "UC_Movements", "UC_Auth", "UC_Reports", "UC_ViewStock"],
        "Manager": ["UC_Movements", "UC_Auth", "UC_Reports", "UC_ViewStock", "UC_Requests", "UC_Orders", "UC_Catalogs", "UC_Charts"],
    }
    for actor_key, uc_list in left_assocs.items():
        ax, ay, _ = actors[actor_key]
        sx, sy = ax + 24, ay
        for uk in uc_list:
            cx, cy, rx, ry, _ = ucs[uk]
            tx, ty = _ellipse_edge(cx, cy, rx, ry, sx, sy)
            parts.append(f'<line x1="{sx:.1f}" y1="{sy:.1f}" x2="{tx:.1f}" y2="{ty:.1f}" stroke="#2A2E35" stroke-width="1.15"/>')

    # 2) Ассоциации правого актора (Администратор) — строго справа, через межстрочные коридоры
    # (не пересекаем текст подписи «Администратор» и не проходим сквозь чужие эллипсы!)
    ax_adm, ay_adm, _ = actors["Admin"]
    sx_adm, sy_adm = ax_adm - 26, ay_adm - 2
    admin_direct = ["UC_Users", "UC_Backup"]
    admin_base = ["UC_Receive", "UC_Issue", "UC_Movements", "UC_Auth", "UC_Reports", "UC_ViewStock", "UC_Requests", "UC_Orders", "UC_Catalogs", "UC_Charts"]
    # Отводим линии к UC_Users и UC_Backup через правый внутренний канал x=1166 (огибая подпись актора и чужие эллипсы)
    for uk in admin_direct:
        cx, cy, rx, ry, _ = ucs[uk]
        ex, ey = cx + rx, cy
        d_str = _ortho_path([(sx_adm, sy_adm), (1166, sy_adm), (1166, cy), (ex, ey)], r=10.0)
        parts.append(f'<path d="{d_str}" fill="none" stroke="#1F2937" stroke-width="1.25"/>')

    # Выводим линии от Администратора к базовым прецедентам по вертикальному правому коллектору (x=1166)
    for uk in admin_base:
        cx, cy, rx, ry, _ = ucs[uk]
        gy = gap_y_map[uk]
        if uk == "UC_Requests":
            # Напротив UC_Requests вообще нет эллипса! Прямой горизонтальный вход в правую грань
            ex, ey = cx + rx, cy
            d_str = _ortho_path([(sx_adm, sy_adm), (1166, sy_adm), (1166, gy), (ex, ey)], r=10.0)
        else:
            ex, ey = _ellipse_edge(cx, cy, rx, ry, cx + rx + 110, gy)
            d_str = _ortho_path([(sx_adm, sy_adm), (1166, sy_adm), (1166, gy), (696, gy), (ex, ey)], r=10.0)
        parts.append(f'<path d="{d_str}" fill="none" stroke="#475569" stroke-width="1.1"/>')

    # 3) Логические связи между прецедентами (UML 2.5): <<include>>, <<extend>>, --|>
    def draw_dashed_rel(from_id: str, to_id: str, stereotype: str, lx_bias: float = 0.0, ly_bias: float = -8.0) -> None:
        fcx, fcy, frx, fry, _ = ucs[from_id]
        tcx, tcy, trx, try_, _ = ucs[to_id]
        p1 = _ellipse_edge(fcx, fcy, frx, fry, tcx, tcy)
        p2 = _ellipse_edge(tcx, tcy, trx, try_, fcx, fcy)
        parts.append(
            f'<line x1="{p1[0]:.1f}" y1="{p1[1]:.1f}" x2="{p2[0]:.1f}" y2="{p2[1]:.1f}" '
            f'stroke="#181818" stroke-width="1.35" stroke-dasharray="6,4"/>'
        )
        parts.append(_open_arrow_head(p2[0], p2[1], p1[0], p1[1], size=10.5))
        mx = (p1[0] + p2[0]) / 2.0 + lx_bias
        my = (p1[1] + p2[1]) / 2.0 + ly_bias
        tw = len(stereotype) * 6.9 + 10
        parts.append(f'<rect x="{mx - tw / 2:.1f}" y="{my - 11:.1f}" width="{tw:.1f}" height="16" rx="2" fill="#ffffff"/>')
        parts.append(
            f'<text x="{mx:.1f}" y="{my + 1.5:.1f}" text-anchor="middle" font-size="11.6" font-style="italic" fill="#181818">{html.escape(stereotype)}</text>'
        )

    def draw_gen_rel(child_id: str, parent_id: str) -> None:
        fcx, fcy, frx, fry, _ = ucs[child_id]
        tcx, tcy, trx, try_, _ = ucs[parent_id]
        p1 = _ellipse_edge(fcx, fcy, frx, fry, tcx, tcy)
        p2 = _ellipse_edge(tcx, tcy, trx, try_, fcx, fcy)
        parts.append(f'<line x1="{p1[0]:.1f}" y1="{p1[1]:.1f}" x2="{p2[0]:.1f}" y2="{p2[1]:.1f}" stroke="#181818" stroke-width="1.4"/>')
        parts.append(_generalization_head(p2[0], p2[1], p1[0], p1[1], size=14.0))

    # <<include>> (стрелка ОТ базового К обязательному включаемому)
    draw_dashed_rel("UC_Receive", "UC_RecordMove", "«include»", lx_bias=-6, ly_bias=-8)
    draw_dashed_rel("UC_Issue", "UC_RecordMove", "«include»", lx_bias=-6, ly_bias=16)

    # <<extend>> (стрелка ОТ расширяющего К базовому)
    draw_dashed_rel("UC_Invoice", "UC_Movements", "«extend»", lx_bias=0, ly_bias=-8)
    draw_dashed_rel("UC_DbConfig", "UC_Auth", "«extend»", lx_bias=0, ly_bias=-8)
    draw_dashed_rel("UC_ExportReports", "UC_Reports", "«extend»", lx_bias=0, ly_bias=-8)
    draw_dashed_rel("UC_Photos", "UC_ViewStock", "«extend»", lx_bias=0, ly_bias=-8)

    # Обобщение / специализация (--|>, пустой треугольник у родителя UC_Orders)
    draw_gen_rel("UC_DeficitOrder", "UC_Orders")

    # 4) Эллипсы прецедентов (поверх линий!)
    for _uid, (cx, cy, rx, ry, lines) in ucs.items():
        parts.append(_draw_usecase(cx, cy, rx, ry, lines, font))

    # 5) Акторы
    for _akey, (cx, cy, llines) in actors.items():
        parts.append(_draw_actor(cx, cy, llines, font))

    # 6) Компактная легенда связей в нижней части рамки слева (под UC_Charts пустого места нет, вынесем под рамку по центру!)
    leg_y = by + bh + 18
    canvas_h_full = leg_y + 28
    parts[0] = f'<svg xmlns="http://www.w3.org/2000/svg" width="{canvas_w}" height="{canvas_h_full}" viewBox="0 0 {canvas_w} {canvas_h_full}">'
    parts[1] = f'<rect width="{canvas_w}" height="{canvas_h_full}" fill="#ffffff"/>'
    # Легенда
    lx = 260
    parts.append(f'<line x1="{lx}" y1="{leg_y}" x2="{lx + 42}" y2="{leg_y}" stroke="#2A2E35" stroke-width="1.2"/>')
    parts.append(f'<text x="{lx + 50}" y="{leg_y + 4}" font-size="11.5" fill="#334155">Ассоциация (доступ роли)</text>')

    lx2 = 490
    parts.append(f'<line x1="{lx2}" y1="{leg_y}" x2="{lx2 + 44}" y2="{leg_y}" stroke="#181818" stroke-width="1.35" stroke-dasharray="6,4"/>')
    parts.append(_open_arrow_head(lx2 + 44, leg_y, lx2, leg_y, size=9))
    parts.append(f'<text x="{lx2 + 52}" y="{leg_y + 4}" font-size="11.5" fill="#334155">«include» — обязательное включение</text>')

    lx3 = 768
    parts.append(f'<line x1="{lx3}" y1="{leg_y}" x2="{lx3 + 44}" y2="{leg_y}" stroke="#181818" stroke-width="1.35" stroke-dasharray="6,4"/>')
    parts.append(_open_arrow_head(lx3 + 44, leg_y, lx3, leg_y, size=9))
    parts.append(f'<text x="{lx3 + 52}" y="{leg_y + 4}" font-size="11.5" fill="#334155">«extend» — расширение</text>')

    lx4 = 980
    parts.append(f'<line x1="{lx4}" y1="{leg_y}" x2="{lx4 + 44}" y2="{leg_y}" stroke="#181818" stroke-width="1.4"/>')
    parts.append(_generalization_head(lx4 + 44, leg_y, lx4, leg_y, size=12))
    parts.append(f'<text x="{lx4 + 52}" y="{leg_y + 4}" font-size="11.5" fill="#334155">Обобщение (специализация)</text>')

    parts.append("</svg>")
    svg_str = "\n".join(parts)
    render_svg_to_png(svg_str, out_png, win_w=canvas_w + 40, win_h=canvas_h_full + 40, pad=18)


if __name__ == "__main__":
    repo = Path(__file__).resolve().parent.parent
    render_conceptual_er(repo / "diagrams/src/01_er_conceptual.mmd", repo / "diagrams/img/01_er_conceptual.png")
    print("[OK] 01_er_conceptual.png")
    render_use_case(repo / "diagrams/img/05_use_case.png")
    print("[OK] 05_use_case.png")
