#!/usr/bin/env python3
"""Generate seamless 1024px PBR stone/ceramic textures + normal maps and a 1024px
hand-painted Song-ink & watercolor botanical atlas for the Pine Courtyard 3D overhaul:
  - bluestone_albedo.webp + bluestone_normal.png (quarried Sichuan bluestone + chisel marks)
  - cloud_relief_albedo.webp + cloud_relief_normal.png (carved auspicious cloud-scroll stone inlay)
  - celadon_tile_albedo.webp + celadon_tile_normal.png (peacock-celadon glaze + kiln ice-crackle)
  - wuxia_flora_atlas.webp (4-quadrant painterly botanical sprites: Sword-Orchid, Woodland Fern,
    Golden Osmanthus blossoms, and Mountain Wildflowers)
  - source.json provenance manifest
"""

import hashlib
import json
import math
import random
import subprocess
import tempfile
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "assets" / "art" / "courtyard_3d"


def tileable_fbm(size: int, base_freq: int = 4, octaves: int = 5, seed: int = 42) -> np.ndarray:
    """Generates a 100% seamless tileable multi-octave 2D noise array in [0, 1]."""
    rng = np.random.default_rng(seed)
    acc = np.zeros((size, size), dtype=np.float32)
    amp = 1.0
    total_amp = 0.0
    for o in range(octaves):
        freq = base_freq * (2 ** o)
        if freq >= size:
            break
        grid = rng.random((freq, freq), dtype=np.float32)
        # Tile 3x3 and resize middle to preserve seamless wrap!
        tiled = np.tile(grid, (3, 3))
        img = Image.fromarray((tiled * 255.0).astype(np.uint8), mode="L")
        up = img.resize((size * 3, size * 3), resample=Image.BICUBIC)
        crop = np.asarray(up.crop((size, size, size * 2, size * 2)), dtype=np.float32) / 255.0
        acc += crop * amp
        total_amp += amp
        amp *= 0.52
    acc /= max(1e-5, total_amp)
    return np.clip((acc - acc.min()) / max(1e-5, acc.max() - acc.min()), 0.0, 1.0)


def height_to_normal_map(height: np.ndarray, strength: float = 3.2) -> Image.Image:
    """Converts a seamless [0..1] heightfield into an OpenGL/Godot tangent-space normal map (+Y up)."""
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 0.5 * strength
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * 0.5 * strength
    nx = -dx
    ny = -dy
    nz = np.ones_like(height)
    norm = np.sqrt(nx * nx + ny * ny + nz * nz)
    rgb = np.stack([
        (nx / norm * 0.5 + 0.5) * 255.0,
        (ny / norm * 0.5 + 0.5) * 255.0,
        (nz / norm * 0.5 + 0.5) * 255.0,
    ], axis=-1).clip(0, 255).astype(np.uint8)
    return Image.fromarray(rgb, mode="RGB")


def render_svg_rgba(svg_body: str, w: int, h: int) -> Image.Image:
    svg_doc = f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{svg_body}</svg>'
    with tempfile.TemporaryDirectory() as td:
        svg_p = Path(td) / "in.svg"
        png_p = Path(td) / "out.png"
        svg_p.write_text(svg_doc, encoding="utf-8")
        subprocess.run(["inkscape", str(svg_p), "--export-type=png", f"--export-filename={png_p}"], check=True)
        return Image.open(png_p).convert("RGBA")


def build_bluestone_textures() -> list[str]:
    sz = 1024
    macro = tileable_fbm(sz, base_freq=4, octaves=5, seed=101)
    veins = tileable_fbm(sz, base_freq=8, octaves=4, seed=202)
    fine = tileable_fbm(sz, base_freq=32, octaves=3, seed=303)

    # Diagonal stone-mason chisel grooves (斩假石錾道肌理, seamless periodic wave)
    yy, xx = np.meshgrid(np.arange(sz, dtype=np.float32) / sz, np.arange(sz, dtype=np.float32) / sz, indexing="ij")
    chisel_phase = (xx * 58.0 + yy * 22.0 + (macro - 0.5) * 1.8) * (2.0 * math.pi)
    chisel = (np.sin(chisel_phase) * 0.5 + 0.5) * (0.45 + 0.55 * fine)

    # Subtle natural broken stone fractures (masked by macro noise so zero closed contour loops!)
    crack_field = np.abs(veins - 0.52)
    cracks = (1.0 - np.clip(crack_field / 0.018, 0.0, 1.0)) * np.clip((macro - 0.48) * 3.2, 0.0, 1.0)
    pits = np.clip((0.26 - fine) / 0.26, 0.0, 1.0) * macro

    height = np.clip(macro * 0.48 + chisel * 0.24 + fine * 0.20 - cracks * 0.34 - pits * 0.22, 0.0, 1.0)

    # Quarried Sichuan Bluestone palette: cool slate-blue + warm sandstone mineral clouds + mossy patina
    cool_slate = np.array([124, 132, 135], dtype=np.float32)
    warm_ochre = np.array([154, 146, 130], dtype=np.float32)
    deep_vein = np.array([86, 92, 90], dtype=np.float32)
    moss_tint = np.array([76, 98, 68], dtype=np.float32)

    mix_w = np.clip((macro - 0.25) / 0.55, 0.0, 1.0)[..., None]
    rgb = cool_slate * (1.0 - mix_w) + warm_ochre * mix_w
    rgb *= (0.82 + 0.26 * fine[..., None] + 0.10 * (chisel[..., None] - 0.5))
    rgb = rgb * (1.0 - cracks[..., None] * 0.46) + deep_vein * (cracks[..., None] * 0.46)
    moss_m = np.clip((veins * macro - 0.44) / 0.28, 0.0, 0.42)[..., None]
    rgb = rgb * (1.0 - moss_m) + moss_tint * moss_m

    albedo_path = OUT_DIR / "bluestone_albedo.webp"
    normal_path = OUT_DIR / "bluestone_normal.png"
    Image.fromarray(rgb.clip(0, 255).astype(np.uint8), mode="RGB").save(albedo_path, "WEBP", quality=90)
    height_to_normal_map(height, strength=3.6).save(normal_path, "PNG")
    return [albedo_path.name, normal_path.name]


