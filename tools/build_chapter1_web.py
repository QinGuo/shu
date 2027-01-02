#!/usr/bin/env python3
"""Stage and export a 3-pack Web release for Shu Chapter 1 (scenes/chapter1.tscn):

- index.pck (startup core): Chapter 1 mountain/town cultivation + all 3D HD-2D tactical battles
  (including Chengdu Wanli Bridge & Hangzhou West Lake 3D battlefields), Build/Codex/Save overlays.
- chengdu.pck (streamed on demand): Full 2D Chengdu City (54 districts, 105 residents, 24 stories).
- hangzhou.pck (streamed on demand): Full 2D Hangzhou City (54 Lin'an locations, 100 residents).
"""

import argparse
import hashlib
import html as html_lib
import json
import os
import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GODOT_BIN = shutil.which("godot") or "/opt/agent-creator/godot/bin/godot"

RES_REF_RE = re.compile(r'res://([A-Za-z0-9_./\-]+)')
IMPORTED_REF_RE = re.compile(r'res://(\.godot/imported/[^\s"\']+)')

CORE_SEEDS = [
    "scenes/chapter1.tscn",
    "games/chapter1_catalog.json",
    "assets/fonts/ShuCultivationEngineSerif.ttf",
    "assets/fonts/ShuChapter1Serif.otf",
    "assets/fonts/ShuCultivationSwordSerif.ttf",
    "assets/fonts/ShuChengduHUDSerif.ttf",
    "assets/art/icon.svg",
    "assets/art/battlefield_cover/sword-court.webp",
    "assets/art/battlefield_cover/pine-courtyard.webp",
    "assets/art/battlefield_cover/stone-bridge.webp",
    "assets/art/battlefield_cover/bamboo-path.webp",
    "assets/art/practice_cover/sword-court.webp",
    "assets/art/practice_cover/pine-courtyard.webp",
    "assets/art/practice_cover/stone-bridge.webp",
    "assets/art/practice_cover/bamboo-path.webp",
    "assets/art/ambient_life/birds.svg",
    "assets/art/ambient_life/orange-cat-painterly-v2.png",
    "assets/art/ambient_life/orange-cat-layout-v2.json",
    "assets/art/ambient_life/tingyu-cat-desk-v1.png",
    "assets/art/ambient_life/tingyu-cat-desk-layout-v1.json",
    "assets/art/ui/cat-pet-cursor-v2.svg",
    "assets/art/weather3/tingyu-clean-v3.png",
    "assets/art/weather3/bamboo-wind-v3.png",
    "assets/art/courtyard/mountain-gate-v1.png",
    "assets/art/courtyard/foliage-mask.svg",
    "assets/art/courtyard/distance-mask.svg",
    "assets/art/courtyard/exposed-rain-mask.svg",
    "assets/art/shanxia_stone_bridge/token-source.json",
    "assets/art/shanxia_stone_bridge/token-sample.png",
    "assets/art/shanxia_hd2d/player-walk.svg",
    "assets/art/shanxia_hd2d/tea-seller-walk.svg",
    "assets/art/town_painted_street/painted-street.png",
    "assets/art/jiang_sword_cycle/sets.json",
    "assets/data/tingyu_environment.json",
    "assets/data/weather.json",
    "assets/data/tingyu_ambient_life.json",
    "assets/data/courtyard_environment.json",
    "assets/data/courtyard_layout.json",
    "assets/data/courtyard_ambient_life.json",
    "assets/data/back_mountain_environment.json",
    "assets/data/tea-memory-layout.json",
    "assets/data/tea-pacing.json",
    "assets/data/tea-layout.json",
    "assets/data/sword_manuals.json",
    "scripts/chapter1/chengdu_wanli_hd2d_stage.gd",
    "scripts/chapter1/hangzhou_westlake_hd2d_stage.gd",
    "scripts/chapter1/wuxia_scenic_battle_stage.gd",
    "scripts/chapter1/chapter1_save_overlay.gd",
    "scripts/chapter1/chapter1_codex_overlay.gd",
    "scripts/chapter1/city_pack_streamer.gd",
]

CORE_DIRS = [
    "assets/audio/tingyu",
    "assets/audio/formation",
    "assets/audio/bridge",
    "assets/audio/mentor_pause",
    "assets/audio/mentor_practice_report",
    "assets/art/tea-memory",
    "assets/art/back_mountain_battle",
    "assets/art/chapter1_cast",
    "assets/art/xiake_ui",
    "assets/art/courtyard_3d",
    "assets/art/battle_stages_3d",
    "assets/art/battle_plates",
    "assets/art/occluder_masks",
    "games/shu_chapter1",
    "games/stream_study",
    "trunk",
]

SUBPACK_SHUSHAN_PLATES = {
    "assets/art/battle_plates/plate_shushan_cangjing.webp",
    "assets/art/battle_plates/plate_shushan_jianzhong.webp",
    "assets/art/battle_plates/plate_shushan_waterfall.webp",
    "assets/art/battle_plates/plate_shushan_snow_peak.webp",
    "assets/art/battle_plates/plate_shushan_alchemy.webp",
    "assets/art/battle_plates/plate_cangxuan_ruins.webp",
    "assets/art/battle_plates/plate_tianheng_summit.webp",
    "assets/art/battle_plates/plate_north_pass_snow.webp",
    "assets/art/battle_plates/plate_autumn_arena.webp",
    "assets/art/battle_plates/plate_qingcheng_gate.webp",
    "assets/art/battle_plates/plate_century_music_square.webp",
}
SUBPACK_CHENGDU_PLATES = {
    "assets/art/battle_plates/plate_chengdu_brocade.webp",
    "assets/art/battle_plates/plate_chengdu_wuhou.webp",
    "assets/art/battle_plates/plate_chengdu_caotang.webp",
    "assets/art/battle_plates/plate_chengdu_qingyang.webp",
    "assets/art/battle_plates/plate_chengdu_xuetao.webp",
}
SUBPACK_HANGZHOU_PLATES = {
    "assets/art/battle_plates/plate_hangzhou_lotus_yard.webp",
    "assets/art/battle_plates/plate_hangzhou_autumn_moon.webp",
    "assets/art/battle_plates/plate_hangzhou_huagang.webp",
    "assets/art/battle_plates/plate_hangzhou_leifeng.webp",
    "assets/art/battle_plates/plate_hangzhou_three_pools.webp",
}
ALL_SUBPACK_BATTLE_PLATES = SUBPACK_SHUSHAN_PLATES | SUBPACK_CHENGDU_PLATES | SUBPACK_HANGZHOU_PLATES

CORE_KEEP_BUSTS = {
    "jiang_smile.webp", "jiang_fierce.webp", "jiang_worried.webp",
    "yezhixian_smile.webp", "yezhixian_fierce.webp", "yezhixian_worried.webp",
    "tinglan_smile.webp", "tinglan_fierce.webp", "tinglan_worried.webp",
    "xiaotang_smile.webp", "xiaotang_fierce.webp", "xiaotang_worried.webp",
    "yunzhou_smile.webp", "yunzhou_fierce.webp", "yunzhou_worried.webp",
    "uncle_liu_smile.webp", "uncle_liu_fierce.webp", "uncle_liu_worried.webp",
    "tea_doctor_smile.webp", "tea_doctor_fierce.webp", "tea_doctor_worried.webp",
    "xuanxiao_smile.webp", "xuanxiao_fierce.webp", "xuanxiao_worried.webp",
    # Static preload(...) busts kept in core so Web startup never misses preloads:
    "luchenzhou_fierce.webp",
    "xieqingqiu_smile.webp",
    "cangyuan_fierce.webp",
    "guantao_smile.webp",
    "chuxi_smile.webp",
    "hongying_smile.webp",
}
SUBPACK_SWORD_ARTS_BUSTS = {
    f"assets/art/chapter1_cast/busts/{p.name}"
    for p in (ROOT / "assets/art/chapter1_cast/busts").glob("*.webp")
    if p.is_file() and p.name not in CORE_KEEP_BUSTS
}
RELOCATED_LEGACY_FONTS = {
    "assets/fonts/ShuDemoSerif.ttf",
    "assets/fonts/ShuDialogueLabSerif.ttf",
}
SUBPACK_SWORD_ARTS_EXTRA = {
    # Late-chapter / boss / heroine / villain / ally / rival / easter-egg pose atlases & normal maps (lossless split):
    "assets/art/chapter1_cast/hd2d_poses_heroines.webp",
    "assets/art/chapter1_cast/hd2d_poses_heroines_normal.webp",
    "assets/art/chapter1_cast/hd2d_poses_villains.webp",
    "assets/art/chapter1_cast/hd2d_poses_villains_normal.webp",
    "assets/art/chapter1_cast/hd2d_poses_allies.webp",
    "assets/art/chapter1_cast/hd2d_poses_allies_normal.webp",
    "assets/art/chapter1_cast/hd2d_poses_bosses.webp",
    "assets/art/chapter1_cast/hd2d_poses_bosses_normal.webp",
    "assets/art/chapter1_cast/hd2d_poses_rivals.webp",
    "assets/art/chapter1_cast/hd2d_poses_rivals_normal.webp",
    "assets/art/chapter1_cast/hd2d_poses_park_beasts.webp",
    "assets/art/chapter1_cast/hd2d_poses_park_beasts_normal.webp",
    "assets/art/chapter1_cast/hd2d_combat_poses_normal.webp",
    "assets/art/chapter1_cast/hd2d_poses_jiang_normal.webp",
    "assets/art/chapter1_cast/hd2d_martial_vfx_strips.webp",
    "assets/art/chapter1_cast/park_unified_cast_6.webp",
    "assets/art/chapter1_cast/park_unified_cast_6_normal.webp",
    "assets/art/chapter1_cast/moxiaosheng_locomotion.webp",
    "assets/art/chapter1_cast/moxiaosheng_locomotion_normal.webp",
    "assets/art/chapter1_cast/hongying_locomotion.webp",
    "assets/art/chapter1_cast/hongying_locomotion_normal.webp",
    "assets/art/chapter1_cast/xiaozhige_locomotion.webp",
    "assets/art/chapter1_cast/xiaozhige_locomotion_normal.webp",
    "assets/art/chapter1_cast/xiaotang_locomotion.webp",
    "assets/art/chapter1_cast/xiaotang_locomotion_normal.webp",
    "assets/art/chapter1_cast/ye_zhixian_locomotion.webp",
    "assets/art/chapter1_cast/ye_zhixian_locomotion_normal.webp",
    "assets/art/chapter1_cast/chuxi_locomotion.webp",
    "assets/art/chapter1_cast/chuxi_locomotion_normal.webp",
    "assets/art/chapter1_cast/yunzhou_locomotion.webp",
    "assets/art/chapter1_cast/yunzhou_locomotion_normal.webp",
    "assets/art/chapter1_cast/boss_xuanxiao.webp",
    "assets/art/chapter1_cast/boss_xuanxiao_normal.webp",
    "assets/art/chapter1_cast/boss_cangyuan.webp",
    "assets/art/chapter1_cast/boss_cangyuan_normal.webp",
    "assets/art/chapter1_cast/enemy_chengdu_artificer.webp",
    "assets/art/chapter1_cast/enemy_chengdu_artificer_normal.webp",
    "assets/art/chapter1_cast/enemy_jinjiang_archer.webp",
    "assets/art/chapter1_cast/enemy_jinjiang_archer_normal.webp",
    "assets/art/chapter1_cast/enemy_shushan_rival.webp",
    "assets/art/chapter1_cast/enemy_shushan_rival_normal.webp",
    "assets/art/chapter1_cast/enemy_xihu_swordsman.webp",
    "assets/art/chapter1_cast/enemy_xihu_swordsman_normal.webp",
    "assets/art/chapter1_cast/enemy_hangzhou_musician.webp",
    "assets/art/chapter1_cast/enemy_hangzhou_musician_normal.webp",
    "assets/art/chapter1_cast/enemy_cangxuan_guard.webp",
    "assets/art/chapter1_cast/enemy_cangxuan_guard_normal.webp",
    "assets/art/chapter1_cast/enemy_wentian_guardian.webp",
    "assets/art/chapter1_cast/enemy_wentian_guardian_normal.webp",
    "assets/art/chapter1_cast/disciple_xiaotang_normal.webp",
    "assets/art/chapter1_cast/disciple_yunzhou_normal.webp",
    "assets/art/chapter1_cast/uncle_guantao_normal.webp",
    "assets/art/chapter1_cast/enemy_xie_qingqiu_normal.webp",
    "assets/art/chapter1_cast/enemy_lu_chenzhou_normal.webp",
    "assets/art/xiake_ui/century_park_bg.webp",
    "assets/art/xiake_ui/song_dynasty_grand_map.webp",
    "assets/art/xiake_ui/meridian_swordsman_bg.webp",
    "assets/art/sword_jiang/study.glb",
}

