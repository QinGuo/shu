#!/usr/bin/env python3
"""Reusable packer for 2-row 6-column Walk + Run sprite sheets:
  Row 0: 6-frame right-facing Walk cycle
  Row 1: 6-frame right-facing Run cycle
Default geometry: 1536x576 RGBA WebP (6 cols x 2 rows of 256x288 cells, foot_y=276).
"""

from __future__ import annotations

import argparse
from collections import deque
from pathlib import Path
import numpy as np
from PIL import Image


def flood_matting_white_bg(rgb_im: Image.Image) -> Image.Image:
    """Convert exterior solid/off-white background to transparent RGBA while keeping white clothes solid."""
    arr = np.asarray(rgb_im).astype(np.uint8)
    h, w, _ = arr.shape
    r = arr[:, :, 0].astype(np.int16)
    g = arr[:, :, 1].astype(np.int16)
    b = arr[:, :, 2].astype(np.int16)
    lum_min = np.minimum(np.minimum(r, g), b)
    chroma = np.maximum(np.maximum(r, g), b) - lum_min
    is_bg_cand = (lum_min >= 236) & (chroma <= 26)

    bg_mask = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()
    for x in range(w):
        if is_bg_cand[0, x]:
            bg_mask[0, x] = True
            q.append((0, x))
        if is_bg_cand[h - 1, x] and not bg_mask[h - 1, x]:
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
    dilated = bg_mask.copy()
    dilated[1:, :] |= bg_mask[:-1, :]
    dilated[:-1, :] |= bg_mask[1:, :]
    dilated[:, 1:] |= bg_mask[:, :-1]
    dilated[:, :-1] |= bg_mask[:, 1:]
    fringe = (~bg_mask) & dilated & (lum_min >= 210) & (chroma <= 28)
    alpha[fringe] = np.clip((255 - lum_min[fringe]) * 4, 0, 220).astype(np.uint8)
    return Image.fromarray(np.dstack([arr, alpha]), mode="RGBA")


def segment_strip(im: Image.Image, cols: int, label: str) -> list[Image.Image]:
    """Extract `cols` character frames via 2D connected components, merging nearby stray ribbons/tassels."""
    arr = np.asarray(im)
    mask = arr[:, :, 3] > 24
    h, w = mask.shape

    labels = np.zeros((h, w), dtype=np.int32)
    comps: list[tuple[int, int, int, int, int, int]] = []
    candidates: list[tuple[int, int, int, int, int, int]] = []

    for r in (4, 3, 2, 1):
        labels = np.zeros((h, w), dtype=np.int32)
        comps = []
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
                if cx < x0:
                    x0 = cx
                if cx > x1:
                    x1 = cx
                if cy < y0:
                    y0 = cy
                if cy > y1:
                    y1 = cy
                for ny in range(max(0, cy - r), min(h, cy + r + 1)):
                    for nx in range(max(0, cx - r), min(w, cx + r + 1)):
                        if mask[ny, nx] and labels[ny, nx] == 0:
                            labels[ny, nx] = cid
                            q.append((ny, nx))
            comps.append((area, cid, x0, y0, x1 + 1, y1 + 1))

        candidates = sorted([c for c in comps if c[0] >= 400], key=lambda c: -c[0])
        if len(candidates) >= cols:
            break

    # Select the `cols` largest components above dust threshold, sorted left-to-right.
    if len(candidates) < cols:
        raise RuntimeError(f"[{label}] Expected {cols} frames, only found {len(candidates)} components >= 400px")

    main = sorted(candidates[:cols], key=lambda c: (c[2] + c[4]) * 0.5)
    main_ids = [c[1] for c in main]
    merged_map: dict[int, list[int]] = {mid: [mid] for mid in main_ids}
    merged_boxes: dict[int, list[int]] = {c[1]: [c[2], c[3], c[4], c[5]] for c in main}

    # Re-attach small detached hair/ribbon/scabbard fragments within 18px of any main frame bbox.
    for area, small_id, sx0, sy0, sx1, sy1 in comps:
        if small_id in merged_map or area < 12:
            continue
        scx = (sx0 + sx1) * 0.5
        scy = (sy0 + sy1) * 0.5
        best_mid = -1
        best_dist = 18.0
        for mid in main_ids:
            mx0, my0, mx1, my1 = merged_boxes[mid]
            dx = max(0.0, mx0 - scx, scx - mx1)
            dy = max(0.0, my0 - scy, scy - my1)
            dist = (dx * dx + dy * dy) ** 0.5
            if dist <= best_dist:
                best_dist = dist
                best_mid = mid
        if best_mid != -1:
            merged_map[best_mid].append(small_id)
            bx = merged_boxes[best_mid]
            bx[0] = min(bx[0], sx0)
            bx[1] = min(bx[1], sy0)
            bx[2] = max(bx[2], sx1)
            bx[3] = max(bx[3], sy1)

    crops: list[Image.Image] = []
    for mid in main_ids:
        x0, y0, x1, y1 = merged_boxes[mid]
        sub_rgba = arr[y0:y1, x0:x1].copy()
        sub_lbl = labels[y0:y1, x0:x1]
        keep = np.isin(sub_lbl, merged_map[mid])
        sub_rgba[~keep, 3] = 0
        crops.append(Image.fromarray(sub_rgba, mode="RGBA"))
    return crops