def build_cloud_relief_stone() -> list[str]:
    """Carved Song-Dynasty Auspicious Cloud & Lotus Border Stone Slab (丹陛祥云浮雕地石)."""
    sz = 512
    svg = """
    <rect x="0" y="0" width="512" height="512" fill="#707070"/>
    <rect x="18" y="18" width="476" height="476" rx="14" fill="#525252" stroke="#b8b8b8" stroke-width="12"/>
    <rect x="38" y="38" width="436" height="436" rx="8" fill="#5a5a5a" stroke="#9e9e9e" stroke-width="6"/>
    <!-- Corner Ruyi Fretwork -->
    <g fill="none" stroke="#c6c6c6" stroke-width="9" stroke-linecap="round">
      <path d="M 58 108 L 58 58 L 108 58 M 404 58 L 454 58 L 454 108"/>
      <path d="M 58 404 L 58 454 L 108 454 M 404 454 L 454 454 L 454 404"/>
    </g>
    <!-- Central Auspicious Cloud & Taiji-Lotus Medallion -->
    <circle cx="256" cy="256" r="146" fill="#4c4c4c" stroke="#c8c8c8" stroke-width="10"/>
    <circle cx="256" cy="256" r="126" fill="none" stroke="#8e8e8e" stroke-width="4" stroke-dasharray="14,8"/>
    <g fill="#bdbdbd" stroke="#e4e4e4" stroke-width="4">
      <path d="M 256 146 C 292 146 312 178 286 202 C 322 196 346 228 320 256 C 346 284 322 316 286 310 C 312 334 292 366 256 366 C 220 366 200 334 226 310 C 190 316 166 284 192 256 C 166 228 190 196 226 202 C 200 178 220 146 256 146 Z"/>
    </g>
    <circle cx="256" cy="256" r="54" fill="#606060" stroke="#dfdfdf" stroke-width="8"/>
    <circle cx="256" cy="256" r="24" fill="#d4d4d4"/>
    <!-- Swirling Cloud Tendrils Left & Right -->
    <g fill="none" stroke="#d0d0d0" stroke-width="11" stroke-linecap="round">
      <path d="M 88 256 C 88 205 132 205 132 238 C 132 262 106 266 108 245"/>
      <path d="M 424 256 C 424 307 380 307 380 274 C 380 250 406 246 404 267"/>
      <path d="M 256 88 C 307 88 307 132 274 132"/>
      <path d="M 256 424 C 205 424 205 380 238 380"/>
    </g>
    """
    relief_img = render_svg_rgba(svg, sz, sz).convert("L").filter(ImageFilter.GaussianBlur(radius=2.2))
    relief = np.asarray(relief_img, dtype=np.float32) / 255.0
    grain = tileable_fbm(sz, base_freq=12, octaves=4, seed=404)
    height = np.clip(relief * 0.76 + grain * 0.24, 0.0, 1.0)

    # Stone patina: recessed dark mossy grooves, raised pale-warm worn limestone highlights
    recess = np.array([58, 66, 63], dtype=np.float32)
    raised = np.array([196, 191, 176], dtype=np.float32)
    h3 = height[..., None]
    rgb = recess * (1.0 - h3) + raised * h3
    rgb *= (0.90 + 0.20 * grain[..., None])

    albedo_p = OUT_DIR / "cloud_relief_albedo.webp"
    normal_p = OUT_DIR / "cloud_relief_normal.png"
    Image.fromarray(rgb.clip(0, 255).astype(np.uint8), mode="RGB").save(albedo_p, "WEBP", quality=92)
    height_to_normal_map(height, strength=7.2).save(normal_p, "PNG")
    return [albedo_p.name, normal_p.name]


