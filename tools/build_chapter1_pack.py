#!/usr/bin/env python3
"""Build the clean, flattened Shu Chapter 1 content pack (games/shu_chapter1/).

Flattens the 6-layer shu_partner_opening base_manifest chain into one self-contained
pack and integrates:
  - M1: Single flat Chapter 1 pack + courtyard human skirmish hooks
  - M2: Mountain Gate Courtyard scene + complete 《两盏茶》 (stages A-I + ending)
  - M3: Uncle Yu Guantao, Tang Xiaotang, Gu Yunzhou, Ferry Ledger second town case,
        and 3-day chapter arc flags/events.
"""

import json
import shutil
from copy import deepcopy
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GAMES = ROOT / "games"
OUT_DIR = GAMES / "shu_chapter1"
ASSETS_DATA = ROOT / "assets" / "data"


def load_json(path: Path):
    return json.loads(path.read_text(encoding="utf-8"))


def save_json(path: Path, data) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def norm_rect(px_rect, w=1416.0, h=638.0):
    x, y, rw, rh = px_rect
    return [round(x / w, 6), round(y / h, 6), round(rw / w, 6), round(rh / h, 6)]


def norm_anchor(px_rect, w=1416.0, h=638.0):
    x, y, rw, rh = px_rect
    return [round((x + rw * 0.5) / w, 6), round((y + rh * 0.5) / h, 6)]


def flatten_partner_opening():
    base_dir = GAMES / "shu_bridge_reflection"
    game = load_json(base_dir / "game.json")
    files = {
        "rules": load_json(base_dir / game["files"]["rules"]),
        "characters": load_json(base_dir / game["files"]["characters"]),
        "scenes": load_json(base_dir / game["files"]["scenes"]),
        "actions": load_json(base_dir / game["files"]["actions"]),
        "events": load_json(base_dir / game["files"]["events"]),
        "motions": load_json(base_dir / game["files"]["motions"]),
        "voices": load_json(base_dir / game["files"]["voices"]),
        "walks": load_json(base_dir / game["files"]["walks"]),
    }

    layers = [
        ("shu_morning_lesson", "morning_lesson", None),
        ("shu_river_tag", "river_tag", "append"),
        ("shu_companion_handoff", "companion_handoff", None),
        ("shu_tray_mark", "tray_mark", "prepend"),
        ("shu_partner_opening", "partner_opening", None),
    ]
    interactions = files["walks"]["scenes"]["shanxia_town"]["interactions"]

    for folder, block_key, followup_mode in layers:
        layer = load_json(GAMES / folder / "game.json")
        for key in ("initial_flags", "actions", "events"):
            additions = layer.get(key, {})
            target = game["initial_flags"] if key == "initial_flags" else files[key]
            for k, v in additions.items():
                if k in target:
                    raise RuntimeError(f"Unexpected key collision {key}.{k} in {folder}")
                target[k] = deepcopy(v)
        if block_key in layer:
            game[block_key] = deepcopy(layer[block_key])
        if followup_mode:
            followups = layer.get("walk_followups") or layer.get(block_key, {}).get("walk_followups", {})
            for iid, f_actions in followups.items():
                existing = interactions[iid].get("followup_actions", [])
                if followup_mode == "append":
                    interactions[iid]["followup_actions"] = existing + list(f_actions)
                else:
                    interactions[iid]["followup_actions"] = list(f_actions) + existing

    return game, files


