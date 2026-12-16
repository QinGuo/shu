#!/usr/bin/env python3
"""Generate 7-pose articulated HD-2D combat, guard, recoil & dorsal turn atlases
for the remaining 9 Chapter 1 & Chapter 2 battle fighters, split into 3 WebGL-safe
atlases (each 3 rows x 7 columns = 3584 x 1632, strictly <= 4096 px):

  1. assets/art/chapter1_cast/hd2d_poses_allies.webp
       Row 0: xiaotang       (Tangmen silver-needle & herb-jade trails, facing +1)
       Row 1: yunzhou        (Bamboo-fan wind & ink-array swirls, facing +1)
       Row 2: guantao        (Shushan pine-emerald sword-qi arcs, facing -1)
  2. assets/art/chapter1_cast/hd2d_poses_rivals.webp
       Row 0: lu_chenzhou    (Qingcheng crimson heavy-sabre cleaves, facing -1)
       Row 1: xie_qingqiu    (West-Lake cyan-gold sword & fan ripples, facing -1)
       Row 2: xihu_sword     (Misty azure Jiangnan sword streaks, facing -1)
  3. assets/art/chapter1_cast/hd2d_poses_bosses.webp
       Row 0: boss_xuanxiao  (Wentian molten-gold relic greatsword arcs, facing -1)
       Row 1: boss_cangyuan  (Celestial cyan-gold ancient sword arcs, facing -1)
       Row 2: jinjiang_archer (Golden bowstring pulse & piercing arrow trails, facing -1)

Columns (0..6):
  0: windup       1: strike_a     2: strike_b     3: finisher
  4: turn_back    5: guard_brace  6: hit_recoil
"""

import hashlib
import json
import subprocess
import tempfile
from pathlib import Path
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter, ImageOps

ROOT = Path(__file__).resolve().parents[1]
CAST_DIR = ROOT / "assets" / "art" / "chapter1_cast"
OUT_JSON = CAST_DIR / "hd2d_poses_cast2_source.json"

CELL_W = 512
CELL_H = 544
REGION_H = 526
FOOT_Y = 524
SPINE_X = 256
BODY_SCALE = 0.43
BODY_PX = 1000.0 * BODY_SCALE  # 430.0 — matches full-height 1000px idle standees 1:1


