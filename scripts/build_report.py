#!/usr/bin/env python3
"""Compile duty_report.typ to a canonically-named PDF.

Filename format: YYYY-MM-DD-BuildingCode-LastNames.pdf
Last names are sorted alphabetically and concatenated without a separator
(e.g. Fredericks + Hillier -> FredericksHillier).

The skill bundles the Typst template and the two Acadia header images in
`assets/`. Before compiling, this script copies any missing asset into the
working directory so the report can be built in any folder — the user only
needs to write `duty_report.typ` itself.

Invoked from the duty-report skill. The source `.typ` file must sit in the
current working directory (or be passed as argv[1]).
"""
from __future__ import annotations

import re
import shutil
import subprocess
import sys
from pathlib import Path

ASSETS = Path(__file__).resolve().parent.parent / "assets"
ASSET_FILES = ("duty_report_template.typ", "acadia_logo.jpeg", "acadia_tower.jpeg")


def _extract(pattern: str, text: str, *, flags: int = 0) -> str:
    m = re.search(pattern, text, flags)
    if not m:
        raise SystemExit(f"build_report: could not find {pattern!r} in duty_report.typ")
    return m.group(1)


def derive_filename(typ_source: str) -> str:
    year  = int(_extract(r"\byear\s*:\s*(\d+)",  typ_source))
    month = int(_extract(r"\bmonth\s*:\s*(\d+)", typ_source))
    day   = int(_extract(r"\bday\s*:\s*(\d+)",   typ_source))
    code  = _extract(r'\bresidence\s*:\s*"([A-Z]+)"', typ_source)

    last_names = re.findall(r'\blastName\s*:\s*"([^"]+)"', typ_source)
    if not last_names:
        raise SystemExit("build_report: no staff entries found in duty_report.typ")

    last_names_sorted = sorted(last_names, key=str.lower)
    return f"{year:04d}-{month:02d}-{day:02d}-{code}-{''.join(last_names_sorted)}.pdf"


def ensure_assets(target_dir: Path) -> None:
    for name in ASSET_FILES:
        dst = target_dir / name
        if dst.exists():
            continue
        src = ASSETS / name
        if not src.exists():
            raise SystemExit(f"build_report: bundled asset {src} is missing")
        shutil.copy2(src, dst)


def main(argv: list[str]) -> int:
    src = Path(argv[1]) if len(argv) > 1 else Path("duty_report.typ")
    if not src.is_file():
        raise SystemExit(f"build_report: {src} does not exist")

    ensure_assets(src.parent.resolve())

    out_name = derive_filename(src.read_text())
    out_path = src.parent / out_name

    result = subprocess.run(
        ["typst", "compile", str(src), str(out_path)],
        capture_output=True,
        text=True,
    )
    if result.returncode != 0:
        sys.stderr.write(result.stderr)
        return result.returncode

    print(f"Wrote {out_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