def integrate_tea_sidequest(game, files):
    tea = load_json(ASSETS_DATA / "tea.json")
    tea_full = load_json(ASSETS_DATA / "tea-full-source.json")
    tea_layout = load_json(ASSETS_DATA / "tea-layout.json")
    tea_mem = load_json(ASSETS_DATA / "tea-memory-layout.json")
    mem_shots = tea_mem.get("page_shots", {})

    initial_flags = game["initial_flags"]
    scenes = files["scenes"]
    actions = files["actions"]
    events = files["events"]

    # Register Tea flags
    tea_flags = [
        "tea_active",
        "tea_quest_complete",
        # Stage completion flags (9 stages)
        "tea_stage_cups_first_done",
        "tea_stage_late_dates_done",
        "tea_stage_medical_done",
        "tea_stage_letter_done",
        "tea_stage_memory_done",
        "tea_stage_records_done",
        "tea_stage_last_day_done",
        "tea_stage_official_notice_done",
        "tea_stage_cups_return_done",
        # Explicit stage-advance gates (preserves deliberate pacing)
        "tea_opened_medical",
        "tea_opened_letter",
        "tea_opened_memory",
        "tea_opened_records",
        "tea_opened_last_day",
        "tea_opened_notice",
        "tea_opened_ending",
        # Object seen flags
        "tea_cup_first_seen",
        "tea_cup_second_seen",
        "tea_household_seen",
        "tea_coats_seen",
        "tea_medicine_pot_seen",
        "tea_window_seen",
        "tea_ledger_seen",
        "tea_medical_early_seen",
        "tea_medical_habits_seen",
        "tea_cabinet_seen",
        "tea_letter_seen",
        "tea_memory_seen",
        "tea_record_early_seen",
        "tea_record_late_seen",
        "tea_record_last_seen",
        "tea_last_day_seen",
        "tea_notice_death_seen",
        "tea_notice_cups_seen",
        "tea_ending_cup_first_seen",
        "tea_ending_cup_second_seen",
        # Optional once actions & ending cup fills
        "tea_first_repair_done",
        "tea_first_ask_done",
        "tea_second_ask_done",
        "tea_cup_first_filled",
        "tea_cup_second_filled",
    ]
    for f in tea_flags:
        initial_flags[f] = False

    quest_actions = []

    def add_qaction(aid, payload):
        actions[aid] = payload
        quest_actions.append(aid)

    # Commission entry from tingyu_corridor (non-quest menu trigger opens event)
    actions["open_tea_commission"] = {
        "label": "归剑问天 · 接下托付",
        "description": "山下老人托江砚秋把顾前辈的旧剑送回问天峰旧剑坪。",
        "scenes": ["tingyu_corridor"],
        "menu": True,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"tea_active": False, "tea_quest_complete": False}},
        "set_flags": {},
        "once_key": "",
        "bonuses": [],
        "event": "tea_commission",
        "target_scene": "",
        "result": "山下老人在廊外等候。",
        "character": "mentor_zhixian",
    }

    add_qaction("tea_accept", {
        "label": "接下归剑之托",
        "description": "携旧剑上问天峰剑坪。",
        "scenes": ["tingyu_corridor"],
        "menu": False,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"tea_active": False, "tea_quest_complete": False}},
        "set_flags": {},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "tea.sword_terrace",
        "enter_quest": "tea",
        "result": "提剑行至问天峰旧剑坪。石案上静静放着两只旧茶杯。",
    })

    events["tea_commission"] = {
        "title": "归剑问天",
        "start": "ask",
        "nodes": {
            "ask": {
                "type": "choice",
                "speaker": "mentor_zhixian",
                "text": "山下老人递来一柄包着旧布的长剑：「" + tea["commission"] + "」\n叶知闲在一旁点头：「既受人之托，不妨走一趟问天峰。」",
                "options": [
                    {
                        "id": "accept_tea",
                        "label": "接过旧剑，前往问天峰旧剑坪",
                        "action": "tea_accept",
                        "next": "accepted",
                        "conditions": {},
                    },
                    {
                        "id": "decline_tea",
                        "label": "今日尚有要事，改日再去",
                        "action": "",
                        "next": "declined",
                        "conditions": {},
                    },
                ],
            },
            "accepted": {
                "type": "end",
                "text": "旧剑沉甸甸地落在掌中。沿山阶行去，便是问天峰旧剑坪。",
            },
            "declined": {
                "type": "end",
                "text": "老人收好旧剑，说改日再来候着。",
            },
        },
    }

    # Quest internal rest & return
    add_qaction("tea_rest", {
        "label": "在山坪稍歇 · 1 时辰",
        "description": "暂歇片刻，恢复精力 34，推进 1 时辰，保留所有已得线索。",
        "scenes": ["tea.sword_terrace", "tea.old_courtyard"],
        "menu": True,
        "duration": 1,
        "costs": {},
        "gains": {"energy": 34},
        "conditions": {"flags": {"tea_active": True}},
        "set_flags": {},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "在石阶旁静坐一时辰，呼吸渐稳。",
    })

    add_qaction("tea_return", {
        "label": "归剑毕 · 返回听雨廊",
        "description": "两盏茶已添满，下山回到听雨廊继续修行。",
        "scenes": ["tea.sword_terrace"],
        "menu": True,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"tea_quest_complete": True}},
        "set_flags": {},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "tingyu_corridor",
        "return_quest": "tea",
        "result": "《两盏茶》——石案上两只旧杯添满温茶，江砚秋静静离开问天峰，回到听雨廊。",
    })

    # Scene navigation inside quest (Stage B -> C and C -> B)
    add_qaction("tea_go_courtyard", {
        "label": "沿石阶前往旧院 →",
        "description": "双杯已看过，去剑坪后的问天峰旧院把旧剑放回。",
        "scenes": ["tea.sword_terrace"],
        "menu": True,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"tea_stage_cups_first_done": True, "tea_opened_ending": False}},
        "set_flags": {},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "tea.old_courtyard",
        "result": tea["courtyard"]["intro"],
    })

    add_qaction("tea_revisit_terrace", {
        "label": "← 重访旧剑坪",
        "description": "回到旧剑坪再看一眼石案。",
        "scenes": ["tea.old_courtyard"],
        "menu": True,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"tea_active": True, "tea_opened_ending": False}},
        "set_flags": {},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "tea.sword_terrace",
        "result": "回到旧剑坪，两只旧杯仍在石案上。",
    })

    # Explicit stage-advance actions in courtyard
    stage_advances = [
        ("tea_open_medical", "翻看药匣诊录 →", "药罐旁夹着几张旧诊录。", {"tea_household_seen": True, "tea_ledger_seen": True, "tea_opened_medical": False}, "tea_opened_medical", "", "药匣中夹着几张诊录。先从日期最早的一页读起。"),
        ("tea_open_letter", "打开柜中旧物 →", "柜门已经松动，里面收着旧物与书信。", {"tea_medical_early_seen": True, "tea_medical_habits_seen": True, "tea_opened_letter": False}, "tea_opened_letter", "", "柜门已经松动。信与旧物被整齐收在深处。"),
        ("tea_open_memory", "翻到旧记中的一日 →", "案上翻开一页旧记。", {"tea_cabinet_seen": True, "tea_letter_seen": True, "tea_opened_memory": False}, "tea_opened_memory", "", "翻到旧记中的一日。逐页读过这段对话。"),
        ("tea_open_records", "翻阅几册旧记 →", "案边摞着几册纸色不同的旧记。", {"tea_memory_seen": True, "tea_opened_records": False}, "tea_opened_records", "", "书脊与纸色不同。按前后次序，翻开几册旧记。"),
        ("tea_open_last_day", "翻到最后一日 →", "旧记已翻近尾声。", {"tea_record_early_seen": True, "tea_record_late_seen": True, "tea_record_last_seen": True, "tea_opened_last_day": False}, "tea_opened_last_day", "", "旧记终于翻到末页。"),
        ("tea_open_notice", "查看后事公文 →", "桌角还压着一份山门旧档。", {"tea_last_day_seen": True, "tea_opened_notice": False}, "tea_opened_notice", "", "最后一份是上山弟子留下的记录。"),
        ("tea_open_ending", "归剑 · 回到剑坪 →", "把旧剑放稳，回到旧剑坪。", {"tea_notice_death_seen": True, "tea_notice_cups_seen": True, "tea_opened_ending": False}, "tea_opened_ending", "tea.sword_terrace", "剑坪没有变。附近仍有人讲着旧传闻。江砚秋没有作答。"),
    ]
    for aid, label, desc, req_flags, once_key, target_scene, result_text in stage_advances:
        add_qaction(aid, {
            "label": label,
            "description": desc,
            "scenes": ["tea.old_courtyard"],
            "menu": True,
            "duration": 0,
            "costs": {},
            "gains": {},
            "conditions": {"flags": req_flags},
            "set_flags": {},
            "once_key": once_key,
            "bonuses": [],
            "event": "",
            "target_scene": target_scene,
            "result": result_text,
        })

    # Stage B optional cup actions
    add_qaction("tea_first_repair", {
        "label": "修补",
        "description": "细细修补杯口细痕。",
        "scenes": ["tea.sword_terrace"],
        "menu": False,
        "duration": 0,
        "costs": {"energy": 22},
        "gains": {},
        "conditions": {"flags": {"tea_cup_first_seen": True, "tea_first_repair_done": False}},
        "set_flags": {},
        "once_key": "tea_first_repair_done",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": tea["feedback"]["repair"],
    })
    add_qaction("tea_first_ask", {
        "label": "询问叶知闲",
        "description": "向师父打听问天峰旧事。",
        "scenes": ["tea.sword_terrace"],
        "menu": False,
        "duration": 0,
        "costs": {"energy": 8},
        "gains": {},
        "conditions": {"flags": {"tea_cup_first_seen": True, "tea_first_ask_done": False}},
        "set_flags": {},
        "once_key": "tea_first_ask_done",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": tea["rumor"],
    })
    add_qaction("tea_second_ask", {
        "label": "询问叶知闲",
        "description": "向师父打听第二只旧杯的来历。",
        "scenes": ["tea.sword_terrace"],
        "menu": False,
        "duration": 0,
        "costs": {"energy": 8},
        "gains": {},
        "conditions": {"flags": {"tea_cup_second_seen": True, "tea_second_ask_done": False}},
        "set_flags": {},
        "once_key": "tea_second_ask_done",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": tea["rumor"],
    })

    # Ending silent cup-fill actions
    add_qaction("tea_fill_first", {
        "label": "添茶",
        "description": "为第一只旧杯添上温茶。",
        "scenes": ["tea.sword_terrace"],
        "menu": False,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"tea_ending_cup_first_seen": True, "tea_ending_cup_second_seen": True, "tea_cup_first_filled": False}},
        "set_flags": {},
        "once_key": "tea_cup_first_filled",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "温茶缓缓注入第一只旧杯。静静等了一会儿。",
    })
    add_qaction("tea_fill_second", {
        "label": "添茶",
        "description": "为第二只旧杯添上温茶。",
        "scenes": ["tea.sword_terrace"],
        "menu": False,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"tea_cup_first_filled": True, "tea_cup_second_filled": False}},
        "set_flags": {},
        "once_key": "tea_cup_second_filled",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "两只旧杯都添满了茶。——《两盏茶》",
    })

    def make_inspect(aid, scene_id, seen_flag, label, result_text, req_flags=None):
        cond = {"flags": req_flags} if req_flags else {}
        add_qaction(aid, {
            "label": "查看" + label,
            "description": "细看" + label + "。",
            "scenes": [scene_id],
            "menu": False,
            "duration": 0,
            "costs": {},
            "gains": {},
            "conditions": cond,
            "set_flags": {},
            "once_key": seen_flag,
            "bonuses": [],
            "event": "",
            "target_scene": "",
            "result": result_text,
        })

    # Build terrace objects (Stage B + Stage Ending)
    terrace_objects = []
    # Stage B cups
    make_inspect("tea_inspect_cup_first", "tea.sword_terrace", "tea_cup_first_seen", "第一只旧杯", tea["objects"]["tea.cup_first"]["text"])
    make_inspect("tea_inspect_cup_second", "tea.sword_terrace", "tea_cup_second_seen", "第二只旧杯", tea["objects"]["tea.cup_second"]["text"] + "\n" + tea["impression"])

    terrace_objects.append({
        "id": "tea.cup_first",
        "label": "第一只旧杯",
        "description": tea["objects"]["tea.cup_first"]["text"],
        "quest": "tea",
        "stage": "cups_first",
        "only_in_stage": True,
        "inspected_flag": "tea_cup_first_seen",
        "inspect_action": "tea_inspect_cup_first",
        "actions": ["tea_first_repair", "tea_first_ask"],
        "rect": norm_rect(tea_layout["tea.cup_first"]),
        "anchor": norm_anchor(tea_layout["tea.cup_first"]),
        "texture": "res://assets/art/tea/tea-cups-v1.png",
        "region": tea_layout["tea.cup_first.atlas"],
    })
    terrace_objects.append({
        "id": "tea.cup_second",
        "label": "第二只旧杯",
        "description": tea["objects"]["tea.cup_second"]["text"] + "\n\n" + tea["impression"],
        "quest": "tea",
        "stage": "cups_first",
        "only_in_stage": True,
        "inspected_flag": "tea_cup_second_seen",
        "inspect_action": "tea_inspect_cup_second",
        "actions": ["tea_second_ask"],
        "rect": norm_rect(tea_layout["tea.cup_second"]),
        "anchor": norm_anchor(tea_layout["tea.cup_second"]),
        "texture": "res://assets/art/tea/tea-cups-v1.png",
        "region": tea_layout["tea.cup_second.atlas"],
    })

    # Stage Ending cups (same visual positions & sprites!)
    end_c1 = tea_full["objects"]["tea.cup_first"]
    end_c2 = tea_full["objects"]["tea.cup_second"]
    make_inspect("tea_inspect_ending_cup_first", "tea.sword_terrace", "tea_ending_cup_first_seen", "第一只旧杯", end_c1["pages"][0]["text"])
    make_inspect("tea_inspect_ending_cup_second", "tea.sword_terrace", "tea_ending_cup_second_seen", "第二只旧杯", "\n".join(p["text"] for p in end_c2["pages"]))

    terrace_objects.append({
        "id": "tea.cup_first_return",
        "label": "第一只旧杯",
        "description": end_c1["pages"][0]["text"],
        "pages": end_c1["pages"],
        "quest": "tea",
        "stage": "cups_return",
        "only_in_stage": True,
        "inspected_flag": "tea_ending_cup_first_seen",
        "inspect_action": "tea_inspect_ending_cup_first",
        "actions": ["tea_fill_first"],
        "rect": norm_rect(tea_layout["tea.cup_first"]),
        "anchor": norm_anchor(tea_layout["tea.cup_first"]),
        "texture": "res://assets/art/tea/tea-cups-v1.png",
        "region": tea_layout["tea.cup_first.atlas"],
    })
    terrace_objects.append({
        "id": "tea.cup_second_return",
        "label": "第二只旧杯",
        "description": "\n\n".join(p["text"] for p in end_c2["pages"]),
        "pages": end_c2["pages"],
        "quest": "tea",
        "stage": "cups_return",
        "only_in_stage": True,
        "inspected_flag": "tea_ending_cup_second_seen",
        "inspect_action": "tea_inspect_ending_cup_second",
        "actions": ["tea_fill_second"],
        "rect": norm_rect(tea_layout["tea.cup_second"]),
        "anchor": norm_anchor(tea_layout["tea.cup_second"]),
        "texture": "res://assets/art/tea/tea-cups-v1.png",
        "region": tea_layout["tea.cup_second.atlas"],
    })

    # Build courtyard objects for Stages C through I
    courtyard_objects = []
    courtyard_specs = [
        # (obj_id, stage_id, seen_flag, inspect_action, req_flags, use_memory_id)
        ("tea.household", "late_dates", "tea_household_seen", "tea_inspect_household", None, ""),
        ("tea.coats", "late_dates", "tea_coats_seen", "tea_inspect_coats", None, ""),
        ("tea.medicine_pot", "late_dates", "tea_medicine_pot_seen", "tea_inspect_medicine_pot", None, ""),
        ("tea.window", "late_dates", "tea_window_seen", "tea_inspect_window", None, ""),
        ("tea.ledger", "late_dates", "tea_ledger_seen", "tea_inspect_ledger", {"tea_household_seen": True}, ""),
        ("tea.medical_early", "medical", "tea_medical_early_seen", "tea_inspect_medical_early", None, "tea.medical_early"),
        ("tea.medical_habits", "medical", "tea_medical_habits_seen", "tea_inspect_medical_habits", {"tea_medical_early_seen": True}, "tea.medical_habits"),
        ("tea.cabinet", "letter", "tea_cabinet_seen", "tea_inspect_cabinet", None, "tea.cabinet"),
        ("tea.letter", "letter", "tea_letter_seen", "tea_inspect_letter", {"tea_cabinet_seen": True}, "tea.letter"),
        ("tea.memory", "memory", "tea_memory_seen", "tea_inspect_memory", None, "tea.memory"),
        ("tea.record_early", "records", "tea_record_early_seen", "tea_inspect_record_early", None, "tea.record_early"),
        ("tea.record_late", "records", "tea_record_late_seen", "tea_inspect_record_late", {"tea_record_early_seen": True}, "tea.record_late"),
        ("tea.record_last", "records", "tea_record_last_seen", "tea_inspect_record_last", {"tea_record_late_seen": True}, "tea.record_last"),
        ("tea.last_day", "last_day", "tea_last_day_seen", "tea_inspect_last_day", None, "tea.last_day"),
        ("tea.notice_death", "official_notice", "tea_notice_death_seen", "tea_inspect_notice_death", None, "tea.notice_death"),
        ("tea.notice_cups", "official_notice", "tea_notice_cups_seen", "tea_inspect_notice_cups", {"tea_notice_death_seen": True}, "tea.notice_cups"),
    ]

    for obj_id, stage_id, seen_flag, inspect_action, req_flags, mem_id in courtyard_specs:
        if obj_id in tea_full["objects"]:
            src = tea_full["objects"][obj_id]
            label = src["label"]
            pages = src["pages"]
            desc = "\n\n".join(p["text"] for p in pages)
        else:
            src = tea["courtyard"]["objects"][obj_id]
            label = src["label"]
            desc = src["text"]
            pages = [{"speaker": label, "text": desc}]
        make_inspect(inspect_action, "tea.old_courtyard", seen_flag, label, pages[-1]["text"], req_flags)
        obj_def = {
            "id": obj_id,
            "label": label,
            "description": desc,
            "pages": pages,
            "quest": "tea",
            "stage": stage_id,
            "only_in_stage": True,
            "inspected_flag": seen_flag,
            "inspect_action": inspect_action,
            "actions": [],
            "rect": norm_rect(tea_layout[obj_id]),
            "anchor": norm_anchor(tea_layout[obj_id]),
            "texture": "",
            "region": [],
        }
        if req_flags:
            obj_def["requires_flags"] = req_flags
        if mem_id and mem_id in mem_shots:
            obj_def["memory_object_id"] = mem_id
        courtyard_objects.append(obj_def)

    scenes["tea.sword_terrace"] = {
        "label": "问天峰 · 旧剑坪",
        "title": "问天峰 · 旧剑坪",
        "accent": "#466e65",
        "description": "云岚微散，旧剑坪石案上静静放着两只旧茶杯。",
        "background": "res://assets/art/tea/tea-terrace-v1.png",
        "present": [],
        "actors": [],
        "objects": terrace_objects,
    }
    scenes["tea.old_courtyard"] = {
        "label": "问天峰 · 旧院",
        "title": "问天峰 · 旧院",
        "accent": "#6c5d48",
        "description": tea["courtyard"]["intro"],
        "background": "res://assets/art/tea-c/tea-courtyard-reference-v1.png",
        "present": [],
        "actors": [],
        "objects": courtyard_objects,
    }

    quests = {
        "tea": {
            "title": "归剑问天",
            "completed_title": "两盏茶",
            "boundary_text": "支线进行中：可在问天峰稍歇或往返剑坪与旧院，两盏茶添满后返回听雨廊。",
            "active_flag": "tea_active",
            "complete_flag": "tea_quest_complete",
            "scenes": ["tea.sword_terrace", "tea.old_courtyard"],
            "return_scene": "tingyu_corridor",
            "rest_action": "tea_rest",
            "return_action": "tea_return",
            "actions": quest_actions,
            "stages": [
                {
                    "id": "cups_first",
                    "label": "旧剑坪 · 查验双杯",
                    "complete_flag": "tea_stage_cups_first_done",
                    "requires": {"flags": {"tea_cup_first_seen": True, "tea_cup_second_seen": True}},
                    "terminal": False,
                },
                {
                    "id": "late_dates",
                    "label": "问天峰旧院 · 查验日常与账册",
                    "complete_flag": "tea_stage_late_dates_done",
                    "requires": {"flags": {"tea_household_seen": True, "tea_ledger_seen": True, "tea_opened_medical": True}},
                    "terminal": False,
                },
                {
                    "id": "medical",
                    "label": "药匣中的旧页",
                    "complete_flag": "tea_stage_medical_done",
                    "requires": {"flags": {"tea_medical_early_seen": True, "tea_medical_habits_seen": True, "tea_opened_letter": True}},
                    "terminal": False,
                },
                {
                    "id": "letter",
                    "label": "柜中旧信",
                    "complete_flag": "tea_stage_letter_done",
                    "requires": {"flags": {"tea_cabinet_seen": True, "tea_letter_seen": True, "tea_opened_memory": True}},
                    "terminal": False,
                },
                {
                    "id": "memory",
                    "label": "旧页中的片刻",
                    "complete_flag": "tea_stage_memory_done",
                    "requires": {"flags": {"tea_memory_seen": True, "tea_opened_records": True}},
                    "terminal": False,
                },
                {
                    "id": "records",
                    "label": "几册旧记",
                    "complete_flag": "tea_stage_records_done",
                    "requires": {"flags": {"tea_record_early_seen": True, "tea_record_late_seen": True, "tea_record_last_seen": True, "tea_opened_last_day": True}},
                    "terminal": False,
                },
                {
                    "id": "last_day",
                    "label": "末页",
                    "complete_flag": "tea_stage_last_day_done",
                    "requires": {"flags": {"tea_last_day_seen": True, "tea_opened_notice": True}},
                    "terminal": False,
                },
                {
                    "id": "official_notice",
                    "label": "山门旧档",
                    "complete_flag": "tea_stage_official_notice_done",
                    "requires": {"flags": {"tea_notice_death_seen": True, "tea_notice_cups_seen": True, "tea_opened_ending": True}},
                    "terminal": False,
                },
                {
                    "id": "cups_return",
                    "label": "回到剑坪 · 静默添茶",
                    "complete_flag": "tea_stage_cups_return_done",
                    "requires": {"flags": {"tea_ending_cup_first_seen": True, "tea_ending_cup_second_seen": True, "tea_cup_first_filled": True, "tea_cup_second_filled": True}},
                    "terminal": True,
                },
            ],
        }
    }
    files["quests"] = quests
    game["files"]["quests"] = "quests.json"