CITY_CORE_EXCLUDES = {
    "games/shu_release_catalog.json",
    "games/shu_hangzhou_catalog.json",
    "scripts/chapter1/chapter1_chengdu_host_view.gd",
    "scripts/chapter1/chapter1_chengdu_session.gd",
    "scripts/chapter1/chapter1_hangzhou_host_view.gd",
    "addons/cultivation_mode/shu_release_city_view.gd",
    "addons/cultivation_mode/shu_hangzhou_mode_view.gd",
    "assets/fonts/ShuHangzhouSerif.ttf",
    "assets/fonts/ShuChengduDistrictSerif.ttf",
    "assets/fonts/ShuFirstJourneySerif.ttf",
    "assets/art/chapter1_cast/uncle_guantao.svg",
    "assets/art/chapter1_cast/disciple_xiaotang.svg",
    "assets/art/chapter1_cast/disciple_yunzhou.svg",
    "assets/art/chapter1_cast/jiang_avatar.webp",
    "assets/art/chengdu_city_banks/jinjiang_bridge.webp",
    "assets/art/chengdu_city_loops/market_bridge.webp",
    "assets/art/hangzhou_gushan/plum-album.webp",
} | ALL_SUBPACK_BATTLE_PLATES | SUBPACK_SWORD_ARTS_BUSTS | RELOCATED_LEGACY_FONTS | SUBPACK_SWORD_ARTS_EXTRA

CHENGDU_SEEDS = [
    "games/shu_release_catalog.json",
    "scripts/chapter1/chapter1_chengdu_host_view.gd",
    "scripts/chapter1/chapter1_chengdu_session.gd",
    "addons/cultivation_mode/shu_release_city_view.gd",
    "assets/fonts/ShuChengduFirstStreetSerif.ttf",
    "assets/fonts/ShuChengduSerif.ttf",
    "assets/fonts/ShuChengduSouthgateSerif.ttf",
    "assets/fonts/ShuChengduDistrictSerif.ttf",
    "assets/fonts/ShuFirstJourneySerif.ttf",
]
CHENGDU_DIRS = ["games/shu_release", "assets/art/chengdu_first_street_walk"]

HANGZHOU_SEEDS = [
    "games/shu_hangzhou_catalog.json",
    "scripts/chapter1/chapter1_hangzhou_host_view.gd",
    "addons/cultivation_mode/shu_hangzhou_mode_view.gd",
    "assets/fonts/ShuHupaoSerif.ttf",
    "assets/fonts/ShuJiuxiSerif.ttf",
    "assets/fonts/ShuHangzhouSerif.ttf",
]
HANGZHOU_DIRS = ["games/shu_hangzhou", "assets/art/hangzhou_hupao"]

SWORD_ARTS_DIRS = [
    "assets/art/jiang_sword_cycle/idle",
    "assets/art/jiang_sword_cycle/action",
    "assets/art/jiang_sword_cycle/action-chuanyun",
    "assets/art/jiang_sword_cycle/action-huilan",
    "assets/art/jiang_sword_cycle/action-tiaoyue",
    "assets/art/jiang_sword_cycle/action-xieying",
]
SWORD_ARTS_EXTRA_DIRS = [
    "assets/art/ending_cgs",
]
STAGE_GLB_PREFIX = "assets/art/battle_stages_3d/stage_"
SWORD_ARTS_PREFIXES = tuple(d + "/" for d in SWORD_ARTS_DIRS)
TOWN_VOL_PREFIXES = (
    "assets/art/town_volume_character/",
    "assets/art/town_volume_cast/",
)
CORE_EXCLUDE_PREFIXES = SWORD_ARTS_PREFIXES + TOWN_VOL_PREFIXES + (
    "assets/art/hangzhou_hupao/",
    "assets/art/ending_cgs/",
    STAGE_GLB_PREFIX,
)

TEXT_EXTS = {".gd", ".tscn", ".tres", ".json", ".gdshader", ".gdshaderinc"}


def _walk_json_rel_paths(obj, parent_rel: str, enqueue) -> None:
    if isinstance(obj, dict):
        for v in obj.values():
            _walk_json_rel_paths(v, parent_rel, enqueue)
    elif isinstance(obj, list):
        for v in obj:
            _walk_json_rel_paths(v, parent_rel, enqueue)
    elif isinstance(obj, str):
        if obj.startswith("res://"):
            enqueue(obj.removeprefix("res://"))
        elif any(obj.endswith(ext) for ext in (".json", ".png", ".webp", ".svg", ".wav", ".ogg", ".glb", ".ttf", ".otf")):
            cand = f"{parent_rel}/{obj}" if parent_rel and parent_rel != "." else obj
            enqueue(cand)


def collect_closure(seeds: list[str], extra_dirs: list[str], exclude_files: set[str] | None = None, exclude_prefixes: tuple[str, ...] = ()) -> set[str]:
    found: set[str] = set()
    queue: list[str] = []
    excl = exclude_files or set()

    def enqueue(rel: str) -> None:
        rel = rel.lstrip("/")
        if rel in found or ".." in rel or rel in excl:
            return
        if exclude_prefixes and rel.startswith(exclude_prefixes) and not rel.endswith("frames.json"):
            return
        if rel.startswith(("tests/", "tools/", "docs/", ".local/", "scenes/demos/", "games/shu_mountain_ambush/", "addons/cultivation_mode/ambush_")):
            return
        if rel in ("addons/cultivation_mode/chengdu_walker.gd", "addons/cultivation_mode/chengdu_stage.gd"):
            return
        p = ROOT / rel
        if p.is_file():
            found.add(rel)
            queue.append(rel)

    for s in seeds:
        enqueue(s)

    for d in extra_dirs:
        dp = ROOT / d
        if dp.is_dir():
            for f in dp.rglob("*"):
                if f.is_file() and f.suffix not in (".import", ".uid", ".md"):
                    enqueue(f.relative_to(ROOT).as_posix())

    while queue:
        rel = queue.pop()
        p = ROOT / rel
        if p.suffix.lower() not in TEXT_EXTS:
            continue
        try:
            text = p.read_text(encoding="utf-8", errors="ignore")
        except Exception:
            continue
        for match in RES_REF_RE.findall(text):
            ref = match.rstrip(".,;:'\")}]")
            enqueue(ref)
            if ref.endswith(".json") and (ROOT / ref).is_file():
                parent_rel = Path(ref).parent.as_posix()
                try:
                    data = json.loads((ROOT / ref).read_text(encoding="utf-8"))
                except Exception:
                    continue
                _walk_json_rel_paths(data, parent_rel, enqueue)

    return found


def collect_split_closures() -> tuple[set[str], set[str], set[str], set[str], set[str]]:
    core = collect_closure(CORE_SEEDS, CORE_DIRS, exclude_files=CITY_CORE_EXCLUDES, exclude_prefixes=CORE_EXCLUDE_PREFIXES)
    core.add("assets/art/jiang_sword_cycle/idle/atlas-00.png")
    core.add("assets/art/ending_cgs/cg_story_baishi.webp")
    core.add("assets/art/ending_cgs/cg_story_ch0_teahouse_rain.webp")
    town_vol_pngs = {
        f.relative_to(ROOT).as_posix()
        for pref in TOWN_VOL_PREFIXES
        for f in (ROOT / pref).glob("*.png")
        if f.is_file()
    }
    cd_excl = (
        SUBPACK_SWORD_ARTS_BUSTS
        | SUBPACK_SHUSHAN_PLATES
        | SUBPACK_HANGZHOU_PLATES
        | RELOCATED_LEGACY_FONTS
        | SUBPACK_SWORD_ARTS_EXTRA
        | {"assets/fonts/ShuHangzhouSerif.ttf"}
    )
    hz_excl = (
        SUBPACK_SWORD_ARTS_BUSTS
        | SUBPACK_SHUSHAN_PLATES
        | SUBPACK_CHENGDU_PLATES
        | RELOCATED_LEGACY_FONTS
        | SUBPACK_SWORD_ARTS_EXTRA
        | {"assets/fonts/ShuChengduDistrictSerif.ttf", "assets/fonts/ShuFirstJourneySerif.ttf"}
    )
    cd = ((collect_closure(CHENGDU_SEEDS, CHENGDU_DIRS, exclude_files=cd_excl) | town_vol_pngs | SUBPACK_CHENGDU_PLATES) - core)
    hz = (collect_closure(HANGZHOU_SEEDS, HANGZHOU_DIRS, exclude_files=hz_excl, exclude_prefixes=TOWN_VOL_PREFIXES) | SUBPACK_HANGZHOU_PLATES) - core
    stage_glbs = [
        f.relative_to(ROOT).as_posix()
        for f in (ROOT / "assets/art/battle_stages_3d").glob("stage_*.glb")
        if f.is_file()
    ]
    sword = (
        collect_closure(stage_glbs, SWORD_ARTS_DIRS + SWORD_ARTS_EXTRA_DIRS)
        | SUBPACK_SHUSHAN_PLATES
        | SUBPACK_SWORD_ARTS_BUSTS
        | RELOCATED_LEGACY_FONTS
        | SUBPACK_SWORD_ARTS_EXTRA
    ) - core
    leaked = core & (ALL_SUBPACK_BATTLE_PLATES | SUBPACK_SWORD_ARTS_BUSTS | SUBPACK_SWORD_ARTS_EXTRA)
    if leaked:
        raise RuntimeError(f"Subpack assets leaked into core index.pck: {sorted(leaked)[:12]}")
    union_all = core | cd | hz | sword
    return core, cd, hz, sword, union_all


