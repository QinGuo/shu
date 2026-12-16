#!/usr/bin/env python3
"""Generate seamless 512px PBR textures + tangent-space normal maps and painterly
SVG/watercolor atlases for the 10 Exquisite 3D HD-2D Wuxia Battle Stages.

Outputs into `assets/art/battle_stages_3d/`:
  - pbr_wet_slate_albedo.webp + pbr_wet_slate_normal.png
  - pbr_moss_flagstone_albedo.webp + pbr_moss_flagstone_normal.png
  - pbr_market_cobble_albedo.webp + pbr_market_cobble_normal.png
  - pbr_white_marble_albedo.webp + pbr_white_marble_normal.png
  - pbr_arena_sand_albedo.webp + pbr_arena_sand_normal.png
  - pbr_altar_stone_albedo.webp + pbr_altar_stone_normal.png
  - pbr_slate_roof_albedo.webp + pbr_slate_roof_normal.png
  - atlas_autumn_canopy.webp (4-quadrant painterly autumn/willow/lotus botanical atlas)
  - atlas_banners.webp (4-quadrant calligraphy cloth banner & gate plaque atlas)
"""

import math
import random
import subprocess
import tempfile
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "assets" / "art" / "battle_stages_3d"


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


def save_pbr_pair(stem: str, rgb: np.ndarray, height: np.ndarray, normal_strength: float = 3.6, quality: int = 90) -> list[str]:
    albedo_p = OUT_DIR / f"{stem}_albedo.webp"
    normal_p = OUT_DIR / f"{stem}_normal.png"
    Image.fromarray(rgb.clip(0, 255).astype(np.uint8), mode="RGB").save(albedo_p, "WEBP", quality=quality)
    height_to_normal_map(height, strength=normal_strength).save(normal_p, "PNG")
    return [albedo_p.name, normal_p.name]


def build_wet_slate_textures() -> list[str]:
    """Rain-washed dark Sichuan ink-slate for 听雨回廊 & Wanli wharf."""
    sz = 512
    macro = tileable_fbm(sz, base_freq=4, octaves=5, seed=1101)
    veins = tileable_fbm(sz, base_freq=8, octaves=4, seed=1102)
    fine = tileable_fbm(sz, base_freq=24, octaves=3, seed=1103)

    yy, xx = np.meshgrid(np.arange(sz, dtype=np.float32) / sz, np.arange(sz, dtype=np.float32) / sz, indexing="ij")
    chisel = (np.sin((xx * 38.0 + yy * 14.0 + (macro - 0.5) * 1.4) * (2.0 * math.pi)) * 0.5 + 0.5) * (0.4 + 0.6 * fine)
    # Rain-darkened puddle pooling hollows + seam darkening
    puddle = np.clip((0.46 - macro) / 0.25, 0.0, 1.0)
    cracks = (1.0 - np.clip(np.abs(veins - 0.50) / 0.022, 0.0, 1.0)) * np.clip((macro - 0.42) * 2.8, 0.0, 1.0)
    height = np.clip(0.55 + macro * 0.28 + chisel * 0.14 + fine * 0.12 - puddle * 0.18 - cracks * 0.30, 0.0, 1.0)

    slate_blue = np.array([76, 89, 98], dtype=np.float32)
    slate_dark = np.array([48, 59, 68], dtype=np.float32)
    moss_seam = np.array([58, 84, 62], dtype=np.float32)
    mix_v = np.clip((macro - 0.22) / 0.58, 0.0, 1.0)[..., None]
    rgb = slate_dark * (1.0 - mix_v) + slate_blue * mix_v
    rgb *= (0.86 + 0.24 * fine[..., None] + 0.08 * (chisel[..., None] - 0.5))
    rgb *= (1.0 - puddle[..., None] * 0.18)
    rgb = rgb * (1.0 - cracks[..., None] * 0.45) + slate_dark * (cracks[..., None] * 0.45)
    moss_m = np.clip((veins * macro - 0.48) / 0.24, 0.0, 0.36)[..., None]
    rgb = rgb * (1.0 - moss_m) + moss_seam * moss_m
    return save_pbr_pair("pbr_wet_slate", rgb, height, normal_strength=3.8)


