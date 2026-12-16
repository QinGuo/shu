#!/usr/bin/env python3
"""Generate an 8x8 (64-frame, 3200x3200, 400x400 per cell) Feibai Ink-Silk Martial VFX Atlas.

Visual Architecture (for tintable Song-Ink + Silk-Qi shader):
  - Sumi Dry-Brush Edge (#0d1117, lum < 0.16): centrifugal calligraphic ink whip-strokes &飞白 split-tails
  - Luminous Qi Silk Body (#7c8999 .. #cbd5e2, lum 0.25..0.84): multi-layered tapered ribbons + soft PIL glow aura
  - Blazing White-Hot Core (#ffffff, lum > 0.90): razor-sharp leading blade edge & impact cross-star flash

Rows (8 frames each, cols 0..7, natural direction +X right):
  Row 0: slash_arc      - 235-deg multi-ribbon Feibai ink-silk sword/sabre sweep + ember motes
  Row 1: pierce_lance   - Spiral Mach wind-cones -> supersonic needle-lance & trailing streamers
  Row 2: rising_dragon  - Ground-gouge spark burst -> coiled ascending dragon-ribbon uppercut
  Row 3: whirl_tornado  - 360-deg triple-arc whipping blade cyclone + kicked bluestone chips
  Row 4: heavy_crush    - Plunging sky-cleave -> ground-shatter flash, ink shock-clouds & rock shards
  Row 5: cross_rend     - Iai cross-star flash -> twin curved Feibai X-slashes tearing space
  Row 6: boot_dust      - Organic swirling ink-wash footwork dust clouds & skidding gravel
  Row 7: clash_sparks   - Blazing impact cross-star -> directional streaking metal spark needles
"""

import hashlib
import json
import math
import subprocess
import tempfile
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
OUT_WEBP = ROOT / "assets" / "art" / "chapter1_cast" / "hd2d_martial_vfx_strips.webp"
OUT_JSON = ROOT / "assets" / "art" / "chapter1_cast" / "hd2d_martial_vfx_strips_source.json"

CELL = 400
COLS = 8
ROWS = 8
INK = "#0e1319"
QI_DEEP = "#6d7a8a"
QI_MID = "#9aa7b8"
QI_LIGHT = "#ced8e6"
CORE = "#ffffff"


def polar(cx: float, cy: float, r: float, deg: float) -> tuple[float, float]:
    rad = math.radians(deg)
    return (cx + r * math.cos(rad), cy + r * math.sin(rad))


def tapered_ribbon_svg(
    cx: float,
    cy: float,
    r_base: float,
    thickness: float,
    a0: float,
    a1: float,
    *,
    fill: str,
    opacity: float = 1.0,
    head_bias: float = 0.68,
    eccentric: tuple[float, float] = (0.0, 0.0),
    wave_amp: float = 0.0,
    wave_freq: float = 5.0,
    steps: int = 32,
) -> str:
    """Builds a fluid, organic calligraphic arc ribbon:
      - Asymmetric head-heavy taper (`u=0` wispy dry-brush tail -> `u=head_bias` peak belly -> `u=1` razor tip!)
      - Optional `wave_amp` undulation for silk/feibai brush hair texture, ZERO clunky uniform black wire!
    """
    outer_pts = []
    inner_pts = []
    for i in range(steps + 1):
        u = i / float(steps)
        ang = a0 + (a1 - a0) * u
        # Asymmetric calligraphy envelope: long wispy tail, fuller leading belly, sharp tip
        if u < head_bias:
            env = math.sin(0.5 * math.pi * (u / max(0.05, head_bias))) ** 1.35
        else:
            env = math.cos(0.5 * math.pi * ((u - head_bias) / max(0.05, 1.0 - head_bias))) ** 0.72
        ripple = wave_amp * math.sin(u * math.pi * wave_freq) * (1.0 - u * 0.5)
        r_cur = r_base + ripple
        ox, oy = polar(cx + eccentric[0] * env, cy + eccentric[1] * env, r_cur, ang)
        ix, iy = polar(
            cx + eccentric[0] * env * 1.3,
            cy + eccentric[1] * env * 1.3,
            r_cur - thickness * env,
            ang,
        )
        outer_pts.append((ox, oy))
        inner_pts.append((ix, iy))
    pts = outer_pts + list(reversed(inner_pts))
    d = "M " + " L ".join(f"{x:.1f},{y:.1f}" for x, y in pts) + " Z"
    return f'<path d="{d}" fill="{fill}" fill-opacity="{opacity:.3f}"/>'