def place_normalized_cell(
    frame_im: Image.Image,
    cell_w: int,
    cell_h: int,
    target_h: float,
    foot_y: int,
) -> Image.Image:
    """Scale uniformly to `target_h`, center middle torso X, and anchor bottom foot pixel at `foot_y`."""
    arr = np.asarray(frame_im)
    ys, xs = np.where(arr[:, :, 3] > 20)
    if len(xs) == 0:
        return Image.new("RGBA", (cell_w, cell_h), (0, 0, 0, 0))
    crop = frame_im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    cw, ch = crop.size
    scale = min(target_h / max(1.0, float(ch)), float(cell_w - 16) / max(1.0, float(cw)))
    nw = max(1, int(round(cw * scale)))
    nh = max(1, int(round(ch * scale)))
    resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)

    # Torso X centroid across the middle 30%..70% vertical band keeps head/body locked during stride.
    rarr = np.asarray(resized)
    y_lo = int(nh * 0.30)
    y_hi = max(y_lo + 1, int(nh * 0.70))
    torso_alpha = rarr[y_lo:y_hi, :, 3] > 24
    _, txs = np.where(torso_alpha)
    torso_cx = float(txs.mean()) if len(txs) > 0 else nw * 0.5

    px = int(round(cell_w * 0.5 - torso_cx))
    px = max(8, min(cell_w - 8 - nw, px))
    py = foot_y - nh
    if py < 4:
        py = 4

    cell = Image.new("RGBA", (cell_w, cell_h), (0, 0, 0, 0))
    cell.alpha_composite(resized, (px, py))
    return cell


def pack_row(
    src_path: Path,
    cols: int,
    cell_w: int,
    cell_h: int,
    target_h: float,
    foot_y: int,
    label: str,
) -> list[Image.Image]:
    rgb = Image.open(src_path).convert("RGB")
    rgba = flood_matting_white_bg(rgb)
    frames = segment_strip(rgba, cols, label)
    return [place_normalized_cell(fr, cell_w, cell_h, target_h, foot_y) for fr in frames]


def main() -> None:
    parser = argparse.ArgumentParser(description="Pack 6-col Walk + 6-col Run RGBA WebP locomotion atlas.")
    parser.add_argument("--walk-in", required=True, type=Path)
    parser.add_argument("--run-in", required=True, type=Path)
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("--cell-w", type=int, default=256)
    parser.add_argument("--cell-h", type=int, default=288)
    parser.add_argument("--cols", type=int, default=6)
    parser.add_argument("--body-h", type=float, default=236.0)
    parser.add_argument("--run-body-h", type=float, default=224.0)
    parser.add_argument("--foot-y", type=int, default=276)
    args = parser.parse_args()

    walk_cells = pack_row(args.walk_in, args.cols, args.cell_w, args.cell_h, args.body_h, args.foot_y, "walk")
    run_cells = pack_row(args.run_in, args.cols, args.cell_w, args.cell_h, args.run_body_h, args.foot_y, "run")

    sheet = Image.new("RGBA", (args.cell_w * args.cols, args.cell_h * 2), (0, 0, 0, 0))
    for i, cell in enumerate(walk_cells):
        sheet.alpha_composite(cell, (i * args.cell_w, 0))
    for i, cell in enumerate(run_cells):
        sheet.alpha_composite(cell, (i * args.cell_w, args.cell_h))

    args.out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(args.out, "WEBP", quality=88, method=6)
    print(f"Packed locomotion atlas: {args.out} ({sheet.size[0]}x{sheet.size[1]}, {args.out.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