def build_moss_flagstone_textures() -> list[str]:
    """Woodland moss-edged jade flagstones for 墨竹棋亭 & 百草药圃."""
    sz = 512
    macro = tileable_fbm(sz, base_freq=4, octaves=5, seed=1201)
    moss_n = tileable_fbm(sz, base_freq=6, octaves=4, seed=1202)
    fine = tileable_fbm(sz, base_freq=24, octaves=3, seed=1203)

    yy, xx = np.meshgrid(np.arange(sz, dtype=np.float32) / sz, np.arange(sz, dtype=np.float32) / sz, indexing="ij")
    chisel = (np.sin((xx * 44.0 - yy * 18.0 + macro * 1.1) * (2.0 * math.pi)) * 0.5 + 0.5) * fine
    moss_mask = np.clip((moss_n * 0.72 + (1.0 - macro) * 0.28 - 0.48) / 0.24, 0.0, 0.85)
    height = np.clip(0.50 + macro * 0.26 + chisel * 0.14 + fine * 0.10 + moss_mask * 0.14, 0.0, 1.0)

    stone_jade = np.array([128, 138, 126], dtype=np.float32)
    stone_warm = np.array([148, 144, 128], dtype=np.float32)
    lush_moss = np.array([72, 108, 62], dtype=np.float32)
    rgb = stone_jade * (1.0 - macro[..., None]) + stone_warm * macro[..., None]
    rgb *= (0.85 + 0.24 * fine[..., None])
    rgb = rgb * (1.0 - moss_mask[..., None] * 0.72) + lush_moss * (moss_mask[..., None] * 0.72)
    return save_pbr_pair("pbr_moss_flagstone", rgb, height, normal_strength=3.5)


def build_market_cobble_textures() -> list[str]:
    """Warm Shu town limestone cobbles & staggered stone blocks for 山脚茶市."""
    sz = 512
    macro = tileable_fbm(sz, base_freq=4, octaves=4, seed=1301)
    fine = tileable_fbm(sz, base_freq=24, octaves=3, seed=1302)
    yy, xx = np.meshgrid(np.arange(sz, dtype=np.float32) / sz, np.arange(sz, dtype=np.float32) / sz, indexing="ij")
    # Running-bond staggered stone cobble pattern (4 rows x 4 cols per tile, seamless!)
    row = np.floor(yy * 6.0)
    u = np.mod(xx * 4.0 + np.mod(row, 2.0) * 0.5, 1.0)
    v = np.mod(yy * 6.0, 1.0)
    edge_u = np.minimum(u, 1.0 - u)
    edge_v = np.minimum(v, 1.0 - v)
    bevel = np.clip(np.minimum(edge_u * 2.0, edge_v * 2.4) / 0.14, 0.0, 1.0)
    tile_id = np.mod(np.floor(xx * 4.0 + np.mod(row, 2.0) * 0.5) * 13.7 + row * 29.3, 1.0)
    height = np.clip(bevel * (0.58 + macro * 0.24 + fine * 0.18), 0.0, 1.0)

    ochre = np.array([158, 145, 124], dtype=np.float32)
    slate = np.array([134, 128, 118], dtype=np.float32)
    mortar = np.array([86, 78, 66], dtype=np.float32)
    rgb = slate * (1.0 - tile_id[..., None]) + ochre * tile_id[..., None]
    rgb *= (0.86 + 0.22 * fine[..., None] + 0.08 * (macro[..., None] - 0.5))
    rgb = mortar * (1.0 - bevel[..., None]) + rgb * bevel[..., None]
    return save_pbr_pair("pbr_market_cobble", rgb, height, normal_strength=4.6)