def build_celadon_glaze_textures() -> list[str]:
    """Peacock-Celadon Glazed Roof Tile Texture + Ice-Crackle (开片冰裂纹) Normal Map."""
    sz = 512
    glaze_cloud = tileable_fbm(sz, base_freq=4, octaves=4, seed=505)
    fine = tileable_fbm(sz, base_freq=16, octaves=3, seed=606)

    # Voronoi-like kiln crackle network (冰裂开片釉纹)
    rng = random.Random(707)
    pts = [(rng.uniform(0, sz), rng.uniform(0, sz)) for _ in range(95)]
    yy, xx = np.mgrid[0:sz, 0:sz].astype(np.float32)
    d1 = np.full((sz, sz), 1e9, dtype=np.float32)
    d2 = np.full((sz, sz), 1e9, dtype=np.float32)
    for px, py in pts:
        dx = np.abs(xx - px)
        dx = np.minimum(dx, sz - dx)
        dy = np.abs(yy - py)
        dy = np.minimum(dy, sz - dy)
        dist = np.sqrt(dx * dx + dy * dy)
        mask = dist < d1
        d2 = np.where(mask, d1, np.minimum(d2, dist))
        d1 = np.where(mask, dist, d1)
    edge_dist = d2 - d1
    crackle = 1.0 - np.clip(edge_dist / 1.8, 0.0, 1.0)

    # Horizontal tile-joint collar groove at v = 0.0 / 1.0
    v_coord = yy / float(sz)
    joint_groove = np.exp(-np.minimum(v_coord, 1.0 - v_coord) * 28.0)

    height = np.clip(0.65 + glaze_cloud * 0.20 + fine * 0.10 - crackle * 0.22 - joint_groove * 0.45, 0.0, 1.0)

    deep_peacock = np.array([34, 118, 112], dtype=np.float32)
    luminous_celadon = np.array([102, 208, 190], dtype=np.float32)
    crackle_ink = np.array([20, 66, 66], dtype=np.float32)

    g_mix = np.clip(glaze_cloud * 0.75 + fine * 0.25, 0.0, 1.0)[..., None]
    rgb = deep_peacock * (1.0 - g_mix) + luminous_celadon * g_mix
    rgb = rgb * (1.0 - crackle[..., None] * 0.45) + crackle_ink * (crackle[..., None] * 0.45)
    rgb *= (1.0 - joint_groove[..., None] * 0.38)

    albedo_p = OUT_DIR / "celadon_tile_albedo.webp"
    normal_p = OUT_DIR / "celadon_tile_normal.png"
    Image.fromarray(rgb.clip(0, 255).astype(np.uint8), mode="RGB").save(albedo_p, "WEBP", quality=92)
    height_to_normal_map(height, strength=2.8).save(normal_p, "PNG")
    return [albedo_p.name, normal_p.name]


