#!/usr/bin/env python3
"""Headless Blender 5.3 3D Asset Builder for the Pine Courtyard Craftsmanship Overhaul.

Run via:
  blender --background --factory-startup --python tools/build_courtyard_blender_assets.py

Generates 3 multi-material glTF 2.0 binary (.glb) packages in `assets/art/courtyard_3d/`:
  1. `courtyard_roofs.glb`:
     - Custom-fitted Song/Ming glazed barrel-tile roofs (`Roof_TrainingHall`, `Roof_WestGallery`,
       `Roof_WestGalleryApproach`, `Roof_GardenGate`, `Roof_GardenWall_A`, `Roof_GardenWall_B`)
     - True 3D segmented semi-cylindrical `筒瓦` barrel-tile ridges + concave `板瓦` pan valleys
     - Sculpted round `瓦当` lotus eave medallions + pointed triangular `滴水` drip-lips
     - Under-eave beveled dark-chestnut wooden `飞椽` (flying rafters) + `连檐木` + gable `博风板`
     - Stacked ceramic `正脊` + S-curved `鸱吻` dragon-tail finials + upturned `垂脊` & `仙人走兽`
  2. `courtyard_stonework.glb`:
     - Non-repetitive Song/Ming ashlar courtyard paving (`Paving_AshlarAndPath`) replacing the uniform
       waffle grid: chamfered perimeter curb stones, wide Imperial central pathway slabs, and varied
       3D-beveled large flagstones with per-slab mineral vertex colors & micro-settling relief
     - Flush inlaid carved auspicious cloud-scroll & lotus medallion slabs (`Paving_CarvedCloudInlay`)
     - 12-sided carved lotus-petal stone column base (`Plinth_CarvedLotus`) & stair cheek-wall
  3. `courtyard_botanicals.glb`:
     - Curved 4-segment tapering 3D grass clumps (`Grass_MeadowClump`, `Grass_CreviceTuft`)
     - 3D arched crossed-wing botanical clusters (`Flora_Orchid`, `Flora_Fern`, `Flora_Osmanthus`,
       `Flora_Wildflower`) UV-mapped to `wuxia_flora_atlas.webp`
     - Displaced mossy Taihu/stream garden boulders & pebble clusters (`Boulder_MossyTaihu_A`,
       `Boulder_MossyTaihu_B`, `Boulder_PebbleCluster`)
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
OUT_DIR = ROOT / "assets" / "art" / "courtyard_3d"


def gvec(gx: float, gy: float, gz: float) -> Vector:
    """Convert Godot Y-up (X right, Y up, Z forward) -> Blender Z-up (X right, Y=-Z, Z=Y)
    so `export_yup=True` lands at exact Godot coordinates with +1 determinant (preserved winding)!"""
    return Vector((gx, -gz, gy))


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


class MeshAccumulator:
    """Fast multi-material Blender bmesh builder with UVs, vertex colors, and smooth groups."""

    def __init__(self, name: str, materials: list[bpy.types.Material]) -> None:
        self.name = name
        self.materials = materials
        self.bm = bmesh.new()
        self.uv_layer = self.bm.loops.layers.uv.new("UVMap")
        self.col_layer = self.bm.loops.layers.color.new("Col")

    def add_quad(
        self,
        p0: Vector,
        p1: Vector,
        p2: Vector,
        p3: Vector,
        uvs: list[tuple[float, float]],
        mat_idx: int = 0,
        col: tuple[float, float, float, float] = (1.0, 1.0, 1.0, 1.0),
        cols: list[tuple[float, float, float, float]] | None = None,
        smooth: bool = False,
    ) -> None:
        verts = [self.bm.verts.new(p) for p in (p0, p1, p2, p3)]
        try:
            f = self.bm.faces.new(verts)
        except ValueError:
            return
        f.material_index = mat_idx
        f.smooth = smooth
        for idx, loop in enumerate(f.loops):
            loop[self.uv_layer].uv = uvs[idx]
            loop[self.col_layer] = cols[idx] if cols is not None else col

    def add_tri(
        self,
        p0: Vector,
        p1: Vector,
        p2: Vector,
        uvs: list[tuple[float, float]],
        mat_idx: int = 0,
        cols: list[tuple[float, float, float, float]] | None = None,
        col: tuple[float, float, float, float] = (1.0, 1.0, 1.0, 1.0),
        smooth: bool = False,
    ) -> None:
        verts = [self.bm.verts.new(p) for p in (p0, p1, p2)]
        try:
            f = self.bm.faces.new(verts)
        except ValueError:
            return
        f.material_index = mat_idx
        f.smooth = smooth
        for idx, loop in enumerate(f.loops):
            loop[self.uv_layer].uv = uvs[idx]
            loop[self.col_layer] = cols[idx] if cols is not None else col

    def add_beveled_box(
        self,
        cx: float,
        cy: float,
        cz: float,
        sx: float,
        sy: float,
        sz: float,
        bevel: float = 0.015,
        mat_idx: int = 0,
        uv_scale: float = 1.0,
        col: tuple[float, float, float, float] = (1.0, 1.0, 1.0, 1.0),
        tilt_x: float = 0.0,
        tilt_z: float = 0.0,
    ) -> None:
        """Adds a chamfered-top 3D slab/timber in Godot coordinates (top + 4 chamfer lips + 4 skirts)."""
        hx, hy, hz = sx * 0.5, sy * 0.5, sz * 0.5
        bv = min(bevel, hx * 0.35, hz * 0.35, hy * 0.8)

        def pt(lx: float, ly: float, lz: float) -> Vector:
            yy = ly + lx * tilt_x + lz * tilt_z
            return gvec(cx + lx, cy + yy, cz + lz)

        def uv_top(lx: float, lz: float) -> tuple[float, float]:
            return ((cx + lx) * uv_scale, (cz + lz) * uv_scale)

        # Top chamfered face (CCW from +Y: NW -> SW -> SE -> NE)
        t0 = pt(-hx + bv, hy, -hz + bv)
        t1 = pt(-hx + bv, hy, hz - bv)
        t2 = pt(hx - bv, hy, hz - bv)
        t3 = pt(hx - bv, hy, -hz + bv)
        self.add_quad(
            t0, t1, t2, t3,
            [uv_top(-hx + bv, -hz + bv), uv_top(-hx + bv, hz - bv), uv_top(hx - bv, hz - bv), uv_top(hx - bv, -hz + bv)],
            mat_idx=mat_idx, col=col, smooth=False,
        )

        # Outer shoulder ring (slightly darker edge patina in alpha/RGB)
        m0 = pt(-hx, hy - bv * 0.65, -hz)
        m1 = pt(-hx, hy - bv * 0.65, hz)
        m2 = pt(hx, hy - bv * 0.65, hz)
        m3 = pt(hx, hy - bv * 0.65, -hz)
        b0 = pt(-hx, -hy, -hz)
        b1 = pt(-hx, -hy, hz)
        b2 = pt(hx, -hy, hz)
        b3 = pt(hx, -hy, -hz)
        edge_col = (col[0] * 0.90, col[1] * 0.90, col[2] * 0.88, col[3])
        dark_col = (col[0] * 0.68, col[1] * 0.68, col[2] * 0.66, col[3])

        # 4 45-degree chamfer bevels (catch sunlight!)
        for (a0, a1, c0, c1) in [(t0, t3, m0, m3), (t1, t0, m1, m0), (t2, t1, m2, m1), (t3, t2, m3, m2)]:
            self.add_quad(a0, c0, c1, a1, [(0, 0), (0, 0.05), (0.5, 0.05), (0.5, 0)], mat_idx=mat_idx, col=edge_col)
        # 4 vertical side skirts
        for (c0, c1, d0, d1) in [(m0, m3, b0, b3), (m1, m0, b1, b0), (m2, m1, b2, b1), (m3, m2, b3, b2)]:
            self.add_quad(c0, d0, d1, c1, [(0, 0.05), (0, 0.2), (0.5, 0.2), (0.5, 0.05)], mat_idx=mat_idx, col=dark_col)

    def finish_object(self, location_godot: tuple[float, float, float] = (0.0, 0.0, 0.0)) -> bpy.types.Object:
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces)
        mesh = bpy.data.meshes.new(self.name)
        self.bm.to_mesh(mesh)
        self.bm.free()
        for m in self.materials:
            mesh.materials.append(m)
        obj = bpy.data.objects.new(self.name, mesh)
        obj.location = gvec(*location_godot)
        bpy.context.collection.objects.link(obj)
        return obj


# ==============================================================================
# 1. COURTYARD GLAZED ROOFS (.glb): 筒瓦垄 + 圆瓦当 + 尖滴水 + 栗木飞椽 + 叠涩正脊鸱吻
# ==============================================================================
def build_single_glazed_roof(
    obj_name: str,
    width: float,
    span: float,
    drop: float,
    mats: list[bpy.types.Material],
    is_wall_coping: bool = False,
) -> bpy.types.Object:
    # Material indices: 0=Mat_CeladonGlaze, 1=Mat_DarkPanTile, 2=Mat_ChestnutRafter, 3=Mat_GiltOrnament
    acc = MeshAccumulator(obj_name, mats)
    rng = random.Random(round(width * 1000) + round(span * 100))

    tile_pitch = 0.195 if is_wall_coping else 0.212
    cols = max(6, round(width / tile_pitch))
    pitch = width / float(cols)
    courses = 2 if is_wall_coping else max(4, round(span / 0.255))

    def roof_pt(x: float, t: float, side: float) -> tuple[float, float, float]:
        # Classical Song/Ming catenary concave roof curve (反宇曲线) + 4-corner flying-eave lift (飞檐起翘)!
        sag = drop * (0.74 * t + 0.26 * (t ** 1.85))
        corner_ratio = abs(2.0 * x / max(0.2, width))
        lift_cap = 0.04 if is_wall_coping else min(span * 0.17, 0.21)
        corner_lift = lift_cap * (corner_ratio ** 3.2) * (t ** 1.55)
        flare_z = (0.0 if is_wall_coping else 0.045 * (corner_ratio ** 3.0) * (t ** 1.5))
        return (x, -sag + corner_lift, side * (t * span + flare_z))

    for side in (-1.0, 1.0):
        # 1. Solid Double-Sided Under-Roof Wooden Sheathing Deck (实木望板层, eliminates shadow light-leaks!)
        #    + Beveled chestnut flying rafters (飞椽) + 连檐木 batten!
        segs_deck = max(8, cols // 2)
        deck_drop = -0.012 if is_wall_coping else -0.022
        deck_thick = 0.022 if is_wall_coping else 0.032
        for sd in range(segs_deck):
            xa = -width * 0.5 + width * (sd / float(segs_deck))
            xb = -width * 0.5 + width * ((sd + 1) / float(segs_deck))
            p00 = roof_pt(xa, 0.0, side)
            p01 = roof_pt(xa, 0.992, side)
            p11 = roof_pt(xb, 0.992, side)
            p10 = roof_pt(xb, 0.0, side)
            t00 = gvec(p00[0], p00[1] + deck_drop, p00[2])
            t01 = gvec(p01[0], p01[1] + deck_drop, p01[2])
            t11 = gvec(p11[0], p11[1] + deck_drop, p11[2])
            t10 = gvec(p10[0], p10[1] + deck_drop, p10[2])
            b00 = gvec(p00[0], p00[1] + deck_drop - deck_thick, p00[2])
            b01 = gvec(p01[0], p01[1] + deck_drop - deck_thick, p01[2])
            b11 = gvec(p11[0], p11[1] + deck_drop - deck_thick, p11[2])
            b10 = gvec(p10[0], p10[1] + deck_drop - deck_thick, p10[2])
            if side > 0:
                acc.add_quad(t00, t01, t11, t10, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=2)
                acc.add_quad(b10, b11, b01, b00, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=2)
            else:
                acc.add_quad(t10, t11, t01, t00, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=2)
                acc.add_quad(b00, b01, b11, b10, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=2)

        if not is_wall_coping:
            # Continuous 连檐木 eave batten just under tile lips
            segs_b = max(8, cols // 2)
            for sb in range(segs_b):
                xa = -width * 0.5 + width * (sb / float(segs_b))
                xb = -width * 0.5 + width * ((sb + 1) / float(segs_b))
                pa = roof_pt(xa, 0.985, side)
                pb = roof_pt(xb, 0.985, side)
                v0 = gvec(pa[0], pa[1] + 0.005, pa[2])
                v1 = gvec(pa[0], pa[1] - 0.032, pa[2])
                v2 = gvec(pb[0], pb[1] - 0.032, pb[2])
                v3 = gvec(pb[0], pb[1] + 0.005, pb[2])
                if side > 0:
                    acc.add_quad(v0, v1, v2, v3, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=2)
                else:
                    acc.add_quad(v3, v2, v1, v0, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=2)

            # Rhythmic row of projecting wooden flying rafters (飞椽)!
            for c_i in range(cols + 1):
                rx = -width * 0.5 + c_i * pitch
                p_in = roof_pt(rx, 0.80, side)
                p_out = roof_pt(rx, 1.022, side)
                rw = 0.022
                rh = 0.023
                dy_r = -0.034
                a0 = gvec(p_in[0] - rw, p_in[1] + dy_r, p_in[2])
                a1 = gvec(p_in[0] + rw, p_in[1] + dy_r, p_in[2])
                b0 = gvec(p_out[0] - rw, p_out[1] + dy_r, p_out[2])
                b1 = gvec(p_out[0] + rw, p_out[1] + dy_r, p_out[2])
                b0_low = gvec(p_out[0] - rw, p_out[1] + dy_r - rh * 2.0, p_out[2])
                b1_low = gvec(p_out[0] + rw, p_out[1] + dy_r - rh * 2.0, p_out[2])
                a0_low = gvec(p_in[0] - rw, p_in[1] + dy_r - rh * 2.0, p_in[2])
                a1_low = gvec(p_in[0] + rw, p_in[1] + dy_r - rh * 2.0, p_in[2])
                if side > 0:
                    acc.add_quad(b0, b0_low, b1_low, b1, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=3)
                    acc.add_quad(a0_low, b0_low, b1_low, a1_low, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=2)
                    acc.add_quad(a0, a0_low, b0_low, b0, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=2)
                    acc.add_quad(b1, b1_low, a1_low, a1, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=2)
                else:
                    acc.add_quad(b1, b1_low, b0_low, b0, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=3)
                    acc.add_quad(a1_low, b1_low, b0_low, a0_low, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=2)
                    acc.add_quad(b0, b0_low, a0_low, a0, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=2)
                    acc.add_quad(a1, a1_low, b1_low, b1, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=2)

        # 2. Concave Pan-Tile Valleys (板瓦沟, baked deep trough AO) + Eave Triangular Drip-Tiles (尖滴水)!
        for c_i in range(cols):
            xl = -width * 0.5 + c_i * pitch
            xr = xl + pitch
            xm = (xl + xr) * 0.5
            for r_i in range(courses):
                t0 = r_i / float(courses)
                t1 = (r_i + 1) / float(courses) + 0.018
                step_up = 0.009 * (1.0 - r_i / float(courses))
                p_tl = roof_pt(xl, t0, side)
                p_tm = roof_pt(xm, t0, side)
                p_tr = roof_pt(xr, t0, side)
                p_bl = roof_pt(xl, t1, side)
                p_bm = roof_pt(xm, t1, side)
                p_br = roof_pt(xr, t1, side)
                vl0 = gvec(p_tl[0], p_tl[1] + 0.014, p_tl[2])
                vm0 = gvec(p_tm[0], p_tm[1] + 0.001, p_tm[2])
                vr0 = gvec(p_tr[0], p_tr[1] + 0.014, p_tr[2])
                vl1 = gvec(p_bl[0], p_bl[1] + 0.019 + step_up, p_bl[2])
                vm1 = gvec(p_bm[0], p_bm[1] + 0.005 + step_up, p_bm[2])
                vr1 = gvec(p_br[0], p_br[1] + 0.019 + step_up, p_br[2])
                c_edge = (0.72, 0.80, 0.78, 1.0)
                c_trough = (0.88, 0.94, 0.92, 1.0)
                if side > 0:
                    acc.add_quad(vl0, vl1, vm1, vm0, [(0, 0), (0, 1), (0.5, 1), (0.5, 0)], mat_idx=1, cols=[c_edge, c_edge, c_trough, c_trough], smooth=True)
                    acc.add_quad(vm0, vm1, vr1, vr0, [(0.5, 0), (0.5, 1), (1, 1), (1, 0)], mat_idx=1, cols=[c_trough, c_trough, c_edge, c_edge], smooth=True)
                else:
                    acc.add_quad(vm0, vm1, vl1, vl0, [(0, 0), (0, 1), (0.5, 1), (0.5, 0)], mat_idx=1, cols=[c_trough, c_trough, c_edge, c_edge], smooth=True)
                    acc.add_quad(vr0, vr1, vm1, vm0, [(0.5, 0), (0.5, 1), (1, 1), (1, 0)], mat_idx=1, cols=[c_edge, c_edge, c_trough, c_trough], smooth=True)

            # Pointed Triangular Drip-Tile (滴水瓦) hanging down at eave end of each valley!
            pe_l = roof_pt(xl + pitch * 0.14, 1.015, side)
            pe_r = roof_pt(xr - pitch * 0.14, 1.015, side)
            pe_m = roof_pt(xm, 1.036, side)
            dl = gvec(pe_l[0], pe_l[1] + 0.014, pe_l[2])
            dr = gvec(pe_r[0], pe_r[1] + 0.014, pe_r[2])
            dtip = gvec(pe_m[0], pe_m[1] - (0.032 if is_wall_coping else 0.056), pe_m[2])
            if side > 0:
                acc.add_tri(dl, dtip, dr, [(0.2, 0.2), (0.5, 0.9), (0.8, 0.2)], mat_idx=0, col=(0.88, 0.96, 0.94, 1.0))
            else:
                acc.add_tri(dr, dtip, dl, [(0.2, 0.2), (0.5, 0.9), (0.8, 0.2)], mat_idx=0, col=(0.88, 0.96, 0.94, 1.0))

        # 3. Bold 3D Semi-Cylindrical Segmented Barrel-Tile Ridges (半圆琉璃筒瓦垄) + Round 瓦当 Medallions!
        barrel_r = 0.040 if is_wall_coping else 0.052
        barrel_h = 0.044 if is_wall_coping else 0.064
        arc_steps = 6
        for c_i in range(cols + 1):
            bx = -width * 0.5 + c_i * pitch
            col_seed = rng.uniform(0.93, 1.0)
            for r_i in range(courses):
                t_hi = r_i / float(courses)
                t_lo = (r_i + 1) / float(courses) + 0.024
                p_hi = roof_pt(bx, t_hi, side)
                p_lo = roof_pt(bx, t_lo, side)
                y_hi_off = 0.008
                y_lo_off = 0.024
                for a_s in range(arc_steps):
                    ang0 = math.pi * (1.0 - a_s / float(arc_steps))
                    ang1 = math.pi * (1.0 - (a_s + 1) / float(arc_steps))
                    ox0, oy0 = math.cos(ang0) * barrel_r, math.sin(ang0) * barrel_h
                    ox1, oy1 = math.cos(ang1) * barrel_r, math.sin(ang1) * barrel_h
                    crown0 = 0.72 + 0.28 * math.sin(ang0)
                    crown1 = 0.72 + 0.28 * math.sin(ang1)
                    c_hi0 = (col_seed * crown0 * 0.86, col_seed * crown0 * 0.92, col_seed * crown0 * 0.90, 1.0)
                    c_lo0 = (col_seed * crown0, min(1.0, col_seed * crown0 * 1.03), min(1.0, col_seed * crown0 * 1.01), 1.0)
                    c_lo1 = (col_seed * crown1, min(1.0, col_seed * crown1 * 1.03), min(1.0, col_seed * crown1 * 1.01), 1.0)
                    c_hi1 = (col_seed * crown1 * 0.86, col_seed * crown1 * 0.92, col_seed * crown1 * 0.90, 1.0)
                    q0 = gvec(p_hi[0] + ox0, p_hi[1] + y_hi_off + oy0, p_hi[2])
                    q1 = gvec(p_lo[0] + ox0, p_lo[1] + y_lo_off + oy0, p_lo[2])
                    q2 = gvec(p_lo[0] + ox1, p_lo[1] + y_lo_off + oy1, p_lo[2])
                    q3 = gvec(p_hi[0] + ox1, p_hi[1] + y_hi_off + oy1, p_hi[2])
                    u0, u1 = a_s / float(arc_steps), (a_s + 1) / float(arc_steps)
                    if side > 0:
                        acc.add_quad(q0, q1, q2, q3, [(u0, 0.02), (u0, 0.98), (u1, 0.98), (u1, 0.02)], mat_idx=0, cols=[c_hi0, c_lo0, c_lo1, c_hi1], smooth=True)
                    else:
                        acc.add_quad(q3, q2, q1, q0, [(u0, 0.02), (u0, 0.98), (u1, 0.98), (u1, 0.02)], mat_idx=0, cols=[c_hi1, c_lo1, c_lo0, c_hi0], smooth=True)

            # Sculpted Circular Lotus 瓦当 (Wadang Eave-End Disc) capping the bottom of every barrel ridge!
            pe = roof_pt(bx, 1.024, side)
            wc_y = pe[1] + 0.022
            wc_z = pe[2] + side * 0.010
            center_boss = gvec(pe[0], wc_y, wc_z + side * 0.018)
            disc_segs = 8
            w_rad = barrel_r * 1.08
            for ds in range(disc_segs):
                a0 = (2.0 * math.pi * ds) / disc_segs
                a1 = (2.0 * math.pi * (ds + 1)) / disc_segs
                r0 = gvec(pe[0] + math.cos(a0) * w_rad, wc_y + math.sin(a0) * w_rad, pe[2])
                r1 = gvec(pe[0] + math.cos(a1) * w_rad, wc_y + math.sin(a1) * w_rad, pe[2])
                if side > 0:
                    acc.add_tri(center_boss, r0, r1, [(0.5, 0.5), (0.2, 0.2), (0.8, 0.2)], mat_idx=0, col=(1.0, 1.0, 0.98, 1.0))
                else:
                    acc.add_tri(center_boss, r1, r0, [(0.5, 0.5), (0.2, 0.2), (0.8, 0.2)], mat_idx=0, col=(1.0, 1.0, 0.98, 1.0))

    # 4. Multi-Tiered Stacked Main Ridge (叠涩正脊) + Upturned Chiwen Finials (正脊鸱吻) + Corner 垂脊 & 走兽!
    ridge_segs = max(8, cols // 2)
    for rs in range(ridge_segs):
        xa = -width * 0.52 + (width * 1.04) * (rs / float(ridge_segs))
        xb = -width * 0.52 + (width * 1.04) * ((rs + 1) / float(ridge_segs))
        xm = (xa + xb) * 0.5
        ya = roof_pt(xm, 0.0, 1.0)[1]
        acc.add_beveled_box(xm, ya + 0.055, 0.0, (xb - xa) + 0.004, 0.075, 0.14 if not is_wall_coping else 0.10, bevel=0.016, mat_idx=1)
        acc.add_beveled_box(xm, ya + 0.115, 0.0, (xb - xa) + 0.006, 0.052, 0.105 if not is_wall_coping else 0.08, bevel=0.014, mat_idx=0)

    if not is_wall_coping:
        for sx in (-1.0, 1.0):
            # Sculpted Upturned Chiwen (鸱吻龙尾吻兽) at both ends of main ridge!
            rx_end = sx * (width * 0.51)
            acc.add_beveled_box(rx_end, 0.19, 0.0, 0.15, 0.20, 0.16, bevel=0.025, mat_idx=0, tilt_x=-sx * 0.25)
            acc.add_beveled_box(rx_end + sx * 0.06, 0.32, 0.0, 0.11, 0.18, 0.12, bevel=0.022, mat_idx=0, tilt_x=sx * 0.35)
            # Gable bargeboard (博风板) + Corner ridges (垂脊) + 3 Glazed Roof Beasts (仙人走兽)!
            for sz in (-1.0, 1.0):
                for seg_k in range(5):
                    tk0 = seg_k / 5.0
                    tk1 = (seg_k + 1) / 5.0
                    pk = roof_pt(sx * width * 0.5, (tk0 + tk1) * 0.5, sz)
                    acc.add_beveled_box(pk[0], pk[1] + 0.052, pk[2], 0.10, 0.065, span * 0.22, bevel=0.015, mat_idx=0)
                    # Dark chestnut gable 博风板 under outer verge
                    acc.add_beveled_box(pk[0] - sx * 0.015, pk[1] - 0.045, pk[2], 0.045, 0.11, span * 0.22, bevel=0.008, mat_idx=2)
                # 3 miniature glazed roof beasts (仙人走兽) near upturned flying-eave corner!
                for beast_i, bt in enumerate([0.74, 0.85, 0.95]):
                    bp = roof_pt(sx * width * 0.5, bt, sz)
                    bh = 0.095 - beast_i * 0.012
                    acc.add_beveled_box(bp[0], bp[1] + 0.085 + bh * 0.4, bp[2], 0.065, bh, 0.075, bevel=0.015, mat_idx=0)

    return acc.finish_object((0.0, 0.0, 0.0))


def export_courtyard_roofs() -> str:
    clear_scene()
    mats = [
        make_mat("Mat_CeladonGlaze", (0.20, 0.62, 0.56, 1.0), rough=0.22, metal=0.08),
        make_mat("Mat_DarkPanTile", (0.09, 0.24, 0.26, 1.0), rough=0.52, metal=0.04),
        make_mat("Mat_ChestnutRafter", (0.28, 0.12, 0.09, 1.0), rough=0.58, metal=0.0),
        make_mat("Mat_GiltOrnament", (0.76, 0.58, 0.28, 1.0), rough=0.34, metal=0.65),
    ]
    build_single_glazed_roof("Roof_TrainingHall", 7.62, 1.44, 0.63, mats, is_wall_coping=False)
    build_single_glazed_roof("Roof_WestGallery", 3.91, 0.85, 0.46, mats, is_wall_coping=False)
    build_single_glazed_roof("Roof_WestGalleryApproach", 3.58, 0.85, 0.46, mats, is_wall_coping=False)
    build_single_glazed_roof("Roof_GardenGate", 2.77, 0.72, 0.49, mats, is_wall_coping=False)
    build_single_glazed_roof("Roof_GardenWall_A", 2.63, 0.30, 0.15, mats, is_wall_coping=True)
    build_single_glazed_roof("Roof_GardenWall_B", 3.61, 0.30, 0.15, mats, is_wall_coping=True)

    out_path = OUT_DIR / "courtyard_roofs.glb"
    bpy.ops.export_scene.gltf(
        filepath=str(out_path),
        export_format="GLB",
        export_yup=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=True,
        export_materials="EXPORT",
    )
    return out_path.name


# ==============================================================================
# 2. COURTYARD STONEWORK (.glb): 大小错缝古法大青石 + 御道条石 + 祥云丹陛地雕 + 莲瓣柱础
# ==============================================================================
def export_courtyard_stonework() -> tuple[str, list[tuple[float, float]]]:
    clear_scene()
    mat_stone = make_mat("Mat_QuarriedBluestone", (0.58, 0.60, 0.57, 1.0), rough=0.68)
    mat_cloud = make_mat("Mat_CarvedCloudStone", (0.62, 0.62, 0.58, 1.0), rough=0.62)
    mat_granite = make_mat("Mat_CarvedGranite", (0.50, 0.52, 0.49, 1.0), rough=0.72)

    paving = MeshAccumulator("Paving_AshlarAndPath", [mat_stone])
    rng = random.Random(10962026)

    # Terrace bounds: X in [-6.35 .. +6.05], Z in [-3.88 .. +3.78], stone top at Y = -0.007m
    left_x, right_x = -6.32, 6.02
    north_z, south_z = -3.85, 3.75
    joint = 0.022
    slab_h = 0.072
    base_cy = -0.007 - slab_h * 0.5

    crevice_points: list[tuple[float, float]] = []

    # 1. Perimeter Chamfered Border Curb Stones (四周压边长条路牙石, width = 0.28m)
    curb_w = 0.28
    # West & East curbs
    for side_x in (left_x + curb_w * 0.5, right_x - curb_w * 0.5):
        zc = north_z
        while zc < south_z - 0.05:
            seg_len = min(rng.choice([1.15, 1.38, 0.98]), south_z - zc)
            if seg_len > 0.18:
                tn = rng.uniform(0.92, 1.06)
                paving.add_beveled_box(
                    side_x, base_cy + 0.003, zc + seg_len * 0.5,
                    curb_w - joint, slab_h, seg_len - joint,
                    bevel=0.020, mat_idx=0, uv_scale=0.55,
                    col=(0.94 * tn, 0.96 * tn, 0.95 * tn, 1.0),
                )
            zc += seg_len

    # North & South curbs (leaving South Stair opening [-1.32 .. +0.84] clear)
    for row_z, skip_stair in ((north_z + curb_w * 0.5, False), (south_z - curb_w * 0.5, True)):
        xc = left_x + curb_w
        end_x = right_x - curb_w
        while xc < end_x - 0.05:
            if skip_stair and -1.35 < xc < 0.85:
                xc = 0.86
                continue
            max_step = (end_x - xc) if not (skip_stair and xc < -1.35) else (-1.35 - xc)
            seg_len = min(rng.choice([1.12, 1.34, 0.96]), max_step)
            if seg_len > 0.16:
                tn = rng.uniform(0.92, 1.06)
                paving.add_beveled_box(
                    xc + seg_len * 0.5, base_cy + 0.003, row_z,
                    seg_len - joint, slab_h, curb_w - joint,
                    bevel=0.020, mat_idx=0, uv_scale=0.55,
                    col=(0.95 * tn, 0.96 * tn, 0.94 * tn, 1.0),
                )
            xc += max(0.18, seg_len)

    # 2. Interior Varied Song/Ming Ashlar Courses + Wide Imperial Pathway Stones!
    # Reserve two Carved Cloud Relief Medallion cutouts:
    #   Inlay A (in front of TrainingHall steps): X in [-3.50 .. -1.82], Z in [-3.42 .. -2.14]
    #   Inlay B (in front of South Stairs):       X in [-1.08 .. +0.60], Z in [+2.18 .. +3.42]
    inlays = [
        (-3.50, -1.82, -3.42, -2.14),
        (-1.08, 0.60, 2.18, 3.42),
    ]

    def split_rect_around_inlays(x0: float, x1: float, z0: float, z1: float) -> list[tuple[float, float, float, float]]:
        rects = [(x0, x1, z0, z1)]
        for ix0, ix1, iz0, iz1 in inlays:
            next_rects: list[tuple[float, float, float, float]] = []
            for rx0, rx1, rz0, rz1 in rects:
                if rx1 <= ix0 + 0.004 or rx0 >= ix1 - 0.004 or rz1 <= iz0 + 0.004 or rz0 >= iz1 - 0.004:
                    next_rects.append((rx0, rx1, rz0, rz1))
                    continue
                if rx0 < ix0 - 0.04:
                    next_rects.append((rx0, ix0, rz0, rz1))
                if rx1 > ix1 + 0.04:
                    next_rects.append((ix1, rx1, rz0, rz1))
                cx_lo = max(rx0, ix0)
                cx_hi = min(rx1, ix1)
                if cx_hi - cx_lo > 0.04:
                    if rz0 < iz0 - 0.04:
                        next_rects.append((cx_lo, cx_hi, rz0, iz0))
                    if rz1 > iz1 + 0.04:
                        next_rects.append((cx_lo, cx_hi, iz1, rz1))
            rects = next_rects
        return rects

    inner_x0, inner_x1 = left_x + curb_w, right_x - curb_w
    inner_z0, inner_z1 = north_z + curb_w, south_z - curb_w

    # Varied course depths (breaks mechanical horizontal row spacing completely!)
    course_depths = [0.84, 0.68, 0.94, 0.76, 0.88, 0.72, 0.92, 0.66, 0.82]
    cz = inner_z0
    row_i = 0
    while cz < inner_z1 - 0.06:
        r_depth = min(course_depths[row_i % len(course_depths)], inner_z1 - cz)
        if r_depth < 0.24:
            r_depth = inner_z1 - cz
        z0, z1 = cz, cz + r_depth

        # Stagger starting X offset each course for authentic running ashlar bond (工字/错缝拼铺)!
        cx = inner_x0
        col_i = 0
        while cx < inner_x1 - 0.06:
            if col_i == 0 and (row_i % 2 == 1):
                pref_w = rng.choice([0.68, 0.82])
            elif abs(cx + 0.6 - (-0.24)) < 1.1:
                pref_w = rng.choice([1.48, 1.32, 1.18])
            else:
                pref_w = rng.choice([1.28, 0.94, 1.14, 0.82, 1.38])
            w_slab = min(pref_w, inner_x1 - cx)
            if inner_x1 - (cx + w_slab) < 0.32:
                w_slab = inner_x1 - cx

            x0, x1 = cx, cx + w_slab
            for sx0, sx1, sz0, sz1 in split_rect_around_inlays(x0, x1, z0, z1):
                if (sx1 - sx0) < 0.09 or (sz1 - sz0) < 0.09:
                    continue
                x_mid = (sx0 + sx1) * 0.5
                z_mid = (sz0 + sz1) * 0.5
                dy = rng.uniform(-0.0014, 0.0015)
                tx = rng.uniform(-0.0022, 0.0022)
                tz = rng.uniform(-0.0022, 0.0022)
                # Subtle, cohesive quarry mineral variation (avoids harsh sRGB patchwork!)
                tn = rng.uniform(0.955, 1.0)
                warm_bias = rng.uniform(-0.012, 0.012)
                scol = (min(1.0, tn + warm_bias), tn, min(1.0, tn - warm_bias * 0.8), 1.0)
                paving.add_beveled_box(
                    x_mid, base_cy + dy, z_mid,
                    max(0.08, (sx1 - sx0) - joint), slab_h, max(0.08, (sz1 - sz0) - joint),
                    bevel=0.022, mat_idx=0, uv_scale=0.46, col=scol, tilt_x=tx, tilt_z=tz,
                )

                # Record low-traffic perimeter stone joints for 3D crevice moss/grass sprouts!
                dist_center = math.hypot(x_mid - 0.1, z_mid - 0.1)
                if dist_center > 2.55 and rng.random() < 0.48:
                    crevice_points.append((round(sx1, 3), round(z_mid + rng.uniform(-0.20, 0.20), 3)))
                if (sz0 < -2.65 or sz1 > 2.65 or sx0 < -4.45 or sx1 > 4.25) and rng.random() < 0.42:
                    crevice_points.append((round(x_mid + rng.uniform(-0.28, 0.28), 3), round(sz1, 3)))

            cx += w_slab
            col_i += 1

        cz += r_depth
        row_i += 1

    paving.finish_object((0.0, 0.0, 0.0))

    # 3. Flush Inlaid Carved Auspicious Cloud-Scroll Medallion Stones (丹陛祥云浮雕地雕石 + 框石)!
    inlay_acc = MeshAccumulator("Paving_CarvedCloudInlay", [mat_cloud, mat_stone])
    for ix0, ix1, iz0, iz1 in inlays:
        icx = (ix0 + ix1) * 0.5
        icz = (iz0 + iz1) * 0.5
        frame_w = 0.115
        # 4 carved frame border bars around the inner cloud relief panel!
        inlay_acc.add_beveled_box(icx, base_cy + 0.002, iz0 + frame_w * 0.5, (ix1 - ix0) - joint, slab_h, frame_w - joint * 0.6, bevel=0.016, mat_idx=1, uv_scale=0.55, col=(0.98, 0.98, 0.96, 1.0))
        inlay_acc.add_beveled_box(icx, base_cy + 0.002, iz1 - frame_w * 0.5, (ix1 - ix0) - joint, slab_h, frame_w - joint * 0.6, bevel=0.016, mat_idx=1, uv_scale=0.55, col=(0.98, 0.98, 0.96, 1.0))
        mid_sz = (iz1 - iz0) - 2.0 * frame_w
        inlay_acc.add_beveled_box(ix0 + frame_w * 0.5, base_cy + 0.002, icz, frame_w - joint * 0.6, slab_h, mid_sz - joint * 0.6, bevel=0.016, mat_idx=1, uv_scale=0.55, col=(0.98, 0.98, 0.96, 1.0))
        inlay_acc.add_beveled_box(ix1 - frame_w * 0.5, base_cy + 0.002, icz, frame_w - joint * 0.6, slab_h, mid_sz - joint * 0.6, bevel=0.016, mat_idx=1, uv_scale=0.55, col=(0.98, 0.98, 0.96, 1.0))

        isx = (ix1 - ix0) - 2.0 * frame_w - joint * 0.8
        isz = (iz1 - iz0) - 2.0 * frame_w - joint * 0.8
        top_y = -0.0045
        p0 = gvec(icx - isx * 0.5 + 0.015, top_y, icz - isz * 0.5 + 0.015)
        p1 = gvec(icx - isx * 0.5 + 0.015, top_y, icz + isz * 0.5 - 0.015)
        p2 = gvec(icx + isx * 0.5 - 0.015, top_y, icz + isz * 0.5 - 0.015)
        p3 = gvec(icx + isx * 0.5 - 0.015, top_y, icz - isz * 0.5 + 0.015)
        inlay_acc.add_quad(p0, p1, p2, p3, [(0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.0)], mat_idx=0, col=(1.0, 1.0, 0.98, 1.0))
        inlay_acc.add_beveled_box(icx, base_cy - 0.001, icz, isx, slab_h, isz, bevel=0.016, mat_idx=1, uv_scale=0.5, col=(0.96, 0.97, 0.95, 1.0))
    inlay_acc.finish_object((0.0, 0.0, 0.0))

    # 3B. Rusticated Stacked Ashlar Planter Curbs (错缝叠砌花坛青石压顶池壁)!
    for p_name, pcx, pcz, p_len in [("Planter_Curb_West", -3.85, 3.42, 2.66), ("Planter_Curb_East", 3.00, 3.46, 2.50)]:
        p_acc = MeshAccumulator(p_name, [mat_granite])
        p_dep = 0.78
        wall_t = 0.13
        # Two courses of rusticated blocks + overhanging chamfered coping cap stones!
        for tier_i, (ty, th, overhang) in enumerate([(0.065, 0.13, 0.0), (0.195, 0.13, 0.0), (0.285, 0.062, 0.022)]):
            n_front = 5 if tier_i < 2 else 4
            seg_w = (p_len + overhang * 2.0) / float(n_front)
            for s_k in range(n_front):
                bx = -p_len * 0.5 - overhang + (s_k + 0.5) * seg_w
                for sz_sign in (-1.0, 1.0):
                    bz = sz_sign * (p_dep * 0.5 - wall_t * 0.5)
                    tn_p = 0.94 + 0.06 * ((s_k + tier_i) % 2)
                    p_acc.add_beveled_box(bx, ty, bz, seg_w - 0.014, th - 0.006, wall_t + overhang * 1.6, bevel=0.016, mat_idx=0, col=(tn_p, tn_p, tn_p * 0.98, 1.0))
            # Left & right end blocks
            end_z_span = p_dep - 2.0 * wall_t
            for sx_sign in (-1.0, 1.0):
                bx_e = sx_sign * (p_len * 0.5 - wall_t * 0.5)
                p_acc.add_beveled_box(bx_e, ty, 0.0, wall_t + overhang * 1.6, th - 0.006, end_z_span - 0.012, bevel=0.016, mat_idx=0, col=(0.96, 0.96, 0.94, 1.0))
        p_acc.finish_object((pcx, 0.0, pcz))

    # 4. Carved 12-Sided Lotus-Petal Column Plinth (雕花覆盆莲瓣石柱础)!
    plinth_acc = MeshAccumulator("Plinth_CarvedLotus", [mat_granite])
    plinth_acc.add_beveled_box(0.0, 0.032, 0.0, 0.42, 0.064, 0.42, bevel=0.018, mat_idx=0)
    segs = 12
    # Torus-like carved lotus cushion from y=0.064 to y=0.165
    rings = [
        (0.064, 0.195),
        (0.095, 0.212),
        (0.132, 0.185),
        (0.162, 0.138),
    ]
    for r_k in range(len(rings) - 1):
        y_a, rad_a = rings[r_k]
        y_b, rad_b = rings[r_k + 1]
        for s_i in range(segs):
            a0 = 2.0 * math.pi * s_i / segs
            a1 = 2.0 * math.pi * (s_i + 1) / segs
            # Subtle lotus-petal fluting on middle ring
            flute0 = 1.0 + (0.045 * math.cos(a0 * 6.0) if r_k == 1 else 0.0)
            flute1 = 1.0 + (0.045 * math.cos(a1 * 6.0) if r_k == 1 else 0.0)
            v0 = gvec(math.cos(a0) * rad_a * flute0, y_a, math.sin(a0) * rad_a * flute0)
            v1 = gvec(math.cos(a1) * rad_a * flute1, y_a, math.sin(a1) * rad_a * flute1)
            v2 = gvec(math.cos(a1) * rad_b, y_b, math.sin(a1) * rad_b)
            v3 = gvec(math.cos(a0) * rad_b, y_b, math.sin(a0) * rad_b)
            plinth_acc.add_quad(v0, v3, v2, v1, [(0, 0), (0, 1), (1, 1), (1, 0)], mat_idx=0, smooth=True)
    # Top cap disc
    top_c = gvec(0.0, 0.164, 0.0)
    for s_i in range(segs):
        a0 = 2.0 * math.pi * s_i / segs
        a1 = 2.0 * math.pi * (s_i + 1) / segs
        v0 = gvec(math.cos(a0) * 0.138, 0.162, math.sin(a0) * 0.138)
        v1 = gvec(math.cos(a1) * 0.138, 0.162, math.sin(a1) * 0.138)
        plinth_acc.add_tri(top_c, v1, v0, [(0.5, 0.5), (1, 0), (0, 0)], mat_idx=0, smooth=True)
    plinth_acc.finish_object((0.0, 0.0, 0.0))

    out_path = OUT_DIR / "courtyard_stonework.glb"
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
    return out_path.name, crevice_points


# ==============================================================================
# 3. COURTYARD BOTANICALS (.glb): 弧形弯草簇 + 石缝嫩芽 + 手绘花木交叉簇 + 青苔叠石
# ==============================================================================
def _add_curved_grass_blade(
    acc: MeshAccumulator,
    ox: float,
    oz: float,
    yaw: float,
    height: float,
    arch_dist: float,
    base_w: float,
    hue_var: float,
) -> None:
    segs = 4
    dx, dz = math.cos(yaw), math.sin(yaw)
    sx, sz = -dz, dx
    for s in range(segs):
        t0 = s / float(segs)
        t1 = (s + 1) / float(segs)
        # Graceful parabolic droop + tapering width to sharp tip!
        y0 = height * (t0 - 0.18 * (t0 ** 2.4))
        y1 = height * (t1 - 0.18 * (t1 ** 2.4))
        r0 = arch_dist * (t0 ** 1.65)
        r1 = arch_dist * (t1 ** 1.65)
        w0 = base_w * (1.0 - t0 * 0.88)
        w1 = base_w * (1.0 - t1 * 0.96)

        c0 = (t0, hue_var, 0.18 + 0.82 * t0, 1.0)
        c1 = (t1, hue_var, 0.18 + 0.82 * t1, 1.0)

        p00 = gvec(ox + dx * r0 - sx * w0, y0, oz + dz * r0 - sz * w0)
        p01 = gvec(ox + dx * r0 + sx * w0, y0, oz + dz * r0 + sz * w0)
        p11 = gvec(ox + dx * r1 + sx * w1, y1, oz + dz * r1 + sz * w1)
        p10 = gvec(ox + dx * r1 - sx * w1, y1, oz + dz * r1 - sz * w1)
        acc.add_quad(
            p00, p10, p11, p01,
            [(0.0, t0), (0.0, t1), (1.0, t1), (1.0, t0)],
            mat_idx=0, cols=[c0, c1, c1, c0], smooth=True,
        )


def _build_crossed_flora_cluster(
    name: str,
    uv_rect: tuple[float, float, float, float],
    width: float,
    height: float,
    wings: int,
    mat: bpy.types.Material,
) -> bpy.types.Object:
    acc = MeshAccumulator(name, [mat])
    u0, v0, u1, v1 = uv_rect
    um = (u0 + u1) * 0.5
    for w_i in range(wings):
        ang = math.pi * w_i / float(wings) + 0.28
        dx, dz = math.cos(ang) * width * 0.5, math.sin(ang) * width * 0.5
        # Gently curved 2-panel V/arch wing so sprite cards catch 3D light volumetrically!
        bend_x, bend_z = -math.sin(ang) * 0.045, math.cos(ang) * 0.045
        b_l = gvec(-dx, 0.0, -dz)
        b_m = gvec(bend_x, 0.0, bend_z)
        b_r = gvec(dx, 0.0, dz)
        t_l = gvec(-dx * 1.12, height, -dz * 1.12)
        t_m = gvec(bend_x * 1.4, height * 1.03, bend_z * 1.4)
        t_r = gvec(dx * 1.12, height, dz * 1.12)
        # Blender UV (0,0) is bottom-left; glTF exporter flips V -> 1-V automatically!
        # For top quadrant [0.01..0.49] in image space -> Blender V is [1-v1 .. 1-v0]: bottom=1-v1, top=1-v0!
        bv_bot = 1.0 - v1
        bv_top = 1.0 - v0
        acc.add_quad(b_l, t_l, t_m, b_m, [(u0, bv_bot), (u0, bv_top), (um, bv_top), (um, bv_bot)], mat_idx=0, smooth=True)
        acc.add_quad(b_m, t_m, t_r, b_r, [(um, bv_bot), (um, bv_top), (u1, bv_top), (u1, bv_bot)], mat_idx=0, smooth=True)
    return acc.finish_object((0.0, 0.0, 0.0))


def _build_mossy_boulder(
    name: str,
    rx: float,
    ry: float,
    rz: float,
    seed: int,
    mat: bpy.types.Material,
) -> bpy.types.Object:
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1.0)
    uv_layer = bm.loops.layers.uv.new("UVMap")
    col_layer = bm.loops.layers.color.new("Col")
    rng = random.Random(seed)
    offsets = [(rng.uniform(0, 10), rng.uniform(0, 10), rng.uniform(0, 10)) for _ in range(4)]

    for v in bm.verts:
        px, py, pz = v.co.x, v.co.y, v.co.z
        # Multi-frequency organic Taihu/stream rock displacement
        disp = 1.0
        for idx, (ox, oy, oz) in enumerate(offsets):
            freq = 1.6 + idx * 1.25
            amp = 0.22 / (idx + 1.0)
            disp += math.sin(px * freq + ox) * math.cos(py * freq + oy) * math.sin(pz * freq + oz) * amp
        gx = px * rx * disp
        gy = max(-0.04, (pz * 0.5 + 0.42) * ry * disp)  # Flatten bottom to sit naturally in soil!
        gz = py * rz * disp
        v.co = gvec(gx, gy, gz)

    for f in bm.faces:
        f.smooth = True
        for loop in f.loops:
            # Blender Z is Godot Y!
            gy_val = loop.vert.co.z
            moss = max(0.0, min(1.0, (gy_val / max(0.15, ry) - 0.25) * 1.35))
            loop[uv_layer].uv = (loop.vert.co.x * 0.8 + 0.5, loop.vert.co.y * 0.8 + 0.5)
            loop[col_layer] = (moss, moss, 0.5 + 0.5 * moss, 1.0)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(mat)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return obj


def _build_swaying_bamboo_grove(
    name: str,
    mats: list[bpy.types.Material],
) -> bpy.types.Object:
    """Builds a 7-stalk 3D Segmented Emerald Bamboo Grove (分节修竹丛: 翠竹竿 + 竹节环 + 细枝 + 垂叶簇).
    Wind encoding in Blender UV:
      - u = leaf_flutter (0.0 on culm/node/twig -> pure smooth cantilevered stem bend; 0..1 along leaf blade)
      - v = h_norm in [0..1] (height / 3.4; glTF exports 1-v, so Godot `1.0 - UV.y` recovers exact h_norm!)
    Material indices: 0=Mat_BambooCulm, 1=Mat_BambooLeaf
    """
    acc = MeshAccumulator(name, mats)
    rng = random.Random(202607)
    max_ref_h = 3.40

    stalks = [
        (0.00, 0.00, 3.15, 0.22, 0.10, 0.026),
        (-0.24, 0.14, 2.75, -0.18, 0.18, 0.023),
        (0.22, -0.15, 2.95, 0.28, -0.12, 0.024),
        (-0.14, -0.24, 2.38, -0.14, -0.20, 0.020),
        (0.28, 0.19, 2.52, 0.24, 0.22, 0.021),
        (-0.34, -0.05, 1.98, -0.26, 0.06, 0.018),
        (0.08, 0.28, 2.18, 0.12, 0.26, 0.019),
    ]

    segs_ring = 6
    internodes = 7
    for bx, bz, height, lean_x, lean_z, base_r in stalks:
        culm_hue = rng.uniform(0.35, 0.85)
        for seg_i in range(internodes):
            t0 = seg_i / float(internodes)
            t1 = (seg_i + 1) / float(internodes)
            y0 = height * t0
            y1 = height * t1
            x0 = bx + lean_x * (t0 ** 1.7)
            z0 = bz + lean_z * (t0 ** 1.7)
            x1 = bx + lean_x * (t1 ** 1.7)
            z1 = bz + lean_z * (t1 ** 1.7)
            r0 = base_r * (1.0 - 0.58 * t0)
            r1 = base_r * (1.0 - 0.58 * t1)
            v0 = min(1.0, y0 / max_ref_h)
            v1 = min(1.0, y1 / max_ref_h)

            c_lo = (0.72, 0.85 + 0.12 * culm_hue, 0.68, 1.0)
            c_hi = (0.86, 0.96, 0.78, 1.0)
            for k in range(segs_ring):
                a0 = 2.0 * math.pi * k / segs_ring
                a1 = 2.0 * math.pi * (k + 1) / segs_ring
                p00 = gvec(x0 + math.cos(a0) * r0, y0, z0 + math.sin(a0) * r0)
                p01 = gvec(x0 + math.cos(a1) * r0, y0, z0 + math.sin(a1) * r0)
                p11 = gvec(x1 + math.cos(a1) * r1, y1, z1 + math.sin(a1) * r1)
                p10 = gvec(x1 + math.cos(a0) * r1, y1, z1 + math.sin(a0) * r1)
                acc.add_quad(
                    p00, p10, p11, p01,
                    [(0.0, v0), (0.0, v1), (0.0, v1), (0.0, v0)],
                    mat_idx=0, cols=[c_lo, c_hi, c_hi, c_lo], smooth=True,
                )

            # Raised Bamboo Node Collar Ring (竹节凸环) between internodes!
            if 0 < seg_i < internodes:
                nr = r0 * 1.24
                nh = 0.014
                c_node = (0.48, 0.62, 0.44, 1.0)
                for k in range(segs_ring):
                    a0 = 2.0 * math.pi * k / segs_ring
                    a1 = 2.0 * math.pi * (k + 1) / segs_ring
                    q00 = gvec(x0 + math.cos(a0) * nr, y0 - nh, z0 + math.sin(a0) * nr)
                    q01 = gvec(x0 + math.cos(a1) * nr, y0 - nh, z0 + math.sin(a1) * nr)
                    q11 = gvec(x0 + math.cos(a1) * nr, y0 + nh, z0 + math.sin(a1) * nr)
                    q10 = gvec(x0 + math.cos(a0) * nr, y0 + nh, z0 + math.sin(a0) * nr)
                    acc.add_quad(q00, q10, q11, q01, [(0.0, v0), (0.0, v0), (0.0, v0), (0.0, v0)], mat_idx=0, col=c_node, smooth=True)

            # Sprout graceful lanceolate bamboo leaf fans from upper internode joints (seg_i >= 2)!
            if seg_i >= 2:
                n_fans = 3 if seg_i < internodes - 1 else 5
                for f_i in range(n_fans):
                    f_yaw = (2.0 * math.pi * f_i / n_fans) + seg_i * 1.15 + rng.uniform(-0.35, 0.35)
                    fx, fz = math.cos(f_yaw), math.sin(f_yaw)
                    branch_len = rng.uniform(0.16, 0.34)
                    tip_bx = x1 + fx * branch_len
                    tip_by = y1 + rng.uniform(0.02, 0.12)
                    tip_bz = z1 + fz * branch_len
                    vb = min(1.0, tip_by / max_ref_h)
                    # 4 pointed lanceolate leaves fanning from each twig tip!
                    for lf_k in range(4):
                        lyaw = f_yaw + (lf_k - 1.5) * 0.44 + rng.uniform(-0.10, 0.10)
                        ldx, ldz = math.cos(lyaw), math.sin(lyaw)
                        lsx, lsz = -ldz, ldx
                        llen = rng.uniform(0.24, 0.42)
                        lw = rng.uniform(0.028, 0.044)
                        droop = rng.uniform(-0.14, -0.03)
                        root_p = gvec(tip_bx, tip_by, tip_bz)
                        mid_l = gvec(tip_bx + ldx * llen * 0.44 - lsx * lw, tip_by + 0.025, tip_bz + ldz * llen * 0.44 - lsz * lw)
                        mid_r = gvec(tip_bx + ldx * llen * 0.44 + lsx * lw, tip_by + 0.025, tip_bz + ldz * llen * 0.44 + lsz * lw)
                        tip_p = gvec(tip_bx + ldx * llen, tip_by + droop, tip_bz + ldz * llen)
                        lhue = rng.uniform(0.2, 0.95)
                        c_r = (0.15, lhue, 0.45, 1.0)
                        c_m = (0.55, lhue, 0.78, 1.0)
                        c_t = (1.00, lhue, 1.00, 1.0)
                        acc.add_quad(
                            root_p, mid_l, tip_p, mid_r,
                            [(0.0, vb), (0.48, vb), (1.0, vb), (0.48, vb)],
                            mat_idx=1, cols=[c_r, c_m, c_t, c_m], smooth=True,
                        )

    return acc.finish_object((0.0, 0.0, 0.0))


def _add_painterly_canopy_pad(
    acc: MeshAccumulator,
    cx: float,
    cy: float,
    cz: float,
    rad_w: float,
    rad_h: float,
    yaw: float,
    pitch: float,
    uv_rect: tuple[float, float, float, float],
    mat_idx: int,
    rng: random.Random,
) -> None:
    """Adds a volumetric 3D arched canopy fan cluster (umbrella dome + crossed side-skirts)
    mapped to `wuxia_canopy_atlas.webp` (Q0 pine needle fans or Q1 autumn maple sprays).
    Vertex COLOR encodes: R = tip flutter weight (0.15..1.0), G = sun/hue variation, B = AO shade (0.45..1.0).
    """
    u0, v0, u1, v1 = uv_rect
    um = (u0 + u1) * 0.5
    vm_img = (v0 + v1) * 0.5
    # Blender glTF exporter flips V -> 1 - V automatically!
    bv_bot = 1.0 - v1
    bv_mid = 1.0 - vm_img
    bv_top = 1.0 - v0

    cyaw, syaw = math.cos(yaw), math.sin(yaw)
    cp, sp = math.cos(pitch), math.sin(pitch)

    def lpt(lx: float, ly: float, lz: float) -> Vector:
        # Pitch around local X, then yaw around Y
        py = ly * cp - lz * sp
        pz = ly * sp + lz * cp
        wx = cx + lx * cyaw + pz * syaw
        wy = cy + py
        wz = cz - lx * syaw + pz * cyaw
        return gvec(wx, wy, wz)

    hue_v = rng.uniform(0.25, 0.92)
    c_base = (0.18, hue_v, 0.52, 1.0)
    c_mid = (0.58, hue_v, 0.82, 1.0)
    c_tip = (1.00, hue_v, 1.00, 1.0)

    # 1. Gently arched 4-panel 3D umbrella fan card (catches overhead & angled sun!)
    hw = rad_w * 0.5
    arch_z = rad_w * 0.14
    b_l = lpt(-hw * 0.72, -rad_h * 0.12, -arch_z * 0.4)
    b_c = lpt(0.0, -rad_h * 0.06, arch_z * 0.5)
    b_r = lpt(hw * 0.72, -rad_h * 0.12, -arch_z * 0.4)
    m_l = lpt(-hw * 1.02, rad_h * 0.44, -arch_z * 0.2)
    m_c = lpt(0.0, rad_h * 0.54, arch_z)
    m_r = lpt(hw * 1.02, rad_h * 0.44, -arch_z * 0.2)
    t_l = lpt(-hw * 0.94, rad_h * 0.96, -arch_z * 0.6)
    t_c = lpt(0.0, rad_h * 1.04, arch_z * 0.35)
    t_r = lpt(hw * 0.94, rad_h * 0.96, -arch_z * 0.6)

    acc.add_quad(b_l, m_l, m_c, b_c, [(u0, bv_bot), (u0, bv_mid), (um, bv_mid), (um, bv_bot)], mat_idx=mat_idx, cols=[c_base, c_mid, c_mid, c_base], smooth=True)
    acc.add_quad(b_c, m_c, m_r, b_r, [(um, bv_bot), (um, bv_mid), (u1, bv_mid), (u1, bv_bot)], mat_idx=mat_idx, cols=[c_base, c_mid, c_mid, c_base], smooth=True)
    acc.add_quad(m_l, t_l, t_c, m_c, [(u0, bv_mid), (u0, bv_top), (um, bv_top), (um, bv_mid)], mat_idx=mat_idx, cols=[c_mid, c_tip, c_tip, c_mid], smooth=True)
    acc.add_quad(m_c, t_c, t_r, m_r, [(um, bv_mid), (um, bv_top), (u1, bv_top), (u1, bv_mid)], mat_idx=mat_idx, cols=[c_mid, c_tip, c_tip, c_mid], smooth=True)

    # 2. Crossed tilted crown pad (prevents any flat-plane look from isometric overhead camera!)
    cy2, sy2 = math.cos(yaw + 1.18), math.sin(yaw + 1.18)

    def lpt2(lx: float, ly: float, lz: float) -> Vector:
        wx = cx + lx * cy2 + lz * sy2
        wy = cy + rad_h * 0.34 + ly
        wz = cz - lx * sy2 + lz * cy2
        return gvec(wx, wy, wz)

    hw2 = rad_w * 0.46
    d0 = lpt2(-hw2, -rad_h * 0.10, -hw2 * 0.65)
    d1 = lpt2(-hw2, rad_h * 0.28, hw2 * 0.65)
    d2 = lpt2(0.0, rad_h * 0.36, hw2 * 0.72)
    d3 = lpt2(0.0, -rad_h * 0.04, -hw2 * 0.58)
    d4 = lpt2(hw2, rad_h * 0.28, hw2 * 0.65)
    d5 = lpt2(hw2, -rad_h * 0.10, -hw2 * 0.65)
    acc.add_quad(d0, d1, d2, d3, [(u0, bv_bot), (u0, bv_top), (um, bv_top), (um, bv_bot)], mat_idx=mat_idx, cols=[c_base, c_tip, c_tip, c_base], smooth=True)
    acc.add_quad(d3, d2, d4, d5, [(um, bv_bot), (um, bv_top), (u1, bv_top), (u1, bv_bot)], mat_idx=mat_idx, cols=[c_base, c_tip, c_tip, c_base], smooth=True)


def _build_overhanging_pine(
    name: str,
    mats: list[bpy.types.Material],
) -> bpy.types.Object:
    """Builds an Ancient Shu Overhanging Guest-Greeting Pine (迎客悬挑苍松: 蟠曲龙鳞松干 + 伸展横枝 + 宋画扇形松针云片).
    Material indices: 0=Mat_PineBark, 1=Mat_PainterlyTreeCanopy (mapped to Q0 of wuxia_canopy_atlas.webp!)
    """
    acc = MeshAccumulator(name, mats)
    rng = random.Random(202609)
    max_ref_h = 3.80
    pine_uv = (0.010, 0.010, 0.490, 0.490)

    def add_tapered_limb(pts: list[tuple[float, float, float, float]]) -> None:
        ring_n = 8
        for i in range(len(pts) - 1):
            x0, y0, z0, r0 = pts[i]
            x1, y1, z1, r1 = pts[i + 1]
            w0 = min(1.0, max(0.0, (y0 - 0.15) / max_ref_h + math.hypot(x0, z0) * 0.08))
            w1 = min(1.0, max(0.0, (y1 - 0.15) / max_ref_h + math.hypot(x1, z1) * 0.08))
            for k in range(ring_n):
                a0 = 2.0 * math.pi * k / ring_n
                a1 = 2.0 * math.pi * (k + 1) / ring_n
                p00 = gvec(x0 + math.cos(a0) * r0, y0, z0 + math.sin(a0) * r0)
                p01 = gvec(x0 + math.cos(a1) * r0, y0, z0 + math.sin(a1) * r0)
                p11 = gvec(x1 + math.cos(a1) * r1, y1, z1 + math.sin(a1) * r1)
                p10 = gvec(x1 + math.cos(a0) * r1, y1, z1 + math.sin(a0) * r1)
                acc.add_quad(p00, p10, p11, p01, [(0.0, w0), (0.0, w1), (0.0, w1), (0.0, w0)], mat_idx=0, smooth=True)

    trunk_pts = [
        (0.00, -0.05, 0.00, 0.22),
        (-0.08, 0.55, -0.05, 0.17),
        (0.12, 1.35, 0.08, 0.135),
        (0.42, 2.15, 0.24, 0.105),
        (0.68, 2.85, 0.36, 0.072),
        (0.82, 3.35, 0.42, 0.036),
    ]
    add_tapered_limb(trunk_pts)

    boughs = [
        [(0.12, 1.38, 0.08, 0.095), (0.68, 1.52, 0.42, 0.062), (1.38, 1.46, 0.78, 0.028)],
        [(0.28, 1.82, 0.16, 0.085), (-0.42, 2.02, 0.38, 0.052), (-0.98, 2.08, 0.62, 0.024)],
        [(0.42, 2.18, 0.24, 0.082), (1.05, 2.34, 0.12, 0.050), (1.68, 2.28, 0.06, 0.022)],
        [(0.56, 2.56, 0.30, 0.068), (0.32, 2.78, -0.45, 0.042), (0.18, 2.86, -0.95, 0.020)],
        [(0.72, 2.95, 0.38, 0.058), (1.18, 3.16, 0.64, 0.032)],
    ]

    pad_anchors: list[tuple[float, float, float, float]] = [(0.84, 3.28, 0.44, 1.25)]
    for b_pts in boughs:
        add_tapered_limb(b_pts)
        mid_p = b_pts[len(b_pts) // 2]
        end_p = b_pts[-1]
        pad_anchors.append((mid_p[0], mid_p[1] - 0.02, mid_p[2], 1.05))
        pad_anchors.append((end_p[0], end_p[1] - 0.04, end_p[2], 1.28))

    for idx_p, (px, py, pz, pr) in enumerate(pad_anchors):
        base_yaw = idx_p * 0.92 + rng.uniform(-0.2, 0.2)
        _add_painterly_canopy_pad(acc, px, py, pz, pr * 1.12, pr * 0.78, base_yaw, 0.32, pine_uv, 1, rng)
        _add_painterly_canopy_pad(acc, px + 0.14 * math.cos(base_yaw), py + 0.16, pz + 0.14 * math.sin(base_yaw), pr * 0.92, pr * 0.66, base_yaw + 1.85, 0.42, pine_uv, 1, rng)

    return acc.finish_object((0.0, 0.0, 0.0))


def _build_pine_umbrella_cluster(name: str, mat: bpy.types.Material) -> bpy.types.Object:
    """Standalone multi-tiered Song-painting pine-needle crown cluster to upgrade procedural pine crowns."""
    acc = MeshAccumulator(name, [mat])
    rng = random.Random(202615)
    pine_uv = (0.010, 0.010, 0.490, 0.490)
    tiers = [
        (0.0, 0.38, 0.0, 1.38, 0.92, 0.28),
        (-0.42, 0.08, 0.28, 1.18, 0.80, 0.36),
        (0.44, 0.12, 0.24, 1.16, 0.78, 0.34),
        (0.04, 0.16, -0.42, 1.14, 0.78, 0.38),
    ]
    for idx, (tx, ty, tz, rw, rh, pt) in enumerate(tiers):
        _add_painterly_canopy_pad(acc, tx, ty, tz, rw, rh, idx * 1.45 + 0.3, pt, pine_uv, 0, rng)
    return acc.finish_object((0.0, 0.0, 0.0))


def _build_autumn_maple_tree(name: str, mats: list[bpy.types.Material]) -> bpy.types.Object:
    """Gnarled Shu Mountain Autumn Crimson-Gold Maple Tree (蜀山霜叶丹枫树).
    Material indices: 0=Mat_PineBark, 1=Mat_PainterlyTreeCanopy (Q1 of wuxia_canopy_atlas.webp!)
    """
    acc = MeshAccumulator(name, mats)
    rng = random.Random(202621)
    maple_uv = (0.510, 0.010, 0.990, 0.490)

    def add_limb(pts: list[tuple[float, float, float, float]]) -> None:
        ring_n = 7
        for i in range(len(pts) - 1):
            x0, y0, z0, r0 = pts[i]
            x1, y1, z1, r1 = pts[i + 1]
            for k in range(ring_n):
                a0 = 2.0 * math.pi * k / ring_n
                a1 = 2.0 * math.pi * (k + 1) / ring_n
                p00 = gvec(x0 + math.cos(a0) * r0, y0, z0 + math.sin(a0) * r0)
                p01 = gvec(x0 + math.cos(a1) * r0, y0, z0 + math.sin(a1) * r0)
                p11 = gvec(x1 + math.cos(a1) * r1, y1, z1 + math.sin(a1) * r1)
                p10 = gvec(x1 + math.cos(a0) * r1, y1, z1 + math.sin(a0) * r1)
                acc.add_quad(p00, p10, p11, p01, [(0.0, 0.5), (0.0, 0.8), (0.0, 0.8), (0.0, 0.5)], mat_idx=0, smooth=True)

    add_limb([
        (0.0, -0.05, 0.0, 0.16),
        (0.05, 0.65, 0.04, 0.125),
        (-0.04, 1.35, 0.10, 0.095),
        (0.14, 2.05, 0.18, 0.062),
        (0.24, 2.68, 0.22, 0.028),
    ])
    maple_limbs = [
        [(-0.02, 1.28, 0.09, 0.072), (-0.58, 1.72, 0.34, 0.042), (-1.05, 1.98, 0.52, 0.020)],
        [(0.06, 1.52, 0.12, 0.068), (0.68, 1.92, 0.38, 0.040), (1.16, 2.15, 0.56, 0.018)],
        [(0.10, 1.85, 0.15, 0.056), (-0.34, 2.34, -0.36, 0.032), (-0.68, 2.62, -0.62, 0.016)],
        [(0.16, 2.12, 0.18, 0.050), (0.56, 2.52, -0.28, 0.028)],
    ]
    canopy_pts = [(0.24, 2.58, 0.22, 1.28)]
    for ml in maple_limbs:
        add_limb(ml)
        canopy_pts.append((ml[1][0], ml[1][1] - 0.04, ml[1][2], 1.12))
        canopy_pts.append((ml[-1][0], ml[-1][1] - 0.06, ml[-1][2], 1.24))

    for idx_m, (mx, my, mz, mr) in enumerate(canopy_pts):
        yaw = idx_m * 1.15 + 0.25
        _add_painterly_canopy_pad(acc, mx, my, mz, mr * 1.08, mr * 0.86, yaw, 0.26, maple_uv, 1, rng)
        _add_painterly_canopy_pad(acc, mx, my + 0.14, mz, mr * 0.88, mr * 0.72, yaw + 1.65, 0.38, maple_uv, 1, rng)

    return acc.finish_object((0.0, 0.0, 0.0))


def _build_vista_and_critter_cards(mat_canopy: bpy.types.Material) -> None:
    """Builds exact UV-mapped 3D meshes for Distant Shu Peaks (Q2), Hinged Butterfly Wings (Q3A), and Soaring Crane (Q3B)."""
    # 1. Vista_ShuMountainCard (Q2: u in [0.010..0.492], v in [0.510..0.992], curved panoramic crag!)
    m_acc = MeshAccumulator("Vista_ShuMountainCard", [mat_canopy])
    u0, v0, u1, v1 = 0.010, 0.510, 0.492, 0.992
    bv_bot, bv_top = 1.0 - v1, 1.0 - v0
    segs = 6
    w_card, h_card = 6.0, 5.2
    for s in range(segs):
        t0, t1 = s / float(segs), (s + 1) / float(segs)
        x0, x1 = (t0 - 0.5) * w_card, (t1 - 0.5) * w_card
        z0 = -math.sin(t0 * math.pi) * 0.55
        z1 = -math.sin(t1 * math.pi) * 0.55
        uu0, uu1 = u0 + (u1 - u0) * t0, u0 + (u1 - u0) * t1
        m_acc.add_quad(
            gvec(x0, 0.0, z0), gvec(x0, h_card, z0), gvec(x1, h_card, z1), gvec(x1, 0.0, z1),
            [(uu0, bv_bot), (uu0, bv_top), (uu1, bv_top), (uu1, bv_bot)],
            mat_idx=0, smooth=True,
        )
    m_acc.finish_object((0.0, 0.0, 0.0))

    # 2. Critter_ButterflyWingL & Critter_ButterflyWingR (Q3A hinged along X=0 body axis!)
    bu_l, bu_mid, bu_r = 0.512, 0.625, 0.738
    bv_b, bv_t = 1.0 - 0.918, 1.0 - 0.650
    wing_w, wing_len = 0.115, 0.165
    wl = MeshAccumulator("Critter_ButterflyWingL", [mat_canopy])
    wl.add_quad(
        gvec(-wing_w, 0.0, wing_len * 0.5), gvec(-wing_w, 0.0, -wing_len * 0.5),
        gvec(0.0, 0.0, -wing_len * 0.5), gvec(0.0, 0.0, wing_len * 0.5),
        [(bu_l, bv_b), (bu_l, bv_t), (bu_mid, bv_t), (bu_mid, bv_b)],
        mat_idx=0, smooth=True,
    )
    wl.finish_object((0.0, 0.0, 0.0))

    wr = MeshAccumulator("Critter_ButterflyWingR", [mat_canopy])
    wr.add_quad(
        gvec(0.0, 0.0, wing_len * 0.5), gvec(0.0, 0.0, -wing_len * 0.5),
        gvec(wing_w, 0.0, -wing_len * 0.5), gvec(wing_w, 0.0, wing_len * 0.5),
        [(bu_mid, bv_b), (bu_mid, bv_t), (bu_r, bv_t), (bu_r, bv_b)],
        mat_idx=0, smooth=True,
    )
    wr.finish_object((0.0, 0.0, 0.0))

    # 3. Critter_SoaringCrane (Q3B: u in [0.756..0.992], v in [0.590..0.875], hinged V-dihedral wings!)
    cu_l, cu_m, cu_r = 0.756, 0.874, 0.992
    cv_b, cv_t = 1.0 - 0.880, 1.0 - 0.585
    cw, cl = 0.58, 0.76
    crane = MeshAccumulator("Critter_SoaringCrane", [mat_canopy])
    # Left & right wings with graceful dihedral lift (COLOR.r = 1.0 at wingtips for slow shader wingbeat!)
    c_body = (0.0, 1.0, 1.0, 1.0)
    c_wtip = (1.0, 1.0, 1.0, 1.0)
    crane.add_quad(
        gvec(-cw, 0.08, cl * 0.5), gvec(-cw, 0.08, -cl * 0.5),
        gvec(0.0, 0.0, -cl * 0.5), gvec(0.0, 0.0, cl * 0.5),
        [(cu_l, cv_b), (cu_l, cv_t), (cu_m, cv_t), (cu_m, cv_b)],
        mat_idx=0, cols=[c_wtip, c_wtip, c_body, c_body], smooth=True,
    )
    crane.add_quad(
        gvec(0.0, 0.0, cl * 0.5), gvec(0.0, 0.0, -cl * 0.5),
        gvec(cw, 0.08, -cl * 0.5), gvec(cw, 0.08, cl * 0.5),
        [(cu_m, cv_b), (cu_m, cv_t), (cu_r, cv_t), (cu_r, cv_b)],
        mat_idx=0, cols=[c_body, c_body, c_wtip, c_wtip], smooth=True,
    )
    crane.finish_object((0.0, 0.0, 0.0))


def export_courtyard_botanicals() -> str:
    clear_scene()
    mat_grass = make_mat("Mat_WindGrass", (0.28, 0.52, 0.24, 1.0), rough=0.68)
    mat_flora = make_mat("Mat_PainterlyFlora", (1.0, 1.0, 1.0, 1.0), rough=0.72)
    mat_rock = make_mat("Mat_MossyBoulder", (0.42, 0.45, 0.40, 1.0), rough=0.78)
    mat_bamboo_culm = make_mat("Mat_BambooCulm", (0.30, 0.50, 0.28, 1.0), rough=0.36)
    mat_bamboo_leaf = make_mat("Mat_BambooLeaf", (0.24, 0.48, 0.25, 1.0), rough=0.62)
    mat_pine_bark = make_mat("Mat_PineBark", (0.26, 0.17, 0.13, 1.0), rough=0.88)
    mat_tree_canopy = make_mat("Mat_PainterlyTreeCanopy", (1.0, 1.0, 1.0, 1.0), rough=0.68)

    rng = random.Random(889911)

    # 1. Lush 22-blade Curved 3D Meadow Grass & Herb Clump (风动弧形丰茂草甸簇)
    clump = MeshAccumulator("Grass_MeadowClump", [mat_grass])
    for b_i in range(22):
        yaw = (2.0 * math.pi * b_i) / 22.0 + rng.uniform(-0.20, 0.20)
        dist_r = rng.uniform(0.0, 0.145)
        ox, oz = math.cos(yaw) * dist_r, math.sin(yaw) * dist_r
        is_basal = (b_i % 5 == 0)
        h = rng.uniform(0.11, 0.21) if is_basal else rng.uniform(0.19, 0.36)
        arch = rng.uniform(0.12, 0.24) if is_basal else rng.uniform(0.11, 0.26)
        bw = rng.uniform(0.028, 0.042) if is_basal else rng.uniform(0.022, 0.035)
        _add_curved_grass_blade(clump, ox, oz, yaw, h, arch, bw, rng.random())
    clump.finish_object((0.0, 0.0, 0.0))

    # 1B. Sculpted Velvet Moss Turf Mound (深翠苔藓草甸垫土层)
    mound_bm = bmesh.new()
    bmesh.ops.create_icosphere(mound_bm, subdivisions=2, radius=1.0)
    m_uv = mound_bm.loops.layers.uv.new("UVMap")
    m_col = mound_bm.loops.layers.color.new("Col")
    for v in mound_bm.verts:
        px, py, pz = v.co.x, v.co.y, v.co.z
        rip = 1.0 + 0.14 * math.sin(px * 3.1 + 0.5) * math.cos(py * 2.7 - 0.3)
        gx = px * 0.92 * rip
        gy = max(-0.02, pz * 0.11 * rip)
        gz = py * 0.78 * rip
        v.co = gvec(gx, gy, gz)
    for f in mound_bm.faces:
        f.smooth = True
        for loop in f.loops:
            top_f = max(0.0, min(1.0, loop.vert.co.z / 0.10))
            loop[m_uv].uv = (loop.vert.co.x * 0.5 + 0.5, loop.vert.co.y * 0.5 + 0.5)
            loop[m_col] = (0.75 + 0.25 * top_f, 0.85 + 0.15 * top_f, 0.72 + 0.28 * top_f, 1.0)
    bmesh.ops.recalc_face_normals(mound_bm, faces=mound_bm.faces)
    mound_mesh = bpy.data.meshes.new("Moss_VelvetMound")
    mound_bm.to_mesh(mound_mesh)
    mound_bm.free()
    mound_mesh.materials.append(mat_rock)
    mound_obj = bpy.data.objects.new("Moss_VelvetMound", mound_mesh)
    bpy.context.collection.objects.link(mound_obj)

    # 2. Delicate 7-blade Stone-Crevice Sprout Tuft (石缝微草嫩芽)
    crevice = MeshAccumulator("Grass_CreviceTuft", [mat_grass])
    for b_i in range(7):
        yaw = (2.0 * math.pi * b_i) / 7.0 + rng.uniform(-0.3, 0.3)
        ox = rng.uniform(-0.035, 0.035)
        oz = rng.uniform(-0.012, 0.012)
        h = rng.uniform(0.075, 0.155)
        arch = rng.uniform(0.045, 0.095)
        _add_curved_grass_blade(crevice, ox, oz, yaw, h, arch, 0.012, rng.random())
    crevice.finish_object((0.0, 0.0, 0.0))

    # 3. 4 Hand-Painted Wuxia Botanical 3D Clusters (mapped to wuxia_flora_atlas.webp quadrants)
    _build_crossed_flora_cluster("Flora_Orchid", (0.01, 0.01, 0.49, 0.49), 0.56, 0.54, 3, mat_flora)
    _build_crossed_flora_cluster("Flora_Fern", (0.51, 0.01, 0.99, 0.49), 0.62, 0.52, 3, mat_flora)
    _build_crossed_flora_cluster("Flora_Osmanthus", (0.01, 0.51, 0.49, 0.99), 0.64, 0.62, 3, mat_flora)
    _build_crossed_flora_cluster("Flora_Wildflower", (0.51, 0.51, 0.99, 0.99), 0.54, 0.48, 3, mat_flora)

    # 4. Sculpted Mossy Garden Boulders & River-Pebble Cluster
    _build_mossy_boulder("Boulder_MossyTaihu_A", 0.46, 0.42, 0.36, 3101, mat_rock)
    _build_mossy_boulder("Boulder_MossyTaihu_B", 0.32, 0.26, 0.28, 5203, mat_rock)

    pebbles = MeshAccumulator("Boulder_PebbleCluster", [mat_rock])
    for px, pz, pr, ph in [(-0.14, 0.04, 0.09, 0.055), (0.08, -0.06, 0.11, 0.065), (0.19, 0.09, 0.075, 0.045), (-0.03, 0.15, 0.08, 0.048), (-0.18, -0.11, 0.065, 0.040)]:
        pebbles.add_beveled_box(px, ph * 0.4, pz, pr * 1.9, ph, pr * 1.6, bevel=ph * 0.42, mat_idx=0, col=(0.55, 0.65, 0.52, 1.0))
    pebbles.finish_object((0.0, 0.0, 0.0))

    # 5. Living 3D Segmented Bamboo, Painterly Guest-Greeting Pine, Pine Crown Cluster, Autumn Maple & Vista/Critters!
    _build_swaying_bamboo_grove("Bamboo_SwayingGrove", [mat_bamboo_culm, mat_bamboo_leaf])
    _build_overhanging_pine("Pine_OverhangingBough", [mat_pine_bark, mat_tree_canopy])
    _build_pine_umbrella_cluster("Pine_CanopyUmbrellaCluster", mat_tree_canopy)
    _build_autumn_maple_tree("Maple_AutumnTree", [mat_pine_bark, mat_tree_canopy])
    _build_vista_and_critter_cards(mat_tree_canopy)

    out_path = OUT_DIR / "courtyard_botanicals.glb"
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
    return out_path.name


# ==============================================================================
# 4. COURTYARD ARCHITECTURE & WUXIA PROPS (.glb):
#    雕花莲柱石栏 + 聽松武院匾额 + 精车朱漆圆柱 + 雕花雀替斗拱 + 步步锦花窗 + 美人靠 + 六角流苏宫灯 + 演武拒马木栅
# ==============================================================================
def _add_cylinder_y(
    acc: MeshAccumulator,
    cx: float,
    y0: float,
    y1: float,
    cz: float,
    r0: float,
    r1: float,
    segs: int,
    mat_idx: int,
    col: tuple[float, float, float, float] = (1.0, 1.0, 1.0, 1.0),
    cap_ends: bool = False,
) -> None:
    for k in range(segs):
        a0 = 2.0 * math.pi * k / segs
        a1 = 2.0 * math.pi * (k + 1) / segs
        p00 = gvec(cx + math.cos(a0) * r0, y0, cz + math.sin(a0) * r0)
        p01 = gvec(cx + math.cos(a1) * r0, y0, cz + math.sin(a1) * r0)
        p11 = gvec(cx + math.cos(a1) * r1, y1, cz + math.sin(a1) * r1)
        p10 = gvec(cx + math.cos(a0) * r1, y1, cz + math.sin(a0) * r1)
        acc.add_quad(p00, p10, p11, p01, [(k / float(segs), 0.0), (k / float(segs), 1.0), ((k + 1) / float(segs), 1.0), ((k + 1) / float(segs), 0.0)], mat_idx=mat_idx, col=col, smooth=True)
    if cap_ends and r1 > 0.002:
        top_c = gvec(cx, y1, cz)
        for k in range(segs):
            a0 = 2.0 * math.pi * k / segs
            a1 = 2.0 * math.pi * (k + 1) / segs
            v0 = gvec(cx + math.cos(a0) * r1, y1, cz + math.sin(a0) * r1)
            v1 = gvec(cx + math.cos(a1) * r1, y1, cz + math.sin(a1) * r1)
            acc.add_tri(top_c, v1, v0, [(0.5, 0.5), (1.0, 0.0), (0.0, 0.0)], mat_idx=mat_idx, col=col, smooth=False)


def export_courtyard_architecture_props() -> str:
    clear_scene()
    mat_granite = make_mat("Mat_CarvedGranite", (0.52, 0.54, 0.51, 1.0), rough=0.70)
    mat_lacquer = make_mat("Mat_LacquerWood", (0.28, 0.11, 0.09, 1.0), rough=0.42)
    mat_gilt = make_mat("Mat_GiltOrnament", (0.82, 0.64, 0.28, 1.0), rough=0.28, metal=0.78)
    mat_plaque = make_mat("Mat_PlaqueFace", (1.0, 1.0, 1.0, 1.0), rough=0.34, metal=0.25)
    mat_silk = make_mat("Mat_LanternSilk", (0.95, 0.55, 0.28, 1.0), rough=0.55)
    mat_crimson = make_mat("Mat_CrimsonCord", (0.72, 0.14, 0.12, 1.0), rough=0.62)
    mat_pine_log = make_mat("Mat_PineTimber", (0.48, 0.34, 0.22, 1.0), rough=0.78)
    mat_rope = make_mat("Mat_HempRope", (0.62, 0.52, 0.36, 1.0), rough=0.88)

    # 1. Rail_CarvedStoneBalustrade (雕花莲花望柱云纹寻杖石栏杆, fits EastGardenRail Z in [-1.96..+1.96])
    rail = MeshAccumulator("Rail_CarvedStoneBalustrade", [mat_granite])
    # Molded Sumeru base curb (须弥座地栿)
    rail.add_beveled_box(0.0, 0.055, 0.0, 0.36, 0.11, 3.96, bevel=0.018, mat_idx=0, col=(0.90, 0.92, 0.90, 1.0))
    rail.add_beveled_box(0.0, 0.125, 0.0, 0.28, 0.045, 3.88, bevel=0.012, mat_idx=0, col=(0.96, 0.97, 0.95, 1.0))
    # 3 Carved Lotus-Finial Posts (莲花头望柱 at z = -1.78, 0.0, +1.78)
    for pz in (-1.78, 0.0, 1.78):
        rail.add_beveled_box(0.0, 0.38, pz, 0.22, 0.48, 0.22, bevel=0.020, mat_idx=0, col=(0.95, 0.96, 0.94, 1.0))
        rail.add_beveled_box(0.0, 0.635, pz, 0.26, 0.048, 0.26, bevel=0.012, mat_idx=0, col=(1.0, 1.0, 0.98, 1.0))
        # 12-sided carved lotus bud finial (覆莲宝珠柱头)
        lotus_profile = [(0.66, 0.085), (0.70, 0.118), (0.75, 0.105), (0.80, 0.058), (0.84, 0.008)]
        for r_i in range(len(lotus_profile) - 1):
            _add_cylinder_y(rail, 0.0, lotus_profile[r_i][0], lotus_profile[r_i + 1][0], pz, lotus_profile[r_i][1], lotus_profile[r_i + 1][1], 12, 0, col=(1.0, 1.0, 0.98, 1.0))
    # 2 Openwork Cloud-Lattice Bays (z = -0.89 and z = +0.89)
    for bz in (-0.89, 0.89):
        # Lower carved apron (华板) + middle rail + rounded handrail (寻杖)
        rail.add_beveled_box(0.0, 0.22, bz, 0.13, 0.14, 1.56, bevel=0.014, mat_idx=0, col=(0.88, 0.90, 0.88, 1.0))
        rail.add_beveled_box(0.0, 0.31, bz, 0.16, 0.042, 1.56, bevel=0.010, mat_idx=0, col=(0.95, 0.96, 0.94, 1.0))
        rail.add_beveled_box(0.0, 0.58, bz, 0.19, 0.075, 1.58, bevel=0.024, mat_idx=0, col=(1.0, 1.0, 0.98, 1.0))
        # Openwork carved central cloud medallion & ruyi spindles (透雕云纹净瓶栏板)
        rail.add_beveled_box(0.0, 0.445, bz, 0.11, 0.22, 0.34, bevel=0.018, mat_idx=0, col=(0.98, 0.99, 0.97, 1.0))
        for sub_z in (-0.52, -0.30, 0.30, 0.52):
            rail.add_beveled_box(0.0, 0.445, bz + sub_z, 0.085, 0.22, 0.068, bevel=0.012, mat_idx=0, col=(0.94, 0.95, 0.93, 1.0))
        rail.add_beveled_box(0.0, 0.445, bz, 0.075, 0.055, 1.54, bevel=0.010, mat_idx=0, col=(0.92, 0.94, 0.92, 1.0))
    rail.finish_object((0.0, 0.0, 0.0))

    # 2. Plaque_TingSongBoard (聽松武院雕金匾额, 1.62m x 0.58m, pitched slightly forward -8 deg)
    plaque = MeshAccumulator("Plaque_TingSongBoard", [mat_lacquer, mat_gilt, mat_plaque])
    pw, ph, pd = 1.62, 0.58, 0.075
    pitch_a = math.radians(8.5)
    cp_a, sp_a = math.cos(pitch_a), math.sin(pitch_a)

    def ppt(lx: float, ly: float, lz: float) -> Vector:
        # Tilt top (+ly) slightly toward +Z (courtyard viewer)!
        ry = ly * cp_a - lz * sp_a
        rz = ly * sp_a + lz * cp_a
        return gvec(lx, ry, rz)

    # Outer carved lacquer backing box + gilt corner bosses
    plaque.add_beveled_box(0.0, 0.0, -0.01, pw + 0.08, ph + 0.08, pd, bevel=0.018, mat_idx=0)
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            plaque.add_beveled_box(sx * (pw * 0.5 + 0.01), sy * (ph * 0.5 + 0.01), 0.025, 0.11, 0.11, 0.045, bevel=0.010, mat_idx=1)
        # Top gilt suspension brackets
        plaque.add_beveled_box(sx * 0.52, ph * 0.5 + 0.055, 0.0, 0.065, 0.09, 0.085, bevel=0.010, mat_idx=1)

    # Front UV-mapped relief calligraphy face (Blender V: 0.0 at bottom -ph/2, 1.0 at top +ph/2 -> glTF V: 0 at top!)
    f_z = pd * 0.5 + 0.008
    q_bl = ppt(-pw * 0.5, -ph * 0.5, f_z)
    q_tl = ppt(-pw * 0.5, ph * 0.5, f_z)
    q_tr = ppt(pw * 0.5, ph * 0.5, f_z)
    q_br = ppt(pw * 0.5, -ph * 0.5, f_z)
    plaque.add_quad(q_bl, q_tl, q_tr, q_br, [(0.0, 0.0), (0.0, 1.0), (1.0, 1.0), (1.0, 0.0)], mat_idx=2, smooth=False)
    plaque.finish_object((0.0, 0.0, 0.0))

    # 3. Column_TurnedLacquer (宋式梭柱朱漆圆柱 + 铜柱箍, unit height Y in [0..1.0])
    col_acc = MeshAccumulator("Column_TurnedLacquer", [mat_lacquer, mat_gilt])
    _add_cylinder_y(col_acc, 0.0, 0.00, 0.05, 0.0, 0.132, 0.128, 14, 1)  # Gilt brass foot collar (柱脚铜箍)
    _add_cylinder_y(col_acc, 0.0, 0.05, 0.68, 0.0, 0.125, 0.121, 14, 0)  # Lower entasis shaft
    _add_cylinder_y(col_acc, 0.0, 0.68, 0.95, 0.0, 0.121, 0.110, 14, 0)  # Upper梭柱 taper
    _add_cylinder_y(col_acc, 0.0, 0.95, 1.00, 0.0, 0.118, 0.118, 14, 1, cap_ends=True)  # Necking ring
    col_acc.finish_object((0.0, 0.0, 0.0))

    # 4. Bracket_CarvedQuetiDougong (宋明雕花雀替与一斗三升斗拱柱头科)
    dg = MeshAccumulator("Bracket_CarvedQuetiDougong", [mat_lacquer, mat_gilt])
    # Ludou (栌斗) + Huagong/Guagong cross-arms (华拱/瓜拱) + 3 Sandou (散斗)
    dg.add_beveled_box(0.0, 0.045, 0.0, 0.30, 0.09, 0.30, bevel=0.015, mat_idx=0)
    dg.add_beveled_box(0.0, 0.115, 0.0, 0.56, 0.068, 0.16, bevel=0.012, mat_idx=0)
    dg.add_beveled_box(0.0, 0.115, 0.0, 0.16, 0.068, 0.52, bevel=0.012, mat_idx=0)
    for sx in (-0.22, 0.0, 0.22):
        dg.add_beveled_box(sx, 0.168, 0.0, 0.11, 0.048, 0.18, bevel=0.008, mat_idx=1)
    for sz in (-0.20, 0.20):
        dg.add_beveled_box(0.0, 0.168, sz, 0.18, 0.048, 0.11, bevel=0.008, mat_idx=1)
    # Carved Openwork Scrolled Queti Wings (雕花云纹雀替) extending ±X under beam!
    for sx in (-1.0, 1.0):
        dg.add_beveled_box(sx * 0.25, -0.045, 0.0, 0.28, 0.075, 0.075, bevel=0.012, mat_idx=0)
        dg.add_beveled_box(sx * 0.19, -0.105, 0.0, 0.16, 0.065, 0.065, bevel=0.012, mat_idx=0)
        dg.add_beveled_box(sx * 0.34, -0.055, 0.0, 0.065, 0.065, 0.082, bevel=0.012, mat_idx=1)
    dg.finish_object((0.0, 0.0, 0.0))

    # 5. Window_IceCrackleLattice (步步锦剔透雕花木槅扇窗, 1.48m x 0.95m)
    win = MeshAccumulator("Window_IceCrackleLattice", [mat_lacquer, mat_gilt])
    ww, wh = 1.46, 0.92
    bar = 0.026
    win.add_beveled_box(0.0, wh * 0.5, 0.0, ww, 0.052, 0.068, bevel=0.008, mat_idx=0)
    win.add_beveled_box(0.0, -wh * 0.5, 0.0, ww, 0.052, 0.068, bevel=0.008, mat_idx=0)
    win.add_beveled_box(-ww * 0.5, 0.0, 0.0, 0.052, wh + 0.05, 0.068, bevel=0.008, mat_idx=0)
    win.add_beveled_box(ww * 0.5, 0.0, 0.0, 0.052, wh + 0.05, 0.068, bevel=0.008, mat_idx=0)
    # Stepped Bubujin (步步锦) muntins + central octagonal medallion!
    for vx in (-0.46, -0.22, 0.0, 0.22, 0.46):
        win.add_beveled_box(vx, 0.0, 0.01, bar, wh - 0.04, 0.036, bevel=0.005, mat_idx=0)
    for hy in (-0.28, 0.0, 0.28):
        win.add_beveled_box(0.0, hy, 0.01, ww - 0.04, bar, 0.036, bevel=0.005, mat_idx=0)
    # Central gilt ruyi floral boss & corner clasps
    win.add_beveled_box(0.0, 0.0, 0.022, 0.14, 0.14, 0.032, bevel=0.008, mat_idx=1)
    for sx in (-0.46, 0.46):
        for sy in (-0.28, 0.28):
            win.add_beveled_box(sx, sy, 0.020, 0.068, 0.068, 0.028, bevel=0.006, mat_idx=1)
    win.finish_object((0.0, 0.0, 0.0))

    # 6. Railing_SwanNeckMeirenkao (廊下鹅颈美人靠坐槛, width = 3.28m, Y in [0.18..0.82])
    mrk = MeshAccumulator("Railing_SwanNeckMeirenkao", [mat_lacquer, mat_gilt])
    mw = 3.28
    mrk.add_beveled_box(0.0, 0.24, 0.0, mw, 0.065, 0.12, bevel=0.010, mat_idx=0)
    mrk.add_beveled_box(0.0, 0.46, -0.04, mw, 0.075, 0.28, bevel=0.014, mat_idx=0)  # Seat bench plank
    mrk.add_beveled_box(0.0, 0.80, -0.17, mw, 0.068, 0.10, bevel=0.014, mat_idx=0)  # Top leaning rail
    # 9 Curved Swan-Neck Ribs (鹅颈弯枨) curving gracefully outward (-Z) then back!
    for r_i in range(-4, 5):
        rx = r_i * 0.36
        mrk.add_beveled_box(rx, 0.35, -0.01, 0.048, 0.20, 0.055, bevel=0.006, mat_idx=0)
        mrk.add_beveled_box(rx, 0.56, -0.13, 0.045, 0.20, 0.052, bevel=0.006, mat_idx=0, tilt_z=-0.38)
        mrk.add_beveled_box(rx, 0.71, -0.18, 0.045, 0.18, 0.052, bevel=0.006, mat_idx=0, tilt_z=0.22)
        if r_i % 2 == 0:
            mrk.add_beveled_box(rx, 0.63, -0.16, 0.056, 0.056, 0.062, bevel=0.006, mat_idx=1)
    mrk.finish_object((0.0, 0.0, 0.0))

    # 7. Lantern_HexPalace + Lantern_SilkTassel (六角飞檐宫灯 + 独立随风摆动流苏穗)
    lan = MeshAccumulator("Lantern_HexPalace", [mat_lacquer, mat_gilt, mat_silk])
    # Hanging chain rod from y=0.24 down to canopy y=0.14
    _add_cylinder_y(lan, 0.0, 0.12, 0.26, 0.0, 0.012, 0.012, 6, 1)
    # 6-sided upturned palace eave canopy (六角飞檐灯盖)
    _add_cylinder_y(lan, 0.0, 0.07, 0.14, 0.0, 0.195, 0.055, 6, 0)
    _add_cylinder_y(lan, 0.0, 0.135, 0.165, 0.0, 0.058, 0.018, 6, 1, cap_ends=True)
    # Glowing hexagonal silk core + 6 carved wooden corner struts + gilt Dragon-head eave spurs!
    _add_cylinder_y(lan, 0.0, -0.19, 0.07, 0.0, 0.118, 0.132, 6, 2)
    for k in range(6):
        ang = 2.0 * math.pi * k / 6.0
        kx, kz = math.cos(ang), math.sin(ang)
        lan.add_beveled_box(kx * 0.132, -0.06, kz * 0.132, 0.026, 0.28, 0.026, bevel=0.004, mat_idx=0)
        lan.add_beveled_box(kx * 0.195, 0.082, kz * 0.195, 0.036, 0.032, 0.036, bevel=0.006, mat_idx=1)
    # Lower carved wooden fretwork base + bottom gilt ring at y = -0.23
    _add_cylinder_y(lan, 0.0, -0.23, -0.185, 0.0, 0.088, 0.124, 6, 0)
    _add_cylinder_y(lan, 0.0, -0.255, -0.225, 0.0, 0.032, 0.055, 6, 1)
    lan.finish_object((0.0, 0.0, 0.0))

    tas = MeshAccumulator("Lantern_SilkTassel", [mat_crimson, mat_gilt])
    # Origin (0,0,0) at top suspension eyelet so rotating X/Z swings the tassel cleanly!
    _add_cylinder_y(tas, 0.0, -0.045, 0.0, 0.0, 0.010, 0.008, 6, 1)
    tas.add_beveled_box(0.0, -0.062, 0.0, 0.046, 0.032, 0.018, bevel=0.006, mat_idx=1)  # Gilt auspicious knot
    _add_cylinder_y(tas, 0.0, -0.105, -0.078, 0.0, 0.026, 0.016, 8, 1)  # Gilt tassel bell cap
    _add_cylinder_y(tas, 0.0, -0.265, -0.105, 0.0, 0.038, 0.022, 10, 0)  # Flared crimson silk fringe
    tas.finish_object((0.0, 0.0, 0.0))

    # 8. Prop_MartialPalisade (演武绑绳拒马松木栅 + 铜钉藤牌靶, replaces central BoxMesh 松木栅!)
    pal = MeshAccumulator("Prop_MartialPalisade", [mat_granite, mat_pine_log, mat_rope, mat_crimson, mat_gilt])
    # Twin chamfered bluestone anchor sockets at x = ±0.40
    for sx in (-0.40, 0.40):
        pal.add_beveled_box(sx, 0.065, 0.0, 0.22, 0.13, 0.28, bevel=0.018, mat_idx=0)
    # 5 Sharpened Debarked Pine Logs (削尖松木桩)
    stake_xs = [-0.40, -0.20, 0.0, 0.20, 0.40]
    stake_hs = [0.88, 0.78, 0.84, 0.78, 0.88]
    for idx_s, (sx, sh) in enumerate(zip(stake_xs, stake_hs)):
        _add_cylinder_y(pal, sx, 0.04, sh - 0.12, 0.0, 0.056, 0.048, 9, 1)
        _add_cylinder_y(pal, sx, sh - 0.12, sh, 0.0, 0.048, 0.006, 9, 1, cap_ends=True)  # Sharpened tip!
        # Hemp rope X-lashings at y=0.26 and y=0.60
        for ry in (0.26, 0.60):
            pal.add_beveled_box(sx, ry, 0.015, 0.125, 0.095, 0.135, bevel=0.018, mat_idx=2)
    # 2 Horizontal Split-Pine Crossbars
    for ry in (0.26, 0.60):
        pal.add_beveled_box(0.0, ry, 0.048, 0.98, 0.072, 0.058, bevel=0.012, mat_idx=1)
        pal.add_beveled_box(0.0, ry, -0.048, 0.94, 0.064, 0.052, bevel=0.012, mat_idx=1)
    # Central Hung Martial Target Shield (红漆铜钉演武圆盾靶, facing +Z & -Z so readable from any angle!)
    for sz_dir in (-1.0, 1.0):
        zz = sz_dir * 0.088
        pal.add_beveled_box(0.0, 0.45, zz, 0.34, 0.34, 0.032, bevel=0.045, mat_idx=3)
        pal.add_beveled_box(0.0, 0.45, zz + sz_dir * 0.016, 0.22, 0.22, 0.022, bevel=0.032, mat_idx=2)
        pal.add_beveled_box(0.0, 0.45, zz + sz_dir * 0.028, 0.09, 0.09, 0.024, bevel=0.016, mat_idx=4)
    pal.finish_object((0.0, 0.0, 0.0))

    out_path = OUT_DIR / "courtyard_architecture_props.glb"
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
    return out_path.name


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    roof_glb = export_courtyard_roofs()
    stone_glb, crevice_pts = export_courtyard_stonework()
    flora_glb = export_courtyard_botanicals()
    arch_glb = export_courtyard_architecture_props()

    # Save stone-crevice coordinate layout + asset provenance manifest (source.json)
    layout_path = OUT_DIR / "courtyard_crevices.json"
    layout_path.write_text(json.dumps({"crevice_points": crevice_pts[:185]}, indent=2) + "\n", encoding="utf-8")

    files_meta = {}
    for f in sorted(OUT_DIR.iterdir()):
        if f.is_file() and f.suffix in (".glb", ".webp", ".png", ".json") and f.name != "source.json":
            files_meta[f.name] = {
                "bytes": f.stat().st_size,
                "sha256": hashlib.sha256(f.read_bytes()).hexdigest(),
            }
    prov = {
        "purpose": "High-craft Blender 5.3 3D Song/Ming glazed barrel-tile roofs, varied 3D-chamfered ashlar bluestone courtyard paving & cloud medallions, carved stone balustrades, turned lacquer columns, dougong/queti brackets, TingSong temple plaque, hexagonal palace lanterns with tassels, martial palisade, painterly umbrella pines & autumn maples, vista peaks, critters, and 1024px PBR/painterly textures.",
        "generators": [
            "tools/generate_courtyard_pbr_textures.py",
            "tools/build_courtyard_blender_assets.py (Blender 5.3.0 headless)",
        ],
        "license": "Original procedural & vector-crafted Shu repository 3D/PBR assets.",
        "assets": files_meta,
    }
    (OUT_DIR / "source.json").write_text(json.dumps(prov, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Exported Blender 3D packages: {roof_glb}, {stone_glb} ({len(crevice_pts)} crevices), {flora_glb}, {arch_glb}")


if __name__ == "__main__":
    main()
