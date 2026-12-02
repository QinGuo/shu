"""Stage an isolated v0.2 engine preview; never change the formal game entry.

Standard library only. Run import/export against the returned directory with
the pinned Godot and the workstation build wrapper.
"""
from __future__ import annotations
import argparse
import hashlib
import json
import re
import shutil
import subprocess
import sys
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_ENTRY = "scenes/demos/cultivation_engine_v02_tea.tscn"
DEFAULT_TITLE = "养成引擎 · 归剑问天 v0.2"
DEFAULT_APP_VERSION = "0.2.1"
DEFAULT_USER_DIR = "shu-cultivation-engine-v02-tea"
SWORD_SETS = "assets/art/jiang_sword_cycle/sets.json"
MOTION_ATLAS_QUALITY = 0.92

def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()

def validate_entry(entry: str) -> str:
    if not entry or "\\" in entry:
        raise SystemExit("--entry must be a relative scenes/demos .tscn path")
    path = Path(entry)
    parts = path.parts
    if (path.is_absolute() or path.as_posix() != entry or ".." in parts
            or len(parts) < 3 or parts[:2] != ("scenes", "demos") or path.suffix != ".tscn"):
        raise SystemExit("--entry must be a relative scenes/demos .tscn path")
    scene = ROOT.joinpath(*parts)
    if scene.is_symlink() or not scene.is_file():
        raise SystemExit("--entry must name an existing repository scene: " + entry)
    try:
        repo_root = ROOT.resolve()
        demos_root = (ROOT / "scenes" / "demos").resolve(strict=True)
        resolved_scene = scene.resolve(strict=True)
    except OSError:
        raise SystemExit("--entry must name an existing repository scene: " + entry)
    if not demos_root.is_relative_to(repo_root) or not resolved_scene.is_relative_to(demos_root):
        raise SystemExit("--entry must resolve inside the repository scenes/demos directory")
    return path.as_posix()

def sword_atlas_pages(target: Path, hashes: dict[str, str]) -> list[str]:
    sets = json.loads((target / SWORD_SETS).read_text())["sets"]
    pages = set()
    for sword_set in sets:
        manifest = sword_set["manifest_path"].removeprefix("res://")
        if manifest not in hashes:
            raise SystemExit("Missing staged sword motion manifest: " + manifest)
        for resource in json.loads((target / manifest).read_text())["atlas_pages"]:
            page = resource.removeprefix("res://")
            if (not resource.startswith("res://") or page not in hashes
                    or Path(page).parent != Path(manifest).parent or Path(page).suffix != ".png"):
                raise SystemExit("Invalid sword motion atlas page: " + resource)
            pages.add(page)
    return sorted(pages)

def import_cache_stem(rel: str) -> str:
    resource = "res://" + rel
    # Godot keys its texture cache by the source resource path.
    return Path(rel).name + "-" + hashlib.md5(resource.encode(), usedforsecurity=False).hexdigest()

def write_motion_atlas_import(target: Path, rel: str) -> None:
    resource = "res://" + rel
    output = "res://.godot/imported/" + import_cache_stem(rel) + ".ctex"
    (target / (rel + ".import")).write_text(f'''[remap]
importer="texture"
type="CompressedTexture2D"
path={json.dumps(output)}
metadata={{"vram_texture": false}}

[deps]
source_file={json.dumps(resource)}
dest_files=[{json.dumps(output)}]

[params]
compress/mode=1
compress/lossy_quality={MOTION_ATLAS_QUALITY}
process/fix_alpha_border=true
''')