def render_svg_overlay(svg_body: str, width: int = CELL_W, height: int = CELL_H) -> Image.Image:
    svg = (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
        f'viewBox="0 0 {width} {height}">\n{svg_body}\n</svg>'
    )
    with tempfile.TemporaryDirectory() as tmp:
        svg_p = Path(tmp) / "overlay.svg"
        png_p = Path(tmp) / "overlay.png"
        svg_p.write_text(svg, encoding="utf-8")
        subprocess.run(
            [
                "inkscape",
                str(svg_p),
                "--export-type=png",
                f"--export-filename={png_p}",
                f"--export-width={width}",
                f"--export-height={height}",
            ],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        return Image.open(png_p).convert("RGBA")


def _ramp(y0: float, y1: float, x: np.ndarray) -> np.ndarray:
    if abs(y1 - y0) < 1e-5:
        return np.zeros_like(x, dtype=np.float32)
    t = np.clip((x - y0) / (y1 - y0), 0.0, 1.0)
    return (t * t * (3.0 - 2.0 * t)).astype(np.float32)


def _bilinear_warp_rgba(im: Image.Image, src_x: np.ndarray, src_y: np.ndarray) -> Image.Image:
    arr = np.asarray(im, dtype=np.float32)
    h, w, _ = arr.shape
    alpha = arr[:, :, 3:4] / 255.0
    premult = np.concatenate([arr[:, :, :3] * alpha, arr[:, :, 3:4]], axis=2)

    valid = (src_x >= 0.0) & (src_x <= w - 1.001) & (src_y >= 0.0) & (src_y <= h - 1.001)
    sx = np.clip(src_x, 0.0, w - 1.001)
    sy = np.clip(src_y, 0.0, h - 1.001)

    x0 = np.floor(sx).astype(np.int32)
    y0 = np.floor(sy).astype(np.int32)
    x1 = np.minimum(x0 + 1, w - 1)
    y1 = np.minimum(y0 + 1, h - 1)

    fx = (sx - x0)[..., None]
    fy = (sy - y0)[..., None]

    interp = (
        premult[y0, x0] * (1.0 - fx) * (1.0 - fy)
        + premult[y0, x1] * fx * (1.0 - fy)
        + premult[y1, x0] * (1.0 - fx) * fy
        + premult[y1, x1] * fx * fy
    )
    interp *= valid[..., None]

    out_a = np.clip(interp[:, :, 3:4], 0.0, 255.0)
    safe_a = np.maximum(out_a / 255.0, 1e-4)
    out_rgb = np.where(out_a > 0.5, np.clip(interp[:, :, :3] / safe_a, 0.0, 255.0), 0.0)
    out = np.concatenate([out_rgb, out_a], axis=2).astype(np.uint8)
    return Image.fromarray(out, mode="RGBA")


def _eval_spine_disp(
    xx: np.ndarray,
    yy: np.ndarray,
    *,
    hip_y: float,
    chest_y: float,
    neck_y: float,
    crouch_px: float,
    pelvis_dx: float,
    chest_dx: float,
    head_dx: float,
    head_dy: float,
) -> tuple[np.ndarray, np.ndarray]:
    above_foot = _ramp(float(FOOT_Y), hip_y, yy)
    dy = crouch_px * above_foot + head_dy * _ramp(neck_y + 24.0, neck_y - 36.0, yy)

    w_hip = _ramp(float(FOOT_Y), hip_y, yy)
    w_chest = _ramp(hip_y, chest_y, yy)
    w_head = _ramp(chest_y, neck_y - 26.0, yy)
    dx = (
        pelvis_dx * w_hip * (1.0 - w_chest)
        + chest_dx * w_chest * (1.0 - w_head)
        + head_dx * w_head
    )
    return dx, dy


def articulate_fighter_pose(
    im: Image.Image,
    *,
    facing: float,
    leg_split_x: float = float(SPINE_X),
    leg_top_y: float = 412.0,
    hip_y: float = 382.0,
    chest_y: float = 278.0,
    neck_y: float = 205.0,
    crouch_px: float = 0.0,
    pelvis_dx: float = 0.0,
    chest_dx: float = 0.0,
    head_dx: float = 0.0,
    head_dy: float = 0.0,
    lead_foot_dx: float = 0.0,
    lead_foot_lift: float = 0.0,
    rear_foot_dx: float = 0.0,
    rear_foot_lift: float = 0.0,
) -> tuple[Image.Image, callable]:
    w, h = im.size
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)

    dx_base, dy_base = _eval_spine_disp(
        xx,
        yy,
        hip_y=hip_y,
        chest_y=chest_y,
        neck_y=neck_y,
        crouch_px=crouch_px,
        pelvis_dx=pelvis_dx,
        chest_dx=chest_dx,
        head_dx=head_dx,
        head_dy=head_dy,
    )

    src_arr = np.asarray(im, dtype=np.float32)
    upper_mask = _ramp(leg_top_y + 16.0, leg_top_y - 8.0, yy)
    lower_mask = 1.0 - upper_mask

    upper_arr = src_arr.copy()
    upper_arr[:, :, 3] *= upper_mask
    upper_im = Image.fromarray(upper_arr.astype(np.uint8), mode="RGBA")

    left_leg_arr = src_arr.copy()
    left_leg_arr[:, :, 3] *= lower_mask * (xx < leg_split_x).astype(np.float32)
    left_leg_im = Image.fromarray(left_leg_arr.astype(np.uint8), mode="RGBA")

    right_leg_arr = src_arr.copy()
    right_leg_arr[:, :, 3] *= lower_mask * (xx >= leg_split_x).astype(np.float32)
    right_leg_im = Image.fromarray(right_leg_arr.astype(np.uint8), mode="RGBA")

    if facing > 0:
        left_dx, left_lift = rear_foot_dx, rear_foot_lift
        right_dx, right_lift = lead_foot_dx, lead_foot_lift
    else:
        left_dx, left_lift = lead_foot_dx, lead_foot_lift
        right_dx, right_lift = rear_foot_dx, rear_foot_lift

    leg_swing_w = _ramp(leg_top_y - 10.0, float(FOOT_Y) - 10.0, yy)

    warped_upper = _bilinear_warp_rgba(upper_im, xx - dx_base, yy - dy_base)
    warped_left = _bilinear_warp_rgba(
        left_leg_im,
        xx - (dx_base + leg_swing_w * left_dx),
        yy - (dy_base - leg_swing_w * left_lift),
    )
    warped_right = _bilinear_warp_rgba(
        right_leg_im,
        xx - (dx_base + leg_swing_w * right_dx),
        yy - (dy_base - leg_swing_w * right_lift),
    )

    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    if facing > 0:
        out.alpha_composite(warped_left)
        out.alpha_composite(warped_right)
    else:
        out.alpha_composite(warped_right)
        out.alpha_composite(warped_left)
    out.alpha_composite(warped_upper)

    def map_pt(px: float, py: float) -> tuple[float, float]:
        px_arr = np.array([[px]], dtype=np.float32)
        py_arr = np.array([[py]], dtype=np.float32)
        dx_p, dy_p = _eval_spine_disp(
            px_arr,
            py_arr,
            hip_y=hip_y,
            chest_y=chest_y,
            neck_y=neck_y,
            crouch_px=crouch_px,
            pelvis_dx=pelvis_dx,
            chest_dx=chest_dx,
            head_dx=head_dx,
            head_dy=head_dy,
        )
        return (float(px + dx_p[0, 0]), float(py + dy_p[0, 0]))

    return out, map_pt


