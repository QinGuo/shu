#!/usr/bin/env python3
"""Pack the uploaded villain 7-pose sheets, 4-mask phase strip, boss portraits, and showdown CG:
  - assets/art/chapter1_cast/hd2d_poses_villains.webp (2688x816 RGBA, 7 cols x 2 rows of 384x408)
  - assets/art/chapter1_cast/hd2d_poses_villains_normal.webp (1344x408 RGBA harmonic-dome normal+height)
  - assets/art/chapter1_cast/mo_mask_phases.webp (512x128 RGBA, 4 equal 128x128 opera mask icons)
  - assets/art/chapter1_cast/boss_moxiaosheng.webp (384x384 RGBA bust portrait)
  - assets/art/chapter1_cast/boss_xiaozhige.webp (384x384 RGBA bust portrait)
  - assets/art/ending_cgs/cg_story_villains_showdown.webp (1280x720 RGB CG)
"""

import importlib.util
from pathlib import Path
import sys
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
UPLOAD_DIR = ROOT / ".local/art_uploads/characters/反派"

OUT_DIFFUSE = ROOT / "assets/art/chapter1_cast/hd2d_poses_villains.webp"
OUT_NORMAL = ROOT / "assets/art/chapter1_cast/hd2d_poses_villains_normal.webp"
OUT_MASKS = ROOT / "assets/art/chapter1_cast/mo_mask_phases.webp"
OUT_MO_BUST = ROOT / "assets/art/chapter1_cast/boss_moxiaosheng.webp"
OUT_XIAO_BUST = ROOT / "assets/art/chapter1_cast/boss_xiaozhige.webp"
OUT_SHOWDOWN_CG = ROOT / "assets/art/ending_cgs/cg_story_villains_showdown.webp"

SHEETS = [
    ("moxiaosheng", "Gemini_Generated_Image_78d46278d46278d4 (2).png", OUT_MO_BUST),
    ("xiaozhige", "Gemini_Generated_Image_78d46278d46278d4 (1).png", OUT_XIAO_BUST),
]
MASK_STRIP_SRC = UPLOAD_DIR / "Gemini_Generated_Image_78d46278d46278d4.png"
SHOWDOWN_SRC = UPLOAD_DIR / "Gemini_Generated_Image_78d46278d46278d4.jpeg"

COLS = 7
CELL_W = 384
ROW_H = 408
REG_H = 396
FOOT_Y = 388
PAD_X = 10
PAD_TOP = 8