def feibai_slash_bundle(
    cx: float,
    cy: float,
    r_main: float,
    thick_main: float,
    a0: float,
    a1: float,
    *,
    opacity: float = 1.0,
    eccentric: tuple[float, float] = (-18.0, 0.0),
) -> str:
    """Multi-layered Chinese Feibai (飞白) dry-brush + luminous silk-qi slash arc!"""
    span = a1 - a0
    parts = [
        # 1. Soft atmospheric qi wake behind main arc
        tapered_ribbon_svg(
            cx, cy, r_main + 6.0, thick_main * 1.32, a0 - span * 0.08, a1,
            fill=QI_DEEP, opacity=0.42 * opacity, head_bias=0.62, eccentric=eccentric, wave_amp=2.2, wave_freq=4.0,
        ),
        # 2. Outer centrifugal dark Sumi-ink whip stroke (true calligraphy ink edge, NOT a sticker outline!)
        tapered_ribbon_svg(
            cx, cy, r_main + 3.5, max(5.5, thick_main * 0.24), a0 - span * 0.12, a1 - span * 0.02,
            fill=INK, opacity=0.88 * opacity, head_bias=0.58, eccentric=(eccentric[0] * 0.4, eccentric[1] * 0.4), wave_amp=1.5, wave_freq=6.0,
        ),
        # 3. Main silk-qi body
        tapered_ribbon_svg(
            cx, cy, r_main, thick_main, a0, a1,
            fill=QI_MID, opacity=0.94 * opacity, head_bias=0.70, eccentric=eccentric,
        ),
        # 4. Secondary inner Feibai split-hair dry-brush filament
        tapered_ribbon_svg(
            cx, cy, r_main - thick_main * 0.72, max(4.5, thick_main * 0.22), a0 + span * 0.06, a1 - span * 0.10,
            fill=QI_LIGHT, opacity=0.82 * opacity, head_bias=0.60, eccentric=eccentric, wave_amp=2.8, wave_freq=7.0,
        ),
        # 5. Inner trailing sumi-ink dry-brush filament
        tapered_ribbon_svg(
            cx, cy, r_main - thick_main * 0.92, max(3.5, thick_main * 0.14), a0 - span * 0.05, a0 + span * 0.62,
            fill=INK, opacity=0.72 * opacity, head_bias=0.45, eccentric=eccentric, wave_amp=2.0, wave_freq=5.0,
        ),
        # 6. Razor-sharp white-hot leading blade edge
        tapered_ribbon_svg(
            cx, cy, r_main - 2.0, max(4.5, thick_main * 0.36), a0 + span * 0.18, a1 + span * 0.02,
            fill=CORE, opacity=0.98 * opacity, head_bias=0.76, eccentric=(eccentric[0] * 0.5, eccentric[1] * 0.5),
        ),
    ]
    return "\n".join(parts)


def needle_stroke_svg(
    x0: float,
    y0: float,
    x1: float,
    y1: float,
    width: float,
    fill: str,
    opacity: float = 1.0,
    bias: float = 0.65,
) -> str:
    dx, dy = x1 - x0, y1 - y0
    dist = max(1.0, math.hypot(dx, dy))
    nx, ny = -dy / dist, dx / dist
    mx, my = x0 + dx * bias, y0 + dy * bias
    hw = width * 0.5
    return (
        f'<polygon points="{x0:.1f},{y0:.1f} {mx + nx*hw:.1f},{my + ny*hw:.1f} '
        f'{x1:.1f},{y1:.1f} {mx - nx*hw:.1f},{my - ny*hw:.1f}" '
        f'fill="{fill}" fill-opacity="{opacity:.3f}"/>'
    )


def cross_star_svg(cx: float, cy: float, r_major: float, r_minor: float, rot_deg: float = 0.0, opacity: float = 1.0) -> str:
    """High-contrast anisotropic wuxia impact flash star (`破甲寒星闪`) — crisp needle rays + soft glow!"""
    parts = [
        f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r_major * 0.32:.1f}" fill="{QI_LIGHT}" fill-opacity="{0.42 * opacity:.3f}"/>',
        f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r_major * 0.16:.1f}" fill="{CORE}" fill-opacity="{0.96 * opacity:.3f}"/>',
    ]
    rays = [
        (rot_deg, r_major, max(5.0, r_major * 0.13)),
        (rot_deg + 90.0, r_major * 0.78, max(4.5, r_major * 0.11)),
        (rot_deg + 45.0, r_minor, max(3.5, r_minor * 0.14)),
        (rot_deg + 135.0, r_minor, max(3.5, r_minor * 0.14)),
    ]
    for ang, r_len, w in rays:
        ax0, ay0 = polar(cx, cy, -r_len, ang)
        ax1, ay1 = polar(cx, cy, r_len, ang)
        parts.append(needle_stroke_svg(ax0, ay0, ax1, ay1, w + 3.2, QI_MID, 0.55 * opacity, 0.5))
        parts.append(needle_stroke_svg(ax0, ay0, ax1, ay1, w, CORE, 0.98 * opacity, 0.5))
    return "\n".join(parts)


