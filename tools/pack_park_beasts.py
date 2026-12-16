#!/usr/bin/env python3
"""Pack Park Spirit Rabbit (row 0) + Bamboo Garden Snake (row 1) 4-pose combat sheets into:
  assets/art/chapter1_cast/hd2d_poses_park_beasts.webp (1024x512 RGBA, 4 cols x 2 rows of 256x256 cells, foot_y=244).
"""

from __future__ import annotations

import argparse
from pathlib import Path
from PIL import Image
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pack_character_locomotion import flood_matting_white_bg, place_normalized_cell, segment_strip


def pack_row(
    src_path: Path,
    cols: int,
    cell_w: int,
    cell_h: int,
    body_h: float,
    foot_y: int,
    label: str,
) -> list[Image.Image]:
    rgb = Image.open(src_path).convert("RGB")
    rgba = flood_matting_white_bg(rgb)
    frames = segment_strip(rgba, cols, label)
    return [place_normalized_cell(fr, cell_w, cell_h, body_h, foot_y) for fr in frames]


def main() -> None:
    parser = argparse.ArgumentParser(description="Pack 4-col Rabbit + Snake combat sprite atlas.")
    parser.add_argument("--rabbit-in", required=True, type=Path)
    parser.add_argument("--snake-in", required=True, type=Path)
    parser.add_argument(
        "--out",
        type=Path,
        default=Path(__file__).resolve().parents[1] / "assets/art/chapter1_cast/hd2d_poses_park_beasts.webp",
    )
    parser.add_argument("--cols", type=int, default=4)
    parser.add_argument("--cell-w", type=int, default=256)
    parser.add_argument("--cell-h", type=int, default=256)
    parser.add_argument("--body-h", type=float, default=196.0)
    parser.add_argument("--foot-y", type=int, default=244)
    args = parser.parse_args()

    rabbit_cells = pack_row(args.rabbit_in, args.cols, args.cell_w, args.cell_h, args.body_h, args.foot_y, "rabbit")
    snake_cells = pack_row(args.snake_in, args.cols, args.cell_w, args.cell_h, args.body_h, args.foot_y, "snake")

    sheet = Image.new("RGBA", (args.cell_w * args.cols, args.cell_h * 2), (0, 0, 0, 0))
    for i, cell in enumerate(rabbit_cells):
        sheet.alpha_composite(cell, (i * args.cell_w, 0))
    for i, cell in enumerate(snake_cells):
        sheet.alpha_composite(cell, (i * args.cell_w, args.cell_h))

    args.out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(args.out, "WEBP", quality=88, method=6)
    print(f"Packed park beasts atlas: {args.out} ({sheet.size[0]}x{sheet.size[1]}, {args.out.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