def segment_7_frames(im: Image.Image) -> list[tuple[int, int, int, int]]:
    arr = np.asarray(im)
    a = arr[:, :, 3]
    col_sum = (a > 24).sum(axis=0)
    cuts = [0]
    for i in range(1, COLS):
        nom = int(im.width * i / float(COLS))
        lo = max(cuts[-1] + 80, nom - 180)
        hi = min(im.width - (COLS - i) * 80, nom + 180)
        win = col_sum[lo:hi]
        zeros = np.where(win == 0)[0]
        if len(zeros) > 0:
            # Prefer longest contiguous zero-gap midpoint closest to nominal
            cut = lo + int(zeros[len(zeros) // 2])
        else:
            cut = lo + int(np.argmin(win))
        cuts.append(cut)
    cuts.append(im.width)

    boxes: list[tuple[int, int, int, int]] = []
    for k in range(COLS):
        x0, x1 = cuts[k], cuts[k + 1]
        sub = a[:, x0:x1] > 24
        ys = np.where(sub.any(axis=1))[0]
        xs = np.where(sub.any(axis=0))[0]
        if len(xs) == 0 or len(ys) == 0:
            boxes.append((x0, 0, x1, im.height))
        else:
            boxes.append((x0 + int(xs.min()), int(ys.min()), x0 + int(xs.max()) + 1, int(ys.max()) + 1))
    return boxes


def make_bust_portrait(src_im: Image.Image, box: tuple[int, int, int, int], out_path: Path) -> None:
    x0, y0, x1, y1 = box
    crop = src_im.crop((x0, y0, x1, y1))
    # Take top ~68% for bust/upper torso portrait so headgear & face are prominent
    upper_h = max(1, int(round(crop.height * 0.68)))
    bust_src = crop.crop((0, 0, crop.width, upper_h))
    arr = np.asarray(bust_src)
    mask = arr[:, :, 3] > 16
    ys, xs = np.where(mask)
    if len(xs) > 0:
        bust_src = bust_src.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    canvas = Image.new("RGBA", (384, 384), (0, 0, 0, 0))
    sc = min(352.0 / max(1, bust_src.width), 352.0 / max(1, bust_src.height))
    nw, nh = max(1, int(round(bust_src.width * sc))), max(1, int(round(bust_src.height * sc)))
    resized = bust_src.resize((nw, nh), Image.LANCZOS)
    px = (384 - nw) // 2
    py = 384 - nh - 8
    canvas.alpha_composite(resized, (px, max(8, py)))
    out_path.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(out_path, "WEBP", quality=88, method=6)
    print(f"Wrote {out_path.relative_to(ROOT)} {canvas.size} ({out_path.stat().st_size / 1024:.1f} KB)")


def pack_mask_strip() -> None:
    im = Image.open(MASK_STRIP_SRC).convert("RGBA")
    arr = np.asarray(im)
    slot_w = im.width // 4
    crops: list[Image.Image] = []
    max_dim = 1
    for i in range(4):
        sub_im = im.crop((i * slot_w, 0, (i + 1) * slot_w, im.height))
        sa = np.asarray(sub_im)[:, :, 3] > 16
        ys, xs = np.where(sa)
        c = sub_im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
        crops.append(c)
        max_dim = max(max_dim, c.width, c.height)

    out_im = Image.new("RGBA", (512, 128), (0, 0, 0, 0))
    sc = 112.0 / float(max_dim)
    for i, c in enumerate(crops):
        nw, nh = max(1, int(round(c.width * sc))), max(1, int(round(c.height * sc)))
        r = c.resize((nw, nh), Image.LANCZOS)
        px = i * 128 + (128 - nw) // 2
        py = (128 - nh) // 2
        out_im.alpha_composite(r, (px, py))
    OUT_MASKS.parent.mkdir(parents=True, exist_ok=True)
    out_im.save(OUT_MASKS, "WEBP", quality=90, method=6)
    print(f"Wrote {OUT_MASKS.relative_to(ROOT)} {out_im.size} ({OUT_MASKS.stat().st_size / 1024:.1f} KB)")


def pack_showdown_cg() -> None:
    im = Image.open(SHOWDOWN_SRC).convert("RGB")
    resized = im.resize((1280, 720), Image.LANCZOS)
    OUT_SHOWDOWN_CG.parent.mkdir(parents=True, exist_ok=True)
    resized.save(OUT_SHOWDOWN_CG, "WEBP", quality=82, method=6)
    print(f"Wrote {OUT_SHOWDOWN_CG.relative_to(ROOT)} {resized.size} ({OUT_SHOWDOWN_CG.stat().st_size / 1024:.1f} KB)")


def load_baker():
    spec = importlib.util.spec_from_file_location(
        "bake_hd2d_character_normals", ROOT / "tools/bake_hd2d_character_normals.py"
    )
    mod = importlib.util.module_from_spec(spec)
    sys.modules["bake_hd2d_character_normals"] = mod
    assert spec.loader is not None
    spec.loader.exec_module(mod)
    return mod.bake_sculpted_normal_height


def main() -> None:
    atlas = Image.new("RGBA", (CELL_W * COLS, ROW_H * len(SHEETS)), (0, 0, 0, 0))
    usable_w = CELL_W - PAD_X * 2
    usable_h = FOOT_Y - PAD_TOP

    row_stats: list[tuple[str, float, float]] = []
    for row_idx, (label, filename, bust_out) in enumerate(SHEETS):
        src_path = UPLOAD_DIR / filename
        im = Image.open(src_path).convert("RGBA")
        boxes = segment_7_frames(im)
        max_w = max(b[2] - b[0] for b in boxes)
        max_h = max(b[3] - b[1] for b in boxes)
        scale = min(usable_w / float(max_w), usable_h / float(max_h))

        tb = boxes[4]
        turn_back_h = (tb[3] - tb[1]) * scale
        row_stats.append((label, scale, turn_back_h))

        oy = row_idx * ROW_H
        for col_idx, (x0, y0, x1, y1) in enumerate(boxes):
            crop = im.crop((x0, y0, x1, y1))
            nw = max(1, int(round(crop.width * scale)))
            nh = max(1, int(round(crop.height * scale)))
            resized = crop.resize((nw, nh), Image.LANCZOS)
            ox = col_idx * CELL_W
            px = ox + (CELL_W - nw) // 2
            py = oy + (FOOT_Y - nh)
            atlas.alpha_composite(resized, (px, py))

        make_bust_portrait(im, boxes[0], bust_out)

    OUT_DIFFUSE.parent.mkdir(parents=True, exist_ok=True)
    atlas.save(OUT_DIFFUSE, "WEBP", quality=86, method=6)
    print(f"Wrote {OUT_DIFFUSE.relative_to(ROOT)} {atlas.size} ({OUT_DIFFUSE.stat().st_size / 1024:.1f} KB)")
    for label, sc, bh in row_stats:
        print(f"  Row {label}: scale={sc:.4f}, turn_back body_px={bh:.1f}")

    bake_fn = load_baker()
    norm_im = bake_fn(OUT_DIFFUSE, 0.5, 2.35)
    norm_im.save(OUT_NORMAL, "WEBP", quality=92, method=6)
    print(f"Wrote {OUT_NORMAL.relative_to(ROOT)} {norm_im.size} ({OUT_NORMAL.stat().st_size / 1024:.1f} KB)")

    pack_mask_strip()
    pack_showdown_cg()


if __name__ == "__main__":
    main()
