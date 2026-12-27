extends RefCounted
class_name ShushanDailyTrialDirector

## 每日蜀山试剑帖（Deterministic Daily Seeded Trial）：
##   - 依系统日期生成确定性种子，每日轮换 11 大名景战场、同门助阵、词条挑战与敌阵组合
##   - 战后评定战绩等第与积分，并生成可一键复制分享的试剑战报帖

const SAVE_PATH := "user://shushan_daily_trial_v1.json"

const CourtyardHumanRules := preload("res://scripts/chapter1/courtyard_human_rules.gd")
const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const ScenicStage := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")

const STAGE_POOL: Array[String] = [
	"stage_pine_cliff",
	"stage_tingyu_rain",
	"stage_bamboo_pavilion",
	"stage_herb_valley",
	"stage_market_street",
	"stage_chengdu_wanli",
	"stage_hangzhou_westlake",
	"stage_wentian_altar",
	"stage_cangxuan_altar",
	"stage_qingcheng_gate",
	"stage_autumn_arena",
]

const COMPANIONS: Array[String] = ["tinglan", "xiaotang", "yunzhou"]
const COMPANION_NAMES := {
	"tinglan": "沈听岚",
	"xiaotang": "唐小棠",
	"yunzhou": "顾云舟",
}

const DAILY_MODIFIERS: Array[Dictionary] = [
	{
		"id": "mod_fast_qi",
		"title": "流风回气",
		"desc": "开战初始内力充盈至 95 气，利好首回合连招与合击起手。",
		"start_qi": 95,
		"round_limit": 4,
		"enemy_hp_delta": 0,
		"enemy_shield_delta": 0,
		"awaken_combo": false,
		"score_bonus": 100,
	},
	{
		"id": "mod_iron_vanguard",
		"title": "重甲玄盾",
		"desc": "敌阵首领获额外 +2 护盾与 +4 气血，考验破盾与地形借力。",
		"start_qi": 80,
		"round_limit": 5,
		"enemy_hp_delta": 4,
		"enemy_shield_delta": 2,
		"awaken_combo": false,
		"score_bonus": 150,
	},
	{
		"id": "mod_blitz_three",
		"title": "三合急锋",
		"desc": "限 3 回合内速决清场，考验绕背侧袭与集火破敌节奏。",
		"start_qi": 90,
		"round_limit": 3,
		"enemy_hp_delta": 0,
		"enemy_shield_delta": 0,
		"awaken_combo": false,
		"score_bonus": 200,
	},
	{
		"id": "mod_awaken_oath",
		"title": "同门契印",
		"desc": "解锁同门二阶觉醒合击助阵，敌众战意更盛需巧破蓄势。",
		"start_qi": 85,
		"round_limit": 4,
		"enemy_hp_delta": 2,
		"enemy_shield_delta": 1,
		"awaken_combo": true,
		"score_bonus": 120,
	},
	{
		"id": "mod_grandmaster_gambit",
		"title": "宗师试剑",
		"desc": "二周目宗师难度：敌阵全员 +6 气血与 +2 护盾，但开局满气 100 且解锁二阶合击。",
		"start_qi": 100,
		"round_limit": 5,
		"enemy_hp_delta": 6,
		"enemy_shield_delta": 2,
		"awaken_combo": true,
		"score_bonus": 260,
	},
	{
		"id": "mod_qi_drought_edge",
		"title": "枯禅破障",
		"desc": "压气砺剑：开战仅 60 真气，考验善用地利格回气与绕背积势决胜。",
		"start_qi": 60,
		"round_limit": 5,
		"enemy_hp_delta": 3,
		"enemy_shield_delta": 1,
		"awaken_combo": false,
		"score_bonus": 240,
	},
]