def paste_clipped_to_alpha(dst: Image.Image, patch: Image.Image, pos: tuple[int, int]) -> None:
    temp = Image.new("RGBA", dst.size, (0, 0, 0, 0))
    temp.paste(patch, pos)
    dst_arr = np.asarray(dst)
    tmp_arr = np.asarray(temp).copy()
    tmp_arr[:, :, 3] = np.minimum(tmp_arr[:, :, 3], dst_arr[:, :, 3])
    dst.alpha_composite(Image.fromarray(tmp_arr, mode="RGBA"))


def tint_hit_grimace(im: Image.Image, head_cx: float, head_cy: float, rx: int = 34, ry: int = 24) -> Image.Image:
    overlay = render_svg_overlay(f"""
    <defs>
      <radialGradient id="hitFlush" cx="0.5" cy="0.5" r="0.5">
        <stop offset="0%" stop-color="#3c1b24" stop-opacity="0.32"/>
        <stop offset="70%" stop-color="#6b2331" stop-opacity="0.14"/>
        <stop offset="100%" stop-color="#6b2331" stop-opacity="0.0"/>
      </radialGradient>
    </defs>
    <ellipse cx="{head_cx:.1f}" cy="{head_cy:.1f}" rx="{rx}" ry="{ry}" fill="url(#hitFlush)"/>
    """)
    out = im.copy()
    paste_clipped_to_alpha(out, overlay, (0, 0))
    return out


def mirror_quilt_half(src: Image.Image, spine_x: int, take_left: bool = True, feather_px: int = 16, squeeze_x: float = 0.90) -> Image.Image:
    w, h = src.size
    mirrored = ImageOps.mirror(src)
    aligned_mirror = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    dx = 2 * spine_x - w
    aligned_mirror.paste(mirrored, (dx, 0))

    blend_mask = Image.new("L", (w, h), 0)
    draw = ImageDraw.Draw(blend_mask)
    for x in range(w):
        t = (x - (spine_x - feather_px)) / float(max(1, 2 * feather_px))
        t = max(0.0, min(1.0, t))
        val = round(255 * (1.0 - t if take_left else t))
        draw.line([(x, 0), (x, h)], fill=val)

    out = Image.composite(src, aligned_mirror, blend_mask)
    if abs(squeeze_x - 1.0) > 0.005:
        nw = round(w * squeeze_x)
        scaled = out.resize((nw, h), Image.LANCZOS)
        centered = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        centered.alpha_composite(scaled, (SPINE_X - round(spine_x * squeeze_x), 0))
        return centered
    return out


