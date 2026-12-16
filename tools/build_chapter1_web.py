#!/usr/bin/env python3
"""Stage and export a 3-pack Web release for Shu Chapter 1 (scenes/chapter1.tscn):

- index.pck (startup core): Chapter 1 mountain/town cultivation + all 3D HD-2D tactical battles
  (including Chengdu Wanli Bridge & Hangzhou West Lake 3D battlefields), Build/Codex/Save overlays.
- chengdu.pck (streamed on demand): Full 2D Chengdu City (54 districts, 105 residents, 24 stories).
- hangzhou.pck (streamed on demand): Full 2D Hangzhou City (54 Lin'an locations, 100 residents).
"""

import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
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
    "assets/fonts/ShuDemoSerif.ttf",
    "assets/fonts/ShuDialogueLabSerif.ttf",
    "assets/fonts/ShuFirstJourneySerif.ttf",
    "assets/fonts/ShuChengduDistrictSerif.ttf",
    "assets/fonts/ShuChengduHUDSerif.ttf",
    "assets/fonts/ShuHangzhouSerif.ttf",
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

CITY_CORE_EXCLUDES = {
    "games/shu_release_catalog.json",
    "games/shu_hangzhou_catalog.json",
    "scripts/chapter1/chapter1_chengdu_host_view.gd",
    "scripts/chapter1/chapter1_chengdu_session.gd",
    "scripts/chapter1/chapter1_hangzhou_host_view.gd",
    "addons/cultivation_mode/shu_release_city_view.gd",
    "addons/cultivation_mode/shu_hangzhou_mode_view.gd",
    "assets/art/chapter1_cast/uncle_guantao.svg",
    "assets/art/chapter1_cast/disciple_xiaotang.svg",
    "assets/art/chapter1_cast/disciple_yunzhou.svg",
    "assets/art/chapter1_cast/jiang_avatar.webp",
}

CHENGDU_SEEDS = [
    "games/shu_release_catalog.json",
    "scripts/chapter1/chapter1_chengdu_host_view.gd",
    "scripts/chapter1/chapter1_chengdu_session.gd",
    "addons/cultivation_mode/shu_release_city_view.gd",
    "assets/fonts/ShuChengduFirstStreetSerif.ttf",
    "assets/fonts/ShuChengduSerif.ttf",
    "assets/fonts/ShuChengduSouthgateSerif.ttf",
]
CHENGDU_DIRS = ["games/shu_release", "assets/art/chengdu_first_street_walk"]

HANGZHOU_SEEDS = [
    "games/shu_hangzhou_catalog.json",
    "scripts/chapter1/chapter1_hangzhou_host_view.gd",
    "addons/cultivation_mode/shu_hangzhou_mode_view.gd",
    "assets/fonts/ShuHupaoSerif.ttf",
    "assets/fonts/ShuJiuxiSerif.ttf",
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
    cd = collect_closure(CHENGDU_SEEDS, CHENGDU_DIRS) - core
    hz = collect_closure(HANGZHOU_SEEDS, HANGZHOU_DIRS, exclude_prefixes=TOWN_VOL_PREFIXES) - core
    stage_glbs = [
        f.relative_to(ROOT).as_posix()
        for f in (ROOT / "assets/art/battle_stages_3d").glob("stage_*.glb")
        if f.is_file()
    ]
    sword = collect_closure(stage_glbs, SWORD_ARTS_DIRS + SWORD_ARTS_EXTRA_DIRS) - core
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


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / ".local" / "build" / "chapter1-web")
    parser.add_argument("--skip-export", action="store_true")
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
                q, slim = 0.92, 0
            elif rel == "assets/art/xiake_ui/century_park_bg.webp":
                q, slim = 0.58, 1536
            elif rel == "assets/art/xiake_ui/song_dynasty_grand_map.webp":
                q, slim = 0.74, 1600
            elif rel.startswith("assets/art/ending_cgs/cg_ending_"):
                q, slim = 0.58, 1024
            elif is_story_cg:
                q, slim = 0.54, 960
            elif is_cast_bust:
                q, slim = 0.72, 512
            elif "jiang_sword_cycle/" in rel and not is_char_norm:
                q, slim = 0.26, 0
            elif "hd2d_combat_poses" in rel and is_char_norm:
                q, slim = 0.20, 0
            elif "hd2d_combat_poses" in rel:
                q, slim = 0.24, 0
            elif is_fixed_atlas and is_char_norm:
                q, slim = 0.26, 0
            elif is_fixed_atlas:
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
                q, slim = 0.80, 0
            elif rel.startswith("assets/art/battle_plates/"):
                q, slim = 0.56, 1080
            elif rel.startswith(("assets/art/tea-memory/", "assets/art/weather3/")):
                q, slim = 0.48, 840
            else:
                q, slim = 0.60, 1024
            write_lossy_webp_import(stage_dir, rel, q, mipmaps=is_3d_tex, fix_alpha=not is_char_norm, size_limit=slim, lossless=is_lossless)
            webp_compressed += 1

    project_godot = """config_version=5

[application]
config/name="蜀山行记 · 蜀山三日"
config/version="0.5.0-chapter1"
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

[rendering]
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
lights_and_shadows/directional_shadow/size=4096
lights_and_shadows/directional_shadow/size.mobile=4096
lights_and_shadows/directional_shadow/soft_shadow_filter_quality=3
lights_and_shadows/directional_shadow/soft_shadow_filter_quality.mobile=3
lights_and_shadows/positional_shadow/atlas_size=4096
lights_and_shadows/positional_shadow/atlas_size.mobile=4096
textures/default_filters/use_nearest_mipmap_filter=false
environment/defaults/default_clear_color=Color(0.93, 0.90, 0.83, 1)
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

    print("Importing unified staged project in Godot 4.7.2...")
    for attempt in range(3):
        res = subprocess.run([GODOT_BIN, "--headless", "--path", str(stage_dir), "--import"])
        if res.returncode == 0:
            break
        if attempt == 2:
            res.check_returncode()
        print(f"Godot --import transient exit {res.returncode}, retrying ({attempt + 2}/3)...")

    sub_project_godot = """config_version=5

