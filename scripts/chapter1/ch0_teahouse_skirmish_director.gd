extends RefCounted
class_name Ch0TeahouseSkirmishDirector

## 第零章「溪畔夜雨茶寮 · 1 回合 4×3 合击教学战」：
## - 保留标准 6×5 六角底盘并以桌案竹障框出 4×3 窄棚中心，确保 WoodenView 稳定渲染；
## - 主角江砚秋享有 HP >= 6 剧情不败底线；
## - 第 1 回合由江砚秋凭自身出身招式牵制，随后沈听岚施展「剑鞘横格 · 慢半寸」横扫退敌，确保 1 回合内零挫败完赛。

const CourtyardHumanRules := preload("res://scripts/chapter1/courtyard_human_rules.gd")
const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const LoaderCls := preload("res://scripts/chapter1/shu_chapter_loader.gd")


class Ch0TeahouseRules extends CourtyardHumanRules:
	const MIN_TUTORIAL_HP := 6

	func advance() -> Array[Dictionary]:
		var events: Array[Dictionary] = super.advance()
		for i: int in range(mini(2, units.size())):
			var u := units[i]
			if int(u.get("team", 1)) == 0 and int(u.get("hp", 0)) < MIN_TUTORIAL_HP:
				u["hp"] = MIN_TUTORIAL_HP
		defeats.erase("江砚秋")
		defeats.erase("沈听岚")
		# After 1 round of skirmish exchange (tick >= 2) with foes standing, Shen Tinglan finishes via scabbard sweep.
		if outcome.is_empty() and tick >= 2 and _remaining(1) > 0:
			var extra := _trigger_scabbard_sweep()
			for ev: Dictionary in extra:
				events.append(ev)
		elif outcome == "败":
			outcome = ""
		return events

	func _trigger_scabbard_sweep() -> Array[Dictionary]:
		var extra: Array[Dictionary] = []
		if units.is_empty():
			return extra
		var ally_idx := 1 if units.size() > 1 else 0
		var ally: Dictionary = units[ally_idx]
		for u_idx: int in range(units.size()):
			var target: Dictionary = units[u_idx]
			if int(target.get("team", 0)) == 1 and not bool(target.get("cargo", false)) and not bool(target.get("barricade", false)) and int(target.get("hp", 0)) > 0:
				var dmg := int(target.get("hp", 0))
				target["hp"] = 0
				defeats.append(str(target.get("name", "差役")))
				extra.append({
					"type": "hit",
					"index": ally_idx,
					"target": u_idx,
					"damage": dmg,
					"from": ally.get("cell", Vector2i(1, 3)),
					"to": target.get("cell", Vector2i(3, 2)),
					"form": "剑鞘横格 · 收手慢半寸",
					"form_id": "tinglan_frost_blossom",
				})
		outcome = "胜"
		return extra


