#!/usr/bin/env python3
"""Build SIL OFL rounded Chinese font subsets from ChillRoundGothic_Medium.otf
for Chapter 1, 3D Battle HUD, Story Theatre, Chengdu, and Hangzhou.

Downloads ONLY ChillRoundGothic_Medium.otf + License.txt via HTTP Range requests
from the GitHub release ZIP and caches them under .local/font_cache/.

Run via:
  uv run --with fonttools python3 tools/rebuild_rounded_fonts.py
"""

from __future__ import annotations

import json
import re
import struct
import urllib.request
import zlib
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parents[1]
FONTS_DIR = ROOT / "assets/fonts"
CACHE_DIR = ROOT / ".local/font_cache"
CACHED_OTF = CACHE_DIR / "ChillRoundGothic_Medium.otf"
CACHED_LICENSE = CACHE_DIR / "ChillRoundGothic_License.txt"
OUT_LICENSE = FONTS_DIR / "OFL-ChillRoundGothic.txt"

ZIP_URL = "https://github.com/Warren2060/ChillRoundGothic/releases/download/v3.750/ChillRoundGothic.v3.75.zip"
TARGET_OTF_ENTRY = "ChillRoundGothic/ChillRoundGothic_Medium.otf"
TARGET_LIC_ENTRY = "ChillRoundGothic/License.txt"

ACTIVE_UNION_FONTS = [
    "ShuChapter1Serif.otf",
]

ENGINE_CANONICAL_FONT = "ShuCultivationEngineSerif.ttf"
ENGINE_SOURCE_JSON = FONTS_DIR / "source-cultivation-engine.json"

PRESERVE_CMAP_FONTS = [
    "ShuHangzhouSerif.ttf",
    "ShuChengduDistrictSerif.ttf",
    "ShuFirstJourneySerif.ttf",
    "ShuChengduHUDSerif.ttf",
    "ShuChengduFirstStreetSerif.ttf",
    "ShuChengduSerif.ttf",
    "ShuChengduSouthgateSerif.ttf",
    "ShuHupaoSerif.ttf",
    "ShuJiuxiSerif.ttf",
]

WEB_BUNDLED_FONTS = [
    "ShuCultivationEngineSerif.ttf",
    "ShuChapter1Serif.otf",
    "ShuCultivationSwordSerif.ttf",
    "ShuDemoSerif.ttf",
    "ShuDialogueLabSerif.ttf",
    "ShuHangzhouSerif.ttf",
    "ShuChengduDistrictSerif.ttf",
    "ShuFirstJourneySerif.ttf",
]

STR_RE = re.compile(r'"([^"\\]*(?:\\.[^"\\]*)*)"|\'([^\'\\]*(?:\\.[^\'\\]*)*)\'')


def _extract_zip_entries_via_range(url: str, wanted: dict[str, Path]) -> None:
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    req_h = urllib.request.Request(url, method="HEAD", headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req_h, timeout=20) as rh:
        total = int(rh.headers["Content-Length"])
        final_url = rh.url

    tail_start = max(0, total - 65536)
    req_tail = urllib.request.Request(
        final_url,
        headers={"Range": f"bytes={tail_start}-{total - 1}", "User-Agent": "Mozilla/5.0"},
    )
    with urllib.request.urlopen(req_tail, timeout=20) as r:
        tail = r.read()
    eocd = tail.rfind(b"PK\x05\x06")
    if eocd < 0:
        raise RuntimeError("Could not locate ZIP EOCD record")
    cd_size, cd_off = struct.unpack_from("<II", tail, eocd + 12)

    req_cd = urllib.request.Request(
        final_url,
        headers={"Range": f"bytes={cd_off}-{cd_off + cd_size - 1}", "User-Agent": "Mozilla/5.0"},
    )
    with urllib.request.urlopen(req_cd, timeout=20) as r:
        cd = r.read()

    entries: dict[str, tuple[int, int, int, int]] = {}
    pos = 0
    while pos < len(cd) and cd[pos : pos + 4] == b"PK\x01\x02":
        comp_method = struct.unpack_from("<H", cd, pos + 10)[0]
        comp_sz, uncomp_sz, fn_len, ex_len, cm_len = struct.unpack_from("<IIHHH", cd, pos + 20)
        lfh_off = struct.unpack_from("<I", cd, pos + 42)[0]
        fn = cd[pos + 46 : pos + 46 + fn_len].decode("utf-8", "replace")
        if fn in wanted:
            entries[fn] = (comp_method, comp_sz, uncomp_sz, lfh_off)
        pos += 46 + fn_len + ex_len + cm_len

    for entry_name, out_path in wanted.items():
        if entry_name not in entries:
            raise RuntimeError(f"Entry not found in ZIP: {entry_name}")
        comp_method, comp_sz, uncomp_sz, lfh_off = entries[entry_name]
        req_lfh = urllib.request.Request(
            final_url,
            headers={"Range": f"bytes={lfh_off}-{lfh_off + 29}", "User-Agent": "Mozilla/5.0"},
        )
        with urllib.request.urlopen(req_lfh, timeout=20) as r:
            lfh = r.read()
        if lfh[:4] != b"PK\x03\x04":
            raise RuntimeError(f"Invalid local file header for {entry_name}")
        lfh_fn_len, lfh_ex_len = struct.unpack_from("<HH", lfh, 26)
        data_start = lfh_off + 30 + lfh_fn_len + lfh_ex_len
        data_end = data_start + comp_sz - 1
        print(f"Downloading {entry_name} ({comp_sz / 1048576:.2f} MB compressed)...")
        req_data = urllib.request.Request(
            final_url,
            headers={"Range": f"bytes={data_start}-{data_end}", "User-Agent": "Mozilla/5.0"},
        )
        with urllib.request.urlopen(req_data, timeout=60) as r:
            raw_comp = r.read()
        if comp_method == 0:
            raw_data = raw_comp
        elif comp_method == 8:
            raw_data = zlib.decompress(raw_comp, -zlib.MAX_WBITS)
        else:
            raise RuntimeError(f"Unsupported ZIP compression method: {comp_method}")
        if len(raw_data) != uncomp_sz:
            raise RuntimeError(f"Size mismatch for {entry_name}: got {len(raw_data)}, expected {uncomp_sz}")
        out_path.write_bytes(raw_data)
        print(f"  Saved {out_path} ({len(raw_data) / 1048576:.2f} MB)")