def build_dorsal_back_stance(base_cell: Image.Image, facing: float, hair_rgb: str, sash_rgb: str) -> Image.Image:
    """Create a cohesive painterly dorsal back-view centered cleanly on torso spine with zero protruding weapon horns."""
    # Trim far protruding weapon/ponytail wings cleanly beyond +/-68px from SPINE_X before symmetric quilting
    arr = np.asarray(base_cell, dtype=np.float32).copy()
    yy, xx = np.mgrid[0:CELL_H, 0:CELL_W].astype(np.float32)
    wing_fade = 1.0 - _ramp(64.0, 92.0, np.abs(xx - float(SPINE_X)))
    arr[:, :, 3] *= wing_fade
    torso_trimmed = Image.fromarray(arr.astype(np.uint8), mode="RGBA")

    take_left = facing > 0.0
    back_q = mirror_quilt_half(torso_trimmed, SPINE_X, take_left=take_left, feather_px=12, squeeze_x=0.88)

    # Gently shade silhouette like dusk/backlit cloaks & hair instead of opaque circles
    r, g, b, a = back_q.split()
    rgb_im = Image.merge("RGB", (r, g, b))
    rgb_im = ImageEnhance.Brightness(rgb_im).enhance(0.68)
    r2, g2, b2 = rgb_im.split()
    back_q = Image.merge("RGBA", (r2, g2, b2, a))

    dark_ov = render_svg_overlay(f"""
    <defs>
      <linearGradient id="backHair" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="{hair_rgb}" stop-opacity="0.72"/>
        <stop offset="42%" stop-color="{hair_rgb}" stop-opacity="0.34"/>
        <stop offset="100%" stop-color="#0b1014" stop-opacity="0.08"/>
      </linearGradient>
    </defs>
    <rect x="0" y="95" width="{CELL_W}" height="150" fill="url(#backHair)"/>
    <path d="M {SPINE_X - 24} 312 Q {SPINE_X} 323 {SPINE_X + 24} 312" fill="none" stroke="{sash_rgb}" stroke-width="4" stroke-opacity="0.75" stroke-linecap="round"/>
    """)
    paste_clipped_to_alpha(back_q, dark_ov, (0, 0))
    return back_q


def prepare_cell_base(src_path: Path, facing: float) -> tuple[Image.Image, float]:
    """Scale character uniformly by BODY_SCALE (0.43), anchor boots flush at FOOT_Y=524 centered around SPINE_X=256."""
    src = Image.open(src_path).convert("RGBA")
    arr = np.asarray(src)
    ys, xs = np.where(arr[:, :, 3] > 20)
    y1 = int(ys.max())
    bot_xs = xs[ys >= int(ys.min() + (y1 - ys.min()) * 0.85)]
    boot_cx = float(bot_xs.mean()) if len(bot_xs) else src.width * 0.5

    nw = max(16, round(src.width * BODY_SCALE))
    nh = max(16, round(src.height * BODY_SCALE))
    resized = src.resize((nw, nh), Image.LANCZOS)

    px = round(SPINE_X - boot_cx * BODY_SCALE)
    py = FOOT_Y - round(y1 * BODY_SCALE)
    # Clamp horizontally only if extreme weapon overhang would cross cell edge
    px = max(-10, min(CELL_W - nw + 10, px))

    cell = Image.new("RGBA", (CELL_W, CELL_H), (0, 0, 0, 0))
    cell.alpha_composite(resized, (px, py))
    # Return true head center Y in scaled cell coordinates
    head_cy = py + (ys.min() + (y1 - ys.min()) * 0.22) * BODY_SCALE
    return cell, head_cy