static func make_ch0_board(pack: Dictionary, state: Dictionary) -> Ch0TeahouseRules:
	var flags: Dictionary = (state.get("flags", {}) as Dictionary) if state.get("flags") is Dictionary else {}
	var origin_id := LoaderCls.origin_from_flags(flags)
	var opener_label := "泼水阻敌"
	var opener_desc := "15气力 · 抄起茶灶滚水泼雾逼退差役，抢出喘息空档！"
	match origin_id:
		"escort":
			opener_label = "扁担横架"
			opener_desc = "15气力 · 抡起桑木扁担硬生生架开短棍并震退 1 格！"
		"scribe":
			opener_label = "卡步门闩"
			opener_desc = "15气力 · 巧借茶桌与门闩卡住步点并打乱敌方下盘！"
		"herb":
			opener_label = "呛烟迫退"
			opener_desc = "15气力 · 拍出干椒草灰逼散合围并震退近身差役！"

	var chapter: Dictionary = (pack.get("chapter", {}) as Dictionary) if pack.get("chapter") is Dictionary else {}
	var rel := str(chapter.get("courtyard_human_encounter", "res://games/shu_chapter1/courtyard_human_encounter.json"))
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(rel))
	var definition: Dictionary = (parsed as Dictionary).duplicate(true) if parsed is Dictionary else {"schema_version": 1, "skills": [], "units": []}
	definition["id"] = "ch0_teahouse_skirmish"
	definition["round_limit"] = 3
	# Frame a compact 4x3 teahouse interior on the standard 6x5 hex board.
	definition["obstacles"] = [[0, 0], [5, 0], [0, 4], [5, 4], [2, 0]]
	definition["barricades"] = [
		{"id": "wooden_gate", "name": "翻倒茶桌", "pos": [2, 2], "hp": 4, "max_hp": 4}
	]
	definition["presentation"] = {
		"title": "溪畔夜雨茶寮 · 初试护身",
		"win": "沈听岚以未出鞘的乌木剑鞘横格震退顽敌，剑鞘在头目喉前半寸稳稳停住。",
		"loss": "茶棚火光微晃，沈听岚已在檐外提鞘接应。",
		"open_log": "雨声砸顶！江砚秋无剑在手，借「%s」牵制差役，沈听岚携乌木剑鞘自檐下切入合击！" % opener_label,
	}

	var hero_unit: Dictionary = {
		"id": "jiang",
		"name": "江砚秋",
		"short_name": "砚秋",
		"team": "player",
		"pos": [1, 2],
		"hp": 24,
		"max_hp": 24,
		"skills": ["strike", "pine_wind_strike", "returning_tide_push", "swift_swallow_sweep"],
	}
	var ally_unit: Dictionary = {
		"id": "tinglan",
		"name": "沈听岚",
		"short_name": "听岚",
		"team": "player",
		"pos": [1, 3],
		"hp": 26,
		"max_hp": 26,
		"skills": ["tinglan_strike", "tinglan_guard_counter", "tinglan_interrupt", "tinglan_frost_blossom"],
	}
	var foe1: Dictionary = {
		"id": "blade_disciple",
		"name": "青城外院差役甲",
		"short_name": "差役甲",
		"team": "enemy",
		"role": "raider",
		"weapon": "staff",
		"advances": true,
		"pos": [3, 2],
		"hp": 8,
		"max_hp": 8,
		"attack": {"label": "短棍压顶", "effect": "strike", "range": 1, "damage": 3},
	}
	var foe2: Dictionary = {
		"id": "staff_disciple",
		"name": "青城外院差役乙",
		"short_name": "差役乙",
		"team": "enemy",
		"role": "flanker",
		"weapon": "staff",
		"advances": true,
		"pos": [3, 3],
		"hp": 7,
		"max_hp": 7,
		"attack": {"label": "合围横扫", "effect": "strike", "range": 1, "damage": 3},
	}
	definition["units"] = [hero_unit, ally_unit, foe1, foe2]

	var board := Ch0TeahouseRules.new()
	board.cover_available = true
	board.record_opening = false
	board.record_south_blocks = false
	board.record_review = false
	if not board.configure(definition).ok:
		return board

	var prof := BuildSystem.compute_combat_profile(state, true)
	prof["companion_id"] = "tinglan"
	prof["start_qi"] = 100
	BuildSystem.apply_profile_to_board(board, prof)

	# Keep deterministic tutorial HP & soft enemy damage after profile scaling.
	if board.units.size() > 0:
		board.units[0]["hp"] = 24
		board.units[0]["max_hp"] = 24
		board.units[0]["power"] = maxi(5, int(board.units[0].get("power", 5)))
	if board.units.size() > 1:
		board.units[1]["hp"] = 26
		board.units[1]["max_hp"] = 26
		board.units[1]["power"] = maxi(6, int(board.units[1].get("power", 6)))
	var thug_idx := 0
	for u_idx: int in range(board.units.size()):
		var bu: Dictionary = board.units[u_idx]
		if int(bu.get("team", 0)) == 1 and not bool(bu.get("cargo", false)) and not bool(bu.get("barricade", false)) and str(bu.get("id", "")) != "wooden_gate":
			bu["hp"] = 8 if thug_idx == 0 else 7
			bu["max_hp"] = int(bu["hp"])
			bu["power"] = 3
			bu["sword_shield"] = 0
			thug_idx += 1
	board.beat_limit = 3
	board.set_meta("scenic_stage_id", "stage_tingyu_rain")
	board.set_meta("scenic_terrain_override", {
		"id": "teahouse_rain_eaves",
		"title": "雨夜茶棚",
		"short_rule": "灶烟扰敌 / 廊檐喘息+12",
		"color": "#6bb8ff",
		"cells": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
		"turn_qi": 12,
		"wet_push_extra": 1,
	})
	board.set_meta("ch0_tutorial_skirmish", true)
	board.set_meta("ch0_opener_label", opener_label)
	board.set_meta("ch0_opener_desc", opener_desc)
	return board