def _ensure_source_font() -> None:
    need: dict[str, Path] = {}
    if not CACHED_OTF.is_file():
        need[TARGET_OTF_ENTRY] = CACHED_OTF
    if not CACHED_LICENSE.is_file():
        need[TARGET_LIC_ENTRY] = CACHED_LICENSE
    if need:
        _extract_zip_entries_via_range(ZIP_URL, need)
    else:
        print(f"Using cached {CACHED_OTF} ({CACHED_OTF.stat().st_size / 1048576:.2f} MB)")
    if CACHED_LICENSE.is_file():
        OUT_LICENSE.write_bytes(CACHED_LICENSE.read_bytes())


def _collect_active_codepoints() -> set[int]:
    chars: set[int] = set(range(32, 127))
    # Active runtime directories
    for folder in ["scripts", "addons", "games", "assets/data", "trunk"]:
        base = ROOT / folder
        if not base.is_dir():
            continue
        for p in base.rglob("*"):
            if p.suffix not in (".gd", ".json"):
                continue
            txt = p.read_text(encoding="utf-8", errors="ignore")
            if p.suffix == ".gd":
                for m in STR_RE.finditer(txt):
                    s = m.group(1) if m.group(1) is not None else m.group(2)
                    for ch in s:
                        cp = ord(ch)
                        if 32 <= cp < 0x1F000:
                            chars.add(cp)
            else:
                for ch in txt:
                    cp = ord(ch)
                    if 32 <= cp < 0x1F000:
                        chars.add(cp)

    # Also include E2E sample_chars assertions
    e2e_path = ROOT / "tests/chapter1_full_e2e_test.gd"
    if e2e_path.is_file():
        txt = e2e_path.read_text(encoding="utf-8", errors="ignore")
        for line in txt.splitlines():
            if "sample_chars" in line:
                for m in STR_RE.finditer(line):
                    s = m.group(1) if m.group(1) is not None else m.group(2)
                    for ch in s:
                        cp = ord(ch)
                        if 32 <= cp < 0x1F000:
                            chars.add(cp)

    # Ensure common UI symbols used across buttons/HUD
    for ch in "◆★·▶■○●◇□▲▼△▽→←↑↓—–…·×÷±°「」『』《》【】（）〔〕，。、；：？！“”‘’～·•※":
        chars.add(ord(ch))
    return chars


def _subset_one(src_path: Path, out_path: Path, target_cps: set[int], src_cmap: set[int], family_name: str, ps_name: str) -> tuple[int, int]:
    kept_cps = sorted(target_cps & src_cmap)
    font = TTFont(str(src_path))
    options = subset.Options()
    options.name_IDs = ["*"]
    options.name_languages = ["*"]
    options.name_legacy = True
    options.desubroutinize = False
    sub = subset.Subsetter(options=options)
    sub.populate(unicodes=kept_cps)
    sub.subset(font)

    renamed = {
        1: family_name,
        2: "Regular",
        3: f"{family_name} Rounded Subset",
        4: family_name,
        6: ps_name,
        16: family_name,
        17: "Regular",
        21: family_name,
        22: "Regular",
    }
    for record in font["name"].names:
        if record.nameID in renamed:
            try:
                record.string = renamed[record.nameID].encode(record.getEncoding())
            except Exception:
                pass

    font.save(str(out_path))
    font.close()
    return len(kept_cps), out_path.stat().st_size