const ENEMY_SQUADS: Array[Dictionary] = [
	{
		"id": "squad_cangxuan_guard",
		"title": "苍玄伏兵阵",
		"leader": {
			"id": "ch2_cangyuan_boss",
			"name": "苍玄剑卫首领",
			"short_name": "剑卫首",
			"team": "enemy",
			"role": "commander",
			"weapon": "sword",
			"advances": true,
			"pos": [3, 2],
			"hp": 22,
			"max_hp": 22,
			"shield": 2,
			"charging": true,
			"attack": {"label": "苍玄压阵斩", "effect": "strike", "range": 1, "damage": 5},
		},
		"flank": {
			"id": "jinjiang_archer",
			"name": "暗桩冷箭手",
			"short_name": "箭手",
			"team": "enemy",
			"role": "flanker",
			"weapon": "sword",
			"advances": true,
			"pos": [4, 1],
			"hp": 13,
			"max_hp": 13,
			"shield": 0,
			"charging": false,
			"attack": {"label": "穿云飞箭", "effect": "pierce", "range": 2, "damage": 4},
		},
	},
	{
		"id": "squad_xichuan_blade",
		"title": "西川重刀阵",
		"leader": {
			"id": "ch2_lu_chenzhou",
			"name": "西川试锋刀首",
			"short_name": "刀首",
			"team": "enemy",
			"role": "commander",
			"weapon": "blade",
			"advances": true,
			"pos": [3, 1],
			"hp": 20,
			"max_hp": 20,
			"shield": 1,
			"charging": true,
			"attack": {"label": "断浪重刀", "effect": "strike", "range": 1, "damage": 5},
		},
		"flank": {
			"id": "blade_disciple",
			"name": "松门快刀客",
			"short_name": "刀客",
			"team": "enemy",
			"role": "flanker",
			"weapon": "blade",
			"advances": true,
			"pos": [3, 3],
			"hp": 14,
			"max_hp": 14,
			"shield": 0,
			"charging": false,
			"attack": {"label": "斜风切", "effect": "strike", "range": 1, "damage": 4},
		},
	},
	{
		"id": "squad_altar_shield",
		"title": "古坛石碑阵",
		"leader": {
			"id": "ch2_altar_guard",
			"name": "古坛重盾卫",
			"short_name": "重盾卫",
			"team": "enemy",
			"role": "commander",
			"weapon": "sword",
			"advances": true,
			"pos": [3, 2],
			"hp": 21,
			"max_hp": 21,
			"shield": 3,
			"charging": false,
			"attack": {"label": "铁壁沉击", "effect": "strike", "range": 1, "damage": 5},
		},
		"flank": {
			"id": "blade_disciple",
			"name": "伏廊刀卫",
			"short_name": "刀卫",
			"team": "enemy",
			"role": "flanker",
			"weapon": "blade",
			"advances": true,
			"pos": [4, 3],
			"hp": 14,
			"max_hp": 14,
			"shield": 0,
			"charging": true,
			"attack": {"label": "蓄势劈斩", "effect": "strike", "range": 1, "damage": 5},
		},
	},
]

const OBSTACLE_PRESETS: Array[Array] = [
	[[2, 0], [3, 4]],
	[[2, 3], [4, 0]],
	[[0, 3], [3, 0]],
	[[1, 4], [4, 2]],
]


static func today_date_key(unix_sec: int = -1) -> String:
	var dt: Dictionary = Time.get_date_dict_from_unix_time(unix_sec) if unix_sec >= 0 else Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(dt.get("year", 2026)), int(dt.get("month", 1)), int(dt.get("day", 1))]


static func seed_for_date(date_key: String) -> int:
	var clean := date_key.strip_edges()
	if clean.is_empty():
		clean = today_date_key()
	var h: int = 2166136261
	var bytes := clean.to_utf8_buffer()
	for b: int in bytes:
		h = (h ^ b) & 0x7fffffff
		h = ((h * 16777619) % 0x7fffffff)
	return maxi(1, h)


