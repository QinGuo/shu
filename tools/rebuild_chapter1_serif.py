#!/usr/bin/env python3
"""Expand assets/fonts/ShuChapter1Serif.otf from NotoSerifCJK-VF.ttc (SC) to cover all
current Chapter 1 + Chengdu/Hangzhou cultivation glyphs while retaining every existing glyph.

Run via:
  uv run --with fonttools python3 tools/rebuild_chapter1_serif.py
"""

from pathlib import Path
import re

from fontTools import subset
from fontTools.ttLib import TTCollection, TTFont
from fontTools.varLib.instancer import instantiateVariableFont

ROOT = Path(__file__).resolve().parents[1]
SOURCE_TTC = Path("/usr/share/fonts/google-noto-serif-cjk-vf-fonts/NotoSerifCJK-VF.ttc")
OUT_FONT = ROOT / "assets/fonts/ShuChapter1Serif.otf"
STR_RE = re.compile(r'"([^"\\]*(?:\\.[^"\\]*)*)"|\'([^\'\\]*(?:\\.[^\'\\]*)*)\'')


def main() -> None:
    if not SOURCE_TTC.is_file():
        raise SystemExit(f"Missing source TTC: {SOURCE_TTC}")
    if not OUT_FONT.is_file():
        raise SystemExit(f"Missing existing font: {OUT_FONT}")

    existing_font = TTFont(OUT_FONT)
    existing_cmap = set(existing_font.getBestCmap().keys())
    existing_font.close()

    extra_chars: set[int] = set(range(32, 127))
    for folder in ["scripts/chapter1", "addons/cultivation_mode", "assets/data", "trunk"]:
        for p in (ROOT / folder).rglob("*"):
            if p.suffix not in (".gd", ".json"):
                continue
            txt = p.read_text(encoding="utf-8", errors="ignore")
            if p.suffix == ".gd":
                for m in STR_RE.finditer(txt):
                    s = m.group(1) if m.group(1) is not None else m.group(2)
                    for ch in s:
                        if ord(ch) >= 32:
                            extra_chars.add(ord(ch))
            else:
                for ch in txt:
                    if ord(ch) >= 32:
                        extra_chars.add(ord(ch))

    # Avoid adding emoji blocks; keep ASCII, Latin, punctuation, CJK Unified/Compat, symbols
    filtered_extra = {
        cp for cp in extra_chars
        if cp < 0x1F000
    }
    target_unicodes = existing_cmap | filtered_extra

    ttc = TTCollection(str(SOURCE_TTC))
    sc_vf = ttc.fonts[2]  # Noto Serif CJK SC

    sc_cmap = set(sc_vf.getBestCmap().keys())
    target_unicodes = target_unicodes & sc_cmap

    options = subset.Options()
    options.name_IDs = ["*"]
    options.name_languages = ["*"]
    options.name_legacy = True
    sub = subset.Subsetter(options=options)
    sub.populate(unicodes=sorted(target_unicodes))
    sub.subset(sc_vf)

    font = instantiateVariableFont(sc_vf, {"wght": 550}, inplace=True)

    renamed = {
        1: "Shu Chapter 1 Serif",
        2: "Regular",
        3: "Shu Chapter 1 Serif Subset",
        4: "Shu Chapter 1 Serif",
        6: "ShuChapter1Serif-Regular",
        16: "Shu Chapter 1 Serif",
        17: "Regular",
        21: "Shu Chapter 1 Serif",
        22: "Regular",
    }
    for record in font["name"].names:
        if record.nameID in renamed:
            try:
                record.string = renamed[record.nameID].encode(record.getEncoding())
            except Exception:
                pass

    font.save(OUT_FONT)
    final_cmap = set(TTFont(OUT_FONT).getBestCmap().keys())
    dropped = len(existing_cmap - final_cmap)
    print(
        f"ShuChapter1Serif rebuilt: prev={len(existing_cmap)} -> now={len(final_cmap)} "
        f"(dropped={dropped}), size={OUT_FONT.stat().st_size / 1024:.1f} KB"
    )


if __name__ == "__main__":
    main()