# ==============================================================================
# ROW 0: SLASH_ARC — 235-deg Fluid Feibai Ink-Silk Sweep + Drifting Qi Embers
# ==============================================================================
def row0_slash_arc(f: int) -> str:
    cx, cy = 180.0, 200.0
    parts = []
    if f == 0:
        parts.append(feibai_slash_bundle(cx, cy, 146, 22, -132, -44, eccentric=(-10, 6)))
        gx, gy = polar(cx, cy, 145, -46)
        parts.append(cross_star_svg(gx, gy, 38, 18, -22))
    elif f == 1:
        parts.append(feibai_slash_bundle(cx + 4, cy, 168, 44, -122, 26, eccentric=(-22, 4)))
        gx, gy = polar(cx + 4, cy, 166, 24)
        parts.append(cross_star_svg(gx, gy, 32, 15, 18, 0.85))
    elif f == 2:
        parts.append(feibai_slash_bundle(cx + 8, cy, 180, 56, -98, 92, eccentric=(-30, 0)))
        parts.append(tapered_ribbon_svg(cx - 4, cy, 132, 14, -64, 76, fill=QI_LIGHT, opacity=0.72, eccentric=(-12, 0)))
        for ang, rad, ln in [(-32, 188, 28), (14, 190, 34), (58, 186, 26)]:
            p0 = polar(cx + 8, cy, rad, ang - 8)
            p1 = polar(cx + 8, cy, rad + 6, ang + 6)
            parts.append(needle_stroke_svg(p0[0], p0[1], p1[0], p1[1], 5.5, CORE, 0.92))
    elif f == 3:
        parts.append(feibai_slash_bundle(cx + 12, cy, 184, 52, -52, 118, eccentric=(-28, -4)))
        parts.append(tapered_ribbon_svg(cx, cy, 138, 16, -28, 98, fill=CORE, opacity=0.78, eccentric=(-10, -2)))
        for ang, rad in [(22, 192), (68, 190), (104, 186)]:
            p0 = polar(cx + 12, cy, rad, ang - 10)
            p1 = polar(cx + 12, cy, rad + 8, ang + 5)
            parts.append(needle_stroke_svg(p0[0], p0[1], p1[0], p1[1], 5.0, QI_LIGHT, 0.88))
    elif f == 4:
        parts.append(feibai_slash_bundle(cx + 16, cy, 182, 36, -4, 128, opacity=0.92, eccentric=(-20, -6)))
        parts.append(tapered_ribbon_svg(cx + 8, cy, 152, 10, 18, 114, fill=QI_LIGHT, opacity=0.65))
    elif f == 5:
        parts.append(feibai_slash_bundle(cx + 18, cy, 180, 24, 34, 134, opacity=0.78, eccentric=(-12, -4)))
    elif f == 6:
        parts.append(tapered_ribbon_svg(cx + 20, cy, 178, 14, 62, 136, fill=QI_LIGHT, opacity=0.56, wave_amp=2.4))
        parts.append(tapered_ribbon_svg(cx + 20, cy, 181, 5, 55, 130, fill=INK, opacity=0.45))
    else:
        parts.append(tapered_ribbon_svg(cx + 22, cy, 176, 8, 86, 138, fill=QI_LIGHT, opacity=0.32, wave_amp=2.0))
    return "\n".join(parts)


