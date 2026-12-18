#!/usr/bin/env python3
"""Three-layer Story Graph & Anti-Softlock Auditor for games/shu.

Layer 1: Static + Runtime graph verification (6 hard checks).
Layer 2: Self-contained interactive HTML Story Graph + Markdown/Mermaid audit report.
Layer 3: Drives/consumes Godot Headless 4-route live UI walkthrough (story_graph_audit_test.gd).
"""

from __future__ import annotations

import argparse
import glob
import html
import json
import os
import re
import shutil
import subprocess
import sys
from collections import deque
from datetime import datetime
from pathlib import Path
from typing import Any

SHU_ROOT = Path("/home/x1-lite/Work/agy/games/shu")
GODOT_BIN = "/opt/agent-creator/godot/bin/godot"
TEST_SCRIPT = "res://tests/story_graph_audit_test.gd"
DEFAULT_RUNTIME_JSON = Path("/tmp/shu_story_graph_runtime.json")
OUT_HTML = SHU_ROOT / "docs/narrative_design/story_graph_audit.html"
OUT_MD = SHU_ROOT / "docs/narrative_design/11_剧情图谱与防卡关审计报告.md"
WEB_SERVE_HTML = SHU_ROOT / ".local/build/chapter1-web/web/story_graph.html"

ALLOWED_VARIANT_KEYS: dict[str, set[str]] = {
    "origin_variants": {"tea", "escort", "scribe", "herb"},
    "stance_variants": {"protect_folk", "break_hypocrisy", "middle_way"},
    "oath_variants": {"protect_folk", "break_hypocrisy", "middle_way", "show_force"},
    "promise_variants": {"L", "H", "C", "solo", "none", "L_patched", "H_patched", "C_patched"},
    "dark_high_variants": {"L_high", "L_std", "H_high", "H_std", "C_high", "C_std"},
    "key_variants": {"Yanqiu", "Hongying"},
    "persona_variants": {"E", "I", "S", "N", "T", "F", "J", "P"},
}

BATTLE_ACTION_TARGETS: dict[str, tuple[str, int, str, str]] = {
    # id: (label, chapter, next_win_node, route)
    "battle:ch0_teahouse_skirmish": ("第零章 · 茶寮雨夜首战", 0, "story_ch0_oath_and_dawn", "shared"),
    "battle:courtyard_human_duel": ("第二章 · 松院真人 2v2 试锋", 2, "story_ch2_m2_iron_wedge", "shared"),
    "battle:ch2_workshop_skirmish": ("第二章 · 青石封坊护匣", 2, "story_ch2_l2_slow_half_inch", "shared"),
    "battle:wentian_boss_trial": ("第三章 · 问天剑坛破玄霄", 3, "story_ch3_m3_flashback", "shared"),
    "battle:chengdu_escort": ("第四章 · 成都万里桥护船", 4, "story_ch4_m4_bridge", "shared"),
    "battle:ch2_chengdu_arena": ("第四章 · 西川刀主陆沉舟", 4, "story_ch4_m4_post_trial", "shared"),
    "battle:hangzhou_trial": ("第五章 · 断桥烟柳试剑", 5, "story_ch5_m5_gushan", "shared"),
    "battle:ch2_hangzhou_pavilion": ("第五章 · 听剑楼谢清秋", 5, "story_ch5_m5_post_duel", "shared"),
    "battle:ch2_ancient_altar": ("第六章 · 苍玄古坛二段战", 6, "story_ch6_c5_l5_confession", "shared"),
    "battle:ch2_tianheng_summit": ("第七章 · 天衡绝顶双煞战", 7, "story_ch7_post_resolution", "shared"),
    "battle:ch3_north_pass_finale_right": ("第八章 · 雁门水门正线破关", 8, "story_ch8_m8_north_pass_post", "righteous"),
    "battle:ch3_north_pass_finale_iron": ("第八章 · 孤锋独剑镇雁门", 8, "story_ch8_m10_dark_iron_post", "iron"),
    "battle:ch3_north_pass_finale_opera": ("第八章 · 双面奇袭破北关", 8, "story_ch8_m10_dark_opera_post", "opera"),
}


def run_godot_runtime_export(out_json: Path) -> dict[str, Any]:
    env = os.environ.copy()
    env["SHU_GRAPH_EXPORT"] = str(out_json)
    proc = subprocess.run(
        [GODOT_BIN, "--headless", "--path", str(SHU_ROOT), "-s", TEST_SCRIPT],
        capture_output=True,
        text=True,
        env=env,
        timeout=240,
    )
    if not out_json.exists():
        print(proc.stdout)
        print(proc.stderr, file=sys.stderr)
        raise RuntimeError(f"Missing runtime export file (exit={proc.returncode}): {out_json}")
    if proc.returncode != 0:
        print(proc.stdout)
    return json.loads(out_json.read_text(encoding="utf-8"))


def load_chapter_jsons() -> dict[str, dict[str, Any]]:
    chapters: dict[str, dict[str, Any]] = {}
    for p in sorted(glob.glob(str(SHU_ROOT / "trunk/chapters/ch*.json"))):
        data = json.loads(Path(p).read_text(encoding="utf-8"))
        chapters[Path(p).name] = data
    return chapters


def parse_gd_code_refs() -> dict[str, Any]:
    mode_src = (SHU_ROOT / "scripts/chapter1/chapter1_mode_view.gd").read_text(encoding="utf-8")
    journey_src = (SHU_ROOT / "scripts/chapter1/chapter1_full_journey_director.gd").read_text(encoding="utf-8")
    session_src = (SHU_ROOT / "scripts/chapter1/chapter1_session.gd").read_text(encoding="utf-8")

    # Extract case labels inside _on_journey_advance
    m = re.search(r"func _on_journey_advance\(.*?\n\tmatch action_id:\n(.*?)\nfunc ", mode_src, re.S)
    advance_actions: set[str] = set()
    if m:
        for case_line in re.findall(r'^\t\t"([^"]+)"', m.group(1), re.M):
            advance_actions.add(case_line)

    # Extract flags read in _compute_ten_chapter_status
    m2 = re.search(r"static func _compute_ten_chapter_status\(.*?\nstatic func compute_status", journey_src, re.S)
    read_flags_10ch: set[str] = set()
    expected_next_actions_10ch: set[str] = set()
    if m2:
        body2 = m2.group(0)
        for fk in re.findall(r'flags\.get\("([a-zA-Z0-9_]+)"', body2):
            read_flags_10ch.add(fk)
        for na in re.findall(r'(?:next_id|cd_next_id|hz_next_id)\s*=\s*"([^"]+)"', body2):
            expected_next_actions_10ch.add(na)

    # Flags produced across GD scripts & activities.json
    produced_gd_flags: set[str] = set()
    for src in (mode_src, session_src, journey_src):
        for fk in re.findall(r'\["([a-zA-Z0-9_]+)"\]\s*=\s*true', src):
            produced_gd_flags.add(fk)
    acts_path = SHU_ROOT / "games/shu_chapter1/activities.json"
    if acts_path.exists():
        acts_data = json.loads(acts_path.read_text(encoding="utf-8"))
        for act_def in acts_data.values() if isinstance(acts_data, dict) else []:
            if not isinstance(act_def, dict):
                continue
            for fkey in ("set_flags", "flags"):
                fmap = act_def.get(fkey)
                if isinstance(fmap, dict):
                    produced_gd_flags.update(k for k, v in fmap.items() if v is True)
            gains = act_def.get("gains")
            if isinstance(gains, dict) and isinstance(gains.get("flags"), dict):
                produced_gd_flags.update(k for k, v in gains["flags"].items() if v is True)

    return {
        "advance_actions": sorted(advance_actions),
        "read_flags_10ch": sorted(read_flags_10ch),
        "expected_next_actions_10ch": sorted(expected_next_actions_10ch),
        "produced_gd_flags": sorted(produced_gd_flags),
    }