[application]
config/name="蜀山行记 · 双城分包"
config/features=PackedStringArray("4.7", "GL Compatibility")
"""
    populate_sub_stage(stage_dir, stage_core, core_files, project_godot, export_presets, True)
    populate_sub_stage(stage_dir, stage_chengdu, cd_files, sub_project_godot, export_presets, False)
    populate_sub_stage(stage_dir, stage_hangzhou, hz_files, sub_project_godot, export_presets, False)
    populate_sub_stage(stage_dir, stage_sword_arts, sword_files, sub_project_godot, export_presets, False)

    def run_godot_export(cmd: list[str], out_path: Path, label: str) -> None:
        print(f"Exporting {label}...")
        for attempt in range(3):
            res = subprocess.run(cmd)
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

    index_html_path = web_dir / "index.html"
    if index_html_path.is_file():
        html_src = index_html_path.read_text(encoding="utf-8")
        old_check = "const missing = Engine.getMissingFeatures({\n\t\tthreads: GODOT_THREADS_ENABLED,\n\t});"
        new_check = (
            "const missing = Engine.getMissingFeatures({\n\t\tthreads: GODOT_THREADS_ENABLED,\n\t})"
            ".filter((item) => GODOT_THREADS_ENABLED || !item.startsWith('Secure Context'));"
        )
        if old_check in html_src:
            html_src = html_src.replace(old_check, new_check, 1)
        fast_stream_js = """const engine = new Engine(GODOT_CONFIG);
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
};"""
        html_src = re.sub(
            r'<meta\s+name="viewport"[^>]*>',
            '<meta name="viewport" content="width=device-width, user-scalable=no, initial-scale=1.0, maximum-scale=1.0, viewport-fit=cover">',
            html_src,
            count=1,
        )
        if '#mobile-orient-tip' not in html_src and '</head>' in html_src:
            mobile_touch_css = """\t<link rel="manifest" href="manifest.webmanifest">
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
\t\t}
\t\t#mobile-orient-tip {
\t\t\tdisplay: none;
\t\t\tposition: fixed;
\t\t\tleft: 12px;
\t\t\tright: 12px;
\t\t\tbottom: max(12px, env(safe-area-inset-bottom));
\t\t\tz-index: 9999;
\t\t\talign-items: center;
\t\t\tjustify-content: space-between;
\t\t\tgap: 10px;
\t\t\tpadding: 9px 14px;
\t\t\tbackground: rgba(17, 26, 22, 0.92);
\t\t\tborder: 1px solid #d6b162;
\t\t\tborder-radius: 8px;
\t\t\tcolor: #f4ead3;
\t\t\tfont-size: 13px;
\t\t\tbox-shadow: 0 4px 16px rgba(0, 0, 0, 0.45);
\t\t}
\t\t#mobile-orient-tip button {
\t\t\tbackground: #2d6355;
\t\t\tcolor: #fff6de;
\t\t\tborder: 1px solid #d6b162;
\t\t\tborder-radius: 5px;
\t\t\tpadding: 4px 10px;
\t\t\tfont-size: 12px;
\t\t\tcursor: pointer;
\t\t\twhite-space: nowrap;
\t\t}
\t\t@media (max-width: 760px) and (orientation: portrait) {
\t\t\t#mobile-orient-tip.shu-tip-active {
\t\t\t\tdisplay: flex;
\t\t\t}
\t\t}
\t</style>
</head>"""
            html_src = html_src.replace("</head>", mobile_touch_css, 1)
        html_src = html_src.replace("const engine = new Engine(GODOT_CONFIG);", fast_stream_js, 1)
        html_src = html_src.replace('<script src="index.js"></script>', '<script src="index.js?v=release1"></script>')
        if '<div id="status-notice"></div>' in html_src and 'id="shu-loader-card"' not in html_src:
            loader_card_html = """<div id="shu-loader-card">