def _fx_overlay_for_pose(
    pose_key: str,
    facing: float,
    qi_hex: str,
    edge_hex: str,
    accent_hex: str,
    style: str,
    cx: float,
    cy: float,
) -> Image.Image:
    """Paint Song-ink sword/needle/fan/bow arcs matched to pose choreography."""
    dir_s = 1.0 if facing >= 0.0 else -1.0
    front_x = cx + dir_s * 96.0
    back_x = cx - dir_s * 54.0

    svg_parts = [
        f"""
        <defs>
          <linearGradient id="qiSlash" x1="0" y1="0" x2="1" y2="0.2">
            <stop offset="0%" stop-color="{qi_hex}" stop-opacity="0.10"/>
            <stop offset="55%" stop-color="{edge_hex}" stop-opacity="0.92"/>
            <stop offset="100%" stop-color="#ffffff" stop-opacity="0.98"/>
          </linearGradient>
          <radialGradient id="qiAura" cx="0.5" cy="0.5" r="0.5">
            <stop offset="0%" stop-color="#ffffff" stop-opacity="0.88"/>
            <stop offset="45%" stop-color="{qi_hex}" stop-opacity="0.55"/>
            <stop offset="100%" stop-color="{qi_hex}" stop-opacity="0.0"/>
          </radialGradient>
        </defs>
        """
    ]

    if pose_key == "windup":
        gx = cx - dir_s * 24.0
        gy = cy + 28.0
        svg_parts.append(
            f'<circle cx="{gx:.1f}" cy="{gy:.1f}" r="42" fill="url(#qiAura)"/>'
            f'<path d="M {gx - 38:.1f} {gy:.1f} A 38 38 0 1 1 {gx + 36:.1f} {gy + 12:.1f}" fill="none" stroke="{accent_hex}" stroke-width="3.5" stroke-opacity="0.85" stroke-linecap="round"/>'
        )
    elif pose_key == "strike_a":
        if style == "bow":
            # Piercing golden arrow streak + taut spirit arc
            tx = cx + dir_s * 188.0
            sx = cx - dir_s * 12.0
            svg_parts.append(
                f'<line x1="{sx:.1f}" y1="{cy - 12:.1f}" x2="{tx:.1f}" y2="{cy - 12:.1f}" stroke="{qi_hex}" stroke-width="6" stroke-linecap="round" stroke-opacity="0.72"/>'
                f'<line x1="{sx + dir_s * 24:.1f}" y1="{cy - 12:.1f}" x2="{tx:.1f}" y2="{cy - 12:.1f}" stroke="#ffffff" stroke-width="2.6" stroke-linecap="round"/>'
                f'<polygon points="{tx:.1f},{cy - 12:.1f} {tx - dir_s * 22:.1f},{cy - 21:.1f} {tx - dir_s * 16:.1f},{cy - 12:.1f} {tx - dir_s * 22:.1f},{cy - 3:.1f}" fill="#fff6cf"/>'
            )
        elif style == "needles":
            for dy_off, ang in [(-28, -8), (0, 0), (26, 7)]:
                sx = cx + dir_s * 14.0
                ex = front_x + dir_s * 96.0
                ey = cy + dy_off + ang
                svg_parts.append(
                    f'<line x1="{sx:.1f}" y1="{cy + dy_off:.1f}" x2="{ex:.1f}" y2="{ey:.1f}" stroke="{qi_hex}" stroke-width="4.2" stroke-opacity="0.78" stroke-linecap="round"/>'
                    f'<line x1="{sx + dir_s * 26:.1f}" y1="{cy + dy_off + ang*0.3:.1f}" x2="{ex:.1f}" y2="{ey:.1f}" stroke="#ffffff" stroke-width="2.0" stroke-linecap="round"/>'
                )
        else:
            svg_parts.append(
                f'<path d="M {back_x:.1f} {cy - 44:.1f} Q {cx + dir_s * 92:.1f} {cy - 14:.1f} {front_x + dir_s * 74:.1f} {cy + 46:.1f} '
                f'Q {cx + dir_s * 68:.1f} {cy + 8:.1f} {back_x:.1f} {cy - 34:.1f} Z" fill="url(#qiSlash)" stroke="{accent_hex}" stroke-width="2.2"/>'
            )
    elif pose_key == "strike_b":
        # Rising diagonal sweep across foreground
        svg_parts.append(
            f'<path d="M {back_x:.1f} {cy + 62:.1f} Q {cx + dir_s * 88:.1f} {cy - 18:.1f} {front_x + dir_s * 68:.1f} {cy - 98:.1f} '
            f'Q {cx + dir_s * 54:.1f} {cy - 4:.1f} {back_x + dir_s * 12:.1f} {cy + 50:.1f} Z" fill="url(#qiSlash)" stroke="#ffffff" stroke-width="2.0"/>'
            f'<path d="M {cx + dir_s * 20:.1f} {cy + 30:.1f} Q {cx + dir_s * 112:.1f} {cy - 30:.1f} {front_x + dir_s * 82:.1f} {cy - 110:.1f}" fill="none" stroke="{accent_hex}" stroke-width="3.0" stroke-opacity="0.80" stroke-linecap="round"/>'
        )
    elif pose_key == "finisher":
        # Dramatic double crescent burst + spirit ring
        svg_parts.append(
            f'<ellipse cx="{cx + dir_s * 58:.1f}" cy="{cy - 8:.1f}" rx="112" ry="64" transform="rotate({-18 * dir_s:.1f} {cx + dir_s * 58:.1f} {cy - 8:.1f})" fill="none" stroke="{qi_hex}" stroke-width="7.5" stroke-opacity="0.65"/>'
            f'<path d="M {back_x - dir_s * 16:.1f} {cy - 78:.1f} Q {front_x + dir_s * 42:.1f} {cy - 22:.1f} {front_x + dir_s * 88:.1f} {cy + 66:.1f} '
            f'Q {cx + dir_s * 78:.1f} {cy + 4:.1f} {back_x - dir_s * 16:.1f} {cy - 64:.1f} Z" fill="url(#qiSlash)"/>'
            f'<circle cx="{front_x + dir_s * 26:.1f}" cy="{cy - 14:.1f}" r="36" fill="url(#qiAura)"/>'
        )
    elif pose_key == "guard_brace":
        bx = cx + dir_s * 58.0
        svg_parts.append(
            f'<path d="M {bx - dir_s * 18:.1f} {cy - 86:.1f} Q {bx + dir_s * 44:.1f} {cy:.1f} {bx - dir_s * 16:.1f} {cy + 92:.1f}" '
            f'fill="none" stroke="{qi_hex}" stroke-width="8.5" stroke-opacity="0.72" stroke-linecap="round"/>'
            f'<path d="M {bx - dir_s * 14:.1f} {cy - 76:.1f} Q {bx + dir_s * 36:.1f} {cy:.1f} {bx - dir_s * 12:.1f} {cy + 82:.1f}" '
            f'fill="none" stroke="#ffffff" stroke-width="3.0" stroke-opacity="0.92" stroke-linecap="round"/>'
        )

    if len(svg_parts) <= 1:
        return Image.new("RGBA", (CELL_W, CELL_H), (0, 0, 0, 0))
    return render_svg_overlay("\n".join(svg_parts))