def build_white_marble_textures() -> list[str]:
    """Pale Jiangnan Hanbaiyu carved bridge marble for 西湖断桥."""
    sz = 512
    macro = tileable_fbm(sz, base_freq=4, octaves=5, seed=1401)
    veins = tileable_fbm(sz, base_freq=6, octaves=4, seed=1402)
    fine = tileable_fbm(sz, base_freq=20, octaves=3, seed=1403)

    marble_vein = np.exp(-np.abs(veins - 0.50) * 28.0) * np.clip(macro * 1.4, 0.0, 1.0)
    height = np.clip(0.62 + macro * 0.20 + fine * 0.12 - marble_vein * 0.14, 0.0, 1.0)

    ivory = np.array([216, 214, 206], dtype=np.float32)
    cool_jade = np.array([186, 194, 192], dtype=np.float32)
    vein_col = np.array([124, 134, 138], dtype=np.float32)
    rgb = ivory * (0.55 + 0.45 * macro[..., None]) + cool_jade * (0.45 * (1.0 - macro[..., None]))
    rgb *= (0.93 + 0.12 * fine[..., None])
    rgb = rgb * (1.0 - marble_vein[..., None] * 0.42) + vein_col * (marble_vein[..., None] * 0.42)
    return save_pbr_pair("pbr_white_marble", rgb, height, normal_strength=2.6)


def build_arena_sand_textures() -> list[str]:
    """Raked golden-ochre martial tournament arena sand for 金秋演武场."""
    sz = 512
    macro = tileable_fbm(sz, base_freq=4, octaves=4, seed=1501)
    fine = tileable_fbm(sz, base_freq=32, octaves=3, seed=1502)
    yy, xx = np.meshgrid(np.arange(sz, dtype=np.float32) / sz, np.arange(sz, dtype=np.float32) / sz, indexing="ij")
    rakes = np.sin((yy * 28.0 + np.sin(xx * 2.0 * math.pi) * 0.4 + (macro - 0.5) * 0.8) * (2.0 * math.pi)) * 0.5 + 0.5
    height = np.clip(0.45 + rakes * 0.28 + macro * 0.14 + fine * 0.13, 0.0, 1.0)

    warm_sand = np.array([186, 160, 118], dtype=np.float32)
    deep_ochre = np.array([154, 128, 90], dtype=np.float32)
    mix_r = np.clip(rakes * 0.65 + macro * 0.35, 0.0, 1.0)[..., None]
    rgb = deep_ochre * (1.0 - mix_r) + warm_sand * mix_r
    rgb *= (0.90 + 0.18 * fine[..., None])
    return save_pbr_pair("pbr_arena_sand", rgb, height, normal_strength=3.4)


def build_altar_stone_textures() -> list[str]:
    """Carved ancient bronze-charcoal sword-rune altar floor for 问天剑坛."""
    sz = 512
    svg = """
    <rect x="0" y="0" width="512" height="512" fill="#3a3c42"/>
    <circle cx="256" cy="256" r="238" fill="#33353b" stroke="#8a7a5c" stroke-width="10"/>
    <circle cx="256" cy="256" r="204" fill="none" stroke="#6c6252" stroke-width="4" stroke-dasharray="18,10"/>
    <circle cx="256" cy="256" r="154" fill="#3d3e44" stroke="#9e875e" stroke-width="8"/>
    <circle cx="256" cy="256" r="96" fill="#2f3138" stroke="#b89862" stroke-width="7"/>
    <g stroke="#8e7b56" stroke-width="5" stroke-linecap="round">
      <line x1="256" y1="18" x2="256" y2="96"/>
      <line x1="256" y1="416" x2="256" y2="494"/>
      <line x1="18" y1="256" x2="96" y2="256"/>
      <line x1="416" y1="256" x2="494" y2="256"/>
      <line x1="88" y1="88" x2="144" y2="144"/>
      <line x1="368" y1="368" x2="424" y2="424"/>
      <line x1="424" y1="88" x2="368" y2="144"/>
      <line x1="144" y1="368" x2="88" y2="424"/>
    </g>
    <!-- Central Engraved Bagua / Sword Compass Ring -->
    <circle cx="256" cy="256" r="46" fill="#4c4842" stroke="#c8a86a" stroke-width="6"/>
    <path d="M 256 218 L 266 256 L 256 294 L 246 256 Z" fill="#c8a86a"/>
    <path d="M 218 256 L 256 246 L 294 256 L 256 266 Z" fill="#9a8252"/>
    """
    albedo_base = np.asarray(render_svg_rgba(svg, sz, sz).convert("RGB"), dtype=np.float32)
    grain = tileable_fbm(sz, base_freq=8, octaves=4, seed=1601)
    fine = tileable_fbm(sz, base_freq=24, octaves=3, seed=1602)
    lum = (albedo_base[..., 0] * 0.3 + albedo_base[..., 1] * 0.5 + albedo_base[..., 2] * 0.2) / 255.0
    height = np.clip(lum * 0.65 + grain * 0.22 + fine * 0.13, 0.0, 1.0)
    rgb = albedo_base * (0.86 + 0.24 * grain[..., None] + 0.08 * fine[..., None])
    return save_pbr_pair("pbr_altar_stone", rgb, height, normal_strength=5.2)


