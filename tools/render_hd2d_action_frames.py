#!/usr/bin/env python3
"""Generate clean 7-pose articulated HD-2D combat, guard, recoil & painterly dorsal turn stances:
  Columns (0..6):
    0: windup       - Coiled anticipation stance (蓄势沉身, Rear-weighted coil, tucked chin)
    1: strike_a     - Deep martial bow-lunge thrust/slash (弓步冲刺, Wide split-leg stride, streaming hair)
    2: strike_b     - Rising diagonal / sweeping cleave (提身斜斩, Dynamic waist twist & sleeve billow)
    3: finisher     - Full-commitment heavy / sky finisher (倾身绝杀, Peak extension / heavy horse-stance slam)
    4: turn_back    - Seamless 100% painterly dorsal back-view for volumetric 180-deg turns
    5: guard_brace  - Braced weapon parry / cross-guard (横兵招架, Sunk guard footwork + raised cross-block)
    6: hit_recoil   - Visceral impact knockback arch (受击仰身, Thrown-back spine, skidding lead boot, flung hair)

  Rows (0..2):
    Row 0 (y=0)    Shen Tinglan (natural_facing +1, body_px=847.0)
    Row 1 (y=960)  Qingya Staff Disciple (natural_facing -1, body_px=794.0)
    Row 2 (y=1920) Songmen Blade Disciple (natural_facing -1, body_px=823.0)
"""

import hashlib
import json
import math
import subprocess
import tempfile
from pathlib import Path
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter, ImageOps

ROOT = Path(__file__).resolve().parents[1]
OUT_WEBP = ROOT / "assets" / "art" / "chapter1_cast" / "hd2d_combat_poses.webp"
OUT_JSON = ROOT / "assets" / "art" / "chapter1_cast" / "hd2d_combat_poses_source.json"

CELL_W = 900
CELL_H = 960
FOOT_Y = 920
SPINE_X = 450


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
    """Monotonic C1 smoothstep from 0.0 at y0 to 1.0 at y1, supporting BOTH y1 > y0 and y1 < y0!"""
    if abs(y1 - y0) < 1e-5:
        return np.zeros_like(x, dtype=np.float32)
    t = np.clip((x - y0) / (y1 - y0), 0.0, 1.0)
    return (t * t * (3.0 - 2.0 * t)).astype(np.float32)


def _bilinear_warp_rgba(im: Image.Image, src_x: np.ndarray, src_y: np.ndarray) -> Image.Image:
    """Premultiplied-alpha bilinear sampler so warped outlines stay razor-sharp with zero dark fringe."""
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
    arm_zone: tuple[float, float, float, float] | None,
    arm_shift: tuple[float, float],
    hair_zone: tuple[float, float, float, float] | None,
    hair_shift: tuple[float, float],
) -> tuple[np.ndarray, np.ndarray]:
    # 1. Vertical crouch: 0 at FOOT_Y -> 100% at hip_y and above; strictly 0 below FOOT_Y!
    above_foot = _ramp(float(FOOT_Y), hip_y, yy)
    dy = crouch_px * above_foot + head_dy * _ramp(neck_y + 45.0, neck_y - 65.0, yy)

    # 2. Smooth continuous C1 spine horizontal curve: foot (0) -> pelvis -> chest -> head
    w_hip = _ramp(float(FOOT_Y), hip_y, yy)
    w_chest = _ramp(hip_y, chest_y, yy)
    w_head = _ramp(chest_y, neck_y - 50.0, yy)
    dx = (
        pelvis_dx * w_hip * (1.0 - w_chest)
        + chest_dx * w_chest * (1.0 - w_head)
        + head_dx * w_head
    )

    # 3. Soft radial sleeve/arm zone
    if arm_zone is not None and (abs(arm_shift[0]) > 0.5 or abs(arm_shift[1]) > 0.5):
        ax0, ay0, ax1, ay1 = arm_zone
        acx, acy = 0.5 * (ax0 + ax1), 0.5 * (ay0 + ay1)
        arx, ary = max(24.0, 0.5 * (ax1 - ax0)), max(24.0, 0.5 * (ay1 - ay0))
        dist = np.sqrt(((xx - acx) / arx) ** 2 + ((yy - acy) / ary) ** 2)
        aw = np.clip(1.0 - dist, 0.0, 1.0)
        aw = aw * aw * (3.0 - 2.0 * aw)
        dx = dx + aw * arm_shift[0]
        dy = dy + aw * arm_shift[1]

    # 4. Soft radial trailing hair/ribbon/cape zone
    if hair_zone is not None and (abs(hair_shift[0]) > 0.5 or abs(hair_shift[1]) > 0.5):
        hx0, hy0, hx1, hy1 = hair_zone
        hcx, hcy = 0.5 * (hx0 + hx1), 0.5 * (hy0 + hy1)
        hrx, hry = max(24.0, 0.5 * (hx1 - hx0)), max(24.0, 0.5 * (hy1 - hy0))
        hdist = np.sqrt(((xx - hcx) / hrx) ** 2 + ((yy - hcy) / hry) ** 2)
        hw = np.clip(1.0 - hdist, 0.0, 1.0)
        hw = hw * hw * (3.0 - 2.0 * hw)
        dx = dx + hw * hair_shift[0]
        dy = dy + hw * hair_shift[1]

    return dx, dy


def articulate_fighter_pose(
    im: Image.Image,
    *,
    facing: float,
    leg_split_x: float,
    leg_top_y: float = 720.0,
    hip_y: float = 665.0,
    chest_y: float = 455.0,
    neck_y: float = 315.0,
    crouch_px: float = 0.0,
    pelvis_dx: float = 0.0,
    chest_dx: float = 0.0,
    head_dx: float = 0.0,
    head_dy: float = 0.0,
    lead_foot_dx: float = 0.0,
    lead_foot_lift: float = 0.0,
    rear_foot_dx: float = 0.0,
    rear_foot_lift: float = 0.0,
    arm_zone: tuple[float, float, float, float] | None = None,
    arm_shift: tuple[float, float] = (0.0, 0.0),
    hair_zone: tuple[float, float, float, float] | None = None,
    hair_shift: tuple[float, float] = (0.0, 0.0),
) -> tuple[Image.Image, callable]:
    """Articulates upper body + independent split legs with ZERO ghosting or seam tears!
    Also returns `map_pt(x, y)` so SVG limbs/hilts lock onto exact warped anatomical landmarks.
    """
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
        arm_zone=arm_zone,
        arm_shift=arm_shift,
        hair_zone=hair_zone,
        hair_shift=hair_shift,
    )

    # Separate source into Upper-Body (smoothly fading out across leg_top_y..leg_top_y+28)
    # and two clean separated leg layers (Left Leg x < leg_split_x, Right Leg x >= leg_split_x)
    src_arr = np.asarray(im, dtype=np.float32)
    upper_mask = _ramp(leg_top_y + 28.0, leg_top_y - 12.0, yy)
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

    leg_swing_w = _ramp(leg_top_y - 16.0, float(FOOT_Y) - 18.0, yy)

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
    # Composite rear leg first, then lead leg, then upper skirt/tunic over the hip join!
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
            arm_zone=arm_zone,
            arm_shift=arm_shift,
            hair_zone=hair_zone,
            hair_shift=hair_shift,
        )
        return (float(px + dx_p[0, 0]), float(py + dy_p[0, 0]))

    return out, map_pt