def build_7_poses_for_character(cfg: dict) -> list[tuple[str, Image.Image]]:
    cid = cfg["id"]
    facing = float(cfg["facing"])
    d = 1.0 if facing >= 0.0 else -1.0
    base_cell, head_cy = prepare_cell_base(CAST_DIR / cfg["file"], facing)

    specs = [
        ("windup",      dict(crouch_px=22.0,  pelvis_dx=-d*12.0, chest_dx=-d*24.0, head_dx=-d*18.0, head_dy=6.0,   lead_foot_dx=-d*8.0,  rear_foot_dx=-d*14.0)),
        ("strike_a",    dict(crouch_px=14.0,  pelvis_dx=d*16.0,  chest_dx=d*34.0,  head_dx=d*26.0,  head_dy=4.0,   lead_foot_dx=d*26.0,  rear_foot_dx=-d*20.0)),
        ("strike_b",    dict(crouch_px=-6.0,  pelvis_dx=d*10.0,  chest_dx=d*22.0,  head_dx=d*14.0,  head_dy=-10.0, lead_foot_dx=d*18.0,  lead_foot_lift=8.0, rear_foot_dx=-d*16.0)),
        ("finisher",    dict(crouch_px=28.0,  pelvis_dx=d*22.0,  chest_dx=d*44.0,  head_dx=d*34.0,  head_dy=10.0,  lead_foot_dx=d*34.0,  rear_foot_dx=-d*26.0)),
        ("turn_back",   None),
        ("guard_brace", dict(crouch_px=20.0,  pelvis_dx=-d*8.0,  chest_dx=-d*12.0, head_dx=-d*6.0,  head_dy=8.0,   lead_foot_dx=d*14.0,  rear_foot_dx=-d*14.0)),
        ("hit_recoil",  dict(crouch_px=12.0,  pelvis_dx=-d*14.0, chest_dx=-d*34.0, head_dx=-d*46.0, head_dy=-8.0,  lead_foot_dx=d*16.0,  lead_foot_lift=14.0, rear_foot_dx=-d*20.0)),
    ]

    out: list[tuple[str, Image.Image]] = []
    for p_key, p_kw in specs:
        if p_key == "turn_back":
            im = build_dorsal_back_stance(base_cell, facing, cfg["hair_rgb"], cfg["sash_rgb"])
            out.append((f"{cid}_{p_key}", im))
            continue

        im, mp = articulate_fighter_pose(base_cell, facing=facing, **p_kw)
        if p_key == "hit_recoil":
            hx, hy = mp(float(SPINE_X), head_cy)
            im = tint_hit_grimace(im, hx, hy)
        else:
            cx, cy = mp(float(SPINE_X), 318.0)
            fx = _fx_overlay_for_pose(
                p_key, facing, cfg["qi_hex"], cfg["edge_hex"], cfg["accent_hex"], cfg["style"], cx, cy
            )
            im.alpha_composite(fx)
        out.append((f"{cid}_{p_key}", im))
    return out


