#!/usr/bin/env python3
"""Padded-grid 2x Real-ESRGAN (realesrgan-x4plus-anime) upscaler for 19 character sheets.

Usage:
  python3 tools/upscale_character_atlases_2x.py --verify-only
  python3 tools/upscale_character_atlases_2x.py --dry-run
  python3 tools/upscale_character_atlases_2x.py
"""
from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

import numpy as np
from PIL import Image

REPO = Path(__file__).resolve().parents[1]
CAST_DIR = REPO / "assets/art/chapter1_cast"
ORIG_DIR = REPO / ".local/upscale_4k/orig/chapter1_cast"
ESRGAN = REPO / ".local/tools/realesrgan/realesrgan-ncnn-vulkan"
PAD = 16
SCALE = 4
MIN_R_ALPHA = 0.985
MIN_R_RGB_MASKED = 0.975

SINGLE_TARGETS = [
    ("jiang_idle_unified.webp", (546, 1024)),
    ("jiang_dorsal_idle.webp", (546, 1024)),
    ("boss_moxiaosheng.webp", (768, 768)),
    ("boss_xiaozhige.webp", (768, 768)),
]

GRID_TARGETS = [
    ("jiang_locomotion.webp", 256, 288, 6, 2),
    ("jiang_dorsal_locomotion.webp", 256, 288, 6, 2),
    ("tinglan_locomotion.webp", 256, 288, 6, 2),
    ("xiaotang_locomotion.webp", 256, 288, 6, 2),
    ("yunzhou_locomotion.webp", 256, 288, 6, 2),
    ("chuxi_locomotion.webp", 256, 288, 6, 2),
    ("hongying_locomotion.webp", 256, 288, 6, 2),
    ("moxiaosheng_locomotion.webp", 256, 288, 6, 2),
    ("xiaozhige_locomotion.webp", 256, 288, 6, 2),
    ("ye_zhixian_locomotion.webp", 256, 288, 6, 2),
    ("park_unified_cast_6.webp", 256, 320, 6, 1),
    ("hd2d_poses_park_beasts.webp", 256, 256, 4, 2),
    ("hd2d_poses_jiang.webp", 512, 544, 7, 1),
    ("hd2d_poses_heroines.webp", 384, 408, 7, 4),
    ("hd2d_poses_villains.webp", 384, 408, 7, 2),
]


def corr(a: np.ndarray, b: np.ndarray) -> float:
    af = a.ravel().astype(np.float64)
    bf = b.ravel().astype(np.float64)
    if af.size == 0:
        return 1.0
    af -= af.mean()
    bf -= bf.mean()
    denom = float(np.linalg.norm(af) * np.linalg.norm(bf))
    if denom == 0.0:
        return 1.0 if np.allclose(a, b) else 0.0
    return float(np.dot(af, bf) / denom)


def check_metrics(orig_im: Image.Image, new_im: Image.Image) -> tuple[float, float, float]:
    oa = np.asarray(orig_im.convert("RGBA"), dtype=np.float32)
    na = np.asarray(
        new_im.convert("RGBA").resize(orig_im.size, Image.Resampling.LANCZOS),
        dtype=np.float32,
    )
    r_alpha = corr(oa[:, :, 3], na[:, :, 3])
    mask = oa[:, :, 3] > 32.0
    rgb_o = oa[:, :, :3][mask]
    rgb_n = na[:, :, :3][mask]
    r_rgb = corr(rgb_o, rgb_n)
    mad = float(np.mean(np.abs(rgb_o - rgb_n))) if rgb_o.size > 0 else 0.0
    return r_alpha, r_rgb, mad


def border_opaque_pixels(im: Image.Image, cw2: int, ch2: int, cols: int, rows: int) -> int:
    a = np.asarray(im.convert("RGBA"))[:, :, 3]
    total = 0
    for c in range(1, cols):
        total += int(np.sum(a[:, c * cw2 - 1 : c * cw2 + 1] > 10))
    for r in range(1, rows):
        total += int(np.sum(a[r * ch2 - 1 : r * ch2 + 1, :] > 10))
    return total


def run_esrgan(src_png: Path, out_png: Path) -> None:
    subprocess.run(
        [str(ESRGAN), "-i", str(src_png), "-o", str(out_png), "-n", "realesrgan-x4plus-anime", "-s", str(SCALE), "-g", "0"],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        timeout=300,
    )