static func resolve_scabbard_combo_finish(board: CourtyardHumanRules) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if board == null or board.units.is_empty():
		return events
	var ally_idx := 1 if board.units.size() > 1 else 0
	var ally: Dictionary = board.units[ally_idx]
	for u_idx: int in range(board.units.size()):
		var target: Dictionary = board.units[u_idx]
		if int(target.get("team", 0)) == 1 and int(target.get("hp", 0)) > 0:
			var dmg := int(target.get("hp", 0))
			target["hp"] = 0
			board.defeats.append(str(target.get("name", "差役")))
			events.append({
				"type": "hit",
				"index": ally_idx,
				"target": u_idx,
				"damage": dmg,
				"from": ally.get("cell", Vector2i(1, 3)),
				"to": target.get("cell", Vector2i(3, 2)),
				"form": "剑鞘横格 · 收手慢半寸",
				"form_id": "tinglan_frost_blossom",
			})
	board.outcome = "胜"
	return events


static func make_ch2_workshop_board(pack: Dictionary, state: Dictionary) -> CourtyardHumanRules:
	var chapter: Dictionary = (pack.get("chapter", {}) as Dictionary) if pack.get("chapter") is Dictionary else {}
	var rel := str(chapter.get("courtyard_human_encounter", "res://games/shu_chapter1/courtyard_human_encounter.json"))
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(rel))
	var definition: Dictionary = (parsed as Dictionary).duplicate(true) if parsed is Dictionary else {"schema_version": 1, "skills": [], "units": []}
	definition["id"] = "ch2_workshop_skirmish"
	definition["round_limit"] = 5
	definition["obstacles"] = [[0, 0], [5, 0], [0, 4], [5, 4]]
	definition["barricades"] = [
		{"id": "chisel_crate", "name": "周师傅梨木凿箱", "pos": [2, 2], "hp": 8, "max_hp": 8}
	]
	definition["presentation"] = {
		"title": "第二章 · 青石封坊护匣",
		"win": "两名青城外院暗探丢棍鼠窜，周师傅的半筐老梨木凿完好无损保住！（钱文 +35 · 心境 +6）",
		"loss": "暗探纠缠不休，先回坊口调息配招后再稳稳护匣退敌。",
		"open_log": "戌时青石镇夜市暗巷！青城外院两名暗探围上老木作坊企图砸箱夺具，提剑护住周师傅梨木凿箱退敌！"
	}
	var jiang_u := {
		"id": "jiang",
		"name": "江砚秋",
		"team": "player",
		"pos": [1, 2],
		"hp": 30,
		"max_hp": 30,
		"skills": ["strike", "pine_wind_strike", "listening_rain_pierce", "rising_peak_uppercut"],
	}
	var thug_a := {
		"id": "workshop_thug_a",
		"name": "青城外院暗探·甲",
		"short_name": "暗探甲",
		"team": "enemy",
		"role": "vanguard",
		"weapon": "blade",
		"advances": true,
		"reach": 1,
		"pos": [4, 1],
		"hp": 14,
		"max_hp": 14,
		"attack": {"label": "短棍抢砸", "effect": "strike", "range": 1, "damage": 3},
	}
	var thug_b := {
		"id": "workshop_thug_b",
		"name": "青城外院暗探·乙",
		"short_name": "暗探乙",
		"team": "enemy",
		"role": "flanker",
		"weapon": "blade",
		"advances": true,
		"reach": 2,
		"pos": [4, 3],
		"hp": 12,
		"max_hp": 12,
		"attack": {"label": "暗巷包抄", "effect": "strike", "range": 1, "damage": 3},
	}
	definition["units"] = [jiang_u, thug_a, thug_b]

	var board := CourtyardHumanRules.new()
	board.cover_available = true
	board.record_opening = false
	board.record_south_blocks = false
	board.record_review = false
	if not board.configure(definition).ok:
		return board
	var prof := BuildSystem.compute_combat_profile(state, false)
	BuildSystem.apply_profile_to_board(board, prof)
	board.set_meta("scenic_stage_id", "stage_market_street")
	return board