GROUPS = [
    {
        "filename": "hd2d_poses_allies.webp",
        "purpose": "7-pose articulated HD-2D combat atlases for Tang Xiaotang, Gu Yunzhou, and Master Yu Guantao.",
        "chars": [
            {"id": "xiaotang", "file": "disciple_xiaotang.webp", "facing": 1.0, "style": "needles", "qi_hex": "#7ef5d0", "edge_hex": "#c8fff0", "accent_hex": "#e86452", "hair_rgb": "#4b2c22", "sash_rgb": "#90cbb2"},
            {"id": "yunzhou",  "file": "disciple_yunzhou.webp",  "facing": 1.0, "style": "sword",   "qi_hex": "#7ad8ff", "edge_hex": "#d8f6ff", "accent_hex": "#e2cf88", "hair_rgb": "#23252c", "sash_rgb": "#7eb0d4"},
            {"id": "guantao",  "file": "uncle_guantao.webp",     "facing": -1.0,"style": "sword",   "qi_hex": "#6ee8a8", "edge_hex": "#d4ffea", "accent_hex": "#f2cf78", "hair_rgb": "#2d3236", "sash_rgb": "#4d8a6e"},
        ],
    },
    {
        "filename": "hd2d_poses_rivals.webp",
        "purpose": "7-pose articulated HD-2D combat atlases for Lu Chenzhou, Xie Qingqiu, and Xihu Swordsman.",
        "chars": [
            {"id": "lu_chenzhou", "file": "enemy_lu_chenzhou.webp",   "facing": -1.0, "style": "blade", "qi_hex": "#ff4060", "edge_hex": "#ffb8c4", "accent_hex": "#ffcf70", "hair_rgb": "#1d1a20", "sash_rgb": "#b04842"},
            {"id": "xie_qingqiu", "file": "enemy_xie_qingqiu.webp",   "facing": -1.0, "style": "sword", "qi_hex": "#66ecff", "edge_hex": "#d6fcff", "accent_hex": "#b8e4c8", "hair_rgb": "#1d2229", "sash_rgb": "#7ec6cf"},
            {"id": "xihu_sword",  "file": "enemy_xihu_swordsman.webp","facing": -1.0, "style": "sword", "qi_hex": "#72e2d4", "edge_hex": "#d4fff8", "accent_hex": "#a8d2c8", "hair_rgb": "#1a2028", "sash_rgb": "#68a89f"},
        ],
    },
    {
        "filename": "hd2d_poses_bosses.webp",
        "purpose": "7-pose articulated HD-2D combat atlases for Boss Xuanxiao, Boss Cangyuan, and Jinjiang Archer.",
        "chars": [
            {"id": "boss_xuanxiao",   "file": "boss_xuanxiao.webp",         "facing": -1.0, "style": "blade", "qi_hex": "#ffcf52", "edge_hex": "#fff4b8", "accent_hex": "#ff7c3a", "hair_rgb": "#1c2026", "sash_rgb": "#e4ba5e"},
            {"id": "boss_cangyuan",   "file": "boss_cangyuan.webp",         "facing": -1.0, "style": "blade", "qi_hex": "#66e8ff", "edge_hex": "#e8ffff", "accent_hex": "#ffd674", "hair_rgb": "#1c222a", "sash_rgb": "#6fd8dc"},
            {"id": "jinjiang_archer", "file": "enemy_jinjiang_archer.webp", "facing": -1.0, "style": "bow",   "qi_hex": "#ffbc48", "edge_hex": "#fff0b8", "accent_hex": "#ff8e3a", "hair_rgb": "#36281c", "sash_rgb": "#c89048"},
        ],
    },
]