# ==============================================================================
# ROW 1: PIERCE_LANCE — Spiral Mach Vortex Rings -> Supersonic Needle-Beam
# ==============================================================================
def row1_pierce_lance(f: int) -> str:
    cy = 200.0
    parts = []
    if f == 0:
        parts.append(cross_star_svg(86, cy, 56, 22, 0))
        parts.append(f'<ellipse cx="76" cy="{cy}" rx="16" ry="48" fill="none" stroke="{QI_LIGHT}" stroke-width="5" opacity="0.85"/>')
        parts.append(f'<ellipse cx="72" cy="{cy}" rx="18" ry="52" fill="none" stroke="{INK}" stroke-width="3" opacity="0.72"/>')
    elif f == 1:
        parts.append(needle_stroke_svg(32, cy, 286, cy, 34, QI_DEEP, 0.48, 0.72))
        parts.append(needle_stroke_svg(38, cy - 5, 276, cy, 10, INK, 0.80, 0.65))
        parts.append(needle_stroke_svg(40, cy, 294, cy, 22, QI_MID, 0.95, 0.76))
        parts.append(needle_stroke_svg(52, cy, 298, cy, 10, CORE, 0.99, 0.80))
        parts.append(f'<ellipse cx="96" cy="{cy}" rx="15" ry="56" fill="none" stroke="{CORE}" stroke-width="4.5" opacity="0.9"/>')
    elif f == 2:
        parts.append(needle_stroke_svg(16, cy, 388, cy, 42, QI_DEEP, 0.50, 0.74))
        parts.append(needle_stroke_svg(22, cy - 11, 368, cy - 2, 8, INK, 0.85, 0.68))
        parts.append(needle_stroke_svg(22, cy + 11, 368, cy + 2, 8, INK, 0.85, 0.68))
        parts.append(needle_stroke_svg(24, cy, 392, cy, 26, QI_MID, 0.96, 0.78))
        parts.append(needle_stroke_svg(38, cy, 395, cy, 12, CORE, 1.0, 0.82))
        for rx, ry in [(135, 62), (235, 46)]:
            parts.append(f'<path d="M {rx+14},{cy-ry} Q {rx-20},{cy} {rx+14},{cy+ry}" fill="none" stroke="{INK}" stroke-width="5" opacity="0.72" stroke-linecap="round"/>')
            parts.append(f'<path d="M {rx+10},{cy-ry+4} Q {rx-18},{cy} {rx+10},{cy+ry-4}" fill="none" stroke="{CORE}" stroke-width="3.2" opacity="0.92" stroke-linecap="round"/>')
        parts.append(cross_star_svg(378, cy, 42, 18, 15))
    elif f == 3:
        parts.append(needle_stroke_svg(56, cy, 394, cy, 32, QI_LIGHT, 0.88, 0.78))
        parts.append(needle_stroke_svg(78, cy, 396, cy, 13, CORE, 0.98, 0.82))
        for dy, x0 in [(-22, 88), (22, 96), (-12, 130), (12, 124)]:
            parts.append(needle_stroke_svg(x0, cy + dy, 378, cy + dy * 0.35, 6.5, INK if abs(dy) > 16 else QI_MID, 0.78))
        for rx, ry in [(185, 58), (295, 48)]:
            parts.append(f'<ellipse cx="{rx}" cy="{cy}" rx="14" ry="{ry}" fill="none" stroke="{QI_LIGHT}" stroke-width="3.6" opacity="0.80"/>')
    elif f == 4:
        for dy, w, col, op in [(-20, 7, QI_MID, 0.75), (0, 14, CORE, 0.95), (20, 7, QI_MID, 0.75), (-9, 5, INK, 0.70)]:
            parts.append(needle_stroke_svg(118, cy + dy, 392, cy + dy * 0.35, w, col, op, 0.72))
        parts.append(cross_star_svg(376, cy, 36, 14, 28, 0.90))
    elif f == 5:
        for dy, col in [(-18, QI_LIGHT), (0, CORE), (18, QI_LIGHT)]:
            parts.append(needle_stroke_svg(175, cy + dy, 390, cy + dy * 0.4, 7.5, col, 0.68, 0.70))
    elif f == 6:
        parts.append(needle_stroke_svg(225, cy, 388, cy, 6.0, QI_LIGHT, 0.46, 0.65))
        parts.append(f'<ellipse cx="326" cy="{cy}" rx="16" ry="54" fill="none" stroke="{QI_LIGHT}" stroke-width="2.8" opacity="0.45"/>')
    else:
        parts.append(needle_stroke_svg(275, cy, 386, cy, 3.5, QI_LIGHT, 0.28, 0.60))
    return "\n".join(parts)


# ==============================================================================
# ROW 2: RISING_DRAGON — Ground-Scrape Spark Burst -> Coiled Ascending Slash
# ==============================================================================
def row2_rising_dragon(f: int) -> str:
    parts = []
    if f == 0:
        parts.append(cross_star_svg(172, 344, 48, 20, 14))
        parts.append(feibai_slash_bundle(172, 268, 96, 24, 34, 128, eccentric=(-12, 8)))
    elif f == 1:
        parts.append(feibai_slash_bundle(164, 246, 142, 42, -16, 106, eccentric=(-24, 6)))
    elif f == 2:
        parts.append(feibai_slash_bundle(172, 204, 170, 52, -72, 88, eccentric=(-32, 6)))
        parts.append(tapered_ribbon_svg(160, 212, 126, 15, -52, 74, fill=CORE, opacity=0.80))
    elif f == 3:
        parts.append(feibai_slash_bundle(178, 182, 174, 48, -106, 54, eccentric=(-30, 10)))
        gx, gy = polar(178, 182, 170, -102)
        parts.append(cross_star_svg(gx, gy, 36, 15, 22, 0.90))
        for px, py in [(225, 34), (268, 62), (298, 106)]:
            parts.append(needle_stroke_svg(px - 8, py + 14, px + 8, py - 14, 5.5, CORE, 0.90))
    elif f == 4:
        parts.append(feibai_slash_bundle(182, 174, 170, 36, -124, 18, opacity=0.90, eccentric=(-22, 12)))
    elif f == 5:
        parts.append(feibai_slash_bundle(184, 168, 166, 24, -130, -18, opacity=0.76, eccentric=(-14, 8)))
    elif f == 6:
        parts.append(tapered_ribbon_svg(184, 164, 162, 14, -132, -52, fill=QI_LIGHT, opacity=0.52, wave_amp=2.5))
    else:
        parts.append(tapered_ribbon_svg(186, 160, 158, 8, -132, -82, fill=QI_LIGHT, opacity=0.28))
    return "\n".join(parts)