static func daily_spec(date_key: String = "") -> Dictionary:
	var dkey := date_key.strip_edges()
	if dkey.is_empty():
		dkey = today_date_key()
	var seed_val := seed_for_date(dkey)
	var stage_id := STAGE_POOL[seed_val % STAGE_POOL.size()]
	var stage_meta := ScenicStage.catalog_entry(stage_id)
	var comp_id := COMPANIONS[(seed_val >> 3) % COMPANIONS.size()]
	var mod := (DAILY_MODIFIERS[(seed_val >> 5) % DAILY_MODIFIERS.size()] as Dictionary).duplicate(true)
	var squad := (ENEMY_SQUADS[(seed_val >> 7) % ENEMY_SQUADS.size()] as Dictionary).duplicate(true)
	var obs := (OBSTACLE_PRESETS[(seed_val >> 9) % OBSTACLE_PRESETS.size()] as Array).duplicate(true)

	var leader: Dictionary = (squad.get("leader", {}) as Dictionary).duplicate(true)
	var flank: Dictionary = (squad.get("flank", {}) as Dictionary).duplicate(true)
	var hp_d := int(mod.get("enemy_hp_delta", 0))
	var sh_d := int(mod.get("enemy_shield_delta", 0))
	leader["hp"] = int(leader.get("hp", 20)) + hp_d
	leader["max_hp"] = int(leader.get("max_hp", 20)) + hp_d
	leader["shield"] = int(leader.get("shield", 0)) + sh_d
	flank["hp"] = int(flank.get("hp", 13)) + int(hp_d / 2)
	flank["max_hp"] = int(flank.get("max_hp", 13)) + int(hp_d / 2)

	var r_lim := int(mod.get("round_limit", 4))
	var code := "SHU-%s-%04d" % [dkey.replace("-", ""), seed_val % 10000]
	var stage_name := str(stage_meta.get("name", "蜀山试剑台"))
	var comp_name := str(COMPANION_NAMES.get(comp_id, "沈听岚"))
	return {
		"date_key": dkey,
		"seed": seed_val,
		"trial_code": code,
		"stage_id": stage_id,
		"stage_name": stage_name,
		"hour": str(stage_meta.get("hour", "申时")),
		"weather_tag": str(stage_meta.get("weather_tag", "晴风清和")),
		"companion_id": comp_id,
		"companion_name": comp_name,
		"modifier": mod,
		"squad_title": str(squad.get("title", "试剑守阵")),
		"round_limit": r_lim,
		"start_qi": int(mod.get("start_qi", 85)),
		"awaken_combo": bool(mod.get("awaken_combo", false)),
		"hero_pos": [1, 2],
		"hero_hp": 40,
		"hero_max_hp": 40,
		"ally_pos": [1, 1],
		"ally_hp": 28,
		"ally_max_hp": 28,
		"obstacles": obs,
		"enemies": [leader, flank],
		"reward_silver": 110,
		"open_log": "【每日蜀山试剑帖 %s】战场「%s」· 词条「%s」· 同行「%s」，限 %d 回合定胜！" % [
			dkey,
			stage_name,
			str(mod.get("title", "")),
			comp_name,
			r_lim,
		],
	}


