#!/usr/bin/env python3
"""Pack the 4 heroine 7-pose combat sheets into assets/art/chapter1_cast/hd2d_poses_heroines.webp
(2688x1632 RGBA: 7 cols x 4 rows of 384x408 cells with usable 384x396 frame region + 12px row gutter)
and bake the matching half-res harmonic-dome normal + height map hd2d_poses_heroines_normal.webp.
"""

import importlib.util
from pathlib import Path
import sys
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
UPLOAD_DIR = ROOT / ".local/art_uploads/characters"
OUT_DIFFUSE = ROOT / "assets/art/chapter1_cast/hd2d_poses_heroines.webp"
OUT_NORMAL = ROOT / "assets/art/chapter1_cast/hd2d_poses_heroines_normal.webp"

SHEETS = [
    ("chuxi_fan", "Gemini_Generated_Image_zgt7fvzgt7fvzgt7.png"),
    ("chuxi_umbrella", "Gemini_Generated_Image_er50mder50mder50.png"),
    ("hongying_spear", "Gemini_Generated_Image_wl76wbwl76wbwl76.png"),
    ("hongying_blades", "Gemini_Generated_Image_ulohifulohifuloh.png"),
]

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
    col_has = (a > 16).any(axis=0)
    runs: list[tuple[int, int]] = []
    in_run = False
    start = 0
    for x, v in enumerate(col_has):
        if v and not in_run:
            start = x
            in_run = True
        elif not v and in_run:
            if x - start > 40:
                runs.append((start, x))
            in_run = False
    if in_run and len(col_has) - start > 40:
        runs.append((start, len(col_has)))
    if len(runs) != COLS:
        raise RuntimeError(f"Expected 7 frame runs, got {len(runs)}: {runs}")
    boxes: list[tuple[int, int, int, int]] = []
    for x0, x1 in runs:
        sub = a[:, x0:x1] > 16
        ys = np.where(sub.any(axis=1))[0]
        boxes.append((x0, int(ys.min()), x1, int(ys.max()) + 1))
    return boxes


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
    for row_idx, (label, filename) in enumerate(SHEETS):
        src_path = UPLOAD_DIR / filename
        im = Image.open(src_path).convert("RGBA")
        boxes = segment_7_frames(im)
        max_w = max(b[2] - b[0] for b in boxes)
        max_h = max(b[3] - b[1] for b in boxes)
        scale = min(usable_w / float(max_w), usable_h / float(max_h))

        # Measure turn_back (index 4) scaled height as true weapon-free body height (body_px)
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

    OUT_DIFFUSE.parent.mkdir(parents=True, exist_ok=True)
    atlas.save(OUT_DIFFUSE, "WEBP", quality=86, method=6)
    print(f"Wrote {OUT_DIFFUSE.relative_to(ROOT)} {atlas.size} ({OUT_DIFFUSE.stat().st_size / 1024:.1f} KB)")
    for label, sc, bh in row_stats:
        print(f"  Row {label}: scale={sc:.4f}, turn_back body_px={bh:.1f}")

    bake_fn = load_baker()
    norm_im = bake_fn(OUT_DIFFUSE, 0.5, 2.35)
    norm_im.save(OUT_NORMAL, "WEBP", quality=92, method=6)
    print(f"Wrote {OUT_NORMAL.relative_to(ROOT)} {norm_im.size} ({OUT_NORMAL.stat().st_size / 1024:.1f} KB)")


if __name__ == "__main__":
    main()
