#!/usr/bin/env python3
"""Bake compact RGB foreground occluder + baseline-depth masks (*_occ.webp)
for Shu Chapter 1 real-proportion roaming (TeaWalkStage, CenturyParkStage)
and all 12 painted 3D scenic battlefields (WuxiaScenicBattleStage).

Channel layout (lossless WebP, <= 960px wide):
  - R: Foreground prop opacity mask [0..255]
  - G: Ground-contact baseline V (y_base / image_h) [0..255] (dilated into R=0 margins to prevent bilinear bleeding)
  - B: Silhouette peek-through weight [0..255]
"""

import argparse
import hashlib
import json
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "assets/art/occluder_masks"


def _rasterize_poly(w: int, h: int, pts: list[tuple[float, float]]) -> np.ndarray:
    im = Image.new("L", (w, h), 0)
    px = [(p[0] * w, p[1] * h) for p in pts]
    ImageDraw.Draw(im).polygon(px, fill=255)
    return np.asarray(im, dtype=np.float32) / 255.0


def _matte_alpha(
    rgb: np.ndarray,
    poly_a: np.ndarray,
    mode: str,
    uv_x: np.ndarray,
    uv_y: np.ndarray,
) -> np.ndarray:
    r = rgb[:, :, 0]
    g = rgb[:, :, 1]
    b = rgb[:, :, 2]
    maxc = np.maximum(np.maximum(r, g), b)
    minc = np.minimum(np.minimum(r, g), b)
    sat = maxc - minc
    lum = 0.299 * r + 0.587 * g + 0.114 * b

    if mode == "solid":
        im = Image.fromarray((poly_a * 255.0).astype(np.uint8), mode="L").filter(ImageFilter.GaussianBlur(radius=0.85))
        return np.clip((np.asarray(im, dtype=np.float32) / 255.0) * (poly_a > 0.04), 0.0, 1.0)

    if mode == "wood_table_terrace":
        tabletop_or_legs = (uv_y <= 0.744) | (uv_x <= 0.538) | (uv_x >= 0.782)
        warm_wood_or_ink = ((r - b) > 16.0) | (lum < 72.0)
        keep = np.where(tabletop_or_legs | warm_wood_or_ink, 1.0, 0.0).astype(np.float32)
        raw = poly_a * keep
        im = Image.fromarray((raw * 255.0).astype(np.uint8), mode="L").filter(ImageFilter.GaussianBlur(radius=0.75))
        return np.clip(np.asarray(im, dtype=np.float32) / 255.0, 0.0, 1.0)

    if mode == "foliage":
        # Strictly isolate botanical leaves/needles (vivid green or vivid autumn gold/crimson) + deep ink branches,
        # cleanly rejecting stone flagstones, cream/blue sky (lum >= 214 unless high-sat gold), pale mist, and cyan water.
        not_bright_sky = (lum < 214.0) | (sat > 72.0)
        green_leaf = (g > b + 15.0) & (g >= r - 2.0) & (sat > 20.0) & not_bright_sky
        autumn_leaf = ((r - b) > 52.0) & (g > b + 10.0) & (sat > 44.0) & not_bright_sky
        dark_branch = (lum < 58.0)
        foliage_fg = green_leaf | autumn_leaf | dark_branch
        raw = np.where(foliage_fg, poly_a, 0.0).astype(np.float32)
        im = Image.fromarray((raw * 255.0).astype(np.uint8), mode="L").filter(ImageFilter.GaussianBlur(radius=0.80))
        return np.clip((np.asarray(im, dtype=np.float32) / 255.0) * (poly_a > 0.04), 0.0, 1.0)

    if mode == "railing_cutout":
        is_water = ((b - r) > 10.0) & ((g - r) > 10.0) & (lum > 110.0)
        is_bright_gap = (lum > 152.0) & (sat < 30.0)
        keep = np.where(((~is_water) & (~is_bright_gap)) | (uv_y <= 0.836), 1.0, 0.0).astype(np.float32)
        raw = poly_a * keep
        im = Image.fromarray((raw * 255.0).astype(np.uint8), mode="L").filter(ImageFilter.GaussianBlur(radius=0.70))
        return np.clip(np.asarray(im, dtype=np.float32) / 255.0, 0.0, 1.0)

    raise ValueError(f"Unknown matte mode: {mode}")


def _dilate_nonzero_g(g_map: np.ndarray, valid_mask: np.ndarray, radius_px: int = 12) -> np.ndarray:
    """Dilate valid baseline G values outward into R=0 margins so bilinear filtering never blends toward 0."""
    out = g_map.copy()
    filled = valid_mask.copy()
    for _ in range(radius_px):
        if np.all(filled):
            break
        up = np.pad(out[:-1, :], ((1, 0), (0, 0)), mode="edge")
        dn = np.pad(out[1:, :], ((0, 1), (0, 0)), mode="edge")
        lf = np.pad(out[:, :-1], ((0, 0), (1, 0)), mode="edge")
        rt = np.pad(out[:, 1:], ((0, 0), (0, 1)), mode="edge")
        f_up = np.pad(filled[:-1, :], ((1, 0), (0, 0)), mode="constant", constant_values=False)
        f_dn = np.pad(filled[1:, :], ((0, 1), (0, 0)), mode="constant", constant_values=False)
        f_lf = np.pad(filled[:, :-1], ((0, 0), (1, 0)), mode="constant", constant_values=False)
        f_rt = np.pad(filled[:, 1:], ((0, 0), (0, 1)), mode="constant", constant_values=False)
        any_f = f_up | f_dn | f_lf | f_rt
        cand = np.maximum(
            np.maximum(np.where(f_up, up, 0.0), np.where(f_dn, dn, 0.0)),
            np.maximum(np.where(f_lf, lf, 0.0), np.where(f_rt, rt, 0.0)),
        )
        need = (~filled) & any_f
        out = np.where(need, cand, out)
        filled = filled | need
    return out