static func make_daily_board(chapter: Dictionary, date_key: String = "", state: Dictionary = {}, free_practice := true) -> CourtyardHumanRules:
	var spec := daily_spec(date_key)
	var dkey := str(spec.get("date_key", today_date_key()))
	var rel := str(chapter.get("courtyard_human_encounter", "res://games/shu_chapter1/courtyard_human_encounter.json"))
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(rel))
	if not (parsed is Dictionary):
		return null
	var definition: Dictionary = (parsed as Dictionary).duplicate(true)
	var r_lim := int(spec.get("round_limit", 4))
	definition["id"] = "daily_" + dkey
	definition["round_limit"] = r_lim
	definition["obstacles"] = (spec.get("obstacles", [[2, 0], [3, 4]]) as Array).duplicate(true)
	definition["barricades"] = [{"id": "wooden_gate", "name": "试剑石柱", "pos": [0, 4], "hp": 6, "max_hp": 6}]
	definition["presentation"] = {
		"title": "每日试剑 · " + str(spec.get("stage_name", "")),
		"win": "★ 每日蜀山试剑帖胜出！今日战果与积分已登榜！",
		"loss": "今日试剑力竭或超时，调整出招与站位可再战刷新战果！",
		"open_log": str(spec.get("open_log", "")),
	}

	var comp_id := str(spec.get("companion_id", "tinglan"))
	var new_units: Array = []
	for u: Variant in (definition.get("units", []) as Array):
		if not (u is Dictionary):
			continue
		var ud := (u as Dictionary).duplicate(true)
		if str(ud.get("team", "")) != "player":
			continue
		if new_units.is_empty():
			ud["pos"] = (spec.get("hero_pos", [1, 2]) as Array).duplicate()
			ud["hp"] = int(spec.get("hero_hp", 40))
			ud["max_hp"] = int(spec.get("hero_max_hp", 40))
		else:
			ud["id"] = comp_id
			ud["name"] = str(spec.get("companion_name", "沈听岚"))
			ud["pos"] = (spec.get("ally_pos", [1, 1]) as Array).duplicate()
			ud["hp"] = int(spec.get("ally_hp", 28))
			ud["max_hp"] = int(spec.get("ally_max_hp", 28))
		new_units.append(ud)
	for eu: Variant in (spec.get("enemies", []) as Array):
		if eu is Dictionary:
			new_units.append((eu as Dictionary).duplicate(true))
	definition["units"] = new_units

	var board := CourtyardHumanRules.new()
	board.cover_available = true
	board.record_opening = true
	board.record_south_blocks = true
	board.record_review = true
	if not board.configure(definition).ok:
		return null

	var prof := BuildSystem.compute_combat_profile(state, free_practice)
	prof["companion_id"] = comp_id
	prof["start_qi"] = int(spec.get("start_qi", 85))
	if bool(spec.get("awaken_combo", false)) and BuildSystem.COMBO_SKILLS.has(comp_id):
		var csk := (BuildSystem.COMBO_SKILLS[comp_id] as Dictionary).duplicate(true)
		var oath := BuildSystem.BOND_OATH_SCENES.get(comp_id, {}) as Dictionary
		csk["awakened"] = true
		csk["label"] = str(oath.get("awaken_label", csk.get("label", "")))
		csk["desc"] = str(oath.get("awaken_desc", csk.get("desc", "")))
		csk["qi"] = 35
		csk["mult"] = float(csk.get("mult", 1.5)) + 0.35
		csk["shatter_shield"] = true
		if csk.has("heal"):
			csk["heal"] = int(csk["heal"]) + 6
			csk["ward"] = true
		prof["combo_skill"] = csk
	BuildSystem.apply_profile_to_board(board, prof)

	if board.units.size() > 0:
		board.units[0]["hp"] = int(spec.get("hero_hp", 40))
		board.units[0]["max_hp"] = int(spec.get("hero_max_hp", 40))
	if board.units.size() > 1:
		board.units[1]["hp"] = int(spec.get("ally_hp", 28))
		board.units[1]["max_hp"] = int(spec.get("ally_max_hp", 28))
	var e_defs: Array = spec.get("enemies", []) as Array
	var e_cursor := 0
	for uidx: int in range(board.units.size()):
		var bu: Dictionary = board.units[uidx]
		if int(bu.get("team", 0)) == 1 and e_cursor < e_defs.size():
			var edef: Dictionary = e_defs[e_cursor] as Dictionary
			bu["hp"] = int(edef.get("hp", 14))
			bu["max_hp"] = int(edef.get("max_hp", 14))
			bu["sword_shield"] = int(edef.get("shield", 0))
			if bool(edef.get("charging", false)):
				var atk_d: Dictionary = edef.get("attack", {"label": "蓄势重击", "damage": 5}) as Dictionary
				bu["charging"] = true
				bu["charging_label"] = str(atk_d.get("label", "蓄势重招"))
				bu["charging_dmg"] = int(atk_d.get("damage", 5)) + 3
			e_cursor += 1
	board.beat_limit = r_lim
	board.set_meta("daily_spec", spec)
	board.set_meta("daily_date_key", dkey)
	board.set_meta("scenic_stage_id", str(spec.get("stage_id", "stage_pine_cliff")))
	return board