# ==============================================================================
# ROW 3: WHIRL_TORNADO — 360-deg Triple-Blade Whipping Cyclone + Stone Chips
# ==============================================================================
def row3_whirl_tornado(f: int) -> str:
    cx, cy = 200.0, 224.0
    if f >= 7:
        b_fade = tapered_ribbon_svg(0, 0, 182, 10, 20, 210, fill=QI_LIGHT, opacity=0.32, wave_amp=3.0)
        return f'<g transform="translate({cx},{cy}) scale(1.0, 0.44)">{b_fade}</g>'
    rot = f * 58.0
    scale_r = 0.70 + 0.062 * min(f, 5)
    r_out = 176.0 * scale_r
    thick = 42.0 * (1.05 - 0.10 * max(0, f - 2))
    op = 0.68 if f == 6 else 1.0
    b1 = feibai_slash_bundle(0, 0, r_out, thick, rot, rot + 156, opacity=op, eccentric=(-16, 0))
    b2 = feibai_slash_bundle(0, 0, r_out * 0.90, thick * 0.85, rot + 180, rot + 334, opacity=op * 0.92, eccentric=(16, 0))
    b3 = tapered_ribbon_svg(0, 0, r_out * 0.68, thick * 0.35, rot + 85, rot + 245, fill=CORE, opacity=0.72 * op)
    debris = []
    if 1 <= f <= 5:
        for k in range(5):
            ang = math.radians(rot + k * 72 + 18)
            px = cx + math.cos(ang) * (r_out + 10)
            py = cy + math.sin(ang) * (r_out * 0.44 + 6) - f * 5
            tx = px - math.sin(ang) * 22
            ty = py + math.cos(ang) * 9
            debris.append(needle_stroke_svg(tx, ty, px, py, 5.5, CORE if k % 2 == 0 else QI_LIGHT, 0.88 * op))
    return f'<g transform="translate({cx},{cy}) scale(1.0, 0.44)">{b1}\n{b2}\n{b3}</g>\n' + "\n".join(debris)