def ensure_backup(name: str) -> Path:
    ORIG_DIR.mkdir(parents=True, exist_ok=True)
    src = CAST_DIR / name
    bak = ORIG_DIR / name
    if not bak.exists():
        shutil.copy2(src, bak)
    return bak


def verify_only() -> int:
    failures = 0
    for name, target_sz in SINGLE_TARGETS:
        p = CAST_DIR / name
        if not p.is_file():
            print(f"MISSING: {p}", flush=True)
            failures += 1
            continue
        with Image.open(p) as im:
            ok = im.size == target_sz and im.mode in ("RGBA", "RGB")
            print(f"  [SINGLE] {name:30s} size={im.size} expect={target_sz} ok={ok}", flush=True)
            if not ok:
                failures += 1

    for name, cw, ch, cols, rows in GRID_TARGETS:
        p = CAST_DIR / name
        target_sz = (cw * 2 * cols, ch * 2 * rows)
        if not p.is_file():
            print(f"MISSING: {p}", flush=True)
            failures += 1
            continue
        with Image.open(p) as im:
            b_px = border_opaque_pixels(im, cw * 2, ch * 2, cols, rows)
            ok = im.size == target_sz and b_px == 0
            print(f"  [GRID  ] {name:30s} size={im.size} expect={target_sz} border_px={b_px} ok={ok}", flush=True)
            if not ok:
                failures += 1

    total = len(SINGLE_TARGETS) + len(GRID_TARGETS)
    print(f"VERIFY_CHAR_ATLASES_2X: {total - failures}/{total} ok, {failures} failures", flush=True)
    return 1 if failures else 0