def integrate_m2_m3_world(game, files):
    initial_flags = game["initial_flags"]
    characters = files["characters"]
    scenes = files["scenes"]
    actions = files["actions"]
    events = files["events"]
    walks = files["walks"]

    # 1. New M3 sect cast with newly rendered original portraits
    characters["uncle_guantao"] = {
        "name": "余观涛",
        "role": "师叔",
        "portrait": "res://assets/art/chapter1_cast/uncle_guantao.webp",
    }
    characters["disciple_xiaotang"] = {
        "name": "唐小棠",
        "role": "采药同门",
        "portrait": "res://assets/art/chapter1_cast/disciple_xiaotang.webp",
    }
    characters["disciple_yunzhou"] = {
        "name": "顾云舟",
        "role": "读书同门",
        "portrait": "res://assets/art/chapter1_cast/disciple_yunzhou.webp",
    }

    # 2. New scene: mountain_gate (山门庭院)
    scenes["mountain_gate"] = {
        "label": "山门庭院",
        "title": "山门庭院",
        "accent": "#4b6b62",
        "description": "青瓦石阶连着远山松色，檐下常有橘猫小憩，偶尔能撞见同门或师长路过。",
        "background": "res://assets/art/courtyard/mountain-gate-v1.png",
        "present": ["player_yanqiu", "disciple_xiaotang", "disciple_yunzhou"],
        "actors": [
            {
                "character": "player_yanqiu",
                "x": 0.24,
                "y": 0.90,
                "height": 0.64,
                "z": 2,
                "flip": True,
            },
            {
                "character": "disciple_xiaotang",
                "x": 0.54,
                "y": 0.89,
                "height": 0.60,
                "z": 2,
                "flip": False,
            },
            {
                "character": "disciple_yunzhou",
                "x": 0.77,
                "y": 0.89,
                "height": 0.61,
                "z": 2,
                "flip": False,
            },
        ],
    }

    # New M2/M3 flags
    m3_flags = [
        # Mountain gate stroll & Uncle Yu Guantao
        "mountain_gate_visited",
        "uncle_guantao_met",
        "guantao_rule_reply",
        "guantao_heart_reply",
        # Companions: Xiaotang & Yunzhou
        "xiaotang_met",
        "herb_lore_learned",
        "yunzhou_met",
        "archive_sense_learned",
        # Courtyard real-human skirmish (M1/M3)
        "courtyard_human_tried",
        "courtyard_human_won",
        # Second town case: 渡口旧单 (Day 2-3)
        "ferry_case_opened",
        "ferry_clue_receipt",
        "ferry_clue_book",
        "ferry_clue_herbs",
        "ferry_case_resolved",
        "ferry_resolved_herb",
        "ferry_resolved_archive",
        "ferry_resolved_mediate",
        "ferry_case_missed",
        # 3-day summary viewed
        "three_day_summary_seen",
    ]
    for f in m3_flags:
        initial_flags[f] = False

    # 3. Mountain gate travel & stroll (opportunity cost: no guaranteed stat gain!)
    actions["go_to_mountain_gate"] = {
        "label": "前往山门庭院",
        "description": "走去山门庭院歇步，看看檐下橘猫，也说不定会遇见同门或师长。",
        "scenes": ["tingyu_corridor", "back_mountain"],
        "menu": True,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {},
        "set_flags": {"mountain_gate_visited": True},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "mountain_gate",
        "result": "沿青石阶来到山门庭院。风过松梢，橘猫正伏在檐下石台上打盹。",
    }

    actions["return_corridor_from_gate"] = {
        "label": "返回听雨廊",
        "description": "沿回廊返回听雨廊。",
        "scenes": ["mountain_gate"],
        "menu": True,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {},
        "set_flags": {},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "tingyu_corridor",
        "result": "回到听雨廊，案上茶气犹温。",
    }

    actions["stroll_mountain_gate"] = {
        "label": "闲逛山门 · 1 时辰",
        "description": "在山门庭院随意走走，不求确定功课，看看山风与过客。",
        "scenes": ["mountain_gate"],
        "menu": True,
        "duration": 1,
        "costs": {},
        "gains": {},
        "conditions": {},
        "set_flags": {"mountain_gate_visited": True},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "松影挪过半块石板，檐下橘猫翻了个身。这一时辰没长功夫，心头倒松了些。",
    }

    # Uncle Yu Guantao encounter (triggered automatically via Chapter1Session on Day >= 2 stroll,
    # or selectable directly on Day >= 2 in mountain_gate when not yet met!)
    actions["meet_uncle_guantao"] = {
        "label": "上前见礼 · 余观涛师叔",
        "description": "余观涛师叔正立在山门石阶旁远望云海。",
        "scenes": ["mountain_gate"],
        "menu": True,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"uncle_guantao_met": False}},
        "set_flags": {},
        "once_key": "",
        "bonuses": [],
        "event": "uncle_guantao_gate",
        "target_scene": "",
        "result": "余观涛回过身，目光先落在砚秋腰间的木剑上。",
        "character": "uncle_guantao",
    }

    actions["guantao_choose_rule"] = {
        "label": "守住师门规矩",
        "description": "应承先立本分，再看山下是非。",
        "scenes": ["mountain_gate"],
        "menu": False,
        "duration": 1,
        "costs": {},
        "gains": {"cultivation": 4},
        "conditions": {"flags": {"uncle_guantao_met": False}},
        "set_flags": {"uncle_guantao_met": True, "guantao_rule_reply": True},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "余观涛微微颔首：「规矩能护人，也能误人。明日去后山松院，我叫人同你过几招。」",
        "character": "uncle_guantao",
    }

    actions["guantao_choose_heart"] = {
        "label": "多看人心虚实",
        "description": "答称山下诸事不能只凭一纸规矩断定。",
        "scenes": ["mountain_gate"],
        "menu": False,
        "duration": 1,
        "costs": {},
        "gains": {"understanding": 2},
        "conditions": {"flags": {"uncle_guantao_met": False}},
        "set_flags": {"uncle_guantao_met": True, "guantao_heart_reply": True},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "余观涛眉梢一挑：「倒不迂腐。既然眼亮，后山松院里，我让人同你和听岚试一回真人交手。」",
        "character": "uncle_guantao",
    }

    events["uncle_guantao_gate"] = {
        "title": "山门问心",
        "start": "sight",
        "nodes": {
            "sight": {
                "type": "say",
                "speaker": "uncle_guantao",
                "text": "叶师兄素来教你「慢半步」。可山下集镇里的人，会等你把气喘匀再出手吗？",
                "next": "reply",
            },
            "reply": {
                "type": "say",
                "speaker": "player_yanqiu",
                "text": "余师叔。师父说，先看清脚下，出剑才不会乱。",
                "next": "probe",
            },
            "probe": {
                "type": "say",
                "speaker": "uncle_guantao",
                "text": "道心如剑，宁折不曲。世事多变，唯人心最难。你且多看、多想、少轻信。",
                "next": "choice",
            },
            "choice": {
                "type": "choice",
                "speaker": "uncle_guantao",
                "text": "若在山下撞见有人改单赖账、说辞各异，你先凭什么断是非？",
                "options": [
                    {
                        "id": "rule_path",
                        "label": "先守规矩与本分，不随人起哄（1 时辰 · 修为 +4）",
                        "action": "guantao_choose_rule",
                        "next": "end_rule",
                        "conditions": {},
                    },
                    {
                        "id": "heart_path",
                        "label": "先查物证与人心虚实，不轻信一面之词（1 时辰 · 理解 +2）",
                        "action": "guantao_choose_heart",
                        "next": "end_heart",
                        "conditions": {},
                    },
                    {
                        "id": "leave_gate",
                        "label": "弟子再多想想，先行告退",
                        "action": "",
                        "next": "end_leave",
                        "conditions": {},
                    },
                ],
            },
            "end_rule": {
                "type": "end",
                "speaker": "uncle_guantao",
                "text": "「记住了。后山松院我已经安排了两位门下师兄，等你和听岚去过一回实招。」",
            },
            "end_heart": {
                "type": "end",
                "speaker": "uncle_guantao",
                "text": "「光会想不够，手里也得立得住。后山松院有两位门下师兄候着，去试一回真刀真棍。」",
            },
            "end_leave": {
                "type": "end",
                "speaker": "uncle_guantao",
                "text": "余观涛收回目光，负手望向山门外的云阶。",
            },
        },
    }

    # 4. Tang Xiaotang (采药同门) & Gu Yunzhou (读书同门)
    actions["talk_xiaotang"] = {
        "label": "找唐小棠 · 辨草识药",
        "description": "唐小棠刚从药圃采回一篮山草，拉着砚秋认药性、辨潮干。",
        "scenes": ["mountain_gate"],
        "menu": True,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {},
        "set_flags": {"xiaotang_met": True},
        "once_key": "",
        "bonuses": [],
        "event": "xiaotang_herbs",
        "target_scene": "",
        "result": "唐小棠举起一枝带着露水的青草。",
        "character": "disciple_xiaotang",
    }

    actions["study_herb_lore"] = {
        "label": "随唐小棠辨草识药",
        "description": "花 1 时辰学认半夏、干姜的炮制与防潮折耗，山下验单派得上用场。",
        "scenes": ["mountain_gate"],
        "menu": False,
        "duration": 1,
        "costs": {"energy": 10},
        "gains": {"cultivation": 6, "understanding": 2},
        "conditions": {"stats_gte": {"energy": 10}, "flags": {"herb_lore_learned": False}},
        "set_flags": {"xiaotang_met": True},
        "once_key": "herb_lore_learned",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "习得「山草辨潮」：记住半夏干姜雨季吸潮与烘晒缩称的分寸，修为 +6，理解 +2。",
        "character": "disciple_xiaotang",
    }

    actions["chat_xiaotang_again"] = {
        "label": "帮小棠理一遍药囊",
        "description": "花 1 时辰和唐小棠晒药理草，添些修为。",
        "scenes": ["mountain_gate"],
        "menu": False,
        "duration": 1,
        "costs": {"energy": 10},
        "gains": {"cultivation": 6},
        "conditions": {"stats_gte": {"energy": 10}, "flags": {"herb_lore_learned": True}},
        "set_flags": {},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "跟着唐小棠分拣药草，闻着微苦草香，静气修为 +6。",
        "character": "disciple_xiaotang",
    }

    events["xiaotang_herbs"] = {
        "title": "山草辨潮",
        "start": "greet",
        "nodes": {
            "greet": {
                "type": "choice",
                "speaker": "disciple_xiaotang",
                "text": "「砚秋！你快闻闻这把半夏干姜。山下潮气重，药材晒透和回潮的斤两能差出一成呢！要不要跟我学认一认？」",
                "options": [
                    {
                        "id": "learn_herbs",
                        "label": "随小棠学认药草折耗（1 时辰 · 精力 10 · 习得药理）",
                        "action": "study_herb_lore",
                        "next": "learned",
                        "conditions": {"stats_gte": {"energy": 10}, "flags": {"herb_lore_learned": False}},
                    },
                    {
                        "id": "help_sort_herbs",
                        "label": "再帮小棠晒药理草（1 时辰 · 精力 10 · 修为 +6）",
                        "action": "chat_xiaotang_again",
                        "next": "helped",
                        "conditions": {"stats_gte": {"energy": 10}, "flags": {"herb_lore_learned": True}},
                    },
                    {
                        "id": "leave_xiaotang",
                        "label": "我先去忙别的，待会儿再来",
                        "action": "",
                        "next": "later",
                        "conditions": {},
                    },
                ],
            },
            "learned": {
                "type": "end",
                "speaker": "disciple_xiaotang",
                "text": "「记住啦！油纸衬底才不回潮。要是山下药行闹斤两误会，你一摸成色就能说清！」",
            },
            "helped": {
                "type": "end",
                "speaker": "disciple_xiaotang",
                "text": "「嘿嘿，两个人分药快多了！这包清凉草留给你下山路上解乏。」",
            },
            "later": {
                "type": "end",
                "speaker": "disciple_xiaotang",
                "text": "「好呀！我把药篮摆在石阶边，随时来找我！」",
            },
        },
    }

    actions["talk_yunzhou"] = {
        "label": "找顾云舟 · 对册论世",
        "description": "顾云舟正摇着折扇翻看蜀山与山下行栈的往来旧录。",
        "scenes": ["mountain_gate"],
        "menu": True,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {},
        "set_flags": {"yunzhou_met": True},
        "once_key": "",
        "bonuses": [],
        "event": "yunzhou_records",
        "target_scene": "",
        "result": "顾云舟合上折扇，指了指案页上密密的朱批。",
        "character": "disciple_yunzhou",
    }

    actions["study_archive_sense"] = {
        "label": "同顾云舟习对册查证",
        "description": "花 1 时辰学比对货单字迹、日期与过行落款，理解 +4。",
        "scenes": ["mountain_gate"],
        "menu": False,
        "duration": 1,
        "costs": {"energy": 10},
        "gains": {"understanding": 4},
        "conditions": {"stats_gte": {"energy": 10}, "flags": {"archive_sense_learned": False}},
        "set_flags": {"yunzhou_met": True},
        "once_key": "archive_sense_learned",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "习得「对册辨微」：懂得先核日期与行格，再看笔锋改痕，理解 +4。",
        "character": "disciple_yunzhou",
    }

    actions["chat_yunzhou_again"] = {
        "label": "与云舟续读山志",
        "description": "花 1 时辰共读旧录，理解 +3。",
        "scenes": ["mountain_gate"],
        "menu": False,
        "duration": 1,
        "costs": {"energy": 10},
        "gains": {"understanding": 3},
        "conditions": {"stats_gte": {"energy": 10}, "flags": {"archive_sense_learned": True}},
        "set_flags": {},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "与顾云舟细读几页山志风物，理解 +3。",
        "character": "disciple_yunzhou",
    }

    events["yunzhou_records"] = {
        "title": "对册辨微",
        "start": "greet",
        "nodes": {
            "greet": {
                "type": "choice",
                "speaker": "disciple_yunzhou",
                "text": "「砚秋，书中自有山河，账册里也藏着世情。凡见单据涂改，未必是私改斤两——多半要看抄录行格和入库日期。一起对两页？」",
                "options": [
                    {
                        "id": "learn_archive",
                        "label": "随云舟学对册查证（1 时辰 · 精力 10 · 理解 +4）",
                        "action": "study_archive_sense",
                        "next": "learned",
                        "conditions": {"stats_gte": {"energy": 10}, "flags": {"archive_sense_learned": False}},
                    },
                    {
                        "id": "read_more",
                        "label": "与云舟续读山志（1 时辰 · 精力 10 · 理解 +3）",
                        "action": "chat_yunzhou_again",
                        "next": "read",
                        "conditions": {"stats_gte": {"energy": 10}, "flags": {"archive_sense_learned": True}},
                    },
                    {
                        "id": "leave_yunzhou",
                        "label": "改日再来讨教",
                        "action": "",
                        "next": "later",
                        "conditions": {},
                    },
                ],
            },
            "learned": {
                "type": "end",
                "speaker": "disciple_yunzhou",
                "text": "「记下这三条核对次序。下山若逢书铺或行栈起争执，或许比拔剑更管用。」",
            },
            "read": {
                "type": "end",
                "speaker": "disciple_yunzhou",
                "text": "顾云舟轻摇折扇：「多记一桩风物，便多懂一分人心。」",
            },
            "later": {
                "type": "end",
                "speaker": "disciple_yunzhou",
                "text": "「无妨，我常在山门石阶旁读书。」",
            },
        },
    }

    # 5. Courtyard Real-Human Skirmish formal actions (back_mountain, M1 + M3)
    actions["begin_courtyard_human_duel"] = {
        "label": "松院真人交锋 · 1 时辰",
        "description": "与沈听岚并肩在松院迎战两名持棍持刀的真人考校武者。",
        "scenes": ["back_mountain"],
        "menu": True,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {},
        "set_flags": {},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "松院门开，青崖棍客与松门刀客已在石坪东侧站定。",
        "character": "disciple_tinglan",
    }
    actions["courtyard_human_pass"] = {
        "label": "松院真人交锋取胜",
        "description": "正式结算松院真人交锋胜果。",
        "scenes": ["back_mountain"],
        "menu": False,
        "duration": 1,
        "costs": {},
        "gains": {"sword": 8, "understanding": 2},
        "conditions": {},
        "set_flags": {"courtyard_human_tried": True, "courtyard_human_won": True},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "松院真人短交锋取胜！双人配合截住棍刀来势，剑术 +8，理解 +2。",
        "character": "disciple_tinglan",
    }
    actions["courtyard_human_close"] = {
        "label": "松院真人交锋收剑",
        "description": "正式结算松院真人交锋。",
        "scenes": ["back_mountain"],
        "menu": False,
        "duration": 1,
        "costs": {},
        "gains": {"sword": 3},
        "conditions": {},
        "set_flags": {"courtyard_human_tried": True},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "松院真人短交锋暂且收剑，摸清了棍客与刀客的配合，剑术 +3。",
        "character": "disciple_tinglan",
    }

    # 6. Second Town Case (M3): 「渡口旧单」(Day 2-3, multi-path!)
    actions["open_ferry_ledger"] = {
        "label": "询问渡口药单风波",
        "description": "何守川正对着一张半夏干姜货单发愁。",
        "scenes": ["shanxia_town"],
        "menu": False,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"ferry_case_opened": False, "ferry_case_resolved": False, "ferry_case_missed": False}},
        "set_flags": {},
        "once_key": "",
        "bonuses": [],
        "event": "ferry_ledger_open",
        "target_scene": "",
        "result": "何守川把一张皱巴巴的货单摊在柜面上。",
        "character": "he_shouchuan",
    }

    actions["accept_ferry_case"] = {
        "label": "帮忙核查渡口旧单",
        "description": "接下查证，需在第三日午时封单前查明斤两与字迹缘由。",
        "scenes": ["shanxia_town"],
        "menu": False,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"ferry_case_opened": False}},
        "set_flags": {"ferry_case_opened": True},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "接下「渡口旧单」查证：可免费向周小满看回执、柳知衡核笔迹、罗松年验药材，第三日午时前向何守川回话。",
        "character": "he_shouchuan",
    }

    actions["inspect_ferry_receipt"] = {
        "label": "向周小满看渡口回执",
        "description": "免费查看递信少年保留的渡口收条与受潮油纸角。",
        "scenes": ["shanxia_town"],
        "menu": False,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"ferry_case_opened": True, "ferry_clue_receipt": False, "ferry_case_resolved": False}},
        "set_flags": {},
        "once_key": "ferry_clue_receipt",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "周小满急得眼眶发红，掏出渡口收条：收条边角有明显水渍，日期却是前日雨夜——他说自己一路未拆封绳。",
        "character": "zhou_xiaoman",
    }

    actions["inspect_ferry_handwriting"] = {
        "label": "请柳知衡比对药单笔迹",
        "description": "免费请书铺抄书人核对单据行格与涂改笔锋。",
        "scenes": ["shanxia_town"],
        "menu": False,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"ferry_case_opened": True, "ferry_clue_book": False, "ferry_case_resolved": False}},
        "set_flags": {},
        "once_key": "ferry_clue_book",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "柳知衡对照旧簿细看：单据上那道墨痕笔锋与原抄账人一致，实为串行补填斤两，并非外人私改。",
        "character": "liu_zhiheng",
    }

    actions["inspect_ferry_herbs"] = {
        "label": "请罗松年验看药材成色",
        "description": "免费请行商查验同批半夏干姜的干湿成色。",
        "scenes": ["shanxia_town"],
        "menu": False,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"ferry_case_opened": True, "ferry_clue_herbs": False, "ferry_case_resolved": False}},
        "set_flags": {},
        "once_key": "ferry_clue_herbs",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "罗松年拈起几片干姜一折即弯：这批药未衬油纸，遇雨回潮又经风干，自然折耗近一成，并非短斤少两。",
        "character": "luo_songnian",
    }

    actions["open_ferry_resolution"] = {
        "label": "向何守川回话 · 渡口旧单",
        "description": "带着查得的线索回行栈处理渡口旧单。",
        "scenes": ["shanxia_town"],
        "menu": False,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"ferry_case_opened": True, "ferry_case_resolved": False, "ferry_case_missed": False}},
        "set_flags": {},
        "once_key": "",
        "bonuses": [],
        "event": "ferry_ledger_resolve",
        "target_scene": "",
        "result": "何守川抬头看着砚秋：「单子的事，少侠查出头绪了吗？」",
        "character": "he_shouchuan",
    }

    actions["resolve_ferry_herb"] = {
        "label": "凭山草药理点明受潮折耗",
        "description": "用唐小棠所教药理与罗松年验看结果，替周小满洗清嫌疑并改用油纸衬篓。",
        "scenes": ["shanxia_town"],
        "menu": False,
        "duration": 1,
        "costs": {},
        "gains": {"understanding": 3, "cultivation": 4},
        "conditions": {"flags": {"ferry_case_opened": True, "herb_lore_learned": True, "ferry_clue_herbs": True, "ferry_case_resolved": False}},
        "set_flags": {"ferry_case_resolved": True, "ferry_resolved_herb": True},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "【药理辨潮】砚秋当场验出半夏干姜未衬油纸、回潮缩称，何守川立刻退还周小满押银并改订防潮装法。理解 +3，修为 +4。",
        "character": "he_shouchuan",
    }

    actions["resolve_ferry_archive"] = {
        "label": "凭对册之法核清错行笔迹",
        "description": "用顾云舟所教查册之法（或高理解）核对柳知衡旧簿，当场平账。",
        "scenes": ["shanxia_town"],
        "menu": False,
        "duration": 1,
        "costs": {},
        "gains": {"understanding": 4},
        "conditions": {"flags": {"ferry_case_opened": True, "ferry_clue_book": True, "ferry_case_resolved": False}},
        "set_flags": {"ferry_case_resolved": True, "ferry_resolved_archive": True},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "【核册对笔】砚秋逐条比对行格、入库日期与抄账原笔，证实涂改系账房串行补字。两家握手平账，周小满免受牵连。理解 +4。",
        "character": "he_shouchuan",
    }

    actions["resolve_ferry_mediate"] = {
        "label": "居中调停，约期补验",
        "description": "先按旧例各退一步，留待下批货到再补验。",
        "scenes": ["shanxia_town"],
        "menu": False,
        "duration": 1,
        "costs": {},
        "gains": {"understanding": 1},
        "conditions": {"flags": {"ferry_case_opened": True, "ferry_case_resolved": False}},
        "set_flags": {"ferry_case_resolved": True, "ferry_resolved_mediate": True},
        "once_key": "",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "【居中调停】何守川暂缓扣银，记作待补验悬账。周小满松了口气，但心里仍惦着把清白查实。理解 +1。",
        "character": "he_shouchuan",
    }

    actions["ferry_missed_notice"] = {
        "label": "查看渡口旧单结果（已过午时封单）",
        "description": "错过第三日午时封单窗口，听何守川交代后续。",
        "scenes": ["shanxia_town"],
        "menu": False,
        "duration": 0,
        "costs": {},
        "gains": {},
        "conditions": {"flags": {"ferry_case_opened": True, "ferry_case_resolved": False, "ferry_case_missed": False}},
        "set_flags": {},
        "once_key": "ferry_case_missed",
        "bonuses": [],
        "event": "",
        "target_scene": "",
        "result": "过了第三日午时，行栈已照旧规封单扣下押银。何守川叹道：「街市不等人的，下回有事早些来。」",
        "character": "he_shouchuan",
    }

    events["ferry_ledger_open"] = {
        "title": "渡口旧单",
        "start": "intro",
        "nodes": {
            "intro": {
                "type": "choice",
                "speaker": "he_shouchuan",
                "text": "「少侠来得巧。前日渡口发来一单半夏干姜，单上斤两有涂改，称出来又少了近一成。若第三日午时封单前查不清，只能先扣跑腿的周小满押银了。」",
                "options": [
                    {
                        "id": "take_ferry",
                        "label": "我替你问问街坊，赶在第三日午时前查明",
                        "action": "accept_ferry_case",
                        "next": "taken",
                        "conditions": {},
                    },
                    {
                        "id": "skip_ferry",
                        "label": "我眼下尚有别事，稍后再说",
                        "action": "",
                        "next": "skipped",
                        "conditions": {},
                    },
                ],
            },
            "taken": {
                "type": "end",
                "speaker": "he_shouchuan",
                "text": "「有劳少侠！周小满、书铺柳先生、行商罗掌柜都在街上，去问问不费时辰，查出头绪再来找我。」",
            },
            "skipped": {
                "type": "end",
                "speaker": "he_shouchuan",
                "text": "何守川摇摇头，把货单重新压在算盘底下。",
            },
        },
    }

    events["ferry_ledger_resolve"] = {
        "title": "渡口旧单 · 回话",
        "start": "ask",
        "nodes": {
            "ask": {
                "type": "choice",
                "speaker": "he_shouchuan",
                "text": "何守川摊开单据与算盘：「少侠问过街坊了？这笔半夏干姜的账，依你看该怎么断？」",
                "options": [
                    {
                        "id": "opt_herb",
                        "label": "【药理辨潮】指明回潮缩称与油纸防潮法（需小棠药理 + 验药 · 1 时辰）",
                        "action": "resolve_ferry_herb",
                        "next": "end_herb",
                        "conditions": {"flags": {"herb_lore_learned": True, "ferry_clue_herbs": True}},
                    },
                    {
                        "id": "opt_archive",
                        "label": "【核册对笔】比对书铺旧簿证明串行补字（需云舟对册或理解≥6 + 核笔 · 1 时辰）",
                        "action": "resolve_ferry_archive",
                        "next": "end_archive",
                        "conditions": {"flags": {"ferry_clue_book": True}},
                    },
                    {
                        "id": "opt_mediate",
                        "label": "【居中调停】先缓扣押银，留待下批货补验（1 时辰）",
                        "action": "resolve_ferry_mediate",
                        "next": "end_mediate",
                        "conditions": {},
                    },
                    {
                        "id": "opt_more",
                        "label": "我再去街上多问两句",
                        "action": "",
                        "next": "end_more",
                        "conditions": {},
                    },
                ],
            },
            "end_herb": {
                "type": "end",
                "speaker": "he_shouchuan",
                "text": "「原来是没衬油纸回了潮！少侠在山上学的药理真管用，我这就把押银还给小满！」",
            },
            "end_archive": {
                "type": "end",
                "speaker": "he_shouchuan",
                "text": "「行格一核便清清楚楚，原是账房自己抄串了行！险些冤枉了孩子，多谢少侠！」",
            },
            "end_mediate": {
                "type": "end",
                "speaker": "he_shouchuan",
                "text": "「既如此，先记作缓账。等下回船到，再把斤两对清吧。」",
            },
            "end_more": {
                "type": "end",
                "speaker": "he_shouchuan",
                "text": "「好，封单在第三日午时前，少侠趁早。」",
            },
        },
    }

    # Attach second town case followups onto existing shanxia_town interactions
    # Put them AFTER existing Day-1 followups (or gated cleanly by day>=2 in Chapter1Session)
    interactions = walks["scenes"]["shanxia_town"]["interactions"]
    interactions["he_shouchuan"]["followup_actions"] = interactions["he_shouchuan"].get("followup_actions", []) + [
        "ferry_missed_notice",
        "open_ferry_resolution",
        "open_ferry_ledger",
    ]
    interactions["zhou_xiaoman"]["followup_actions"] = interactions["zhou_xiaoman"].get("followup_actions", []) + [
        "inspect_ferry_receipt",
    ]
    interactions["liu_zhiheng"]["followup_actions"] = interactions["liu_zhiheng"].get("followup_actions", []) + [
        "inspect_ferry_handwriting",
    ]
    interactions["luo_songnian"]["followup_actions"] = interactions["luo_songnian"].get("followup_actions", []) + [
        "inspect_ferry_herbs",
    ]