def build_wuxia_flora_atlas() -> str:
    """1024x1024 RGBA Hand-Painted Song-Ink & Watercolor Botanical Atlas (4x 512x512 quadrants):
      Q0 (0,0): Graceful Sword-Orchid & Liriope Tuft (春兰与书带草)
      Q1 (512,0): Woodland Pinnate Fern & Mossy Hosta (翠羽蕨与玉簪叶)
      Q2 (0,512): Golden Osmanthus Flowering Spray (丹桂金粟繁花枝)
      Q3 (512,512): Mountain Wild Chrysanthemums & Asters (野秋菊与白雏菊草簇)
    """
    rng = random.Random(202612)
    parts: list[str] = ["""
    <defs>
      <linearGradient id="bladeJade" x1="0" y1="1" x2="0" y2="0">
        <stop offset="0%" stop-color="#16291b"/>
        <stop offset="45%" stop-color="#35683d"/>
        <stop offset="85%" stop-color="#6ca156"/>
        <stop offset="100%" stop-color="#a2cb73"/>
      </linearGradient>
      <linearGradient id="fernEmerald" x1="0" y1="1" x2="0" y2="0">
        <stop offset="0%" stop-color="#183020"/>
        <stop offset="55%" stop-color="#3f7848"/>
        <stop offset="100%" stop-color="#87be68"/>
      </linearGradient>
      <linearGradient id="osmanthusLeaf" x1="0" y1="1" x2="1" y2="0">
        <stop offset="0%" stop-color="#1f3822"/>
        <stop offset="60%" stop-color="#3e6b38"/>
        <stop offset="100%" stop-color="#6f9c54"/>
      </linearGradient>
    </defs>
    """]

    # --- Q0 (0..512, 0..512): Sword-Orchid & Liriope (春兰书带草, clipped strictly inside 0..508) ---
    parts.append('<clipPath id="clipQ0"><rect x="4" y="4" width="500" height="504"/></clipPath>')
    parts.append('<g clip-path="url(#clipQ0)">')
    for i in range(17):
        bx = 252 + (i - 8) * 13
        lean = (i - 8) * 20 + rng.uniform(-14, 14)
        top_y = rng.uniform(58, 195)
        w = rng.uniform(11, 18)
        ctrl_x = bx + lean * 0.62
        ctrl_y = 498 - (498 - top_y) * 0.64
        tip_x = bx + lean * 1.22
        parts.append(
            f'<path d="M {bx-w*0.45:.1f} 504 Q {ctrl_x-w*0.5:.1f} {ctrl_y:.1f} {tip_x:.1f} {top_y:.1f} '
            f'Q {ctrl_x+w*0.5:.1f} {ctrl_y+8:.1f} {bx+w*0.45:.1f} 504 Z" '
            f'fill="url(#bladeJade)" stroke="#132217" stroke-width="2.6" stroke-linejoin="round"/>'
        )
    # Pale jade-ivory spring orchid blossoms (兰花)
    for ox, oy, sc in [(196, 186, 1.0), (294, 152, 1.08), (342, 228, 0.88)]:
        parts.append(f'<g transform="translate({ox},{oy}) scale({sc})">')
        for a in [0, 72, 144, 216, 288]:
            parts.append(
                f'<ellipse cx="0" cy="-18" rx="7.5" ry="20" transform="rotate({a})" '
                f'fill="#edf5dc" stroke="#2c4530" stroke-width="2.2"/>'
            )
        parts.append('<circle cx="0" cy="0" r="7" fill="#d97b54" stroke="#2a1d18" stroke-width="2"/>')
        parts.append('</g>')
    parts.append('</g>')

    # --- Q1 (512..1024, 0..512): Woodland Pinnate Ferns (翠羽蕨丛) ---
    for f_idx, (fx, tilt, fh) in enumerate([(690, -28, 380), (768, -4, 420), (845, 26, 370), (645, -48, 300), (892, 46, 310)]):
        stem_top_x = fx + tilt * 2.6
        stem_top_y = 502 - fh
        parts.append(
            f'<path d="M {fx} 504 Q {fx + tilt*1.1} {504 - fh*0.55} {stem_top_x} {stem_top_y}" '
            f'fill="none" stroke="#203824" stroke-width="4.5" stroke-linecap="round"/>'
        )
        for p in range(13):
            t = (p + 1) / 14.0
            sx = (1 - t) ** 2 * fx + 2 * (1 - t) * t * (fx + tilt * 1.1) + t ** 2 * stem_top_x
            sy = (1 - t) ** 2 * 504 + 2 * (1 - t) * t * (504 - fh * 0.55) + t ** 2 * stem_top_y
            plen = (1.0 - abs(t - 0.42) * 1.15) * 64.0
            if plen < 12:
                continue
            for side in (-1, 1):
                ang = tilt * 0.35 + side * (62 - t * 18)
                parts.append(
                    f'<ellipse cx="{sx + side*plen*0.48:.1f}" cy="{sy - plen*0.18:.1f}" '
                    f'rx="{plen*0.52:.1f}" ry="{max(5.5, plen*0.18):.1f}" '
                    f'transform="rotate({ang:.1f} {sx:.1f} {sy:.1f})" '
                    f'fill="url(#fernEmerald)" stroke="#16291a" stroke-width="2.0"/>'
                )

    # --- Q2 (0..512, 512..1024): Golden Osmanthus Spray (丹桂繁花枝) ---
    parts.append('<path d="M 256 1018 Q 242 865 186 735 M 248 920 Q 318 815 372 708 M 232 835 Q 152 780 108 698" fill="none" stroke="#3b281d" stroke-width="8.5" stroke-linecap="round"/>')
    leaf_spots = [
        (175, 745, -35), (225, 710, 18), (130, 712, -55), (295, 765, 38),
        (355, 720, 48), (322, 675, 12), (205, 815, -25), (288, 845, 32),
        (148, 805, -42), (378, 785, 58), (248, 668, -8), (195, 655, -28),
    ]
    for lx, ly, rot in leaf_spots:
        parts.append(
            f'<path d="M 0 0 C -22 -18 -24 -58 0 -84 C 24 -58 22 -18 0 0 Z" '
            f'transform="translate({lx},{ly}) rotate({rot})" '
            f'fill="url(#osmanthusLeaf)" stroke="#182919" stroke-width="2.8"/>'
        )
    # Fragrant 4-petal Golden-Amber Osmanthus flower clusters (金桂簇)
    for cx, cy in [(212, 736), (262, 704), (162, 738), (328, 738), (238, 795), (302, 805), (188, 682), (356, 748)]:
        for _ in range(9):
            ox = cx + rng.uniform(-24, 24)
            oy = cy + rng.uniform(-22, 22)
            col = rng.choice(["#ffcf52", "#ffb838", "#ffe27a", "#f29d2c"])
            parts.append(
                f'<g transform="translate({ox:.1f},{oy:.1f}) rotate({rng.uniform(0,90):.1f})">'
                f'<ellipse cx="0" cy="0" rx="9.5" ry="4.6" fill="{col}" stroke="#4a2c11" stroke-width="1.4"/>'
                f'<ellipse cx="0" cy="0" rx="4.6" ry="9.5" fill="{col}" stroke="#4a2c11" stroke-width="1.4"/>'
                f'<circle cx="0" cy="0" r="2.2" fill="#fff6c4"/></g>'
            )

    # --- Q3 (512..1024, 512..1024): Wild Chrysanthemums & Meadow Grass (山野秋菊草簇) ---
    for i in range(19):
        bx = 768 + (i - 9) * 13
        lean = (i - 9) * 21 + rng.uniform(-14, 14)
        top_y = rng.uniform(620, 775)
        w = rng.uniform(9, 15)
        parts.append(
            f'<path d="M {bx-w*0.4:.1f} 1018 Q {bx+lean*0.5:.1f} {(1018+top_y)*0.5:.1f} {bx+lean:.1f} {top_y:.1f} '
            f'Q {bx+lean*0.5+w*0.5:.1f} {(1018+top_y)*0.5+6:.1f} {bx+w*0.4:.1f} 1018 Z" '
            f'fill="url(#bladeJade)" stroke="#152619" stroke-width="2.3"/>'
        )
    blossoms = [
        (682, 695, "#ffd85e", 1.05), (765, 648, "#fff4dc", 1.12),
        (848, 686, "#ffcb4c", 1.0), (724, 758, "#fff0d4", 0.88),
        (816, 764, "#ffd458", 0.92), (642, 768, "#ffe699", 0.82), (892, 756, "#fff4dc", 0.84),
    ]
    for bx, by, pcol, sc in blossoms:
        parts.append(f'<g transform="translate({bx},{by}) scale({sc})">')
        for a in range(0, 360, 30):
            parts.append(
                f'<ellipse cx="0" cy="-16" rx="5.2" ry="14.5" transform="rotate({a})" '
                f'fill="{pcol}" stroke="#2f2618" stroke-width="1.8"/>'
            )
        parts.append('<circle cx="0" cy="0" r="8.5" fill="#c97a24" stroke="#2b1d12" stroke-width="2.0"/>')
        parts.append('</g>')

    img = render_svg_rgba("\n".join(parts), 1024, 1024)
    out_p = OUT_DIR / "wuxia_flora_atlas.webp"
    img.save(out_p, "WEBP", quality=92)
    return out_p.name