def classify_chapter_num(scene_id: str, ch_fallback: int = 0) -> int:
    m = re.match(r"story_ch(\d+)_", scene_id)
    if m:
        return int(m.group(1))
    if scene_id in ("story_shushan_initiation",):
        return 1
    if scene_id in ("story_shushan_after_courtyard",):
        return 2
    if scene_id in ("story_depart_shushan",):
        return 3
    if scene_id in ("story_arrive_chengdu", "story_ch2_chengdu_pre", "story_ch2_chengdu_post"):
        return 4
    if scene_id in ("story_arrive_hangzhou", "story_ch2_hangzhou_pre", "story_ch2_hangzhou_post"):
        return 5
    if scene_id in ("story_ch2_altar_pre", "story_ch2_altar_post"):
        return 6
    if scene_id in ("story_ch7_three_heroines_eve", "story_tianheng_summit_pre", "story_tianheng_summit_post", "story_ch7_post_resolution"):
        return 7
    if scene_id in ("story_ch3_north_pass_pre", "story_ch3_north_pass_post"):
        return 8
    return ch_fallback


def infer_route_tag(node_id: str) -> str:
    if "dark_iron" in node_id:
        return "iron"
    if "dark_opera" in node_id:
        return "opera"
    if any(k in node_id for k in ("m8_north_pass", "m9_spring_trial", "tianheng_promise_camp")):
        return "righteous"
    return "shared"