def write_lossy_webp_import(stage_dir: Path, rel: str, quality: float, mipmaps: bool = False, fix_alpha: bool = True, size_limit: int = 0, lossless: bool = False) -> None:
    import_path = stage_dir / (rel + ".import")
    mip_str = "true" if mipmaps else "false"
    fix_str = "true" if fix_alpha else "false"
    mode_val = 0 if lossless else 1
    if import_path.is_file():
        existing = import_path.read_text(encoding="utf-8", errors="ignore")
        expected = (
            f"compress/mode={mode_val}",
            f"compress/lossy_quality={quality:.2f}",
            f"mipmaps/generate={mip_str}",
            f"process/fix_alpha_border={fix_str}",
            f"process/size_limit={size_limit}",
        )
        if all(tok in existing for tok in expected):
            return
    content = f"""[remap]

importer="texture"
type="CompressedTexture2D"
metadata={{
"vram_texture": false
}}

[deps]

source_file="res://{rel}"

[params]

compress/mode={mode_val}
compress/high_quality=false
compress/lossy_quality={quality:.2f}
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate={mip_str}
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border={fix_str}
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit={size_limit}
detect_3d/compress_to=0
"""
    import_path.write_text(content, encoding="utf-8")


def link_or_copy(src: Path, dst: Path) -> None:
    dst.parent.mkdir(parents=True, exist_ok=True)
    if dst.exists():
        dst.unlink()
    try:
        os.link(src, dst)
    except OSError:
        shutil.copy2(src, dst)


def populate_sub_stage(all_stage: Path, sub_stage: Path, files: set[str], project_godot: str, export_presets: str, include_class_cache: bool) -> None:
    if sub_stage.exists():
        shutil.rmtree(sub_stage)
    sub_stage.mkdir(parents=True, exist_ok=True)
    (sub_stage / "project.godot").write_text(project_godot, encoding="utf-8")
    (sub_stage / "export_presets.cfg").write_text(export_presets, encoding="utf-8")

    godot_sub = sub_stage / ".godot"
    godot_sub.mkdir(parents=True, exist_ok=True)
    if include_class_cache:
        uid_src = all_stage / ".godot" / "uid_cache.bin"
        if uid_src.is_file():
            shutil.copy2(uid_src, godot_sub / "uid_cache.bin")
        cc_src = all_stage / ".godot" / "global_script_class_cache.cfg"
        if cc_src.is_file():
            shutil.copy2(cc_src, godot_sub / "global_script_class_cache.cfg")

    copied_imp: set[str] = set()
    for rel in sorted(files):
        src = all_stage / rel
        if not src.is_file():
            continue
        link_or_copy(src, sub_stage / rel)
        imp_src = all_stage / (rel + ".import")
        if imp_src.is_file():
            shutil.copy2(imp_src, sub_stage / (rel + ".import"))
            imp_text = imp_src.read_text(encoding="utf-8", errors="ignore")
            for m in IMPORTED_REF_RE.findall(imp_text):
                if m not in copied_imp:
                    copied_imp.add(m)
                    imp_bin = all_stage / m
                    if imp_bin.is_file():
                        link_or_copy(imp_bin, sub_stage / m)


def _make_left_parchment_scrim(width: int, height: int, opaque_frac: float = 0.28, fade_frac: float = 0.62):
    from PIL import Image

    row = Image.new("RGBA", (width, 1), (0, 0, 0, 0))
    px = row.load()
    for x in range(width):
        t = x / max(1, width - 1)
        if t <= opaque_frac:
            a = 215
        elif t >= fade_frac:
            a = 0
        else:
            u = (t - opaque_frac) / max(1e-6, fade_frac - opaque_frac)
            a = int(215 * (1.0 - u) * (1.0 - u))
        px[x, 0] = (245, 237, 222, a)
    return row.resize((width, height), Image.Resampling.NEAREST)