def build_slate_roof_textures() -> list[str]:
    """Deep charcoal-indigo glazed barrel tiles for 青城剑阁 & 山脚茶市."""
    sz = 512
    macro = tileable_fbm(sz, base_freq=4, octaves=4, seed=1701)
    fine = tileable_fbm(sz, base_freq=16, octaves=3, seed=1702)
    yy, _ = np.mgrid[0:sz, 0:sz].astype(np.float32)
    v_coord = yy / float(sz)
    joint_groove = np.exp(-np.minimum(v_coord, 1.0 - v_coord) * 28.0)
    height = np.clip(0.62 + macro * 0.22 + fine * 0.10 - joint_groove * 0.45, 0.0, 1.0)

    deep_indigo = np.array([34, 42, 52], dtype=np.float32)
    slate_glaze = np.array([68, 82, 96], dtype=np.float32)
    mix_g = np.clip(macro * 0.72 + fine * 0.28, 0.0, 1.0)[..., None]
    rgb = deep_indigo * (1.0 - mix_g) + slate_glaze * mix_g
    rgb *= (1.0 - joint_groove[..., None] * 0.40)
    return save_pbr_pair("pbr_slate_roof", rgb, height, normal_strength=3.0)


def build_autumn_canopy_atlas() -> str:
    """512x512 RGBA Painterly 2x2 Botanical Atlas:
      Q0 (0..256, 0..256): Golden Ginkgo Blossom Canopy (金秋银杏叶簇)
      Q1 (256..512, 0..256): Crimson-Russet Maple Canopy (霜枫红叶簇)
      Q2 (0..256, 256..512): Weeping Willow Drooping Curtains (烟柳垂丝)
      Q3 (256..512, 256..512): West Lake Veined Lotus Pad & Pink Blossom (田田青荷粉莲)
    """
    rng = random.Random(20261206)
    parts: list[str] = ["""
    <defs>
      <radialGradient id="ginkgoGold" cx="50%" cy="50%" r="60%">
        <stop offset="0%" stop-color="#ffe785"/>
        <stop offset="65%" stop-color="#e8ac34"/>
        <stop offset="100%" stop-color="#b5741e"/>
      </radialGradient>
      <radialGradient id="crimsonMaple" cx="45%" cy="45%" r="60%">
        <stop offset="0%" stop-color="#f26b3a"/>
        <stop offset="65%" stop-color="#c93628"/>
        <stop offset="100%" stop-color="#7c1c18"/>
      </radialGradient>
      <linearGradient id="willowGreen" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#2c5934"/>
        <stop offset="55%" stop-color="#5a944d"/>
        <stop offset="100%" stop-color="#9ecb6c"/>
      </linearGradient>
    </defs>
    <clipPath id="q0"><rect x="2" y="2" width="252" height="252"/></clipPath>
    <clipPath id="q1"><rect x="258" y="2" width="252" height="252"/></clipPath>
    <clipPath id="q2"><rect x="2" y="258" width="252" height="252"/></clipPath>
    <clipPath id="q3"><rect x="258" y="258" width="252" height="252"/></clipPath>
    """]

    # Q0: Golden Ginkgo Cluster
    parts.append('<g clip-path="url(#q0)">')
    for _ in range(44):
        cx = rng.uniform(34, 222)
        cy = rng.uniform(34, 222)
        if math.hypot(cx - 128, cy - 128) > 106:
            continue
        ang = rng.uniform(0, 360)
        sc = rng.uniform(0.75, 1.35)
        parts.append(
            f'<g transform="translate({cx:.1f},{cy:.1f}) rotate({ang:.1f}) scale({sc:.2f})">'
            f'<path d="M 0 10 L -16 -12 C -14 -22 -2 -22 0 -13 C 2 -22 14 -22 16 -12 Z" '
            f'fill="url(#ginkgoGold)" stroke="#6e4312" stroke-width="1.6" stroke-linejoin="round"/>'
            f'</g>'
        )
    parts.append('</g>')

    # Q1: Crimson Maple Cluster
    parts.append('<g clip-path="url(#q1)">')
    maple_path = "M 0 -24 L 6 -9 L 22 -14 L 12 -1 L 24 10 L 8 11 L 12 24 L 0 15 L -12 24 L -8 11 L -24 10 L -12 -1 L -22 -14 L -6 -9 Z"
    for _ in range(38):
        cx = rng.uniform(290, 480)
        cy = rng.uniform(34, 222)
        if math.hypot(cx - 384, cy - 128) > 104:
            continue
        ang = rng.uniform(0, 360)
        sc = rng.uniform(0.68, 1.15)
        parts.append(
            f'<g transform="translate({cx:.1f},{cy:.1f}) rotate({ang:.1f}) scale({sc:.2f})">'
            f'<path d="{maple_path}" fill="url(#crimsonMaple)" stroke="#48120f" stroke-width="1.5"/>'
            f'</g>'
        )
    parts.append('</g>')

    # Q2: Drooping Willow Fronds
    parts.append('<g clip-path="url(#q2)">')
    for s in range(13):
        sx = 22 + s * 17 + rng.uniform(-5, 5)
        parts.append(
            f'<path d="M {sx:.1f} 262 Q {sx + rng.uniform(-12, 12):.1f} 375 {sx + rng.uniform(-16, 16):.1f} 496" '
            f'fill="none" stroke="#365c32" stroke-width="2.4" stroke-linecap="round"/>'
        )
        for k in range(10):
            ly = 276 + k * 21
            lx = sx + math.sin(k * 0.55) * 4.0
            side = -1 if (k + s) % 2 == 0 else 1
            parts.append(
                f'<path d="M {lx:.1f} {ly:.1f} Q {lx + side * 14:.1f} {ly + 6:.1f} {lx + side * 6:.1f} {ly + 20:.1f} '
                f'Q {lx - side * 2:.1f} {ly + 10:.1f} {lx:.1f} {ly:.1f} Z" '
                f'fill="url(#willowGreen)" stroke="#1e3c22" stroke-width="1.2"/>'
            )
    parts.append('</g>')

    # Q3: Lotus Pad (top half) & Pink Lotus Blossom Silhouette (bottom half of Q3)
    parts.append('<g clip-path="url(#q3)">')
    # Large scalloped lotus leaf
    parts.append('<circle cx="384" cy="352" r="82" fill="#326c4b" stroke="#183b27" stroke-width="3"/>')
    parts.append('<polygon points="384,352 458,322 468,365" fill="none"/>')
    for a_deg in range(0, 360, 30):
        rad = math.radians(a_deg)
        parts.append(f'<line x1="384" y1="352" x2="{384 + math.cos(rad)*76:.1f}" y2="{352 + math.sin(rad)*76:.1f}" stroke="#6ca676" stroke-width="2.2" opacity="0.72"/>')
    # Soft multi-petal pink blossom accent at center
    for p_deg in range(0, 360, 45):
        parts.append(
            f'<g transform="translate(384,352) rotate({p_deg})">'
            f'<path d="M 0 0 C -12 -18 -10 -44 0 -52 C 10 -44 12 -18 0 0 Z" fill="#f5a8be" stroke="#9e4362" stroke-width="1.6"/>'
            f'</g>'
        )
    parts.append('<circle cx="384" cy="352" r="13" fill="#ffd968" stroke="#9e6d18" stroke-width="2"/>')
    parts.append('</g>')

    img = render_svg_rgba("\n".join(parts), 512, 512)
    out_p = OUT_DIR / "atlas_autumn_canopy.webp"
    img.save(out_p, "WEBP", quality=92)
    return out_p.name


