#!/usr/bin/env python3
"""Pack the 6 unified ~2.85-head Century Park / Battle NPCs onto:
  assets/art/chapter1_cast/park_unified_cast_6.webp (1536x320 RGBA, 6 cols x 256x320)
Outputs exact tight Rect2 coordinates for each column.
"""

from collections import deque
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_SRC = Path(
    "/home/x1-lite/.gemini/antigravity/brain/3f709b0b-998e-40a9-ad8f-49432d1ecd2a/song_wuxia_npc_lineup_6cols_v2_1797068722243.jpg"
)
OUT_PATH = ROOT / "assets/art/chapter1_cast/park_unified_cast_6.webp"

COLS = 6
CELL_W = 256
CELL_H = 320
FOOT_Y = 306
TARGET_HEIGHTS = [282.0, 280.0, 262.0, 268.0, 260.0, 268.0]
LABELS = ["ye_zhixian", "xihu_musician", "tea_doctor", "uncle_liu", "su_ahe", "luo_songnian"]


def flood_matting_white_bg(rgb_im: Image.Image) -> Image.Image:
    """Convert exterior off-white background to transparent RGBA while keeping interior white clothes solid."""
    arr = np.asarray(rgb_im).astype(np.uint8)
    h, w, _ = arr.shape
    r = arr[:, :, 0].astype(np.int16)
    g = arr[:, :, 1].astype(np.int16)
    b = arr[:, :, 2].astype(np.int16)
    # Candidate background pixels: very bright and near-neutral grey/white
    lum_min = np.minimum(np.minimum(r, g), b)
    chroma = np.maximum(np.maximum(r, g), b) - lum_min
    is_bg_cand = (lum_min >= 234) & (chroma <= 24)

    bg_mask = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()
    for x in range(w):
        if is_bg_cand[0, x]:
            bg_mask[0, x] = True
            q.append((0, x))
        if is_bg_cand[h - 1, x]:
            bg_mask[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(h):
        if is_bg_cand[y, 0] and not bg_mask[y, 0]:
            bg_mask[y, 0] = True
            q.append((y, 0))
        if is_bg_cand[y, w - 1] and not bg_mask[y, w - 1]:
            bg_mask[y, w - 1] = True
            q.append((y, w - 1))

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg_mask[ny, nx] and is_bg_cand[ny, nx]:
                bg_mask[ny, nx] = True
                q.append((ny, nx))

    alpha = np.where(bg_mask, 0, 255).astype(np.uint8)
    # Softly de-fringe 1-px bright halo touching exterior background
    dilated = bg_mask.copy()
    dilated[1:, :] |= bg_mask[:-1, :]
    dilated[:-1, :] |= bg_mask[1:, :]
    dilated[:, 1:] |= bg_mask[:, :-1]
    dilated[:, :-1] |= bg_mask[:, 1:]
    fringe = (~bg_mask) & dilated & (lum_min >= 210) & (chroma <= 28)
    alpha[fringe] = np.clip((255 - lum_min[fringe]) * 4, 0, 220).astype(np.uint8)

    rgba = np.dstack([arr, alpha])
    return Image.fromarray(rgba, mode="RGBA")


def segment_6_columns(im: Image.Image) -> list[Image.Image]:
    """Extract each of the 6 characters via 2D connected-component clustering so diagonal swords never clip."""
    arr = np.asarray(im)
    mask = arr[:, :, 3] > 24
    h, w = mask.shape
    labels = np.zeros((h, w), dtype=np.int32)
    comps: list[tuple[int, int, int, int, int, int]] = []  # (area, cid, x0, y0, x1, y1)
    cid = 0
    for sy, sx in zip(*np.where(mask)):
        if labels[sy, sx] != 0:
            continue
        cid += 1
        q: deque[tuple[int, int]] = deque([(int(sy), int(sx))])
        labels[sy, sx] = cid
        area = 0
        x0 = x1 = int(sx)
        y0 = y1 = int(sy)
        while q:
            cy, cx = q.popleft()
            area += 1
            if cx < x0: x0 = cx
            if cx > x1: x1 = cx
            if cy < y0: y0 = cy
            if cy > y1: y1 = cy
            for ny in range(max(0, cy - 2), min(h, cy + 3)):
                for nx in range(max(0, cx - 2), min(w, cx + 3)):
                    if mask[ny, nx] and labels[ny, nx] == 0:
                        labels[ny, nx] = cid
                        q.append((ny, nx))
        comps.append((area, cid, x0, y0, x1 + 1, y1 + 1))

    # Keep the 6 main character bodies ordered left-to-right; discard tiny dust < 300px
    main = sorted([c for c in comps if c[0] >= 300], key=lambda c: -c[0])[:COLS]
    main = sorted(main, key=lambda c: (c[2] + c[4]) * 0.5)
    crops: list[Image.Image] = []
    for _, comp_id, x0, y0, x1, y1 in main:
        sub_rgba = arr[y0:y1, x0:x1].copy()
        sub_lbl = labels[y0:y1, x0:x1]
        sub_rgba[sub_lbl != comp_id, 3] = 0
        crops.append(Image.fromarray(sub_rgba, mode="RGBA"))
    return crops


def main() -> None:
    rgb = Image.open(DEFAULT_SRC).convert("RGB")
    rgba = flood_matting_white_bg(rgb)
    crops = segment_6_columns(rgba)

    atlas = Image.new("RGBA", (CELL_W * COLS, CELL_H), (0, 0, 0, 0))
    for i, crop in enumerate(crops):
        cw, ch = crop.size
        target_h = TARGET_HEIGHTS[i]
        scale = min((CELL_W - 16.0) / float(cw), target_h / float(ch))
        nw = max(1, int(round(cw * scale)))
        nh = max(1, int(round(ch * scale)))
        resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
        px = i * CELL_W + (CELL_W - nw) // 2
        py = FOOT_Y - nh
        atlas.alpha_composite(resized, (px, max(4, py)))
        print(f"col {i} {LABELS[i]:14s}: Rect2({px}, {max(4, py)}, {nw}, {nh}) src={cw}x{ch}")

    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    atlas.save(OUT_PATH, "WEBP", quality=82, method=6)
    print(f"Wrote {OUT_PATH.relative_to(ROOT)} {atlas.size} ({OUT_PATH.stat().st_size / 1024:.1f} KB)")


if __name__ == "__main__":
    main()