static func grade_and_score(spec: Dictionary, rounds_used: int, hero_hp_ratio: float, combat_report: Dictionary, won: bool) -> Dictionary:
	var r_lim := int(spec.get("round_limit", 4))
	var used := maxi(1, rounds_used)
	var mod: Dictionary = spec.get("modifier", {}) as Dictionary
	var dkey := str(spec.get("date_key", today_date_key()))
	var mod_title := str(mod.get("title", "试剑"))
	var stage_name := str(spec.get("stage_name", "蜀山"))
	var comp_name := str(spec.get("companion_name", "沈听岚"))
	var flanks := int(combat_report.get("flank_hits", 0))
	var breaks := int(combat_report.get("charge_breaks", 0))
	var combos := int(combat_report.get("combo_casts", 0))
	var terrains := int(combat_report.get("terrain_procs", 0))
	var total_dmg := int(combat_report.get("total_damage", 0))

	var score := 0
	var grade := "未胜"
	if won:
		var speed_bonus := maxi(0, r_lim - used + 1) * 180
		var hp_bonus := clampi(roundi(clampf(hero_hp_ratio, 0.0, 1.0) * 240.0), 0, 240)
		var tech_bonus := flanks * 45 + breaks * 75 + combos * 80 + terrains * 40
		var mod_bonus := int(mod.get("score_bonus", 100))
		score = 1000 + speed_bonus + hp_bonus + tech_bonus + mod_bonus
		if score >= 1650:
			grade = "甲上"
		elif score >= 1420:
			grade = "甲"
		elif score >= 1200:
			grade = "良"
		else:
			grade = "中"
	else:
		score = total_dmg * 12 + flanks * 30 + breaks * 45 + terrains * 25

	var share := "【每日蜀山试剑帖 %s｜%s】%s｜同门 %s · 词条「%s」｜%d 回合 · %d 分（总伤 %d · 侧背 %d · 破招 %d · 地利 %d）" % [
		dkey,
		grade,
		stage_name,
		comp_name,
		mod_title,
		used,
		score,
		total_dmg,
		flanks,
		breaks,
		terrains,
	]
	return {
		"won": won,
		"score": score,
		"grade": grade,
		"rounds_used": used,
		"share_text": share,
	}


static func load_progress(save_path := SAVE_PATH) -> Dictionary:
	var base := {
		"best_scores": {},
		"last_cleared_date": "",
		"streak": 0,
		"cleared_days": 0,
	}
	if not FileAccess.file_exists(save_path):
		return base
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		return base
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		var pd := parsed as Dictionary
		var bs_raw: Variant = pd.get("best_scores", {})
		if bs_raw is Dictionary:
			base["best_scores"] = (bs_raw as Dictionary).duplicate(true)
		base["last_cleared_date"] = str(pd.get("last_cleared_date", ""))
		base["streak"] = int(pd.get("streak", 0))
		base["cleared_days"] = int(pd.get("cleared_days", 0))
	return base


static func save_progress(data: Dictionary, save_path := SAVE_PATH) -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()


static func record_attempt(date_key: String, eval_res: Dictionary, save_path := SAVE_PATH) -> Dictionary:
	var prog := load_progress(save_path)
	var dkey := date_key.strip_edges()
	if dkey.is_empty():
		dkey = today_date_key()
	var best_map: Dictionary = (prog.get("best_scores", {}) as Dictionary).duplicate(true)
	var prev: Dictionary = best_map.get(dkey, {}) as Dictionary
	var prev_won := bool(prev.get("won", false))
	var prev_score := int(prev.get("score", 0))
	var new_won := bool(eval_res.get("won", false))
	var new_score := int(eval_res.get("score", 0))
	var first_clear_today := new_won and not prev_won

	var is_new_record := (best_map.is_empty() or not best_map.has(dkey) or (new_won and not prev_won) or ((new_won == prev_won) and new_score > prev_score))
	if is_new_record:
		best_map[dkey] = {
			"won": new_won,
			"score": new_score,
			"grade": str(eval_res.get("grade", "未胜")),
			"rounds_used": int(eval_res.get("rounds_used", 1)),
			"share_text": str(eval_res.get("share_text", "")),
		}
	if first_clear_today:
		prog["cleared_days"] = int(prog.get("cleared_days", 0)) + 1
		if str(prog.get("last_cleared_date", "")) != dkey:
			prog["streak"] = int(prog.get("streak", 0)) + 1
			prog["last_cleared_date"] = dkey
	prog["best_scores"] = best_map
	save_progress(prog, save_path)
	return {
		"first_clear_today": first_clear_today,
		"is_new_record": is_new_record,
		"progress": prog,
	}
