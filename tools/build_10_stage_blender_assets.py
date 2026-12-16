#!/usr/bin/env python3
"""Headless Blender 5.3.0 Craft Builder for 10 Bespoke 3D HD-2D Wuxia Battle Stages.

Run via:
  blender --background --factory-startup --python tools/build_10_stage_blender_assets.py

Generates 10 multi-material glTF 2.0 binary (.glb) craft packages in `assets/art/battle_stages_3d/`:
  1. stage_pine_cliff.glb      (后山松崖 · 云海古碑台)
  2. stage_tingyu_rain.glb     (听雨回廊 · 烟雨青石庭)
  3. stage_bamboo_pavilion.glb (墨竹棋亭 · 翠篁石坪)
  4. stage_herb_valley.glb     (百草药圃 · 灵泉丹鼎坪)
  5. stage_market_street.glb   (山脚茶市 · 青石灯笼街)
  6. stage_chengdu_wanli.glb   (锦官万里桥 · 夜雨江岸)
  7. stage_hangzhou_westlake.glb (西湖断桥 · 烟柳荷塘)
  8. stage_wentian_altar.glb   (问天剑坛 · 断剑祭坪)
  9. stage_qingcheng_gate.glb  (青城剑阁 · 苍崖山门)
 10. stage_autumn_arena.glb    (金秋演武场 · 校场点将台)
"""

import hashlib
import json
import math
import random
from pathlib import Path

import bpy
import bmesh
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "assets" / "art" / "battle_stages_3d"


def gvec(gx: float, gy: float, gz: float) -> Vector:
    """Convert Godot Y-up (X right, Y up, Z forward) -> Blender Z-up for export_yup=True."""
    return Vector((gx, -gz, gy))


def rvec(lx: float, ly: float, lz: float, ox: float = 0.0, oy: float = 0.0, oz: float = 0.0, yaw: float = 0.0) -> Vector:
    c, s = math.cos(yaw), math.sin(yaw)
    rx = lx * c - lz * s + ox
    rz = lx * s + lz * c + oz
    return gvec(rx, ly + oy, rz)


def clear_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_mat(name: str, rgba: tuple[float, float, float, float], rough: float = 0.6, metal: float = 0.0) -> bpy.types.Material:
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf is not None:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Roughness"].default_value = rough
        bsdf.inputs["Metallic"].default_value = metal
    return mat


def make_shared_palette() -> dict[str, bpy.types.Material]:
    return {
        "floor": make_mat("Mat_StageFloor", (0.52, 0.54, 0.52, 1.0), 0.72, 0.0),
        "trim": make_mat("Mat_StoneTrim", (0.58, 0.59, 0.55, 1.0), 0.62, 0.0),
        "granite": make_mat("Mat_CarvedGranite", (0.50, 0.52, 0.49, 1.0), 0.58, 0.0),
        "celadon": make_mat("Mat_CeladonRoof", (0.18, 0.48, 0.45, 1.0), 0.28, 0.05),
        "slate_roof": make_mat("Mat_SlateRoof", (0.19, 0.24, 0.30, 1.0), 0.32, 0.05),
        "pan_tile": make_mat("Mat_DarkPanTile", (0.14, 0.22, 0.25, 1.0), 0.42, 0.0),
        "lacquer": make_mat("Mat_LacquerWood", (0.31, 0.14, 0.10, 1.0), 0.42, 0.02),
        "timber": make_mat("Mat_WarmTimber", (0.44, 0.29, 0.18, 1.0), 0.64, 0.0),
        "plaster": make_mat("Mat_PlasterWall", (0.82, 0.79, 0.72, 1.0), 0.84, 0.0),
        "gilt": make_mat("Mat_GiltBronze", (0.80, 0.62, 0.31, 1.0), 0.34, 0.55),
        "bronze": make_mat("Mat_DarkBronze", (0.26, 0.29, 0.25, 1.0), 0.44, 0.45),
        "iron": make_mat("Mat_WroughtIron", (0.18, 0.19, 0.21, 1.0), 0.48, 0.60),
        "window": make_mat("Mat_WindowPaper", (0.94, 0.82, 0.58, 1.0), 0.65, 0.0),
        "silk": make_mat("Mat_LanternSilk", (0.95, 0.44, 0.26, 1.0), 0.55, 0.0),
        "crimson": make_mat("Mat_CrimsonBanner", (0.68, 0.15, 0.13, 1.0), 0.68, 0.0),
        "banner_atlas": make_mat("Mat_BannerAtlas", (0.86, 0.74, 0.52, 1.0), 0.65, 0.0),
        "ember": make_mat("Mat_EmberGlow", (0.98, 0.48, 0.16, 1.0), 0.30, 0.0),
        "bamboo": make_mat("Mat_BambooCulm", (0.29, 0.50, 0.27, 1.0), 0.45, 0.0),
        "bamboo_leaf": make_mat("Mat_BambooLeaf", (0.25, 0.46, 0.24, 1.0), 0.62, 0.0),
        "bark": make_mat("Mat_Bark", (0.28, 0.21, 0.16, 1.0), 0.88, 0.0),
        "boulder": make_mat("Mat_MossBoulder", (0.42, 0.46, 0.42, 1.0), 0.78, 0.0),
        "peak": make_mat("Mat_DistantPeak", (0.28, 0.38, 0.40, 1.0), 0.85, 0.0),
        "water": make_mat("Mat_WaterSurface", (0.12, 0.34, 0.35, 0.90), 0.12, 0.15),
        "cloud": make_mat("Mat_CloudSea", (0.88, 0.92, 0.94, 0.85), 0.90, 0.0),
        "lotus_pad": make_mat("Mat_LotusPad", (0.19, 0.44, 0.30, 1.0), 0.58, 0.0),
        "lotus_petal": make_mat("Mat_LotusPetal", (0.94, 0.64, 0.72, 1.0), 0.46, 0.0),
        "soil": make_mat("Mat_RichSoil", (0.26, 0.22, 0.17, 1.0), 0.92, 0.0),
        "turf": make_mat("Mat_OuterTurf", (0.24, 0.31, 0.22, 1.0), 0.90, 0.0),
        "abyss": make_mat("Mat_AbyssMist", (0.20, 0.28, 0.34, 1.0), 0.92, 0.0),
    }