def stage(output: Path, reuse_stage: Path | None = None,
          entry: str = DEFAULT_ENTRY, title: str = DEFAULT_TITLE,
          app_version: str = DEFAULT_APP_VERSION, user_dir: str = DEFAULT_USER_DIR,
          *, compact_motion_atlases: bool = False) -> dict:
    if not output.is_absolute() or not output.is_dir():
        raise SystemExit("--output must be an existing absolute build directory")
    entry = validate_entry(entry)
    if not title or not app_version or not user_dir:
        raise SystemExit("--title, --app-version and --user-dir must be non-empty")
    resource_entry = "res://" + entry
    reuse_hashes = {}
    reuse_pages = []
    if reuse_stage is not None:
        if sys.platform != "darwin" or not reuse_stage.is_absolute() or not (reuse_stage / "build-info.json").is_file():
            raise SystemExit("--reuse-stage requires an existing local macOS APFS stage")
        if reuse_stage.stat().st_dev != output.stat().st_dev:
            raise SystemExit("APFS reuse must stay on the same development volume")
        reuse_info = json.loads((reuse_stage / "build-info.json").read_text())
        reuse_hashes = reuse_info["source_hashes"]
        reuse_pages = reuse_info.get("motion_atlas_import", {}).get("pages", [])
        if reuse_hashes.get(".engine-version") != sha(ROOT / ".engine-version"):
            raise SystemExit("Reuse stage engine version mismatch")
    target = output / ("stage-" + uuid.uuid4().hex[:12])
    paths = [ROOT / entry]
    # The regression scripts preload retained engine entry scenes.
    paths.extend((ROOT / "scenes/demos").glob("cultivation_engine_v0*.tscn"))
    for folder in ["addons/cultivation_mode", "games"]:
        paths.extend(p for p in (ROOT / folder).rglob("*") if p.suffix in {".gd", ".json"})
    paths += [ROOT / "assets/fonts/ShuCultivationEngineSerif.ttf",
              ROOT / "assets/fonts/source-cultivation-engine.json", ROOT / "assets/fonts/OFL-Serif.txt"]
    paths += [ROOT / "tools/build_cultivation_engine.py", ROOT / "tools/rebuild_cultivation_engine_font.py",
              ROOT / ".engine-version", ROOT / "addons/cultivation_mode/README.md", ROOT / "games/README.md"]
    if entry in {"scenes/demos/cultivation_engine_v02_mentor.tscn",
                 "scenes/demos/cultivation_engine_v03_town.tscn",
                 "scenes/demos/cultivation_engine_v04_town_walk.tscn",
                 "scenes/demos/cultivation_engine_v05_town_hd2d.tscn"}:
        paths += [ROOT / "trunk/mentor-slow-half-step.json", ROOT / "trunk/mentor-practice-report.json",
                  ROOT / "assets/audio/mentor_pause/manifest.json",
                  ROOT / "assets/audio/mentor_practice_report/manifest.json"]
    if entry in {"scenes/demos/cultivation_engine_v41_morning_lesson.tscn",
                 "scenes/demos/cultivation_engine_v42_dawn_rest.tscn",
                 "scenes/demos/cultivation_engine_v43_river_tag.tscn",
                 "scenes/demos/cultivation_engine_v44_read_intent.tscn",
                 "scenes/demos/cultivation_engine_v45_sword_training.tscn",
                 "scenes/demos/cultivation_engine_v46_first_outing.tscn",
                 "scenes/demos/cultivation_engine_v47_companion_handoff.tscn",
                 "scenes/demos/cultivation_engine_v48_tray_mark.tscn",
                 "scenes/demos/cultivation_engine_v49_mountain_battle.tscn",
                 "scenes/demos/cultivation_engine_v50_journey_journal.tscn",
                 "scenes/demos/cultivation_engine_v51_first_journey_review.tscn",
                 "scenes/demos/cultivation_engine_v52_partner_opening.tscn",
                 "scenes/demos/cultivation_engine_v53_combat_status.tscn",
                 "scenes/demos/cultivation_engine_v54_lesson_schedule.tscn",
                 "scenes/demos/cultivation_engine_v55_relay_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v56_bridge_breathing.tscn",
                 "scenes/demos/cultivation_engine_v57_bridge_lesson.tscn",
                 "scenes/demos/cultivation_engine_v58_first_chapter.tscn",
                 "scenes/demos/cultivation_engine_v59_noon_journal.tscn",
                 "scenes/demos/cultivation_engine_v60_duel_rematch.tscn",
                 "scenes/demos/cultivation_engine_v62_hybrid_formation.tscn",
                 "scenes/demos/cultivation_engine_v63_bridge_formation.tscn",
                 "scenes/demos/cultivation_engine_v64_relay_formation.tscn",
                 "scenes/demos/cultivation_engine_v65_duel_formation.tscn",
                 "scenes/demos/cultivation_engine_v66_wooden_formation.tscn",
                 "scenes/demos/cultivation_engine_v67_trial_formation.tscn",
                 "scenes/demos/cultivation_engine_v68_sword_impact.tscn",
                 "scenes/demos/cultivation_engine_v69_mountain_court.tscn",
                 "scenes/demos/cultivation_engine_v70_opening_forecast.tscn",
                 "scenes/demos/cultivation_engine_v71_bridge_forecast.tscn",
                 "scenes/demos/cultivation_engine_v72_sword_forms.tscn",
                 "scenes/demos/cultivation_engine_v73_mountain_duels.tscn",
                 "scenes/demos/cultivation_engine_v74_court_readability.tscn",
                 "scenes/demos/cultivation_engine_v75_ordered_duels.tscn",
                 "scenes/demos/cultivation_engine_v76_wooden_puppets.tscn",
                 "scenes/demos/cultivation_engine_v77_duel_forecast.tscn",
                 "scenes/demos/cultivation_engine_v78_tinglan_fighter.tscn",
                 "scenes/demos/cultivation_engine_v79_court_sound.tscn",
                 "scenes/demos/cultivation_engine_v80_court_dialogue.tscn",
                 "scenes/demos/cultivation_engine_v81_guarded_exchange.tscn",
                 "scenes/demos/cultivation_engine_v82_bridge_bandits.tscn",
                 "scenes/demos/cultivation_engine_v83_trial_puppets.tscn",
                 "scenes/demos/cultivation_engine_v84_battle_review.tscn",
                 "scenes/demos/cultivation_engine_v85_bridge_orders.tscn",
                 "scenes/demos/cultivation_engine_v86_battle_pacing.tscn",
                 "scenes/demos/cultivation_engine_v87_bridge_dialogue.tscn",
                 "scenes/demos/cultivation_engine_v88_bridge_returning_tide.tscn",
                 "scenes/demos/cultivation_engine_v89_bridge_placement_trial.tscn",
                 "scenes/demos/cultivation_engine_v90_bridge_site_light.tscn",
                 "scenes/demos/cultivation_engine_v91_battle_portrait.tscn",
                 "scenes/demos/cultivation_engine_v92_bridge_deployment_drag.tscn",
                 "scenes/demos/cultivation_engine_v93_battle_contact_log.tscn",
                 "scenes/demos/cultivation_engine_v94_bridge_mentor_report.tscn",
                 "scenes/demos/cultivation_engine_v95_bridge_rehearsal_lineup.tscn",
                 "scenes/demos/cultivation_engine_v96_wooden_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v97_wooden_entry_preview.tscn",
                 "scenes/demos/cultivation_engine_v98_bridge_rehearsal_handoff.tscn",
                 "scenes/demos/cultivation_engine_v99_jiang_sword_contact.tscn",
                 "scenes/demos/cultivation_engine_v100_wooden_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v101_wooden_deployment.tscn",
                 "scenes/demos/cultivation_engine_v102_wooden_ground_actions.tscn",
                 "scenes/demos/cultivation_engine_v103_veranda_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v104_wooden_mentor_review.tscn",
                 "scenes/demos/cultivation_engine_v105_pine_gate_collapse.tscn",
                 "scenes/demos/cultivation_engine_v106_wooden_comparison.tscn",
                 "scenes/demos/cultivation_engine_v107_wooden_opening_target.tscn",
                 "scenes/demos/cultivation_engine_v108_wooden_opening_trace.tscn",
                 "scenes/demos/cultivation_engine_v109_wooden_cover.tscn",
                 "scenes/demos/cultivation_engine_v110_wooden_staggered.tscn",
                 "scenes/demos/cultivation_engine_v111_wooden_plan.tscn",
                 "scenes/demos/cultivation_engine_v112_contact_effects.tscn",
                 "scenes/demos/cultivation_engine_v113_tinglan_guard.tscn",
                 "scenes/demos/cultivation_engine_v114_wooden_reach.tscn",
                 "scenes/demos/cultivation_engine_v115_wooden_mobile.tscn",
                 "scenes/demos/cultivation_engine_v116_wooden_approach.tscn",
                 "scenes/demos/cultivation_engine_v117_wooden_charge.tscn",
                 "scenes/demos/cultivation_engine_v118_wooden_lesson.tscn",
                 "scenes/demos/cultivation_engine_v119_wooden_focus.tscn",
                 "scenes/demos/cultivation_engine_v120_bridge_focus.tscn",
                 "scenes/demos/cultivation_engine_v121_deployment_picker.tscn",
                 "scenes/demos/cultivation_engine_v122_paved_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v123_deployment_readout.tscn",
                 "scenes/demos/cultivation_engine_v124_rehearsal_review.tscn",
                 "scenes/demos/cultivation_engine_v125_wheeled_charge.tscn",
                 "scenes/demos/cultivation_engine_v126_formal_charge.tscn",
                 "scenes/demos/cultivation_engine_v127_courtyard_approach.tscn",
                 "scenes/demos/cultivation_engine_v128_returning_tide.tscn",
                 "scenes/demos/cultivation_engine_v129_bridge_tide.tscn",
                 "scenes/demos/cultivation_engine_v130_cover_practice.tscn",
                 "scenes/demos/cultivation_engine_v131_impact_focus.tscn",
                 "scenes/demos/cultivation_engine_v132_bridge_review.tscn",
                 "scenes/demos/cultivation_engine_v133_manual_formation.tscn",
                 "scenes/demos/cultivation_engine_v134_manual_comparison.tscn",
                 "scenes/demos/cultivation_engine_v135_exchange_portraits.tscn",
                 "scenes/demos/cultivation_engine_v136_bridge_dispatch.tscn",
                 "scenes/demos/cultivation_engine_v137_guard_comparison.tscn",
                 "scenes/demos/cultivation_engine_v138_close_review.tscn",
                 "scenes/demos/cultivation_engine_v139_attack_replay.tscn",
                 "scenes/demos/cultivation_engine_v140_first_trail.tscn",
                 "scenes/demos/cultivation_engine_v141_touch_formation.tscn",
                 "scenes/demos/cultivation_engine_v142_courtyard_exchange.tscn",
                 "scenes/demos/cultivation_engine_v143_charge_tile.tscn",
                 "scenes/demos/cultivation_engine_v144_basket_contact.tscn",
                 "scenes/demos/cultivation_engine_v145_trial_battle.tscn",
                 "scenes/demos/cultivation_engine_v146_duel_openings.tscn",
                 "scenes/demos/cultivation_engine_v147_courtyard_strikes.tscn",
                 "scenes/demos/cultivation_engine_v148_duel_to_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v149_courtyard_dusk.tscn",
                 "scenes/demos/cultivation_engine_v150_courtyard_routes.tscn",
                 "scenes/demos/cultivation_engine_v151_courtyard_focus.tscn",
                 "scenes/demos/cultivation_engine_v152_escort_focus.tscn",
                 "scenes/demos/cultivation_engine_v153_duel_contact.tscn",
                 "scenes/demos/cultivation_engine_v154_duel_practice.tscn",
                 "scenes/demos/cultivation_engine_v155_mountain_duel_court.tscn",
                 "scenes/demos/cultivation_engine_v156_escort_contact.tscn",
                 "scenes/demos/cultivation_engine_v157_woven_basket.tscn",
                 "scenes/demos/cultivation_engine_v158_jiang_guard.tscn",
                 "scenes/demos/cultivation_engine_v159_blade_trails.tscn",
                 "scenes/demos/cultivation_engine_v160_duel_landings.tscn",
                 "scenes/demos/cultivation_engine_v161_bamboo_trial.tscn",
                 "scenes/demos/cultivation_engine_v162_trial_exchanges.tscn",
                 "scenes/demos/cultivation_engine_v163_trial_orders.tscn",
                 "scenes/demos/cultivation_engine_v164_trial_practice.tscn",
                 "scenes/demos/cultivation_engine_v165_trial_guard_detail.tscn",
                 "scenes/demos/cultivation_engine_v166_trial_corridor_study.tscn",
                 "scenes/demos/cultivation_engine_v167_first_town_handoff.tscn",
                 "scenes/demos/cultivation_engine_v168_bamboo_knot.tscn",
                 "scenes/demos/cultivation_engine_v169_bridge_approach.tscn",
                 "scenes/demos/cultivation_engine_v170_bridge_bandit_motion.tscn",
                 "scenes/demos/cultivation_engine_v171_bridge_receipt.tscn",
                 "scenes/demos/cultivation_engine_v172_bridge_river.tscn",
                 "scenes/demos/cultivation_engine_v173_bridge_sound.tscn",
                 "scenes/demos/cultivation_engine_v174_courtyard_field.tscn",
                 "scenes/demos/cultivation_engine_v175_full_battlefield.tscn",
                 "scenes/demos/cultivation_engine_v176_morning_footwork.tscn",
                 "scenes/demos/cultivation_engine_v177_river_insight.tscn",
                 "scenes/demos/cultivation_engine_v178_courtyard_contact.tscn",
                 "scenes/demos/cultivation_engine_v179_courtyard_steps.tscn",
                 "scenes/demos/cultivation_engine_v180_bridge_footwork.tscn",
                 "scenes/demos/cultivation_engine_v181_bridge_guard_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v182_bamboo_first_strike.tscn",
                 "scenes/demos/cultivation_engine_v183_court_walkways.tscn",
                 "scenes/demos/cultivation_engine_v184_duel_opening_orders.tscn",
                 "scenes/demos/cultivation_engine_v185_wooden_sweep_retry.tscn",
                 "scenes/demos/cultivation_engine_v186_practice_cover.tscn",
                 "scenes/demos/cultivation_engine_v187_battle_entrance.tscn",
                 "scenes/demos/cultivation_engine_v188_bridge_deployment.tscn",
                 "scenes/demos/cultivation_engine_v189_guard_difference.tscn",
                 "scenes/demos/cultivation_engine_v190_duel_recoil.tscn",
                 "scenes/demos/cultivation_engine_v191_duel_defeat.tscn",
                 "scenes/demos/cultivation_engine_v192_duel_retry.tscn",
                 "scenes/demos/cultivation_engine_v193_duel_courtesy.tscn",
                 "scenes/demos/cultivation_engine_v194_first_trial_choice.tscn",
                 "scenes/demos/cultivation_engine_v195_bridge_packing.tscn",
                 "scenes/demos/cultivation_engine_v196_bridge_report_study.tscn",
                 "scenes/demos/cultivation_engine_v197_courtyard_overview.tscn",
                 "scenes/demos/cultivation_engine_v198_courtyard_charge_trace.tscn",
                 "scenes/demos/cultivation_engine_v199_courtyard_charge_review.tscn",
                 "scenes/demos/cultivation_engine_v200_bridge_arrival_scene.tscn",
                 "scenes/demos/cultivation_engine_v201_bridge_arrival_orders.tscn",
                 "scenes/demos/cultivation_engine_v202_bridge_aftermath.tscn",
                 "scenes/demos/cultivation_engine_v203_bridge_guard_costs.tscn",
                 "scenes/demos/cultivation_engine_v204_linked_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v205_bridge_retreat_motion.tscn",
                 "scenes/demos/cultivation_engine_v206_bridge_actual_comparison.tscn",
                 "scenes/demos/cultivation_engine_v207_bridge_report_redeployment.tscn",
                 "scenes/demos/cultivation_engine_v208_bridge_relay_lineup.tscn",
                 "scenes/demos/cultivation_engine_v209_courtyard_arrival.tscn",
                 "scenes/demos/cultivation_engine_v210_courtyard_roles.tscn",
                 "scenes/demos/cultivation_engine_v211_courtyard_bottleneck.tscn",
                 "scenes/demos/cultivation_engine_v212_courtyard_south_step.tscn",
                 "scenes/demos/cultivation_engine_v213_south_form.tscn",
                 "scenes/demos/cultivation_engine_v214_pine_lesson.tscn",
                 "scenes/demos/cultivation_engine_v215_courtyard_pine_shadows.tscn",
                 "scenes/demos/cultivation_engine_v216_courtyard_exchange_readout.tscn",
                 "scenes/demos/cultivation_engine_v217_jiang_battle_costume.tscn",
                 "scenes/demos/cultivation_engine_v218_wooden_replay_archive.tscn",
                 "scenes/demos/cultivation_engine_v219_courtyard_route_dialogue.tscn",
                 "scenes/demos/cultivation_engine_v220_courtyard_drag_preview.tscn",
                 "scenes/demos/cultivation_engine_v221_courtyard_trial_compare.tscn",
                 "scenes/demos/cultivation_engine_v222_wooden_winning_pine.tscn",
                 "scenes/demos/cultivation_engine_v223_bamboo_pine.tscn",
                 "scenes/demos/cultivation_engine_v224_duel_exchange.tscn",
                 "scenes/demos/cultivation_engine_v225_first_duel_route.tscn",
                 "scenes/demos/cultivation_engine_v226_duel_town_route.tscn",
                 "scenes/demos/cultivation_engine_v227_knot_return.tscn",
                 "scenes/demos/cultivation_engine_v228_bamboo_details.tscn",
                 "scenes/demos/cultivation_engine_v229_bamboo_terrain.tscn",
                 "scenes/demos/cultivation_engine_v230_bamboo_arrival.tscn",
                 "scenes/demos/cultivation_engine_v231_bamboo_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v232_formation_keyboard.tscn",
                 "scenes/demos/cultivation_engine_v233_bamboo_ground_light.tscn",
                 "scenes/demos/cultivation_engine_v234_courtyard_south.tscn",
                 "scenes/demos/cultivation_engine_v235_bridge_arches.tscn",
                 "scenes/demos/cultivation_engine_v236_courtyard_simple.tscn",
                 "scenes/demos/cultivation_engine_v237_courtyard_contacts.tscn",
                 "scenes/demos/cultivation_engine_v238_duel_arrival.tscn",
                 "scenes/demos/cultivation_engine_v239_duel_terrain.tscn",
                 "scenes/demos/cultivation_engine_v240_duel_pine_followup.tscn",
                 "scenes/demos/cultivation_engine_v241_courtyard_ground.tscn",
                 "scenes/demos/cultivation_engine_v242_court_arrivals.tscn",
                 "scenes/demos/cultivation_engine_v243_bridge_ground.tscn",
                 "scenes/demos/cultivation_engine_v244_bamboo_footpath.tscn",
                 "scenes/demos/cultivation_engine_v245_sword_court_ground.tscn",
                 "scenes/demos/cultivation_engine_v246_battlefield_cover.tscn",
                 "scenes/demos/cultivation_engine_v247_duel_loss_journey.tscn",
                 "scenes/demos/cultivation_engine_v248_formation_beat_step.tscn",
                 "scenes/demos/cultivation_engine_v249_court_debrief_handoff.tscn",
                 "scenes/demos/cultivation_engine_v250_sword_court_clay.tscn",
                 "scenes/demos/cultivation_engine_v251_courtyard_terrain.tscn",
                 "scenes/demos/cultivation_engine_v252_paused_beat_summary.tscn",
                 "scenes/demos/cultivation_engine_v253_bridge_route.tscn",
                 "scenes/demos/cultivation_engine_v254_bamboo_rock_preview.tscn",
                 "scenes/demos/cultivation_engine_v255_trial_archive.tscn",
                 "scenes/demos/cultivation_engine_v256_bridge_delivery_handoff.tscn",
                 "scenes/demos/cultivation_engine_v257_courtyard_charge.tscn",
                 "scenes/demos/cultivation_engine_v258_courtyard_route_choice.tscn",
                 "scenes/demos/cultivation_engine_v259_journey_morning_handoff.tscn",
                 "scenes/demos/cultivation_engine_v260_trial_morning_review.tscn",
                 "scenes/demos/cultivation_engine_v261_trial_return_debrief.tscn",
                 "scenes/demos/cultivation_engine_v262_courtyard_portrayal.tscn",
                 "scenes/demos/cultivation_engine_v263_bridge_arrival_preview.tscn",
                 "scenes/demos/cultivation_engine_v264_pine_duel_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v265_first_duel_archive.tscn",
                 "scenes/demos/cultivation_engine_v266_receipt_layout.tscn",
                 "scenes/demos/cultivation_engine_v267_bamboo_canopy.tscn",
                 "scenes/demos/cultivation_engine_v268_courtyard_impact.tscn",
                 "scenes/demos/cultivation_engine_v269_courtyard_departure.tscn",
                 "scenes/demos/cultivation_engine_v270_courtyard_eaves.tscn",
                 "scenes/demos/cultivation_engine_v271_courtyard_mentor_archive.tscn",
                 "scenes/demos/cultivation_engine_v272_courtyard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v273_bridge_guard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v274_bridge_staff.tscn"}:
        paths.append(ROOT / "trunk/morning-lesson.json")
    if entry in {"scenes/demos/cultivation_engine_v62_hybrid_formation.tscn",
                 "scenes/demos/cultivation_engine_v63_bridge_formation.tscn",
                 "scenes/demos/cultivation_engine_v64_relay_formation.tscn",
                 "scenes/demos/cultivation_engine_v65_duel_formation.tscn",
                 "scenes/demos/cultivation_engine_v66_wooden_formation.tscn",
                 "scenes/demos/cultivation_engine_v67_trial_formation.tscn",
                 "scenes/demos/cultivation_engine_v68_sword_impact.tscn",
                 "scenes/demos/cultivation_engine_v69_mountain_court.tscn",
                 "scenes/demos/cultivation_engine_v70_opening_forecast.tscn",
                 "scenes/demos/cultivation_engine_v71_bridge_forecast.tscn",
                 "scenes/demos/cultivation_engine_v72_sword_forms.tscn",
                 "scenes/demos/cultivation_engine_v73_mountain_duels.tscn",
                 "scenes/demos/cultivation_engine_v74_court_readability.tscn",
                 "scenes/demos/cultivation_engine_v75_ordered_duels.tscn",
                 "scenes/demos/cultivation_engine_v76_wooden_puppets.tscn",
                 "scenes/demos/cultivation_engine_v77_duel_forecast.tscn",
                 "scenes/demos/cultivation_engine_v78_tinglan_fighter.tscn",
                 "scenes/demos/cultivation_engine_v79_court_sound.tscn",
                 "scenes/demos/cultivation_engine_v80_court_dialogue.tscn",
                 "scenes/demos/cultivation_engine_v81_guarded_exchange.tscn",
                 "scenes/demos/cultivation_engine_v82_bridge_bandits.tscn",
                 "scenes/demos/cultivation_engine_v83_trial_puppets.tscn",
                 "scenes/demos/cultivation_engine_v84_battle_review.tscn",
                 "scenes/demos/cultivation_engine_v85_bridge_orders.tscn",
                 "scenes/demos/cultivation_engine_v86_battle_pacing.tscn",
                 "scenes/demos/cultivation_engine_v87_bridge_dialogue.tscn",
                 "scenes/demos/cultivation_engine_v88_bridge_returning_tide.tscn",
                 "scenes/demos/cultivation_engine_v89_bridge_placement_trial.tscn",
                 "scenes/demos/cultivation_engine_v90_bridge_site_light.tscn",
                 "scenes/demos/cultivation_engine_v91_battle_portrait.tscn",
                 "scenes/demos/cultivation_engine_v92_bridge_deployment_drag.tscn",
                 "scenes/demos/cultivation_engine_v93_battle_contact_log.tscn",
                 "scenes/demos/cultivation_engine_v94_bridge_mentor_report.tscn",
                 "scenes/demos/cultivation_engine_v95_bridge_rehearsal_lineup.tscn",
                 "scenes/demos/cultivation_engine_v96_wooden_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v97_wooden_entry_preview.tscn",
                 "scenes/demos/cultivation_engine_v98_bridge_rehearsal_handoff.tscn",
                 "scenes/demos/cultivation_engine_v99_jiang_sword_contact.tscn",
                 "scenes/demos/cultivation_engine_v100_wooden_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v101_wooden_deployment.tscn",
                 "scenes/demos/cultivation_engine_v102_wooden_ground_actions.tscn",
                 "scenes/demos/cultivation_engine_v103_veranda_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v104_wooden_mentor_review.tscn",
                 "scenes/demos/cultivation_engine_v105_pine_gate_collapse.tscn",
                 "scenes/demos/cultivation_engine_v106_wooden_comparison.tscn",
                 "scenes/demos/cultivation_engine_v107_wooden_opening_target.tscn",
                 "scenes/demos/cultivation_engine_v108_wooden_opening_trace.tscn",
                 "scenes/demos/cultivation_engine_v109_wooden_cover.tscn",
                 "scenes/demos/cultivation_engine_v110_wooden_staggered.tscn",
                 "scenes/demos/cultivation_engine_v111_wooden_plan.tscn",
                 "scenes/demos/cultivation_engine_v112_contact_effects.tscn",
                 "scenes/demos/cultivation_engine_v113_tinglan_guard.tscn",
                 "scenes/demos/cultivation_engine_v114_wooden_reach.tscn",
                 "scenes/demos/cultivation_engine_v115_wooden_mobile.tscn",
                 "scenes/demos/cultivation_engine_v116_wooden_approach.tscn",
                 "scenes/demos/cultivation_engine_v117_wooden_charge.tscn",
                 "scenes/demos/cultivation_engine_v118_wooden_lesson.tscn",
                 "scenes/demos/cultivation_engine_v119_wooden_focus.tscn",
                 "scenes/demos/cultivation_engine_v120_bridge_focus.tscn",
                 "scenes/demos/cultivation_engine_v121_deployment_picker.tscn",
                 "scenes/demos/cultivation_engine_v122_paved_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v123_deployment_readout.tscn",
                 "scenes/demos/cultivation_engine_v124_rehearsal_review.tscn",
                 "scenes/demos/cultivation_engine_v125_wheeled_charge.tscn",
                 "scenes/demos/cultivation_engine_v126_formal_charge.tscn",
                 "scenes/demos/cultivation_engine_v127_courtyard_approach.tscn",
                 "scenes/demos/cultivation_engine_v128_returning_tide.tscn",
                 "scenes/demos/cultivation_engine_v129_bridge_tide.tscn",
                 "scenes/demos/cultivation_engine_v130_cover_practice.tscn",
                 "scenes/demos/cultivation_engine_v131_impact_focus.tscn",
                 "scenes/demos/cultivation_engine_v132_bridge_review.tscn",
                 "scenes/demos/cultivation_engine_v133_manual_formation.tscn",
                 "scenes/demos/cultivation_engine_v134_manual_comparison.tscn",
                 "scenes/demos/cultivation_engine_v135_exchange_portraits.tscn",
                 "scenes/demos/cultivation_engine_v136_bridge_dispatch.tscn",
                 "scenes/demos/cultivation_engine_v137_guard_comparison.tscn",
                 "scenes/demos/cultivation_engine_v138_close_review.tscn",
                 "scenes/demos/cultivation_engine_v139_attack_replay.tscn",
                 "scenes/demos/cultivation_engine_v140_first_trail.tscn",
                 "scenes/demos/cultivation_engine_v141_touch_formation.tscn",
                 "scenes/demos/cultivation_engine_v142_courtyard_exchange.tscn",
                 "scenes/demos/cultivation_engine_v143_charge_tile.tscn",
                 "scenes/demos/cultivation_engine_v144_basket_contact.tscn",
                 "scenes/demos/cultivation_engine_v145_trial_battle.tscn",
                 "scenes/demos/cultivation_engine_v146_duel_openings.tscn",
                 "scenes/demos/cultivation_engine_v147_courtyard_strikes.tscn",
                 "scenes/demos/cultivation_engine_v148_duel_to_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v149_courtyard_dusk.tscn",
                 "scenes/demos/cultivation_engine_v150_courtyard_routes.tscn",
                 "scenes/demos/cultivation_engine_v151_courtyard_focus.tscn",
                 "scenes/demos/cultivation_engine_v152_escort_focus.tscn",
                 "scenes/demos/cultivation_engine_v153_duel_contact.tscn",
                 "scenes/demos/cultivation_engine_v154_duel_practice.tscn",
                 "scenes/demos/cultivation_engine_v155_mountain_duel_court.tscn",
                 "scenes/demos/cultivation_engine_v156_escort_contact.tscn",
                 "scenes/demos/cultivation_engine_v157_woven_basket.tscn",
                 "scenes/demos/cultivation_engine_v158_jiang_guard.tscn",
                 "scenes/demos/cultivation_engine_v159_blade_trails.tscn",
                 "scenes/demos/cultivation_engine_v160_duel_landings.tscn",
                 "scenes/demos/cultivation_engine_v161_bamboo_trial.tscn",
                 "scenes/demos/cultivation_engine_v162_trial_exchanges.tscn",
                 "scenes/demos/cultivation_engine_v163_trial_orders.tscn",
                 "scenes/demos/cultivation_engine_v164_trial_practice.tscn",
                 "scenes/demos/cultivation_engine_v165_trial_guard_detail.tscn",
                 "scenes/demos/cultivation_engine_v166_trial_corridor_study.tscn",
                 "scenes/demos/cultivation_engine_v167_first_town_handoff.tscn",
                 "scenes/demos/cultivation_engine_v168_bamboo_knot.tscn",
                 "scenes/demos/cultivation_engine_v169_bridge_approach.tscn",
                 "scenes/demos/cultivation_engine_v170_bridge_bandit_motion.tscn",
                 "scenes/demos/cultivation_engine_v171_bridge_receipt.tscn",
                 "scenes/demos/cultivation_engine_v172_bridge_river.tscn",
                 "scenes/demos/cultivation_engine_v173_bridge_sound.tscn",
                 "scenes/demos/cultivation_engine_v174_courtyard_field.tscn",
                 "scenes/demos/cultivation_engine_v175_full_battlefield.tscn",
                 "scenes/demos/cultivation_engine_v176_morning_footwork.tscn",
                 "scenes/demos/cultivation_engine_v177_river_insight.tscn",
                 "scenes/demos/cultivation_engine_v178_courtyard_contact.tscn",
                 "scenes/demos/cultivation_engine_v179_courtyard_steps.tscn",
                 "scenes/demos/cultivation_engine_v180_bridge_footwork.tscn",
                 "scenes/demos/cultivation_engine_v181_bridge_guard_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v182_bamboo_first_strike.tscn",
                 "scenes/demos/cultivation_engine_v183_court_walkways.tscn",
                 "scenes/demos/cultivation_engine_v184_duel_opening_orders.tscn",
                 "scenes/demos/cultivation_engine_v185_wooden_sweep_retry.tscn",
                 "scenes/demos/cultivation_engine_v186_practice_cover.tscn",
                 "scenes/demos/cultivation_engine_v187_battle_entrance.tscn",
                 "scenes/demos/cultivation_engine_v188_bridge_deployment.tscn",
                 "scenes/demos/cultivation_engine_v189_guard_difference.tscn",
                 "scenes/demos/cultivation_engine_v190_duel_recoil.tscn",
                 "scenes/demos/cultivation_engine_v191_duel_defeat.tscn",
                 "scenes/demos/cultivation_engine_v192_duel_retry.tscn",
                 "scenes/demos/cultivation_engine_v193_duel_courtesy.tscn",
                 "scenes/demos/cultivation_engine_v194_first_trial_choice.tscn",
                 "scenes/demos/cultivation_engine_v195_bridge_packing.tscn",
                 "scenes/demos/cultivation_engine_v196_bridge_report_study.tscn",
                 "scenes/demos/cultivation_engine_v197_courtyard_overview.tscn",
                 "scenes/demos/cultivation_engine_v198_courtyard_charge_trace.tscn",
                 "scenes/demos/cultivation_engine_v199_courtyard_charge_review.tscn",
                 "scenes/demos/cultivation_engine_v200_bridge_arrival_scene.tscn",
                 "scenes/demos/cultivation_engine_v201_bridge_arrival_orders.tscn",
                 "scenes/demos/cultivation_engine_v202_bridge_aftermath.tscn",
                 "scenes/demos/cultivation_engine_v203_bridge_guard_costs.tscn",
                 "scenes/demos/cultivation_engine_v204_linked_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v205_bridge_retreat_motion.tscn",
                 "scenes/demos/cultivation_engine_v206_bridge_actual_comparison.tscn",
                 "scenes/demos/cultivation_engine_v207_bridge_report_redeployment.tscn",
                 "scenes/demos/cultivation_engine_v208_bridge_relay_lineup.tscn",
                 "scenes/demos/cultivation_engine_v209_courtyard_arrival.tscn",
                 "scenes/demos/cultivation_engine_v210_courtyard_roles.tscn",
                 "scenes/demos/cultivation_engine_v211_courtyard_bottleneck.tscn",
                 "scenes/demos/cultivation_engine_v212_courtyard_south_step.tscn",
                 "scenes/demos/cultivation_engine_v213_south_form.tscn",
                 "scenes/demos/cultivation_engine_v214_pine_lesson.tscn",
                 "scenes/demos/cultivation_engine_v215_courtyard_pine_shadows.tscn",
                 "scenes/demos/cultivation_engine_v216_courtyard_exchange_readout.tscn",
                 "scenes/demos/cultivation_engine_v217_jiang_battle_costume.tscn",
                 "scenes/demos/cultivation_engine_v218_wooden_replay_archive.tscn",
                 "scenes/demos/cultivation_engine_v219_courtyard_route_dialogue.tscn",
                 "scenes/demos/cultivation_engine_v220_courtyard_drag_preview.tscn",
                 "scenes/demos/cultivation_engine_v221_courtyard_trial_compare.tscn",
                 "scenes/demos/cultivation_engine_v222_wooden_winning_pine.tscn",
                 "scenes/demos/cultivation_engine_v223_bamboo_pine.tscn",
                 "scenes/demos/cultivation_engine_v224_duel_exchange.tscn",
                 "scenes/demos/cultivation_engine_v225_first_duel_route.tscn",
                 "scenes/demos/cultivation_engine_v226_duel_town_route.tscn",
                 "scenes/demos/cultivation_engine_v227_knot_return.tscn",
                 "scenes/demos/cultivation_engine_v228_bamboo_details.tscn",
                 "scenes/demos/cultivation_engine_v229_bamboo_terrain.tscn",
                 "scenes/demos/cultivation_engine_v230_bamboo_arrival.tscn",
                 "scenes/demos/cultivation_engine_v231_bamboo_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v232_formation_keyboard.tscn",
                 "scenes/demos/cultivation_engine_v233_bamboo_ground_light.tscn",
                 "scenes/demos/cultivation_engine_v234_courtyard_south.tscn",
                 "scenes/demos/cultivation_engine_v235_bridge_arches.tscn",
                 "scenes/demos/cultivation_engine_v236_courtyard_simple.tscn",
                 "scenes/demos/cultivation_engine_v237_courtyard_contacts.tscn",
                 "scenes/demos/cultivation_engine_v238_duel_arrival.tscn",
                 "scenes/demos/cultivation_engine_v239_duel_terrain.tscn",
                 "scenes/demos/cultivation_engine_v240_duel_pine_followup.tscn",
                 "scenes/demos/cultivation_engine_v241_courtyard_ground.tscn",
                 "scenes/demos/cultivation_engine_v242_court_arrivals.tscn",
                 "scenes/demos/cultivation_engine_v243_bridge_ground.tscn",
                 "scenes/demos/cultivation_engine_v244_bamboo_footpath.tscn",
                 "scenes/demos/cultivation_engine_v245_sword_court_ground.tscn",
                 "scenes/demos/cultivation_engine_v246_battlefield_cover.tscn",
                 "scenes/demos/cultivation_engine_v247_duel_loss_journey.tscn",
                 "scenes/demos/cultivation_engine_v248_formation_beat_step.tscn",
                 "scenes/demos/cultivation_engine_v249_court_debrief_handoff.tscn",
                 "scenes/demos/cultivation_engine_v250_sword_court_clay.tscn",
                 "scenes/demos/cultivation_engine_v251_courtyard_terrain.tscn",
                 "scenes/demos/cultivation_engine_v252_paused_beat_summary.tscn",
                 "scenes/demos/cultivation_engine_v253_bridge_route.tscn",
                 "scenes/demos/cultivation_engine_v254_bamboo_rock_preview.tscn",
                 "scenes/demos/cultivation_engine_v255_trial_archive.tscn",
                 "scenes/demos/cultivation_engine_v256_bridge_delivery_handoff.tscn",
                 "scenes/demos/cultivation_engine_v257_courtyard_charge.tscn",
                 "scenes/demos/cultivation_engine_v258_courtyard_route_choice.tscn",
                 "scenes/demos/cultivation_engine_v259_journey_morning_handoff.tscn",
                 "scenes/demos/cultivation_engine_v260_trial_morning_review.tscn",
                 "scenes/demos/cultivation_engine_v261_trial_return_debrief.tscn",
                 "scenes/demos/cultivation_engine_v262_courtyard_portrayal.tscn",
                 "scenes/demos/cultivation_engine_v263_bridge_arrival_preview.tscn",
                 "scenes/demos/cultivation_engine_v264_pine_duel_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v265_first_duel_archive.tscn",
                 "scenes/demos/cultivation_engine_v266_receipt_layout.tscn",
                 "scenes/demos/cultivation_engine_v267_bamboo_canopy.tscn",
                 "scenes/demos/cultivation_engine_v268_courtyard_impact.tscn",
                 "scenes/demos/cultivation_engine_v269_courtyard_departure.tscn",
                 "scenes/demos/cultivation_engine_v270_courtyard_eaves.tscn",
                 "scenes/demos/cultivation_engine_v271_courtyard_mentor_archive.tscn",
                 "scenes/demos/cultivation_engine_v272_courtyard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v273_bridge_guard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v274_bridge_staff.tscn"}:
        paths += [ROOT / "assets/art/sword_jiang/source.json", ROOT / "assets/art/sword_jiang/CMU-DATA-LICENSE.txt"]
    if entry in {
        "scenes/demos/cultivation_engine_v217_jiang_battle_costume.tscn",
        "scenes/demos/cultivation_engine_v218_wooden_replay_archive.tscn",
        "scenes/demos/cultivation_engine_v219_courtyard_route_dialogue.tscn",
        "scenes/demos/cultivation_engine_v220_courtyard_drag_preview.tscn",
        "scenes/demos/cultivation_engine_v221_courtyard_trial_compare.tscn",
        "scenes/demos/cultivation_engine_v222_wooden_winning_pine.tscn",
        "scenes/demos/cultivation_engine_v223_bamboo_pine.tscn",
        "scenes/demos/cultivation_engine_v224_duel_exchange.tscn",
        "scenes/demos/cultivation_engine_v225_first_duel_route.tscn",
        "scenes/demos/cultivation_engine_v226_duel_town_route.tscn",
        "scenes/demos/cultivation_engine_v227_knot_return.tscn",
        "scenes/demos/cultivation_engine_v228_bamboo_details.tscn",
        "scenes/demos/cultivation_engine_v229_bamboo_terrain.tscn",
        "scenes/demos/cultivation_engine_v230_bamboo_arrival.tscn",
        "scenes/demos/cultivation_engine_v231_bamboo_rehearsal.tscn",
        "scenes/demos/cultivation_engine_v232_formation_keyboard.tscn",
        "scenes/demos/cultivation_engine_v233_bamboo_ground_light.tscn",
        "scenes/demos/cultivation_engine_v234_courtyard_south.tscn",
        "scenes/demos/cultivation_engine_v235_bridge_arches.tscn",
        "scenes/demos/cultivation_engine_v236_courtyard_simple.tscn",
        "scenes/demos/cultivation_engine_v237_courtyard_contacts.tscn",
        "scenes/demos/cultivation_engine_v238_duel_arrival.tscn",
        "scenes/demos/cultivation_engine_v239_duel_terrain.tscn",
        "scenes/demos/cultivation_engine_v240_duel_pine_followup.tscn",
        "scenes/demos/cultivation_engine_v241_courtyard_ground.tscn",
        "scenes/demos/cultivation_engine_v242_court_arrivals.tscn",
        "scenes/demos/cultivation_engine_v243_bridge_ground.tscn",
        "scenes/demos/cultivation_engine_v244_bamboo_footpath.tscn",
        "scenes/demos/cultivation_engine_v245_sword_court_ground.tscn",
        "scenes/demos/cultivation_engine_v246_battlefield_cover.tscn",
        "scenes/demos/cultivation_engine_v247_duel_loss_journey.tscn",
        "scenes/demos/cultivation_engine_v248_formation_beat_step.tscn",
        "scenes/demos/cultivation_engine_v249_court_debrief_handoff.tscn",
        "scenes/demos/cultivation_engine_v250_sword_court_clay.tscn",
        "scenes/demos/cultivation_engine_v251_courtyard_terrain.tscn",
        "scenes/demos/cultivation_engine_v252_paused_beat_summary.tscn",
        "scenes/demos/cultivation_engine_v253_bridge_route.tscn",
        "scenes/demos/cultivation_engine_v254_bamboo_rock_preview.tscn",
        "scenes/demos/cultivation_engine_v255_trial_archive.tscn",
        "scenes/demos/cultivation_engine_v256_bridge_delivery_handoff.tscn",
        "scenes/demos/cultivation_engine_v257_courtyard_charge.tscn",
        "scenes/demos/cultivation_engine_v258_courtyard_route_choice.tscn",
        "scenes/demos/cultivation_engine_v259_journey_morning_handoff.tscn",
        "scenes/demos/cultivation_engine_v260_trial_morning_review.tscn",
        "scenes/demos/cultivation_engine_v261_trial_return_debrief.tscn",
        "scenes/demos/cultivation_engine_v262_courtyard_portrayal.tscn",
        "scenes/demos/cultivation_engine_v263_bridge_arrival_preview.tscn",
        "scenes/demos/cultivation_engine_v264_pine_duel_rehearsal.tscn",
        "scenes/demos/cultivation_engine_v265_first_duel_archive.tscn",
        "scenes/demos/cultivation_engine_v266_receipt_layout.tscn",
        "scenes/demos/cultivation_engine_v267_bamboo_canopy.tscn",
        "scenes/demos/cultivation_engine_v268_courtyard_impact.tscn",
        "scenes/demos/cultivation_engine_v269_courtyard_departure.tscn",
        "scenes/demos/cultivation_engine_v270_courtyard_eaves.tscn",
        "scenes/demos/cultivation_engine_v271_courtyard_mentor_archive.tscn",
        "scenes/demos/cultivation_engine_v272_courtyard_footwork.tscn",
        "scenes/demos/cultivation_engine_v273_bridge_guard_footwork.tscn",
        "scenes/demos/cultivation_engine_v274_bridge_staff.tscn",
    }:
        paths += [ROOT / "assets/data/sword_jiang_legacy/study.json",
                  ROOT / "assets/art/jiang_battle_costume/source.json"]
    if entry in {"scenes/demos/cultivation_engine_v79_court_sound.tscn",
                 "scenes/demos/cultivation_engine_v80_court_dialogue.tscn",
                 "scenes/demos/cultivation_engine_v81_guarded_exchange.tscn",
                 "scenes/demos/cultivation_engine_v82_bridge_bandits.tscn",
                 "scenes/demos/cultivation_engine_v83_trial_puppets.tscn",
                 "scenes/demos/cultivation_engine_v84_battle_review.tscn",
                 "scenes/demos/cultivation_engine_v85_bridge_orders.tscn",
                 "scenes/demos/cultivation_engine_v86_battle_pacing.tscn",
                 "scenes/demos/cultivation_engine_v87_bridge_dialogue.tscn",
                 "scenes/demos/cultivation_engine_v88_bridge_returning_tide.tscn",
                 "scenes/demos/cultivation_engine_v89_bridge_placement_trial.tscn",
                 "scenes/demos/cultivation_engine_v90_bridge_site_light.tscn",
                 "scenes/demos/cultivation_engine_v91_battle_portrait.tscn",
                 "scenes/demos/cultivation_engine_v92_bridge_deployment_drag.tscn",
                 "scenes/demos/cultivation_engine_v93_battle_contact_log.tscn",
                 "scenes/demos/cultivation_engine_v94_bridge_mentor_report.tscn",
                 "scenes/demos/cultivation_engine_v95_bridge_rehearsal_lineup.tscn",
                 "scenes/demos/cultivation_engine_v96_wooden_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v97_wooden_entry_preview.tscn",
                 "scenes/demos/cultivation_engine_v98_bridge_rehearsal_handoff.tscn",
                 "scenes/demos/cultivation_engine_v99_jiang_sword_contact.tscn",
                 "scenes/demos/cultivation_engine_v100_wooden_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v101_wooden_deployment.tscn",
                 "scenes/demos/cultivation_engine_v102_wooden_ground_actions.tscn",
                 "scenes/demos/cultivation_engine_v103_veranda_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v104_wooden_mentor_review.tscn",
                 "scenes/demos/cultivation_engine_v105_pine_gate_collapse.tscn",
                 "scenes/demos/cultivation_engine_v106_wooden_comparison.tscn",
                 "scenes/demos/cultivation_engine_v107_wooden_opening_target.tscn",
                 "scenes/demos/cultivation_engine_v108_wooden_opening_trace.tscn",
                 "scenes/demos/cultivation_engine_v109_wooden_cover.tscn",
                 "scenes/demos/cultivation_engine_v110_wooden_staggered.tscn",
                 "scenes/demos/cultivation_engine_v111_wooden_plan.tscn",
                 "scenes/demos/cultivation_engine_v112_contact_effects.tscn",
                 "scenes/demos/cultivation_engine_v113_tinglan_guard.tscn",
                 "scenes/demos/cultivation_engine_v114_wooden_reach.tscn",
                 "scenes/demos/cultivation_engine_v115_wooden_mobile.tscn",
                 "scenes/demos/cultivation_engine_v116_wooden_approach.tscn",
                 "scenes/demos/cultivation_engine_v117_wooden_charge.tscn",
                 "scenes/demos/cultivation_engine_v118_wooden_lesson.tscn",
                 "scenes/demos/cultivation_engine_v119_wooden_focus.tscn",
                 "scenes/demos/cultivation_engine_v120_bridge_focus.tscn",
                 "scenes/demos/cultivation_engine_v121_deployment_picker.tscn",
                 "scenes/demos/cultivation_engine_v122_paved_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v123_deployment_readout.tscn",
                 "scenes/demos/cultivation_engine_v124_rehearsal_review.tscn",
                 "scenes/demos/cultivation_engine_v125_wheeled_charge.tscn",
                 "scenes/demos/cultivation_engine_v126_formal_charge.tscn",
                 "scenes/demos/cultivation_engine_v127_courtyard_approach.tscn",
                 "scenes/demos/cultivation_engine_v128_returning_tide.tscn",
                 "scenes/demos/cultivation_engine_v129_bridge_tide.tscn",
                 "scenes/demos/cultivation_engine_v130_cover_practice.tscn",
                 "scenes/demos/cultivation_engine_v131_impact_focus.tscn",
                 "scenes/demos/cultivation_engine_v132_bridge_review.tscn",
                 "scenes/demos/cultivation_engine_v133_manual_formation.tscn",
                 "scenes/demos/cultivation_engine_v134_manual_comparison.tscn",
                 "scenes/demos/cultivation_engine_v135_exchange_portraits.tscn",
                 "scenes/demos/cultivation_engine_v136_bridge_dispatch.tscn",
                 "scenes/demos/cultivation_engine_v137_guard_comparison.tscn",
                 "scenes/demos/cultivation_engine_v138_close_review.tscn",
                 "scenes/demos/cultivation_engine_v139_attack_replay.tscn",
                 "scenes/demos/cultivation_engine_v140_first_trail.tscn",
                 "scenes/demos/cultivation_engine_v141_touch_formation.tscn",
                 "scenes/demos/cultivation_engine_v142_courtyard_exchange.tscn",
                 "scenes/demos/cultivation_engine_v143_charge_tile.tscn",
                 "scenes/demos/cultivation_engine_v144_basket_contact.tscn",
                 "scenes/demos/cultivation_engine_v145_trial_battle.tscn",
                 "scenes/demos/cultivation_engine_v146_duel_openings.tscn",
                 "scenes/demos/cultivation_engine_v147_courtyard_strikes.tscn",
                 "scenes/demos/cultivation_engine_v148_duel_to_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v149_courtyard_dusk.tscn",
                 "scenes/demos/cultivation_engine_v150_courtyard_routes.tscn",
                 "scenes/demos/cultivation_engine_v151_courtyard_focus.tscn",
                 "scenes/demos/cultivation_engine_v152_escort_focus.tscn",
                 "scenes/demos/cultivation_engine_v153_duel_contact.tscn",
                 "scenes/demos/cultivation_engine_v154_duel_practice.tscn",
                 "scenes/demos/cultivation_engine_v155_mountain_duel_court.tscn",
                 "scenes/demos/cultivation_engine_v156_escort_contact.tscn",
                 "scenes/demos/cultivation_engine_v157_woven_basket.tscn",
                 "scenes/demos/cultivation_engine_v158_jiang_guard.tscn",
                 "scenes/demos/cultivation_engine_v159_blade_trails.tscn",
                 "scenes/demos/cultivation_engine_v160_duel_landings.tscn",
                 "scenes/demos/cultivation_engine_v161_bamboo_trial.tscn",
                 "scenes/demos/cultivation_engine_v162_trial_exchanges.tscn",
                 "scenes/demos/cultivation_engine_v163_trial_orders.tscn",
                 "scenes/demos/cultivation_engine_v164_trial_practice.tscn",
                 "scenes/demos/cultivation_engine_v165_trial_guard_detail.tscn",
                 "scenes/demos/cultivation_engine_v166_trial_corridor_study.tscn",
                 "scenes/demos/cultivation_engine_v167_first_town_handoff.tscn",
                 "scenes/demos/cultivation_engine_v168_bamboo_knot.tscn",
                 "scenes/demos/cultivation_engine_v169_bridge_approach.tscn",
                 "scenes/demos/cultivation_engine_v170_bridge_bandit_motion.tscn",
                 "scenes/demos/cultivation_engine_v171_bridge_receipt.tscn",
                 "scenes/demos/cultivation_engine_v172_bridge_river.tscn",
                 "scenes/demos/cultivation_engine_v173_bridge_sound.tscn",
                 "scenes/demos/cultivation_engine_v174_courtyard_field.tscn",
                 "scenes/demos/cultivation_engine_v175_full_battlefield.tscn",
                 "scenes/demos/cultivation_engine_v176_morning_footwork.tscn",
                 "scenes/demos/cultivation_engine_v177_river_insight.tscn",
                 "scenes/demos/cultivation_engine_v178_courtyard_contact.tscn",
                 "scenes/demos/cultivation_engine_v179_courtyard_steps.tscn",
                 "scenes/demos/cultivation_engine_v180_bridge_footwork.tscn",
                 "scenes/demos/cultivation_engine_v181_bridge_guard_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v182_bamboo_first_strike.tscn",
                 "scenes/demos/cultivation_engine_v183_court_walkways.tscn",
                 "scenes/demos/cultivation_engine_v184_duel_opening_orders.tscn",
                 "scenes/demos/cultivation_engine_v185_wooden_sweep_retry.tscn",
                 "scenes/demos/cultivation_engine_v186_practice_cover.tscn",
                 "scenes/demos/cultivation_engine_v187_battle_entrance.tscn",
                 "scenes/demos/cultivation_engine_v188_bridge_deployment.tscn",
                 "scenes/demos/cultivation_engine_v189_guard_difference.tscn",
                 "scenes/demos/cultivation_engine_v190_duel_recoil.tscn",
                 "scenes/demos/cultivation_engine_v191_duel_defeat.tscn",
                 "scenes/demos/cultivation_engine_v192_duel_retry.tscn",
                 "scenes/demos/cultivation_engine_v193_duel_courtesy.tscn",
                 "scenes/demos/cultivation_engine_v194_first_trial_choice.tscn",
                 "scenes/demos/cultivation_engine_v195_bridge_packing.tscn",
                 "scenes/demos/cultivation_engine_v196_bridge_report_study.tscn",
                 "scenes/demos/cultivation_engine_v197_courtyard_overview.tscn",
                 "scenes/demos/cultivation_engine_v198_courtyard_charge_trace.tscn",
                 "scenes/demos/cultivation_engine_v199_courtyard_charge_review.tscn",
                 "scenes/demos/cultivation_engine_v200_bridge_arrival_scene.tscn",
                 "scenes/demos/cultivation_engine_v201_bridge_arrival_orders.tscn",
                 "scenes/demos/cultivation_engine_v202_bridge_aftermath.tscn",
                 "scenes/demos/cultivation_engine_v203_bridge_guard_costs.tscn",
                 "scenes/demos/cultivation_engine_v204_linked_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v205_bridge_retreat_motion.tscn",
                 "scenes/demos/cultivation_engine_v206_bridge_actual_comparison.tscn",
                 "scenes/demos/cultivation_engine_v207_bridge_report_redeployment.tscn",
                 "scenes/demos/cultivation_engine_v208_bridge_relay_lineup.tscn",
                 "scenes/demos/cultivation_engine_v209_courtyard_arrival.tscn",
                 "scenes/demos/cultivation_engine_v210_courtyard_roles.tscn",
                 "scenes/demos/cultivation_engine_v211_courtyard_bottleneck.tscn",
                 "scenes/demos/cultivation_engine_v212_courtyard_south_step.tscn",
                 "scenes/demos/cultivation_engine_v213_south_form.tscn",
                 "scenes/demos/cultivation_engine_v214_pine_lesson.tscn",
                 "scenes/demos/cultivation_engine_v215_courtyard_pine_shadows.tscn",
                 "scenes/demos/cultivation_engine_v216_courtyard_exchange_readout.tscn",
                 "scenes/demos/cultivation_engine_v217_jiang_battle_costume.tscn",
                 "scenes/demos/cultivation_engine_v218_wooden_replay_archive.tscn",
                 "scenes/demos/cultivation_engine_v219_courtyard_route_dialogue.tscn",
                 "scenes/demos/cultivation_engine_v220_courtyard_drag_preview.tscn",
                 "scenes/demos/cultivation_engine_v221_courtyard_trial_compare.tscn",
                 "scenes/demos/cultivation_engine_v222_wooden_winning_pine.tscn",
                 "scenes/demos/cultivation_engine_v223_bamboo_pine.tscn",
                 "scenes/demos/cultivation_engine_v224_duel_exchange.tscn",
                 "scenes/demos/cultivation_engine_v225_first_duel_route.tscn",
                 "scenes/demos/cultivation_engine_v226_duel_town_route.tscn",
                 "scenes/demos/cultivation_engine_v227_knot_return.tscn",
                 "scenes/demos/cultivation_engine_v228_bamboo_details.tscn",
                 "scenes/demos/cultivation_engine_v229_bamboo_terrain.tscn",
                 "scenes/demos/cultivation_engine_v230_bamboo_arrival.tscn",
                 "scenes/demos/cultivation_engine_v231_bamboo_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v232_formation_keyboard.tscn",
                 "scenes/demos/cultivation_engine_v233_bamboo_ground_light.tscn",
                 "scenes/demos/cultivation_engine_v234_courtyard_south.tscn",
                 "scenes/demos/cultivation_engine_v235_bridge_arches.tscn",
                 "scenes/demos/cultivation_engine_v236_courtyard_simple.tscn",
                 "scenes/demos/cultivation_engine_v237_courtyard_contacts.tscn",
                 "scenes/demos/cultivation_engine_v238_duel_arrival.tscn",
                 "scenes/demos/cultivation_engine_v239_duel_terrain.tscn",
                 "scenes/demos/cultivation_engine_v240_duel_pine_followup.tscn",
                 "scenes/demos/cultivation_engine_v241_courtyard_ground.tscn",
                 "scenes/demos/cultivation_engine_v242_court_arrivals.tscn",
                 "scenes/demos/cultivation_engine_v243_bridge_ground.tscn",
                 "scenes/demos/cultivation_engine_v244_bamboo_footpath.tscn",
                 "scenes/demos/cultivation_engine_v245_sword_court_ground.tscn",
                 "scenes/demos/cultivation_engine_v246_battlefield_cover.tscn",
                 "scenes/demos/cultivation_engine_v247_duel_loss_journey.tscn",
                 "scenes/demos/cultivation_engine_v248_formation_beat_step.tscn",
                 "scenes/demos/cultivation_engine_v249_court_debrief_handoff.tscn",
                 "scenes/demos/cultivation_engine_v250_sword_court_clay.tscn",
                 "scenes/demos/cultivation_engine_v251_courtyard_terrain.tscn",
                 "scenes/demos/cultivation_engine_v252_paused_beat_summary.tscn",
                 "scenes/demos/cultivation_engine_v253_bridge_route.tscn",
                 "scenes/demos/cultivation_engine_v254_bamboo_rock_preview.tscn",
                 "scenes/demos/cultivation_engine_v255_trial_archive.tscn",
                 "scenes/demos/cultivation_engine_v256_bridge_delivery_handoff.tscn",
                 "scenes/demos/cultivation_engine_v257_courtyard_charge.tscn",
                 "scenes/demos/cultivation_engine_v258_courtyard_route_choice.tscn",
                 "scenes/demos/cultivation_engine_v259_journey_morning_handoff.tscn",
                 "scenes/demos/cultivation_engine_v260_trial_morning_review.tscn",
                 "scenes/demos/cultivation_engine_v261_trial_return_debrief.tscn",
                 "scenes/demos/cultivation_engine_v262_courtyard_portrayal.tscn",
                 "scenes/demos/cultivation_engine_v263_bridge_arrival_preview.tscn",
                 "scenes/demos/cultivation_engine_v264_pine_duel_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v265_first_duel_archive.tscn",
                 "scenes/demos/cultivation_engine_v266_receipt_layout.tscn",
                 "scenes/demos/cultivation_engine_v267_bamboo_canopy.tscn",
                 "scenes/demos/cultivation_engine_v268_courtyard_impact.tscn",
                 "scenes/demos/cultivation_engine_v269_courtyard_departure.tscn",
                 "scenes/demos/cultivation_engine_v270_courtyard_eaves.tscn",
                 "scenes/demos/cultivation_engine_v271_courtyard_mentor_archive.tscn",
                 "scenes/demos/cultivation_engine_v272_courtyard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v273_bridge_guard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v274_bridge_staff.tscn"}:
        paths += [ROOT / "assets/audio/formation/source.json", ROOT / "tools/render_formation_sfx.py"]
    if entry in {"scenes/demos/cultivation_engine_v173_bridge_sound.tscn",
                 "scenes/demos/cultivation_engine_v174_courtyard_field.tscn",
                 "scenes/demos/cultivation_engine_v175_full_battlefield.tscn",
                 "scenes/demos/cultivation_engine_v176_morning_footwork.tscn",
                 "scenes/demos/cultivation_engine_v177_river_insight.tscn",
                 "scenes/demos/cultivation_engine_v178_courtyard_contact.tscn",
                 "scenes/demos/cultivation_engine_v179_courtyard_steps.tscn",
                 "scenes/demos/cultivation_engine_v180_bridge_footwork.tscn",
                 "scenes/demos/cultivation_engine_v181_bridge_guard_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v182_bamboo_first_strike.tscn",
                 "scenes/demos/cultivation_engine_v183_court_walkways.tscn",
                 "scenes/demos/cultivation_engine_v184_duel_opening_orders.tscn",
                 "scenes/demos/cultivation_engine_v185_wooden_sweep_retry.tscn",
                 "scenes/demos/cultivation_engine_v186_practice_cover.tscn",
                 "scenes/demos/cultivation_engine_v187_battle_entrance.tscn",
                 "scenes/demos/cultivation_engine_v188_bridge_deployment.tscn",
                 "scenes/demos/cultivation_engine_v189_guard_difference.tscn",
                 "scenes/demos/cultivation_engine_v190_duel_recoil.tscn",
                 "scenes/demos/cultivation_engine_v191_duel_defeat.tscn",
                 "scenes/demos/cultivation_engine_v192_duel_retry.tscn",
                 "scenes/demos/cultivation_engine_v193_duel_courtesy.tscn",
                 "scenes/demos/cultivation_engine_v194_first_trial_choice.tscn",
                 "scenes/demos/cultivation_engine_v195_bridge_packing.tscn",
                 "scenes/demos/cultivation_engine_v196_bridge_report_study.tscn",
                 "scenes/demos/cultivation_engine_v197_courtyard_overview.tscn",
                 "scenes/demos/cultivation_engine_v198_courtyard_charge_trace.tscn",
                 "scenes/demos/cultivation_engine_v199_courtyard_charge_review.tscn",
                 "scenes/demos/cultivation_engine_v200_bridge_arrival_scene.tscn",
                 "scenes/demos/cultivation_engine_v201_bridge_arrival_orders.tscn",
                 "scenes/demos/cultivation_engine_v202_bridge_aftermath.tscn",
                 "scenes/demos/cultivation_engine_v203_bridge_guard_costs.tscn",
                 "scenes/demos/cultivation_engine_v204_linked_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v205_bridge_retreat_motion.tscn",
                 "scenes/demos/cultivation_engine_v206_bridge_actual_comparison.tscn",
                 "scenes/demos/cultivation_engine_v207_bridge_report_redeployment.tscn",
                 "scenes/demos/cultivation_engine_v208_bridge_relay_lineup.tscn",
                 "scenes/demos/cultivation_engine_v209_courtyard_arrival.tscn",
                 "scenes/demos/cultivation_engine_v210_courtyard_roles.tscn",
                 "scenes/demos/cultivation_engine_v211_courtyard_bottleneck.tscn",
                 "scenes/demos/cultivation_engine_v212_courtyard_south_step.tscn",
                 "scenes/demos/cultivation_engine_v213_south_form.tscn",
                 "scenes/demos/cultivation_engine_v214_pine_lesson.tscn",
                 "scenes/demos/cultivation_engine_v215_courtyard_pine_shadows.tscn",
                 "scenes/demos/cultivation_engine_v216_courtyard_exchange_readout.tscn",
                 "scenes/demos/cultivation_engine_v217_jiang_battle_costume.tscn",
                 "scenes/demos/cultivation_engine_v218_wooden_replay_archive.tscn",
                 "scenes/demos/cultivation_engine_v219_courtyard_route_dialogue.tscn",
                 "scenes/demos/cultivation_engine_v220_courtyard_drag_preview.tscn",
                 "scenes/demos/cultivation_engine_v221_courtyard_trial_compare.tscn",
                 "scenes/demos/cultivation_engine_v222_wooden_winning_pine.tscn",
                 "scenes/demos/cultivation_engine_v223_bamboo_pine.tscn",
                 "scenes/demos/cultivation_engine_v224_duel_exchange.tscn",
                 "scenes/demos/cultivation_engine_v225_first_duel_route.tscn",
                 "scenes/demos/cultivation_engine_v226_duel_town_route.tscn",
                 "scenes/demos/cultivation_engine_v227_knot_return.tscn",
                 "scenes/demos/cultivation_engine_v228_bamboo_details.tscn",
                 "scenes/demos/cultivation_engine_v229_bamboo_terrain.tscn",
                 "scenes/demos/cultivation_engine_v230_bamboo_arrival.tscn",
                 "scenes/demos/cultivation_engine_v231_bamboo_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v232_formation_keyboard.tscn",
                 "scenes/demos/cultivation_engine_v233_bamboo_ground_light.tscn",
                 "scenes/demos/cultivation_engine_v234_courtyard_south.tscn",
                 "scenes/demos/cultivation_engine_v235_bridge_arches.tscn",
                 "scenes/demos/cultivation_engine_v236_courtyard_simple.tscn",
                 "scenes/demos/cultivation_engine_v237_courtyard_contacts.tscn",
                 "scenes/demos/cultivation_engine_v238_duel_arrival.tscn",
                 "scenes/demos/cultivation_engine_v239_duel_terrain.tscn",
                 "scenes/demos/cultivation_engine_v240_duel_pine_followup.tscn",
                 "scenes/demos/cultivation_engine_v241_courtyard_ground.tscn",
                 "scenes/demos/cultivation_engine_v242_court_arrivals.tscn",
                 "scenes/demos/cultivation_engine_v243_bridge_ground.tscn",
                 "scenes/demos/cultivation_engine_v244_bamboo_footpath.tscn",
                 "scenes/demos/cultivation_engine_v245_sword_court_ground.tscn",
                 "scenes/demos/cultivation_engine_v246_battlefield_cover.tscn",
                 "scenes/demos/cultivation_engine_v247_duel_loss_journey.tscn",
                 "scenes/demos/cultivation_engine_v248_formation_beat_step.tscn",
                 "scenes/demos/cultivation_engine_v249_court_debrief_handoff.tscn",
                 "scenes/demos/cultivation_engine_v250_sword_court_clay.tscn",
                 "scenes/demos/cultivation_engine_v251_courtyard_terrain.tscn",
                 "scenes/demos/cultivation_engine_v252_paused_beat_summary.tscn",
                 "scenes/demos/cultivation_engine_v253_bridge_route.tscn",
                 "scenes/demos/cultivation_engine_v254_bamboo_rock_preview.tscn",
                 "scenes/demos/cultivation_engine_v255_trial_archive.tscn",
                 "scenes/demos/cultivation_engine_v256_bridge_delivery_handoff.tscn",
                 "scenes/demos/cultivation_engine_v257_courtyard_charge.tscn",
                 "scenes/demos/cultivation_engine_v258_courtyard_route_choice.tscn",
                 "scenes/demos/cultivation_engine_v259_journey_morning_handoff.tscn",
                 "scenes/demos/cultivation_engine_v260_trial_morning_review.tscn",
                 "scenes/demos/cultivation_engine_v261_trial_return_debrief.tscn",
                 "scenes/demos/cultivation_engine_v262_courtyard_portrayal.tscn",
                 "scenes/demos/cultivation_engine_v263_bridge_arrival_preview.tscn",
                 "scenes/demos/cultivation_engine_v264_pine_duel_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v265_first_duel_archive.tscn",
                 "scenes/demos/cultivation_engine_v266_receipt_layout.tscn",
                 "scenes/demos/cultivation_engine_v267_bamboo_canopy.tscn",
                 "scenes/demos/cultivation_engine_v268_courtyard_impact.tscn",
                 "scenes/demos/cultivation_engine_v269_courtyard_departure.tscn",
                 "scenes/demos/cultivation_engine_v270_courtyard_eaves.tscn",
                 "scenes/demos/cultivation_engine_v271_courtyard_mentor_archive.tscn",
                 "scenes/demos/cultivation_engine_v272_courtyard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v273_bridge_guard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v274_bridge_staff.tscn"}:
        paths += [ROOT / "assets/audio/bridge/source.json", ROOT / "tools/render_bridge_sound.py"]
    if entry in {"scenes/demos/cultivation_engine_v91_battle_portrait.tscn",
                 "scenes/demos/cultivation_engine_v92_bridge_deployment_drag.tscn",
                 "scenes/demos/cultivation_engine_v93_battle_contact_log.tscn",
                 "scenes/demos/cultivation_engine_v94_bridge_mentor_report.tscn",
                 "scenes/demos/cultivation_engine_v95_bridge_rehearsal_lineup.tscn",
                 "scenes/demos/cultivation_engine_v96_wooden_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v97_wooden_entry_preview.tscn",
                 "scenes/demos/cultivation_engine_v98_bridge_rehearsal_handoff.tscn",
                 "scenes/demos/cultivation_engine_v99_jiang_sword_contact.tscn",
                 "scenes/demos/cultivation_engine_v100_wooden_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v101_wooden_deployment.tscn",
                 "scenes/demos/cultivation_engine_v102_wooden_ground_actions.tscn",
                 "scenes/demos/cultivation_engine_v103_veranda_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v104_wooden_mentor_review.tscn",
                 "scenes/demos/cultivation_engine_v105_pine_gate_collapse.tscn",
                 "scenes/demos/cultivation_engine_v106_wooden_comparison.tscn",
                 "scenes/demos/cultivation_engine_v107_wooden_opening_target.tscn",
                 "scenes/demos/cultivation_engine_v108_wooden_opening_trace.tscn",
                 "scenes/demos/cultivation_engine_v109_wooden_cover.tscn",
                 "scenes/demos/cultivation_engine_v110_wooden_staggered.tscn",
                 "scenes/demos/cultivation_engine_v111_wooden_plan.tscn",
                 "scenes/demos/cultivation_engine_v112_contact_effects.tscn",
                 "scenes/demos/cultivation_engine_v113_tinglan_guard.tscn",
                 "scenes/demos/cultivation_engine_v114_wooden_reach.tscn",
                 "scenes/demos/cultivation_engine_v115_wooden_mobile.tscn",
                 "scenes/demos/cultivation_engine_v116_wooden_approach.tscn",
                 "scenes/demos/cultivation_engine_v117_wooden_charge.tscn",
                 "scenes/demos/cultivation_engine_v118_wooden_lesson.tscn",
                 "scenes/demos/cultivation_engine_v119_wooden_focus.tscn",
                 "scenes/demos/cultivation_engine_v120_bridge_focus.tscn",
                 "scenes/demos/cultivation_engine_v121_deployment_picker.tscn",
                 "scenes/demos/cultivation_engine_v122_paved_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v123_deployment_readout.tscn",
                 "scenes/demos/cultivation_engine_v124_rehearsal_review.tscn",
                 "scenes/demos/cultivation_engine_v125_wheeled_charge.tscn",
                 "scenes/demos/cultivation_engine_v126_formal_charge.tscn",
                 "scenes/demos/cultivation_engine_v127_courtyard_approach.tscn",
                 "scenes/demos/cultivation_engine_v128_returning_tide.tscn",
                 "scenes/demos/cultivation_engine_v129_bridge_tide.tscn",
                 "scenes/demos/cultivation_engine_v130_cover_practice.tscn",
                 "scenes/demos/cultivation_engine_v131_impact_focus.tscn",
                 "scenes/demos/cultivation_engine_v132_bridge_review.tscn",
                 "scenes/demos/cultivation_engine_v133_manual_formation.tscn",
                 "scenes/demos/cultivation_engine_v134_manual_comparison.tscn",
                 "scenes/demos/cultivation_engine_v135_exchange_portraits.tscn",
                 "scenes/demos/cultivation_engine_v136_bridge_dispatch.tscn",
                 "scenes/demos/cultivation_engine_v137_guard_comparison.tscn",
                 "scenes/demos/cultivation_engine_v138_close_review.tscn",
                 "scenes/demos/cultivation_engine_v139_attack_replay.tscn",
                 "scenes/demos/cultivation_engine_v140_first_trail.tscn",
                 "scenes/demos/cultivation_engine_v141_touch_formation.tscn",
                 "scenes/demos/cultivation_engine_v142_courtyard_exchange.tscn",
                 "scenes/demos/cultivation_engine_v143_charge_tile.tscn",
                 "scenes/demos/cultivation_engine_v144_basket_contact.tscn",
                 "scenes/demos/cultivation_engine_v145_trial_battle.tscn",
                 "scenes/demos/cultivation_engine_v146_duel_openings.tscn",
                 "scenes/demos/cultivation_engine_v147_courtyard_strikes.tscn",
                 "scenes/demos/cultivation_engine_v148_duel_to_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v149_courtyard_dusk.tscn",
                 "scenes/demos/cultivation_engine_v150_courtyard_routes.tscn",
                 "scenes/demos/cultivation_engine_v151_courtyard_focus.tscn",
                 "scenes/demos/cultivation_engine_v152_escort_focus.tscn",
                 "scenes/demos/cultivation_engine_v153_duel_contact.tscn",
                 "scenes/demos/cultivation_engine_v154_duel_practice.tscn",
                 "scenes/demos/cultivation_engine_v155_mountain_duel_court.tscn",
                 "scenes/demos/cultivation_engine_v156_escort_contact.tscn",
                 "scenes/demos/cultivation_engine_v157_woven_basket.tscn",
                 "scenes/demos/cultivation_engine_v158_jiang_guard.tscn",
                 "scenes/demos/cultivation_engine_v159_blade_trails.tscn",
                 "scenes/demos/cultivation_engine_v160_duel_landings.tscn",
                 "scenes/demos/cultivation_engine_v161_bamboo_trial.tscn",
                 "scenes/demos/cultivation_engine_v162_trial_exchanges.tscn",
                 "scenes/demos/cultivation_engine_v163_trial_orders.tscn",
                 "scenes/demos/cultivation_engine_v164_trial_practice.tscn",
                 "scenes/demos/cultivation_engine_v165_trial_guard_detail.tscn",
                 "scenes/demos/cultivation_engine_v166_trial_corridor_study.tscn",
                 "scenes/demos/cultivation_engine_v167_first_town_handoff.tscn",
                 "scenes/demos/cultivation_engine_v168_bamboo_knot.tscn",
                 "scenes/demos/cultivation_engine_v169_bridge_approach.tscn",
                 "scenes/demos/cultivation_engine_v170_bridge_bandit_motion.tscn",
                 "scenes/demos/cultivation_engine_v171_bridge_receipt.tscn",
                 "scenes/demos/cultivation_engine_v172_bridge_river.tscn",
                 "scenes/demos/cultivation_engine_v173_bridge_sound.tscn",
                 "scenes/demos/cultivation_engine_v174_courtyard_field.tscn",
                 "scenes/demos/cultivation_engine_v175_full_battlefield.tscn",
                 "scenes/demos/cultivation_engine_v176_morning_footwork.tscn",
                 "scenes/demos/cultivation_engine_v177_river_insight.tscn",
                 "scenes/demos/cultivation_engine_v178_courtyard_contact.tscn",
                 "scenes/demos/cultivation_engine_v179_courtyard_steps.tscn",
                 "scenes/demos/cultivation_engine_v180_bridge_footwork.tscn",
                 "scenes/demos/cultivation_engine_v181_bridge_guard_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v182_bamboo_first_strike.tscn",
                 "scenes/demos/cultivation_engine_v183_court_walkways.tscn",
                 "scenes/demos/cultivation_engine_v184_duel_opening_orders.tscn",
                 "scenes/demos/cultivation_engine_v185_wooden_sweep_retry.tscn",
                 "scenes/demos/cultivation_engine_v186_practice_cover.tscn",
                 "scenes/demos/cultivation_engine_v187_battle_entrance.tscn",
                 "scenes/demos/cultivation_engine_v188_bridge_deployment.tscn",
                 "scenes/demos/cultivation_engine_v189_guard_difference.tscn",
                 "scenes/demos/cultivation_engine_v190_duel_recoil.tscn",
                 "scenes/demos/cultivation_engine_v191_duel_defeat.tscn",
                 "scenes/demos/cultivation_engine_v192_duel_retry.tscn",
                 "scenes/demos/cultivation_engine_v193_duel_courtesy.tscn",
                 "scenes/demos/cultivation_engine_v194_first_trial_choice.tscn",
                 "scenes/demos/cultivation_engine_v195_bridge_packing.tscn",
                 "scenes/demos/cultivation_engine_v196_bridge_report_study.tscn",
                 "scenes/demos/cultivation_engine_v197_courtyard_overview.tscn",
                 "scenes/demos/cultivation_engine_v198_courtyard_charge_trace.tscn",
                 "scenes/demos/cultivation_engine_v199_courtyard_charge_review.tscn",
                 "scenes/demos/cultivation_engine_v200_bridge_arrival_scene.tscn",
                 "scenes/demos/cultivation_engine_v201_bridge_arrival_orders.tscn",
                 "scenes/demos/cultivation_engine_v202_bridge_aftermath.tscn",
                 "scenes/demos/cultivation_engine_v203_bridge_guard_costs.tscn",
                 "scenes/demos/cultivation_engine_v204_linked_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v205_bridge_retreat_motion.tscn",
                 "scenes/demos/cultivation_engine_v206_bridge_actual_comparison.tscn",
                 "scenes/demos/cultivation_engine_v207_bridge_report_redeployment.tscn",
                 "scenes/demos/cultivation_engine_v208_bridge_relay_lineup.tscn",
                 "scenes/demos/cultivation_engine_v209_courtyard_arrival.tscn",
                 "scenes/demos/cultivation_engine_v210_courtyard_roles.tscn",
                 "scenes/demos/cultivation_engine_v211_courtyard_bottleneck.tscn",
                 "scenes/demos/cultivation_engine_v212_courtyard_south_step.tscn",
                 "scenes/demos/cultivation_engine_v213_south_form.tscn",
                 "scenes/demos/cultivation_engine_v214_pine_lesson.tscn",
                 "scenes/demos/cultivation_engine_v215_courtyard_pine_shadows.tscn",
                 "scenes/demos/cultivation_engine_v216_courtyard_exchange_readout.tscn",
                 "scenes/demos/cultivation_engine_v217_jiang_battle_costume.tscn",
                 "scenes/demos/cultivation_engine_v218_wooden_replay_archive.tscn",
                 "scenes/demos/cultivation_engine_v219_courtyard_route_dialogue.tscn",
                 "scenes/demos/cultivation_engine_v220_courtyard_drag_preview.tscn",
                 "scenes/demos/cultivation_engine_v221_courtyard_trial_compare.tscn",
                 "scenes/demos/cultivation_engine_v222_wooden_winning_pine.tscn",
                 "scenes/demos/cultivation_engine_v223_bamboo_pine.tscn",
                 "scenes/demos/cultivation_engine_v224_duel_exchange.tscn",
                 "scenes/demos/cultivation_engine_v225_first_duel_route.tscn",
                 "scenes/demos/cultivation_engine_v226_duel_town_route.tscn",
                 "scenes/demos/cultivation_engine_v227_knot_return.tscn",
                 "scenes/demos/cultivation_engine_v228_bamboo_details.tscn",
                 "scenes/demos/cultivation_engine_v229_bamboo_terrain.tscn",
                 "scenes/demos/cultivation_engine_v230_bamboo_arrival.tscn",
                 "scenes/demos/cultivation_engine_v231_bamboo_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v232_formation_keyboard.tscn",
                 "scenes/demos/cultivation_engine_v233_bamboo_ground_light.tscn",
                 "scenes/demos/cultivation_engine_v234_courtyard_south.tscn",
                 "scenes/demos/cultivation_engine_v235_bridge_arches.tscn",
                 "scenes/demos/cultivation_engine_v236_courtyard_simple.tscn",
                 "scenes/demos/cultivation_engine_v237_courtyard_contacts.tscn",
                 "scenes/demos/cultivation_engine_v238_duel_arrival.tscn",
                 "scenes/demos/cultivation_engine_v239_duel_terrain.tscn",
                 "scenes/demos/cultivation_engine_v240_duel_pine_followup.tscn",
                 "scenes/demos/cultivation_engine_v241_courtyard_ground.tscn",
                 "scenes/demos/cultivation_engine_v242_court_arrivals.tscn",
                 "scenes/demos/cultivation_engine_v243_bridge_ground.tscn",
                 "scenes/demos/cultivation_engine_v244_bamboo_footpath.tscn",
                 "scenes/demos/cultivation_engine_v245_sword_court_ground.tscn",
                 "scenes/demos/cultivation_engine_v246_battlefield_cover.tscn",
                 "scenes/demos/cultivation_engine_v247_duel_loss_journey.tscn",
                 "scenes/demos/cultivation_engine_v248_formation_beat_step.tscn",
                 "scenes/demos/cultivation_engine_v249_court_debrief_handoff.tscn",
                 "scenes/demos/cultivation_engine_v250_sword_court_clay.tscn",
                 "scenes/demos/cultivation_engine_v251_courtyard_terrain.tscn",
                 "scenes/demos/cultivation_engine_v252_paused_beat_summary.tscn",
                 "scenes/demos/cultivation_engine_v253_bridge_route.tscn",
                 "scenes/demos/cultivation_engine_v254_bamboo_rock_preview.tscn",
                 "scenes/demos/cultivation_engine_v255_trial_archive.tscn",
                 "scenes/demos/cultivation_engine_v256_bridge_delivery_handoff.tscn",
                 "scenes/demos/cultivation_engine_v257_courtyard_charge.tscn",
                 "scenes/demos/cultivation_engine_v258_courtyard_route_choice.tscn",
                 "scenes/demos/cultivation_engine_v259_journey_morning_handoff.tscn",
                 "scenes/demos/cultivation_engine_v260_trial_morning_review.tscn",
                 "scenes/demos/cultivation_engine_v261_trial_return_debrief.tscn",
                 "scenes/demos/cultivation_engine_v262_courtyard_portrayal.tscn",
                 "scenes/demos/cultivation_engine_v263_bridge_arrival_preview.tscn",
                 "scenes/demos/cultivation_engine_v264_pine_duel_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v265_first_duel_archive.tscn",
                 "scenes/demos/cultivation_engine_v266_receipt_layout.tscn",
                 "scenes/demos/cultivation_engine_v267_bamboo_canopy.tscn",
                 "scenes/demos/cultivation_engine_v268_courtyard_impact.tscn",
                 "scenes/demos/cultivation_engine_v269_courtyard_departure.tscn",
                 "scenes/demos/cultivation_engine_v270_courtyard_eaves.tscn",
                 "scenes/demos/cultivation_engine_v271_courtyard_mentor_archive.tscn",
                 "scenes/demos/cultivation_engine_v272_courtyard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v273_bridge_guard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v274_bridge_staff.tscn"}:
        paths += [ROOT / "assets/art/tinglan/court-portrait-source.json", ROOT / "art/prompts/tinglan-court-portrait.txt"]
    if entry in {"scenes/demos/cultivation_engine_v04_town_walk.tscn",
                 "scenes/demos/cultivation_engine_v05_town_hd2d.tscn"}:
        paths.append(ROOT / "tools/validate_town_walk_restart.py")
    if entry == "scenes/demos/cultivation_engine_v05_town_hd2d.tscn":
        paths += [ROOT / "tools/build_town_hd2d_characters.py",
                  ROOT / "tools/validate_town_hd2d_compatibility.py"]
    if entry in {"scenes/demos/cultivation_engine_v186_practice_cover.tscn",
                 "scenes/demos/cultivation_engine_v187_battle_entrance.tscn",
                 "scenes/demos/cultivation_engine_v188_bridge_deployment.tscn",
                 "scenes/demos/cultivation_engine_v189_guard_difference.tscn",
                 "scenes/demos/cultivation_engine_v190_duel_recoil.tscn",
                 "scenes/demos/cultivation_engine_v191_duel_defeat.tscn",
                 "scenes/demos/cultivation_engine_v192_duel_retry.tscn",
                 "scenes/demos/cultivation_engine_v193_duel_courtesy.tscn",
                 "scenes/demos/cultivation_engine_v194_first_trial_choice.tscn",
                 "scenes/demos/cultivation_engine_v195_bridge_packing.tscn",
                 "scenes/demos/cultivation_engine_v196_bridge_report_study.tscn",
                 "scenes/demos/cultivation_engine_v197_courtyard_overview.tscn",
                 "scenes/demos/cultivation_engine_v198_courtyard_charge_trace.tscn",
                 "scenes/demos/cultivation_engine_v199_courtyard_charge_review.tscn",
                 "scenes/demos/cultivation_engine_v200_bridge_arrival_scene.tscn",
                 "scenes/demos/cultivation_engine_v201_bridge_arrival_orders.tscn",
                 "scenes/demos/cultivation_engine_v202_bridge_aftermath.tscn",
                 "scenes/demos/cultivation_engine_v203_bridge_guard_costs.tscn",
                 "scenes/demos/cultivation_engine_v204_linked_courtyard.tscn",
                 "scenes/demos/cultivation_engine_v205_bridge_retreat_motion.tscn",
                 "scenes/demos/cultivation_engine_v206_bridge_actual_comparison.tscn",
                 "scenes/demos/cultivation_engine_v207_bridge_report_redeployment.tscn",
                 "scenes/demos/cultivation_engine_v208_bridge_relay_lineup.tscn",
                 "scenes/demos/cultivation_engine_v209_courtyard_arrival.tscn",
                 "scenes/demos/cultivation_engine_v210_courtyard_roles.tscn",
                 "scenes/demos/cultivation_engine_v211_courtyard_bottleneck.tscn",
                 "scenes/demos/cultivation_engine_v212_courtyard_south_step.tscn",
                 "scenes/demos/cultivation_engine_v213_south_form.tscn",
                 "scenes/demos/cultivation_engine_v214_pine_lesson.tscn",
                 "scenes/demos/cultivation_engine_v215_courtyard_pine_shadows.tscn",
                 "scenes/demos/cultivation_engine_v216_courtyard_exchange_readout.tscn",
                 "scenes/demos/cultivation_engine_v217_jiang_battle_costume.tscn",
                 "scenes/demos/cultivation_engine_v218_wooden_replay_archive.tscn",
                 "scenes/demos/cultivation_engine_v219_courtyard_route_dialogue.tscn",
                 "scenes/demos/cultivation_engine_v220_courtyard_drag_preview.tscn",
                 "scenes/demos/cultivation_engine_v221_courtyard_trial_compare.tscn",
                 "scenes/demos/cultivation_engine_v222_wooden_winning_pine.tscn",
                 "scenes/demos/cultivation_engine_v223_bamboo_pine.tscn",
                 "scenes/demos/cultivation_engine_v224_duel_exchange.tscn",
                 "scenes/demos/cultivation_engine_v225_first_duel_route.tscn",
                 "scenes/demos/cultivation_engine_v226_duel_town_route.tscn",
                 "scenes/demos/cultivation_engine_v227_knot_return.tscn",
                 "scenes/demos/cultivation_engine_v228_bamboo_details.tscn",
                 "scenes/demos/cultivation_engine_v229_bamboo_terrain.tscn",
                 "scenes/demos/cultivation_engine_v230_bamboo_arrival.tscn",
                 "scenes/demos/cultivation_engine_v231_bamboo_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v232_formation_keyboard.tscn",
                 "scenes/demos/cultivation_engine_v233_bamboo_ground_light.tscn",
                 "scenes/demos/cultivation_engine_v234_courtyard_south.tscn",
                 "scenes/demos/cultivation_engine_v235_bridge_arches.tscn",
                 "scenes/demos/cultivation_engine_v236_courtyard_simple.tscn",
                 "scenes/demos/cultivation_engine_v237_courtyard_contacts.tscn",
                 "scenes/demos/cultivation_engine_v238_duel_arrival.tscn",
                 "scenes/demos/cultivation_engine_v239_duel_terrain.tscn",
                 "scenes/demos/cultivation_engine_v240_duel_pine_followup.tscn",
                 "scenes/demos/cultivation_engine_v241_courtyard_ground.tscn",
                 "scenes/demos/cultivation_engine_v242_court_arrivals.tscn",
                 "scenes/demos/cultivation_engine_v243_bridge_ground.tscn",
                 "scenes/demos/cultivation_engine_v244_bamboo_footpath.tscn",
                 "scenes/demos/cultivation_engine_v245_sword_court_ground.tscn",
                 "scenes/demos/cultivation_engine_v246_battlefield_cover.tscn",
                 "scenes/demos/cultivation_engine_v247_duel_loss_journey.tscn",
                 "scenes/demos/cultivation_engine_v248_formation_beat_step.tscn",
                 "scenes/demos/cultivation_engine_v249_court_debrief_handoff.tscn",
                 "scenes/demos/cultivation_engine_v250_sword_court_clay.tscn",
                 "scenes/demos/cultivation_engine_v251_courtyard_terrain.tscn",
                 "scenes/demos/cultivation_engine_v252_paused_beat_summary.tscn",
                 "scenes/demos/cultivation_engine_v253_bridge_route.tscn",
                 "scenes/demos/cultivation_engine_v254_bamboo_rock_preview.tscn",
                 "scenes/demos/cultivation_engine_v255_trial_archive.tscn",
                 "scenes/demos/cultivation_engine_v256_bridge_delivery_handoff.tscn",
                 "scenes/demos/cultivation_engine_v257_courtyard_charge.tscn",
                 "scenes/demos/cultivation_engine_v258_courtyard_route_choice.tscn",
                 "scenes/demos/cultivation_engine_v259_journey_morning_handoff.tscn",
                 "scenes/demos/cultivation_engine_v260_trial_morning_review.tscn",
                 "scenes/demos/cultivation_engine_v261_trial_return_debrief.tscn",
                 "scenes/demos/cultivation_engine_v262_courtyard_portrayal.tscn",
                 "scenes/demos/cultivation_engine_v263_bridge_arrival_preview.tscn",
                 "scenes/demos/cultivation_engine_v264_pine_duel_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v265_first_duel_archive.tscn",
                 "scenes/demos/cultivation_engine_v266_receipt_layout.tscn",
                 "scenes/demos/cultivation_engine_v267_bamboo_canopy.tscn",
                 "scenes/demos/cultivation_engine_v268_courtyard_impact.tscn",
                 "scenes/demos/cultivation_engine_v269_courtyard_departure.tscn",
                 "scenes/demos/cultivation_engine_v270_courtyard_eaves.tscn",
                 "scenes/demos/cultivation_engine_v271_courtyard_mentor_archive.tscn",
                 "scenes/demos/cultivation_engine_v272_courtyard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v273_bridge_guard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v274_bridge_staff.tscn"}:
        paths += [ROOT / "assets/art/practice_cover/source.json", ROOT / "tools/capture_practice_cover.gd"]
    if entry in {"scenes/demos/cultivation_engine_v246_battlefield_cover.tscn",
                 "scenes/demos/cultivation_engine_v247_duel_loss_journey.tscn",
                 "scenes/demos/cultivation_engine_v248_formation_beat_step.tscn",
                 "scenes/demos/cultivation_engine_v249_court_debrief_handoff.tscn",
                 "scenes/demos/cultivation_engine_v250_sword_court_clay.tscn",
                 "scenes/demos/cultivation_engine_v251_courtyard_terrain.tscn",
                 "scenes/demos/cultivation_engine_v252_paused_beat_summary.tscn",
                 "scenes/demos/cultivation_engine_v253_bridge_route.tscn",
                 "scenes/demos/cultivation_engine_v254_bamboo_rock_preview.tscn",
                 "scenes/demos/cultivation_engine_v255_trial_archive.tscn",
                 "scenes/demos/cultivation_engine_v256_bridge_delivery_handoff.tscn",
                 "scenes/demos/cultivation_engine_v257_courtyard_charge.tscn",
                 "scenes/demos/cultivation_engine_v258_courtyard_route_choice.tscn",
                 "scenes/demos/cultivation_engine_v259_journey_morning_handoff.tscn",
                 "scenes/demos/cultivation_engine_v260_trial_morning_review.tscn",
                 "scenes/demos/cultivation_engine_v261_trial_return_debrief.tscn",
                 "scenes/demos/cultivation_engine_v262_courtyard_portrayal.tscn",
                 "scenes/demos/cultivation_engine_v263_bridge_arrival_preview.tscn",
                 "scenes/demos/cultivation_engine_v264_pine_duel_rehearsal.tscn",
                 "scenes/demos/cultivation_engine_v265_first_duel_archive.tscn",
                 "scenes/demos/cultivation_engine_v266_receipt_layout.tscn",
                 "scenes/demos/cultivation_engine_v267_bamboo_canopy.tscn",
                 "scenes/demos/cultivation_engine_v268_courtyard_impact.tscn",
                 "scenes/demos/cultivation_engine_v269_courtyard_departure.tscn",
                 "scenes/demos/cultivation_engine_v270_courtyard_eaves.tscn",
                 "scenes/demos/cultivation_engine_v271_courtyard_mentor_archive.tscn",
                 "scenes/demos/cultivation_engine_v272_courtyard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v273_bridge_guard_footwork.tscn",
                 "scenes/demos/cultivation_engine_v274_bridge_staff.tscn"}:
        cover = ROOT / "assets/art/battlefield_cover"
        paths.extend(cover.glob("*.webp"))
        paths += [cover / "source.json", ROOT / "tools/capture_battlefield_cover.gd"]
    paths.extend(p for p in (ROOT / "tests").glob("cultivation_engine_*.gd"))
    def resources(value):
        if isinstance(value, dict):
            for key, child in value.items():
                # Some provenance maps use resource paths as keys with SHA256
                # values rather than a {path, sha256} record.
                yield from resources(key)
                yield from resources(child)
        elif isinstance(value, list):
            for child in value:
                yield from resources(child)
        elif isinstance(value, str) and value.startswith("res://assets/"):
            yield ROOT / value.removeprefix("res://")
    provenance = ["assets/art/v2/source.json", "assets/art/weather3/source.json",
                  "assets/art/back_mountain_training/source.json", "assets/art/stream_teahouse/source.json",
                  "assets/art/courtyard/source.json", "assets/art/jiang_sword_cycle/source-formal.json",
                  SWORD_SETS, "assets/data/sword_manuals.json",
                  "assets/art/tea/source.json"]
    paths.extend(ROOT / rel for rel in provenance)
    # Motion JSON references more JSON before reaching texture pages. Follow
    # resource values transitively, rather than assuming a one-level closure.
    visited = set()
    pending = list(paths)
    while pending:
        path = pending.pop()
        if path in visited:
            continue
        visited.add(path)
        if path.suffix == ".json":
            for resource in resources(json.loads(path.read_text())):
                if resource not in visited:
                    pending.append(resource)
        elif path.suffix in {".gd", ".tscn", ".tres"}:
            # A selected entry can extend the shared view with a scene adapter.
            # Follow concrete code/scene dependencies, including adapters outside
            # the addon, without staging unrelated source directories.
            contents = path.read_text()
            dependencies = re.findall(
                r'''["'](res://[^"'\r\n]+\.(?:gd|tscn|tres|gdshader|json|png|jpe?g|webp|svg|glb|gltf|obj))["']''',
                contents,
            )
            # Voice WAVs are staged by their manifests. A literal preload is a
            # separate audio dependency; strings in validation fixtures are not.
            dependencies += re.findall(r'''\bpreload\(\s*["'](res://[^"'\r\n]+\.wav)["']''', contents)
            for resource in dependencies:
                if resource.startswith("res://.local/") or "%" in resource:
                    # QA output paths and format-string negative fixtures are
                    # not static runtime inputs.
                    continue
                dependency = ROOT / resource.removeprefix("res://")
                if ".." in dependency.relative_to(ROOT).parts:
                    raise SystemExit("Resource dependency escapes repository: " + resource)
                if dependency not in visited:
                    pending.append(dependency)
    paths = sorted(visited)
    hashes = {}
    for source in paths:
        if source.is_symlink() or not source.is_file():
            raise SystemExit("Missing or symlinked input: " + str(source))
        hashes[source.relative_to(ROOT).as_posix()] = sha(source)
    target.mkdir()
    for rel, digest in sorted(hashes.items()):
        source = ROOT / rel
        if sha(source) != digest:
            raise SystemExit("Source changed during stage: " + rel)
        dest = target / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        previous = reuse_stage / rel if reuse_stage is not None else None
        if previous is not None and reuse_hashes.get(rel) == digest and previous.is_file() and sha(previous) == digest:
            subprocess.run(["/bin/cp", "-c", str(previous), str(dest)], check=True)
        else:
            shutil.copy2(source, dest)
        if sha(dest) != digest:
            raise SystemExit("Stage mismatch: " + rel)
    compact_pages = sword_atlas_pages(target, hashes) if compact_motion_atlases else []
    cache_files = 0
    if reuse_stage is not None:
        # Reuse rebuildable import data, never editor state or another live project.
        # Godot still validates source MD5 and reimports changed/new resources.
        # Reimport atlas pages from either profile even when their source bytes match.
        reimport_pages = set(compact_pages).union(reuse_pages)
        reimport_stems = {import_cache_stem(rel) for rel in reimport_pages}
        for previous in (reuse_stage / ".godot/imported").glob("*"):
            if (not previous.is_file() or previous.is_symlink()
                    or previous.stem in reimport_stems):
                continue
            dest = target / ".godot/imported" / previous.name
            dest.parent.mkdir(parents=True, exist_ok=True)
            subprocess.run(["/bin/cp", "-c", str(previous), str(dest)], check=True)
            if sha(previous) != sha(dest):
                raise SystemExit("Import clone mismatch: " + previous.name)
            cache_files += 1
        for rel, digest in hashes.items():
            previous = reuse_stage / (rel + ".import")
            if (rel not in reimport_pages and reuse_hashes.get(rel) == digest
                    and previous.is_file() and not previous.is_symlink()):
                shutil.copy2(previous, target / (rel + ".import"))
    for rel in compact_pages:
        write_motion_atlas_import(target, rel)
    project = f'''config_version=5
[application]
config/name={json.dumps(title, ensure_ascii=False)}
config/version={json.dumps(app_version, ensure_ascii=False)}
run/main_scene={json.dumps(resource_entry, ensure_ascii=False)}
config/features=PackedStringArray("4.7", "GL Compatibility")
config/use_custom_user_dir=true
config/custom_user_dir_name={json.dumps(user_dir, ensure_ascii=False)}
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
environment/defaults/default_clear_color=Color(0.93,0.90,0.83,1)
'''
    (target / "project.godot").write_text(project)
    preset = '''[preset.0]
name="Web"
platform="Web"
runnable=true
export_filter="all_resources"
include_filter="*.json"
exclude_filter="tests/*,build-info.json,*.md"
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
'''
    (target / "export_presets.cfg").write_text(preset)
    (target / "web").mkdir()
    runtime = {r: h for r, h in hashes.items() if r.startswith("addons/cultivation_mode/")}
    runtime_digest = hashlib.sha256(json.dumps(runtime, sort_keys=True).encode()).hexdigest()
    scope = ("v0.2 Tea A/B objects and safe checkpoints plus five motions; formal full Tea retained"
             if entry == DEFAULT_ENTRY else "v0.2 custom entry preview: " + resource_entry)
    catalog_match = re.search(r'^catalog_path\s*=\s*("(?:[^"\\]|\\.)*")\s*$', (ROOT / entry).read_text(), re.MULTILINE)
    catalog_path = json.loads(catalog_match.group(1)) if catalog_match else "res://games/catalog.json"
    if not catalog_path.startswith("res://games/") or ".." in catalog_path or "\\" in catalog_path or not catalog_path.endswith(".json"):
        raise SystemExit("Entry catalog must be a games JSON resource")
    catalog = json.loads((ROOT / catalog_path.removeprefix("res://")).read_text())
    receipt = {"stage": str(target), "source_root": str(ROOT), "entry": resource_entry,
               "title": title, "app_version": app_version, "user_dir": user_dir,
               "head": subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip(),
               "source_dirty": True, "source_hashes": hashes, "runtime_hashes": runtime,
               "shared_runtime_digest": runtime_digest,
               "catalog": catalog_path,
               "packs": [json.loads((ROOT / row["manifest"].removeprefix("res://")).read_text())["id"] for row in catalog],
               "scope": scope,
               "cache_reuse": {"stage": str(reuse_stage) if reuse_stage else "", "import_files": cache_files,
                               "method": "same-volume APFS clone; source hashes verified; changed sources reimported"}}
    if compact_pages:
        receipt["motion_atlas_import"] = {"codec": "lossy WebP", "quality": MOTION_ATLAS_QUALITY,
                                          "pages": compact_pages}
    (target / "build-info.json").write_text(json.dumps(receipt, ensure_ascii=False, indent=2) + "\n")
    (output / (target.name + "-receipt.json")).write_text(json.dumps(receipt, ensure_ascii=False, indent=2) + "\n")
    return {"stage": str(target), "files": len(hashes), "shared_runtime_digest": runtime_digest}

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--reuse-stage", type=Path, help="Optional same-volume APFS source/import reuse; no editor state copied")
    parser.add_argument("--entry", default=DEFAULT_ENTRY,
                        help="Repository-relative scene under scenes/demos (default: %(default)s)")
    parser.add_argument("--title", default=DEFAULT_TITLE, help="Staged application title")
    parser.add_argument("--app-version", default=DEFAULT_APP_VERSION, help="Staged application version")
    parser.add_argument("--user-dir", default=DEFAULT_USER_DIR, help="Staged Godot custom user directory name")
    parser.add_argument("--compact-motion-atlases", action="store_true",
                        help="Import the staged sword motion atlases as high-quality WebP")
    args = parser.parse_args()
    print(json.dumps(stage(args.output, args.reuse_stage, args.entry, args.title,
                           args.app_version, args.user_dir,
                           compact_motion_atlases=args.compact_motion_atlases)))