def main() -> None:
    CAST_DIR.mkdir(parents=True, exist_ok=True)
    provenance = {
        "purpose": "Full 7-pose articulated HD-2D combat atlases for 9 fighters across 3 WebGL-safe atlases (3584x1632 each).",
        "generator": "tools/render_hd2d_cast2_poses.py",
        "license": "Original Shu repository character artwork + C1 split-limb skeletal mesh articulation, painterly dorsal quilting & Song-ink SVG weapon trails.",
        "cell_size": [CELL_W, CELL_H],
        "region_height": REGION_H,
        "foot_y_in_cell": FOOT_Y,
        "spine_x_in_cell": SPINE_X,
        "body_px": BODY_PX,
        "sheets": {},
    }

    for grp in GROUPS:
        cols = 7
        rows_cnt = len(grp["chars"])
        sheet = Image.new("RGBA", (CELL_W * cols, CELL_H * rows_cnt), (0, 0, 0, 0))
        poses_meta = {}
        for row_idx, c_cfg in enumerate(grp["chars"]):
            pose_list = build_7_poses_for_character(c_cfg)
            for col_idx, (p_name, p_im) in enumerate(pose_list):
                ox, oy = col_idx * CELL_W, row_idx * CELL_H
                sheet.alpha_composite(p_im, (ox, oy))
                poses_meta[p_name] = {
                    "row": row_idx,
                    "col": col_idx,
                    "region": [ox, oy, CELL_W, REGION_H],
                    "body_px": BODY_PX,
                    "natural_facing": c_cfg["facing"],
                }
        out_p = CAST_DIR / grp["filename"]
        sheet.save(out_p, "WEBP", quality=90, method=6)
        digest = hashlib.sha256(out_p.read_bytes()).hexdigest()
        provenance["sheets"][grp["filename"]] = {
            "purpose": grp["purpose"],
            "sheet_size": [CELL_W * cols, CELL_H * rows_cnt],
            "bytes": out_p.stat().st_size,
            "sha256": digest,
            "poses": poses_meta,
        }
        print(f"Rendered {out_p.relative_to(ROOT)} {sheet.size} ({out_p.stat().st_size:,} bytes)")

    OUT_JSON.write_text(json.dumps(provenance, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Wrote {OUT_JSON.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