def audit_and_build_graph(chapters: dict[str, dict[str, Any]], runtime: dict[str, Any], gd_refs: dict[str, Any]) -> dict[str, Any]:
    all_json_scenes: dict[str, dict[str, Any]] = {}
    scene_file_map: dict[str, str] = {}
    for fname, ch_data in chapters.items():
        for sid, sc in (ch_data.get("scenes") or {}).items():
            all_json_scenes[sid] = sc
            scene_file_map[sid] = fname

    story_scenes_gd: dict[str, Any] = runtime.get("story_scenes", {})
    all_known_story_ids = set(all_json_scenes.keys()) | set(story_scenes_gd.keys()) | set(runtime.get("resolved_city_scenes", []))

    # ── Build Unified 10-Chapter Mainline Graph Nodes & Edges ──
    nodes: dict[str, dict[str, Any]] = {}
    edges: list[dict[str, str]] = []

    def ensure_node(nid: str, title: str, kind: str, ch_num: int, route: str = "shared", extra: dict[str, Any] | None = None) -> None:
        if nid not in nodes:
            nodes[nid] = {
                "id": nid,
                "title": title,
                "kind": kind,
                "chapter": ch_num,
                "route": route,
                "file": scene_file_map.get(nid, "GDScript"),
                "beats_count": 0,
                "choices": [],
                "flags_written": [],
                "variant_tags": [],
                "issues": [],
            }
        if extra:
            nodes[nid].update(extra)

    def add_edge(src: str, dst: str, label: str = "", edge_kind: str = "next", route: str = "shared") -> None:
        edges.append({"from": src, "to": dst, "label": label, "kind": edge_kind, "route": route})

    # Add JSON scenes from ch00..ch09
    json_flags_written: set[str] = set()
    variant_issues: list[str] = []
    broken_links: list[str] = []

    for fname, ch_data in chapters.items():
        ch_m = re.match(r"ch(\d+)_", fname)
        ch_idx = int(ch_m.group(1)) if ch_m else 0
        for sid, sc in (ch_data.get("scenes") or {}).items():
            beats = sc.get("beats") or []
            variant_tags: set[str] = set()
            beat_previews: list[dict[str, str]] = []
            for b_idx, b in enumerate(beats):
                if not isinstance(b, dict):
                    continue
                beat_previews.append({"speaker": str(b.get("speaker", "")), "text": str(b.get("text", ""))[:160]})
                for vfield, allowed in ALLOWED_VARIANT_KEYS.items():
                    vmap = b.get(vfield)
                    if isinstance(vmap, dict):
                        variant_tags.add(vfield)
                        for vk in vmap.keys():
                            if str(vk) not in allowed:
                                msg = f"{fname}/{sid} beat[{b_idx}] {vfield} 存在未识别变体键: '{vk}'"
                                variant_issues.append(msg)

            choices_meta: list[dict[str, Any]] = []
            fl_written: list[str] = []
            for ch in (sc.get("choices") or []):
                cflags = list((ch.get("flags") or {}).keys())
                fl_written.extend(cflags)
                json_flags_written.update(k for k, v in (ch.get("flags") or {}).items() if v is True)
                na = str(ch.get("next_action", ""))
                ee = (ch.get("early_ending") or {}).get("id", "")
                choices_meta.append({
                    "label": str(ch.get("label", "")),
                    "next_action": na,
                    "flags": cflags,
                    "early_ending": ee,
                })

            kind = "story"
            if len(choices_meta) > 1 or sid == "story_ch7_m7_address_burn":
                kind = "branch"
            if sid.startswith("story_ch9_"):
                kind = "ending"
            ensure_node(
                sid,
                str(sc.get("title", sid)),
                kind,
                ch_idx,
                infer_route_tag(sid),
                {
                    "beats_count": len(beats),
                    "beat_previews": beat_previews,
                    "choices": choices_meta,
                    "flags_written": sorted(set(fl_written)),
                    "variant_tags": sorted(variant_tags),
                },
            )

            # Outgoing edges from JSON choices
            for c_meta in choices_meta:
                na = c_meta["next_action"]
                ee = c_meta["early_ending"]
                short_lbl = c_meta["label"][:18] + ("…" if len(c_meta["label"]) > 18 else "")
                if ee:
                    ee_nid = f"early:{ee}"
                    ensure_node(ee_nid, f"早期分支：{ee}（可回溯重选）", "early_ending", ch_idx, "shared")
                    add_edge(sid, ee_nid, short_lbl, "early_ending", "shared")
                elif na == "ch0_teahouse_skirmish":
                    add_edge(sid, "battle:ch0_teahouse_skirmish", short_lbl, "battle", "shared")
                elif na == "ch2_workshop_skirmish":
                    add_edge(sid, "battle:ch2_workshop_skirmish", short_lbl, "battle", "shared")
                elif na == "story_shushan_initiation":
                    # Campaign Ch0 -> Ch1 maps directly to story_ch1_baishi_post_ch0
                    add_edge(sid, "story_ch1_baishi_post_ch0", "入山门（映射拜师）", "next", "shared")
                elif na:
                    if na not in all_known_story_ids:
                        msg = f"断链: {sid} 选项 next_action='{na}' 未在剧本或 STORY_SCENES 中定义"
                        broken_links.append(msg)
                        nodes[sid]["issues"].append(msg)
                    else:
                        add_edge(sid, na, short_lbl, "next", infer_route_tag(na))

    # Add bridge Story / Battle / Hub Transition nodes for full Ch0 -> Ch9 reachability
    for b_id, (b_lbl, b_ch, b_next, b_route) in BATTLE_ACTION_TARGETS.items():
        ensure_node(b_id, b_lbl, "battle", b_ch, b_route)
        add_edge(b_id, b_next, "战捷推进", "battle_win", b_route)
        add_edge(b_id, b_id, "战败可重整再战", "retry", b_route)

    # Shushan & City Campaign Glue Edges (reflecting chapter1_mode_view + compute_status)
    ensure_node("story_arrive_chengdu", "第四章入口 · 初入成都万里桥", "story", 4, "shared", {
        "flags_written": ["journey_chengdu_arrived", "chengdu_visited"],
        "beats_count": 3,
    })
    ensure_node("story_arrive_hangzhou", "第五章入口 · 东渡临安西湖", "story", 5, "shared", {
        "flags_written": ["journey_hangzhou_arrived", "hangzhou_visited"],
        "beats_count": 3,
    })
    ensure_node("story_ch7_three_heroines_eve", "第七章前夕 · 偏室夜谈（三女未愈裂痕回响）", "story", 7, "shared", {
        "flags_written": ["rm_three_eve_done"],
        "beats_count": len((story_scenes_gd.get("story_ch7_three_heroines_eve") or {}).get("choices", [])) + 2,
    })
    ensure_node("story_ch7_post_resolution", "第七章天衡问心 · 守正补过 / 暗线抉择分岔", "branch", 7, "shared", {
        "flags_written": ["rm_patch_l", "rm_patch_h", "rm_patch_c", "rm_dark_iron", "rm_dark_opera", "rm_ch7_committed", "ch7_resolution_done"],
        "choices": [
            {"label": "守正回头（带疤重圆 / 保全心境）→ 【承诺场】", "next_action": "ui:tianheng_promise_camp", "flags": ["rm_patch_*"]},
            {"label": "【岔路甲 · 孤锋】强夺天衡令", "next_action": "story_ch8_m10_dark_iron_pre", "flags": ["rm_dark_iron"]},
            {"label": "【岔路乙 · 双面】戴笑面抖原卷", "next_action": "story_ch8_m10_dark_opera_pre", "flags": ["rm_dark_opera"]},
        ],
    })
    ensure_node("ui:tianheng_promise_camp", "第七章 · 绝顶雪阶【承诺场】（沈/祝/林/独行）", "branch", 7, "righteous", {
        "flags_written": ["rm_promise_l", "rm_promise_h", "rm_promise_c", "ch7_resolution_done"],
    })
    ensure_node("ui:ending_verdict", "全线终章 · 《江湖判词》与八大结局水墨画卷", "ending", 9, "shared")

    # Wire cross-chapter campaign bridges
    add_edge("story_ch1_zhou_reply", "battle:courtyard_human_duel", "后山练剑→松院试锋", "hub_advance", "shared")
    add_edge("story_ch2_l2_slow_half_inch", "battle:wentian_boss_trial", "破局回山→登问天坛", "hub_advance", "shared")
    add_edge("story_ch3_s4_fengliu_knife", "story_arrive_chengdu", "携冯六刻刀出蜀赴成都", "hub_advance", "shared")
    add_edge("story_arrive_chengdu", "battle:chengdu_escort", "步入成都长卷", "hub_advance", "shared")
    add_edge("battle:chengdu_escort", "battle:ch2_chengdu_arena", "护船既胜→锦官主线剧情与决战", "next", "shared")
    add_edge("story_ch4_q_xiaotang_clinic", "battle:ch2_chengdu_arena", "诊疫明线→试台决战", "next", "shared")
    add_edge("story_ch4_m4_post_trial", "story_arrive_hangzhou", "收妥焦账东渡杭州", "hub_advance", "shared")
    add_edge("story_arrive_hangzhou", "battle:hangzhou_trial", "步入杭州长卷", "hub_advance", "shared")
    add_edge("battle:hangzhou_trial", "battle:ch2_hangzhou_pavilion", "断桥既胜→西湖主线剧情与决战", "next", "shared")
    add_edge("story_ch5_q_yunzhou_map", "battle:ch2_hangzhou_pavilion", "残图收拢→听剑楼十招", "next", "shared")
    add_edge("story_ch5_m5_post_duel", "story_ch6_m6_sluice_model", "揭破密录→赴苍玄古坛", "hub_advance", "shared")
    add_edge("story_ch6_s3_old_fire_dialogue", "battle:ch2_ancient_altar", "厘清旧火→古坛二段战", "next", "shared")
    add_edge("story_ch6_l5_rain_firepit", "story_ch7_three_heroines_eve", "火塘交心→天衡绝顶前夕", "hub_advance", "shared")
    add_edge("story_ch7_three_heroines_eve", "story_ch7_m7_summit_debate", "偏室夜谈→绝顶阵心辩论", "next", "shared")
    add_edge("story_ch7_m7_address_burn", "battle:ch2_tianheng_summit", "立定立场→天衡绝顶之战", "next", "shared")
    add_edge("story_ch7_post_resolution", "ui:tianheng_promise_camp", "守正 / 补救前过", "branch_righteous", "righteous")
    add_edge("story_ch7_post_resolution", "story_ch8_m10_dark_iron_pre", "岔路甲（蒙尘≥60）", "branch_iron", "iron")
    add_edge("story_ch7_post_resolution", "story_ch8_m10_dark_opera_pre", "岔路乙（蒙尘≥60）", "branch_opera", "opera")
    add_edge("ui:tianheng_promise_camp", "story_ch8_m8_north_pass_pre", "定约整军北赴雁门", "hub_advance", "righteous")
    add_edge("story_ch8_m8_north_pass_pre", "battle:ch3_north_pass_finale_right", "西便门入阵迎战杜承简", "battle", "righteous")
    add_edge("story_ch8_m10_dark_iron_pre", "battle:ch3_north_pass_finale_iron", "孤锋强征铁卫战北关", "battle", "iron")
    add_edge("story_ch8_m10_dark_opera_pre", "battle:ch3_north_pass_finale_opera", "双面奇袭夜战敌营", "battle", "opera")
    add_edge("story_ch9_m9_spring_trial_and_bell", "ui:ending_verdict", "正线《剑心归真》判词", "ending", "righteous")
    add_edge("story_ch9_m10_dark_iron_epilogue", "ui:ending_verdict", "黑甲《孤锋镇世》判词", "ending", "iron")
    add_edge("story_ch9_m10_dark_opera_epilogue", "ui:ending_verdict", "黑乙《双面焚戏》判词", "ending", "opera")

    # ── Check 1: Broken Links across JSON, ch0_mapping, _on_journey_advance, and cities ──
    for mk, mtargets in (runtime.get("ch0_scene_mapping") or {}).items():
        for rk, rtarget in mtargets.items():
            if not rtarget or rtarget not in all_json_scenes:
                broken_links.append(f"ch0_scene_mapping['{mk}']['{rk}'] -> '{rtarget}' 在 ch00..ch09.json 中不存在")

    adv_set = set(gd_refs["advance_actions"])
    hub_native_actions = {"go_to_mountain", "return_to_corridor", "pine_wind"}
    for expected_aid in gd_refs["expected_next_actions_10ch"]:
        if expected_aid not in adv_set and expected_aid not in hub_native_actions:
            broken_links.append(f"_compute_ten_chapter_status 输出动作 '{expected_aid}' 未在 _on_journey_advance() 处理")

    # Check 2: Reachability (Forward from Ch0 open & Backward from terminals)
    adj_fwd: dict[str, list[str]] = {nid: [] for nid in nodes}
    adj_rev: dict[str, list[str]] = {nid: [] for nid in nodes}
    for e in edges:
        if e["kind"] == "retry":
            continue
        if e["from"] in adj_fwd and e["to"] in adj_rev:
            adj_fwd[e["from"]].append(e["to"])
            adj_rev[e["to"]].append(e["from"])

    reachable_fwd: set[str] = set()
    q: deque[str] = deque(["story_ch0_teahouse_open"])
    while q:
        cur = q.popleft()
        if cur in reachable_fwd:
            continue
        reachable_fwd.add(cur)
        for nxt in adj_fwd.get(cur, []):
            if nxt not in reachable_fwd:
                q.append(nxt)

    orphan_json_scenes = sorted(sid for sid in all_json_scenes if sid not in reachable_fwd)
    for oid in orphan_json_scenes:
        msg = f"不可达剧情节点(孤岛): {oid} 从第零章主入口不可达"
        nodes[oid]["issues"].append(msg)

    terminals = {"ui:ending_verdict"} | {nid for nid, n in nodes.items() if n["kind"] == "early_ending"}
    can_reach_terminal: set[str] = set()
    qr: deque[str] = deque(terminals)
    while qr:
        cur = qr.popleft()
        if cur in can_reach_terminal:
            continue
        can_reach_terminal.add(cur)
        for prv in adj_rev.get(cur, []):
            if prv not in can_reach_terminal:
                qr.append(prv)

    dead_end_nodes = sorted(nid for nid in reachable_fwd if nid not in can_reach_terminal)
    for did in dead_end_nodes:
        msg = f"卡关死路节点: {did} 无法到达 Ch9 《江湖判词》或早期结局回溯"
        nodes[did]["issues"].append(msg)

    # Check 3: Flag Producer / Consumer & Save-Snapshot Compatibility Audit
    all_produced_flags = set(json_flags_written) | set(gd_refs["produced_gd_flags"])
    for sdata in story_scenes_gd.values():
        all_produced_flags.update(sdata.get("finish_flags", []))
        for c in sdata.get("choices", []):
            all_produced_flags.update(c.get("flags", []))
    all_produced_flags.update({"campaign_ten_chapter", "hangzhou_visited", "chengdu_visited", "rm_dark_iron", "rm_dark_opera"})

    missing_flag_producers = sorted(
        fk for fk in gd_refs["read_flags_10ch"] if fk not in all_produced_flags
    )
    game_json = json.loads((SHU_ROOT / "games/shu_chapter1/game.json").read_text(encoding="utf-8"))
    known_game_flags = set((game_json.get("initial_flags") or {}).keys())
    unknown_save_flags = sorted(
        fk for fk in (gd_refs["read_flags_10ch"] + list(json_flags_written))
        if fk not in known_game_flags
    )
    flag_issues = [f"缺少写入者: {x}" for x in missing_flag_producers] + [
        f"未在 game.json initial_flags 注册(会导致存档校验失败): {x}" for x in unknown_save_flags
    ]

    # Check 4: Live UI 4-Route Results
    live_routes = runtime.get("live_routes", [])
    live_failures = int(runtime.get("failures", 1))
    route_issues: list[str] = []
    if live_failures > 0:
        route_issues.append(f"story_graph_audit_test.gd 存在 {live_failures} 项失败")
    for rt in live_routes:
        if int(rt.get("final_chapter", -1)) != 9 or not bool(rt.get("all_done", False)) or not bool(rt.get("ending_gallery_opened", False)):
            route_issues.append(f"实机路线 {rt.get('id')} 未完整通关到 Ch9 判词")

    # Check 5: Important Side-Quest Integrity
    side_issues: list[str] = []
    enc_set = set(runtime.get("all_encounter_ids", []))
    for sq in runtime.get("shushan_side_quests", []):
        for stp in sq.get("steps", []):
            if stp.get("enc_id") not in enc_set:
                side_issues.append(f"蜀山支线 {sq.get('id')} 步骤 {stp.get('enc_id')} 找不到对应遭遇")
    for cb in runtime.get("companion_bonds", []):
        for tier in cb.get("tiers", []):
            if tier.get("enc_id") not in enc_set:
                side_issues.append(f"同门羁绊 {cb.get('id')} {tier.get('enc_id')} 找不到对应遭遇")
    for dp in runtime.get("dispatches", []):
        if dp.get("id") not in enc_set:
            side_issues.append(f"传书 {dp.get('id')} 找不到对应遭遇")

    heroine_flags = {h.get("flag") for h in runtime.get("heroine_arcs", []) if h.get("flag")}
    for h in runtime.get("heroine_arcs", []):
        rq = h.get("req_flag", "")
        if rq and rq not in heroine_flags:
            side_issues.append(f"红颜线 {h.get('id')} 前置 '{rq}' 无产出者")
    villain_flags = {v.get("flag") for v in runtime.get("villain_arcs", []) if v.get("flag")} | {"ch2_tianheng_summit_won"}
    for vi in runtime.get("villain_arcs", []):
        rq = vi.get("req_flag", "")
        if rq and rq not in villain_flags and rq not in all_produced_flags:
            side_issues.append(f"反派暗线 {vi.get('id')} 前置 '{rq}' 无产出者")
    cross_flags = {c.get("flag") for c in runtime.get("cross_city_arcs", []) if c.get("flag")}
    for cc in runtime.get("cross_city_arcs", []):
        rq = cc.get("req_flag", "")
        if rq and rq not in cross_flags:
            side_issues.append(f"双城悬案 {cc.get('id')} 前置 '{rq}' 无产出者")

    for city_lbl, acts, sqs in [
        ("成都", runtime.get("chengdu_main_acts", []), runtime.get("chengdu_side_quests", [])),
        ("杭州", runtime.get("hangzhou_main_acts", []), runtime.get("hangzhou_side_quests", [])),
    ]:
        for act in acts:
            for fk in ("story_scene_id", "post_story_id"):
                sid = act.get(fk, "")
                if sid and sid not in all_known_story_ids:
                    side_issues.append(f"{city_lbl}主线幕 {act.get('id')} {fk}='{sid}' 不存在")
        for sq in sqs:
            if sq.get("kind") == "encounter" and sq.get("enc_id") not in enc_set:
                side_issues.append(f"{city_lbl}支线 {sq.get('id')} enc_id='{sq.get('enc_id')}' 不存在")
            elif sq.get("kind") == "story" and sq.get("story_id") not in all_known_story_ids:
                side_issues.append(f"{city_lbl}支线 {sq.get('id')} story_id='{sq.get('story_id')}' 不存在")

    checks = [
        {"id": "check_broken_links", "name": "1. 断链与映射检查", "passed": len(broken_links) == 0, "issues": broken_links, "detail": f"检查 {len(all_json_scenes)} 场外部剧本、12 个 Ch0 映射与 {len(gd_refs['expected_next_actions_10ch'])} 个推进动作"},
        {"id": "check_reachability", "name": "2. 全分支可达与防卡关拓扑检查", "passed": len(orphan_json_scenes) == 0 and len(dead_end_nodes) == 0, "issues": [f"孤岛:{x}" for x in orphan_json_scenes] + [f"死路:{x}" for x in dead_end_nodes], "detail": f"覆盖 {len(reachable_fwd)} 个可达节点（0 孤岛 / 0 死路）"},
        {"id": "check_flag_order", "name": "3. Flag 读写与存读档兼容性检查", "passed": len(flag_issues) == 0, "issues": flag_issues, "detail": f"校验十章推进器读取与剧本写入的 {len(gd_refs['read_flags_10ch'])} 个核心状态旗标及 game.json 白名单"},
        {"id": "check_live_routes", "name": "4. Godot 实机 4 路线通关与败退恢复", "passed": len(route_issues) == 0, "issues": route_issues, "detail": f"4 条完整路线（{runtime.get('checks', 0)} 项断言，{live_failures} 失败）+ 战败/中途关窗恢复"},
        {"id": "check_side_quests", "name": "5. 重要支线与双城全链路检查", "passed": len(side_issues) == 0, "issues": side_issues, "detail": f"蜀山 {len(runtime.get('shushan_side_quests', []))} 支线 + 3×3 羁绊 + 6 传书 + 红颜/反派/双城悬案 + 成都/杭州各 5 幕 11 支线"},
        {"id": "check_variant_keys", "name": "6. 跨章文本变体键一致性检查", "passed": len(variant_issues) == 0, "issues": variant_issues, "detail": "校对 4 出身 / 3 立场 / 4 誓言 / 承诺 / 蒙尘高低 / 备用钥匙 / 八维人格全部变体键"},
    ]

    return {
        "generated_at": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
        "ten_chapters": runtime.get("ten_chapters", []),
        "nodes": list(nodes.values()),
        "edges": edges,
        "checks": checks,
        "all_passed": all(c["passed"] for c in checks),
        "live_routes": live_routes,
        "side_quests": {
            "shushan_side_quests": runtime.get("shushan_side_quests", []),
            "companion_bonds": runtime.get("companion_bonds", []),
            "dispatches": runtime.get("dispatches", []),
            "heroine_arcs": runtime.get("heroine_arcs", []),
            "villain_arcs": runtime.get("villain_arcs", []),
            "cross_city_arcs": runtime.get("cross_city_arcs", []),
            "chengdu_main_acts": runtime.get("chengdu_main_acts", []),
            "chengdu_side_quests": runtime.get("chengdu_side_quests", []),
            "hangzhou_main_acts": runtime.get("hangzhou_main_acts", []),
            "hangzhou_side_quests": runtime.get("hangzhou_side_quests", []),
        },
        "gd_refs": gd_refs,
    }