SPECS: dict[str, dict] = {
    "tea_sword_terrace": {
        "src": "assets/art/tea/tea-terrace-v1.png",
        "size": (640, 240),
        "props": [
            {
                "name": "wooden_tea_table",
                "mode": "wood_table_terrace",
                "base_v": 0.922,
                "peek": 0.85,
                "poly": [(0.512, 0.638), (0.818, 0.638), (0.844, 0.728), (0.844, 0.926), (0.474, 0.926), (0.474, 0.728)],
            },
            {
                "name": "overhanging_pine_canopy",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.0, 0.0), (0.315, 0.0), (0.315, 0.24), (0.180, 0.46), (0.0, 0.56)],
            },
            {
                "name": "left_balustrade_lantern",
                "mode": "solid",
                "base_v": 0.720,
                "peek": 0.70,
                "poly": [(0.0, 0.54), (0.188, 0.50), (0.205, 0.42), (0.222, 0.39), (0.252, 0.44), (0.256, 0.50), (0.256, 0.715), (0.0, 0.80)],
            },
            {
                "name": "right_cliff_rock",
                "mode": "solid",
                "base_v": 0.810,
                "peek": 0.65,
                "poly": [(0.930, 0.56), (1.0, 0.37), (1.0, 0.805), (0.930, 0.805)],
            },
        ],
    },
    "tea_old_courtyard": {
        "src": "assets/art/tea-c/tea-courtyard-reference-v1.png",
        "size": (623, 280),
        "props": [
            {
                "name": "fg_wooden_table_bench",
                "mode": "solid",
                "base_v": 0.992,
                "peek": 1.0,
                "poly": [(0.370, 0.920), (0.486, 0.865), (0.494, 0.722), (0.765, 0.676), (1.0, 0.708), (1.0, 1.0), (0.370, 1.0)],
            },
            {
                "name": "right_eaves_pillars",
                "mode": "solid",
                "base_v": 0.992,
                "peek": 0.85,
                "poly": [(0.848, 0.0), (1.0, 0.0), (1.0, 0.706), (0.848, 0.688)],
            },
            {
                "name": "left_stove_stool",
                "mode": "solid",
                "base_v": 0.960,
                "peek": 0.85,
                "poly": [(0.0, 0.578), (0.095, 0.578), (0.138, 0.635), (0.190, 0.748), (0.190, 0.960), (0.0, 0.995)],
            },
        ],
    },
    "century_park_bg": {
        "src": "assets/art/xiake_ui/century_park_bg.webp",
        "size": (960, 288),
        "props": [
            {
                "name": "fountain_basin_and_pedestal",
                "mode": "solid",
                "base_v": 0.824,
                "peek": 0.75,
                "poly": [(0.056, 0.748), (0.114, 0.724), (0.116, 0.662), (0.162, 0.662), (0.164, 0.724), (0.220, 0.748), (0.220, 0.822), (0.056, 0.822)],
            },
            {
                "name": "pavilion_eaves",
                "mode": "solid",
                "base_v": 0.856,
                "peek": 0.75,
                "poly": [(0.865, 0.525), (0.935, 0.468), (1.0, 0.495), (1.0, 0.635), (0.865, 0.630)],
            },
            {
                "name": "pavilion_col_left",
                "mode": "solid",
                "base_v": 0.856,
                "peek": 0.75,
                "poly": [(0.892, 0.625), (0.901, 0.625), (0.901, 0.838), (0.892, 0.838)],
            },
            {
                "name": "pavilion_col_right",
                "mode": "solid",
                "base_v": 0.856,
                "peek": 0.75,
                "poly": [(0.925, 0.628), (0.936, 0.628), (0.936, 0.856), (0.925, 0.856)],
            },
            {
                "name": "lake_bench_shrub",
                "mode": "solid",
                "base_v": 0.888,
                "peek": 0.70,
                "poly": [(0.244, 0.778), (0.296, 0.748), (0.298, 0.885), (0.244, 0.885)],
            },
            {
                "name": "boardwalk_handrail",
                "mode": "railing_cutout",
                "base_v": 0.912,
                "peek": 0.35,
                "poly": [(0.294, 0.820), (0.660, 0.820), (0.660, 0.912), (0.294, 0.912)],
            },
            {
                "name": "right_ginkgo_trunk_shrub",
                "mode": "foliage",
                "base_v": 0.938,
                "peek": 0.65,
                "poly": [(0.955, 0.580), (1.0, 0.580), (1.0, 0.942), (0.948, 0.942)],
            },
            {
                "name": "signpost",
                "mode": "solid",
                "base_v": 0.975,
                "peek": 0.75,
                "poly": [(0.766, 0.710), (0.828, 0.710), (0.828, 0.782), (0.803, 0.782), (0.803, 0.972), (0.790, 0.972), (0.790, 0.782), (0.766, 0.782)],
            },
            {
                "name": "fg_black_streetlamp",
                "mode": "solid",
                "base_v": 0.980,
                "peek": 0.50,
                "poly": [(0.219, 0.588), (0.234, 0.588), (0.232, 0.978), (0.222, 0.978)],
            },
            {
                "name": "bottom_left_shrubs",
                "mode": "foliage",
                "base_v": 0.988,
                "peek": 0.65,
                "poly": [(0.0, 0.842), (0.252, 0.858), (0.255, 1.0), (0.0, 1.0)],
            },
            {
                "name": "overhead_ginkgo_canopy",
                "mode": "foliage",
                "base_v": 0.995,
                "peek": 0.40,
                "poly": [(0.665, 0.08), (1.0, 0.04), (1.0, 0.48), (0.85, 0.55), (0.665, 0.55)],
            },
        ],
    },
    "plate_shushan_courtyard": {
        "src": "assets/art/battle_plates/plate_shushan_courtyard.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "left_edge_pine",
                "mode": "foliage",
                "base_v": 0.648,
                "peek": 0.45,
                "poly": [(0.125, 0.460), (0.335, 0.470), (0.335, 0.618), (0.125, 0.625)],
            },
            {
                "name": "right_cliff_pine",
                "mode": "foliage",
                "base_v": 0.720,
                "peek": 0.45,
                "poly": [(0.762, 0.585), (0.888, 0.585), (0.888, 0.740), (0.762, 0.740)],
            },
            {
                "name": "front_cliff_balustrade",
                "mode": "solid",
                "base_v": 0.822,
                "peek": 0.80,
                "poly": [(0.370, 0.700), (0.588, 0.818), (0.622, 0.790), (0.622, 0.852), (0.590, 0.880), (0.370, 0.752)],
            },
            {
                "name": "bottom_center_pine",
                "mode": "foliage",
                "base_v": 0.945,
                "peek": 0.50,
                "poly": [(0.295, 0.700), (0.500, 0.708), (0.520, 1.0), (0.285, 1.0)],
            },
        ],
    },
    "plate_tingyu_rain": {
        "src": "assets/art/battle_plates/plate_tingyu_rain.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "left_banana_palm",
                "mode": "foliage",
                "base_v": 0.920,
                "peek": 0.50,
                "poly": [(0.0, 0.440), (0.145, 0.475), (0.175, 0.880), (0.0, 0.950)],
            },
            {
                "name": "right_bamboo_corner",
                "mode": "foliage",
                "base_v": 0.965,
                "peek": 0.50,
                "poly": [(0.775, 0.525), (1.0, 0.365), (1.0, 1.0), (0.765, 1.0)],
            },
        ],
    },
    "plate_bamboo_pavilion": {
        "src": "assets/art/battle_plates/plate_bamboo_pavilion.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "stone_lantern",
                "mode": "solid",
                "base_v": 0.386,
                "peek": 0.75,
                "poly": [(0.614, 0.252), (0.640, 0.252), (0.640, 0.384), (0.614, 0.384)],
            },
            {
                "name": "pavilion_front_col_l",
                "mode": "solid",
                "base_v": 0.398,
                "peek": 0.80,
                "poly": [(0.668, 0.215), (0.690, 0.215), (0.690, 0.395), (0.668, 0.395)],
            },
            {
                "name": "pavilion_front_col_r",
                "mode": "solid",
                "base_v": 0.468,
                "peek": 0.80,
                "poly": [(0.768, 0.238), (0.794, 0.238), (0.794, 0.468), (0.768, 0.468)],
            },
            {
                "name": "bottom_right_bamboo",
                "mode": "foliage",
                "base_v": 0.975,
                "peek": 0.50,
                "poly": [(0.775, 0.555), (1.0, 0.475), (1.0, 1.0), (0.765, 1.0)],
            },
        ],
    },
    "plate_herb_valley": {
        "src": "assets/art/battle_plates/plate_herb_valley.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "bronze_cauldron",
                "mode": "solid",
                "base_v": 0.332,
                "peek": 0.85,
                "poly": [(0.440, 0.080), (0.468, 0.078), (0.538, 0.078), (0.562, 0.085), (0.558, 0.245), (0.538, 0.305), (0.502, 0.332), (0.465, 0.305), (0.442, 0.240)],
            },
            {
                "name": "left_fg_herbs",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.55,
                "poly": [(0.0, 0.640), (0.085, 0.640), (0.085, 0.995), (0.0, 0.995)],
            },
            {
                "name": "right_fg_herbs",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.55,
                "poly": [(0.915, 0.620), (1.0, 0.620), (1.0, 0.995), (0.915, 0.995)],
            },
        ],
    },
    "plate_market_street": {
        "src": "assets/art/battle_plates/plate_market_street.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "left_shop_eaves",
                "mode": "solid",
                "base_v": 0.985,
                "peek": 0.85,
                "poly": [(0.0, 0.620), (0.110, 0.730), (0.095, 0.995), (0.0, 0.995)],
            },
            {
                "name": "right_shop_roof",
                "mode": "solid",
                "base_v": 0.905,
                "peek": 0.80,
                "poly": [(0.922, 0.525), (1.0, 0.525), (1.0, 0.910), (0.900, 0.910)],
            },
        ],
    },
    "plate_wentian_terrace": {
        "src": "assets/art/battle_plates/plate_wentian_terrace.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "back_stele",
                "mode": "solid",
                "base_v": 0.395,
                "peek": 0.80,
                "poly": [(0.292, 0.032), (0.348, 0.032), (0.355, 0.305), (0.375, 0.355), (0.350, 0.392), (0.285, 0.392), (0.274, 0.355), (0.290, 0.305)],
            },
            {
                "name": "back_sword_rack",
                "mode": "solid",
                "base_v": 0.392,
                "peek": 0.75,
                "poly": [(0.576, 0.228), (0.618, 0.228), (0.630, 0.215), (0.710, 0.250), (0.710, 0.390), (0.578, 0.345)],
            },
            {
                "name": "front_right_stele",
                "mode": "solid",
                "base_v": 0.698,
                "peek": 0.90,
                "poly": [(0.706, 0.365), (0.752, 0.365), (0.762, 0.585), (0.778, 0.660), (0.745, 0.702), (0.682, 0.700), (0.692, 0.600)],
            },
            {
                "name": "bottom_left_maple",
                "mode": "foliage",
                "base_v": 0.965,
                "peek": 0.45,
                "poly": [(0.0, 0.555), (0.175, 0.585), (0.175, 0.995), (0.0, 0.995)],
            },
        ],
    },
    "plate_chengdu_wanli": {
        "src": "assets/art/battle_plates/plate_chengdu_wanli.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "dock_wooden_rail",
                "mode": "solid",
                "base_v": 0.742,
                "peek": 0.55,
                "poly": [(0.440, 0.570), (0.652, 0.595), (0.652, 0.728), (0.440, 0.705)],
            },
            {
                "name": "fg_banner_pole",
                "mode": "solid",
                "base_v": 0.985,
                "peek": 0.75,
                "poly": [(0.305, 0.748), (0.435, 0.748), (0.435, 0.995), (0.305, 0.995)],
            },
            {
                "name": "left_shop_awning",
                "mode": "solid",
                "base_v": 0.985,
                "peek": 0.85,
                "poly": [(0.0, 0.525), (0.155, 0.585), (0.155, 0.995), (0.0, 0.995)],
            },
        ],
    },
    "plate_hangzhou_westlake": {
        "src": "assets/art/battle_plates/plate_hangzhou_westlake.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "front_left_balustrade",
                "mode": "solid",
                "base_v": 0.835,
                "peek": 0.75,
                "poly": [(0.264, 0.642), (0.495, 0.765), (0.495, 0.832), (0.264, 0.710)],
            },
            {
                "name": "left_willow",
                "mode": "foliage",
                "base_v": 0.992,
                "peek": 0.45,
                "poly": [(0.0, 0.520), (0.205, 0.540), (0.205, 1.0), (0.0, 1.0)],
            },
            {
                "name": "bottom_center_willow",
                "mode": "foliage",
                "base_v": 0.992,
                "peek": 0.45,
                "poly": [(0.440, 0.738), (0.714, 0.738), (0.714, 1.0), (0.440, 1.0)],
            },
            {
                "name": "bottom_right_willow",
                "mode": "foliage",
                "base_v": 0.992,
                "peek": 0.45,
                "poly": [(0.785, 0.620), (1.0, 0.585), (1.0, 1.0), (0.785, 1.0)],
            },
        ],
    },
    "plate_cangxuan_ruins": {
        "src": "assets/art/battle_plates/plate_cangxuan_ruins.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "left_sword_pillar",
                "mode": "solid",
                "base_v": 0.512,
                "peek": 0.85,
                "poly": [(0.562, 0.145), (0.602, 0.145), (0.605, 0.435), (0.616, 0.475), (0.592, 0.512), (0.556, 0.512), (0.552, 0.460)],
            },
            {
                "name": "right_sword_pillar",
                "mode": "solid",
                "base_v": 0.572,
                "peek": 0.85,
                "poly": [(0.675, 0.175), (0.718, 0.175), (0.720, 0.490), (0.732, 0.540), (0.708, 0.574), (0.668, 0.574), (0.662, 0.515)],
            },
            {
                "name": "front_octagonal_railing",
                "mode": "solid",
                "base_v": 0.875,
                "peek": 0.80,
                "poly": [(0.245, 0.660), (0.375, 0.752), (0.650, 0.752), (0.785, 0.655), (0.785, 0.780), (0.652, 0.878), (0.372, 0.878), (0.245, 0.770)],
            },
            {
                "name": "bottom_right_bamboo",
                "mode": "foliage",
                "base_v": 0.965,
                "peek": 0.45,
                "poly": [(0.835, 0.440), (1.0, 0.405), (1.0, 1.0), (0.835, 1.0)],
            },
        ],
    },
    "plate_qingcheng_gate": {
        "src": "assets/art/battle_plates/plate_qingcheng_gate.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "back_arch_left_pillar",
                "mode": "solid",
                "base_v": 0.415,
                "peek": 0.80,
                "poly": [(0.485, 0.140), (0.585, 0.140), (0.595, 0.405), (0.480, 0.375)],
            },
            {
                "name": "back_arch_right_pillar",
                "mode": "solid",
                "base_v": 0.470,
                "peek": 0.80,
                "poly": [(0.655, 0.150), (0.780, 0.175), (0.775, 0.470), (0.650, 0.445)],
            },
            {
                "name": "front_balustrade",
                "mode": "solid",
                "base_v": 0.920,
                "peek": 0.75,
                "poly": [(0.455, 0.925), (0.900, 0.725), (0.900, 0.800), (0.455, 1.0)],
            },
            {
                "name": "bottom_right_maple",
                "mode": "foliage",
                "base_v": 0.965,
                "peek": 0.45,
                "poly": [(0.525, 0.790), (0.910, 0.680), (0.910, 1.0), (0.525, 1.0)],
            },
        ],
    },
    "plate_autumn_arena": {
        "src": "assets/art/battle_plates/plate_autumn_arena.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "fg_left_balustrade",
                "mode": "solid",
                "base_v": 0.992,
                "peek": 0.80,
                "poly": [(0.0, 0.858), (0.380, 0.858), (0.380, 1.0), (0.0, 1.0)],
            },
            {
                "name": "fg_right_balustrade",
                "mode": "solid",
                "base_v": 0.992,
                "peek": 0.80,
                "poly": [(0.622, 0.858), (1.0, 0.858), (1.0, 1.0), (0.622, 1.0)],
            },
        ],
    },
    "plate_century_music_square": {
        "src": "assets/art/battle_plates/plate_century_music_square.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "back_fountain",
                "mode": "solid",
                "base_v": 0.488,
                "peek": 0.75,
                "poly": [(0.405, 0.375), (0.468, 0.340), (0.478, 0.255), (0.522, 0.255), (0.532, 0.340), (0.595, 0.375), (0.595, 0.486), (0.405, 0.486)],
            },
            {
                "name": "bottom_left_shrubs",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.50,
                "poly": [(0.0, 0.820), (0.205, 0.885), (0.205, 1.0), (0.0, 1.0)],
            },
        ],
    },
    "plate_shushan_cangjing": {
        "src": "assets/art/battle_plates/plate_shushan_cangjing.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "left_pine_canopy",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.0, 0.0), (0.215, 0.240), (0.165, 0.560), (0.200, 0.720), (0.195, 1.0), (0.0, 1.0)],
            },
            {
                "name": "fg_left_lantern",
                "mode": "solid",
                "base_v": 0.798,
                "peek": 0.75,
                "poly": [(0.256, 0.678), (0.305, 0.678), (0.296, 0.798), (0.264, 0.798)],
            },
            {
                "name": "fg_center_lantern",
                "mode": "solid",
                "base_v": 0.955,
                "peek": 0.75,
                "poly": [(0.388, 0.818), (0.442, 0.818), (0.432, 0.955), (0.398, 0.955)],
            },
            {
                "name": "fg_right_lantern",
                "mode": "solid",
                "base_v": 0.835,
                "peek": 0.75,
                "poly": [(0.790, 0.692), (0.832, 0.692), (0.824, 0.835), (0.798, 0.835)],
            },
            {
                "name": "right_pine_canopy",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.865, 0.340), (1.0, 0.280), (1.0, 1.0), (0.825, 1.0), (0.840, 0.620)],
            },
        ],
    },
    "plate_shushan_jianzhong": {
        "src": "assets/art/battle_plates/plate_shushan_jianzhong.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "bottom_left_roof",
                "mode": "solid",
                "base_v": 0.992,
                "peek": 0.80,
                "poly": [(0.0, 0.560), (0.145, 0.700), (0.245, 0.910), (0.255, 1.0), (0.0, 1.0)],
            },
            {
                "name": "fg_sword_1",
                "mode": "solid",
                "base_v": 0.785,
                "peek": 0.70,
                "poly": [(0.268, 0.665), (0.295, 0.665), (0.312, 0.785), (0.290, 0.785)],
            },
            {
                "name": "fg_sword_2",
                "mode": "solid",
                "base_v": 0.818,
                "peek": 0.70,
                "poly": [(0.320, 0.710), (0.345, 0.710), (0.354, 0.818), (0.330, 0.818)],
            },
            {
                "name": "fg_stele_sword_center",
                "mode": "solid",
                "base_v": 0.885,
                "peek": 0.75,
                "poly": [(0.365, 0.735), (0.468, 0.735), (0.468, 0.885), (0.365, 0.885)],
            },
            {
                "name": "fg_right_lantern",
                "mode": "solid",
                "base_v": 0.808,
                "peek": 0.75,
                "poly": [(0.542, 0.692), (0.588, 0.692), (0.582, 0.808), (0.548, 0.808)],
            },
            {
                "name": "bottom_right_pine",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.745, 0.800), (1.0, 0.740), (1.0, 1.0), (0.745, 1.0)],
            },
        ],
    },
    "plate_shushan_waterfall": {
        "src": "assets/art/battle_plates/plate_shushan_waterfall.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "left_bamboo_culms",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.0, 0.0), (0.140, 0.0), (0.145, 0.740), (0.0, 0.780)],
            },
            {
                "name": "bottom_left_pavilion_roof",
                "mode": "solid",
                "base_v": 0.992,
                "peek": 0.85,
                "poly": [(0.0, 0.690), (0.295, 0.875), (0.295, 1.0), (0.0, 1.0)],
            },
            {
                "name": "fg_center_lantern",
                "mode": "solid",
                "base_v": 0.822,
                "peek": 0.75,
                "poly": [(0.464, 0.715), (0.506, 0.715), (0.500, 0.822), (0.470, 0.822)],
            },
            {
                "name": "bottom_right_pavilion_roof",
                "mode": "solid",
                "base_v": 0.992,
                "peek": 0.85,
                "poly": [(0.810, 0.695), (1.0, 0.595), (1.0, 1.0), (0.810, 1.0)],
            },
        ],
    },
    "plate_shushan_snow_peak": {
        "src": "assets/art/battle_plates/plate_shushan_snow_peak.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "bottom_left_eaves_snow",
                "mode": "solid",
                "base_v": 0.992,
                "peek": 0.80,
                "poly": [(0.0, 0.620), (0.135, 0.745), (0.180, 1.0), (0.0, 1.0)],
            },
            {
                "name": "fg_center_lantern",
                "mode": "solid",
                "base_v": 0.915,
                "peek": 0.75,
                "poly": [(0.478, 0.755), (0.526, 0.755), (0.522, 0.915), (0.482, 0.915)],
            },
            {
                "name": "bottom_right_eaves",
                "mode": "solid",
                "base_v": 0.992,
                "peek": 0.80,
                "poly": [(0.865, 0.665), (1.0, 0.575), (1.0, 1.0), (0.855, 1.0)],
            },
        ],
    },
    "plate_shushan_alchemy": {
        "src": "assets/art/battle_plates/plate_shushan_alchemy.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "fg_left_lantern",
                "mode": "solid",
                "base_v": 0.960,
                "peek": 0.75,
                "poly": [(0.312, 0.840), (0.352, 0.840), (0.346, 0.960), (0.318, 0.960)],
            },
            {
                "name": "fg_right_lantern",
                "mode": "solid",
                "base_v": 0.960,
                "peek": 0.75,
                "poly": [(0.568, 0.845), (0.608, 0.845), (0.602, 0.960), (0.574, 0.960)],
            },
            {
                "name": "bottom_right_maple",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.745, 0.680), (1.0, 0.420), (1.0, 1.0), (0.715, 1.0)],
            },
        ],
    },
    "plate_chengdu_brocade": {
        "src": "assets/art/battle_plates/plate_chengdu_brocade.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "left_fg_lantern_rack",
                "mode": "solid",
                "base_v": 0.835,
                "peek": 0.70,
                "poly": [(0.348, 0.695), (0.388, 0.695), (0.384, 0.835), (0.352, 0.835)],
            },
            {
                "name": "right_fg_dye_vats",
                "mode": "solid",
                "base_v": 0.960,
                "peek": 0.75,
                "poly": [(0.550, 0.790), (0.665, 0.790), (0.665, 0.960), (0.550, 0.960)],
            },
            {
                "name": "bottom_left_roof",
                "mode": "solid",
                "base_v": 0.992,
                "peek": 0.85,
                "poly": [(0.0, 0.690), (0.145, 0.750), (0.175, 1.0), (0.0, 1.0)],
            },
            {
                "name": "bottom_right_roof_trees",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.820, 0.680), (1.0, 0.560), (1.0, 1.0), (0.815, 1.0)],
            },
        ],
    },
    "plate_chengdu_wuhou": {
        "src": "assets/art/battle_plates/plate_chengdu_wuhou.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "fg_left_lantern",
                "mode": "solid",
                "base_v": 0.985,
                "peek": 0.75,
                "poly": [(0.322, 0.822), (0.365, 0.822), (0.362, 0.985), (0.326, 0.985)],
            },
            {
                "name": "fg_right_lantern",
                "mode": "solid",
                "base_v": 0.985,
                "peek": 0.75,
                "poly": [(0.606, 0.822), (0.650, 0.822), (0.646, 0.985), (0.610, 0.985)],
            },
            {
                "name": "left_fg_cypress_edge",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.0, 0.680), (0.200, 0.700), (0.200, 1.0), (0.0, 1.0)],
            },
            {
                "name": "right_fg_cypress_edge",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.795, 0.680), (1.0, 0.680), (1.0, 1.0), (0.795, 1.0)],
            },
        ],
    },
    "plate_chengdu_caotang": {
        "src": "assets/art/battle_plates/plate_chengdu_caotang.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "left_fg_bamboo_blossom",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.0, 0.0), (0.140, 0.0), (0.140, 0.620), (0.215, 0.720), (0.215, 1.0), (0.0, 1.0)],
            },
            {
                "name": "fg_left_lantern",
                "mode": "solid",
                "base_v": 0.945,
                "peek": 0.75,
                "poly": [(0.365, 0.785), (0.410, 0.785), (0.402, 0.945), (0.372, 0.945)],
            },
            {
                "name": "fg_center_lantern",
                "mode": "solid",
                "base_v": 0.968,
                "peek": 0.75,
                "poly": [(0.514, 0.818), (0.556, 0.818), (0.548, 0.968), (0.520, 0.968)],
            },
            {
                "name": "fg_right_lantern",
                "mode": "solid",
                "base_v": 0.888,
                "peek": 0.75,
                "poly": [(0.600, 0.758), (0.642, 0.758), (0.635, 0.888), (0.606, 0.888)],
            },
        ],
    },
    "plate_chengdu_qingyang": {
        "src": "assets/art/battle_plates/plate_chengdu_qingyang.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "fg_left_lantern",
                "mode": "solid",
                "base_v": 0.905,
                "peek": 0.75,
                "poly": [(0.105, 0.695), (0.150, 0.695), (0.145, 0.905), (0.110, 0.905)],
            },
            {
                "name": "fg_right_lantern",
                "mode": "solid",
                "base_v": 0.905,
                "peek": 0.75,
                "poly": [(0.852, 0.695), (0.896, 0.695), (0.890, 0.905), (0.858, 0.905)],
            },
            {
                "name": "bottom_left_pine",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.0, 0.520), (0.100, 0.520), (0.100, 1.0), (0.0, 1.0)],
            },
            {
                "name": "bottom_right_pine",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.900, 0.520), (1.0, 0.520), (1.0, 1.0), (0.900, 1.0)],
            },
        ],
    },
    "plate_chengdu_xuetao": {
        "src": "assets/art/battle_plates/plate_chengdu_xuetao.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "left_bamboo_poetry_edge",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.0, 0.0), (0.130, 0.0), (0.135, 0.560), (0.285, 0.760), (0.285, 1.0), (0.0, 1.0)],
            },
            {
                "name": "fg_center_lanterns",
                "mode": "solid",
                "base_v": 0.960,
                "peek": 0.75,
                "poly": [(0.455, 0.785), (0.515, 0.785), (0.510, 0.960), (0.458, 0.960)],
            },
        ],
    },
    "plate_hangzhou_lotus_yard": {
        "src": "assets/art/battle_plates/plate_hangzhou_lotus_yard.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "bottom_left_lantern_eave",
                "mode": "solid",
                "base_v": 0.985,
                "peek": 0.75,
                "poly": [(0.0, 0.650), (0.088, 0.690), (0.088, 0.985), (0.0, 0.985)],
            },
            {
                "name": "bottom_right_pavilion_lantern",
                "mode": "solid",
                "base_v": 0.992,
                "peek": 0.80,
                "poly": [(0.862, 0.720), (1.0, 0.680), (1.0, 1.0), (0.862, 1.0)],
            },
        ],
    },
    "plate_hangzhou_autumn_moon": {
        "src": "assets/art/battle_plates/plate_hangzhou_autumn_moon.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "left_willow_canopy",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.0, 0.160), (0.145, 0.340), (0.130, 0.820), (0.160, 1.0), (0.0, 1.0)],
            },
            {
                "name": "bottom_right_lantern",
                "mode": "solid",
                "base_v": 0.988,
                "peek": 0.75,
                "poly": [(0.840, 0.785), (0.915, 0.785), (0.910, 0.988), (0.845, 0.988)],
            },
        ],
    },
    "plate_hangzhou_huagang": {
        "src": "assets/art/battle_plates/plate_hangzhou_huagang.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "left_maple_canopy",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.0, 0.0), (0.185, 0.0), (0.165, 0.560), (0.125, 0.960), (0.0, 1.0)],
            },
            {
                "name": "fg_center_lantern",
                "mode": "solid",
                "base_v": 0.935,
                "peek": 0.75,
                "poly": [(0.480, 0.790), (0.520, 0.790), (0.515, 0.935), (0.485, 0.935)],
            },
            {
                "name": "right_ginkgo_maple",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.815, 0.360), (1.0, 0.140), (1.0, 1.0), (0.780, 1.0)],
            },
        ],
    },
    "plate_hangzhou_leifeng": {
        "src": "assets/art/battle_plates/plate_hangzhou_leifeng.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "bottom_pine_branch",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.235, 0.805), (0.435, 0.835), (0.440, 1.0), (0.210, 1.0)],
            },
            {
                "name": "fg_center_censer",
                "mode": "solid",
                "base_v": 0.955,
                "peek": 0.75,
                "poly": [(0.468, 0.818), (0.514, 0.818), (0.510, 0.955), (0.472, 0.955)],
            },
            {
                "name": "bottom_right_maple_pine",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.715, 0.740), (1.0, 0.380), (1.0, 1.0), (0.700, 1.0)],
            },
        ],
    },
    "plate_hangzhou_three_pools": {
        "src": "assets/art/battle_plates/plate_hangzhou_three_pools.webp",
        "size": (688, 384),
        "props": [
            {
                "name": "fg_center_lantern",
                "mode": "solid",
                "base_v": 0.880,
                "peek": 0.75,
                "poly": [(0.478, 0.755), (0.520, 0.755), (0.516, 0.880), (0.482, 0.880)],
            },
            {
                "name": "bottom_left_pavilion",
                "mode": "solid",
                "base_v": 0.992,
                "peek": 0.80,
                "poly": [(0.0, 0.540), (0.140, 0.710), (0.145, 1.0), (0.0, 1.0)],
            },
            {
                "name": "bottom_right_pavilion_trees",
                "mode": "foliage",
                "base_v": 0.985,
                "peek": 0.45,
                "poly": [(0.840, 0.620), (1.0, 0.500), (1.0, 1.0), (0.835, 1.0)],
            },
        ],
    },
}