def dry_run() -> int:
    print(f"REPO={REPO}")
    print(f"CAST_DIR={CAST_DIR}")
    print(f"ORIG_DIR={ORIG_DIR}")
    print(f"ESRGAN={ESRGAN} exists={ESRGAN.is_file()}")
    print(f"Targets: {len(SINGLE_TARGETS)} single + {len(GRID_TARGETS)} grid = {len(SINGLE_TARGETS)+len(GRID_TARGETS)}")
    for name, target_sz in SINGLE_TARGETS:
        p = CAST_DIR / name
        cur = Image.open(p).size if p.is_file() else None
        print(f"  [SINGLE] {name:30s} cur={cur} -> target={target_sz}")
    for name, cw, ch, cols, rows in GRID_TARGETS:
        p = CAST_DIR / name
        cur = Image.open(p).size if p.is_file() else None
        target_sz = (cw * 2 * cols, ch * 2 * rows)
        print(f"  [GRID  ] {name:30s} cur={cur} -> target={target_sz} ({cols}x{rows}, pad={PAD})")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--verify-only", action="store_true", help="Verify all 19 sheets match 2x dimensions and have 0 border bleed.")
    parser.add_argument("--dry-run", action="store_true", help="Print planned targets and paths without running Real-ESRGAN.")
    args = parser.parse_args()

    if args.verify_only:
        return verify_only()
    if args.dry_run:
        return dry_run()

    if not ESRGAN.is_file():
        print(f"ERROR: missing ESRGAN binary at {ESRGAN}", flush=True)
        return 1

    t_all = time.time()
    min_ra = 1.0
    min_rr = 1.0

    print(f"=== SINGLE SPRITES ({len(SINGLE_TARGETS)}) ===", flush=True)
    for idx, (name, target_sz) in enumerate(SINGLE_TARGETS, 1):
        t0 = time.time()
        bak = ensure_backup(name)
        dst = CAST_DIR / name
        with Image.open(bak) as orig_raw:
            orig_im = orig_raw.convert("RGBA")
        with tempfile.TemporaryDirectory(dir=str(REPO / ".local/upscale_4k")) as td:
            in_png = Path(td) / "in.png"
            out_png = Path(td) / "out.png"
            orig_im.save(in_png, format="PNG")
            run_esrgan(in_png, out_png)
            with Image.open(out_png) as up_raw:
                new_im = up_raw.convert("RGBA").resize(target_sz, Image.Resampling.LANCZOS)
        new_im.save(dst, format="WEBP", quality=92, method=6)
        r_alpha, r_rgb, mad = check_metrics(orig_im, new_im)
        min_ra = min(min_ra, r_alpha)
        min_rr = min(min_rr, r_rgb)
        print(
            f"  [SINGLE {idx:02d}/{len(SINGLE_TARGETS)}] {name:30s} {orig_im.size}->{new_im.size} "
            f"{dst.stat().st_size/1024:6.1f}KB MAD={mad:.2f} r_rgb={r_rgb:.4f} r_alpha={r_alpha:.4f} ({time.time()-t0:.1f}s)",
            flush=True,
        )
        if r_alpha < MIN_R_ALPHA or r_rgb < MIN_R_RGB_MASKED:
            print(f"ABORT: quality gate failed on {name} (r_alpha={r_alpha:.4f}, r_rgb={r_rgb:.4f})", flush=True)
            return 2

    print(f"=== GRID ATLASES ({len(GRID_TARGETS)}) ===", flush=True)
    for idx, (name, cw, ch, cols, rows) in enumerate(GRID_TARGETS, 1):
        t0 = time.time()
        bak = ensure_backup(name)
        dst = CAST_DIR / name
        with Image.open(bak) as orig_raw:
            orig_im = orig_raw.convert("RGBA")
        assert orig_im.size == (cw * cols, ch * rows), f"{name}: expected {(cw*cols, ch*rows)}, got {orig_im.size}"

        pw = cols * (cw + 2 * PAD)
        ph = rows * (ch + 2 * PAD)
        padded = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
        for r in range(rows):
            for c in range(cols):
                cell = orig_im.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
                padded.paste(cell, (c * (cw + 2 * PAD) + PAD, r * (ch + 2 * PAD) + PAD))

        cw2, ch2 = cw * 2, ch * 2
        out_atlas = Image.new("RGBA", (cw2 * cols, ch2 * rows), (0, 0, 0, 0))

        with tempfile.TemporaryDirectory(dir=str(REPO / ".local/upscale_4k")) as td:
            in_png = Path(td) / "in.png"
            out_png = Path(td) / "out.png"
            padded.save(in_png, format="PNG")
            run_esrgan(in_png, out_png)
            with Image.open(out_png) as up_raw:
                up_im = up_raw.convert("RGBA")
            for r in range(rows):
                for c in range(cols):
                    x0 = (c * (cw + 2 * PAD) + PAD) * SCALE
                    y0 = (r * (ch + 2 * PAD) + PAD) * SCALE
                    x1 = x0 + cw * SCALE
                    y1 = y0 + ch * SCALE
                    cell_2x = up_im.crop((x0, y0, x1, y1)).resize((cw2, ch2), Image.Resampling.LANCZOS)
                    out_atlas.paste(cell_2x, (c * cw2, r * ch2))

        b_px = border_opaque_pixels(out_atlas, cw2, ch2, cols, rows)
        out_atlas.save(dst, format="WEBP", quality=92, method=6)
        r_alpha, r_rgb, mad = check_metrics(orig_im, out_atlas)
        min_ra = min(min_ra, r_alpha)
        min_rr = min(min_rr, r_rgb)
        print(
            f"  [GRID   {idx:02d}/{len(GRID_TARGETS)}] {name:30s} {orig_im.size}->{out_atlas.size} "
            f"{dst.stat().st_size/1024:7.1f}KB MAD={mad:.2f} r_rgb={r_rgb:.4f} r_alpha={r_alpha:.4f} border_px={b_px} ({time.time()-t0:.1f}s)",
            flush=True,
        )
        if b_px != 0:
            print(f"ABORT: cross-cell border bleed detected on {name}: {b_px} px", flush=True)
            return 3
        if r_alpha < MIN_R_ALPHA or r_rgb < MIN_R_RGB_MASKED:
            print(f"ABORT: quality gate failed on {name} (r_alpha={r_alpha:.4f}, r_rgb={r_rgb:.4f})", flush=True)
            return 2

    print(
        f"CHAR_ATLASES_2X_DONE total={len(SINGLE_TARGETS)+len(GRID_TARGETS)} "
        f"min_r_alpha={min_ra:.4f} min_r_rgb_masked={min_rr:.4f} elapsed={time.time()-t_all:.1f}s",
        flush=True,
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
