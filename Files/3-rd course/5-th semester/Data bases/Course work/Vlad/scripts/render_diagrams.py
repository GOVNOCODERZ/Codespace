#!/usr/bin/env python3
"""Рендеринг диаграмм Mermaid (.mmd) и PlantUML (.puml) в PNG через Kroki API."""

from __future__ import annotations

import argparse
import base64
import sys
import urllib.error
import urllib.request
import zlib
from pathlib import Path

KROKI_BASE_URL = "https://kroki.io"
EXTENSION_TO_TYPE = {
    ".mmd": "mermaid",
    ".puml": "plantuml",
}
PROTECTED_FILES = {"03_physical_model.png"}


def encode_kroki_payload(source: str) -> str:
    """Сжимает исходный текст диаграммы (zlib) и кодирует в URL-safe Base64."""
    compressed = zlib.compress(source.encode("utf-8"), level=9)
    return base64.urlsafe_b64encode(compressed).decode("ascii")


def render_diagram(source_path: Path, output_path: Path, timeout: int = 30) -> None:
    """Отправляет исходник диаграммы в Kroki и сохраняет полученный PNG."""
    diagram_type = EXTENSION_TO_TYPE[source_path.suffix.lower()]
    source_text = source_path.read_text(encoding="utf-8")
    encoded = encode_kroki_payload(source_text)
    url = f"{KROKI_BASE_URL}/{diagram_type}/png/{encoded}"

    request = urllib.request.Request(
        url,
        headers={"User-Agent": "SupplyDepartment-DiagramRenderer/1.0"},
        method="GET",
    )

    with urllib.request.urlopen(request, timeout=timeout) as response:
        png_bytes = response.read()

    if not png_bytes.startswith(b"\x89PNG\r\n\x1a\n"):
        raise RuntimeError(f"Ответ Kroki для {source_path.name} не является корректным PNG")

    output_path.write_bytes(png_bytes)


def main() -> int:
    parser = argparse.ArgumentParser(description="Рендер .mmd и .puml диаграмм в PNG через kroki.io")
    parser.add_argument(
        "--force-protected",
        action="store_true",
        help="Перезаписать даже защищённые файлы (например, 03_physical_model.png из dbForge)",
    )
    args = parser.parse_args()

    repo_root = Path(__file__).resolve().parent.parent
    src_dir = repo_root / "diagrams" / "src"
    img_dir = repo_root / "diagrams" / "img"
    img_dir.mkdir(parents=True, exist_ok=True)

    if not src_dir.is_dir():
        print(f"Ошибка: директория не найдена: {src_dir}", file=sys.stderr)
        return 1

    sources = sorted(
        p for p in src_dir.iterdir()
        if p.is_file() and p.suffix.lower() in EXTENSION_TO_TYPE
    )

    if not sources:
        print("Не найдено ни одной диаграммы (.mmd / .puml) в diagrams/src/")
        return 1

    errors = 0
    for src_path in sources:
        out_path = img_dir / f"{src_path.stem}.png"
        if out_path.name in PROTECTED_FILES and out_path.exists() and not args.force_protected:
            print(f"[SKIP] {out_path.name} уже существует (сохранён скриншот dbForge)")
            continue

        try:
            render_diagram(src_path, out_path)
            size_kb = out_path.stat().st_size / 1024
            print(f"[OK]   {src_path.name} -> {out_path.name} ({size_kb:.1f} КБ)")
        except (urllib.error.URLError, RuntimeError, OSError) as exc:
            # Локальный fallback для 01_er_conceptual и 05_use_case при отсутствии доступа к kroki.io
            if src_path.stem in {"01_er_conceptual", "05_use_case"}:
                try:
                    import render_local_diagrams as rld
                    if src_path.stem == "01_er_conceptual":
                        rld.render_conceptual_er(src_path, out_path)
                    else:
                        rld.render_use_case(out_path)
                    size_kb = out_path.stat().st_size / 1024
                    print(f"[OK-LOCAL] {src_path.name} -> {out_path.name} ({size_kb:.1f} КБ)")
                    continue
                except Exception as local_exc:
                    errors += 1
                    print(f"[ERR]  {src_path.name}: {exc}; local fallback: {local_exc}", file=sys.stderr)
                    continue
            errors += 1
            print(f"[ERR]  {src_path.name}: {exc}", file=sys.stderr)

    return 1 if errors else 0


if __name__ == "__main__":
    raise SystemExit(main())
