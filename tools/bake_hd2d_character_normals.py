#!/usr/bin/env python3
"""Bake 2.5D Sculptural Harmonic-Dome Normal + 3D Height Relief Maps (*_normal.webp)
for Shu Chapter 1 HD-2D Courtyard Fighters:
  1. assets/art/chapter1_cast/hd2d_combat_poses_normal.webp  (from hd2d_combat_poses.webp)
  2. assets/art/tinglan/back-mountain_normal.webp            (from back-mountain.webp)
  3. assets/art/shanxia_stone_bridge/token-sample_normal.webp (from token-sample.png)
  4. assets/art/jiang_sword_cycle/idle/atlas-00_normal.webp  (from idle/atlas-00.png)

Channel Packing (RGBA WebP, 0.5x spatial resolution for smooth C-infinity normal interpolation & tiny Web .pck size):
  - R: Tangent-space Normal X (0..255 -> -1..+1, +X right)
  - G: Tangent-space Normal Y (0..255 -> -1..+1, +Y up in 3D world)
  - B: Tangent-space Normal Z (128..255 -> 0..+1, +Z toward camera)
  - A: Smooth 3D Harmonic Dome Height (0..255 -> 0..1) for real 3D Z vertex relief extrusion!
"""

import hashlib
import json
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[1]