def build_wuxia_canopy_and_vista_atlas() -> str:
    """1024x1024 RGBA Song-Painting Canopy, Mountain Vista & Sanctuary Creatures Atlas:
      Q0 (0..512, 0..512):   Guest-Greeting Pine Needle Fan Cloud-Pad (青绿山水迎客松针云片)
      Q1 (512..1024, 0..512): Autumn Red-Gold Palmatum Maple Bough (山门霜叶丹枫繁枝)
      Q2 (0..512, 512..1024): Distant Shu Mineral-Blue/Jade Sword Peaks (千里江山青绿远岫)
      Q3 (512..768, 512..1024): Swallowtail Butterfly (国画粉蝶) | (768..1024, 512..1024): White Crane (凌云白鹤)
    """
    rng = random.Random(202699)
    parts: list[str] = ["""
    <defs>
      <linearGradient id="pineNeedleDark" x1="0" y1="1" x2="0" y2="0">
        <stop offset="0%" stop-color="#0d1d14"/>
        <stop offset="55%" stop-color="#1f422d"/>
        <stop offset="100%" stop-color="#3f6e49"/>
      </linearGradient>
      <linearGradient id="pineNeedleSun" x1="0" y1="1" x2="0" y2="0">
        <stop offset="0%" stop-color="#142b1d"/>
        <stop offset="50%" stop-color="#2d5b3d"/>
        <stop offset="100%" stop-color="#68985d"/>
      </linearGradient>
      <linearGradient id="mapleCrimson" x1="0" y1="1" x2="1" y2="0">
        <stop offset="0%" stop-color="#6e1618"/>
        <stop offset="55%" stop-color="#bf2f24"/>
        <stop offset="100%" stop-color="#eb7830"/>
      </linearGradient>
      <linearGradient id="mapleGold" x1="0" y1="1" x2="1" y2="0">
        <stop offset="0%" stop-color="#9c2c1d"/>
        <stop offset="55%" stop-color="#dc6428"/>
        <stop offset="100%" stop-color="#f6ba48"/>
      </linearGradient>
      <linearGradient id="shuPeakMain" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#224e5e" stop-opacity="0.96"/>
        <stop offset="38%" stop-color="#2d6359" stop-opacity="0.92"/>
        <stop offset="72%" stop-color="#435e58" stop-opacity="0.72"/>
        <stop offset="96%" stop-color="#7c9296" stop-opacity="0.0"/>
      </linearGradient>
      <linearGradient id="shuPeakBack" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#2c4960" stop-opacity="0.78"/>
        <stop offset="58%" stop-color="#486875" stop-opacity="0.52"/>
        <stop offset="95%" stop-color="#899ea4" stop-opacity="0.0"/>
      </linearGradient>
      <clipPath id="cQ0"><rect x="6" y="6" width="500" height="500"/></clipPath>
      <clipPath id="cQ1"><rect x="518" y="6" width="500" height="500"/></clipPath>
      <clipPath id="cQ2"><rect x="6" y="518" width="500" height="500"/></clipPath>
      <clipPath id="cQ3A"><rect x="516" y="518" width="248" height="500"/></clipPath>
      <clipPath id="cQ3B"><rect x="772" y="518" width="246" height="500"/></clipPath>
    </defs>
    """]

    # --- Q0: Song-Painting Guest-Greeting Pine Needle Cloud-Pad (迎客松扇形松针云片) ---
    parts.append('<g clip-path="url(#cQ0)">')
    # Gnarled pine sub-branches underneath
    parts.append('<path d="M 256 476 Q 236 382 142 325 M 256 452 Q 298 368 386 316 M 248 398 Q 252 310 256 242" fill="none" stroke="#2b1a13" stroke-width="14" stroke-linecap="round"/>')
    parts.append('<path d="M 256 476 Q 236 382 142 325 M 256 452 Q 298 368 386 316" fill="none" stroke="#4d3022" stroke-width="5.5" stroke-linecap="round"/>')
    # 11 overlapping semicircular pine-needle fan rosettes (back shadow layer -> sunlit emerald-jade crown)
    rosettes = [
        (124, 344, 122, False), (388, 336, 122, False), (256, 366, 130, False),
        (92, 266, 112, False), (418, 258, 112, False),
        (176, 252, 128, True), (336, 246, 128, True),
        (134, 196, 112, True), (376, 192, 112, True),
        (256, 182, 136, True), (256, 288, 122, True),
    ]
    for rx, ry, rad, sunlit in rosettes:
        grad = "pineNeedleSun" if sunlit else "pineNeedleDark"
        # Compact inner shadow core (never protrudes past needle tips!)
        parts.append(f'<ellipse cx="{rx}" cy="{ry - rad*0.28:.1f}" rx="{rad*0.44:.1f}" ry="{rad*0.24:.1f}" fill="#0f2117" opacity="0.92"/>')
        n_needles = 43
        for ni in range(n_needles):
            ang_deg = -104.0 + (208.0 * ni / (n_needles - 1)) + rng.uniform(-1.8, 1.8)
            ang = math.radians(ang_deg - 90.0)
            n_len = rad * rng.uniform(0.86, 1.14)
            tx = rx + math.cos(ang) * n_len
            ty = ry + math.sin(ang) * n_len
            px = -math.sin(ang) * 4.8
            py = math.cos(ang) * 4.8
            parts.append(
                f'<path d="M {rx - px*0.5:.1f} {ry - py*0.5:.1f} L {tx:.1f} {ty:.1f} L {rx + px*0.5:.1f} {ry + py*0.5:.1f} Z" '
                f'fill="url(#{grad})" stroke="#09130d" stroke-width="1.05" stroke-linejoin="round"/>'
            )
        # Warm sunlit needle highlight wisps on upper rosettes
        if sunlit:
            for hi in range(9):
                ang_deg = -72.0 + (144.0 * hi / 8.0)
                ang = math.radians(ang_deg - 90.0)
                n_len = rad * rng.uniform(0.82, 1.04)
                tx = rx + math.cos(ang) * n_len
                ty = ry + math.sin(ang) * n_len
                parts.append(f'<line x1="{rx:.1f}" y1="{ry:.1f}" x2="{tx:.1f}" y2="{ty:.1f}" stroke="#8ec479" stroke-width="1.6" stroke-linecap="round" opacity="0.72"/>')
        # Small russet pine shoot scale-bud at fan base
        parts.append(f'<ellipse cx="{rx}" cy="{ry}" rx="6.5" ry="9.5" fill="#5e3b28" stroke="#1e130d" stroke-width="1.8"/>')
    parts.append('</g>')

    # --- Q1: Autumn Shu Mountain Red-Gold Maple Spray (霜叶丹枫繁枝) ---
    parts.append('<g clip-path="url(#cQ1)">')
    parts.append('<path d="M 768 492 Q 748 375 655 275 M 760 420 Q 825 330 895 245 M 752 355 Q 765 245 772 135 M 695 318 Q 620 265 578 195 M 835 315 Q 905 280 955 210" fill="none" stroke="#321e18" stroke-width="10" stroke-linecap="round"/>')
    maple_d = "M 0 8 L -10 -4 L -38 -2 L -24 -22 L -46 -46 L -16 -44 L -22 -72 L 0 -54 L 22 -72 L 16 -44 L 46 -46 L 24 -22 L 38 -2 L 10 -4 Z"
    for m_i in range(34):
        mx = 768 + rng.uniform(-182, 182)
        my = 282 + rng.uniform(-172, 138)
        if math.hypot((mx - 768) * 0.85, my - 262) > 202:
            continue
        m_sc = rng.uniform(0.92, 1.46)
        m_rot = rng.uniform(-72, 72)
        m_grad = "mapleGold" if (m_i % 3 == 0 or my < 218) else "mapleCrimson"
        parts.append(
            f'<g transform="translate({mx:.1f},{my:.1f}) rotate({m_rot:.1f}) scale({m_sc:.2f})">'
            f'<path d="{maple_d}" fill="url(#{m_grad})" stroke="#2b1210" stroke-width="2.0" stroke-linejoin="round"/>'
            f'<path d="M 0 4 L 0 -48 M 0 -18 L -26 -36 M 0 -18 L 26 -36" fill="none" stroke="#4d1a14" stroke-width="1.3"/>'
            f'</g>'
        )
    parts.append('</g>')

    # --- Q2: Distant Shu Mineral-Blue & Jade Mountain Peaks (千里江山青绿叠嶂远岫) ---
    parts.append('<g clip-path="url(#cQ2)">')
    # Far misty peak silhouette (fades cleanly to 0 alpha at bottom without hard border!)
    parts.append('<path d="M 10 995 L 48 795 L 92 735 L 138 640 L 178 708 L 235 568 L 288 665 L 342 595 L 398 692 L 456 635 L 502 825 L 502 1012 L 10 1012 Z" fill="url(#shuPeakBack)"/>')
    # Foreground craggy Shu sword-peaks (fill fades to transparent mist at base; ridgeline stroke only on upper crags!)
    parts.append('<path d="M 24 1005 L 76 812 L 118 768 L 168 612 L 214 685 L 274 548 L 322 658 L 368 622 L 424 745 L 486 845 L 496 1012 L 24 1012 Z" fill="url(#shuPeakMain)"/>')
    parts.append('<path d="M 62 848 L 76 812 L 118 768 L 168 612 L 214 685 L 274 548 L 322 658 L 368 622 L 424 745 L 468 818" fill="none" stroke="#18353f" stroke-width="3.0" stroke-linejoin="round" stroke-linecap="round"/>')
    # Sunlit warm mineral malachite & gold-ochre cliff facets (青绿金碧斧劈皴)
    parts.append('<path d="M 274 548 L 298 662 L 280 808 L 254 710 Z" fill="#7aa384" opacity="0.52"/>')
    parts.append('<path d="M 168 612 L 190 712 L 168 820 L 148 725 Z" fill="#749c80" opacity="0.48"/>')
    parts.append('<path d="M 368 622 L 394 728 L 372 824 L 352 735 Z" fill="#68917d" opacity="0.45"/>')
    # Drifting mountain waist cloud ribbon (云雾腰带)
    parts.append('<ellipse cx="256" cy="835" rx="215" ry="34" fill="#eef5f2" opacity="0.34"/>')
    parts.append('<ellipse cx="195" cy="792" rx="135" ry="22" fill="#f4f8f5" opacity="0.28"/>')
    # Tiny cliffside sword-sect pavilion silhouette perched on shoulder of peak!
    parts.append('<path d="M 202 684 L 232 684 L 228 668 L 206 668 Z M 194 668 Q 217 656 240 668 L 217 652 Z" fill="#182a32" opacity="0.86"/>')
    parts.append('</g>')

    # --- Q3A (516..764, 518..1018): Painterly Swallowtail Butterfly (国画金粉凤蝶, centered X=640, Y=768) ---
    parts.append('<g clip-path="url(#cQ3A)"><g transform="translate(640,768)">')
    for sx in (-1, 1):
        parts.append(
            f'<g transform="scale({sx},1)">'
            f'<path d="M 4 -12 C 42 -95 108 -88 106 -22 C 104 18 62 32 6 12 Z" fill="#fff6de" stroke="#231f20" stroke-width="4.0"/>'
            f'<path d="M 6 10 C 56 22 86 68 64 108 C 52 128 48 152 38 158 C 32 132 18 98 4 42 Z" fill="#ffe294" stroke="#231f20" stroke-width="3.8"/>'
            f'<circle cx="62" cy="-36" r="15" fill="#f5a638" opacity="0.80"/>'
            f'<circle cx="48" cy="78" r="9.5" fill="#d94e34" opacity="0.88"/>'
            f'</g>'
        )
    parts.append('<ellipse cx="0" cy="8" rx="6.5" ry="44" fill="#241e1c"/>')
    parts.append('<path d="M -3 -34 Q -18 -68 -32 -76 M 3 -34 Q 18 -68 32 -76" fill="none" stroke="#241e1c" stroke-width="2.8" stroke-linecap="round"/>')
    parts.append('</g></g>')

    # --- Q3B (772..1018, 518..1018): Graceful Soaring White Mountain Crane (凌云白鹤, centered X=895, Y=768) ---
    parts.append('<g clip-path="url(#cQ3B)"><g transform="translate(895,768)">')
    # Outstretched snow-white wings with ink-black trailing feathers
    parts.append('<path d="M -8 -6 C -48 -68 -96 -98 -114 -82 C -106 -42 -68 -4 -12 12 Z" fill="#f9fbf8" stroke="#1e2629" stroke-width="3.4"/>')
    parts.append('<path d="M 8 -6 C 48 -68 96 -98 114 -82 C 106 -42 68 -4 12 12 Z" fill="#f9fbf8" stroke="#1e2629" stroke-width="3.4"/>')
    parts.append('<path d="M -56 -32 C -88 -52 -108 -68 -114 -82 C -102 -46 -76 -18 -36 4 Z" fill="#1f262b"/>')
    parts.append('<path d="M 56 -32 C 88 -52 108 -68 114 -82 C 102 -46 76 -18 36 4 Z" fill="#1f262b"/>')
    # Slender neck, body, trailing legs, & vermilion crown
    parts.append('<ellipse cx="0" cy="8" rx="16" ry="34" fill="#f9fbf8" stroke="#1e2629" stroke-width="3.0"/>')
    parts.append('<path d="M 0 -24 Q 4 -78 0 -118" fill="none" stroke="#1e2629" stroke-width="12.5" stroke-linecap="round"/>')
    parts.append('<path d="M 0 -24 Q 4 -78 0 -118" fill="none" stroke="#f9fbf8" stroke-width="8.0" stroke-linecap="round"/>')
    parts.append('<circle cx="0" cy="-122" r="7.0" fill="#f9fbf8" stroke="#1e2629" stroke-width="2.2"/>')
    parts.append('<circle cx="0" cy="-125" r="3.8" fill="#d62c24"/>')
    parts.append('<path d="M 0 -129 L 0 -150" stroke="#cfa140" stroke-width="3.4" stroke-linecap="round"/>')
    parts.append('<path d="M -5 42 L -8 108 M 5 42 L 8 108" stroke="#2a3033" stroke-width="2.8" stroke-linecap="round"/>')
    parts.append('</g></g>')

    img = render_svg_rgba("\n".join(parts), 1024, 1024)
    out_p = OUT_DIR / "wuxia_canopy_atlas.webp"
    img.save(out_p, "WEBP", quality=92)
    return out_p.name