def mirror_quilt_half(src: Image.Image, spine_x: int, take_left: bool = True, feather_px: int = 24, squeeze_x: float = 0.90) -> Image.Image:
    """Builds a seamless painterly symmetric dorsal figure by mirroring the back-facing half of a 3/4 painted sprite."""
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
    if spine_x != SPINE_X:
        centered = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        centered.alpha_composite(out, (SPINE_X - spine_x, 0))
        return centered
    return out


def erase_poly(im: Image.Image, poly: list[tuple[int, int]]) -> Image.Image:
    out = im.copy()
    mask = Image.new("L", out.size, 255)
    draw = ImageDraw.Draw(mask)
    draw.polygon(poly, fill=0)
    _, _, _, a = out.split()
    a = Image.composite(a, Image.new("L", out.size, 0), mask)
    out.putalpha(a)
    return out


def erase_soft_poly(im: Image.Image, poly: list[tuple[int, int]], blur_px: float = 5.0) -> Image.Image:
    out = im.copy()
    mask = Image.new("L", out.size, 255)
    draw = ImageDraw.Draw(mask)
    draw.polygon(poly, fill=0)
    mask = mask.filter(ImageFilter.GaussianBlur(radius=blur_px))
    _, _, _, a = out.split()
    a = ImageChops.multiply(a, mask)
    out.putalpha(a)
    return out


def strip_trapped_white(im: Image.Image) -> Image.Image:
    arr = np.asarray(im).copy()
    trapped = (arr[:, :, 3] > 0) & (arr[:, :, 0] > 240) & (arr[:, :, 1] > 238) & (arr[:, :, 2] > 234)
    arr[trapped] = (0, 0, 0, 0)
    return Image.fromarray(arr, mode="RGBA")


def paste_clipped_to_alpha(dst: Image.Image, patch: Image.Image, pos: tuple[int, int]) -> None:
    temp = Image.new("RGBA", dst.size, (0, 0, 0, 0))
    temp.paste(patch, pos)
    dst_arr = np.asarray(dst)
    tmp_arr = np.asarray(temp).copy()
    tmp_arr[:, :, 3] = np.minimum(tmp_arr[:, :, 3], dst_arr[:, :, 3])
    dst.alpha_composite(Image.fromarray(tmp_arr, mode="RGBA"))


def radial_feathered_patch(img: Image.Image, pad_ratio: float = 0.28) -> Image.Image:
    out = img.copy()
    w, h = out.size
    mask = Image.new("L", (w, h), 0)
    md = ImageDraw.Draw(mask)
    px = max(4, int(w * pad_ratio * 0.5))
    py = max(4, int(h * pad_ratio * 0.5))
    md.ellipse([px, py, w - px, h - py], fill=255)
    blur_r = max(4.0, min(w, h) * pad_ratio * 0.45)
    mask = mask.filter(ImageFilter.GaussianBlur(radius=blur_r))
    r, g, b, a = out.split()
    a = ImageChops.multiply(a, mask)
    return Image.merge("RGBA", (r, g, b, a))


def tint_hit_grimace(im: Image.Image, head_cx: float, head_cy: float, rx: int = 54, ry: int = 34) -> Image.Image:
    overlay = render_svg_overlay(f"""
    <defs>
      <radialGradient id="hitFlush" cx="0.5" cy="0.5" r="0.5">
        <stop offset="0%" stop-color="#3c1b24" stop-opacity="0.30"/>
        <stop offset="70%" stop-color="#6b2331" stop-opacity="0.14"/>
        <stop offset="100%" stop-color="#6b2331" stop-opacity="0.0"/>
      </radialGradient>
    </defs>
    <ellipse cx="{head_cx:.1f}" cy="{head_cy:.1f}" rx="{rx}" ry="{ry}" fill="url(#hitFlush)"/>
    """)
    out = im.copy()
    paste_clipped_to_alpha(out, overlay, (0, 0))
    return out


# ==============================================================================
# ROW 0: SHEN TINGLAN (7 Articulated Stances)
# ==============================================================================
TINGLAN_JIAN_DEFS = """
<defs>
  <linearGradient id="iceBlade" x1="0" y1="0" x2="1" y2="0.15">
    <stop offset="0%" stop-color="#7fd6e6"/>
    <stop offset="52%" stop-color="#e4fcff"/>
    <stop offset="100%" stop-color="#ffffff"/>
  </linearGradient>
  <linearGradient id="jadeGuard" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0%" stop-color="#f4de96"/>
    <stop offset="100%" stop-color="#9e7834"/>
  </linearGradient>
</defs>
"""


def _tinglan_sword_group(tx: float, ty: float, deg: float, blade_len: int = 356, tassel_drop: int = 24) -> str:
    return f"""
    {TINGLAN_JIAN_DEFS}
    <g transform="translate({tx:.1f}, {ty:.1f}) rotate({deg})">
      <path d="M -38 4 Q -74 {tassel_drop} -106 {tassel_drop + 10} Q -78 {tassel_drop + 24} -40 14" fill="#6ab5a8" stroke="#232c2b" stroke-width="3"/>
      <rect x="-38" y="-6" width="42" height="12" rx="4" fill="#2c3e42" stroke="#221e1b" stroke-width="3.5"/>
      <circle cx="-40" cy="0" r="8" fill="url(#jadeGuard)" stroke="#221e1b" stroke-width="3"/>
      <polygon points="8,-9.5 {blade_len - 28},-3 {blade_len},0 {blade_len - 28},3 8,9.5" fill="url(#iceBlade)" stroke="#22343c" stroke-width="3.8" stroke-linejoin="round"/>
      <line x1="14" y1="0" x2="{blade_len - 26}" y2="0" stroke="#52b8cf" stroke-width="2.4"/>
      <path d="M 2 -21 Q 17 -11 13 0 Q 17 11 2 21 Q -6 9 -4 0 Q -6 -9 2 -21 Z" fill="url(#jadeGuard)" stroke="#221e1b" stroke-width="3.4"/>
      <circle cx="5" cy="0" r="4.8" fill="#7be0ce" stroke="#221e1b" stroke-width="2"/>
    </g>
    """