TARGETS = [
    (
        ROOT / "assets/art/chapter1_cast/hd2d_combat_poses.webp",
        ROOT / "assets/art/chapter1_cast/hd2d_combat_poses_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/tinglan/back-mountain.webp",
        ROOT / "assets/art/tinglan/back-mountain_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/shanxia_stone_bridge/token-sample.png",
        ROOT / "assets/art/shanxia_stone_bridge/token-sample_normal.webp",
        0.5,
        2.45,
    ),
    (
        ROOT / "assets/art/jiang_sword_cycle/idle/atlas-00.png",
        ROOT / "assets/art/jiang_sword_cycle/idle/atlas-00_normal.webp",
        0.5,
        2.25,
    ),
    (
        ROOT / "assets/art/back_mountain_battle/wooden-tokens.png",
        ROOT / "assets/art/back_mountain_battle/wooden-tokens_normal.webp",
        0.5,
        2.55,
    ),
    (
        ROOT / "assets/art/v2/jiang-yanqiu-v2.png",
        ROOT / "assets/art/v2/jiang-yanqiu-v2_normal.webp",
        0.5,
        2.25,
    ),
    (
        ROOT / "assets/art/v2/ye-zhixian-v2.png",
        ROOT / "assets/art/v2/ye-zhixian-v2_normal.webp",
        0.5,
        2.30,
    ),
    (
        ROOT / "assets/art/chapter1_cast/uncle_guantao.webp",
        ROOT / "assets/art/chapter1_cast/uncle_guantao_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/disciple_xiaotang.webp",
        ROOT / "assets/art/chapter1_cast/disciple_xiaotang_normal.webp",
        0.5,
        2.30,
    ),
    (
        ROOT / "assets/art/chapter1_cast/disciple_yunzhou.webp",
        ROOT / "assets/art/chapter1_cast/disciple_yunzhou_normal.webp",
        0.5,
        2.30,
    ),
    (
        ROOT / "assets/art/chapter1_cast/boss_xuanxiao.webp",
        ROOT / "assets/art/chapter1_cast/boss_xuanxiao_normal.webp",
        0.5,
        2.40,
    ),
    (
        ROOT / "assets/art/shanxia_residents/he_shouchuan.png",
        ROOT / "assets/art/shanxia_residents/he_shouchuan_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/shanxia_residents/luo_songnian.png",
        ROOT / "assets/art/shanxia_residents/luo_songnian_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/shanxia_residents/liu_zhiheng.png",
        ROOT / "assets/art/shanxia_residents/liu_zhiheng_normal.webp",
        0.5,
        2.30,
    ),
    (
        ROOT / "assets/art/shanxia_residents/zhou_xiaoman.png",
        ROOT / "assets/art/shanxia_residents/zhou_xiaoman_normal.webp",
        0.5,
        2.30,
    ),
    (
        ROOT / "assets/art/shanxia_residents/su_ahe.png",
        ROOT / "assets/art/shanxia_residents/su_ahe_normal.webp",
        0.5,
        2.30,
    ),
    (
        ROOT / "assets/art/ambient_life/orange-cat-painterly-v2.png",
        ROOT / "assets/art/ambient_life/orange-cat-painterly-v2_normal.webp",
        0.5,
        2.20,
    ),
    (
        ROOT / "assets/art/shanxia_hd2d/tea-seller-walk-hd.webp",
        ROOT / "assets/art/shanxia_hd2d/tea-seller-walk-hd_normal.webp",
        0.5,
        2.30,
    ),
    (
        ROOT / "assets/art/chapter1_cast/jiang_standing.webp",
        ROOT / "assets/art/chapter1_cast/jiang_standing_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/enemy_jinjiang_archer.webp",
        ROOT / "assets/art/chapter1_cast/enemy_jinjiang_archer_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/enemy_xihu_swordsman.webp",
        ROOT / "assets/art/chapter1_cast/enemy_xihu_swordsman_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/enemy_lu_chenzhou.webp",
        ROOT / "assets/art/chapter1_cast/enemy_lu_chenzhou_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/enemy_xie_qingqiu.webp",
        ROOT / "assets/art/chapter1_cast/enemy_xie_qingqiu_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/boss_cangyuan.webp",
        ROOT / "assets/art/chapter1_cast/boss_cangyuan_normal.webp",
        0.5,
        2.40,
    ),
    (
        ROOT / "assets/art/chapter1_cast/hd2d_poses_allies.webp",
        ROOT / "assets/art/chapter1_cast/hd2d_poses_allies_normal.webp",
        0.5,
        2.30,
    ),
    (
        ROOT / "assets/art/chapter1_cast/hd2d_poses_jiang.webp",
        ROOT / "assets/art/chapter1_cast/hd2d_poses_jiang_normal.webp",
        0.5,
        2.30,
    ),
    (
        ROOT / "assets/art/chapter1_cast/hd2d_poses_rivals.webp",
        ROOT / "assets/art/chapter1_cast/hd2d_poses_rivals_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/hd2d_poses_bosses.webp",
        ROOT / "assets/art/chapter1_cast/hd2d_poses_bosses_normal.webp",
        0.5,
        2.40,
    ),
    (
        ROOT / "assets/art/chapter1_cast/enemy_shushan_rival.webp",
        ROOT / "assets/art/chapter1_cast/enemy_shushan_rival_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/enemy_wentian_guardian.webp",
        ROOT / "assets/art/chapter1_cast/enemy_wentian_guardian_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/enemy_chengdu_artificer.webp",
        ROOT / "assets/art/chapter1_cast/enemy_chengdu_artificer_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/enemy_hangzhou_musician.webp",
        ROOT / "assets/art/chapter1_cast/enemy_hangzhou_musician_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/enemy_cangxuan_guard.webp",
        ROOT / "assets/art/chapter1_cast/enemy_cangxuan_guard_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/hd2d_poses_heroines.webp",
        ROOT / "assets/art/chapter1_cast/hd2d_poses_heroines_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/hd2d_poses_villains.webp",
        ROOT / "assets/art/chapter1_cast/hd2d_poses_villains_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/jiang_idle_unified.webp",
        ROOT / "assets/art/chapter1_cast/jiang_idle_unified_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/jiang_locomotion.webp",
        ROOT / "assets/art/chapter1_cast/jiang_locomotion_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/jiang_dorsal_idle.webp",
        ROOT / "assets/art/chapter1_cast/jiang_dorsal_idle_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/jiang_dorsal_locomotion.webp",
        ROOT / "assets/art/chapter1_cast/jiang_dorsal_locomotion_normal.webp",
        0.5,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/hd2d_poses_park_beasts.webp",
        ROOT / "assets/art/chapter1_cast/hd2d_poses_park_beasts_normal.webp",
        0.45,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/park_unified_cast_6.webp",
        ROOT / "assets/art/chapter1_cast/park_unified_cast_6_normal.webp",
        0.45,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/tinglan_locomotion.webp",
        ROOT / "assets/art/chapter1_cast/tinglan_locomotion_normal.webp",
        0.36,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/xiaotang_locomotion.webp",
        ROOT / "assets/art/chapter1_cast/xiaotang_locomotion_normal.webp",
        0.36,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/yunzhou_locomotion.webp",
        ROOT / "assets/art/chapter1_cast/yunzhou_locomotion_normal.webp",
        0.36,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/chuxi_locomotion.webp",
        ROOT / "assets/art/chapter1_cast/chuxi_locomotion_normal.webp",
        0.36,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/hongying_locomotion.webp",
        ROOT / "assets/art/chapter1_cast/hongying_locomotion_normal.webp",
        0.36,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/moxiaosheng_locomotion.webp",
        ROOT / "assets/art/chapter1_cast/moxiaosheng_locomotion_normal.webp",
        0.36,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/xiaozhige_locomotion.webp",
        ROOT / "assets/art/chapter1_cast/xiaozhige_locomotion_normal.webp",
        0.36,
        2.35,
    ),
    (
        ROOT / "assets/art/chapter1_cast/ye_zhixian_locomotion.webp",
        ROOT / "assets/art/chapter1_cast/ye_zhixian_locomotion_normal.webp",
        0.36,
        2.35,
    ),
]