# ==============================================================================
# ROW 4: HEAVY_CRUSH — Plunging Cleave -> Blinding Shatter & Jagged Stone Shards
# ==============================================================================
def row4_heavy_crush(f: int) -> str:
    gy = 320.0
    parts = []
    if f == 0:
        parts.append(needle_stroke_svg(200, 10, 200, 286, 48, QI_DEEP, 0.52, 0.72))
        parts.append(needle_stroke_svg(184, 24, 192, 276, 12, INK, 0.82, 0.68))
        parts.append(needle_stroke_svg(216, 28, 208, 276, 12, INK, 0.82, 0.68))
        parts.append(needle_stroke_svg(200, 14, 200, 294, 28, QI_MID, 0.96, 0.76))
        parts.append(needle_stroke_svg(200, 20, 200, 298, 13, CORE, 1.0, 0.80))
    elif f == 1:
        parts.append(needle_stroke_svg(200, 18, 200, gy, 68, QI_MID, 0.92, 0.82))
        parts.append(needle_stroke_svg(200, 26, 200, gy, 28, CORE, 1.0, 0.85))
        parts.append(f'<ellipse cx="200" cy="{gy}" rx="115" ry="22" fill="{CORE}" fill-opacity="0.92"/>')
        parts.append(cross_star_svg(200, gy - 10, 88, 34, 0))
    elif f in (2, 3, 4, 5):
        t = (f - 1) / 4.0
        span = 72 + 114 * t
        h = 84 + 38 * math.sin(t * math.pi)
        op = 1.0 if f <= 4 else 0.78
        if f <= 4:
            parts.append(f'<ellipse cx="200" cy="{gy+4}" rx="{95 + 78*t:.1f}" ry="{22*(1.1-0.4*t):.1f}" fill="{QI_LIGHT}" fill-opacity="{0.65*op:.2f}"/>')
        for sign in (-1, 1):
            # Sweeping UPWARD shock-wave plume on each side (negative SVG angles = upward -Y!)
            a0 = -98 if sign > 0 else -82
            a1 = -8 if sign > 0 else -172
            parts.append(
                tapered_ribbon_svg(
                    200 + sign * (span * 0.30), gy + 26, span * 0.78, 36 * (1.1 - 0.35 * t),
                    a0, a1, fill=QI_MID, opacity=0.92 * op, head_bias=0.65, wave_amp=3.5,
                )
            )
            parts.append(
                tapered_ribbon_svg(
                    200 + sign * (span * 0.30), gy + 26, span * 0.78 + 4, 10 * (1.1 - 0.3 * t),
                    a0, a1, fill=INK, opacity=0.82 * op, head_bias=0.60,
                )
            )
            parts.append(
                tapered_ribbon_svg(
                    200 + sign * (span * 0.28), gy + 24, span * 0.72, 15 * (1.1 - 0.35 * t),
                    a0, a1, fill=CORE, opacity=0.95 * op, head_bias=0.72,
                )
            )
            # Jagged flying stone splinters!
            for sk, (ang_k, dist_k, sz) in enumerate([(42, 0.85, 13), (66, 1.02, 9)]):
                rad = math.radians(ang_k)
                rx = 200 + sign * math.cos(rad) * (span * dist_k)
                ry = gy - math.sin(rad) * (h * dist_k) - t * 16
                parts.append(
                    f'<polygon points="{rx:.1f},{ry-sz:.1f} {rx+sz*0.85:.1f},{ry+sz*0.5:.1f} '
                    f'{rx-sz*0.3:.1f},{ry+sz*0.8:.1f} {rx-sz*0.9:.1f},{ry-sz*0.2:.1f}" '
                    f'fill="{QI_DEEP if sk==0 else QI_LIGHT}" stroke="{INK}" stroke-width="2.6" opacity="{op:.2f}"/>'
                )
    else:
        op = 0.52 if f == 6 else 0.26
        for sign in (-1, 1):
            cx_p = 200 + sign * (158 + (f - 6) * 22)
            parts.append(f'<ellipse cx="{cx_p}" cy="{gy-28}" rx="34" ry="20" fill="{QI_LIGHT}" fill-opacity="{op:.2f}"/>')
    return "\n".join(parts)


# ==============================================================================
# ROW 5: CROSS_REND — Blinding Iai Star -> Twin Curved Feibai X-Slashes
# ==============================================================================
def row5_cross_rend(f: int) -> str:
    parts = []
    if f == 0:
        parts.append(cross_star_svg(200, 200, 96, 32, 8))
    elif f == 1:
        parts.append(needle_stroke_svg(32, 42, 368, 358, 38, QI_MID, 0.94, 0.56))
        parts.append(needle_stroke_svg(28, 46, 364, 362, 9, INK, 0.85, 0.52))
        parts.append(needle_stroke_svg(40, 50, 360, 350, 15, CORE, 1.0, 0.56))
        parts.append(cross_star_svg(334, 66, 46, 18, 20))
    elif f in (2, 3, 4):
        w = 36 if f == 2 else (28 if f == 3 else 18)
        op = 1.0 if f <= 3 else 0.88
        for (x0, y0, x1, y1) in [(28, 38, 372, 362), (372, 38, 28, 362)]:
            parts.append(needle_stroke_svg(x0, y0, x1, y1, w * 1.35, QI_DEEP, 0.45 * op, 0.52))
            parts.append(needle_stroke_svg(x0, y0 + 5, x1, y1 + 5, w * 0.28, INK, 0.84 * op, 0.50))
            parts.append(needle_stroke_svg(x0, y0, x1, y1, w, QI_MID, 0.95 * op, 0.52))
            parts.append(needle_stroke_svg(x0 + (x1 - x0) * 0.05, y0 + (y1 - y0) * 0.05, x1 - (x1 - x0) * 0.05, y1 - (y1 - y0) * 0.05, w * 0.42, CORE, 1.0 * op, 0.52))
        if f in (2, 3):
            parts.append(cross_star_svg(200, 200, 54 if f == 2 else 38, 20, 45, 0.95))
    elif f in (5, 6):
        w = 10 if f == 5 else 5
        op = 0.72 if f == 5 else 0.42
        for (x0, y0, x1, y1) in [(24, 34, 376, 366), (376, 34, 24, 366)]:
            parts.append(needle_stroke_svg(x0, y0, x1, y1, w + 4, QI_LIGHT, op * 0.7, 0.5))
            parts.append(needle_stroke_svg(x0, y0, x1, y1, w, CORE, op, 0.5))
    else:
        parts.append(cross_star_svg(200, 200, 28, 10, 45, 0.35))
    return "\n".join(parts)