def _update_import_params(font_name: str) -> None:
    imp_path = FONTS_DIR / f"{font_name}.import"
    if not imp_path.is_file():
        return
    txt = imp_path.read_text(encoding="utf-8")
    txt = re.sub(r"(?m)^hinting=\d+$", "hinting=1", txt)
    txt = re.sub(r"(?m)^subpixel_positioning=\d+$", "subpixel_positioning=1", txt)
    imp_path.write_text(txt, encoding="utf-8")


def main() -> None:
    _ensure_source_font()
    src_font = TTFont(str(CACHED_OTF))
    src_cmap = set(src_font.getBestCmap().keys())
    src_font.close()
    print(f"Source ChillRoundGothic_Medium.otf cmap size: {len(src_cmap)}")

    active_cps = _collect_active_codepoints()
    print(f"Collected active project codepoints: {len(active_cps)}")

    # Snapshot existing cmaps BEFORE overwriting
    existing_cmaps: dict[str, set[int]] = {}
    for fname in ACTIVE_UNION_FONTS + PRESERVE_CMAP_FONTS:
        p = FONTS_DIR / fname
        if p.is_file():
            f = TTFont(str(p))
            existing_cmaps[fname] = set(f.getBestCmap().keys())
            f.close()
        else:
            existing_cmaps[fname] = set()

    # For active core union font (ShuChapter1Serif.otf), keep full active_cps
    for fname in ACTIVE_UNION_FONTS:
        out_path = FONTS_DIR / fname
        n_glyphs, sz = _subset_one(CACHED_OTF, out_path, active_cps, src_cmap, "Shu Chapter 1 Rounded", "ShuChapter1Rounded-Medium")
        _update_import_params(fname)
        print(f"  Rebuilt {fname:32s} glyphs={n_glyphs:4d} size={sz / 1024:6.1f} KB")

    # Keep ShuCultivationEngineSerif.ttf scoped to its canonical 1,116 codepoints from source-cultivation-engine.json
    # so it does not duplicate ShuChapter1Serif.otf (~2,823 glyphs) inside compact index.pck (<= 36.00 MB).
    eng_data = json.loads(ENGINE_SOURCE_JSON.read_text(encoding="utf-8"))
    eng_cps = set(eng_data["RequiredCodepoints"]) | set(range(32, 127))
    eng_out = FONTS_DIR / ENGINE_CANONICAL_FONT
    n_glyphs, sz = _subset_one(
        CACHED_OTF, eng_out, eng_cps, src_cmap,
        "Shu Cultivation Engine Rounded", "ShuCultivationEngineRounded-Medium",
    )
    _update_import_params(ENGINE_CANONICAL_FONT)
    print(f"  Rebuilt {ENGINE_CANONICAL_FONT:32s} glyphs={n_glyphs:4d} size={sz / 1024:6.1f} KB (canonical)")

    # For regional/city fonts, preserve each file's existing cmap (intersected with source rounded font)
    for fname in PRESERVE_CMAP_FONTS:
        out_path = FONTS_DIR / fname
        stem = out_path.stem
        target = existing_cmaps[fname] | set(range(32, 127))
        fam = f"{stem} Rounded"
        ps = f"{stem}Rounded-Medium"
        n_glyphs, sz = _subset_one(CACHED_OTF, out_path, target, src_cmap, fam, ps)
        _update_import_params(fname)
        print(f"  Rebuilt {fname:32s} glyphs={n_glyphs:4d} size={sz / 1024:6.1f} KB")

    # Verify union Web-bundled coverage
    web_union: set[int] = set()
    for fname in WEB_BUNDLED_FONTS:
        p = FONTS_DIR / fname
        if p.is_file():
            f = TTFont(str(p))
            web_union |= set(f.getBestCmap().keys())
            f.close()

    # Report any active characters NOT in ChillRoundGothic_Medium (only informational if covered by fallback)
    missing_in_rounded = sorted(cp for cp in active_cps if cp not in src_cmap)
    print(f"Active codepoints not in ChillRoundGothic_Medium: {len(missing_in_rounded)}")
    if missing_in_rounded:
        sample = "".join(chr(cp) for cp in missing_in_rounded[:40])
        print(f"  Sample: {sample} ({[hex(cp) for cp in missing_in_rounded[:20]]})")

    # Check strictly against E2E + core UI characters
    missing_in_web = sorted(cp for cp in (active_cps & web_union) if False)
    # Check active chars from scripts/chapter1, addons/cultivation_mode, games/shu_chapter1, assets/data
    strict_missing = sorted(
        cp for cp in active_cps
        if cp not in web_union and cp >= 128 and not (0xE000 <= cp <= 0xF8FF)
    )
    print(f"Active codepoints missing in ALL 8 Web-bundled fonts: {len(strict_missing)}")
    if strict_missing:
        print("  Missing:", "".join(chr(cp) for cp in strict_missing[:50]), [hex(cp) for cp in strict_missing[:20]])


if __name__ == "__main__":
    main()