def main():
    if OUT_DIR.exists():
        shutil.rmtree(OUT_DIR)
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    game, files = flatten_partner_opening()
    integrate_tea_sidequest(game, files)
    integrate_m2_m3_world(game, files)

    game["id"] = "shu_chapter1"
    game["version"] = "1.0.0"
    game["title"] = "蜀 · 蜀山三日"
    game["chapter_title"] = "蜀山三日"
    game["subtitle"] = "山中养成、集镇见闻与松院试锋"
    game["description"] = "三日蜀山首章：听雨廊听教、后山练剑演阵、山门闲逛逢师叔同门、山下集镇验货查单与《两盏茶》完整支线。"
    game["chapter_days"] = 3
    game["courtyard_human_encounter"] = "res://games/shu_chapter1/courtyard_human_encounter.json"

    # Write flattened pack JSONs
    save_json(OUT_DIR / "game.json", game)
    for key, filename in game["files"].items():
        save_json(OUT_DIR / filename, files[key])

    # Write Courtyard Real-Human Skirmish encounter (M1/M3: 2v2 live human skirmish in Pine Courtyard!)
    courtyard_human_encounter = {
        "schema_version": 1,
        "id": "courtyard_human_skirmish",
        "width": 6,
        "height": 5,
        "round_limit": 6,
        "obstacles": [[2, 0], [3, 0], [3, 3]],
        "barricades": [
            {"id": "wooden_gate", "name": "松木栅", "pos": [2, 2], "hp": 6, "max_hp": 6}
        ],
        "presentation": {
            "title": "松院真人交锋",
            "win": "两位师兄收招抱拳：「好配合，这一路截得稳。」",
            "loss": "松院交锋暂且收招，记下棍刀配合作战的节拍。",
            "open_log": "松院石坪，青崖棍客守中路，松门刀客压南路。",
        },
        "skills": [
            {"id": "strike", "label": "基础剑式", "effect": "strike", "range": 1, "damage": 4, "description": "近身出剑，造成 4 点伤害。"},
            {"id": "pine_wind_strike", "label": "松风剑", "effect": "guard_strike", "range": 1, "damage": 4, "guard": 3, "description": "出剑后留守势，抵挡下一次 3 点伤害。"},
            {"id": "listening_rain_pierce", "label": "穿云剑", "effect": "pierce", "range": 2, "damage": 4, "description": "两格直刺，可隔空点破来势。"},
            {"id": "returning_tide_push", "label": "回澜剑", "effect": "push", "range": 1, "damage": 3, "push": 1, "description": "击退对手一格，打断连击与贴身。"},
            {"id": "swift_swallow_sweep", "label": "斜影剑", "effect": "sweep", "range": 1, "damage": 3, "description": "横扫身前相邻两格。"},
        ],
        "units": [
            {
                "id": "jiang",
                "name": "江砚秋",
                "team": "player",
                "pos": [1, 2],
                "hp": 18,
                "max_hp": 18,
                "skills": ["strike", "pine_wind_strike", "listening_rain_pierce", "returning_tide_push", "swift_swallow_sweep"],
            },
            {
                "id": "tinglan",
                "name": "沈听岚",
                "team": "player",
                "pos": [1, 3],
                "hp": 16,
                "max_hp": 16,
                "skills": ["strike"],
            },
            {
                "id": "staff_disciple",
                "name": "青崖棍客",
                "team": "enemy",
                "role": "raider",
                "weapon": "staff",
                "advances": True,
                "pos": [4, 2],
                "hp": 13,
                "max_hp": 13,
                "attack": {"label": "长棍横扫", "effect": "strike", "range": 1, "damage": 4},
            },
            {
                "id": "blade_disciple",
                "name": "松门刀客",
                "team": "enemy",
                "role": "flanker",
                "weapon": "blade",
                "advances": True,
                "pos": [4, 3],
                "hp": 11,
                "max_hp": 11,
                "attack": {"label": "侧步劈刀", "effect": "strike", "range": 1, "damage": 4},
            },
        ],
    }
    save_json(OUT_DIR / "courtyard_human_encounter.json", courtyard_human_encounter)

    # Write clean Chapter 1 catalog (shu_chapter1 + stream_study isolation pack)
    catalog = [
        {"manifest": "res://games/shu_chapter1/game.json"},
        {"manifest": "res://games/stream_study/game.json"},
    ]
    save_json(GAMES / "chapter1_catalog.json", catalog)
    print(f"Built flattened pack: {OUT_DIR} ({len(files['actions'])} actions, {len(files['events'])} events, {len(files['scenes'])} scenes, {len(files['characters'])} characters, {len(game['initial_flags'])} flags)")


if __name__ == "__main__":
    main()