# ==============================================================================
# ROW 6: BOOT_DUST — Swirling Ink-Wash Dust Plumes & Skidding Gravel
# ==============================================================================
def row6_boot_dust(f: int) -> str:
    gy = 334.0
    t = f / 7.0
    op = 0.95 if f < 4 else max(0.18, 0.95 - (f - 3) * 0.20)
    parts = [f'<g opacity="{op:.2f}">']
    # Soft organic ink-wash puffs + wispy curl ribbon (ZERO hard snowman black circle outlines!)
    clouds = [
        (252 - 118 * t, gy - 18 - 44 * t, 30 + 22 * math.sin(min(1.0, t * 1.35) * math.pi * 0.85), 20 + 16 * t, -16),
        (268 - 74 * t, gy - 12 - 24 * t, 24 + 16 * math.sin(min(1.0, t * 1.3) * math.pi * 0.85), 16 + 12 * t, 12),
        (230 - 154 * t, gy - 28 - 62 * t, 20 + 24 * t, 15 + 16 * t, -28),
    ]
    for px, py, rx, ry, rot in clouds:
        parts.append(
            f'<g transform="translate({px:.1f},{py:.1f}) rotate({rot})">'
            f'<ellipse cx="0" cy="4" rx="{rx*1.08:.1f}" ry="{ry*1.05:.1f}" fill="{QI_DEEP}" fill-opacity="0.48"/>'
            f'<ellipse cx="0" cy="0" rx="{rx:.1f}" ry="{ry:.1f}" fill="{QI_LIGHT}" fill-opacity="0.82"/>'
            f'<ellipse cx="{rx*0.18:.1f}" cy="{-ry*0.22:.1f}" rx="{rx*0.52:.1f}" ry="{ry*0.48:.1f}" fill="{CORE}" fill-opacity="0.65"/>'
            f'</g>'
        )
    # Calligraphic wind-curl streak & kicked stone grit
    parts.append(
        tapered_ribbon_svg(
            255 - 95 * t, gy - 8, 46 + 44 * t, 10 * (1.0 - 0.5 * t), 155, 255,
            fill=QI_MID, opacity=0.75,
        )
    )
    if f <= 4:
        for gx_off, gy_off in [(-45, -18), (-82, -38), (-28, -32)]:
            sx = 265 + gx_off * (0.5 + t * 1.2)
            sy = gy + gy_off * (0.4 + t * 1.3)
            parts.append(f'<polygon points="{sx:.1f},{sy-4:.1f} {sx+5:.1f},{sy+3:.1f} {sx-4:.1f},{sy+4:.1f}" fill="{INK}" fill-opacity="0.72"/>')
    parts.append("</g>")
    return "\n".join(parts)


# ==============================================================================
# ROW 7: CLASH_SPARKS — Blazing Cross-Star Flash -> Streaking Metal Spark Needles
# ==============================================================================
def row7_clash_sparks(f: int) -> str:
    cx, cy = 200.0, 200.0
    parts = []
    if f == 0:
        parts.append(cross_star_svg(cx, cy, 118, 46, 14))
        parts.append(cross_star_svg(cx, cy, 76, 28, 59, 0.90))
        return "\n".join(parts)
    if f == 1:
        parts.append(cross_star_svg(cx, cy, 86, 32, 18, 0.92))
    t = f / 7.0
    op = 1.0 if f <= 4 else max(0.18, 1.0 - (f - 4) * 0.27)
    parts.append(f'<g opacity="{op:.2f}">')
    if f <= 3:
        r_ring = 34 + 86 * t
        parts.append(f'<circle cx="{cx}" cy="{cy}" r="{r_ring:.1f}" fill="none" stroke="{QI_LIGHT}" stroke-width="{6.5 - f*1.4:.1f}" stroke-opacity="0.65"/>')
    angles = [-168, -142, -112, -82, -48, -22, 6, 34, 64, 98, 128, 156, 178]
    for i, ang in enumerate(angles):
        speed = 0.72 + 0.16 * (i % 3)
        r0 = 14 + 124 * (t ** 0.82) * speed
        streak_len = (64 - 34 * t) * (1.15 if i % 2 == 0 else 0.82)
        x0, y0 = polar(cx, cy, r0, ang)
        x1, y1 = polar(cx, cy, min(192.0, r0 + streak_len), ang)
        w = 7.2 if i % 2 == 0 else 5.2
        parts.append(needle_stroke_svg(x0, y0, x1, y1, w + 3.5, QI_MID, 0.65, 0.68))
        parts.append(needle_stroke_svg(x0, y0, x1, y1, w, CORE if i % 2 == 0 else QI_LIGHT, 0.98, 0.72))
    parts.append("</g>")
    return "\n".join(parts)