def bake_sculpted_normal_height(src_path: Path, scale: float, normal_strength: float) -> Image.Image:
    src_full = Image.open(src_path).convert("RGBA")
    w = max(64, int(round(src_full.width * scale)))
    h = max(64, int(round(src_full.height * scale)))
    im = src_full.resize((w, h), Image.BILINEAR)

    arr = np.asarray(im, dtype=np.float32) / 255.0
    rgb = arr[:, :, :3]
    alpha = arr[:, :, 3]
    sil_im = Image.fromarray(np.clip(alpha * 255.0, 0.0, 255.0).astype(np.uint8), mode="L")

    # 1. Multi-Scale Harmonic Cushion Inflation (C-infinity smooth 3D volume from thin blades right across broad chests!)
    radii_weights = [
        (3.5, 0.12),
        (10.0, 0.20),
        (24.0, 0.24),
        (52.0, 0.24),
        (96.0, 0.20),
    ]
    dome = np.zeros((h, w), dtype=np.float32)
    for rad, weight in radii_weights:
        blurred = np.asarray(sil_im.filter(ImageFilter.GaussianBlur(radius=rad)), dtype=np.float32) / 255.0
        dome += weight * blurred

    # True hemispherical cushion profile `sqrt(1 - (1 - d)^2)` so curvature continues all the way across the torso!
    solid = np.clip((alpha - 0.10) / 0.65, 0.0, 1.0)
    d_clamped = np.clip(dome * 1.04, 0.0, 1.0)
    dome_curved = np.sqrt(np.maximum(0.0, 1.0 - (1.0 - d_clamped) ** 2)) * solid

    # 2. Cloth-Drapery & Armor Meso-Relief (suppressing dark ink outlines & keeping anime faces porcelain-smooth!)
    lum = 0.299 * rgb[:, :, 0] + 0.587 * rgb[:, :, 1] + 0.114 * rgb[:, :, 2]
    r_ch, g_ch, b_ch = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    skin_raw = (
        np.clip((r_ch - b_ch - 0.05) * 4.2, 0.0, 1.0)
        * np.clip((r_ch - g_ch + 0.03) * 3.5, 0.0, 1.0)
        * np.clip((lum - 0.38) * 3.2, 0.0, 1.0)
        * solid
    )
    skin_u8 = Image.fromarray(np.clip(skin_raw * 255.0, 0.0, 255.0).astype(np.uint8), mode="L")
    face_oval = np.clip(
        np.asarray(skin_u8.filter(ImageFilter.GaussianBlur(radius=4.2)), dtype=np.float32) / 255.0 * 1.35,
        0.0,
        1.0,
    ) * solid
    # Fill dark painted ink lines (< 0.22 luma) toward neutral cloth midtone so outlines don't dig sharp ditches
    ink_mask = np.clip((0.24 - lum) / 0.16, 0.0, 1.0)
    clean_lum = lum * (1.0 - ink_mask) + 0.42 * ink_mask
    lum_u8 = Image.fromarray(np.clip(clean_lum * 255.0, 0.0, 255.0).astype(np.uint8), mode="L")
    l_fine = np.asarray(lum_u8.filter(ImageFilter.GaussianBlur(radius=1.6)), dtype=np.float32) / 255.0
    l_broad = np.asarray(lum_u8.filter(ImageFilter.GaussianBlur(radius=7.5)), dtype=np.float32) / 255.0
    cloth_folds = (l_fine - l_broad) * (1.0 - face_oval) * solid

    height_field = np.clip(dome_curved + 0.24 * cloth_folds, 0.0, 1.0)

    # 3. Compute 3x3 Scharr / Sobel 3D Surface Gradients -> Tangent-Space Normal (+X right, +Y up, +Z out)
    hp = np.pad(height_field, 1, mode="edge")
    # dh/dx (right minus left)
    dh_dx = (
        (hp[:-2, 2:] + 2.0 * hp[1:-1, 2:] + hp[2:, 2:])
        - (hp[:-2, :-2] + 2.0 * hp[1:-1, :-2] + hp[2:, :-2])
    ) / 8.0
    # dh/dy_img (bottom minus top in image space; in 3D world +Y is UP, so dh/dy_up = -dh_dy_img)
    dh_dy_img = (
        (hp[2:, :-2] + 2.0 * hp[2:, 1:-1] + hp[2:, 2:])
        - (hp[:-2, :-2] + 2.0 * hp[:-2, 1:-1] + hp[:-2, 2:])
    ) / 8.0

    scale_xy = normal_strength * 11.5
    nx = -dh_dx * scale_xy
    ny = dh_dy_img * scale_xy
    nz = np.ones_like(nx)

    norm_len = np.sqrt(nx * nx + ny * ny + nz * nz)
    nx /= norm_len
    ny /= norm_len
    nz /= norm_len

    # Blend facial oval normals toward clean upward-tilted spherical anime face normal
    if np.any(face_oval > 0.01):
        fnx = nx * 0.45
        fny = ny * 0.32 + 0.18
        fnz = np.ones_like(nx)
        flen = np.sqrt(fnx * fnx + fny * fny + fnz * fnz)
        nx = nx * (1.0 - face_oval) + (fnx / flen) * face_oval
        ny = ny * (1.0 - face_oval) + (fny / flen) * face_oval
        nz = nz * (1.0 - face_oval) + (fnz / flen) * face_oval
        rlen = np.sqrt(nx * nx + ny * ny + nz * nz)
        nx /= rlen
        ny /= rlen
        nz /= rlen

    # Outside silhouette, default to neutral flat normal (0, 0, 1) and height 0 so bilinear mip filtering has zero fringe
    outside = alpha < 0.05
    nx = np.where(outside, 0.0, nx)
    ny = np.where(outside, 0.0, ny)
    nz = np.where(outside, 1.0, nz)

    out_rgba = np.zeros((h, w, 4), dtype=np.uint8)
    out_rgba[:, :, 0] = np.clip((nx * 0.5 + 0.5) * 255.0, 0.0, 255.0).astype(np.uint8)
    out_rgba[:, :, 1] = np.clip((ny * 0.5 + 0.5) * 255.0, 0.0, 255.0).astype(np.uint8)
    out_rgba[:, :, 2] = np.clip((nz * 0.5 + 0.5) * 255.0, 0.0, 255.0).astype(np.uint8)
    out_rgba[:, :, 3] = np.clip(height_field * 255.0, 0.0, 255.0).astype(np.uint8)
    return Image.fromarray(out_rgba, mode="RGBA")