def build_temple_plaque_textures() -> list[str]:
    """512x256 Carved Lacquered-Ebony & Gold-Leaf Temple Plaque 「聽松武院」 + Relief Normal Map."""
    w, h = 512, 256
    svg = """
    <defs>
      <linearGradient id="goldLeaf" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#fff4b8"/>
        <stop offset="48%" stop-color="#e8ba52"/>
        <stop offset="100%" stop-color="#a87422"/>
      </linearGradient>
      <linearGradient id="ebonyLacquer" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="#22191c"/>
        <stop offset="50%" stop-color="#141014"/>
        <stop offset="100%" stop-color="#1e1619"/>
      </linearGradient>
    </defs>
    <rect x="0" y="0" width="512" height="256" fill="url(#ebonyLacquer)"/>
    <!-- Outer & Inner Carved Gold-Leaf Cloud Frame -->
    <rect x="10" y="10" width="492" height="236" rx="10" fill="none" stroke="url(#goldLeaf)" stroke-width="12"/>
    <rect x="24" y="24" width="464" height="208" rx="6" fill="none" stroke="#b5832e" stroke-width="3.6" stroke-dasharray="16,6"/>
    <!-- Corner Auspicious Ruyi Brackets -->
    <g fill="none" stroke="#f5cf76" stroke-width="4.5" stroke-linecap="round">
      <path d="M 34 66 L 34 34 L 66 34 M 446 34 L 478 34 L 478 66"/>
      <path d="M 34 190 L 34 222 L 66 222 M 446 222 L 478 222 L 478 190"/>
    </g>
    <!-- Red Cinnabar Sect Seal on Left (well separated from calligraphy!) -->
    <rect x="38" y="96" width="36" height="64" rx="4" fill="#b42920" stroke="#e5b85c" stroke-width="2.2"/>
    <text x="56" y="123" font-family="Noto Serif CJK TC, Noto Serif CJK SC, serif" font-size="17" font-weight="bold" fill="#faeed6" text-anchor="middle">蜀</text>
    <text x="56" y="147" font-family="Noto Serif CJK TC, Noto Serif CJK SC, serif" font-size="17" font-weight="bold" fill="#faeed6" text-anchor="middle">山</text>
    <!-- Bold Engraved Gold-Leaf Calligraphy (paint-order stroke behind fill for crisp gilt strokes!) -->
    <g font-family="Noto Serif CJK TC, Noto Serif CJK SC, serif" font-size="82" font-weight="900" fill="url(#goldLeaf)" stroke="#3d2408" stroke-width="6.0" stroke-linejoin="round" paint-order="stroke fill" text-anchor="middle">
      <text x="132" y="158">聽</text>
      <text x="228" y="158">松</text>
      <text x="324" y="158">武</text>
      <text x="420" y="158">院</text>
    </g>
    """
    albedo_img = render_svg_rgba(svg, w, h).convert("RGB")
    # Build height map from luminance so gold frame & characters stand out in crisp 3D relief!
    gray = np.asarray(albedo_img.convert("L").filter(ImageFilter.GaussianBlur(radius=1.2)), dtype=np.float32) / 255.0
    wood_grain = np.sin(np.linspace(0, 38.0 * math.pi, h, dtype=np.float32))[:, None] * 0.03
    height = np.clip(gray * 0.92 + wood_grain, 0.0, 1.0)

    albedo_p = OUT_DIR / "plaque_tingsong.webp"
    normal_p = OUT_DIR / "plaque_tingsong_normal.png"
    albedo_img.save(albedo_p, "WEBP", quality=94)
    height_to_normal_map(height, strength=5.0).save(normal_p, "PNG")
    return [albedo_p.name, normal_p.name]


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    generated = []
    generated.extend(build_bluestone_textures())
    generated.extend(build_cloud_relief_stone())
    generated.extend(build_celadon_glaze_textures())
    generated.append(build_wuxia_flora_atlas())
    generated.append(build_wuxia_canopy_and_vista_atlas())
    generated.extend(build_temple_plaque_textures())
    print("Generated PBR & painterly textures:", generated)


if __name__ == "__main__":
    main()