class MeshAccumulator:
    """Fast multi-material Blender bmesh builder with UVs, vertex colors, and smooth groups."""

    def __init__(self, name: str, mats_dict: dict[str, bpy.types.Material], mat_keys: list[str]) -> None:
        self.name = name
        self.mats_dict = mats_dict
        self.mat_keys: list[str] = []
        self.materials: list[bpy.types.Material] = []
        self.mat_map: dict[str, int] = {}
        for k in mat_keys:
            self.idx(k)
        self.bm = bmesh.new()
        self.uv_layer = self.bm.loops.layers.uv.new("UVMap")
        self.col_layer = self.bm.loops.layers.color.new("Col")

    def idx(self, key: str) -> int:
        if key not in self.mat_map:
            self.mat_map[key] = len(self.mat_keys)
            self.mat_keys.append(key)
            self.materials.append(self.mats_dict[key])
        return self.mat_map[key]

    def add_quad(
        self,
        p0: Vector,
        p1: Vector,
        p2: Vector,
        p3: Vector,
        uvs: list[tuple[float, float]],
        mat_key: str,
        col: tuple[float, float, float, float] = (1.0, 1.0, 1.0, 1.0),
        cols: list[tuple[float, float, float, float]] | None = None,
        smooth: bool = False,
    ) -> None:
        verts = [self.bm.verts.new(p) for p in (p0, p1, p2, p3)]
        try:
            f = self.bm.faces.new(verts)
        except ValueError:
            return
        f.material_index = self.idx(mat_key)
        f.smooth = smooth
        for i, loop in enumerate(f.loops):
            loop[self.uv_layer].uv = uvs[i]
            loop[self.col_layer] = cols[i] if cols is not None else col

    def add_tri(
        self,
        p0: Vector,
        p1: Vector,
        p2: Vector,
        uvs: list[tuple[float, float]],
        mat_key: str,
        col: tuple[float, float, float, float] = (1.0, 1.0, 1.0, 1.0),
        smooth: bool = False,
    ) -> None:
        verts = [self.bm.verts.new(p) for p in (p0, p1, p2)]
        try:
            f = self.bm.faces.new(verts)
        except ValueError:
            return
        f.material_index = self.idx(mat_key)
        f.smooth = smooth
        for i, loop in enumerate(f.loops):
            loop[self.uv_layer].uv = uvs[i]
            loop[self.col_layer] = col

    def add_beveled_box(
        self,
        cx: float,
        cy: float,
        cz: float,
        sx: float,
        sy: float,
        sz: float,
        mat_key: str,
        bevel: float = 0.015,
        uv_scale: float = 0.55,
        col: tuple[float, float, float, float] = (1.0, 1.0, 1.0, 1.0),
        yaw: float = 0.0,
        tilt_x: float = 0.0,
        tilt_z: float = 0.0,
    ) -> None:
        hx, hy, hz = sx * 0.5, sy * 0.5, sz * 0.5
        bv = min(bevel, hx * 0.35, hz * 0.35, hy * 0.8)
        cy_rot, sy_rot = math.cos(yaw), math.sin(yaw)

        def pt(lx: float, ly: float, lz: float) -> Vector:
            yy = ly + lx * tilt_x + lz * tilt_z
            rx = lx * cy_rot - lz * sy_rot + cx
            rz = lx * sy_rot + lz * cy_rot + cz
            return gvec(rx, cy + yy, rz)

        def uv_top(lx: float, lz: float) -> tuple[float, float]:
            return ((cx + lx) * uv_scale, (cz + lz) * uv_scale)

        t0 = pt(-hx + bv, hy, -hz + bv)
        t1 = pt(-hx + bv, hy, hz - bv)
        t2 = pt(hx - bv, hy, hz - bv)
        t3 = pt(hx - bv, hy, -hz + bv)
        self.add_quad(t0, t1, t2, t3, [uv_top(-hx + bv, -hz + bv), uv_top(-hx + bv, hz - bv), uv_top(hx - bv, hz - bv), uv_top(hx - bv, -hz + bv)], mat_key, col=col)

        m0 = pt(-hx, hy - bv * 0.65, -hz)
        m1 = pt(-hx, hy - bv * 0.65, hz)
        m2 = pt(hx, hy - bv * 0.65, hz)
        m3 = pt(hx, hy - bv * 0.65, -hz)
        b0 = pt(-hx, -hy, -hz)
        b1 = pt(-hx, -hy, hz)
        b2 = pt(hx, -hy, hz)
        b3 = pt(hx, -hy, -hz)
        edge_col = (col[0] * 0.90, col[1] * 0.90, col[2] * 0.88, col[3])
        dark_col = (col[0] * 0.72, col[1] * 0.72, col[2] * 0.70, col[3])
        for (a0, a1, c0, c1) in [(t0, t3, m0, m3), (t1, t0, m1, m0), (t2, t1, m2, m1), (t3, t2, m3, m2)]:
            self.add_quad(a0, c0, c1, a1, [(0, 0), (0, 0.1), (0.5, 0.1), (0.5, 0)], mat_key, col=edge_col)
        for (c0, c1, d0, d1) in [(m0, m3, b0, b3), (m1, m0, b1, b0), (m2, m1, b2, b1), (m3, m2, b3, b2)]:
            self.add_quad(c0, d0, d1, c1, [(0, 0.1), (0, 0.4), (0.5, 0.4), (0.5, 0.1)], mat_key, col=dark_col)
        # Bottom face for floating/arched pieces
        self.add_quad(b3, b2, b1, b0, [(0, 0), (1, 0), (1, 1), (0, 1)], mat_key, col=dark_col)

    def add_cylinder_y(
        self,
        cx: float,
        y0: float,
        y1: float,
        cz: float,
        r_bot: float,
        r_top: float,
        segs: int,
        mat_key: str,
        col: tuple[float, float, float, float] = (1.0, 1.0, 1.0, 1.0),
        cap_top: bool = True,
        cap_bot: bool = False,
        smooth: bool = True,
    ) -> None:
        ring0, ring1 = [], []
        for s in range(segs):
            ang = 2.0 * math.pi * s / float(segs)
            ca, sa = math.cos(ang), math.sin(ang)
            ring0.append(gvec(cx + ca * r_bot, y0, cz + sa * r_bot))
            ring1.append(gvec(cx + ca * r_top, y1, cz + sa * r_top))
        for s in range(segs):
            sn = (s + 1) % segs
            u0, u1 = s / float(segs), (s + 1) / float(segs)
            self.add_quad(ring0[s], ring1[s], ring1[sn], ring0[sn], [(u0, 0), (u0, 1), (u1, 1), (u1, 0)], mat_key, col=col, smooth=smooth)
        if cap_top and r_top > 0.002:
            top_c = gvec(cx, y1, cz)
            for s in range(segs):
                sn = (s + 1) % segs
                self.add_tri(top_c, ring1[sn], ring1[s], [(0.5, 0.5), (1, 0), (0, 0)], mat_key, col=col)
        if cap_bot and r_bot > 0.002:
            bot_c = gvec(cx, y0, cz)
            for s in range(segs):
                sn = (s + 1) % segs
                self.add_tri(bot_c, ring0[s], ring0[sn], [(0.5, 0.5), (0, 0), (1, 0)], mat_key, col=col)

    def finish(self, out_path: Path) -> None:
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces)
        mesh = bpy.data.meshes.new(self.name)
        self.bm.to_mesh(mesh)
        self.bm.free()
        for m in self.materials:
            mesh.materials.append(m)
        obj = bpy.data.objects.new(self.name, mesh)
        bpy.context.collection.objects.link(obj)
        bpy.ops.export_scene.gltf(
            filepath=str(out_path),
            export_format="GLB",
            export_yup=True,
            export_texcoords=True,
            export_normals=True,
            export_tangents=True,
            export_vertex_color="MATERIAL",
            export_all_vertex_colors=True,
            export_materials="EXPORT",
        )


# ==============================================================================
# Reusable Song/Wuxia Architectural & Landscape Builders
# ==============================================================================
def build_courtyard_ashlar_deck(
    acc: MeshAccumulator,
    x_min: float,
    x_max: float,
    z_min: float,
    z_max: float,
    seed: int = 100,
    floor_key: str = "floor",
    trim_key: str = "trim",
    y_top: float = 0.0,
    uv_scale: float = 0.36,
) -> None:
    """Chamfered Song stone ashlar deck at exact y_top=0.0 with varied stone rows & border curb."""
    rng = random.Random(seed)
    # Border coping curbs around perimeter
    curb_w = 0.30
    w = x_max - x_min
    d = z_max - z_min
    acc.add_beveled_box((x_min + x_max) * 0.5, y_top - 0.14, z_min - curb_w * 0.45, w + curb_w * 2.0, 0.28, curb_w, trim_key, bevel=0.022, uv_scale=uv_scale)
    acc.add_beveled_box((x_min + x_max) * 0.5, y_top - 0.14, z_max + curb_w * 0.45, w + curb_w * 2.0, 0.28, curb_w, trim_key, bevel=0.022, uv_scale=uv_scale)
    acc.add_beveled_box(x_min - curb_w * 0.45, y_top - 0.14, (z_min + z_max) * 0.5, curb_w, 0.28, d, trim_key, bevel=0.022, uv_scale=uv_scale)
    acc.add_beveled_box(x_max + curb_w * 0.45, y_top - 0.14, (z_min + z_max) * 0.5, curb_w, 0.28, d, trim_key, bevel=0.022, uv_scale=uv_scale)
    # Recessed mortar sub-base
    acc.add_beveled_box((x_min + x_max) * 0.5, y_top - 0.16, (z_min + z_max) * 0.5, w + 0.05, 0.26, d + 0.05, "granite", bevel=0.01)

    rows = max(4, round(d / 0.92))
    rz_step = d / float(rows)
    for r in range(rows):
        cz = z_min + (r + 0.5) * rz_step
        cols = max(5, round(w / 1.18)) + (r % 2)
        rx_step = w / float(cols)
        for c in range(cols):
            cx = x_min + (c + 0.5) * rx_step
            tint = rng.uniform(0.91, 1.05)
            h_jitter = rng.uniform(-0.004, 0.004)
            acc.add_beveled_box(
                cx,
                y_top - 0.03 + h_jitter,
                cz,
                rx_step - 0.022,
                0.06,
                rz_step - 0.022,
                floor_key,
                bevel=0.012,
                uv_scale=uv_scale,
                col=(tint, tint * 0.99, tint * 0.97, 1.0),
            )