def prepare_tinglan_base() -> Image.Image:
    src = Image.open(ROOT / "assets" / "art" / "tinglan" / "back-mountain.webp").convert("RGBA")
    cleaned = erase_poly(src, [(570, 538), (595, 485), (624, 502), (594, 554)])
    scale = 0.85
    nw, nh = round(cleaned.width * scale), round(cleaned.height * scale)
    resized = cleaned.resize((nw, nh), Image.LANCZOS)
    cell = Image.new("RGBA", (CELL_W, CELL_H), (0, 0, 0, 0))
    px = 415 - round(455 * scale)
    py = FOOT_Y - round(996 * scale)
    cell.alpha_composite(resized, (px, py))
    return cell


def build_tinglan_turn_back(base: Image.Image) -> Image.Image:
    """100% Painterly Dorsal Back-View of Shen Tinglan: pure brown crown hair + single centered ponytail + symmetric back-robe."""
    out = Image.new("RGBA", (CELL_W, CELL_H), (0, 0, 0, 0))
    dorsal_lower = mirror_quilt_half(base, spine_x=378, take_left=True, feather_px=18, squeeze_x=0.88)
    dorsal_lower = erase_poly(dorsal_lower, [(0, 0), (CELL_W, 0), (CELL_W, 560), (512, 560), (492, 442), (408, 442), (388, 560), (0, 560)])
    dorsal_lower = erase_poly(dorsal_lower, [(555, 555), (650, 555), (650, 625), (555, 625)])
    pleat_back = base.crop((348, 640, 412, 720)).resize((130, 120), Image.BICUBIC)
    paste_clipped_to_alpha(dorsal_lower, radial_feathered_patch(pleat_back, 0.14), (SPINE_X - 65, 548))
    out.alpha_composite(dorsal_lower)

    # Sample strictly pure dark-brown hair (x=298..356, y=188..242 — zero teal ribbon pixels!)
    head_src = base.crop((140, 60, 565, 625))
    pure_hair = base.crop((298, 188, 356, 242)).resize((255, 250), Image.BICUBIC)
    pure_hair = ImageEnhance.Brightness(pure_hair).enhance(0.88)
    paste_clipped_to_alpha(head_src, radial_feathered_patch(pure_hair, 0.18), (152, 156))
    paste_clipped_to_alpha(head_src, radial_feathered_patch(pure_hair, 0.18), (186, 176))
    out.alpha_composite(head_src, (174, 60))

    tail_lock = base.crop((225, 285, 295, 535)).resize((152, 295), Image.LANCZOS)
    out.alpha_composite(radial_feathered_patch(tail_lock, 0.22), (SPINE_X - 76, 252))
    sash = base.crop((380, 528, 466, 566))
    out.alpha_composite(radial_feathered_patch(sash, 0.22), (SPINE_X - sash.width // 2, 532))

    behind_sword = render_svg_overlay(_tinglan_sword_group(495, 566, -24, 290, 16))
    posed, _ = articulate_fighter_pose(out, facing=1.0, leg_split_x=450.0, leg_top_y=742.0, crouch_px=10.0)
    behind_sword.alpha_composite(posed)
    return behind_sword


def build_tinglan_poses(base: Image.Image) -> list[tuple[str, Image.Image]]:
    arm_box = (395.0, 410.0, 555.0, 620.0)
    hair_box = (110.0, 255.0, 268.0, 595.0)
    # Tinglan's real painted sword-hand center in `base`: (482, 558)
    hand_anchor = (482.0, 558.0)

    # 0. windup: Coiled back-weighted cat-stance, sword swept behind hip!
    p_wind, mp = articulate_fighter_pose(
        base,
        facing=1.0,
        leg_split_x=371.0,
        leg_top_y=742.0,
        crouch_px=24.0,
        pelvis_dx=-16.0,
        chest_dx=-28.0,
        head_dx=-16.0,
        head_dy=8.0,
        lead_foot_dx=14.0,
        lead_foot_lift=8.0,
        rear_foot_dx=-24.0,
        arm_zone=arm_box,
        arm_shift=(-18.0, 10.0),
        hair_zone=hair_box,
        hair_shift=(-18.0, -8.0),
    )
    hx, hy = mp(*hand_anchor)
    p_wind.alpha_composite(render_svg_overlay(_tinglan_sword_group(hx - 18, hy + 6, 150, 336, -18)))

    # 1. strike_a: Deep martial 弓步 lunge thrust! Wide leg split (+44 lead / -36 rear), chest drives forward, hair whips back!
    p_a, mp = articulate_fighter_pose(
        base,
        facing=1.0,
        leg_split_x=371.0,
        leg_top_y=742.0,
        crouch_px=30.0,
        pelvis_dx=24.0,
        chest_dx=46.0,
        head_dx=40.0,
        head_dy=10.0,
        lead_foot_dx=44.0,
        rear_foot_dx=-36.0,
        arm_zone=arm_box,
        arm_shift=(28.0, -12.0),
        hair_zone=hair_box,
        hair_shift=(-42.0, -26.0),
    )
    hx, hy = mp(*hand_anchor)
    p_a.alpha_composite(render_svg_overlay(_tinglan_sword_group(hx + 6, hy - 8, -5, 344, 24)))

    # 2. strike_b: Rising frost-arc slash! Tall extension, wide diagonal upward sweep!
    p_b, mp = articulate_fighter_pose(
        base,
        facing=1.0,
        leg_split_x=371.0,
        leg_top_y=742.0,
        crouch_px=6.0,
        pelvis_dx=12.0,
        chest_dx=22.0,
        head_dx=16.0,
        head_dy=-6.0,
        lead_foot_dx=28.0,
        lead_foot_lift=8.0,
        rear_foot_dx=-20.0,
        arm_zone=arm_box,
        arm_shift=(22.0, -26.0),
        hair_zone=hair_box,
        hair_shift=(-26.0, 12.0),
    )
    hx, hy = mp(*hand_anchor)
    p_b.alpha_composite(render_svg_overlay(_tinglan_sword_group(hx + 4, hy - 14, -46, 358, 34)))

    # 3. finisher: Skyward frost-blossom sword elevation! Graceful arched back, high sword point!
    p_fin, mp = articulate_fighter_pose(
        base,
        facing=1.0,
        leg_split_x=371.0,
        leg_top_y=742.0,
        crouch_px=4.0,
        pelvis_dx=8.0,
        chest_dx=-8.0,
        head_dx=-14.0,
        head_dy=-10.0,
        lead_foot_dx=24.0,
        rear_foot_dx=-24.0,
        arm_zone=arm_box,
        arm_shift=(16.0, -34.0),
        hair_zone=hair_box,
        hair_shift=(-30.0, 16.0),
    )
    hx, hy = mp(*hand_anchor)
    p_fin.alpha_composite(render_svg_overlay(_tinglan_sword_group(hx + 2, hy - 18, -78, 368, 42)))

    # 4. turn_back: Painterly dorsal pose
    p_turn = build_tinglan_turn_back(base)

    # 5. guard_brace: Sunk defensive guard, jade sword braced steeply (-72 deg) directly across chest & brow!
    p_guard, mp = articulate_fighter_pose(
        base,
        facing=1.0,
        leg_split_x=371.0,
        leg_top_y=742.0,
        crouch_px=26.0,
        pelvis_dx=-14.0,
        chest_dx=-20.0,
        head_dx=-12.0,
        head_dy=8.0,
        lead_foot_dx=22.0,
        rear_foot_dx=-28.0,
        arm_zone=arm_box,
        arm_shift=(12.0, -16.0),
        hair_zone=hair_box,
        hair_shift=(-14.0, -6.0),
    )
    hx, hy = mp(*hand_anchor)
    p_guard.alpha_composite(render_svg_overlay(_tinglan_sword_group(hx + 4, hy - 6, -72, 336, 24)))

    # 6. hit_recoil: Knocked-back impact arch! Smooth continuous spine arch left (-56px head), skidding lead boot, flung hair!
    p_hit, mp = articulate_fighter_pose(
        base,
        facing=1.0,
        leg_split_x=371.0,
        leg_top_y=742.0,
        crouch_px=20.0,
        pelvis_dx=-18.0,
        chest_dx=-42.0,
        head_dx=-58.0,
        head_dy=-8.0,
        lead_foot_dx=32.0,
        lead_foot_lift=16.0,
        rear_foot_dx=-28.0,
        arm_zone=arm_box,
        arm_shift=(-16.0, 18.0),
        hair_zone=hair_box,
        hair_shift=(-38.0, -38.0),
    )
    head_x, head_y = mp(376.0, 245.0)
    p_hit = tint_hit_grimace(p_hit, head_cx=head_x, head_cy=head_y)
    hx, hy = mp(*hand_anchor)
    p_hit.alpha_composite(render_svg_overlay(_tinglan_sword_group(hx - 6, hy + 8, 36, 326, -14)))

    return [
        ("tinglan_windup", p_wind),
        ("tinglan_strike_a", p_a),
        ("tinglan_strike_b", p_b),
        ("tinglan_finisher", p_fin),
        ("tinglan_turn_back", p_turn),
        ("tinglan_guard_brace", p_guard),
        ("tinglan_hit_recoil", p_hit),
    ]


# ==============================================================================
# ROW 1: QINGYA STAFF DISCIPLE (7 Articulated Stances — Sleeve-Connected Forearm!)
# ==============================================================================
STAFF_DEFS = """
<defs>
  <linearGradient id="woodGrain" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0%" stop-color="#9b6d43"/>
    <stop offset="50%" stop-color="#634123"/>
    <stop offset="100%" stop-color="#3b2412"/>
  </linearGradient>
  <linearGradient id="brassCap" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0%" stop-color="#ffe591"/>
    <stop offset="55%" stop-color="#cf9638"/>
    <stop offset="100%" stop-color="#7d5318"/>
  </linearGradient>
  <linearGradient id="staffSkin" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0%" stop-color="#deb089"/>
    <stop offset="100%" stop-color="#b57d56"/>
  </linearGradient>
</defs>
"""


def _staff_cudgel_group(
    tx: float,
    ty: float,
    deg: float,
    length: int = 415,
    show_hand: bool = True,
    cuff_xy: tuple[float, float] | None = None,
) -> str:
    arm_svg = ""
    if cuff_xy is not None:
        cx, cy = cuff_xy
        dx, dy = tx - cx, ty - cy
        dist = max(1.0, math.hypot(dx, dy))
        nx, ny = -dy / dist, dx / dist
        mx, my = cx + dx * 0.52 + nx * 6.0, cy + dy * 0.52 + ny * 6.0
        wx, wy = tx - dx * 0.22, ty - dy * 0.22
        arm_svg = f"""
        <path d="M {cx + nx*19:.1f} {cy + ny*19:.1f}
                 Q {mx + nx*17:.1f} {my + ny*17:.1f} {tx + nx*12:.1f} {ty + ny*12:.1f}
                 L {tx - nx*12:.1f} {ty - ny*12:.1f}
                 Q {mx - nx*15:.1f} {my - ny*15:.1f} {cx - nx*19:.1f} {cy - ny*19:.1f} Z"
              fill="url(#staffSkin)" stroke="#281c16" stroke-width="3.6" stroke-linejoin="round"/>
        <polygon points="{wx + nx*14:.1f},{wy + ny*14:.1f} {tx + nx*12:.1f},{ty + ny*12:.1f} {tx - nx*12:.1f},{ty - ny*12:.1f} {wx - nx*14:.1f},{wy - ny*14:.1f}"
                 fill="#3d2e27" stroke="#221712" stroke-width="3.0" stroke-linejoin="round"/>
        """
    hand_el = '<ellipse cx="0" cy="0" rx="19" ry="15" fill="url(#staffSkin)" stroke="#2b1e16" stroke-width="3.6"/>' if show_hand else ""
    return f"""
    {STAFF_DEFS}
    {arm_svg}
    <g transform="translate({tx:.1f}, {ty:.1f}) rotate({deg})">
      <polygon points="-125,-12.5 {length},-21.5 {length},21.5 -125,12.5" fill="url(#woodGrain)" stroke="#241911" stroke-width="4.4" stroke-linejoin="round"/>
      <line x1="-85" y1="-4" x2="{length - 55}" y2="-7" stroke="#332012" stroke-width="2.2"/>
      <line x1="-45" y1="6" x2="{length - 50}" y2="8" stroke="#332012" stroke-width="2.2"/>
      <rect x="{length - 62}" y="-22.5" width="62" height="45" rx="5" fill="url(#brassCap)" stroke="#241911" stroke-width="4"/>
      <rect x="{length - 168}" y="-19" width="24" height="38" rx="3" fill="url(#brassCap)" stroke="#241911" stroke-width="3.5"/>
      <rect x="-127" y="-13.5" width="30" height="27" rx="4" fill="url(#brassCap)" stroke="#241911" stroke-width="3.5"/>
      <circle cx="{length - 31}" cy="-10" r="4.5" fill="#fff4c2" stroke="#241911" stroke-width="2"/>
      <circle cx="{length - 31}" cy="10" r="4.5" fill="#fff4c2" stroke="#241911" stroke-width="2"/>
      {hand_el}
    </g>
    """


def prepare_staff_base() -> Image.Image:
    sheet = Image.open(ROOT / "assets" / "art" / "shanxia_stone_bridge" / "token-sample.png").convert("RGBA")
    crop = sheet.crop((62, 103, 577, 838))
    no_club = erase_poly(
        crop,
        [(0, 435), (98, 438), (104, 462), (125, 468), (123, 540), (108, 608), (75, 650), (0, 650)],
    )
    patch = no_club.crop((174, 408, 196, 442))
    no_club.paste(patch, (152, 410))
    return no_club


def place_rival(sprite: Image.Image, offset_x: int = 0) -> Image.Image:
    scale = 1.08
    nw, nh = round(sprite.width * scale), round(sprite.height * scale)
    resized = sprite.resize((nw, nh), Image.LANCZOS)
    cell = Image.new("RGBA", (CELL_W, CELL_H), (0, 0, 0, 0))
    px = SPINE_X - nw // 2 + offset_x
    py = FOOT_Y - round((sprite.height - 10) * scale)
    cell.alpha_composite(resized, (px, py))
    return cell


def build_staff_turn_back(base: Image.Image) -> Image.Image:
    """Seamless 100% Painterly Dorsal Back-View of Qingya Staff Disciple."""
    clean_s = strip_trapped_white(base)
    dorsal_body = mirror_quilt_half(clean_s, spine_x=508, take_left=False, feather_px=26, squeeze_x=0.89)

    cloth_swatch = clean_s.crop((500, 428, 562, 504)).resize((310, 270), Image.BICUBIC)
    cloth_swatch = ImageEnhance.Brightness(cloth_swatch).enhance(0.90)
    paste_clipped_to_alpha(dorsal_body, radial_feathered_patch(cloth_swatch, 0.42), (SPINE_X - 155, 300))

    out = Image.new("RGBA", (CELL_W, CELL_H), (0, 0, 0, 0))
    out.alpha_composite(dorsal_body.crop((0, 326, CELL_W, CELL_H)), (0, 326))

    head_back_svg = """
    <defs>
      <radialGradient id="staffHairBack" cx="0.45" cy="0.38" r="0.65">
        <stop offset="0%" stop-color="#45362e"/>
        <stop offset="65%" stop-color="#2c221d"/>
        <stop offset="100%" stop-color="#1c1512"/>
      </radialGradient>
      <linearGradient id="crimsonBand" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#bd5646"/>
        <stop offset="60%" stop-color="#943b30"/>
        <stop offset="100%" stop-color="#69261f"/>
      </linearGradient>
    </defs>
    <path d="M 384 342 Q 450 362 516 342 L 508 318 Q 450 332 392 318 Z" fill="#96513c" stroke="#2c1f1a" stroke-width="3.0"/>
    <ellipse cx="450" cy="274" rx="62" ry="58" fill="url(#staffHairBack)" stroke="#231a17" stroke-width="3.2"/>
    <path d="M 412 232 Q 418 285 408 324 M 450 226 Q 450 286 450 328 M 488 232 Q 482 285 492 324" fill="none" stroke="#1b1411" stroke-width="2.2" opacity="0.55"/>
    <path d="M 388 250 Q 450 263 512 250 L 514 230 Q 450 242 386 230 Z" fill="url(#crimsonBand)" stroke="#281a17" stroke-width="3.0"/>
    <circle cx="450" cy="249" r="12.5" fill="url(#crimsonBand)" stroke="#281a17" stroke-width="3.0"/>
    """
    ribbons = dorsal_body.crop((315, 224, 585, 316))
    ribbons = erase_poly(ribbons, [(68, 0), (202, 0), (202, 92), (68, 92)])
    out.alpha_composite(ribbons, (315, 224))
    out.alpha_composite(render_svg_overlay(head_back_svg))
    bun = clean_s.crop((455, 145, 565, 226))
    out.alpha_composite(radial_feathered_patch(bun, 0.20), (SPINE_X - bun.width // 2, 152))

    behind_cudgel = render_svg_overlay(_staff_cudgel_group(418, 520, -34, 350, show_hand=False))
    posed, _ = articulate_fighter_pose(out, facing=-1.0, leg_split_x=450.0, leg_top_y=705.0, crouch_px=14.0)
    behind_cudgel.alpha_composite(posed)
    return behind_cudgel


def build_staff_poses(no_club: Image.Image) -> list[tuple[str, Image.Image]]:
    base_full = place_rival(no_club, offset_x=58)
    # Erase ONLY the hanging bare lower left forearm (y=536..650, x=320..412) BELOW his real painted
    # rolled sleeve cuff (y=500..532), so 100% of his terracotta shoulder & grey cuff remain uncut!
    clean_cuff = erase_soft_poly(
        base_full,
        [(318, 534), (408, 534), (414, 622), (382, 650), (318, 650)],
        blur_px=3.0,
    )
    cuff_anchor = (374.0, 518.0)
    ribbon_box = (606.0, 195.0, 745.0, 345.0)
    rear_arm_box = (630.0, 430.0, 790.0, 660.0)

    # 0. windup: Coiled high rear windup, weight sunk onto rear right leg!
    s_wind, mp = articulate_fighter_pose(
        clean_cuff,
        facing=-1.0,
        leg_split_x=544.0,
        leg_top_y=705.0,
        crouch_px=30.0,
        pelvis_dx=22.0,
        chest_dx=36.0,
        head_dx=20.0,
        head_dy=8.0,
        lead_foot_dx=-10.0,
        lead_foot_lift=10.0,
        rear_foot_dx=26.0,
        arm_zone=rear_arm_box,
        arm_shift=(-18.0, -22.0),
        hair_zone=ribbon_box,
        hair_shift=(22.0, -8.0),
    )
    cx, cy = mp(*cuff_anchor)
    s_wind.alpha_composite(
        render_svg_overlay(_staff_cudgel_group(cx + 42, cy - 42, -44, 392, cuff_xy=(cx, cy)))
    )

    # 1. strike_a: Explosive left-facing 弓步 heavy thrust! Lead foot drives left (-48px), forearm punches forward!
    s_a, mp = articulate_fighter_pose(
        clean_cuff,
        facing=-1.0,
        leg_split_x=544.0,
        leg_top_y=705.0,
        crouch_px=38.0,
        pelvis_dx=-28.0,
        chest_dx=-52.0,
        head_dx=-44.0,
        head_dy=12.0,
        lead_foot_dx=-48.0,
        rear_foot_dx=34.0,
        arm_zone=rear_arm_box,
        arm_shift=(-28.0, -14.0),
        hair_zone=ribbon_box,
        hair_shift=(42.0, -16.0),
    )
    cx, cy = mp(*cuff_anchor)
    s_a.alpha_composite(
        render_svg_overlay(_staff_cudgel_group(cx - 24, cy + 36, 178, 314, cuff_xy=(cx, cy)))
    )

    # 2. strike_b: Wide sweeping upward smash! Cudgel arcs high to upper-left!
    s_b, mp = articulate_fighter_pose(
        clean_cuff,
        facing=-1.0,
        leg_split_x=544.0,
        leg_top_y=705.0,
        crouch_px=14.0,
        pelvis_dx=-16.0,
        chest_dx=-28.0,
        head_dx=-22.0,
        head_dy=-6.0,
        lead_foot_dx=-30.0,
        rear_foot_dx=22.0,
        arm_zone=rear_arm_box,
        arm_shift=(-22.0, -20.0),
        hair_zone=ribbon_box,
        hair_shift=(28.0, 8.0),
    )
    cx, cy = mp(*cuff_anchor)
    s_b.alpha_composite(
        render_svg_overlay(_staff_cudgel_group(cx - 26, cy - 18, -142, 344, cuff_xy=(cx, cy)))
    )

    # 3. finisher: Crushing overhead sky-breaker (`千钧劈山棍`)! Deep horse-lunge, cudgel slamming steeply downward-left!
    s_fin, mp = articulate_fighter_pose(
        clean_cuff,
        facing=-1.0,
        leg_split_x=544.0,
        leg_top_y=705.0,
        crouch_px=42.0,
        pelvis_dx=-24.0,
        chest_dx=-56.0,
        head_dx=-48.0,
        head_dy=16.0,
        lead_foot_dx=-46.0,
        rear_foot_dx=38.0,
        arm_zone=rear_arm_box,
        arm_shift=(-34.0, 12.0),
        hair_zone=ribbon_box,
        hair_shift=(46.0, -22.0),
    )
    cx, cy = mp(*cuff_anchor)
    s_fin.alpha_composite(
        render_svg_overlay(_staff_cudgel_group(cx - 28, cy + 28, 146, 368, cuff_xy=(cx, cy)))
    )

    # 4. turn_back
    s_turn = build_staff_turn_back(base_full)

    # 5. guard_brace: Braced iron-pillar parry (`横棍招架`) directly across chest & brow!
    s_guard, mp = articulate_fighter_pose(
        clean_cuff,
        facing=-1.0,
        leg_split_x=544.0,
        leg_top_y=705.0,
        crouch_px=28.0,
        pelvis_dx=16.0,
        chest_dx=24.0,
        head_dx=14.0,
        head_dy=8.0,
        lead_foot_dx=-18.0,
        rear_foot_dx=28.0,
        arm_zone=rear_arm_box,
        arm_shift=(-26.0, -18.0),
        hair_zone=ribbon_box,
        hair_shift=(18.0, -4.0),
    )
    cx, cy = mp(*cuff_anchor)
    s_guard.alpha_composite(
        render_svg_overlay(_staff_cudgel_group(cx - 4, cy + 16, -74, 348, cuff_xy=(cx, cy)))
    )

    # 6. hit_recoil: Heavy blow knockback! Smooth spine arch right (+60px head), skidding front boot!
    s_hit, mp = articulate_fighter_pose(
        clean_cuff,
        facing=-1.0,
        leg_split_x=544.0,
        leg_top_y=705.0,
        crouch_px=22.0,
        pelvis_dx=22.0,
        chest_dx=46.0,
        head_dx=62.0,
        head_dy=-10.0,
        lead_foot_dx=-28.0,
        lead_foot_lift=18.0,
        rear_foot_dx=30.0,
        arm_zone=rear_arm_box,
        arm_shift=(22.0, 18.0),
        hair_zone=ribbon_box,
        hair_shift=(40.0, -30.0),
    )
    head_x, head_y = mp(520.0, 268.0)
    s_hit = tint_hit_grimace(s_hit, head_cx=head_x, head_cy=head_y)
    cx, cy = mp(*cuff_anchor)
    s_hit.alpha_composite(
        render_svg_overlay(_staff_cudgel_group(cx + 12, cy + 32, -124, 342, cuff_xy=(cx, cy)))
    )

    return [
        ("staff_windup", s_wind),
        ("staff_strike_a", s_a),
        ("staff_strike_b", s_b),
        ("staff_finisher", s_fin),
        ("staff_turn_back", s_turn),
        ("staff_guard_brace", s_guard),
        ("staff_hit_recoil", s_hit),
    ]


# ==============================================================================
# ROW 2: SONGMEN BLADE DISCIPLE (7 Articulated Stances — Sleeve-Connected Forearm!)
# ==============================================================================
BLADE_DEFS = """
<defs>
  <linearGradient id="sabreSteel" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0%" stop-color="#251d2a"/>
    <stop offset="48%" stop-color="#b4bcc9"/>
    <stop offset="86%" stop-color="#ffffff"/>
    <stop offset="100%" stop-color="#e83b5a"/>
  </linearGradient>
  <linearGradient id="bladeSkin" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0%" stop-color="#e3b68f"/>
    <stop offset="100%" stop-color="#ba8762"/>
  </linearGradient>
</defs>
"""


def _blade_sabre_group(
    tx: float,
    ty: float,
    deg: float,
    length: int = 276,
    flip_edge: bool = False,
    show_hand: bool = True,
    cuff_xy: tuple[float, float] | None = None,
) -> str:
    sy_scale = -1 if flip_edge else 1
    arm_svg = ""
    if cuff_xy is not None:
        cx, cy = cuff_xy
        dx, dy = tx - cx, ty - cy
        dist = max(1.0, math.hypot(dx, dy))
        nx, ny = -dy / dist, dx / dist
        mx, my = cx + dx * 0.50 + nx * 4.0, cy + dy * 0.50 + ny * 4.0
        wx, wy = tx - dx * 0.24, ty - dy * 0.24
        arm_svg = f"""
        <path d="M {cx + nx*15:.1f} {cy + ny*15:.1f}
                 Q {mx + nx*13:.1f} {my + ny*13:.1f} {tx + nx*9.5:.1f} {ty + ny*9.5:.1f}
                 L {tx - nx*9.5:.1f} {ty - ny*9.5:.1f}
                 Q {mx - nx*12:.1f} {my - ny*12:.1f} {cx - nx*15:.1f} {cy - ny*15:.1f} Z"
              fill="url(#bladeSkin)" stroke="#261b16" stroke-width="3.3" stroke-linejoin="round"/>
        <polygon points="{wx + nx*11:.1f},{wy + ny*11:.1f} {tx + nx*9.5:.1f},{ty + ny*9.5:.1f} {tx - nx*9.5:.1f},{ty - ny*9.5:.1f} {wx - nx*11:.1f},{wy - ny*11:.1f}"
                 fill="#3a2c35" stroke="#1e171a" stroke-width="2.8" stroke-linejoin="round"/>
        """
    hand_el = '<ellipse cx="-14" cy="0" rx="14.5" ry="12" fill="url(#bladeSkin)" stroke="#291d17" stroke-width="3.2"/>' if show_hand else ""
    return f"""
    {BLADE_DEFS}
    {arm_svg}
    <g transform="translate({tx:.1f}, {ty:.1f}) rotate({deg}) scale(1, {sy_scale})">
      <path d="M -50 0 Q -84 -24 -108 -12 Q -82 8 -48 8" fill="#c92a3e" stroke="#22171a" stroke-width="3"/>
      <circle cx="-48" cy="2" r="9.5" fill="none" stroke="#d4a84f" stroke-width="4.8"/>
      <rect x="-40" y="-6" width="42" height="12.5" rx="3" fill="#3a2c35" stroke="#1e171a" stroke-width="3.4"/>
      <ellipse cx="4" cy="0" rx="6.8" ry="19" fill="#d4a84f" stroke="#1e171a" stroke-width="3.4"/>
      <path d="M 10 -8.5 Q {int(length*0.58)} -11.5 {length} 14 Q {int(length*0.86)} 28 {int(length*0.56)} 14 Q 68 8.5 10 8.5 Z" fill="url(#sabreSteel)" stroke="#1e171a" stroke-width="3.8" stroke-linejoin="round"/>
      <path d="M 18 -3 Q {int(length*0.55)} -5 {length - 18} 13" fill="none" stroke="#453d4d" stroke-width="2.2"/>
      {hand_el}
    </g>
    """


def prepare_blade_base() -> Image.Image:
    sheet = Image.open(ROOT / "assets" / "art" / "shanxia_stone_bridge" / "token-sample.png").convert("RGBA")
    crop = sheet.crop((692, 85, 1104, 847))
    out = crop.copy()
    cloth_sample = crop.crop((222, 316, 274, 362))
    out.paste(cloth_sample, (264, 366))
    return out


def build_blade_turn_back(base: Image.Image) -> Image.Image:
    """100% Painterly Dorsal Back-View of Songmen Blade Disciple — ZERO thigh holes, ZERO hat-top rectangle!"""
    clean_b = strip_trapped_white(base)
    body_src = erase_poly(clean_b, [(676, 615), (725, 615), (725, 715), (676, 715)])
    out = Image.new("RGBA", (CELL_W, CELL_H), (0, 0, 0, 0))

    dorsal_full = mirror_quilt_half(body_src, spine_x=494, take_left=False, feather_px=24, squeeze_x=0.90)
    plum_swatch = clean_b.crop((492, 418, 548, 492)).resize((250, 220), Image.BICUBIC)
    plum_swatch = ImageEnhance.Brightness(plum_swatch).enhance(0.92)
    paste_clipped_to_alpha(dorsal_full, radial_feathered_patch(plum_swatch, 0.34), (SPINE_X - 125, 326))

    # Hair nape strictly BELOW hat brim (y >= 305) so nothing ever pokes above the conical hat!
    nape_svg = """
    <path d="M 386 382 Q 450 398 514 382 L 508 308 Q 450 300 392 308 Z" fill="#231d21" stroke="#161114" stroke-width="3.4"/>
    <path d="M 422 325 Q 408 358 396 382 M 478 325 Q 492 358 504 382" fill="none" stroke="#3b3137" stroke-width="4.6" stroke-linecap="round"/>
    """
    out.alpha_composite(dorsal_full.crop((0, 342, CELL_W, CELL_H)), (0, 342))
    out.alpha_composite(render_svg_overlay(nape_svg))
    collar_band = dorsal_full.crop((365, 356, 535, 435))
    out.alpha_composite(radial_feathered_patch(collar_band, 0.24), (365, 356))

    real_hat = clean_b.crop((325, 95, 650, 266)).resize((332, 206), Image.LANCZOS)
    out.alpha_composite(real_hat, (SPINE_X - 166, 198))

    behind_sabre = render_svg_overlay(_blade_sabre_group(472, 548, -36, 250, flip_edge=False, show_hand=False))
    posed, _ = articulate_fighter_pose(out, facing=-1.0, leg_split_x=450.0, leg_top_y=715.0, crouch_px=12.0)
    behind_sabre.alpha_composite(posed)
    return behind_sabre


def build_blade_poses(no_hilt: Image.Image) -> list[tuple[str, Image.Image]]:
    base_full = place_rival(no_hilt, offset_x=56)
    # Erase ONLY the dangling bare left forearm & red pommel remnant (y=516..654, x=280..396) BELOW
    # his real painted grey-plum sleeve cuff (y=470..512), so our articulated forearm swings cleanly
    # from his real sleeve opening in every slash, guard, and recoil!
    clean_cuff = erase_soft_poly(
        base_full,
        [(280, 514), (394, 514), (396, 654), (280, 654)],
        blur_px=3.0,
    )
    cuff_anchor = (374.0, 498.0)
    hat_cape_box = (550.0, 360.0, 730.0, 560.0)

    # 0. windup: Low predatory reverse-grip assassin crouch (`伏身藏刀`)!
    b_wind_body, mp = articulate_fighter_pose(
        clean_cuff,
        facing=-1.0,
        leg_split_x=496.0,
        leg_top_y=715.0,
        crouch_px=40.0,
        pelvis_dx=16.0,
        chest_dx=-26.0,
        head_dx=-34.0,
        head_dy=16.0,
        lead_foot_dx=-26.0,
        rear_foot_dx=28.0,
        hair_zone=hat_cape_box,
        hair_shift=(24.0, -10.0),
    )
    cx, cy = mp(*cuff_anchor)
    b_wind = render_svg_overlay(_blade_sabre_group(cx + 12, cy + 78, 22, 276, flip_edge=True, cuff_xy=(cx, cy)))
    b_wind.alpha_composite(b_wind_body)

    # 1. strike_a: Blinding dash-slash (`疾风掠影刀`)! Ultra-wide left lunge (-52px lead, +38px rear)!
    b_a, mp = articulate_fighter_pose(
        clean_cuff,
        facing=-1.0,
        leg_split_x=496.0,
        leg_top_y=715.0,
        crouch_px=36.0,
        pelvis_dx=-30.0,
        chest_dx=-58.0,
        head_dx=-50.0,
        head_dy=14.0,
        lead_foot_dx=-52.0,
        rear_foot_dx=38.0,
        hair_zone=hat_cape_box,
        hair_shift=(42.0, -22.0),
    )
    cx, cy = mp(*cuff_anchor)
    b_a.alpha_composite(
        render_svg_overlay(_blade_sabre_group(cx - 42, cy + 44, 174, 274, flip_edge=False, cuff_xy=(cx, cy)))
    )

    # 2. strike_b: Rising reverse-fang uppercut slash! Sabre whipping high upper-left, zero dangling second hand!
    b_b, mp = articulate_fighter_pose(
        clean_cuff,
        facing=-1.0,
        leg_split_x=496.0,
        leg_top_y=715.0,
        crouch_px=8.0,
        pelvis_dx=-14.0,
        chest_dx=-24.0,
        head_dx=-16.0,
        head_dy=-8.0,
        lead_foot_dx=-32.0,
        lead_foot_lift=8.0,
        rear_foot_dx=22.0,
        hair_zone=hat_cape_box,
        hair_shift=(26.0, 10.0),
    )
    cx, cy = mp(*cuff_anchor)
    b_b.alpha_composite(
        render_svg_overlay(_blade_sabre_group(cx - 44, cy - 12, -128, 286, flip_edge=True, cuff_xy=(cx, cy)))
    )

    # 3. finisher: Frenzied downward cross-execution (`断魂斩`)!
    b_fin, mp = articulate_fighter_pose(
        clean_cuff,
        facing=-1.0,
        leg_split_x=496.0,
        leg_top_y=715.0,
        crouch_px=44.0,
        pelvis_dx=-28.0,
        chest_dx=-64.0,
        head_dx=-56.0,
        head_dy=20.0,
        lead_foot_dx=-48.0,
        rear_foot_dx=40.0,
        hair_zone=hat_cape_box,
        hair_shift=(48.0, -24.0),
    )
    cx, cy = mp(*cuff_anchor)
    b_fin.alpha_composite(
        render_svg_overlay(_blade_sabre_group(cx - 44, cy + 68, 144, 284, flip_edge=True, cuff_xy=(cx, cy)))
    )

    # 4. turn_back
    b_turn = build_blade_turn_back(base_full)

    # 5. guard_brace: Raised heavy sabre spine-block (`横刀架招`) across face & chest!
    b_guard, mp = articulate_fighter_pose(
        clean_cuff,
        facing=-1.0,
        leg_split_x=496.0,
        leg_top_y=715.0,
        crouch_px=28.0,
        pelvis_dx=16.0,
        chest_dx=22.0,
        head_dx=14.0,
        head_dy=10.0,
        lead_foot_dx=-18.0,
        rear_foot_dx=26.0,
        hair_zone=hat_cape_box,
        hair_shift=(16.0, -6.0),
    )
    cx, cy = mp(*cuff_anchor)
    b_guard.alpha_composite(
        render_svg_overlay(_blade_sabre_group(cx - 12, cy + 28, -106, 276, flip_edge=False, cuff_xy=(cx, cy)))
    )

    # 6. hit_recoil: Smooth continuous knockback arch right (+62px head), skidding front boot, sabre flung wide!
    b_hit, mp = articulate_fighter_pose(
        clean_cuff,
        facing=-1.0,
        leg_split_x=496.0,
        leg_top_y=715.0,
        crouch_px=22.0,
        pelvis_dx=22.0,
        chest_dx=48.0,
        head_dx=64.0,
        head_dy=-12.0,
        lead_foot_dx=-28.0,
        lead_foot_lift=18.0,
        rear_foot_dx=28.0,
        hair_zone=hat_cape_box,
        hair_shift=(42.0, -28.0),
    )
    head_x, head_y = mp(486.0, 274.0)
    b_hit = tint_hit_grimace(b_hit, head_cx=head_x, head_cy=head_y)
    cx, cy = mp(*cuff_anchor)
    b_hit.alpha_composite(
        render_svg_overlay(_blade_sabre_group(cx - 6, cy + 68, 152, 268, flip_edge=True, cuff_xy=(cx, cy)))
    )

    return [
        ("blade_windup", b_wind),
        ("blade_strike_a", b_a),
        ("blade_strike_b", b_b),
        ("blade_finisher", b_fin),
        ("blade_turn_back", b_turn),
        ("blade_guard_brace", b_guard),
        ("blade_hit_recoil", b_hit),
    ]


def main() -> None:
    OUT_WEBP.parent.mkdir(parents=True, exist_ok=True)
    rows = [
        (build_tinglan_poses(prepare_tinglan_base()), 1.0, 847.0),
        (build_staff_poses(prepare_staff_base()), -1.0, 794.0),
        (build_blade_poses(prepare_blade_base()), -1.0, 823.0),
    ]

    cols = 7
    sheet = Image.new("RGBA", (CELL_W * cols, CELL_H * 3), (0, 0, 0, 0))
    meta_sprites = {}
    for row_idx, (pose_list, facing, body_px) in enumerate(rows):
        for col_idx, (name, img) in enumerate(pose_list):
            ox, oy = col_idx * CELL_W, row_idx * CELL_H
            sheet.alpha_composite(img, (ox, oy))
            meta_sprites[name] = {
                "region": [ox, oy, CELL_W, 926],
                "foot_y_in_cell": FOOT_Y,
                "spine_x_in_cell": SPINE_X,
                "body_px": body_px,
                "natural_facing": facing,
            }

    sheet.save(OUT_WEBP, "WEBP", quality=92, method=6)
    digest = hashlib.sha256(OUT_WEBP.read_bytes()).hexdigest()
    provenance = {
        "purpose": "7-pose skeletal-articulated HD-2D combat, guard, recoil & painterly dorsal stances (windup, strike_a, strike_b, finisher, turn_back, guard_brace, hit_recoil) for Shen Tinglan, Qingya Staff Disciple, and Songmen Blade Disciple.",
        "generator": "tools/render_hd2d_action_frames.py",
        "derived_from": [
            "assets/art/tinglan/back-mountain.webp",
            "assets/art/shanxia_stone_bridge/token-sample.png",
        ],
        "license": "Original Shu repository art + continuous split-limb skeletal mesh articulation, symmetric painterly quilting & procedural Inkscape Song-ink vector weapons/forearms.",
        "sheet_size": [CELL_W * cols, CELL_H * 3],
        "cell_size": [CELL_W, CELL_H],
        "sha256": digest,
        "poses": meta_sprites,
    }
    OUT_JSON.write_text(json.dumps(provenance, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Rendered {OUT_WEBP} ({OUT_WEBP.stat().st_size:,} bytes) + {OUT_JSON.name}")


if __name__ == "__main__":
    main()