def build_banners_atlas() -> str:
    """512x512 RGBA 2x2 Wuxia Calligraphy Banner & Plaque Atlas using Noto Serif CJK."""
    svg = """
    <defs>
      <linearGradient id="goldGrad" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#fff4be"/>
        <stop offset="50%" stop-color="#ebb94c"/>
        <stop offset="100%" stop-color="#b0761f"/>
      </linearGradient>
    </defs>
    <!-- Q0 (0..256, 0..256): Crimson Martial Banner 「蜀山演武」 -->
    <rect x="4" y="4" width="248" height="248" fill="#8b1d18"/>
    <rect x="14" y="14" width="228" height="228" fill="none" stroke="url(#goldGrad)" stroke-width="6"/>
    <text x="128" y="88" font-family="Noto Serif CJK TC, Noto Serif CJK SC, serif" font-size="66" font-weight="900" fill="url(#goldGrad)" stroke="#3d1208" stroke-width="4" paint-order="stroke fill" text-anchor="middle">蜀山</text>
    <text x="128" y="182" font-family="Noto Serif CJK TC, Noto Serif CJK SC, serif" font-size="66" font-weight="900" fill="url(#goldGrad)" stroke="#3d1208" stroke-width="4" paint-order="stroke fill" text-anchor="middle">演武</text>

    <!-- Q1 (256..512, 0..256): Qingcheng Gate Plaque 「青城劍閣」 -->
    <rect x="260" y="4" width="248" height="248" fill="#181c22"/>
    <rect x="270" y="14" width="228" height="228" fill="none" stroke="url(#goldGrad)" stroke-width="7"/>
    <text x="384" y="102" font-family="Noto Serif CJK TC, Noto Serif CJK SC, serif" font-size="56" font-weight="900" fill="url(#goldGrad)" stroke="#1a1206" stroke-width="4" paint-order="stroke fill" text-anchor="middle">青城</text>
    <text x="384" y="186" font-family="Noto Serif CJK TC, Noto Serif CJK SC, serif" font-size="56" font-weight="900" fill="url(#goldGrad)" stroke="#1a1206" stroke-width="4" paint-order="stroke fill" text-anchor="middle">劍閣</text>

    <!-- Q2 (0..256, 256..512): Tea Market Pennant 「竹溪茶肆」 -->
    <rect x="4" y="260" width="248" height="248" fill="#e5d7b8"/>
    <rect x="16" y="272" width="224" height="224" fill="none" stroke="#5e3e26" stroke-width="5"/>
    <text x="128" y="346" font-family="Noto Serif CJK TC, Noto Serif CJK SC, serif" font-size="58" font-weight="900" fill="#231c16" text-anchor="middle">竹溪</text>
    <text x="128" y="430" font-family="Noto Serif CJK TC, Noto Serif CJK SC, serif" font-size="58" font-weight="900" fill="#7b241c" text-anchor="middle">茶肆</text>

    <!-- Q3 (256..512, 256..512): Herb Apothecary Plaque 「百草藥坊」 -->
    <rect x="260" y="260" width="248" height="248" fill="#1b3a34"/>
    <rect x="272" y="272" width="224" height="224" fill="none" stroke="#d8b96a" stroke-width="6"/>
    <text x="384" y="346" font-family="Noto Serif CJK TC, Noto Serif CJK SC, serif" font-size="56" font-weight="900" fill="#f3e6be" text-anchor="middle">百草</text>
    <text x="384" y="430" font-family="Noto Serif CJK TC, Noto Serif CJK SC, serif" font-size="56" font-weight="900" fill="#f3e6be" text-anchor="middle">藥坊</text>
    """
    img = render_svg_rgba(svg, 512, 512).convert("RGB")
    out_p = OUT_DIR / "atlas_banners.webp"
    img.save(out_p, "WEBP", quality=92)
    return out_p.name


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    generated: list[str] = []
    generated.extend(build_wet_slate_textures())
    generated.extend(build_moss_flagstone_textures())
    generated.extend(build_market_cobble_textures())
    generated.extend(build_white_marble_textures())
    generated.extend(build_arena_sand_textures())
    generated.extend(build_altar_stone_textures())
    generated.extend(build_slate_roof_textures())
    generated.append(build_autumn_canopy_atlas())
    generated.append(build_banners_atlas())
    print(f"Generated {len(generated)} scenic 3D battle stage PBR/atlas textures:", generated)


if __name__ == "__main__":
    main()