def build_glazed_roof(
    acc: MeshAccumulator,
    ox: float,
    oy: float,
    oz: float,
    width: float,
    span: float,
    drop: float,
    roof_key: str = "celadon",
    yaw: float = 0.0,
    both_sides: bool = True,
    eave_drip: bool = True,
) -> None:
    """True 3D Song curved barrel-tile roof (筒瓦垄 + 板瓦沟 + 飞檐翘角 + 望板 + 飞椽 + 正脊)."""
    rng = random.Random(round(width * 100 + ox * 10))
    cols = max(8, min(32, round(width / 0.25)))
    pitch = width / float(cols)
    courses = max(3, min(6, round(span / 0.34)))

    def rp(x: float, t: float, side: float) -> Vector:
        sag = drop * (0.72 * t + 0.28 * (t ** 1.85))
        corner_r = abs(2.0 * x / max(0.3, width))
        lift = min(span * 0.19, 0.22) * (corner_r ** 3.0) * (t ** 1.5)
        fz = 0.04 * (corner_r ** 2.8) * (t ** 1.4)
        return rvec(x, -sag + lift, side * (t * span + fz), ox, oy, oz, yaw)

    sides = (-1.0, 1.0) if both_sides else (1.0,)
    for side in sides:
        # Solid wooden sheathing under-deck (no shadow leaks)
        segs = max(6, cols // 3)
        for sd in range(segs):
            xa = -width * 0.5 + width * (sd / float(segs))
            xb = -width * 0.5 + width * ((sd + 1) / float(segs))
            t00 = rp(xa, 0.0, side) - Vector((0, 0, 0.028))
            t01 = rp(xa, 0.99, side) - Vector((0, 0, 0.028))
            t11 = rp(xb, 0.99, side) - Vector((0, 0, 0.028))
            t10 = rp(xb, 0.0, side) - Vector((0, 0, 0.028))
            b00, b01, b11, b10 = [v - Vector((0, 0, 0.03)) for v in (t00, t01, t11, t10)]
            if side > 0:
                acc.add_quad(t00, t01, t11, t10, [(0, 0), (0, 1), (1, 1), (1, 0)], "lacquer")
                acc.add_quad(b10, b11, b01, b00, [(0, 0), (0, 1), (1, 1), (1, 0)], "lacquer")
            else:
                acc.add_quad(t10, t11, t01, t00, [(0, 0), (0, 1), (1, 1), (1, 0)], "lacquer")
                acc.add_quad(b00, b01, b11, b10, [(0, 0), (0, 1), (1, 1), (1, 0)], "lacquer")

        # Concave pan-tile valleys + triangular eave drip-tips
        for c_i in range(cols):
            xl = -width * 0.5 + c_i * pitch
            xr = xl + pitch
            xm = (xl + xr) * 0.5
            for r_i in range(courses):
                t0 = r_i / float(courses)
                t1 = (r_i + 1) / float(courses) + 0.02
                tl = rp(xl, t0, side) + Vector((0, 0, 0.012))
                tm = rp(xm, t0, side)
                tr = rp(xr, t0, side) + Vector((0, 0, 0.012))
                bl = rp(xl, t1, side) + Vector((0, 0, 0.018))
                bm = rp(xm, t1, side) + Vector((0, 0, 0.005))
                br = rp(xr, t1, side) + Vector((0, 0, 0.018))
                if side > 0:
                    acc.add_quad(tl, bl, bm, tm, [(0, 0), (0, 1), (0.5, 1), (0.5, 0)], "pan_tile", smooth=True)
                    acc.add_quad(tm, bm, br, tr, [(0.5, 0), (0.5, 1), (1, 1), (1, 0)], "pan_tile", smooth=True)
                else:
                    acc.add_quad(tm, bm, bl, tl, [(0, 0), (0, 1), (0.5, 1), (0.5, 0)], "pan_tile", smooth=True)
                    acc.add_quad(tr, br, bm, tm, [(0.5, 0), (0.5, 1), (1, 1), (1, 0)], "pan_tile", smooth=True)
            if eave_drip:
                dl = rp(xl + pitch * 0.16, 1.01, side) + Vector((0, 0, 0.012))
                dr = rp(xr - pitch * 0.16, 1.01, side) + Vector((0, 0, 0.012))
                dtip = rp(xm, 1.04, side) - Vector((0, 0, 0.052))
                if side > 0:
                    acc.add_tri(dl, dtip, dr, [(0.2, 0.2), (0.5, 0.9), (0.8, 0.2)], roof_key)
                else:
                    acc.add_tri(dr, dtip, dl, [(0.2, 0.2), (0.5, 0.9), (0.8, 0.2)], roof_key)

        # Semi-cylindrical barrel tiles (筒瓦垄) + round lotus eave cap (瓦当)
        arc_steps = 4
        br_r, br_h = 0.052, 0.060
        for c_i in range(cols + 1):
            bx = -width * 0.5 + c_i * pitch
            seed_c = rng.uniform(0.92, 1.04)
            for r_i in range(courses):
                t_hi = r_i / float(courses)
                t_lo = (r_i + 1) / float(courses) + 0.024
                phi_base = rp(bx, t_hi, side)
                plo_base = rp(bx, t_lo, side)
                for a_s in range(arc_steps):
                    ang0 = math.pi * (1.0 - a_s / float(arc_steps))
                    ang1 = math.pi * (1.0 - (a_s + 1) / float(arc_steps))
                    ox0, oy0 = math.cos(ang0) * br_r, math.sin(ang0) * br_h
                    ox1, oy1 = math.cos(ang1) * br_r, math.sin(ang1) * br_h
                    dx0, dz0 = ox0 * math.cos(yaw), ox0 * math.sin(yaw)
                    dx1, dz1 = ox1 * math.cos(yaw), ox1 * math.sin(yaw)
                    q0 = phi_base + Vector((dx0, -dz0, 0.008 + oy0))
                    q1 = plo_base + Vector((dx0, -dz0, 0.022 + oy0))
                    q2 = plo_base + Vector((dx1, -dz1, 0.022 + oy1))
                    q3 = phi_base + Vector((dx1, -dz1, 0.008 + oy1))
                    u0, u1 = a_s / float(arc_steps), (a_s + 1) / float(arc_steps)
                    col_b = (seed_c, seed_c * 1.02, seed_c * 1.01, 1.0)
                    if side > 0:
                        acc.add_quad(q0, q1, q2, q3, [(u0, 0), (u0, 1), (u1, 1), (u1, 0)], roof_key, col=col_b, smooth=True)
                    else:
                        acc.add_quad(q3, q2, q1, q0, [(u0, 0), (u0, 1), (u1, 1), (u1, 0)], roof_key, col=col_b, smooth=True)
            # Round eave Wudang cap
            pe = rp(bx, 1.02, side)
            pe_l = rp(bx - br_r * 0.9, 1.02, side)
            pe_r = rp(bx + br_r * 0.9, 1.02, side)
            pe_t = pe + Vector((0, 0, br_h * 1.15))
            if side > 0:
                acc.add_tri(pe_l, pe_r, pe_t, [(0, 0), (1, 0), (0.5, 1)], "gilt")
            else:
                acc.add_tri(pe_r, pe_l, pe_t, [(0, 0), (1, 0), (0.5, 1)], "gilt")

    # Main Ridge Beam (正脊) + Upturned Chiwen End Finials (鸱吻)
    acc.add_beveled_box(ox, oy + 0.055, oz, width + 0.16, 0.11, 0.15, roof_key, bevel=0.022, yaw=yaw)
    acc.add_beveled_box(ox, oy + 0.13, oz, width + 0.06, 0.055, 0.08, "gilt", bevel=0.012, yaw=yaw)
    for end_s in (-1.0, 1.0):
        ex = end_s * (width * 0.5 + 0.05)
        p_f = rvec(ex, 0.22, 0.0, ox, oy, oz, yaw)
        acc.add_beveled_box(p_f.x, p_f.z, -p_f.y, 0.14, 0.26, 0.14, "gilt", bevel=0.025, yaw=yaw)


def build_octagonal_pavilion_roof(acc: MeshAccumulator, cx: float, cy: float, cz: float, radius: float, height: float, roof_key: str = "celadon") -> None:
    """Eight-sided Song flying-eave octagonal pavilion roof with lotus finial (八角攒尖亭顶)."""
    sides = 8
    apex = gvec(cx, cy + height, cz)
    # Finial gourd spire (宝顶)
    acc.add_cylinder_y(cx, cy + height - 0.05, cy + height + 0.26, cz, 0.14, 0.06, 8, "gilt")
    acc.add_cylinder_y(cx, cy + height + 0.24, cy + height + 0.44, cz, 0.09, 0.015, 8, "gilt")
    rings = 5
    for s in range(sides):
        a0 = 2.0 * math.pi * s / float(sides) + math.pi / 8.0
        a1 = 2.0 * math.pi * (s + 1) / float(sides) + math.pi / 8.0
        am = (a0 + a1) * 0.5
        for r_i in range(rings):
            t0, t1 = r_i / float(rings), (r_i + 1) / float(rings)
            rad0 = radius * t0
            rad1 = radius * t1
            # Concave sweeping curve + corner upturned flare!
            y0 = cy + height * (1.0 - t0 * 0.85 - 0.15 * (t0 ** 2.0)) + 0.12 * (t0 ** 3.2)
            y1 = cy + height * (1.0 - t1 * 0.85 - 0.15 * (t1 ** 2.0)) + 0.12 * (t1 ** 3.2)
            p00 = gvec(cx + math.cos(a0) * rad0, y0, cz + math.sin(a0) * rad0)
            p01 = gvec(cx + math.cos(a0) * rad1, y1, cz + math.sin(a0) * rad1)
            p11 = gvec(cx + math.cos(a1) * rad1, y1, cz + math.sin(a1) * rad1)
            p10 = gvec(cx + math.cos(a1) * rad0, y0, cz + math.sin(a1) * rad0)
            acc.add_quad(p00, p01, p11, p10, [(0, t0), (0, t1), (1, t1), (1, t0)], roof_key, smooth=True)
            # Underside wooden sheathing
            off = Vector((0, 0, -0.05))
            acc.add_quad(p10 + off, p11 + off, p01 + off, p00 + off, [(0, t0), (0, t1), (1, t1), (1, 0)], "lacquer")
        # Raised hip ridge rib along corner a0
        for r_i in range(rings):
            t0, t1 = r_i / float(rings), (r_i + 1) / float(rings)
            y0 = cy + height * (1.0 - t0 * 0.85 - 0.15 * (t0 ** 2.0)) + 0.14 * (t0 ** 3.2) + 0.03
            y1 = cy + height * (1.0 - t1 * 0.85 - 0.15 * (t1 ** 2.0)) + 0.14 * (t1 ** 3.2) + 0.03
            r0, r1 = radius * t0, radius * t1
            dx, dz = -math.sin(a0) * 0.04, math.cos(a0) * 0.04
            q0 = gvec(cx + math.cos(a0) * r0 - dx, y0, cz + math.sin(a0) * r0 - dz)
            q1 = gvec(cx + math.cos(a0) * r1 - dx, y1, cz + math.sin(a0) * r1 - dz)
            q2 = gvec(cx + math.cos(a0) * r1 + dx, y1, cz + math.sin(a0) * r1 + dz)
            q3 = gvec(cx + math.cos(a0) * r0 + dx, y0, cz + math.sin(a0) * r0 + dz)
            acc.add_quad(q0, q1, q2, q3, [(0, t0), (0, t1), (1, t1), (1, t0)], "gilt" if r_i == rings - 1 else "pan_tile")


def build_column(acc: MeshAccumulator, x: float, y_base: float, z: float, height: float, wood_key: str = "lacquer") -> None:
    acc.add_beveled_box(x, y_base + 0.07, z, 0.34, 0.14, 0.34, "granite", bevel=0.022)
    acc.add_cylinder_y(x, y_base + 0.13, y_base + 0.21, z, 0.14, 0.11, 10, "granite")
    acc.add_cylinder_y(x, y_base + 0.20, y_base + height, z, 0.105, 0.092, 10, wood_key)
    acc.add_beveled_box(x, y_base + height + 0.05, z, 0.28, 0.10, 0.28, wood_key, bevel=0.014)


def build_balustrade_span(acc: MeshAccumulator, cx: float, cy: float, cz: float, length: float, posts: int = 4, yaw: float = 0.0, mat_key: str = "granite", height: float = 0.56) -> None:
    acc.add_beveled_box(cx, cy + 0.08, cz, length, 0.16, 0.18, mat_key, bevel=0.015, yaw=yaw)
    acc.add_beveled_box(cx, cy + height - 0.06, cz, length, 0.10, 0.14, mat_key, bevel=0.018, yaw=yaw)
    acc.add_beveled_box(cx, cy + height * 0.48, cz, length - 0.14, 0.22, 0.07, mat_key, bevel=0.01, yaw=yaw)
    for i in range(posts):
        lx = -length * 0.5 + length * (i / float(max(1, posts - 1)))
        pw = rvec(lx, cy, 0.0, cx, 0.0, cz, yaw)
        px, pz = pw.x, -pw.y
        acc.add_beveled_box(px, cy + height * 0.56, pz, 0.18, height * 1.12, 0.18, mat_key, bevel=0.016, yaw=yaw)
        acc.add_cylinder_y(px, cy + height * 1.10, cy + height * 1.24, pz, 0.085, 0.045, 8, mat_key)


def build_bronze_brazier(acc: MeshAccumulator, x: float, y_base: float, z: float, scale: float = 1.0) -> None:
    s = scale
    acc.add_beveled_box(x, y_base + 0.07 * s, z, 0.62 * s, 0.14 * s, 0.62 * s, "granite", bevel=0.02)
    for leg in range(3):
        a = 2.0 * math.pi * leg / 3.0 + 0.3
        acc.add_cylinder_y(x + math.cos(a) * 0.20 * s, y_base + 0.12 * s, y_base + 0.36 * s, z + math.sin(a) * 0.20 * s, 0.06 * s, 0.05 * s, 6, "bronze")
    acc.add_cylinder_y(x, y_base + 0.32 * s, y_base + 0.58 * s, z, 0.24 * s, 0.34 * s, 10, "bronze")
    acc.add_cylinder_y(x, y_base + 0.56 * s, y_base + 0.62 * s, z, 0.36 * s, 0.32 * s, 10, "gilt")
    acc.add_cylinder_y(x, y_base + 0.52 * s, y_base + 0.59 * s, z, 0.24 * s, 0.12 * s, 8, "ember")


def build_boulder_cluster(acc: MeshAccumulator, cx: float, cy: float, cz: float, rx: float, ry: float, rz: float, seed: int, mat_key: str = "boulder") -> None:
    rng = random.Random(seed)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    offsets = [(rng.uniform(0, 10), rng.uniform(0, 10), rng.uniform(0, 10)) for _ in range(3)]
    # Copy displaced icosphere faces into accumulator
    pts = []
    for v in bm.verts:
        px, py, pz = v.co.x, v.co.y, v.co.z
        d = (
            math.sin(px * 3.1 + offsets[0][0]) * math.cos(pz * 2.8 + offsets[0][1]) * 0.18
            + math.sin(py * 5.2 + offsets[1][0]) * math.cos(px * 4.4 + offsets[1][2]) * 0.10
        )
        wy = py * ry * (1.0 + d)
        if py < -0.25:
            wy *= 0.48
        v.co = gvec(cx + px * rx * (1.0 + d), cy + max(-ry * 0.2, wy + ry * 0.38), cz + pz * rz * (1.0 + d))
        pts.append((px, py, pz))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        vs = [v.co.copy() for v in f.verts]
        if len(vs) == 3:
            acc.add_tri(vs[0], vs[1], vs[2], [(0.1, 0.1), (0.9, 0.1), (0.5, 0.9)], mat_key, smooth=True)
    bm.free()


def build_distant_peaks_ring(acc: MeshAccumulator, seed: int, peak_count: int = 12, radius_min: float = 13.5, radius_max: float = 20.0, height_range: tuple[float, float] = (3.4, 7.6), mat_key: str = "peak") -> None:
    """Surrounding Shu/Jiangnan silhouette peaks outside [-11,11] for 360° orbital camera views."""
    rng = random.Random(seed)
    for i in range(peak_count):
        # Concentrate behind North/West/East shoulders, keep South slightly lower so horizon stays clear
        ang = -math.pi + 2.0 * math.pi * (i / float(peak_count)) + rng.uniform(-0.14, 0.14)
        rad = rng.uniform(radius_min, radius_max)
        px = math.cos(ang) * rad
        pz = math.sin(ang) * rad * 0.78 - 2.2
        h = rng.uniform(*height_range) * (0.62 if pz > 4.0 else 1.0)
        rw = rng.uniform(3.0, 4.8)
        rd = rng.uniform(2.6, 4.0)
        acc.add_cylinder_y(px, -1.6, h - 1.6, pz, rw, rng.uniform(0.18, 0.55), 7, mat_key, col=(0.82, 0.90, 0.94, 1.0))
        acc.add_cylinder_y(px + rw * 0.45, -1.6, h * 0.65 - 1.6, pz + 0.8, rw * 0.68, 0.24, 6, mat_key, col=(0.74, 0.82, 0.88, 1.0))


def build_outer_horizon_skirt(acc: MeshAccumulator, mat_key: str = "turf", y_level: float = -0.32) -> None:
    """Continuous outer garden / misty canyon ground skirt [-26..26] so no empty cyan void appears behind landmarks."""
    acc.add_quad(
        gvec(-26.0, y_level, -24.0),
        gvec(-26.0, y_level, 24.0),
        gvec(26.0, y_level, 24.0),
        gvec(26.0, y_level, -24.0),
        [(0, 0), (0, 6), (6, 6), (6, 0)],
        mat_key,
    )


def build_banner_card(acc: MeshAccumulator, x: float, y_top: float, z: float, w: float, h: float, quad_idx: int, yaw: float = 0.0, wave_amp: float = 0.04) -> None:
    """Subdivided 2-sided calligraphy cloth banner UV-mapped cleanly to one quadrant of atlas_banners.webp."""
    col_q = quad_idx % 2
    row_q = quad_idx // 2
    u0, u1 = col_q * 0.5 + 0.012, (col_q + 1) * 0.5 - 0.012
    # In Blender UV space (bottom-left origin), top row is v in [0.51..0.99], bottom row is [0.01..0.49]
    bv_top = 0.988 if row_q == 0 else 0.488
    bv_bot = 0.512 if row_q == 0 else 0.012
    segs = 6
    for s in range(segs):
        t0, t1 = s / float(segs), (s + 1) / float(segs)
        y0 = y_top - t0 * h
        y1 = y_top - t1 * h
        z0 = math.sin(t0 * math.pi * 1.5) * wave_amp
        z1 = math.sin(t1 * math.pi * 1.5) * wave_amp
        p00 = rvec(-w * 0.5, y0, z0, x, 0.0, z, yaw)
        p01 = rvec(w * 0.5, y0, z0, x, 0.0, z, yaw)
        p11 = rvec(w * 0.5, y1, z1, x, 0.0, z, yaw)
        p10 = rvec(-w * 0.5, y1, z1, x, 0.0, z, yaw)
        v0 = bv_top * (1.0 - t0) + bv_bot * t0
        v1 = bv_top * (1.0 - t1) + bv_bot * t1
        acc.add_quad(p00, p10, p11, p01, [(u0, v0), (u0, v1), (u1, v1), (u1, v0)], "banner_atlas", smooth=True)
        acc.add_quad(p01, p11, p10, p00, [(u1, v0), (u1, v1), (u0, v1), (u0, v0)], "banner_atlas", smooth=True)


# ==============================================================================
# The 10 Bespoke Stage Exporters
# ==============================================================================
def export_stage_pine_cliff(mats: dict[str, bpy.types.Material]) -> str:
    acc = MeshAccumulator("Stage_PineCliff", mats, ["floor", "trim", "granite", "iron", "bronze", "ember", "boulder", "peak", "cloud"])
    build_courtyard_ashlar_deck(acc, -5.0, 5.0, -3.3, 3.3, seed=101)
    # Steep overhanging stone cliff base below terrace
    acc.add_beveled_box(0.0, -1.05, 0.0, 10.6, 1.85, 7.2, "granite", bevel=0.14)
    for cx, cz, rx, ry, rz in [(-4.8, -3.4, 1.4, 1.6, 1.2), (4.9, -3.2, 1.5, 1.7, 1.3), (-5.3, 1.8, 1.2, 1.4, 1.3), (5.2, 2.0, 1.3, 1.3, 1.2)]:
        build_boulder_cluster(acc, cx, -0.8, cz, rx, ry, rz, seed=int(abs(cx * 31 + cz * 17)))
    # Carved Ancient Sword-Scar Stele (古剑残碑) centered on North edge
    acc.add_beveled_box(0.0, 0.22, -4.15, 2.5, 0.44, 1.3, "trim", bevel=0.04)
    acc.add_beveled_box(0.0, 0.54, -4.15, 1.25, 0.26, 0.68, "granite", bevel=0.04)
    acc.add_beveled_box(0.0, 1.65, -4.18, 0.94, 2.05, 0.26, "granite", bevel=0.04)
    acc.add_beveled_box(0.0, 2.74, -4.18, 1.12, 0.28, 0.34, "trim", bevel=0.06)
    build_bronze_brazier(acc, 0.0, 0.44, -3.65, scale=0.82)
    # Stone-post iron-chain cliffside railings along North flanks + West/East edges
    for rx in (-3.25, 3.25):
        acc.add_beveled_box(rx, 0.04, -3.50, 3.6, 0.14, 0.28, "trim", bevel=0.02)
        for p_off in (-1.4, 0.0, 1.4):
            acc.add_beveled_box(rx + p_off, 0.46, -3.50, 0.18, 0.84, 0.18, "granite", bevel=0.02)
            acc.add_cylinder_y(rx + p_off, 0.86, 1.00, -3.50, 0.09, 0.05, 8, "granite")
        acc.add_beveled_box(rx, 0.68, -3.50, 2.8, 0.045, 0.045, "iron", bevel=0.008)
        acc.add_beveled_box(rx, 0.44, -3.50, 2.8, 0.04, 0.04, "iron", bevel=0.008)
    # Low foreground stone curb + chain posts at South edge (stays < 0.62 high!)
    for sx in (-3.4, 0.0, 3.4):
        acc.add_beveled_box(sx, 0.32, 3.55, 0.18, 0.56, 0.18, "granite", bevel=0.02)
    acc.add_beveled_box(0.0, 0.46, 3.55, 6.8, 0.04, 0.04, "iron", bevel=0.008)
    # Cloud sea abyss plane wrapping below cliff at y = -1.35 + deep canyon base at y = -2.2
    build_outer_horizon_skirt(acc, "abyss", y_level=-2.20)
    acc.add_quad(gvec(-24, -1.35, -24), gvec(-24, -1.35, 24), gvec(24, -1.35, 24), gvec(24, -1.35, -24), [(0, 0), (0, 2), (2, 2), (2, 0)], "cloud")
    build_distant_peaks_ring(acc, seed=101, peak_count=14, radius_min=11.0, radius_max=18.5, height_range=(3.8, 7.6))
    out = OUT_DIR / "stage_pine_cliff.glb"
    acc.finish(out)
    return out.name


def export_stage_tingyu_rain(mats: dict[str, bpy.types.Material]) -> str:
    acc = MeshAccumulator("Stage_TingyuRain", mats, ["floor", "trim", "granite", "celadon", "pan_tile", "lacquer", "plaster", "window", "gilt", "boulder", "peak"])
    build_courtyard_ashlar_deck(acc, -5.0, 5.0, -3.3, 3.3, seed=202)
    # North Veranda Gallery (听雨主廊)
    acc.add_beveled_box(-0.2, 0.19, -4.45, 9.6, 0.38, 2.3, "trim", bevel=0.03)
    acc.add_beveled_box(-0.2, 1.38, -5.35, 9.3, 2.18, 0.24, "plaster", bevel=0.02)
    acc.add_beveled_box(-0.2, 2.38, -3.55, 9.6, 0.22, 0.24, "lacquer", bevel=0.02)
    for kx in (-4.4, -2.2, 0.0, 2.2, 4.4):
        build_column(acc, kx - 0.2, 0.38, -3.55, 1.96, "lacquer")
    for wx in (-3.2, 0.0, 3.2):
        acc.add_beveled_box(wx - 0.2, 1.38, -5.18, 1.65, 1.15, 0.08, "window", bevel=0.01)
        acc.add_beveled_box(wx - 0.2, 1.38, -5.12, 1.72, 0.05, 0.06, "lacquer", bevel=0.008)
        acc.add_beveled_box(wx - 0.2, 1.38, -5.12, 0.05, 1.20, 0.06, "lacquer", bevel=0.008)
    build_glazed_roof(acc, -0.2, 3.22, -4.45, 10.2, 1.55, 0.68, roof_key="celadon")
    # West Covered Walkway Wing (西回廊)
    acc.add_beveled_box(-6.05, 0.19, -0.5, 2.0, 0.38, 6.8, "trim", bevel=0.03)
    acc.add_beveled_box(-6.85, 1.35, -0.5, 0.22, 2.1, 6.6, "plaster", bevel=0.02)
    for kz in (-2.6, -0.5, 1.6):
        build_column(acc, -5.25, 0.38, kz, 1.92, "lacquer")
    build_glazed_roof(acc, -6.05, 3.12, -0.5, 7.1, 1.35, 0.56, roof_key="celadon", yaw=math.pi * 0.5)
    # Stone rain-catch water basin (承露石槽) on East side & corner stone planters
    acc.add_beveled_box(5.55, 0.24, -1.6, 0.92, 0.48, 1.95, "granite", bevel=0.03)
    acc.add_beveled_box(5.55, 0.42, -1.6, 0.72, 0.16, 1.72, "pan_tile", bevel=0.01)
    # East garden boundary wall with celadon coping roof
    acc.add_beveled_box(6.45, 0.95, -0.8, 0.34, 1.9, 6.6, "plaster", bevel=0.02)
    build_glazed_roof(acc, 6.45, 2.15, -0.8, 6.9, 0.58, 0.26, roof_key="celadon", yaw=math.pi * 0.5)
    build_boulder_cluster(acc, 5.55, 0.0, 2.25, 0.78, 0.72, 0.68, seed=202)
    build_outer_horizon_skirt(acc, "turf", y_level=-0.34)
    build_distant_peaks_ring(acc, seed=202, peak_count=12, radius_min=12.0, radius_max=18.5, height_range=(3.2, 6.4))
    out = OUT_DIR / "stage_tingyu_rain.glb"
    acc.finish(out)
    return out.name


def export_stage_bamboo_pavilion(mats: dict[str, bpy.types.Material]) -> str:
    acc = MeshAccumulator("Stage_BambooPavilion", mats, ["floor", "trim", "granite", "celadon", "pan_tile", "lacquer", "gilt", "bamboo", "bamboo_leaf", "boulder", "peak"])
    build_courtyard_ashlar_deck(acc, -5.0, 5.0, -3.3, 3.3, seed=303)
    # Stepped NW octagonal dais & Song Chess Pavilion (墨竹棋亭 — brought cleanly into camera upper-left)
    px, pz = -2.85, -4.15
    acc.add_cylinder_y(px, 0.0, 0.28, pz, 2.05, 1.98, 8, "trim")
    acc.add_cylinder_y(px, 0.28, 0.40, pz, 1.82, 1.78, 8, "granite")
    for s in range(8):
        a = 2.0 * math.pi * s / 8.0 + math.pi / 8.0
        cx, cz = px + math.cos(a) * 1.48, pz + math.sin(a) * 1.48
        build_column(acc, cx, 0.40, cz, 1.62, "lacquer")
    # Pavilion eaves lintel ring + carved stone Go table & 4 stools inside
    acc.add_cylinder_y(px, 1.88, 2.02, pz, 1.68, 1.68, 8, "lacquer", cap_top=True, cap_bot=True)
    build_octagonal_pavilion_roof(acc, px, 2.03, pz, 2.28, 1.25, roof_key="celadon")
    # Carved stone Go table (石棋桌) + 4 stools on NE garden terrace
    tx, tz = 3.05, -3.95
    acc.add_beveled_box(tx, 0.14, tz, 2.4, 0.28, 2.1, "trim", bevel=0.03)
    acc.add_cylinder_y(tx, 0.28, 0.72, tz, 0.24, 0.32, 8, "granite")
    acc.add_beveled_box(tx, 0.76, tz, 0.74, 0.10, 0.74, "trim", bevel=0.015)
    for sx, sz in [(-0.56, 0.0), (0.56, 0.0), (0.0, -0.56), (0.0, 0.56)]:
        acc.add_cylinder_y(tx + sx, 0.28, 0.58, tz + sz, 0.19, 0.21, 8, "granite")
    # Dense 3D segmented bamboo culms & feathery leaf clusters around North/East/West perimeter
    rng = random.Random(303)
    bamboo_clusters = [
        (-6.0, -3.5), (-5.8, -1.6), (-5.7, 0.6), (-5.5, 2.4),
        (-0.8, -4.8), (0.6, -4.6), (5.5, -3.6), (5.8, -1.5), (5.6, 0.9), (5.4, 2.6),
    ]
    for (bx, bz) in bamboo_clusters:
        for _ in range(5):
            cx = bx + rng.uniform(-0.45, 0.45)
            cz = bz + rng.uniform(-0.45, 0.45)
            h_tot = rng.uniform(3.2, 4.6)
            segs = 4
            for sg in range(segs):
                y0, y1 = sg * (h_tot / segs), (sg + 1) * (h_tot / segs)
                lean = sg * rng.uniform(0.03, 0.08)
                acc.add_cylinder_y(cx + lean, y0, y1, cz, 0.055, 0.046, 6, "bamboo")
                acc.add_cylinder_y(cx + lean, y1 - 0.03, y1 + 0.02, cz, 0.065, 0.065, 6, "bamboo")
                if sg >= 2:
                    # Leaf fan cards
                    for lf in range(2):
                        ang = rng.uniform(0, 2.0 * math.pi)
                        p0 = rvec(-0.34, y1 + 0.04, 0.0, cx + lean, 0.0, cz, ang)
                        p1 = rvec(0.34, y1 + 0.04, 0.0, cx + lean, 0.0, cz, ang)
                        p2 = rvec(0.38, y1 + 0.36, 0.22, cx + lean, 0.0, cz, ang)
                        p3 = rvec(-0.38, y1 + 0.36, 0.22, cx + lean, 0.0, cz, ang)
                        acc.add_quad(p0, p3, p2, p1, [(0, 0), (0, 1), (1, 1), (1, 0)], "bamboo_leaf")
                        acc.add_quad(p1, p2, p3, p0, [(0, 0), (0, 1), (1, 1), (1, 0)], "bamboo_leaf")
    build_boulder_cluster(acc, 0.4, 0.0, -4.05, 0.92, 0.85, 0.72, seed=304)
    build_outer_horizon_skirt(acc, "turf", y_level=-0.34)
    build_distant_peaks_ring(acc, seed=303, peak_count=12, radius_min=12.0, radius_max=18.5, height_range=(3.4, 6.6))
    out = OUT_DIR / "stage_bamboo_pavilion.glb"
    acc.finish(out)
    return out.name


def export_stage_herb_valley(mats: dict[str, bpy.types.Material]) -> str:
    acc = MeshAccumulator("Stage_HerbValley", mats, ["floor", "trim", "granite", "celadon", "pan_tile", "timber", "bronze", "gilt", "ember", "soil", "boulder", "water", "peak"])
    build_courtyard_ashlar_deck(acc, -5.0, 5.0, -3.3, 3.3, seed=404)
    # Jade Spring Cascade & Pond Basin along East & North-East
    acc.add_quad(gvec(5.1, -0.14, -5.6), gvec(5.1, -0.14, 4.4), gvec(10.8, -0.14, 4.4), gvec(10.8, -0.14, -5.6), [(0, 0), (0, 2), (2, 2), (2, 0)], "water")
    acc.add_beveled_box(5.18, -0.05, -0.6, 0.34, 0.30, 9.2, "trim", bevel=0.025)
    # Stepped waterfall rock tier at NE corner
    for step_i, (wy, wz, rw) in enumerate([(1.35, -5.4, 2.2), (0.85, -4.85, 2.4), (0.35, -4.3, 2.6)]):
        build_boulder_cluster(acc, 6.45, wy * 0.4, wz, rw * 0.55, 0.72, 0.65, seed=410 + step_i)
        acc.add_beveled_box(6.35, wy * 0.72, wz + 0.38, 1.05, wy * 0.65, 0.14, "water", bevel=0.01)
    # Monumental Three-Legged Bronze Alchemy Cauldron (灵泉丹鼎) on North-Center Altar!
    ax, az = -0.35, -4.35
    acc.add_cylinder_y(ax, 0.0, 0.24, az, 1.48, 1.38, 8, "trim")
    acc.add_cylinder_y(ax, 0.24, 0.40, az, 1.18, 1.12, 8, "granite")
    for leg in range(3):
        a = 2.0 * math.pi * leg / 3.0 + 0.5
        acc.add_cylinder_y(ax + math.cos(a) * 0.46, 0.36, 0.88, az + math.sin(a) * 0.46, 0.11, 0.085, 8, "bronze")
    acc.add_cylinder_y(ax, 0.78, 1.38, az, 0.58, 0.72, 12, "bronze")
    acc.add_cylinder_y(ax, 1.36, 1.50, az, 0.74, 0.62, 12, "gilt")
    acc.add_cylinder_y(ax, 1.48, 1.82, az, 0.56, 0.16, 12, "bronze")
    acc.add_cylinder_y(ax, 1.80, 1.98, az, 0.14, 0.03, 8, "gilt")
    acc.add_cylinder_y(ax, 0.40, 0.58, az, 0.42, 0.22, 8, "ember")
    # Twin handle ears on cauldron
    for sx in (-0.74, 0.74):
        acc.add_beveled_box(ax + sx, 1.44, az, 0.16, 0.36, 0.12, "gilt", bevel=0.02)
    # Terraced Soil Planter Beds & Timber Herb Drying Racks on West Bank
    for pz in (-2.4, 0.2, 2.2):
        acc.add_beveled_box(-5.65, 0.18, pz, 1.15, 0.36, 1.75, "trim", bevel=0.02)
        acc.add_beveled_box(-5.65, 0.32, pz, 0.94, 0.12, 1.54, "soil", bevel=0.01)
    # Small timber herb pavilion rack on NW
    for hx in (-4.4, -2.5):
        build_column(acc, hx, 0.0, -4.15, 1.55, "timber")
    acc.add_beveled_box(-3.45, 1.68, -4.15, 2.3, 0.14, 1.1, "timber", bevel=0.015)
    build_glazed_roof(acc, -3.45, 2.06, -4.15, 2.65, 0.78, 0.32, roof_key="celadon")
    build_outer_horizon_skirt(acc, "turf", y_level=-0.34)
    build_distant_peaks_ring(acc, seed=404, peak_count=12, radius_min=12.0, radius_max=18.5, height_range=(3.6, 6.8))
    out = OUT_DIR / "stage_herb_valley.glb"
    acc.finish(out)
    return out.name


def export_stage_market_street(mats: dict[str, bpy.types.Material]) -> str:
    acc = MeshAccumulator("Stage_MarketStreet", mats, ["floor", "trim", "granite", "slate_roof", "pan_tile", "lacquer", "timber", "plaster", "window", "gilt", "silk", "banner_atlas", "peak"])
    build_courtyard_ashlar_deck(acc, -5.0, 5.0, -3.3, 3.3, seed=505)
    # North Two-Story Song Teahouse Facade (竹溪茶肆二层酒楼 — framed cleanly inside upper viewport)
    acc.add_beveled_box(0.2, 0.14, -4.15, 9.8, 0.28, 2.2, "trim", bevel=0.03)
    acc.add_beveled_box(0.2, 1.12, -4.95, 9.5, 1.75, 0.30, "plaster", bevel=0.02)
    for kx in (-4.2, -1.4, 1.4, 4.2):
        build_column(acc, kx + 0.2, 0.28, -3.35, 1.56, "lacquer")
    acc.add_beveled_box(0.2, 1.92, -4.10, 9.8, 0.16, 2.0, "timber", bevel=0.02)
    # Lower eave canopy + 2nd floor glowing balcony facade
    build_glazed_roof(acc, 0.2, 2.14, -3.38, 10.1, 0.78, 0.28, roof_key="slate_roof", both_sides=False)
    acc.add_beveled_box(0.2, 2.58, -4.75, 9.2, 1.18, 0.28, "plaster", bevel=0.02)
    for wx in (-2.8, 0.2, 3.2):
        acc.add_beveled_box(wx, 1.10, -4.76, 1.55, 0.92, 0.08, "window", bevel=0.01)
        acc.add_beveled_box(wx, 2.62, -4.56, 1.45, 0.78, 0.08, "window", bevel=0.01)
    build_balustrade_span(acc, 0.2, 2.00, -3.40, 9.0, posts=7, mat_key="lacquer", height=0.46)
    build_glazed_roof(acc, 0.2, 3.38, -4.15, 10.4, 1.45, 0.62, roof_key="slate_roof")
    # Hanging Shop Pennants (竹溪茶肆 & 百草药坊)
    build_banner_card(acc, -3.2, 1.85, -3.20, 0.78, 1.05, quad_idx=2)
    build_banner_card(acc, 3.6, 1.85, -3.20, 0.78, 1.05, quad_idx=3)
    # West Apothecary Shop Front + Tea Stall Awning & Wine Jars
    acc.add_beveled_box(-6.15, 1.15, -0.2, 2.0, 2.3, 6.4, "plaster", bevel=0.03)
    for kz in (-2.4, -0.2, 2.0):
        build_column(acc, -5.18, 0.0, kz, 1.88, "timber")
    build_glazed_roof(acc, -5.95, 2.48, -0.2, 6.8, 1.25, 0.48, roof_key="slate_roof", yaw=math.pi * 0.5)
    # Wine jars & wooden cargo crates at East stall
    for jx, jz in [(5.45, -1.8), (5.75, -1.45), (5.50, -1.1), (5.55, 1.2), (5.85, 1.55)]:
        acc.add_cylinder_y(jx, 0.0, 0.52, jz, 0.22, 0.14, 10, "lacquer")
    acc.add_beveled_box(5.65, 0.26, 0.2, 0.62, 0.52, 0.62, "timber", bevel=0.02)
    acc.add_beveled_box(5.72, 0.72, 0.25, 0.44, 0.40, 0.44, "timber", bevel=0.02, yaw=0.32)
    build_outer_horizon_skirt(acc, "turf", y_level=-0.34)
    build_distant_peaks_ring(acc, seed=505, peak_count=10, radius_min=13.0, radius_max=19.5, height_range=(2.8, 5.4))
    out = OUT_DIR / "stage_market_street.glb"
    acc.finish(out)
    return out.name


def export_stage_chengdu_wanli(mats: dict[str, bpy.types.Material]) -> str:
    acc = MeshAccumulator("Stage_ChengduWanli", mats, ["floor", "trim", "granite", "celadon", "slate_roof", "pan_tile", "lacquer", "timber", "gilt", "silk", "water", "peak"])
    build_courtyard_ashlar_deck(acc, -5.0, 5.0, -3.1, 3.1, seed=606)
    # Wide Jinjiang River below North & South of the arched Wanli Bridge
    acc.add_quad(gvec(-22, -0.45, -20), gvec(-22, -0.45, -3.2), gvec(22, -0.45, -3.2), gvec(22, -0.45, -20), [(0, 0), (0, 2), (2, 2), (2, 0)], "water")
    acc.add_quad(gvec(-22, -0.45, 3.2), gvec(-22, -0.45, 20), gvec(22, -0.45, 20), gvec(22, -0.45, 3.2), [(0, 0), (0, 2), (2, 2), (2, 0)], "water")
    # Carved Stone Bridge Piers & Stepped Wing Walls under bridge deck
    for px in (-4.4, 0.0, 4.4):
        acc.add_beveled_box(px, -0.42, 0.0, 1.35, 0.84, 6.8, "granite", bevel=0.05)
    # Carved Song Stone Bridge Balustrades North & South (South stays low!)
    build_balustrade_span(acc, 0.0, 0.0, -3.25, 10.2, posts=7, mat_key="granite", height=0.62)
    build_balustrade_span(acc, 0.0, 0.0, 3.25, 10.2, posts=7, mat_key="granite", height=0.44)
    # Wanli Bridgehead Memorial Archway on West Bank (锦官桥头牌坊)
    for bz in (-2.85, 2.85):
        build_column(acc, -5.25, 0.0, bz, 2.35, "granite")
    acc.add_beveled_box(-5.25, 2.48, 0.0, 0.42, 0.28, 6.4, "lacquer", bevel=0.02)
    build_glazed_roof(acc, -5.25, 2.86, 0.0, 6.8, 0.85, 0.34, roof_key="celadon", yaw=math.pi * 0.5)
    # Detailed Moored Wooden Riverboat with Curved Bamboo Awning (乌篷夜雨船) at South-East Wharf
    bx, by, bz = 1.85, -0.32, 4.65
    acc.add_beveled_box(bx, by + 0.16, bz, 3.85, 0.36, 1.28, "timber", bevel=0.06, yaw=-0.08)
    acc.add_beveled_box(bx - 1.9, by + 0.28, bz - 0.15, 0.72, 0.22, 0.88, "timber", bevel=0.04, yaw=-0.08, tilt_x=-0.22)
    acc.add_beveled_box(bx + 1.9, by + 0.28, bz + 0.15, 0.72, 0.22, 0.88, "timber", bevel=0.04, yaw=-0.08, tilt_x=0.22)
    # Curved bamboo-mat cabin canopy
    for k in range(5):
        ang = math.pi * (k / 4.0)
        y_off = math.sin(ang) * 0.52 + 0.38
        z_off = -math.cos(ang) * 0.52
        acc.add_beveled_box(bx, by + y_off, bz + z_off, 1.95, 0.09, 0.28, "lacquer", bevel=0.01, yaw=-0.08)
    acc.add_cylinder_y(bx - 1.25, by + 0.26, by + 1.18, bz - 0.1, 0.035, 0.028, 6, "timber")
    acc.add_cylinder_y(bx - 1.25, by + 0.86, by + 1.12, bz - 0.1, 0.13, 0.11, 8, "silk")
    # Riverside Teahouse Pavilion on North-East shore beyond water
    acc.add_beveled_box(3.4, 0.18, -5.65, 4.8, 0.45, 2.6, "granite", bevel=0.04)
    for cx in (1.4, 5.4):
        build_column(acc, cx, 0.40, -4.65, 1.9, "lacquer")
    build_glazed_roof(acc, 3.4, 2.75, -5.45, 5.6, 1.35, 0.54, roof_key="slate_roof")
    build_distant_peaks_ring(acc, seed=606, peak_count=8, radius_min=15.0, radius_max=22.0, height_range=(2.6, 5.0))
    out = OUT_DIR / "stage_chengdu_wanli.glb"
    acc.finish(out)
    return out.name


def export_stage_hangzhou_westlake(mats: dict[str, bpy.types.Material]) -> str:
    acc = MeshAccumulator("Stage_HangzhouWestLake", mats, ["floor", "trim", "granite", "celadon", "pan_tile", "lacquer", "gilt", "water", "lotus_pad", "lotus_petal", "peak"])
    build_courtyard_ashlar_deck(acc, -5.0, 5.0, -3.05, 3.05, seed=707)
    # Shimmering Jade West Lake Water surrounding Broken Bridge causeway
    acc.add_quad(gvec(-22, -0.34, -22), gvec(-22, -0.34, -3.15), gvec(22, -0.34, -3.15), gvec(22, -0.34, -22), [(0, 0), (0, 2), (2, 2), (2, 0)], "water")
    acc.add_quad(gvec(-22, -0.34, 3.15), gvec(-22, -0.34, 22), gvec(22, -0.34, 22), gvec(22, -0.34, 3.15), [(0, 0), (0, 2), (2, 2), (2, 0)], "water")
    # Carved Hanbaiyu White-Marble Song Broken Bridge Balustrades
    build_balustrade_span(acc, 0.0, 0.0, -3.18, 10.2, posts=7, mat_key="trim", height=0.58)
    build_balustrade_span(acc, 0.0, 0.0, 3.18, 10.2, posts=7, mat_key="trim", height=0.40)
    # Lakeside Viewing Pavilion Corner on NW Shoulder
    acc.add_beveled_box(-5.35, 0.05, -4.35, 3.2, 0.42, 3.0, "trim", bevel=0.04)
    for cx, cz in [(-6.5, -5.4), (-4.2, -5.4), (-6.5, -3.3), (-4.2, -3.3)]:
        build_column(acc, cx, 0.25, cz, 2.0, "lacquer")
    build_octagonal_pavilion_roof(acc, -5.35, 2.30, -4.35, 2.25, 1.32, roof_key="celadon")
    # Sculpted 3D Lotus Leaves & Multi-Petal Pink Blossoms on Lake Water
    lotus_pts = [
        (-4.2, -4.2, True), (-2.1, -4.6, False), (0.8, -4.0, True), (3.4, -4.4, True), (5.2, -3.8, False),
        (-3.6, 4.1, True), (-0.8, 4.5, False), (2.2, 4.2, True), (4.6, 4.5, True),
    ]
    for lx, lz, has_flower in lotus_pts:
        acc.add_cylinder_y(lx, -0.32, -0.28, lz, 0.44, 0.46, 10, "lotus_pad")
        acc.add_cylinder_y(lx + 0.48, -0.33, -0.29, lz + 0.28, 0.30, 0.32, 9, "lotus_pad")
        if has_flower:
            for p in range(6):
                a = 2.0 * math.pi * p / 6.0
                px, pz = lx + math.cos(a) * 0.10, lz + math.sin(a) * 0.10
                acc.add_beveled_box(px, -0.18, pz, 0.09, 0.16, 0.14, "lotus_petal", bevel=0.02, yaw=-a, tilt_x=0.35)
            acc.add_cylinder_y(lx, -0.22, -0.12, lz, 0.06, 0.05, 8, "gilt")
    # Distant 5-Tier Leifeng Pagoda Silhouette on far misty hill (NW/N horizon)
    pg_x, pg_z = 6.2, -11.5
    acc.add_cylinder_y(pg_x, -0.5, 0.8, pg_z, 2.4, 1.6, 8, "peak")
    for tier in range(5):
        y_b = 0.8 + tier * 0.72
        rad = 1.05 - tier * 0.14
        acc.add_cylinder_y(pg_x, y_b, y_b + 0.55, pg_z, rad * 0.72, rad * 0.68, 8, "lacquer")
        acc.add_cylinder_y(pg_x, y_b + 0.50, y_b + 0.74, pg_z, rad * 1.18, rad * 0.58, 8, "celadon")
    acc.add_cylinder_y(pg_x, 4.4, 5.2, pg_z, 0.14, 0.02, 8, "gilt")
    build_distant_peaks_ring(acc, seed=707, peak_count=8, radius_min=15.0, radius_max=22.0, height_range=(2.4, 4.8))
    out = OUT_DIR / "stage_hangzhou_westlake.glb"
    acc.finish(out)
    return out.name


def export_stage_wentian_altar(mats: dict[str, bpy.types.Material]) -> str:
    acc = MeshAccumulator("Stage_WentianAltar", mats, ["floor", "trim", "granite", "bronze", "gilt", "ember", "boulder", "peak", "cloud"])
    build_courtyard_ashlar_deck(acc, -5.0, 5.0, -3.3, 3.3, seed=808)
    # Concentric Stepped Sword-Altar Platform under arena perimeter
    acc.add_cylinder_y(0.0, -0.55, -0.06, 0.0, 6.1, 5.9, 16, "granite")
    acc.add_cylinder_y(0.0, -0.95, -0.55, 0.0, 7.2, 6.8, 16, "trim")
    # 8 Giant Sculpted Slanted Ancient Bronze/Granite Relic Blades around the Sanctum Rim
    relic_specs = [
        (-5.6, -2.9, 3.15, 0.30, 0.16, -0.10), (-2.2, -3.75, 3.65, 0.62, -0.10, 0.12),
        (2.3, -3.75, 3.55, -0.55, 0.12, -0.09), (5.65, -2.75, 3.25, -0.38, -0.14, 0.11),
        (-5.65, 2.65, 2.25, 0.45, -0.08, -0.10), (5.65, 2.65, 2.25, -0.45, -0.08, 0.10),
        (-6.2, -0.1, 2.85, 1.50, 0.08, 0.10), (6.2, -0.1, 2.85, -1.50, 0.08, -0.10),
    ]
    for rx, rz, h, yaw, tx, tz in relic_specs:
        build_boulder_cluster(acc, rx, -0.15, rz, 0.72, 0.42, 0.66, seed=int(abs(rx * 29 + rz * 13)))
        # Sculpted double-edged ancient blade spine + bronze crossguard
        acc.add_beveled_box(rx, h * 0.52, rz, 0.46, h, 0.14, "granite", bevel=0.04, yaw=yaw, tilt_x=tx, tilt_z=tz)
        acc.add_beveled_box(rx, h * 0.56, rz, 0.16, h * 0.94, 0.18, "bronze", bevel=0.02, yaw=yaw, tilt_x=tx, tilt_z=tz)
        acc.add_beveled_box(rx, h * 0.80, rz, 0.96, 0.16, 0.24, "gilt", bevel=0.03, yaw=yaw, tilt_x=tx, tilt_z=tz)
    # 4 Corner Bronze Braziers with Ember Flame Beds
    for bx, bz in [(-4.85, -3.35), (4.85, -3.35), (-4.85, 3.35), (4.85, 3.35)]:
        build_bronze_brazier(acc, bx, 0.0, bz, scale=0.88)
    # Swirling misty cloud sea below ancient peak + canyon abyss base
    build_outer_horizon_skirt(acc, "abyss", y_level=-2.25)
    acc.add_quad(gvec(-24, -1.45, -24), gvec(-24, -1.45, 24), gvec(24, -1.45, 24), gvec(24, -1.45, -24), [(0, 0), (0, 2), (2, 2), (2, 0)], "cloud")
    build_distant_peaks_ring(acc, seed=808, peak_count=14, radius_min=11.5, radius_max=19.0, height_range=(4.0, 8.0))
    out = OUT_DIR / "stage_wentian_altar.glb"
    acc.finish(out)
    return out.name


def export_stage_qingcheng_gate(mats: dict[str, bpy.types.Material]) -> str:
    acc = MeshAccumulator("Stage_QingchengGate", mats, ["floor", "trim", "granite", "slate_roof", "pan_tile", "lacquer", "gilt", "bronze", "ember", "banner_atlas", "peak", "cloud"])
    build_courtyard_ashlar_deck(acc, -5.0, 5.0, -3.3, 3.3, seed=909)
    # Monumental 3-Bay Qingcheng Pailou Mountain Gate along North Edge (青城剑阁苍崖山门 — cleanly inside frame)
    acc.add_beveled_box(0.0, 0.16, -3.75, 8.2, 0.32, 1.55, "trim", bevel=0.035)
    for gx, h_col in [(-3.4, 2.05), (-1.35, 2.52), (1.35, 2.52), (3.4, 2.05)]:
        build_column(acc, gx, 0.32, -3.75, h_col, "lacquer")
    # Crossbeams & Carved Plaque 「青城剑阁」 in Center Upper Bay
    acc.add_beveled_box(0.0, 2.45, -3.75, 2.95, 0.22, 0.26, "lacquer", bevel=0.02)
    acc.add_beveled_box(-2.38, 1.98, -3.75, 2.15, 0.20, 0.22, "lacquer", bevel=0.02)
    acc.add_beveled_box(2.38, 1.98, -3.75, 2.15, 0.20, 0.22, "lacquer", bevel=0.02)
    # Hanging plaque card facing South (+Z)
    build_banner_card(acc, 0.0, 2.42, -3.56, 1.25, 0.64, quad_idx=1, wave_amp=0.0)
    # Three-tiered Slate Barrel-Tile Pailou Roofs!
    build_glazed_roof(acc, 0.0, 3.04, -3.75, 3.4, 0.80, 0.30, roof_key="slate_roof")
    build_glazed_roof(acc, -2.38, 2.42, -3.75, 2.25, 0.68, 0.24, roof_key="slate_roof")
    build_glazed_roof(acc, 2.38, 2.42, -3.75, 2.25, 0.68, 0.24, roof_key="slate_roof")
    # Twin Carved Stone Guardian Plinths + Twin Bronze Incense Braziers
    for sx in (-1.95, 1.95):
        acc.add_beveled_box(sx, 0.34, -3.15, 0.52, 0.68, 0.52, "granite", bevel=0.03)
        acc.add_cylinder_y(sx, 0.66, 1.06, -3.15, 0.20, 0.13, 8, "granite")
    build_bronze_brazier(acc, -4.35, 0.0, -3.25, scale=0.82)
    build_bronze_brazier(acc, 4.35, 0.0, -3.25, scale=0.82)
    # Flanking mountain balustrade + canyon cloud sea
    build_balustrade_span(acc, 0.0, 0.0, 3.55, 8.8, posts=6, mat_key="granite", height=0.42)
    build_outer_horizon_skirt(acc, "abyss", y_level=-2.15)
    acc.add_quad(gvec(-24, -1.35, -24), gvec(-24, -1.35, 24), gvec(24, -1.35, 24), gvec(24, -1.35, -24), [(0, 0), (0, 2), (2, 2), (2, 0)], "cloud")
    build_distant_peaks_ring(acc, seed=909, peak_count=14, radius_min=11.0, radius_max=18.5, height_range=(4.0, 8.2))
    out = OUT_DIR / "stage_qingcheng_gate.glb"
    acc.finish(out)
    return out.name


def export_stage_autumn_arena(mats: dict[str, bpy.types.Material]) -> str:
    acc = MeshAccumulator("Stage_AutumnArena", mats, ["floor", "trim", "granite", "celadon", "pan_tile", "lacquer", "timber", "gilt", "bronze", "crimson", "banner_atlas", "ember", "peak"])
    # Outer Chamfered Granite Perimeter Walkway + Raked Golden Sand Arena Center!
    acc.add_beveled_box(0.0, -0.14, 0.0, 10.6, 0.28, 7.2, "trim", bevel=0.03, uv_scale=0.38)
    build_courtyard_ashlar_deck(acc, -4.45, 4.45, -2.85, 2.85, seed=1010, floor_key="floor", trim_key="trim", uv_scale=0.42)
    # Raised North Timber-and-Stone Commander Dais (演武点将台 — framed inside top viewport)
    acc.add_beveled_box(0.0, 0.18, -4.05, 7.6, 0.36, 1.85, "trim", bevel=0.03)
    for kx in (-3.3, -1.1, 1.1, 3.3):
        build_column(acc, kx, 0.36, -3.35, 1.65, "lacquer")
    acc.add_beveled_box(0.0, 1.20, -4.75, 7.1, 1.72, 0.22, "lacquer", bevel=0.02)
    build_glazed_roof(acc, 0.0, 2.52, -4.05, 8.2, 1.25, 0.50, roof_key="celadon")
    # Twin Carved War Drums on Crimson Stands (演武战鼓) flanking the dais!
    for dx in (-4.45, 4.45):
        dz = -3.45
        acc.add_beveled_box(dx, 0.14, dz, 0.85, 0.28, 0.72, "lacquer", bevel=0.02)
        acc.add_beveled_box(dx - 0.34, 0.56, dz, 0.12, 0.65, 0.58, "lacquer", bevel=0.015)
        acc.add_beveled_box(dx + 0.34, 0.56, dz, 0.12, 0.65, 0.58, "lacquer", bevel=0.015)
        acc.add_cylinder_y(dx, 0.56, 1.12, dz, 0.34, 0.34, 12, "crimson")
        acc.add_cylinder_y(dx, 1.10, 1.16, dz, 0.35, 0.35, 12, "gilt")
    # Four Tall Sect Banner Poles with Fluttering 「蜀山演武」 Banners
    for bx, bz, yaw in [(-5.15, -2.45, 0.25), (5.15, -2.45, -0.25), (-5.25, 1.85, 0.22), (5.25, 1.85, -0.22)]:
        acc.add_beveled_box(bx, 0.16, bz, 0.48, 0.32, 0.48, "granite", bevel=0.02)
        acc.add_cylinder_y(bx, 0.30, 2.75, bz, 0.05, 0.035, 8, "lacquer")
        acc.add_beveled_box(bx, 2.58, bz, 0.88, 0.05, 0.05, "gilt", bevel=0.008, yaw=yaw)
        build_banner_card(acc, bx, 2.56, bz + 0.04, 0.78, 1.45, quad_idx=0, yaw=yaw, wave_amp=0.06)
    # Timber Weapon Racks (兵器架) on West & East Edges + 4 Corner Bronze Braziers
    for wx in (-5.65, 5.65):
        acc.add_beveled_box(wx, 0.08, -0.3, 0.32, 0.16, 1.85, "timber", bevel=0.015)
        for wz in (-1.05, 0.45):
            acc.add_cylinder_y(wx, 0.14, 1.25, wz, 0.045, 0.04, 6, "lacquer")
        acc.add_beveled_box(wx, 0.96, -0.3, 0.08, 0.08, 1.85, "timber", bevel=0.01)
    for bxz in [(-4.85, 3.35), (4.85, 3.35)]:
        build_bronze_brazier(acc, bxz[0], 0.0, bxz[1], scale=0.80)
    build_outer_horizon_skirt(acc, "turf", y_level=-0.34)
    build_distant_peaks_ring(acc, seed=1010, peak_count=12, radius_min=12.5, radius_max=19.0, height_range=(3.4, 6.8))
    out = OUT_DIR / "stage_autumn_arena.glb"
    acc.finish(out)
    return out.name


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    clear_scene()
    mats = make_shared_palette()

    exporters = [
        export_stage_pine_cliff,
        export_stage_tingyu_rain,
        export_stage_bamboo_pavilion,
        export_stage_herb_valley,
        export_stage_market_street,
        export_stage_chengdu_wanli,
        export_stage_hangzhou_westlake,
        export_stage_wentian_altar,
        export_stage_qingcheng_gate,
        export_stage_autumn_arena,
    ]
    exported = []
    for fn in exporters:
        clear_scene()
        mats = make_shared_palette()
        name = fn(mats)
        exported.append(name)
        print(f"Built Blender 5.3 stage GLB: {name}")

    files_meta = {}
    for f in sorted(OUT_DIR.iterdir()):
        if f.is_file() and f.suffix in (".glb", ".webp", ".png") and f.name != "source.json":
            files_meta[f.name] = {
                "bytes": f.stat().st_size,
                "sha256": hashlib.sha256(f.read_bytes()).hexdigest(),
            }
    prov = {
        "purpose": "10 Exquisite 3D HD-2D Wuxia Battle Stage Craft Packages built via Blender 5.3.0 headless + 512px seamless PBR/normal textures & SVG/calligraphy atlases.",
        "generators": [
            "tools/generate_10_stage_pbr_textures.py",
            "tools/build_10_stage_blender_assets.py (Blender 5.3.0 headless)",
        ],
        "license": "Original procedural & vector-crafted Shu repository 3D/PBR assets.",
        "assets": files_meta,
    }
    (OUT_DIR / "source.json").write_text(json.dumps(prov, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Done: {len(exported)} stage GLBs + provenance written to {OUT_DIR}")


if __name__ == "__main__":
    main()
