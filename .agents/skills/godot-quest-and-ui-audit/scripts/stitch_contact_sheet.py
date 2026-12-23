#!/usr/bin/env python3
"""Stitch PNG UI audit screenshots into paginated high-res JPEG contact sheets."""
import argparse
import glob
import math
import os
import sys
from PIL import Image, ImageDraw, ImageFont


def load_label_font(size: int = 18):
    for p in (
        "/usr/share/fonts/dejavu-sans-fonts/DejaVuSans-Bold.ttf",
        "/usr/share/fonts/liberation-sans/LiberationSans-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    ):
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("input_dir")
    ap.add_argument("output_prefix")
    ap.add_argument("--cols", type=int, default=4)
    ap.add_argument("--thumb-w", type=int, default=560)
    ap.add_argument("--per-page", type=int, default=12)
    args = ap.parse_args()

    pngs = sorted(glob.glob(os.path.join(args.input_dir, "*.png")))
    if not pngs:
        print(f"No PNGs found in {args.input_dir}", file=sys.stderr)
        return 1

    os.makedirs(os.path.dirname(os.path.abspath(args.output_prefix)), exist_ok=True)
    font = load_label_font(16)
    cols = max(1, args.cols)
    thumb_w = max(240, args.thumb_w)
    bar_h = 26
    pad = 8

    pages = [pngs[i : i + args.per_page] for i in range(0, len(pngs), args.per_page)]
    for pi, batch in enumerate(pages, start=1):
        thumbs = []
        row_h_max = 0
        for p in batch:
            im = Image.open(p).convert("RGB")
            w, h = im.size
            th = max(120, int(round(h * (thumb_w / float(max(1, w))))))
            # Cap extreme tall aspect ratios
            if th > int(thumb_w * 0.72):
                th = int(thumb_w * 0.72)
            im = im.resize((thumb_w, th), Image.Resampling.LANCZOS)
            thumbs.append((os.path.basename(p).replace(".png", ""), f"{w}x{h}", im))
            row_h_max = max(row_h_max, th + bar_h)

        rows = math.ceil(len(thumbs) / float(cols))
        sheet_w = cols * thumb_w + (cols + 1) * pad
        sheet_h = rows * row_h_max + (rows + 1) * pad
        sheet = Image.new("RGB", (sheet_w, sheet_h), (24, 28, 26))
        draw = ImageDraw.Draw(sheet)

        for idx, (label, dims, im) in enumerate(thumbs):
            r = idx // cols
            c = idx % cols
            x = pad + c * (thumb_w + pad)
            y = pad + r * (row_h_max + pad)
            draw.rectangle([x, y, x + thumb_w, y + bar_h], fill=(42, 52, 48))
            draw.text((x + 6, y + 4), f"{label}  [{dims}]", fill=(244, 232, 198), font=font)
            sheet.paste(im, (x, y + bar_h))

        out_path = f"{args.output_prefix}_{pi}.jpg"
        sheet.save(out_path, "JPEG", quality=88)
        print(f"SHEET {out_path} ({len(thumbs)} frames, {sheet_w}x{sheet_h})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