ROW_BUILDERS = [
    ("slash_arc", row0_slash_arc),
    ("pierce_lance", row1_pierce_lance),
    ("rising_dragon", row2_rising_dragon),
    ("whirl_tornado", row3_whirl_tornado),
    ("heavy_crush", row4_heavy_crush),
    ("cross_rend", row5_cross_rend),
    ("boot_dust", row6_boot_dust),
    ("clash_sparks", row7_clash_sparks),
]


def add_luminous_qi_aura(im: Image.Image) -> Image.Image:
    """Adds a soft cell-clamped PIL Gaussian qi-glow behind bright strokes so slashes feel luminous & fluid!"""
    arr = np.asarray(im, dtype=np.float32)
    lum = 0.299 * arr[:, :, 0] + 0.587 * arr[:, :, 1] + 0.114 * arr[:, :, 2]
    # Extract bright qi/core pixels (exclude dark sumi ink lum < 55) so ink doesn't muddy the glow!
    glow_src = np.zeros_like(arr)
    bright_mask = (lum > 65.0) & (arr[:, :, 3] > 10.0)
    glow_src[bright_mask, 0] = 165.0
    glow_src[bright_mask, 1] = 178.0
    glow_src[bright_mask, 2] = 195.0
    glow_src[bright_mask, 3] = np.clip(arr[bright_mask, 3] * 0.52, 0.0, 255.0)

    glow_im = Image.fromarray(glow_src.astype(np.uint8), mode="RGBA").filter(ImageFilter.GaussianBlur(radius=8.5))
    # Clamp 4px margin inside every 400x400 cell so adjacent VFX frames never bleed across UV boundaries!
    g_arr = np.asarray(glow_im).copy()
    for r in range(ROWS):
        y0, y1 = r * CELL, (r + 1) * CELL
        g_arr[y0 : y0 + 4, :, 3] = 0
        g_arr[y1 - 4 : y1, :, 3] = 0
    for c in range(COLS):
        x0, x1 = c * CELL, (c + 1) * CELL
        g_arr[:, x0 : x0 + 4, 3] = 0
        g_arr[:, x1 - 4 : x1, 3] = 0

    out = Image.fromarray(g_arr, mode="RGBA")
    out.alpha_composite(im)
    return out


def main() -> None:
    OUT_WEBP.parent.mkdir(parents=True, exist_ok=True)
    total_w = CELL * COLS
    total_h = CELL * ROWS
    groups = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{total_w}" height="{total_h}" viewBox="0 0 {total_w} {total_h}">']
    groups.append("<defs>")
    for r_idx in range(ROWS):
        for c_idx in range(COLS):
            ox, oy = c_idx * CELL, r_idx * CELL
            groups.append(f'<clipPath id="cp_{r_idx}_{c_idx}"><rect x="{ox+5}" y="{oy+5}" width="{CELL-10}" height="{CELL-10}"/></clipPath>')
    groups.append("</defs>")

    strips_meta = {}
    for r_idx, (name, fn) in enumerate(ROW_BUILDERS):
        strips_meta[name] = {"row": r_idx, "frames": COLS, "cell_size": [CELL, CELL]}
        for c_idx in range(COLS):
            ox, oy = c_idx * CELL, r_idx * CELL
            body = fn(c_idx)
            groups.append(f'<g clip-path="url(#cp_{r_idx}_{c_idx})"><g transform="translate({ox},{oy})">{body}</g></g>')
    groups.append("</svg>")

    svg_text = "\n".join(groups)
    with tempfile.TemporaryDirectory() as tmp:
        svg_p = Path(tmp) / "vfx.svg"
        png_p = Path(tmp) / "vfx.png"
        svg_p.write_text(svg_text, encoding="utf-8")
        subprocess.run(
            ["inkscape", str(svg_p), "--export-type=png", f"--export-filename={png_p}", f"--export-width={total_w}", f"--export-height={total_h}"],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        raw_im = Image.open(png_p).convert("RGBA")
        im = add_luminous_qi_aura(raw_im)
        im.save(OUT_WEBP, "WEBP", quality=92, method=6)

    digest = hashlib.sha256(OUT_WEBP.read_bytes()).hexdigest()
    prov = {
        "purpose": "8x8 (64-frame) Feibai dry-brush ink-silk + luminous qi-aura martial VFX sprite sheet coupled to weapon swings, impacts, and footwork.",
        "generator": "tools/render_hd2d_vfx_strips.py",
        "license": "Original procedural Inkscape Feibai calligraphy + PIL luminous qi-aura artwork generated in-repo.",
        "sheet_size": [total_w, total_h],
        "cell_size": [CELL, CELL],
        "sha256": digest,
        "strips": strips_meta,
    }
    OUT_JSON.write_text(json.dumps(prov, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Rendered {OUT_WEBP} ({OUT_WEBP.stat().st_size:,} bytes) + {OUT_JSON.name}")


if __name__ == "__main__":
    main()