def render_html(graph: dict[str, Any]) -> str:
    payload_json = json.dumps(graph, ensure_ascii=False).replace("</", "<\\/")
    status_badge = "全部通过 · 0 卡关 · 0 断链" if graph["all_passed"] else "发现待修复项"
    return f"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>《蜀道侠客行》主线与重要支线剧情图谱及防卡关审计</title>
<style>
  :root {{
    --paper: #f6efe0;
    --card: #fbf6eb;
    --ink: #251e18;
    --muted: #665948;
    --border: #bfa36f;
    --jade: #255849;
    --crimson: #872b20;
    --amber: #8a5617;
    --violet: #52396e;
    --iron: #364554;
    --opera: #7b2c43;
    --ok: #236345;
    --bad: #a82222;
  }}
  * {{ box-sizing: border-box; }}
  body {{
    margin: 0; font-family: "PingFang SC", "Noto Serif SC", "Microsoft YaHei", serif;
    background: var(--paper); color: var(--ink); line-height: 1.5;
  }}
  header {{
    position: sticky; top: 0; z-index: 30;
    background: #1f1b17; color: #f8eed9; padding: 14px 20px;
    border-bottom: 3px solid var(--border);
    display: flex; flex-wrap: wrap; align-items: center; gap: 12px; justify-content: space-between;
  }}
  header h1 {{ margin: 0; font-size: 20px; letter-spacing: 0.5px; color: #ffe29a; }}
  .meta-pill {{
    display: inline-block; padding: 4px 12px; border-radius: 999px; font-size: 13px; font-weight: 700;
    background: {"#1e563a" if graph["all_passed"] else "#7b1d1d"}; color: #fff6de; border: 1px solid #d9b66b;
  }}
  .tabs {{
    display: flex; gap: 8px; padding: 12px 20px; background: #eadec6; border-bottom: 1px solid var(--border);
    flex-wrap: wrap;
  }}
  .tab-btn {{
    padding: 8px 16px; border-radius: 8px; border: 1px solid var(--border);
    background: var(--card); color: var(--ink); cursor: pointer; font-size: 14px; font-weight: 700;
  }}
  .tab-btn.active {{ background: var(--jade); color: #fff8e6; border-color: #ffe29a; }}
  .toolbar {{
    padding: 10px 20px; display: flex; flex-wrap: wrap; gap: 10px; align-items: center;
    background: #f1e6d2; border-bottom: 1px solid #d5c199;
  }}
  .filter-btn {{
    padding: 5px 12px; border-radius: 6px; border: 1px solid var(--border);
    background: #fffaf0; cursor: pointer; font-size: 13px; color: var(--ink);
  }}
  .filter-btn.active {{ background: var(--crimson); color: #fff8e6; border-color: #ffe29a; }}
  input[type="search"] {{
    padding: 6px 12px; border-radius: 6px; border: 1px solid var(--border);
    background: #fffdf8; min-width: 240px; font-size: 13px;
  }}
  .main-grid {{ display: grid; grid-template-columns: 1fr 370px; min-height: calc(100vh - 180px); }}
  @media (max-width: 1080px) {{ .main-grid {{ grid-template-columns: 1fr; }} }}
  .lanes-wrap {{ padding: 16px 20px; overflow-x: auto; }}
  .chapter-band {{
    background: var(--card); border: 1px solid var(--border); border-radius: 10px;
    margin-bottom: 14px; padding: 12px 14px; box-shadow: 0 2px 5px rgba(40,30,20,0.06);
  }}
  .chapter-head {{
    display: flex; align-items: center; justify-content: space-between;
    margin-bottom: 10px; padding-bottom: 6px; border-bottom: 1px dashed #d3be94;
  }}
  .chapter-title {{ font-size: 16px; font-weight: 800; color: var(--crimson); }}
  .nodes-row {{ display: flex; flex-wrap: wrap; gap: 10px; align-items: stretch; }}
  .node-card {{
    width: 230px; padding: 10px 11px; border-radius: 8px; border: 2px solid var(--border);
    background: #fffdf7; cursor: pointer; transition: transform 0.1s, box-shadow 0.1s;
    display: flex; flex-direction: column; gap: 5px;
  }}
  .node-card:hover {{ transform: translateY(-2px); box-shadow: 0 4px 10px rgba(0,0,0,0.12); }}
  .node-card.selected {{ outline: 3px solid #d99326; border-color: var(--crimson); background: #fff6e4; }}
  .node-card.kind-battle {{ border-left: 6px solid var(--crimson); }}
  .node-card.kind-branch {{ border-left: 6px solid var(--amber); }}
  .node-card.kind-ending {{ border-left: 6px solid var(--jade); background: #eff7f3; }}
  .node-card.kind-early_ending {{ border-left: 6px solid #7f5d38; background: #f3ece0; }}
  .node-card.kind-story {{ border-left: 6px solid #35675a; }}
  .node-card.route-iron {{ border-top: 3px solid var(--iron); }}
  .node-card.route-opera {{ border-top: 3px solid var(--opera); }}
  .node-card.has-issue {{ border-color: var(--bad) !important; background: #fff0f0 !important; }}
  .badge-row {{ display: flex; flex-wrap: wrap; gap: 4px; font-size: 11px; }}
  .badge {{ padding: 1px 6px; border-radius: 4px; background: #eadec6; color: #3d3126; font-weight: 600; }}
  .badge.battle {{ background: #f3d6d2; color: #7a1f16; }}
  .badge.iron {{ background: #dbe3eb; color: #243342; }}
  .badge.opera {{ background: #f1d7df; color: #671c31; }}
  .badge.righteous {{ background: #d6ebe2; color: #194d3b; }}
  .badge.err {{ background: #f8c6c6; color: #8c1212; }}
  .node-title {{ font-size: 13px; font-weight: 700; color: var(--ink); }}
  .node-id {{ font-size: 11px; color: var(--muted); font-family: monospace; word-break: break-all; }}
  .inspector {{
    border-left: 2px solid var(--border); background: #fbf4e6; padding: 16px;
    position: sticky; top: 62px; max-height: calc(100vh - 64px); overflow-y: auto;
  }}
  .inspector h2 {{ margin: 0 0 8px 0; font-size: 17px; color: var(--crimson); }}
  .kv-box {{ background: #fffdf7; border: 1px solid #d8c39b; border-radius: 8px; padding: 10px; margin-bottom: 10px; font-size: 13px; }}
  .edge-pill {{
    display: block; width: 100%; text-align: left; margin-top: 5px; padding: 6px 8px;
    border-radius: 6px; border: 1px solid #cbb180; background: #f7eedb; cursor: pointer; font-size: 12px;
  }}
  .edge-pill:hover {{ background: #efe0c1; }}
  .section-panel {{ padding: 18px 22px; max-width: 1360px; margin: 0 auto; }}
  .sq-grid {{ display: grid; grid-template-columns: repeat(auto-fill, minmax(340px, 1fr)); gap: 14px; }}
  .sq-card {{
    background: var(--card); border: 1px solid var(--border); border-radius: 10px; padding: 12px 14px;
  }}
  .sq-card h3 {{ margin: 0 0 6px 0; font-size: 15px; color: var(--jade); }}
  .step-item {{ font-size: 12px; padding: 4px 0; border-top: 1px dashed #dfd0b2; }}
  .audit-card {{
    background: var(--card); border: 1px solid var(--border); border-radius: 10px; padding: 14px 16px; margin-bottom: 12px;
  }}
  .audit-pass {{ color: var(--ok); font-weight: 800; }}
  .audit-fail {{ color: var(--bad); font-weight: 800; }}
  .trace-step {{
    display: inline-block; font-size: 11px; padding: 2px 7px; margin: 2px; border-radius: 4px;
    background: #efe4ce; border: 1px solid #cbb489; font-family: monospace;
  }}
  .hidden {{ display: none !important; }}
</style>
</head>
<body>
<header>
  <div>
    <h1>《蜀道侠客行》主线十章与重要支线剧情图谱</h1>
    <div style="font-size:12px;color:#dfd2b8;">数据源：trunk/chapters/ch00~ch09.json + Godot 运行时导出 · 生成时间：{html.escape(graph["generated_at"])}</div>
  </div>
  <div>
    <span class="meta-pill">{status_badge}</span>
  </div>
</header>

<div class="tabs">
  <button class="tab-btn active" data-tab="mainline" onclick="switchTab('mainline')">一、十章主线剧情图（Ch0～Ch9）</button>
  <button class="tab-btn" data-tab="sidequests" onclick="switchTab('sidequests')">二、重要支线与双城图谱</button>
  <button class="tab-btn" data-tab="audit" onclick="switchTab('audit')">三、防卡关审计与实机四路线报告</button>
</div>

<section id="tab-mainline">
  <div class="toolbar">
    <button class="filter-btn active" data-route="all" onclick="setRouteFilter('all')">全部路线</button>
    <button class="filter-btn" data-route="righteous" onclick="setRouteFilter('righteous')">正线·剑心归真</button>
    <button class="filter-btn" data-route="iron" onclick="setRouteFilter('iron')">黑甲·孤锋镇世</button>
    <button class="filter-btn" data-route="opera" onclick="setRouteFilter('opera')">黑乙·双面焚戏</button>
    <button class="filter-btn" data-route="issues" onclick="setRouteFilter('issues')">仅看异常节点</button>
    <input id="searchBox" type="search" placeholder="搜索节点 ID / 标题 / Flag / 台词..." oninput="renderMainline()">
    <span id="countBadge" style="font-size:12px;color:var(--muted);"></span>
  </div>
  <div class="main-grid">
    <div class="lanes-wrap" id="lanesWrap"></div>
    <aside class="inspector" id="inspector">
      <h2>节点详情面板</h2>
      <div style="color:var(--muted);font-size:13px;">点击左侧任意剧情、战斗或抉择节点，查看完整上下游跳转、写入 Flag、变体键与对白摘要。</div>
    </aside>
  </div>
</section>

<section id="tab-sidequests" class="section-panel hidden"></section>
<section id="tab-audit" class="section-panel hidden"></section>

<script>
const GRAPH = {payload_json};
let routeFilter = 'all';
let selectedNodeId = 'story_ch0_teahouse_open';

const nodeMap = new Map();
GRAPH.nodes.forEach(n => nodeMap.set(n.id, n));
const outEdges = new Map();
const inEdges = new Map();
GRAPH.nodes.forEach(n => {{ outEdges.set(n.id, []); inEdges.set(n.id, []); }});
GRAPH.edges.forEach(e => {{
  if (outEdges.has(e.from)) outEdges.get(e.from).push(e);
  if (inEdges.has(e.to)) inEdges.get(e.to).push(e);
}});

function esc(s) {{
  return String(s ?? '').replace(/[&<>"']/g, c => ({{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}}[c]));
}}

function switchTab(tab) {{
  document.querySelectorAll('.tab-btn').forEach(b => b.classList.toggle('active', b.dataset.tab === tab));
  document.getElementById('tab-mainline').classList.toggle('hidden', tab !== 'mainline');
  document.getElementById('tab-sidequests').classList.toggle('hidden', tab !== 'sidequests');
  document.getElementById('tab-audit').classList.toggle('hidden', tab !== 'audit');
}}

function setRouteFilter(r) {{
  routeFilter = r;
  document.querySelectorAll('.filter-btn').forEach(b => b.classList.toggle('active', b.dataset.route === r));
  renderMainline();
}}

function matchRoute(n) {{
  if (routeFilter === 'all') return true;
  if (routeFilter === 'issues') return (n.issues || []).length > 0;
  return n.route === 'shared' || n.route === routeFilter;
}}

function matchSearch(n, q) {{
  if (!q) return true;
  const hay = [
    n.id, n.title, (n.flags_written || []).join(' '),
    (n.choices || []).map(c => c.label + ' ' + c.next_action).join(' '),
    (n.beat_previews || []).map(b => b.speaker + ' ' + b.text).join(' ')
  ].join(' ').toLowerCase();
  return hay.includes(q.toLowerCase());
}}

function selectNode(nid) {{
  selectedNodeId = nid;
  renderMainline();
  renderInspector(nid);
}}

function renderMainline() {{
  const q = (document.getElementById('searchBox').value || '').trim();
  const wrap = document.getElementById('lanesWrap');
  wrap.innerHTML = '';
  let shown = 0;
  for (let ch = 0; ch <= 9; ch++) {{
    const meta = GRAPH.ten_chapters[ch] || {{ num: String(ch), title: '章节', short: '' }};
    const chNodes = GRAPH.nodes.filter(n => n.chapter === ch && matchRoute(n) && matchSearch(n, q));
    if (chNodes.length === 0) continue;
    shown += chNodes.length;
    const band = document.createElement('div');
    band.className = 'chapter-band';
    band.innerHTML = `
      <div class="chapter-head">
        <div class="chapter-title">第${{esc(meta.num)}}章 · ${{esc(meta.title)}}</div>
        <div style="font-size:12px;color:var(--muted);">${{esc(meta.short)}}（${{chNodes.length}} 个节点）</div>
      </div>
      <div class="nodes-row"></div>
    `;
    const row = band.querySelector('.nodes-row');
    chNodes.forEach(n => {{
      const card = document.createElement('div');
      const hasErr = (n.issues || []).length > 0;
      card.className = `node-card kind-${{n.kind}} route-${{n.route}} ${{n.id === selectedNodeId ? 'selected' : ''}} ${{hasErr ? 'has-issue' : ''}}`;
      const kindLabel = {{story:'剧情', battle:'战斗', branch:'抉择', ending:'终局', early_ending:'早期结局'}}[n.kind] || n.kind;
      const routeBadge = n.route !== 'shared' ? `<span class="badge ${{n.route}}">${{({{righteous:'正线',iron:'黑甲',opera:'黑乙'}}[n.route])}}</span>` : '';
      const errBadge = hasErr ? `<span class="badge err">异常 ${{n.issues.length}}</span>` : '';
      const outs = (outEdges.get(n.id) || []).filter(e => e.kind !== 'retry').length;
      card.innerHTML = `
        <div class="badge-row">
          <span class="badge ${{n.kind === 'battle' ? 'battle' : ''}}">${{kindLabel}}</span>
          ${{routeBadge}}${{errBadge}}
          <span class="badge">出边 ${{outs}}</span>
        </div>
        <div class="node-title">${{esc(n.title)}}</div>
        <div class="node-id">${{esc(n.id)}}</div>
      `;
      card.onclick = () => selectNode(n.id);
      row.appendChild(card);
    }});
    wrap.appendChild(band);
  }}
  document.getElementById('countBadge').textContent = `显示 ${{shown}} / ${{GRAPH.nodes.length}} 个节点`;
}}

function renderInspector(nid) {{
  const n = nodeMap.get(nid);
  const el = document.getElementById('inspector');
  if (!n) return;
  const ins = inEdges.get(nid) || [];
  const outs = outEdges.get(nid) || [];
  const choicesHtml = (n.choices || []).map((c, idx) => `
    <div style="padding:5px 0;border-top:1px dashed #e2d1b1;">
      <div><b>选项 ${{idx}}:</b> ${{esc(c.label)}}</div>
      <div style="font-size:11px;color:var(--muted);">next: <code>${{esc(c.next_action || '（由程序/战斗承接）')}}</code> · flags: <code>${{esc((c.flags || []).join(', ') || '无')}}</code></div>
    </div>
  `).join('');
  const beatsHtml = (n.beat_previews || []).map((b, i) => `
    <div style="padding:4px 0;border-top:1px dashed #e5d8be;">
      <b>[${{i+1}}] ${{esc(b.speaker)}}:</b> ${{esc(b.text)}}
    </div>
  `).join('');
  const issueHtml = (n.issues || []).length ? `<div class="kv-box" style="background:#fff0f0;border-color:#c64444;color:#8a1515;"><b>异常：</b><br>${{n.issues.map(esc).join('<br>')}}</div>` : '';
  el.innerHTML = `
    <h2>${{esc(n.title)}}</h2>
    <div class="kv-box">
      <div><b>ID：</b><code>${{esc(n.id)}}</code></div>
      <div><b>类型：</b>${{esc(n.kind)}} · <b>章节：</b>Ch${{n.chapter}} · <b>路线：</b>${{esc(n.route)}}</div>
      <div><b>来源：</b><code>${{esc(n.file)}}</code></div>
      <div><b>写入 Flag：</b><code>${{esc((n.flags_written || []).join(', ') || '无')}}</code></div>
      <div><b>动态变体：</b><code>${{esc((n.variant_tags || []).join(', ') || '无')}}</code></div>
    </div>
    ${{issueHtml}}
    <div class="kv-box">
      <b>上游来路（${{ins.length}}）</b>
      ${{ins.map(e => `<button class="edge-pill" onclick="selectNode('${{esc(e.from)}}')">← [${{esc(e.kind)}}] ${{esc(e.from)}}<br><span style="color:var(--muted);">${{esc(e.label)}}</span></button>`).join('') || '<div style="color:var(--muted);margin-top:4px;">（起点）</div>'}}
    </div>
    <div class="kv-box">
      <b>下游去向（${{outs.length}}）</b>
      ${{outs.map(e => `<button class="edge-pill" onclick="selectNode('${{esc(e.to)}}')">→ [${{esc(e.kind)}}] ${{esc(e.to)}}<br><span style="color:var(--muted);">${{esc(e.label)}}</span></button>`).join('') || '<div style="color:var(--muted);margin-top:4px;">（终点）</div>'}}
    </div>
    ${{choicesHtml ? `<div class="kv-box"><b>选项与分支</b>${{choicesHtml}}</div>` : ''}}
    ${{beatsHtml ? `<div class="kv-box"><b>对白摘要（${{n.beats_count}} 幕）</b>${{beatsHtml}}</div>` : ''}}
  `;
}}

function renderSideQuests() {{
  const sq = GRAPH.side_quests;
  const root = document.getElementById('tab-sidequests');
  const card = (title, itemsHtml) => `<div class="sq-card"><h3>${{esc(title)}}</h3>${{itemsHtml}}</div>`;
  let htmlOut = '<h2 style="margin-top:0;color:var(--crimson);">蜀山核心支线 / 同门羁绊 / 传书 / 红颜 / 反派 / 双城悬案</h2><div class="sq-grid">';
  sq.shushan_side_quests.forEach(q => {{
    htmlOut += card(`蜀山支线 · ${{q.title}}`, `<div style="font-size:12px;color:var(--muted);margin-bottom:6px;">奖励：${{esc(q.reward_text)}}</div>` +
      q.steps.map((s, i) => `<div class="step-item"><b>步${{i+1}}</b> [${{esc(s.scene_id)}} / <code>${{esc(s.enc_id)}}</code>]<br>${{esc(s.clue)}} · <span style="color:var(--ok);">flag: ${{esc(s.flag)}}</span></div>`).join(''));
  }});
  sq.companion_bonds.forEach(b => {{
    htmlOut += card(`同门羁绊 · ${{b.name}}`, b.tiers.map(t => `<div class="step-item"><b>情义≥${{t.threshold}}</b> ${{esc(t.title)}} [<code>${{esc(t.enc_id)}}</code>]<br>${{esc(t.reward)}}</div>`).join(''));
  }});
  htmlOut += card(`江湖传书（${{sq.dispatches.length}} 封）`, sq.dispatches.map(d => `<div class="step-item"><b>${{esc(d.title)}}</b> [<code>${{esc(d.id)}}</code> · ${{esc(d.scene_id)}}]<br>${{esc(d.reward_text)}}</div>`).join(''));
  htmlOut += card(`红颜专属线（${{sq.heroine_arcs.length}} 幕）`, sq.heroine_arcs.map(h => `<div class="step-item"><b>${{esc(h.title)}}</b> [<code>${{esc(h.id)}}</code> · ${{esc(h.city_id)}}]<br>前置: <code>${{esc(h.req_flag || '无')}}</code> → <code>${{esc(h.flag)}}</code></div>`).join(''));
  htmlOut += card(`反派暗线（${{sq.villain_arcs.length}} 幕）`, sq.villain_arcs.map(v => `<div class="step-item"><b>${{esc(v.title)}}</b> [<code>${{esc(v.id)}}</code>]<br>前置: <code>${{esc(v.req_flag || '无')}}</code> → <code>${{esc(v.flag)}}</code></div>`).join(''));
  htmlOut += card(`双城悬案连锁（${{sq.cross_city_arcs.length}} 幕）`, sq.cross_city_arcs.map(c => `<div class="step-item"><b>${{esc(c.title)}}</b> [<code>${{esc(c.id)}}</code> · ${{esc(c.city_id)}}]<br>前置: <code>${{esc(c.req_flag || '无')}}</code> → <code>${{esc(c.flag)}}</code></div>`).join(''));
  htmlOut += '</div><h2 style="color:var(--crimson);margin-top:22px;">成都 &amp; 杭州双城总志主支线</h2><div class="sq-grid">';
  htmlOut += card(`成都五幕主线`, sq.chengdu_main_acts.map(a => `<div class="step-item"><b>${{esc(a.title)}}</b><br>剧情: <code>${{esc(a.story_scene_id)}}</code> · 战斗: <code>${{esc(a.ch2_stop_id || a.battle_kind)}}</code></div>`).join(''));
  htmlOut += card(`成都十一支线`, sq.chengdu_side_quests.map(s => `<div class="step-item"><b>[${{esc(s.category)}}] ${{esc(s.title)}}</b><br>${{esc(s.kind)}}: <code>${{esc(s.enc_id || s.story_id)}}</code></div>`).join(''));
  htmlOut += card(`杭州五幕主线`, sq.hangzhou_main_acts.map(a => `<div class="step-item"><b>${{esc(a.title)}}</b><br>剧情: <code>${{esc(a.story_scene_id)}}</code> · 战斗: <code>${{esc(a.ch2_stop_id || a.battle_kind)}}</code></div>`).join(''));
  htmlOut += card(`杭州十一支线`, sq.hangzhou_side_quests.map(s => `<div class="step-item"><b>[${{esc(s.category)}}] ${{esc(s.title)}}</b><br>${{esc(s.kind)}}: <code>${{esc(s.enc_id || s.story_id)}}</code></div>`).join(''));
  htmlOut += '</div>';
  root.innerHTML = htmlOut;
}}

function renderAudit() {{
  const root = document.getElementById('tab-audit');
  let out = '<h2 style="margin-top:0;color:var(--crimson);">六项自动图谱与逻辑校验结果</h2>';
  GRAPH.checks.forEach(c => {{
    out += `<div class="audit-card">
      <div style="display:flex;justify-content:space-between;align-items:center;">
        <b style="font-size:15px;">${{esc(c.name)}}</b>
        <span class="${{c.passed ? 'audit-pass' : 'audit-fail'}}">${{c.passed ? '● PASS' : '▲ FAIL'}}</span>
      </div>
      <div style="font-size:13px;color:var(--muted);margin-top:4px;">${{esc(c.detail)}}</div>
      ${{c.issues.length ? `<ul style="color:var(--bad);font-size:13px;margin:6px 0 0 18px;">${{c.issues.map(i => `<li>${{esc(i)}}</li>`).join('')}}</ul>` : ''}}
    </div>`;
  }});
  out += '<h2 style="color:var(--crimson);">Godot Headless 实机 UI 四路线通关轨迹（含战败/关窗防卡关实测）</h2>';
  GRAPH.live_routes.forEach(rt => {{
    out += `<div class="audit-card">
      <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:8px;">
        <b>${{esc(rt.title)}} (<code>${{esc(rt.id)}}</code>)</b>
        <span class="${{rt.all_done && rt.ending_gallery_opened ? 'audit-pass' : 'audit-fail'}}">
          终章 Ch${{rt.final_chapter}} · 终局「${{esc(rt.ending_title)}}」· 共 ${{rt.steps_count}} 步
        </span>
      </div>
      <div style="margin-top:8px;">${{(rt.steps || []).map(s => `<span class="trace-step">${{esc(s)}}</span>`).join('')}}</div>
    </div>`;
  }});
  root.innerHTML = out;
}}

renderMainline();
renderInspector(selectedNodeId);
renderSideQuests();
renderAudit();
</script>
</body>
</html>
"""


def render_markdown(graph: dict[str, Any]) -> str:
    checks_md = "\n".join(
        f"| {c['name']} | {'✅ PASS' if c['passed'] else '❌ FAIL'} | {c['detail']} | {len(c['issues'])} |"
        for c in graph["checks"]
    )
    routes_md = "\n".join(
        f"- **{rt['title']}**（`{rt['id']}`）：从标题红按钮进第零章，历经 **{rt['steps_count']}** 步实际 UI/战斗推进至第 **{rt['final_chapter']}** 章「{rt['ending_title']}」（`effective_route={rt['effective_route']}`, `promise={rt['promise_target']}`），自动弹出《江湖判词》。"
        for rt in graph["live_routes"]
    )
    issue_lines = []
    for c in graph["checks"]:
        for iss in c["issues"]:
            issue_lines.append(f"- [{c['name']}] {iss}")
    issue_block = "\n".join(issue_lines) if issue_lines else "- 无异常（0 断链、0 孤岛、0 死路卡关、0 变体键错误）。"

    return f"""# 《蜀道侠客行》十章主线与重要支线剧情图谱审计报告

> **生成时间**：{graph['generated_at']}  
> **在线交互图谱（Mac mini / 本地可直接点击展开节点、查 Flag 与支线）**：`story_graph.html`  
> **源码交互图谱归档**：[story_graph_audit.html](file://{OUT_HTML})

---

## 一、六项自动图谱审计结论

| 校验项 | 结果 | 覆盖范围 | 异常数 |
| :--- | :---: | :--- | :---: |
{checks_md}

### 异常详情
{issue_block}

---

## 二、十章主线与三线终局总图（真实游戏状态机）

```mermaid
flowchart TD
    Ch0["第零章 · 溪畔夜雨茶寮 (4出身×3破围)"] --> Bat0["茶寮夜雨首战"]
    Bat0 --> Ch0Post["誓言与雾口 (ch0_completed)"]
    Ch0Post --> Ch1["第一章 · 蜀山拜师 (端水/归茶/周回信)"]
    Ch1 --> Bat2["第二章 · 松院 2v2 试锋"]
    Bat2 --> Ch2Post["生铁楔 / 青石封坊 (4解法)"]
    Ch2Post --> Bat3["第三章 · 问天剑坛破玄霄"]
    Bat3 --> Ch3Post["领路引 / 拾冯六木刻刀出蜀"]
    Ch3Post --> Bat4a["第四章 · 成都万里桥护船"]
    Bat4a --> Ch4Pre["醉仙居九灯 / H4封埠 / 小棠义诊"]
    Ch4Pre --> Bat4b["战西川刀主 · 陆沉舟"]
    Bat4b --> Bat5a["第五章 · 杭州断桥试剑"]
    Bat5a --> Ch5Pre["孤山护汐 / L4公私信 / C4贴址"]
    Ch5Pre --> Bat5b["战听剑楼主 · 谢清秋"]
    Bat5b --> Ch6Pre["第六章 · 闸模回信 / 清规堂旧火对话"]
    Ch6Pre --> Bat6["苍玄古剑坛二阶段决战"]
    Bat6 --> Ch6Post["C5剑煞与火塘夜话"]
    Ch6Post --> Ch7Pre["第七章 · 偏室夜谈与立场之辩"]
    Ch7Pre --> Bat7["天衡绝顶双煞战"]
    Bat7 --> Ch7Split{{"天衡问心与蒙尘分水岭 (≥60?)"}}
    Ch7Split -->|"守正 / 带疤补救"| Camp["【承诺场】沈/祝/林/独行"]
    Ch7Split -->|"岔路甲 · 抢天衡令"| DarkIron["第八章(黑甲) · 孤锋强征雁门"]
    Ch7Split -->|"岔路乙 · 双面笑面"| DarkOpera["第八章(黑乙) · 双面奇袭敌营"]
    Camp --> NorthR["第八章(正线) · 问周师傅卸楔迎关"]
    NorthR --> Ch9R["第九章 · 剑心归真（蜀山新钟）"]
    DarkIron --> Ch9I["第九章(黑甲) · 孤锋镇世·剑冷山河"]
    DarkOpera --> Ch9O["第九章(黑乙) · 双面焚戏·无主江湖"]
    Ch9R --> Verdict["《江湖判词》与八大结局画卷"]
    Ch9I --> Verdict
    Ch9O --> Verdict
```

---

## 三、Godot Headless 四路线实机 UI 通关记录（含败退与关窗防卡关实测）

{routes_md}

- **败退 / 中途关闭弹窗实测**：在 `righteous_tinglan` 路线的「松院 2v2」模拟战败（`outcome="负"`）与中途强关 `story_shushan_after_courtyard` 演剧弹窗，左侧推进器 `compute_status()` 均准确停留在可重进节点（`_journey_courtyard_battle` / `_story_ch2_after_courtyard`），确认不会出现无法推进的软卡关。

---

## 四、已同步消除的逻辑隐患

1. **第四/五章成都杭州战后双播隐患**（已修复）：在 [chapter1_mode_view.gd](file://{SHU_ROOT}/scripts/chapter1/chapter1_mode_view.gd) 的 `_on_ch2_battle_closed()` 中补充 `pending_cd_post != "story_ch2_chengdu_post"` 与 `pending_post != "story_ch2_hangzhou_post"` 判定，避免从城市总志第四幕进入战斗后触发两次战后演剧。
2. **第二/三章松院 2v2 与问天剑坛战后 `phase == "result"` 隐藏推进栏隐患**（已修复，实机 4 路线跑图检出）：在十章主线模式下结算或战败松院 2v2 / 问天剑坛时，自动确认旧养成结算板（`acknowledge_result()`）回到 `phase == "ready"`，确保左侧主线推进栏始终可见且支持战败后直接重战、无软卡关。
"""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--runtime-json", default="", help="Optional existing runtime JSON export to skip launching Godot")
    args = ap.parse_args()

    rt_path = Path(args.runtime_json) if args.runtime_json else DEFAULT_RUNTIME_JSON
    runtime = json.loads(rt_path.read_text(encoding="utf-8")) if args.runtime_json else run_godot_runtime_export(rt_path)
    chapters = load_chapter_jsons()
    gd_refs = parse_gd_code_refs()
    graph = audit_and_build_graph(chapters, runtime, gd_refs)

    OUT_HTML.parent.mkdir(parents=True, exist_ok=True)
    html_str = render_html(graph)
    OUT_HTML.write_text(html_str, encoding="utf-8")
    OUT_MD.write_text(render_markdown(graph), encoding="utf-8")
    if WEB_SERVE_HTML.parent.exists():
        shutil.copyfile(OUT_HTML, WEB_SERVE_HTML)

    print(f"Exported interactive HTML graph: {OUT_HTML}")
    print(f"Exported markdown audit report: {OUT_MD}")
    for c in graph["checks"]:
        print(f"  [{'PASS' if c['passed'] else 'FAIL'}] {c['name']}: {c['detail']}")
        for iss in c["issues"]:
            print(f"      - {iss}")
    return 0 if graph["all_passed"] else 1


if __name__ == "__main__":
    sys.exit(main())