def bake_one(mask_id: str, spec: dict, preview_dir: Path | None) -> dict:
    src_path = ROOT / spec["src"]
    w, h = spec["size"]
    src_im = Image.open(src_path).convert("RGB").resize((w, h), Image.Resampling.LANCZOS)
    rgb = np.asarray(src_im, dtype=np.float32)

    uv_y, uv_x = np.mgrid[0:h, 0:w].astype(np.float32)
    uv_x = (uv_x + 0.5) / float(w)
    uv_y = (uv_y + 0.5) / float(h)

    final_r = np.zeros((h, w), dtype=np.float32)
    final_g = np.zeros((h, w), dtype=np.float32)
    final_b = np.zeros((h, w), dtype=np.float32)

    props_sorted = sorted(spec["props"], key=lambda p: float(p["base_v"]))
    for prop in props_sorted:
        poly_a = _rasterize_poly(w, h, prop["poly"])
        a = _matte_alpha(rgb, poly_a, prop["mode"], uv_x, uv_y)
        sel = a > 0.08
        final_r = np.maximum(final_r, a)
        final_g = np.where(sel, float(prop["base_v"]), final_g)
        final_b = np.where(sel, float(prop["peek"]), final_b)

    dilated_g = _dilate_nonzero_g(final_g, final_r > 0.08, radius_px=12)
    dilated_b = _dilate_nonzero_g(final_b, final_r > 0.08, radius_px=12)

    out_rgb = np.zeros((h, w, 3), dtype=np.uint8)
    out_rgb[:, :, 0] = np.clip(final_r * 255.0, 0.0, 255.0).astype(np.uint8)
    out_rgb[:, :, 1] = np.clip(dilated_g * 255.0, 0.0, 255.0).astype(np.uint8)
    out_rgb[:, :, 2] = np.clip(dilated_b * 255.0, 0.0, 255.0).astype(np.uint8)

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_DIR / f"{mask_id}_occ.webp"
    Image.fromarray(out_rgb, mode="RGB").save(out_path, "WEBP", lossless=True, method=6)

    if preview_dir is not None:
        preview_dir.mkdir(parents=True, exist_ok=True)
        tint = np.zeros((h, w, 3), dtype=np.float32)
        tint[:, :, 0] = 255.0 * (1.0 - dilated_g * 0.45)
        tint[:, :, 1] = 255.0 * dilated_g
        tint[:, :, 2] = 220.0 * (1.0 - final_b * 0.5)
        blend_k = (final_r * 0.65)[:, :, None]
        comp = rgb * (1.0 - blend_k) + tint * blend_k
        Image.fromarray(np.clip(comp, 0.0, 255.0).astype(np.uint8), mode="RGB").save(
            preview_dir / f"{mask_id}_preview.png", "PNG"
        )

    bcount = out_path.stat().st_size
    cov_pct = float(np.mean(final_r > 0.1) * 100.0)
    return {
        "file": out_path.relative_to(ROOT).as_posix(),
        "derived_from": spec["src"],
        "size": [w, h],
        "bytes": bcount,
        "coverage_pct": round(cov_pct, 2),
        "sha256": hashlib.sha256(out_path.read_bytes()).hexdigest(),
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--preview", default="", help="Optional directory to output tinted visual preview PNGs.")
    args = ap.parse_args()
    preview_dir = Path(args.preview) if args.preview else None

    manifest_items = {}
    total_bytes = 0
    for mask_id, spec in SPECS.items():
        info = bake_one(mask_id, spec, preview_dir)
        manifest_items[info["file"]] = info
        total_bytes += info["bytes"]
        print(f"Baked {info['file']} {info['size']} ({info['bytes']:,} B, cov={info['coverage_pct']}%)")

    manifest_path = OUT_DIR / "occluder_masks_source.json"
    manifest_path.write_text(
        json.dumps(
            {
                "purpose": "Compact lossless-WebP RGB foreground prop alpha (R), baseline UV Y (G), and silhouette peek (B) masks for Y-sort roaming and 3D dynamic occlusion.",
                "generator": "tools/bake_foreground_occluder_masks.py",
                "total_bytes": total_bytes,
                "masks": manifest_items,
            },
            indent=2,
            ensure_ascii=False,
        )
        + "\n",
        encoding="utf-8",
    )
    print(f"Total mask bytes: {total_bytes:,} ({total_bytes / 1024.0:.1f} KB)")


if __name__ == "__main__":
    main()