def generate_pwa_and_itch_visuals(web_dir: Path, itch_dir: Path) -> None:
    from PIL import Image

    itch_dir.mkdir(parents=True, exist_ok=True)
    ui_dir = ROOT / "assets/art/xiake_ui"
    bg = Image.open(ui_dir / "title_bg_mountains.webp").convert("RGBA")
    fg = Image.open(ui_dir / "title_fg_veranda.webp").convert("RGBA")
    hero = Image.open(ui_dir / "title_hero_jiang.webp").convert("RGBA")
    logo = Image.open(ui_dir / "title_logo_calligraphy.webp").convert("RGBA")
    if bg.size != (1920, 1080):
        bg = bg.resize((1920, 1080), Image.Resampling.LANCZOS)
    if fg.size != (1920, 1080):
        fg = fg.resize((1920, 1080), Image.Resampling.LANCZOS)
    if hero.size != (1920, 1080):
        hero = hero.resize((1920, 1080), Image.Resampling.LANCZOS)

    scene = Image.alpha_composite(bg, fg)
    scene = Image.alpha_composite(scene, hero)

    # 1. PWA App Icons (512x512, 192x192, 180x180 apple-touch-icon)
    icon_base = scene.crop((820, 220, 1680, 1080)).resize((512, 512), Image.Resampling.LANCZOS)
    top_wash = Image.new("RGBA", (512, 180), (245, 237, 222, 0))
    tw_px = top_wash.load()
    for y in range(180):
        a = int(195 * max(0.0, 1.0 - (y / 180.0) ** 1.35))
        for x in range(512):
            tw_px[x, y] = (245, 237, 222, a)
    icon_base.alpha_composite(top_wash, (0, 0))
    s_ic = min(420.0 / logo.width, 148.0 / logo.height)
    icon_logo = logo.resize((max(1, int(round(logo.width * s_ic))), max(1, int(round(logo.height * s_ic)))), Image.Resampling.LANCZOS)
    icon_base.alpha_composite(icon_logo, ((512 - icon_logo.width) // 2, 22))
    icon_rgb = icon_base.convert("RGB")
    icon_rgb.save(web_dir / "icon-512.png", format="PNG", optimize=True)
    icon_rgb.resize((192, 192), Image.Resampling.LANCZOS).save(web_dir / "icon-192.png", format="PNG", optimize=True)
    icon_rgb.resize((180, 180), Image.Resampling.LANCZOS).save(web_dir / "apple-touch-icon.png", format="PNG", optimize=True)

    # 2. Social OpenGraph Cover (1200x630)
    og_base = scene.resize((1200, 675), Image.Resampling.LANCZOS).crop((0, 22, 1200, 652))
    og_base = Image.alpha_composite(og_base, _make_left_parchment_scrim(1200, 630, 0.24, 0.56))
    s_og = min(460.0 / logo.width, 196.0 / logo.height)
    og_logo = logo.resize((max(1, int(round(logo.width * s_og))), max(1, int(round(logo.height * s_og)))), Image.Resampling.LANCZOS)
    og_base.alpha_composite(og_logo, (48, 206))
    og_base.convert("RGB").save(web_dir / "og-cover.jpg", format="JPEG", quality=88, optimize=True)

    # 3. itch.io Storefront Cover (exact 630x500)
    itch_cov = scene.crop((400, 0, 1761, 1080)).resize((630, 500), Image.Resampling.LANCZOS)
    itch_cov = Image.alpha_composite(itch_cov, _make_left_parchment_scrim(630, 500, 0.26, 0.62))
    s_it = min(310.0 / logo.width, 138.0 / logo.height)
    itch_logo = logo.resize((max(1, int(round(logo.width * s_it))), max(1, int(round(logo.height * s_it)))), Image.Resampling.LANCZOS)
    itch_cov.alpha_composite(itch_logo, (24, 30))
    itch_cov.convert("RGB").save(itch_dir / "itch_cover_630x500.png", format="PNG", optimize=True)


def package_itch_release(web_dir: Path, itch_dir: Path) -> tuple[Path, int]:
    itch_dir.mkdir(parents=True, exist_ok=True)
    zip_path = itch_dir / "shu-itch-web.zip"
    if zip_path.exists():
        zip_path.unlink()

    deflate_exts = {".wasm", ".js", ".html", ".webmanifest", ".svg", ".txt", ".json"}
    with zipfile.ZipFile(zip_path, "w") as zf:
        for f in sorted(web_dir.iterdir()):
            if not f.is_file() or f.name.endswith(".gz"):
                continue
            comp = zipfile.ZIP_DEFLATED if f.suffix.lower() in deflate_exts else zipfile.ZIP_STORED
            zf.write(f, arcname=f.name, compress_type=comp, compresslevel=6 if comp == zipfile.ZIP_DEFLATED else None)

    (itch_dir / "itch_store_description.html").write_text(
        """<h2>蜀道侠客行｜宋画水墨养成 × 3D 立体战棋</h2>
<p><strong>一柄青锋入山门，半卷宋画见江湖。</strong> 网页即点即玩，免安装免登录；手机浏览器可添加到主屏幕享全屏类 App 体验。</p>
<ul>
  <li><strong>双城四卷按需轻装</strong>：首包 Gzip 约 39 MB 秒开山门（index.pck 约 31 MB，赴成都锦里 / 杭州西湖再动态载入分卷）。</li>
  <li><strong>26 座宋韵水墨 3D 立体名景棋盘</strong>：蜀山五境、成都巴蜀五景、杭州西湖五景与天衡北关，湿石雷雨击退、三大剑脉流派连携、侠道三星挑战与同门觉醒合击。</li>
  <li><strong>全剧 852 条离线角色配音与群像悬念长卷</strong>：林楚汐（听雨阁油纸伞）、祝红缨（赤卫军双刃枪）、莫笑生（青城变脸四相）、萧止戈（天衡重剑）。</li>
  <li><strong>跨端续玩</strong>：内置浏览器双重防丢存档与 <code>SHU1:</code> 便携存档码，手机与电脑无缝接续。</li>
</ul>
<p><em>Tips：点击游戏封面左上「蜀山」朱印 5 次，可开启隐藏现代彩蛋「世纪公园」20 人漫游对战广场。</em></p>
<hr>
<h3>Shu Road: Ballad of the Sword (Web Playable Demo)</h3>
<p>A Song-dynasty ink-wash cultivation &amp; 3D HD-2D hex-tactical Wuxia RPG playable directly in desktop &amp; mobile browsers (PWA fullscreen supported, no SharedArrayBuffer required).</p>
""",
        encoding="utf-8",
    )

    (itch_dir / "xiaohongshu_launch_copy.md").write_text(
        """# 《蜀道侠客行》小红书冷启动发帖模板包

## 一、主页置顶 & 评论区导流话术
- 主页简介：`独立武侠试玩《蜀道侠客行》👉 [你的 itch.io / 短链]`
- 评论区安全提示：`点开若在小红书内置窗口卡顿/不能全屏，点右上「···」→「在 Safari / 系统浏览器打开」，还能「添加到主屏幕」像 App 一样全屏玩！`

---

## 二、爆款帖子 1（美学 + 技术差异化：宋画走进 3D 战棋）
**标题**：做了一幅“能走进去打架的宋画”，手机点开网页就能玩！
**正文**：
花几个月给《蜀道侠客行》打磨了一套“宋代青绿山水长卷 × 3D 立体六角战棋”：
✅ 首包 Gzip 约 39 MB 网页直玩，免下载免版号（Safari 可直接添加到桌面当 App 全屏）
✅ 蜀山五境、成都巴蜀五景、杭州西湖五景与天衡北关等 26 座宋韵 3D 立体棋盘，内置全剧 852 条离线角色配音
✅ 三大剑脉流派连携、侠道三星挑战、侧击背袭、雷雨踩水震退与双女主同门合击一气呵成
试玩还带了「SHU1: 存档码」，手机摸鱼打完随时切回电脑续档！
#独立游戏 #国风游戏 #武侠游戏 #网页游戏 #战棋游戏 #蜀道侠客行

---

## 三、爆款帖子 2（双女主 & 反派群像悬念卡）
**标题**：表面只是书肆抄书女和客栈老板娘？剥开底色全员高能！
**正文**：
在《蜀道侠客行》杭州与成都双城线里，四位关键人物都藏着“市井表象 → 江湖宿命”的反转：
🌸 林楚汐：西湖断桥边怯生生的抄书女，油纸伞骨竟刻着前朝「天心剑谱」
🔥 祝红缨：锦里灌辣酒的女掌柜，腰间一块青铜令统领古蜀赤卫遗孤
🎭 莫笑生：疯癫游走双城的杂剧戏子，青城变脸白/赤/墨/破四相逼问少年剑心
⚖️ 萧止戈：磨平重剑双刃的天衡尊者，背负骂名只为终结乱世刀兵
#人物设定 #古风群像 #国风悬疑 #独立游戏开发 #蜀道侠客行

---

## 四、爆款帖子 3（彩蛋互动帖：拉高评论/收藏率）
**标题**：千万别在封面连点左上角“蜀山”红印 5 次……我人直接穿到现代了！
**正文**：
正式版把开发调试台收起来了，但我们把彩蛋暗号留在了封面左上角——
只要连续点击「蜀山」朱砂小印章 **5 次**，右下角就会亮出隐藏按钮 **「彩蛋·世纪公园」**！
20 位宋代侠客与反派全员穿越到现代世纪公园音乐广场散步斗嘴、随时点人单挑试招！
你点出来之后最先找谁单挑？评论区告诉我 👇
#游戏彩蛋 #独立游戏 #蜀道侠客行 #武侠
""",
        encoding="utf-8",
    )

    kit_dir = web_dir / "itch-kit"
    if kit_dir.exists():
        shutil.rmtree(kit_dir)
    kit_dir.mkdir(parents=True, exist_ok=True)
    for asset_name in ("shu-itch-web.zip", "itch_cover_630x500.png", "itch_store_description.html", "xiaohongshu_launch_copy.md"):
        src_a = itch_dir / asset_name
        if src_a.is_file():
            link_or_copy(src_a, kit_dir / asset_name)
    store_html_raw = (itch_dir / "itch_store_description.html").read_text(encoding="utf-8")
    xhs_md_raw = (itch_dir / "xiaohongshu_launch_copy.md").read_text(encoding="utf-8")
    zip_mb = zip_path.stat().st_size / 1e6
    (kit_dir / "index.html").write_text(
        f"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>《蜀道侠客行》itch.io 上架与小红书发布工作台</title>
<style>
  body {{ margin: 0; padding: 24px; background: #1d1914; color: #2b231b; font-family: "Noto Serif SC", "Songti SC", system-ui, sans-serif; }}
  .wrap {{ max-width: 960px; margin: 0 auto; background: #f8f1e1; border: 2px solid #b88e42; border-radius: 12px; padding: 26px 28px; box-shadow: 0 18px 46px rgba(0,0,0,0.45); }}
  h1 {{ margin: 0 0 6px; font-size: 26px; color: #231c15; }}
  .sub {{ font-size: 14px; color: #5b4d3b; margin-bottom: 18px; }}
  .grid {{ display: grid; grid-template-columns: 315px 1fr; gap: 20px; align-items: start; margin-bottom: 20px; }}
  @media (max-width: 760px) {{ .grid {{ grid-template-columns: 1fr; }} }}
  .cover {{ width: 100%; border-radius: 8px; border: 1px solid #a98643; display: block; }}
  .card {{ background: #efe4cc; border: 1px solid #c3ab7b; border-radius: 8px; padding: 14px 16px; margin-bottom: 14px; }}
  .btns {{ display: flex; flex-wrap: wrap; gap: 10px; margin: 12px 0; }}
  a.btn, button.btn {{ display: inline-block; padding: 9px 15px; background: #7a271d; color: #fff6e0; border: 1px solid #d6b162; border-radius: 6px; text-decoration: none; font-size: 14px; font-weight: 600; cursor: pointer; }}
  a.btn.sec, button.btn.sec {{ background: #255849; }}
  ul {{ margin: 8px 0 0 18px; padding: 0; line-height: 1.65; font-size: 14px; }}
  textarea {{ width: 100%; min-height: 150px; box-sizing: border-box; padding: 10px; border-radius: 6px; border: 1px solid #b89d68; background: #fbf6eb; color: #2b231b; font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 12px; line-height: 1.5; }}
  code {{ background: rgba(138,108,56,0.16); padding: 1px 5px; border-radius: 4px; }}
</style>
</head>
<body>
<div class="wrap">
  <h1>《蜀道侠客行》itch.io 上架与小红书首发工作台</h1>
  <div class="sub">Mac Mini 本地直取包 · 已剔除本地缓存文件，通过 4 阶段全量验证与跨源 iframe 实测</div>
  <div class="grid">
    <div>
      <img class="cover" src="itch_cover_630x500.png" alt="itch.io Cover 630x500">
      <div class="btns">
        <a class="btn" href="shu-itch-web.zip" download>下载上传包 shu-itch-web.zip ({zip_mb:.2f} MB)</a>
        <a class="btn sec" href="itch_cover_630x500.png" download>下载商店封面 (630×500)</a>
        <a class="btn sec" href="../" target="_blank">打开试玩页</a>
      </div>
    </div>
    <div class="card">
      <strong>itch.io 后台必选 Embed 与设置项（照抄勾选即可）：</strong>
      <ul>
        <li><strong>Kind of project</strong>：<code>HTML</code></li>
        <li><strong>Embed options</strong>：勾选 <code>This file will be played in the browser</code></li>
        <li><strong>Viewport dimensions</strong>：<code>1280 × 720</code></li>
        <li><strong>Mobile options</strong>：勾选 <code>Mobile friendly</code>、<code>Automatically start on page load</code>、<code>Enable fullscreen button</code>；Orientation 选 <code>Landscape</code></li>
        <li><strong>SharedArrayBuffer support</strong>：<strong>保持不勾选（OFF）</strong>（已用单线程导出，兼容 iOS Safari / 小红书外链）</li>
        <li><strong>命令行一键直推（X1 Lite）</strong>：<code>./tools/push_itch.sh &lt;你的itch用户名&gt;/shu-sword-scroll</code></li>
      </ul>
    </div>
  </div>
  <div class="card">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">
      <strong>1. itch.io 商店中英简介 HTML（可直接切换源码视图粘贴）</strong>
      <button type="button" class="btn sec" onclick="copyText('storeHtml', this)">复制商店 HTML</button>
    </div>
    <textarea id="storeHtml" readonly>{html_lib.escape(store_html_raw)}</textarea>
  </div>
  <div class="card">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">
      <strong>2. 小红书冷启动 3 组首发文案 &amp; 主页引导话术</strong>
      <button type="button" class="btn sec" onclick="copyText('xhsCopy', this)">复制小红书文案</button>
    </div>
    <textarea id="xhsCopy" readonly>{html_lib.escape(xhs_md_raw)}</textarea>
  </div>
</div>
<script>
function copyText(id, btn) {{
  var el = document.getElementById(id);
  el.select();
  if (navigator.clipboard && navigator.clipboard.writeText) {{
    navigator.clipboard.writeText(el.value).then(function() {{ btn.textContent = '已复制 ✓'; }});
  }} else {{
    document.execCommand('copy');
    btn.textContent = '已复制 ✓';
  }}
}}
</script>
</body>
</html>
""",
        encoding="utf-8",
    )

    return zip_path, zip_path.stat().st_size


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / ".local" / "build" / "chapter1-web")
    parser.add_argument("--skip-export", action="store_true")
    parser.add_argument(
        "-q",
        "--quiet",
        action="store_true",
        help="Suppress verbose Godot import/export stdout; write full logs to <output>/build_godot.log and print only errors plus pack summary.",
    )
    parser.add_argument(
        "--hd-lan",
        action="store_true",
        help="Build 4K/2.5K high-definition LAN preview without itch.io 36MB downscaling caps.",
    )
    args = parser.parse_args()

    out_dir: Path = args.output.resolve()
    stage_dir = out_dir / "stage"
    stage_core = out_dir / "stage_core"
    stage_chengdu = out_dir / "stage_chengdu"
    stage_hangzhou = out_dir / "stage_hangzhou"
    stage_sword_arts = out_dir / "stage_sword_arts"
    web_dir = out_dir / "web"
    if web_dir.exists():
        shutil.rmtree(web_dir)
    stage_dir.mkdir(parents=True, exist_ok=True)
    web_dir.mkdir(parents=True, exist_ok=True)

    core_files, cd_files, hz_files, sword_files, union_all = collect_split_closures()
    webp_compressed = 0
    for rel in sorted(union_all):
        src = ROOT / rel
        dst = stage_dir / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        if not dst.exists() or src.stat().st_mtime_ns != dst.stat().st_mtime_ns or src.stat().st_size != dst.stat().st_size:
            shutil.copy2(src, dst)
        if (rel.endswith(".png") or rel.endswith(".webp")) and rel.startswith("assets/art/"):
            is_3d_tex = rel.startswith(("assets/art/courtyard_3d/", "assets/art/battle_stages_3d/"))
            is_char_norm = rel.endswith("_normal.webp")
            is_town_vol_tex = rel.startswith(("assets/art/town_volume_character/", "assets/art/town_volume_cast/")) and rel.endswith(".png")
            is_city_tex = rel.startswith(("assets/art/chengdu_", "assets/art/hangzhou_"))
            is_fixed_atlas = (
                "jiang_sword_cycle/" in rel
                or any(tok in rel for tok in (
                    "hd2d_combat_poses",
                    "hd2d_martial_vfx_strips",
                    "hd2d_poses_allies",
                    "hd2d_poses_heroines",
                    "hd2d_poses_villains",
                    "park_unified_cast_6",
                    "_locomotion",
                    "hd2d_poses_park_beasts",
                    "mo_mask_phases",
                    "hd2d_poses_jiang",
                    "hd2d_poses_rivals",
                    "hd2d_poses_bosses",
                    "token-sample",
                    "wooden-tokens",
                    "back-mountain",
                    "enemy_",
                    "boss_",
                    "jiang_idle_unified",
                    "jiang_dorsal_",
                    "jiang_standing",
                    "disciple_",
                    "uncle_guantao",
                    "tea-cups-v1.png",
                    "atlas_",
                    "orange-cat-painterly-v2.png",
                    "tingyu-cat-desk-v1.png",
                ))
            )
            is_story_cg = rel.startswith("assets/art/ending_cgs/cg_story_")
            is_cast_bust = rel.startswith("assets/art/chapter1_cast/busts/")
            is_legacy_expr = rel.startswith("assets/art/chapter1_cast/expressions/")
            is_cast_sprite = rel.startswith(("assets/art/chapter1_cast/", "assets/art/v2/", "assets/art/jiang_battle_costume/")) and not is_fixed_atlas and not is_char_norm and not is_cast_bust and not is_legacy_expr
            is_title_hi = rel.startswith("assets/art/xiake_ui/title_")
            is_title_ui_crisp = is_title_hi and ("title_logo_" in rel or "title_btn_" in rel)
            is_battle_ui_hi = rel.startswith("assets/art/xiake_ui/battle_")
            is_battle_scroll_bg = is_battle_ui_hi and rel.endswith(("battle_victory_scroll.png", "battle_defeat_scroll.png"))
            is_veranda_ui_hi = rel.startswith("assets/art/xiake_ui/veranda_")
            is_build_ui_hi = rel.startswith(("assets/art/xiake_ui/meridian_", "assets/art/xiake_ui/build_"))
            is_lossless = False
            if is_title_ui_crisp:
                q, slim, is_lossless = 1.00, 0, True
            elif is_battle_scroll_bg:
                q, slim = 0.90, 0
            elif is_battle_ui_hi:
                q, slim, is_lossless = 1.00, 0, True
            elif is_veranda_ui_hi:
                q, slim = 0.90, 0
            elif is_build_ui_hi:
                q, slim = 0.84, 0
            elif is_title_hi:
                q, slim = 0.88, 1920
            elif rel == "assets/art/xiake_ui/century_park_bg.webp":
                q, slim = 0.48, 1440
            elif rel == "assets/art/xiake_ui/song_dynasty_grand_map.webp":
                q, slim = 0.58, 1440
            elif rel.startswith("assets/art/ending_cgs/cg_ending_"):
                q, slim = 0.41, 896
            elif is_story_cg:
                q, slim = 0.38, 768
            elif is_cast_bust:
                q, slim = 0.50, 448
            elif "jiang_sword_cycle/" in rel and not is_char_norm:
                q, slim = 0.26, 0
            elif "hd2d_combat_poses" in rel and is_char_norm:
                q, slim = 0.20, 0
            elif "hd2d_combat_poses" in rel:
                q, slim = 0.24, 0
            elif is_fixed_atlas and is_char_norm:
                q, slim = 0.26, 0
            elif is_fixed_atlas:
                if rel.endswith(("_locomotion.webp", "park_unified_cast_6.webp")):
                    q, slim = 0.38, 1536
                elif rel.endswith(("jiang_idle_unified.webp", "jiang_dorsal_idle.webp")):
                    q, slim = 0.38, 512
                elif rel.endswith("hd2d_poses_park_beasts.webp"):
                    q, slim = 0.38, 1024
                elif rel.endswith(("hd2d_poses_heroines.webp", "hd2d_poses_villains.webp")):
                    q, slim = 0.38, 2688
                elif rel.endswith(("hd2d_poses_allies.webp", "hd2d_poses_bosses.webp", "hd2d_poses_rivals.webp")):
                    q, slim = 0.38, 1792
                elif rel.endswith("hd2d_poses_jiang.webp"):
                    q, slim = 0.38, 3584
                elif rel.endswith(("boss_moxiaosheng.webp", "boss_xiaozhige.webp")):
                    q, slim = 0.38, 384
                else:
                    q, slim = 0.44, 0
            elif is_char_norm:
                q, slim = 0.52, 512
            elif is_3d_tex:
                q, slim = 0.56, 768
            elif is_town_vol_tex:
                q, slim = 0.84, 1024
            elif is_legacy_expr:
                q, slim = 0.46, 384
            elif is_cast_sprite:
                q, slim = 0.64, 640
            elif rel in ("assets/art/chengdu_city_banks/jinjiang_bridge.webp", "assets/art/chengdu_city_loops/market_bridge.webp"):
                q, slim = 0.64, 1024
            elif is_city_tex:
                q, slim = 0.78, 1536
            elif rel.startswith("assets/art/battle_plates/"):
                q, slim = 0.39, 840
            elif rel.startswith("assets/art/stroll_scenes/"):
                q, slim = 0.40, 832
            elif rel.startswith(("assets/art/tea-memory/", "assets/art/weather3/")):
                q, slim = 0.40, 768
            else:
                q, slim = 0.60, 1024
            if args.hd_lan and not is_lossless:
                if is_char_norm:
                    q, slim = 0.78, 0
                else:
                    q, slim = 0.88, 0
            write_lossy_webp_import(stage_dir, rel, q, mipmaps=is_3d_tex, fix_alpha=not is_char_norm, size_limit=slim, lossless=is_lossless)
            webp_compressed += 1

    project_godot = """config_version=5

[application]
config/name="蜀道侠客行"
config/version="1.0.0"
run/main_scene="res://scenes/chapter1.tscn"
config/features=PackedStringArray("4.7", "GL Compatibility")
config/icon="res://assets/art/icon.svg"
config/use_custom_user_dir=true
config/custom_user_dir_name="shu-chapter1"

[display]
window/size/viewport_width=1440
window/size/viewport_height=900
window/size/window_width_override=1152
window/size/window_height_override=720
window/stretch/mode="canvas_items"
window/stretch/aspect="keep"

[gui]
theme/default_font_hinting=2
theme/default_font_subpixel_positioning=0

[rendering]
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
2d/snap/snap_2d_transforms_to_pixel=true
lights_and_shadows/directional_shadow/size=4096
lights_and_shadows/directional_shadow/size.mobile=4096
lights_and_shadows/directional_shadow/soft_shadow_filter_quality=3
lights_and_shadows/directional_shadow/soft_shadow_filter_quality.mobile=3
lights_and_shadows/positional_shadow/atlas_size=4096
lights_and_shadows/positional_shadow/atlas_size.mobile=4096
textures/default_filters/use_nearest_mipmap_filter=false
environment/defaults/default_clear_color=Color(0.93, 0.90, 0.83, 1)

[editor]
import/use_multiple_threads=false
"""
    (stage_dir / "project.godot").write_text(project_godot, encoding="utf-8")

    export_presets = """[preset.0]

name="Web"
platform="Web"
runnable=true
export_filter="all_resources"
include_filter="*.json"
exclude_filter="tests/*,tools/*,docs/*,*.md,build-info.json"
export_path=""
script_export_mode=2

[preset.0.options]

variant/extensions_support=false
variant/thread_support=false
vram_texture_compression/for_desktop=true
vram_texture_compression/for_mobile=false
html/export_icon=false
html/canvas_resize_policy=2
html/focus_canvas_on_start=true
progressive_web_app/enabled=false
"""
    (stage_dir / "export_presets.cfg").write_text(export_presets, encoding="utf-8")

    print(
        f"Staged union={len(union_all)} (core={len(core_files)}, chengdu={len(cd_files)}, hangzhou={len(hz_files)}, sword_arts={len(sword_files)}, webp_pngs={webp_compressed})"
    )
    if args.skip_export:
        return

    godot_log_path = out_dir / "build_godot.log"
    if args.quiet:
        godot_log_path.write_text("", encoding="utf-8")

    def run_logged_subprocess(cmd: list[str], label: str) -> subprocess.CompletedProcess:
        if not args.quiet:
            return subprocess.run(cmd)
        res = subprocess.run(
            cmd,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
        out_text = res.stdout or ""
        with godot_log_path.open("a", encoding="utf-8") as log_f:
            log_f.write(f"=== {label} (exit={res.returncode}) ===\n{out_text}\n")
        err_lines = [
            ln for ln in out_text.splitlines()
            if ("SCRIPT ERROR:" in ln or "Parse Error:" in ln or "ERROR:" in ln)
            and not (res.returncode == 0 and "resources still in use at exit" in ln)
        ]
        for ln in err_lines[:20]:
            print(f"  [{label}] {ln}")
        if res.returncode != 0:
            tail = out_text.splitlines()[-40:]
            print(f"  [{label}] failed (exit={res.returncode}); last lines (full log: {godot_log_path}):")
            for ln in tail:
                print(f"    {ln}")
        return res

    print("Importing unified staged project in Godot 4.7.2...")
    for attempt in range(3):
        res = run_logged_subprocess([GODOT_BIN, "--headless", "--path", str(stage_dir), "--import"], "godot --import")
        if res.returncode == 0:
            break
        if attempt == 2:
            res.check_returncode()
        print(f"Godot --import transient exit {res.returncode}, retrying ({attempt + 2}/3)...")

    sub_project_godot = """config_version=5

[application]
config/name="蜀道侠客行 · 双城分包"
config/features=PackedStringArray("4.7", "GL Compatibility")

[editor]
import/use_multiple_threads=false
"""
    populate_sub_stage(stage_dir, stage_core, core_files, project_godot, export_presets, True)
    populate_sub_stage(stage_dir, stage_chengdu, cd_files, sub_project_godot, export_presets, False)
    populate_sub_stage(stage_dir, stage_hangzhou, hz_files, sub_project_godot, export_presets, False)
    populate_sub_stage(stage_dir, stage_sword_arts, sword_files, sub_project_godot, export_presets, False)

    def run_godot_export(cmd: list[str], out_path: Path, label: str) -> None:
        print(f"Exporting {label}...")
        for attempt in range(3):
            res = run_logged_subprocess(cmd, label)
            if res.returncode == 0:
                return
            if out_path.is_file() and out_path.stat().st_size > 1024 and attempt == 2:
                res.check_returncode()
            if attempt == 2:
                res.check_returncode()
            print(f"Godot export transient exit {res.returncode} for {label}, retrying ({attempt + 2}/3)...")

    run_godot_export(
        [GODOT_BIN, "--headless", "--path", str(stage_core), "--export-release", "Web", str(web_dir / "index.html")],
        web_dir / "index.pck",
        "core Web release (index.html + light index.pck)",
    )
    run_godot_export(
        [GODOT_BIN, "--headless", "--path", str(stage_chengdu), "--export-pack", "Web", str(web_dir / "chengdu.pck")],
        web_dir / "chengdu.pck",
        "on-demand Chengdu city sub-pack (chengdu.pck)",
    )
    run_godot_export(
        [GODOT_BIN, "--headless", "--path", str(stage_hangzhou), "--export-pack", "Web", str(web_dir / "hangzhou.pck")],
        web_dir / "hangzhou.pck",
        "on-demand Hangzhou city sub-pack (hangzhou.pck)",
    )
    run_godot_export(
        [GODOT_BIN, "--headless", "--path", str(stage_sword_arts), "--export-pack", "Web", str(web_dir / "sword_arts.pck")],
        web_dir / "sword_arts.pck",
        "on-demand Sword Arts sub-pack (sword_arts.pck)",
    )
    for ephemeral_sub in (stage_core, stage_chengdu, stage_hangzhou, stage_sword_arts):
        if ephemeral_sub.exists():
            shutil.rmtree(ephemeral_sub)

    index_js_path = web_dir / "index.js"
    if index_js_path.is_file():
        js_src = index_js_path.read_text(encoding="utf-8")
        js_src = js_src.replace(
            "GodotAudio.audioPositionWorkletPromise=ctx.audioWorklet.addModule(path);",
            "GodotAudio.audioPositionWorkletPromise=ctx.audioWorklet?ctx.audioWorklet.addModule(path):Promise.resolve();",
        )
        js_src = js_src.replace(
            "this._source.connect(this.getPositionWorklet());",
            "if(GodotAudio.ctx&&GodotAudio.ctx.audioWorklet){this._source.connect(this.getPositionWorklet());}",
        )
        index_js_path.write_text(js_src, encoding="utf-8")

    _hasher = hashlib.sha256()
    for _h_name in ("index.pck", "index.wasm", "index.js"):
        _hp = web_dir / _h_name
        if _hp.is_file():
            _hasher.update(_hp.read_bytes())
    pck_hash = _hasher.hexdigest()[:10] if (web_dir / "index.pck").is_file() else "dev"

    index_html_path = web_dir / "index.html"
    if index_html_path.is_file():
        html_src = index_html_path.read_text(encoding="utf-8")
        html_src = re.sub(r"<html([^>]*)>", lambda m: m.group(0) if "lang=" in m.group(1) else f'<html lang="zh-CN"{m.group(1)}>', html_src, count=1)
        html_src = re.sub(r"<title>.*?</title>", "<title>蜀道侠客行 — 宋风水墨武侠 × 3D 立体战棋</title>", html_src, count=1, flags=re.DOTALL)
        html_src = html_src.replace('"ensureCrossOriginIsolationHeaders":true', '"ensureCrossOriginIsolationHeaders":false')
        old_check = "const missing = Engine.getMissingFeatures({\n\t\tthreads: GODOT_THREADS_ENABLED,\n\t});"
        new_check = (
            "const missing = Engine.getMissingFeatures({\n\t\tthreads: GODOT_THREADS_ENABLED,\n\t})"
            ".filter((item) => GODOT_THREADS_ENABLED || !item.startsWith('Secure Context'));"
        )
        if old_check in html_src:
            html_src = html_src.replace(old_check, new_check, 1)
        fast_stream_js = """const engine = new Engine(GODOT_CONFIG);
window.__shuDeferredPrompt = null;
window.__shuPendingImportCode = '';
window.__shuOpenSaveCodeModal = function() {
	var modal = document.getElementById('shu-savecode-modal');
	var ta = document.getElementById('shu-savecode-ta');
	if (!modal || !ta) return;
	ta.value = '';
	modal.classList.add('open');
	setTimeout(function(){ try { ta.focus(); } catch(e){} }, 30);
	if (navigator.clipboard && navigator.clipboard.readText) {
		navigator.clipboard.readText().then(function(txt) {
			if (txt && txt.trim().indexOf('SHU1:') === 0 && !ta.value) {
				ta.value = txt.trim();
			}
		}).catch(function(){});
	}
};
window.addEventListener('beforeinstallprompt', function(ev) {
	ev.preventDefault();
	window.__shuDeferredPrompt = ev;
});
window.__shuToggleFullscreen = function() {
	var doc = document;
	var el = doc.documentElement;
	var fsEl = doc.fullscreenElement || doc.webkitFullscreenElement;
	if (!fsEl) {
		var p = el.requestFullscreen ? el.requestFullscreen() : (el.webkitRequestFullscreen ? el.webkitRequestFullscreen() : null);
		Promise.resolve(p).then(function() {
			if (screen.orientation && screen.orientation.lock) {
				screen.orientation.lock('landscape').catch(function(){});
			}
		}).catch(function(){});
	} else {
		if (doc.exitFullscreen) doc.exitFullscreen().catch(function(){});
		else if (doc.webkitExitFullscreen) doc.webkitExitFullscreen();
	}
};
window.__shuFetchPack = function(url, vfsPath) {
	const state = { done: false, ok: false, loaded: 0, total: 0, error: '' };
	window.__shuPackState = state;
	const ctrl = new AbortController();
	window.__shuPackAbort = ctrl;
	fetch(url, { signal: ctrl.signal }).then(async (resp) => {
		if (!resp.ok) { state.done = true; state.error = 'HTTP ' + resp.status; return; }
		state.total = parseInt(resp.headers.get('Content-Length') || '0', 10) || 0;
		if (resp.body && resp.body.getReader) {
			const reader = resp.body.getReader();
			const chunks = [];
			let received = 0;
			while (true) {
				const { done, value } = await reader.read();
				if (done) break;
				chunks.push(value);
				received += value.byteLength;
				state.loaded = received;
			}
			const merged = new Uint8Array(received);
			let off = 0;
			for (const c of chunks) { merged.set(c, off); off += c.byteLength; }
			engine.copyToFS(vfsPath, merged.buffer);
		} else {
			const buf = await resp.arrayBuffer();
			state.loaded = buf.byteLength;
			if (!state.total) state.total = buf.byteLength;
			engine.copyToFS(vfsPath, buf);
		}
		state.ok = true;
		state.done = true;
	}).catch((err) => {
		if (err && err.name === 'AbortError') return;
		state.done = true;
		state.error = String(err || 'fetch error');
	});
};
window.__shuFetchBgPack = function(url, vfsPath) {
	const state = { done: false, ok: false, error: '' };
	window.__shuBgPackState = state;
	fetch(url).then(async (resp) => {
		if (!resp.ok) { state.done = true; state.error = 'HTTP ' + resp.status; return; }
		const buf = await resp.arrayBuffer();
		engine.copyToFS(vfsPath, buf);
		state.ok = true;
		state.done = true;
	}).catch((err) => {
		state.done = true;
		state.error = String(err || 'fetch error');
	});
};"""
        html_src = re.sub(
            r'<meta\s+name="viewport"[^>]*>',
            '<meta name="viewport" content="width=device-width, user-scalable=no, initial-scale=1.0, maximum-scale=1.0, viewport-fit=cover">',
            html_src,
            count=1,
        )
        if '#mobile-orient-tip' not in html_src and '</head>' in html_src:
            mobile_touch_css = """\t<meta name="theme-color" content="#171512">
\t<meta name="apple-mobile-web-app-capable" content="yes">
\t<meta name="mobile-web-app-capable" content="yes">
\t<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
\t<meta name="apple-mobile-web-app-title" content="蜀道侠客行">
\t<meta name="description" content="宋画水墨武侠养成 × 3D 立体六角战棋，网页即点即玩，支持添加手机主屏幕全屏畅玩。">
\t<meta property="og:title" content="蜀道侠客行">
\t<meta property="og:description" content="宋画水墨武侠养成 × 3D 立体六角战棋 · 蜀山四季与成都临安双城江湖">
\t<meta property="og:image" content="og-cover.jpg">
\t<meta name="twitter:card" content="summary_large_image">
\t<link rel="apple-touch-icon" sizes="180x180" href="apple-touch-icon.png">
\t<link rel="icon" type="image/png" sizes="192x192" href="icon-192.png">
\t<link rel="manifest" href="manifest.webmanifest">
\t<link rel="preload" href="index.wasm?v=__SHU_BUILD_HASH__" as="fetch" crossorigin="anonymous">
\t<link rel="preload" href="index.pck?v=__SHU_BUILD_HASH__" as="fetch" crossorigin="anonymous">
\t<style>
\t\thtml, body, #canvas {
\t\t\ttouch-action: none;
\t\t\t-webkit-user-select: none;
\t\t\tuser-select: none;
\t\t\t-webkit-touch-callout: none;
\t\t\toverscroll-behavior: none;
\t\t}
\t\t#status {
\t\t\tbackground: radial-gradient(circle at 50% 42%, #2b251e 0%, #171512 100%) !important;
\t\t}
\t\t#status-splash, #status-progress {
\t\t\tdisplay: none !important;
\t\t}
\t\t#shu-loader-card {
\t\t\tposition: relative;
\t\t\twidth: min(460px, calc(100vw - 40px));
\t\t\tpadding: 26px 28px 22px;
\t\t\tbackground: linear-gradient(180deg, #faf3e4 0%, #efe2c8 100%);
\t\t\tborder: 2px solid #b88e42;
\t\t\tborder-radius: 10px;
\t\t\tbox-shadow: 0 18px 46px rgba(0, 0, 0, 0.58), inset 0 0 0 4px rgba(184, 142, 66, 0.25);
\t\t\tcolor: #2b231b;
\t\t\ttext-align: center;
\t\t\tfont-family: "Noto Serif SC", "Songti SC", "STSong", serif;
\t\t\tz-index: 2;
\t\t}
\t\t.shu-seal {
\t\t\tdisplay: inline-block;
\t\t\tpadding: 3px 10px;
\t\t\tbackground: #8a392c;
\t\t\tcolor: #fff6e0;
\t\t\tborder: 1px solid #d6b162;
\t\t\tborder-radius: 4px;
\t\t\tfont-size: 12px;
\t\t\tletter-spacing: 0.16em;
\t\t\tmargin-bottom: 10px;
\t\t}
\t\t#shu-loader-card h1 {
\t\t\tmargin: 0 0 4px;
\t\t\tfont-size: 24px;
\t\t\tfont-weight: 700;
\t\t\tletter-spacing: 0.12em;
\t\t\tcolor: #241d15;
\t\t}
\t\t.shu-sub {
\t\t\tfont-size: 13px;
\t\t\tcolor: #5b4d3b;
\t\t\tmargin-bottom: 16px;
\t\t}
\t\t#shu-load-bar-track {
\t\t\twidth: 100%;
\t\t\theight: 10px;
\t\t\tbackground: #dfd2b5;
\t\t\tborder: 1px solid #a98643;
\t\t\tborder-radius: 999px;
\t\t\toverflow: hidden;
\t\t\tmargin-bottom: 8px;
\t\t}
\t\t#shu-load-bar-fill {
\t\t\twidth: 6%;
\t\t\theight: 100%;
\t\t\tbackground: linear-gradient(90deg, #2d6355 0%, #b88e42 100%);
\t\t\tborder-radius: 999px;
\t\t\ttransition: width 0.22s ease;
\t\t}
\t\t#shu-load-pct {
\t\t\tfont-size: 12px;
\t\t\tcolor: #2d6355;
\t\t\tfont-weight: 600;
\t\t\tmargin-bottom: 10px;
\t\t}
\t\t#shu-load-tip {
\t\t\tfont-size: 12px;
\t\t\tcolor: #6b5842;
\t\t\tpadding-top: 8px;
\t\t\tborder-top: 1px dashed rgba(138, 108, 56, 0.45);
\t\t\tline-height: 1.5;
\t\t}
\t\t#shu-webview-banner {
\t\t\tdisplay: none;
\t\t\tposition: fixed;
\t\t\ttop: max(8px, env(safe-area-inset-top));
\t\t\tleft: 10px;
\t\t\tright: 10px;
\t\t\tz-index: 10001;
\t\t\talign-items: center;
\t\t\tjustify-content: space-between;
\t\t\tgap: 8px;
\t\t\tpadding: 9px 12px;
\t\t\tbackground: rgba(122, 39, 29, 0.95);
\t\t\tborder: 1px solid #e3c278;
\t\t\tborder-radius: 8px;
\t\t\tcolor: #fff6e2;
\t\t\tfont-size: 12px;
\t\t\tline-height: 1.4;
\t\t\tbox-shadow: 0 6px 20px rgba(0, 0, 0, 0.5);
\t\t}
\t\t#shu-webview-banner.shu-wv-active {
\t\t\tdisplay: flex;
\t\t\tflex-wrap: wrap;
\t\t}
\t\t.shu-bar-actions {
\t\t\tdisplay: flex;
\t\t\tgap: 6px;
\t\t\tflex-shrink: 0;
\t\t}
\t\t.shu-bar-btn {
\t\t\tbackground: #2d6355;
\t\t\tcolor: #fff6de;
\t\t\tborder: 1px solid #d6b162;
\t\t\tborder-radius: 5px;
\t\t\tpadding: 5px 9px;
\t\t\tfont-size: 12px;
\t\t\tcursor: pointer;
\t\t\twhite-space: nowrap;
\t\t}
\t\t.shu-bar-btn.alt {
\t\t\tbackground: rgba(25, 22, 18, 0.65);
\t\t}
\t\t#mobile-orient-tip {
\t\t\tdisplay: none;
\t\t\tposition: fixed;
\t\t\tleft: 10px;
\t\t\tright: 10px;
\t\t\tbottom: max(10px, env(safe-area-inset-bottom));
\t\t\tz-index: 9999;
\t\t\talign-items: center;
\t\t\tjustify-content: space-between;
\t\t\tgap: 8px;
\t\t\tpadding: 9px 12px;
\t\t\tbackground: rgba(17, 26, 22, 0.94);
\t\t\tborder: 1px solid #d6b162;
\t\t\tborder-radius: 8px;
\t\t\tcolor: #f4ead3;
\t\t\tfont-size: 12px;
\t\t\tbox-shadow: 0 4px 16px rgba(0, 0, 0, 0.45);
\t\t}
\t\t#shu-pwa-guide {
\t\t\tdisplay: none;
\t\t\tposition: fixed;
\t\t\tleft: 50%;
\t\t\tbottom: 68px;
\t\t\ttransform: translateX(-50%);
\t\t\twidth: min(360px, calc(100vw - 24px));
\t\t\tz-index: 10002;
\t\t\tpadding: 12px 14px;
\t\t\tbackground: #f8f0df;
\t\t\tborder: 2px solid #b88e42;
\t\t\tborder-radius: 9px;
\t\t\tcolor: #2b231b;
\t\t\tfont-size: 12px;
\t\t\tline-height: 1.5;
\t\t\tbox-shadow: 0 10px 28px rgba(0, 0, 0, 0.45);
\t\t}
\t\t#shu-pwa-guide.open {
\t\t\tdisplay: block;
\t\t}
\t\t#shu-savecode-modal {
\t\t\tdisplay: none;
\t\t\tposition: fixed;
\t\t\tinset: 0;
\t\t\tz-index: 10005;
\t\t\tbackground: rgba(18, 16, 13, 0.72);
\t\t\talign-items: center;
\t\t\tjustify-content: center;
\t\t\tpadding: 16px;
\t\t}
\t\t#shu-savecode-modal.open {
\t\t\tdisplay: flex;
\t\t}
\t\t#shu-savecode-card {
\t\t\twidth: min(480px, 100%);
\t\t\tbackground: #f8f0df;
\t\t\tborder: 2px solid #b88e42;
\t\t\tborder-radius: 10px;
\t\t\tpadding: 14px 16px;
\t\t\tcolor: #2b231b;
\t\t\tfont-size: 13px;
\t\t\tbox-shadow: 0 14px 36px rgba(0, 0, 0, 0.55);
\t\t}
\t\t#shu-savecode-ta {
\t\t\twidth: 100%;
\t\t\tbox-sizing: border-box;
\t\t\tmargin: 10px 0;
\t\t\tpadding: 8px 10px;
\t\t\tborder: 1px solid #a98643;
\t\t\tborder-radius: 6px;
\t\t\tbackground: #fffaf0;
\t\t\tcolor: #2b231b;
\t\t\tfont-family: ui-monospace, SFMono-Regular, Menlo, monospace;
\t\t\tfont-size: 12px;
\t\t\tresize: vertical;
\t\t\t-webkit-user-select: text;
\t\t\tuser-select: text;
\t\t}
\t\t@media (max-width: 900px) and (orientation: portrait) {
\t\t\t#mobile-orient-tip.shu-tip-active {
\t\t\t\tdisplay: flex;
\t\t\t\tflex-wrap: wrap;
\t\t\t}
\t\t}
\t</style>
</head>"""
            html_src = html_src.replace("</head>", mobile_touch_css.replace("__SHU_BUILD_HASH__", pck_hash), 1)
        html_src = html_src.replace("const engine = new Engine(GODOT_CONFIG);", fast_stream_js, 1)
        fetch_pin_js = (
            f"<script>(function(){{var h='{pck_hash}',of=window.fetch;if(!of)return;"
            "window.fetch=function(r,o){if(typeof r==='string'&&(r==='index.wasm'||r==='index.pck'))"
            "{r=r+'?v='+h;}return of.call(this,r,o);};})();</script>\n\t\t"
            f'<script src="index.js?v={pck_hash}"></script>'
        )
        html_src = html_src.replace('<script src="index.js"></script>', fetch_pin_js)
        if '<div id="status-notice"></div>' in html_src and 'id="shu-loader-card"' not in html_src:
            loader_card_html = """<div id="shu-loader-card">
\t\t\t<span class="shu-seal">蜀山绘卷</span>
\t\t\t<h1>蜀道侠客行</h1>
\t\t\t<div class="shu-sub">宋画水墨养成 × 3D 立体战棋 · 正在铺展山门</div>
\t\t\t<div id="shu-load-bar-track"><div id="shu-load-bar-fill"></div></div>
\t\t\t<div id="shu-load-pct">正在备墨研纸…</div>
\t\t\t<div id="shu-load-tip">蜀山剑诀：战棋侧击与背袭皆可大幅增益，湿石雷雨时震退尤胜。</div>
\t\t</div>
\t\t<div id="status-notice"></div>"""
            html_src = html_src.replace('<div id="status-notice"></div>', loader_card_html, 1)
        old_progress = """if (current > 0 && total > 0) {
					statusProgress.value = current;
					statusProgress.max = total;
				}"""
        new_progress = """var fill = document.getElementById('shu-load-bar-fill');
				var pct = document.getElementById('shu-load-pct');
				if (current > 0 && total > 0) {
					statusProgress.value = current;
					statusProgress.max = total;
					var p = Math.min(100, Math.round((current / total) * 100));
					if (fill) fill.style.width = p + '%';
					var stageTxt = '备墨研纸';
					if (p >= 90) stageTxt = '剑心已备 · 即将启卷';
					else if (p >= 60) stageTxt = '凝气开卷入画';
					else if (p >= 25) stageTxt = '铺展蜀山青绿';
					var mbGot = (current / 1048576).toFixed(1);
					var mbTot = (total / 1048576).toFixed(1);
					if (pct) pct.textContent = stageTxt + ' · ' + mbGot + ' / ' + mbTot + ' MB (' + p + '%)';
				}"""
        if old_progress in html_src:
            html_src = html_src.replace(old_progress, new_progress, 1)
        if 'id="mobile-orient-tip"' not in html_src and '</body>' in html_src:
            orient_tip_html = """<div id="shu-webview-banner" role="alert">
\t<span>应用内预览全屏受限：点右上角「···」选「在浏览器 / Safari 打开」，享横屏全屏、桌面图标与防丢档</span>
\t<div class="shu-bar-actions">
\t\t<button type="button" class="shu-bar-btn" id="shu-wv-copy">复制链接</button>
\t\t<button type="button" class="shu-bar-btn alt" id="shu-wv-close">继续试玩</button>
\t</div>
</div>
<div id="shu-pwa-guide" role="dialog">
\t<div><strong>添加到手机主屏幕（类 App 全屏体验）</strong><br>iPhone Safari：点底部「分享」按钮 →「添加到主屏幕」<br>安卓 Chrome / Edge：点右上角菜单 →「安装应用 / 添加到主屏幕」</div>
\t<div style="text-align:right;margin-top:8px;"><button type="button" class="shu-bar-btn" id="shu-pwa-close">明白了</button></div>
</div>
<div id="shu-savecode-modal" role="dialog" aria-modal="true">
\t<div id="shu-savecode-card">
\t\t<div><strong>粘贴便携存档码（SHU1:）</strong></div>
\t\t<textarea id="shu-savecode-ta" rows="5" placeholder="在此长按或按 Ctrl+V 粘贴 SHU1: 开头存档码…"></textarea>
\t\t<div style="display:flex;justify-content:flex-end;gap:8px;">
\t\t\t<button type="button" class="shu-bar-btn alt" id="shu-savecode-cancel">取消</button>
\t\t\t<button type="button" class="shu-bar-btn" id="shu-savecode-ok">确认导入</button>
\t\t</div>
\t</div>
</div>
<div id="mobile-orient-tip" class="shu-tip-active" role="status">
\t<span>横屏视野更佳 · 支持双指缩放与单指拖移</span>
\t<div class="shu-bar-actions">
\t\t<button type="button" class="shu-bar-btn" id="mobile-orient-fs">横屏全屏</button>
\t\t<button type="button" class="shu-bar-btn alt" id="mobile-orient-pwa">桌面图标</button>
\t\t<button type="button" class="shu-bar-btn alt" id="mobile-orient-dismiss">知道了</button>
\t</div>
</div>
<script>
(function(){
\tvar wv = document.getElementById('shu-webview-banner');
\tvar isInApp = /MicroMessenger|xhsdiscover|Xiaohongshu|RNXHS|Weibo|QQ\\//i.test(navigator.userAgent || '') || /[?&]wv=1/.test(location.search);
\tif (wv && isInApp) wv.classList.add('shu-wv-active');
\tvar wvCopy = document.getElementById('shu-wv-copy');
\tif (wvCopy) wvCopy.addEventListener('click', function(){
\t\tvar cleanUrl = location.href.replace(/([?&])wv=1(&|$)/, '$1').replace(/[?&]$/, '');
\t\tif (navigator.clipboard && navigator.clipboard.writeText) {
\t\t\tnavigator.clipboard.writeText(cleanUrl).then(function(){ wvCopy.textContent = '已复制'; }).catch(function(){ wvCopy.textContent = '请长按地址栏'; });
\t\t} else { wvCopy.textContent = '请长按地址栏'; }
\t});
\tvar wvClose = document.getElementById('shu-wv-close');
\tif (wvClose && wv) wvClose.addEventListener('click', function(){ wv.classList.remove('shu-wv-active'); });

\tvar tip = document.getElementById('mobile-orient-tip');
\tvar btn = document.getElementById('mobile-orient-dismiss');
\tvar fsBtn = document.getElementById('mobile-orient-fs');
\tvar pwaBtn = document.getElementById('mobile-orient-pwa');
\tvar pwaGuide = document.getElementById('shu-pwa-guide');
\tvar pwaClose = document.getElementById('shu-pwa-close');
\ttry { if (sessionStorage.getItem('shu_orient_tip_off') === '1' && tip) tip.classList.remove('shu-tip-active'); } catch(e) {}
\tif (btn && tip) btn.addEventListener('click', function(){
\t\ttip.classList.remove('shu-tip-active');
\t\ttry { sessionStorage.setItem('shu_orient_tip_off', '1'); } catch(e) {}
\t});
\tif (fsBtn) fsBtn.addEventListener('click', function(){
\t\tif (window.__shuToggleFullscreen) window.__shuToggleFullscreen();
\t});
\tif (pwaBtn) pwaBtn.addEventListener('click', function(){
\t\tvar p = window.__shuDeferredPrompt;
\t\tif (p) {
\t\t\twindow.__shuDeferredPrompt = null;
\t\t\ttry {
\t\t\t\tvar res = p.prompt();
\t\t\t\tif (res && typeof res.catch === 'function') {
\t\t\t\t\tres.catch(function(){ if (pwaGuide) pwaGuide.classList.add('open'); });
\t\t\t\t}
\t\t\t} catch(e) {
\t\t\t\tif (pwaGuide) pwaGuide.classList.add('open');
\t\t\t}
\t\t} else if (pwaGuide) {
\t\t\tpwaGuide.classList.toggle('open');
\t\t}
\t});
\tif (pwaClose && pwaGuide) pwaClose.addEventListener('click', function(){ pwaGuide.classList.remove('open'); });
\tvar scModal = document.getElementById('shu-savecode-modal');
\tvar scTa = document.getElementById('shu-savecode-ta');
\tvar scOk = document.getElementById('shu-savecode-ok');
\tvar scCancel = document.getElementById('shu-savecode-cancel');
\tif (scOk && scModal && scTa) scOk.addEventListener('click', function(){
\t\twindow.__shuPendingImportCode = (scTa.value || '').trim();
\t\tscModal.classList.remove('open');
\t});
\tif (scCancel && scModal) scCancel.addEventListener('click', function(){
\t\tscModal.classList.remove('open');
\t});
\tvar tips = [
\t\t'蜀山剑诀：战棋侧击与背袭皆可大幅增益，湿石雷雨时震退尤胜。',
\t\t'西湖烟雨：孤山旧书肆抄书女「林楚汐」，伞骨竟刻天心古剑纹。',
\t\t'锦里灯火：客栈掌柜「祝红缨」泼辣豪爽，腰悬古蜀玄铁赤卫令。',
\t\t'双城棋局：残戏客莫笑生与天衡尊者萧止戈，各执一端逼问少年剑心。',
\t\t'类 App 畅玩：手机点右上「全屏畅玩」或添加到主屏幕，尽享整屏宋画山河。'
\t];
\tvar tipIdx = 0;
\tvar tipEl = document.getElementById('shu-load-tip');
\tvar warmDone = false;
\tfunction warmCoreCache() {
\t\tif (warmDone || !('caches' in window)) return;
\t\twarmDone = true;
\t\tvar h = '__SHU_BUILD_HASH__';
\t\tcaches.open('shu-ch1-web-' + h).then(function(c) {
\t\t\t['index.js?v=' + h, 'index.wasm?v=' + h, 'index.pck?v=' + h].forEach(function(u) {
\t\t\t\tc.match(u).then(function(hit) {
\t\t\t\t\tif (hit) return;
\t\t\t\t\treturn fetch(u, { cache: 'force-cache' }).then(function(r) {
\t\t\t\t\t\tif (r && r.ok && r.type === 'basic') c.put(u, r.clone()).catch(function(){});
\t\t\t\t\t});
\t\t\t\t}).catch(function(){});
\t\t\t});
\t\t}).catch(function(){});
\t}
\tvar tipTimer = setInterval(function(){
\t\tif (!document.getElementById('shu-loader-card')) { clearInterval(tipTimer); warmCoreCache(); return; }
\t\ttipIdx = (tipIdx + 1) % tips.length;
\t\tif (tipEl) tipEl.textContent = tips[tipIdx];
\t}, 3200);
\tif ('serviceWorker' in navigator && (location.protocol === 'https:' || location.hostname === '127.0.0.1' || location.hostname === 'localhost')) {
\t\tnavigator.serviceWorker.register('sw.js').catch(function(){});
\t}
})();
</script>
</body>"""
            html_src = html_src.replace("</body>", orient_tip_html.replace("__SHU_BUILD_HASH__", pck_hash), 1)
        index_html_path.write_text(html_src, encoding="utf-8")

    generate_pwa_and_itch_visuals(web_dir, out_dir / "itch")

    manifest_path = web_dir / "manifest.webmanifest"
    manifest_path.write_text(
        json.dumps(
            {
                "name": "蜀道侠客行",
                "short_name": "蜀道侠客行",
                "description": "宋风水墨武侠养成 × 3D 立体六角战棋，网页即点即玩，支持添加手机主屏幕全屏畅玩。",
                "display": "standalone",
                "orientation": "landscape",
                "background_color": "#171512",
                "theme_color": "#171512",
                "scope": "./",
                "start_url": "./index.html",
                "icons": [
                    {"src": "icon-192.png", "sizes": "192x192", "type": "image/png", "purpose": "any maskable"},
                    {"src": "icon-512.png", "sizes": "512x512", "type": "image/png", "purpose": "any maskable"},
                ],
            },
            ensure_ascii=False,
            indent=2,
        ),
        encoding="utf-8",
    )

    sw_path = web_dir / "sw.js"
    sw_path.write_text(
        f"""const CACHE_NAME = 'shu-ch1-web-{pck_hash}';
const SHELL_URLS = ['./index.html', './manifest.webmanifest', './icon-192.png', './apple-touch-icon.png'];
self.addEventListener('install', (event) => {{
\tevent.waitUntil(
\t\tcaches.open(CACHE_NAME).then((c) => c.addAll(SHELL_URLS)).catch(() => {{}}).then(() => self.skipWaiting())
\t);
}});
self.addEventListener('activate', (event) => {{
\tevent.waitUntil(
\t\tcaches.keys().then((keys) => Promise.all(
\t\t\tkeys.filter((k) => k.startsWith('shu-ch1-') && k !== CACHE_NAME).map((k) => caches.delete(k))
\t\t)).then(() => self.clients.claim())
\t);
}});
self.addEventListener('fetch', (event) => {{
\tconst req = event.request;
\tif (req.method !== 'GET') return;
\tconst url = new URL(req.url);
\tif (url.origin !== location.origin) return;
\t// Skip giant on-demand city packs in SW CacheStorage to avoid iOS Safari 50MB quota eviction.
\tif (/(chengdu|hangzhou)\\.pck$/i.test(url.pathname)) return;
\t// Skip external streaming voice packs, OST/foley audio streams, and audition demo from SW CacheStorage.
\tif (url.pathname.includes('/voices/') || url.pathname.includes('/audio_stream/') || url.pathname.includes('/tts_demo/')) return;
\tif (url.pathname.endsWith('/') || url.pathname.endsWith('.html')) {{
\t\tevent.respondWith(
\t\t\tfetch(req).then((resp) => {{
\t\t\t\tif (resp && resp.ok && resp.type === 'basic') {{
\t\t\t\t\tconst cp = resp.clone();
\t\t\t\t\tcaches.open(CACHE_NAME).then((c) => c.put(req, cp)).catch(() => {{}});
\t\t\t\t}}
\t\t\t\treturn resp;
\t\t\t}}).catch(() => caches.match(req))
\t\t);
\t\treturn;
\t}}
\tif (/\\.(wasm|pck|js|png|jpg|webp|svg|webmanifest)$/.test(url.pathname)) {{
\t\t// Cache-First for content-hashed build assets (index.wasm?v=hash, index.pck?v=hash, index.js?v=hash, sword_arts.pck?v=ver).
\t\tevent.respondWith(
\t\t\tcaches.open(CACHE_NAME).then((c) => c.match(req).then((hit) => {{
\t\t\t\tif (hit) return hit;
\t\t\t\treturn fetch(req).then((resp) => {{
\t\t\t\t\tif (resp && resp.ok && resp.type === 'basic') {{
\t\t\t\t\t\tc.put(req, resp.clone()).catch(() => {{}});
\t\t\t\t\t}}
\t\t\t\t\treturn resp;
\t\t\t\t}});
\t\t\t}}))
\t\t);
\t}}
}});
""",
        encoding="utf-8",
    )

    print("Precompressing startup assets with gzip...")
    precompress_res = run_logged_subprocess(
        [sys.executable, str(ROOT / "tools" / "serve_preview.py"), "--precompress-only", "--directory", str(web_dir)],
        "serve_preview --precompress-only",
    )
    precompress_res.check_returncode()

    itch_zip_path: Path | None = None
    itch_zip_bytes = 0
    if not args.hd_lan:
        itch_zip_path, itch_zip_bytes = package_itch_release(web_dir, out_dir / "itch")
    story_graph_src = ROOT / "docs" / "narrative_design" / "story_graph_audit.html"
    if story_graph_src.is_file():
        shutil.copy2(story_graph_src, web_dir / "story_graph.html")
    # External streaming assets copied AFTER package_itch_release so itch ZIP stays lean & index.pck adds 0 KB.
    voices_src = ROOT / ".local" / "voices"
    if (voices_src / "manifest.json").is_file():
        shutil.copytree(voices_src, web_dir / "voices", dirs_exist_ok=True)
    audio_stream_src = ROOT / ".local" / "audio_stream"
    if (audio_stream_src / "manifest.json").is_file():
        shutil.copytree(audio_stream_src, web_dir / "audio_stream", dirs_exist_ok=True)
    tts_demo_src = ROOT / ".local" / "tts_demo"
    if (tts_demo_src / "index.html").is_file():
        shutil.copytree(tts_demo_src, web_dir / "tts_demo", dirs_exist_ok=True)

    raw_total = 0
    gz_total = 0
    index_pck_bytes = 0
    for name in ("index.wasm", "index.pck", "index.js"):
        raw = (web_dir / name).stat().st_size
        if name == "index.pck":
            index_pck_bytes = raw
        gz_path = web_dir / (name + ".gz")
        gz = gz_path.stat().st_size if gz_path.is_file() else raw
        raw_total += raw
        gz_total += gz
        print(f"  {name}: raw={raw/1e6:.2f} MB, gzip={gz/1e6:.2f} MB")
    cd_pck_bytes = (web_dir / "chengdu.pck").stat().st_size
    hz_pck_bytes = (web_dir / "hangzhou.pck").stat().st_size
    sw_pck_bytes = (web_dir / "sword_arts.pck").stat().st_size
    print(f"TOTAL Web startup: raw={raw_total/1e6:.2f} MB, gzip={gz_total/1e6:.2f} MB")
    print(f"ON-DEMAND sub-packs: chengdu.pck={cd_pck_bytes/1e6:.2f} MB, hangzhou.pck={hz_pck_bytes/1e6:.2f} MB, sword_arts.pck={sw_pck_bytes/1e6:.2f} MB")
    if args.hd_lan:
        print(f"HD-LAN MODE: index.pck={index_pck_bytes/1e6:.2f} MB (no 36MB downscale cap), hangzhou.pck={hz_pck_bytes/1e6:.2f} MB")
    else:
        print(f"BUDGET CHECK: index.pck={index_pck_bytes/1e6:.2f}/36.00 MB, hangzhou.pck={hz_pck_bytes/1e6:.2f}/68.50 MB")
        print(f"ITCH.IO clean ZIP: {itch_zip_path} ({itch_zip_bytes/1e6:.2f} MB)")
    if args.quiet:
        print(f"Godot build log: {godot_log_path}")

    receipt = {
        "entry": "res://scenes/chapter1.tscn",
        "hd_lan": bool(args.hd_lan),
        "staged_union_files": len(union_all),
        "core_files": len(core_files),
        "chengdu_files": len(cd_files),
        "hangzhou_files": len(hz_files),
        "webp_pngs": webp_compressed,
        "web_dir": str(web_dir),
        "itch_zip": str(itch_zip_path) if itch_zip_path else None,
        "itch_zip_bytes": itch_zip_bytes,
        "startup_raw_bytes": raw_total,
        "startup_gzip_bytes": gz_total,
        "chengdu_pck_bytes": cd_pck_bytes,
        "hangzhou_pck_bytes": hz_pck_bytes,
    }
    (out_dir / "build-receipt.json").write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