\t\t\t<span class="shu-seal">蜀山绘卷</span>
\t\t\t<h1>蜀 · 蜀山剑心录</h1>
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
					if (pct) pct.textContent = stageTxt + ' ' + p + '%';
				}"""
        if old_progress in html_src:
            html_src = html_src.replace(old_progress, new_progress, 1)
        if 'id="mobile-orient-tip"' not in html_src and '</body>' in html_src:
            orient_tip_html = """<div id="mobile-orient-tip" class="shu-tip-active" role="status">
\t<span>横屏游玩视野更佳 · 战场支持双指缩放与单指拖移</span>
\t<button type="button" id="mobile-orient-dismiss">知道了</button>
</div>
<script>
(function(){
\tvar tip = document.getElementById('mobile-orient-tip');
\tvar btn = document.getElementById('mobile-orient-dismiss');
\ttry { if (sessionStorage.getItem('shu_orient_tip_off') === '1' && tip) tip.classList.remove('shu-tip-active'); } catch(e) {}
\tif (btn && tip) btn.addEventListener('click', function(){
\t\ttip.classList.remove('shu-tip-active');
\t\ttry { sessionStorage.setItem('shu_orient_tip_off', '1'); } catch(e) {}
\t});
\tvar tips = [
\t\t'蜀山剑诀：战棋侧击与背袭皆可大幅增益，湿石雷雨时震退尤胜。',
\t\t'江湖夜雨：在「闲逛」中切换昼夜与点触檐灯古碑，同门会有不同回应。',
\t\t'神兵秘录：双城行商与奇遇所获古玉宝剑，可于剑心台装配共鸣。',
\t\t'轻盈帧率：手机端可在「设置」选择均衡或省电画质，切换顺滑自如。'
\t];
\tvar tipIdx = 0;
\tvar tipEl = document.getElementById('shu-load-tip');
\tvar tipTimer = setInterval(function(){
\t\tif (!document.getElementById('shu-loader-card')) { clearInterval(tipTimer); return; }
\t\ttipIdx = (tipIdx + 1) % tips.length;
\t\tif (tipEl) tipEl.textContent = tips[tipIdx];
\t}, 3200);
\tif ('serviceWorker' in navigator && (location.protocol === 'https:' || location.hostname === '127.0.0.1' || location.hostname === 'localhost')) {
\t\tnavigator.serviceWorker.register('sw.js').catch(function(){});
\t}
})();
</script>
</body>"""
            html_src = html_src.replace("</body>", orient_tip_html, 1)
        index_html_path.write_text(html_src, encoding="utf-8")

    manifest_path = web_dir / "manifest.webmanifest"
    manifest_path.write_text(
        json.dumps(
            {
                "name": "蜀山剑心录",
                "short_name": "蜀山剑心录",
                "display": "standalone",
                "background_color": "#111a16",
                "theme_color": "#111a16",
                "start_url": "./index.html",
            },
            ensure_ascii=False,
            indent=2,
        ),
        encoding="utf-8",
    )

    pck_hash = hashlib.sha256((web_dir / "index.pck").read_bytes()).hexdigest()[:10] if (web_dir / "index.pck").is_file() else "dev"
    sw_path = web_dir / "sw.js"
    sw_path.write_text(
        f"""const CACHE_NAME = 'shu-ch1-web-{pck_hash}';
self.addEventListener('install', () => {{
\tself.skipWaiting();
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
\tif (/\\.(wasm|pck|js|png|webp|svg|webmanifest)$/.test(url.pathname)) {{
\t\tevent.respondWith(
\t\t\tfetch(req).then((resp) => {{
\t\t\t\tif (resp && resp.ok && resp.type === 'basic') {{
\t\t\t\t\tconst cp = resp.clone();
\t\t\t\t\tcaches.open(CACHE_NAME).then((c) => c.put(req, cp)).catch(() => {{}});
\t\t\t\t}}
\t\t\t\treturn resp;
\t\t\t}}).catch(() => caches.match(req))
\t\t);
\t}}
}});
""",
        encoding="utf-8",
    )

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

    print("Precompressing startup assets with gzip...")
    subprocess.run(
        [sys.executable, str(ROOT / "tools" / "serve_preview.py"), "--precompress-only", "--directory", str(web_dir)],
        check=True,
    )

    raw_total = 0
    gz_total = 0
    for name in ("index.wasm", "index.pck", "index.js"):
        raw = (web_dir / name).stat().st_size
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

    receipt = {
        "entry": "res://scenes/chapter1.tscn",
        "staged_union_files": len(union_all),
        "core_files": len(core_files),
        "chengdu_files": len(cd_files),
        "hangzhou_files": len(hz_files),
        "webp_pngs": webp_compressed,
        "web_dir": str(web_dir),
        "startup_raw_bytes": raw_total,
        "startup_gzip_bytes": gz_total,
        "chengdu_pck_bytes": cd_pck_bytes,
        "hangzhou_pck_bytes": hz_pck_bytes,
    }
    (out_dir / "build-receipt.json").write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