def main() -> None:
    only_jiang = "--only-jiang" in sys.argv[1:]
    manifest_path = ROOT / "assets/art/chapter1_cast/hd2d_character_normals_source.json"
    manifest_items = {}
    if only_jiang and manifest_path.exists():
        manifest_items = json.loads(manifest_path.read_text(encoding="utf-8")).get("maps", {})

    active_targets = [t for t in TARGETS if (not only_jiang or "jiang_" in t[0].name)]
    for src_p, dst_p, sc, strength in active_targets:
        out_im = bake_sculpted_normal_height(src_p, sc, strength)
        out_im.save(dst_p, "WEBP", quality=92, method=6)
        digest = hashlib.sha256(dst_p.read_bytes()).hexdigest()
        manifest_items[dst_p.relative_to(ROOT).as_posix()] = {
            "derived_from": src_p.relative_to(ROOT).as_posix(),
            "size": list(out_im.size),
            "bytes": dst_p.stat().st_size,
            "sha256": digest,
        }
        print(f"Baked {dst_p.relative_to(ROOT)} {out_im.size} ({dst_p.stat().st_size:,} bytes)")

    manifest_path.write_text(
        json.dumps(
            {
                "purpose": "2.5D harmonic-dome 3D normal + height relief maps eliminating flat paper-cutout shading on HD-2D courtyard fighters.",
                "generator": "tools/bake_hd2d_character_normals.py",
                "license": "Derived in-repo from Shu original character artwork.",
                "maps": manifest_items,
            },
            indent=2,
            ensure_ascii=False,
        )
        + "\n",
        encoding="utf-8",
    )
    print(f"Wrote {manifest_path.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
