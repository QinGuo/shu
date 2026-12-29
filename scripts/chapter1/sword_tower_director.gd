extends RefCounted
class_name SwordTowerDirector

## 「青城论剑塔」五层重复挑战连战导演：
##   - 1~5 层逐层递增，贯通成都、杭州、松院与苍玄古剑坛舞台
##   - 承继气血比（每战过关回气养伤 +35%，不致残血入下层）
##   - 每破一层提供 3 选 1 可叠加江湖奇遇词缀（仅限本局论剑塔累加）

const Chapter2Director := preload("res://scripts/chapter1/chapter2_director.gd")
const Chapter3Director := preload("res://scripts/chapter1/chapter3_assembly_director.gd")
const CourtyardRules := preload("res://scripts/chapter1/courtyard_human_rules.gd")
const WentianRules := preload("res://scripts/chapter1/wentian_boss_rules.gd")
const WoodenSession := preload("res://scripts/formation_skirmish/wooden_formation_session.gd")
const HALL_PATH := "user://shu_tower_hall.json"

const FLOORS: Array[Dictionary] = [
	{
		"id": "tower_f1",
		"floor": 1,
		"title": "一层 · 锦江试锋",
		"place": "成都 · 锦江演武台",
		"stage_id": "chengdu",
		"music_suite": "chengdu_jinjiang_breeze",
		"weather": "night_rain",
		"hour": "申时",
		"base_encounter": "ch2_chengdu_arena",
		"enemies_desc": "锦江神射手 × 松门刀客",
		"quote": "锦江护卫横刀拦台：「想过万里桥演武台，先接住我们双线夹击！」",
		"silver": 80,
		"is_boss": false,
	},
	{
		"id": "tower_f2",
		"floor": 2,
		"title": "二层 · 青城剑门",
		"place": "青城 · 苍崖山门",
		"stage_id": "qingcheng",
		"music_suite": "chengdu_jinjiang_breeze",
		"weather": "sunset_glow",
		"hour": "申时",
		"base_encounter": "ch2_chengdu_arena",
		"enemies_desc": "西川刀主陆沉舟 × 锦江神射手",
		"quote": "陆沉舟按刀而立：「蜀山小辈可敢正面硬接西川三记重劈？」",
		"silver": 100,
		"is_boss": false,
	},
	{
		"id": "tower_f3",
		"floor": 3,
		"title": "三层 · 听剑问雨",
		"place": "临安 · 西湖听剑楼",
		"stage_id": "hangzhou",
		"music_suite": "hangzhou_westlake_rain",
		"weather": "sunset_glow",
		"hour": "酉时",
		"base_encounter": "ch2_hangzhou_pavilion",
		"enemies_desc": "听剑楼主谢清秋 × 西湖琴剑客",
		"quote": "谢清秋折扇微展：「西湖烟雨最急，且看你脚步跟不跟得上十招快剑。」",
		"silver": 120,
		"is_boss": false,
	},
	{
		"id": "tower_f4",
		"floor": 4,
		"title": "四层 · 百草问道",
		"place": "蜀山 · 灵泉药谷",
		"stage_id": "herb_valley",
		"music_suite": "sword_skirmish",
		"weather": "clear",
		"hour": "辰时",
		"base_encounter": "ch2_ngplus_guantao",
		"enemies_desc": "师叔余观涛 × 古坛剑卫",
		"quote": "余观涛笑道：「莫管我在旁看，连青城弟子这一关都站不住，如何见苍玄剑主！」",
		"silver": 150,
		"is_boss": false,
	},
	{
		"id": "tower_f5",
		"floor": 5,
		"title": "五层 · 苍玄剑极",
		"place": "江南 · 苍玄古剑坛",
		"stage_id": "wentian",
		"music_suite": "cangyuan_altar_duel",
		"weather": "clear",
		"hour": "申时",
		"base_encounter": "ch2_ancient_altar",
		"enemies_desc": "苍玄剑主 · 剑灵（二阶段） × 古坛剑卫",
		"quote": "苍玄剑灵声如松钟：「登顶至此已是难得，且以全部修为破我古坛万剑罡！」",
		"silver": 220,
		"is_boss": true,
	},
]

const APEX_FLOORS: Array[Dictionary] = [
	{
		"id": "tower_f6",
		"floor": 6,
		"title": "六层 · 天衡封剑",
		"place": "天衡绝顶 · 归寂封剑台",
		"stage_id": "stage_tianheng_summit",
		"music_suite": "tianheng_villains_duel",
		"weather": "sunset_glow",
		"hour": "酉时",
		"base_encounter": "ch2_tianheng_summit",
		"enemies_desc": "天衡尊者·萧止戈（无锋卸兵） × 残戏客·莫笑生（四相变脸）",
		"quote": "萧止戈横举无锋重剑，莫笑生晃指绯丝笑叹：「五层之外尚有绝顶，今天且再看你破这一局！」",
		"silver": 260,
		"is_boss": true,
	},
	{
		"id": "tower_f7",
		"floor": 7,
		"title": "七层 · 雁门镇关",
		"place": "雁门北关 · 风雪关城头",
		"stage_id": "stage_north_pass_snow",
		"music_suite": "north_pass_anthem",
		"weather": "night_rain",
		"hour": "辰时",
		"base_encounter": "ch3_north_pass_finale",
		"enemies_desc": "塞外铁兵统领 × 北境重甲铁盾 × 朝堂权贵密使",
		"quote": "风雪关头战鼓如雷，塞外铁兵大阵压境：「能登七层塔顶者，可敢接住北方风雪三百钧重压！」",
		"silver": 340,
		"is_boss": true,
	},
]

const BOONS: Array[Dictionary] = [
	{"id": "boon_power", "name": "破阵剑意", "desc": "全招式攻击 +2，剑势更盛。"},
	{"id": "boon_vital", "name": "松风固本", "desc": "气血上限 +8，并立即回复 30% 承继气血。"},
	{"id": "boon_qi", "name": "聚气归元", "desc": "初始真气 +25，每回合自然回气 +5。"},
	{"id": "boon_iron", "name": "玄铁护体", "desc": "受击减伤 +1，气血上限 +4。"},
	{"id": "boon_flank", "name": "斜影背袭", "desc": "侧袭与背袭伤害 +20%，移动力 +1 格。"},
	{"id": "boon_elixir", "name": "百草补给", "desc": "回春草露与清心养气露各 +1 份，招式间隔 -1。"},
	{"id": "boon_counter", "name": "借力打力", "desc": "破招断势或侧背袭额外 +3 伤，并回复 10 点真气。"},
	{"id": "boon_combo", "name": "同门合契", "desc": "合击绝学冷却 -1 回合，施放合击全队回血 +3。"},
	{"id": "boon_break", "name": "破罡裂甲", "desc": "对护体或蓄势强敌攻击 +4 伤，并附带破绽状态。"},
	{"id": "boon_unmask", "name": "破相明心", "desc": "破除护盾与变脸架势额外 +3 伤，每回合额外回气 +8。"},
	{"id": "boon_zhige", "name": "止戈重势", "desc": "气血上限 +6，受击减伤 +1，初期自带稳守护盾。"},
]

const OATHS: Array[Dictionary] = [
	{"id": "oath_fierce", "name": "破阵之约", "desc": "守关敌手攻击 +1、气血 +15%，每层赏钱 +35%", "silver_bonus": 0.35},
	{"id": "oath_austere", "name": "清心之约", "desc": "每层战后承继回血减半（+35% 改为 +15%），每层赏钱 +35%", "silver_bonus": 0.35},
	{"id": "oath_keen", "name": "孤锋之约", "desc": "初始真气 -15，全招式攻击 +2，每层赏钱 +25%", "silver_bonus": 0.25},
]


static func new_run() -> Dictionary:
	return {
		"floor": 1,
		"cleared_floors": 0,
		"boons": [],
		"offered_boons": [],
		"oaths": [],
		"pending_boon_pick": false,
		"hero_hp_ratio": 1.0,
		"ally_hp_ratio": 1.0,
		"completed": false,
		"defeated": false,
		"last_note": "连破五层江湖名宿，每胜一层可择一江湖机缘强化本局！",
	}


static func oath_def(oath_id: String) -> Dictionary:
	for o: Dictionary in OATHS:
		if str(o.get("id", "")) == oath_id:
			return o
	return {}


static func toggle_oath(run: Dictionary, oath_id: String) -> Dictionary:
	var next_run := run.duplicate(true)
	if int(next_run.get("cleared_floors", 0)) > 0 or bool(next_run.get("completed", false)):
		return next_run
	if oath_def(oath_id).is_empty():
		return next_run
	var oaths: Array = (next_run.get("oaths", []) as Array).duplicate()
	if oath_id in oaths:
		oaths.erase(oath_id)
	else:
		oaths.append(oath_id)
	next_run["oaths"] = oaths
	return next_run


static func silver_bonus_multiplier(run: Dictionary) -> float:
	var mul := 1.0
	for raw_o: Variant in (run.get("oaths", []) as Array):
		var od := oath_def(str(raw_o))
		if not od.is_empty():
			mul += float(od.get("silver_bonus", 0.0))
	return mul


static func total_floor_count() -> int:
	return FLOORS.size() + APEX_FLOORS.size()


static func floor_def(floor_num: int) -> Dictionary:
	if floor_num > FLOORS.size() and not APEX_FLOORS.is_empty():
		var aidx := clampi(floor_num - FLOORS.size() - 1, 0, APEX_FLOORS.size() - 1)
		return APEX_FLOORS[aidx]
	var idx := clampi(floor_num - 1, 0, FLOORS.size() - 1)
	return FLOORS[idx]


static func boon_def(boon_id: String) -> Dictionary:
	for b: Dictionary in BOONS:
		if str(b.get("id", "")) == boon_id:
			return b
	return {}


static func music_suite_for_floor(floor_num: int) -> String:
	return str(floor_def(floor_num).get("music_suite", "sword_skirmish"))


static func roll_boon_choices(run: Dictionary) -> Array[String]:
	var owned: Array = run.get("boons", []) as Array
	var fresh: Array[String] = []
	var all_ids: Array[String] = []
	for b: Dictionary in BOONS:
		var bid := str(b["id"])
		all_ids.append(bid)
		if not (bid in owned):
			fresh.append(bid)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(run.get("floor", 1)) * 97 + owned.size() * 13 + 2026
	var pool: Array[String] = fresh.duplicate()
	if pool.size() < 3:
		for bid2: String in all_ids:
			if not (bid2 in pool):
				pool.append(bid2)
	for i: int in range(pool.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	var picked: Array[String] = []
	for k: int in mini(3, pool.size()):
		picked.append(pool[k])
	return picked


static func apply_boon_pick(run: Dictionary, boon_id: String) -> Dictionary:
	var next_run := run.duplicate(true)
	var boons: Array = (next_run.get("boons", []) as Array).duplicate()
	boons.append(boon_id)
	next_run["boons"] = boons
	next_run["pending_boon_pick"] = false
	next_run["offered_boons"] = []
	if boon_id == "boon_vital":
		next_run["hero_hp_ratio"] = clampf(float(next_run.get("hero_hp_ratio", 1.0)) + 0.30, 0.45, 1.0)
		next_run["ally_hp_ratio"] = clampf(float(next_run.get("ally_hp_ratio", 1.0)) + 0.30, 0.45, 1.0)
	var bd := boon_def(boon_id)
	next_run["last_note"] = "已领悟机缘「%s」：%s" % [str(bd.get("name", boon_id)), str(bd.get("desc", ""))]
	return next_run


static func record_floor_result(run: Dictionary, floor_num: int, won: bool, board: RefCounted) -> Dictionary:
	var next_run := run.duplicate(true)
	if not won:
		next_run["defeated"] = true
		next_run["last_note"] = "止步第 %d 层，可调整经脉同伴后重置再战！" % floor_num
		return next_run

	next_run["cleared_floors"] = maxi(int(next_run.get("cleared_floors", 0)), floor_num)
	var oaths_arr: Array = next_run.get("oaths", []) as Array
	var heal_bonus := 0.15 if ("oath_austere" in oaths_arr) else 0.35
	var hero_r := float(next_run.get("hero_hp_ratio", 1.0))
	var ally_r := float(next_run.get("ally_hp_ratio", 1.0))
	if board != null and board.get("units") is Array:
		var u_arr: Array = board.get("units") as Array
		if u_arr.size() > 0 and u_arr[0] is Dictionary:
			var hm := maxi(1, int((u_arr[0] as Dictionary).get("max_hp", 30)))
			hero_r = clampf(float(int((u_arr[0] as Dictionary).get("hp", hm))) / float(hm) + heal_bonus, 0.45, 1.0)
		if u_arr.size() > 1 and u_arr[1] is Dictionary:
			var am := maxi(1, int((u_arr[1] as Dictionary).get("max_hp", 24)))
			ally_r = clampf(float(int((u_arr[1] as Dictionary).get("hp", am))) / float(am) + heal_bonus, 0.45, 1.0)
	next_run["hero_hp_ratio"] = hero_r
	next_run["ally_hp_ratio"] = ally_r

	if floor_num >= FLOORS.size():
		next_run["floor"] = FLOORS.size()
		next_run["completed"] = true
		next_run["pending_boon_pick"] = false
		next_run["offered_boons"] = []
		if floor_num >= total_floor_count():
			next_run["apex_completed"] = true
			next_run["last_note"] = "★ 七层极境尽破！天衡封剑与雁门北关皆已刻下你的传奇！"
		elif floor_num > FLOORS.size():
			next_run["last_note"] = "★ 破开论剑塔第 %d 层极境！第 7 层「雁门镇关」已可迎战！" % floor_num
		else:
			next_run["last_note"] = "★ 五层名宿尽破！青城论剑塔顶已刻下你的剑名，已开启第 6–7 层极境试炼！"
	else:
		var nxt := floor_num + 1
		next_run["floor"] = nxt
		next_run["pending_boon_pick"] = true
		var rolled := roll_boon_choices(next_run)
		var offered: Array = []
		for bid: String in rolled:
			offered.append(bid)
		next_run["offered_boons"] = offered
		next_run["last_note"] = "连破第 %d 层！休整回气 +%d%%，先择一道机缘增益再登第 %d 层。" % [floor_num, int(round(heal_bonus * 100.0)), nxt]
	return next_run


static func _apply_boons_to_profile(prof: Dictionary, boons: Array) -> Dictionary:
	var out := prof.duplicate(true)
	var elixirs: Dictionary = (out.get("elixirs", {}) as Dictionary).duplicate(true)
	for raw_b: Variant in boons:
		match str(raw_b):
			"boon_power":
				out["bonus_power"] = int(out.get("bonus_power", 0)) + 2
			"boon_vital":
				out["bonus_hp"] = int(out.get("bonus_hp", 0)) + 8
			"boon_qi":
				out["start_qi"] = mini(100, int(out.get("start_qi", 65)) + 25)
				out["turn_qi"] = int(out.get("turn_qi", 12)) + 5
			"boon_iron":
				out["damage_reduction"] = int(out.get("damage_reduction", 0)) + 1
				out["bonus_hp"] = int(out.get("bonus_hp", 0)) + 4
			"boon_flank":
				out["backstab_bonus_pct"] = float(out.get("backstab_bonus_pct", 0.0)) + 0.20
				out["move_range"] = int(out.get("move_range", 2)) + 1
			"boon_elixir":
				elixirs["elixir_heal_dew"] = int(elixirs.get("elixir_heal_dew", 0)) + 1
				elixirs["elixir_qi_dew"] = int(elixirs.get("elixir_qi_dew", 0)) + 1
				out["cooldown_reduction"] = int(out.get("cooldown_reduction", 0)) + 1
			"boon_counter":
				out["tower_counter_bonus"] = int(out.get("tower_counter_bonus", 0)) + 3
			"boon_combo":
				out["tower_combo_heal"] = int(out.get("tower_combo_heal", 0)) + 3
			"boon_break":
				out["tower_break_bonus"] = int(out.get("tower_break_bonus", 0)) + 4
			"boon_unmask":
				out["tower_break_bonus"] = int(out.get("tower_break_bonus", 0)) + 3
				out["turn_qi"] = int(out.get("turn_qi", 12)) + 8
			"boon_zhige":
				out["bonus_hp"] = int(out.get("bonus_hp", 0)) + 6
				out["damage_reduction"] = int(out.get("damage_reduction", 0)) + 1
				out["start_ward_turns"] = maxi(1, int(out.get("start_ward_turns", 0)))
	out["elixirs"] = elixirs
	out["total_elixirs"] = int(elixirs.get("elixir_heal_dew", 0)) + int(elixirs.get("elixir_qi_dew", 0)) + int(elixirs.get("elixir_surge_powder", 0))
	return out


static func load_hall_records(path := HALL_PATH) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not FileAccess.file_exists(path):
		return out
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return out
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Array:
		for item_v: Variant in (parsed as Array):
			if item_v is Dictionary:
				out.append(item_v as Dictionary)
	return out


static func record_hall_entry(run: Dictionary, profile: Dictionary, path := HALL_PATH) -> Array[Dictionary]:
	var cleared_n := clampi(int(run.get("cleared_floors", 0)), 0, total_floor_count())
	if cleared_n <= 0:
		return load_hall_records(path)
	var oaths_n := (run.get("oaths", []) as Array).size()
	var boons_n := (run.get("boons", []) as Array).size()
	var is_comp := bool(run.get("completed", false))
	var score := cleared_n * 100 + oaths_n * 45 + boons_n * 15 + (120 if is_comp else 0)
	var rows := load_hall_records(path)
	rows.append({
		"floors": cleared_n,
		"completed": is_comp,
		"oaths_count": oaths_n,
		"boons_count": boons_n,
		"sword": str(profile.get("sword_name", "青松木剑")),
		"companion": str(profile.get("companion_unit_name", "沈听岚")),
		"score": score,
	})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("score", 0)) > int(b.get("score", 0))
	)
	if rows.size() > 5:
		rows = rows.slice(0, 5)
	var fw := FileAccess.open(path, FileAccess.WRITE)
	if fw != null:
		fw.store_string(JSON.stringify(rows, "\t"))
		fw.close()
	return rows


static func make_floor_board(run: Dictionary, state: Dictionary, free_practice: bool) -> WoodenSession.WoodenFormation:
	var floor_num := clampi(int(run.get("floor", 1)), 1, total_floor_count())
	var fdef := floor_def(floor_num)
	var all := Chapter2Director.load_encounters()
	var base_key := str(fdef.get("base_encounter", "ch2_chengdu_arena"))
	if floor_num == 7:
		base_key = "ch2_ancient_altar"
	if not all.has(base_key):
		return null
	var def := (all[base_key] as Dictionary).duplicate(true)
	if floor_num == 7:
		var np_spec: Dictionary = Chapter3Director.NORTH_PASS_FINALE_STOP
		def["id"] = "tower_f7"
		def["obstacles"] = (np_spec.get("obstacles", [[2, 0], [3, 4]]) as Array).duplicate(true)
		def["barricades"] = (np_spec.get("barricades", []) as Array).duplicate(true)
		var f7_units: Array = []
		for u0: Variant in (def.get("units", []) as Array):
			if u0 is Dictionary and str((u0 as Dictionary).get("team", "")) == "player":
				f7_units.append((u0 as Dictionary).duplicate(true))
		for np_e: Variant in (np_spec.get("enemies", []) as Array):
			if np_e is Dictionary:
				f7_units.append((np_e as Dictionary).duplicate(true))
		def["units"] = f7_units
	if not (def.get("barricades", []) is Array) or (def["barricades"] as Array).is_empty():
		def["barricades"] = [{"id": "tower_post", "name": "试剑木桩", "pos": [3, 2], "hp": 8, "max_hp": 8}]
	var raw_units: Array = def.get("units", []) as Array
	if floor_num == 1 and raw_units.size() > 3:
		raw_units[2] = {
			"id": "blade_disciple",
			"name": "松门刀客",
			"short_name": "松门刀客",
			"team": "enemy",
			"role": "vanguard",
			"weapon": "blade",
			"advances": true,
			"reach": 1,
			"pos": [4, 2],
			"hp": 26,
			"max_hp": 26,
			"attack": {"label": "青松直劈", "effect": "strike", "range": 1, "damage": 4},
		}
		(raw_units[3] as Dictionary)["hp"] = 22
		(raw_units[3] as Dictionary)["max_hp"] = 22
	elif floor_num == 4 and raw_units.size() > 3:
		raw_units[3] = {
			"id": "ch2_altar_guard",
			"name": "古坛剑卫",
			"short_name": "剑坛剑卫",
			"team": "enemy",
			"role": "flanker",
			"weapon": "blade",
			"advances": true,
			"reach": 2,
			"pos": [5, 1],
			"hp": 28,
			"max_hp": 28,
			"attack": {"label": "古碑剑气", "effect": "pierce", "range": 2, "damage": 4},
		}

	var oaths_arr: Array = run.get("oaths", []) as Array
	if "oath_fierce" in oaths_arr:
		for r_idx: int in range(raw_units.size()):
			if not (raw_units[r_idx] is Dictionary):
				continue
			var ru: Dictionary = raw_units[r_idx] as Dictionary
			if str(ru.get("team", "")) == "enemy":
				var mhp := int(ru.get("max_hp", 20))
				var extra_hp := maxi(3, int(round(float(mhp) * 0.15)))
				ru["max_hp"] = mhp + extra_hp
				ru["hp"] = int(ru.get("hp", mhp)) + extra_hp
				var atk_v: Variant = ru.get("attack", null)
				if atk_v is Dictionary:
					var ad := atk_v as Dictionary
					ad["damage"] = int(ad.get("damage", 3)) + 1
					ru["attack"] = ad
				raw_units[r_idx] = ru

	var board: WoodenSession.WoodenFormation = WentianRules.new() if (bool(fdef.get("is_boss", false)) and floor_num != 7) else CourtyardRules.new()
	board.cover_available = true
	board.record_opening = true
	board.record_south_blocks = true
	board.record_review = true
	if not board.configure(def).ok:
		return null
	board.set_meta("spar_id", "tower_floor_%d" % floor_num)
	if floor_num >= 5 and board.has_method("unlock_wentian_sword_art"):
		board.call("unlock_wentian_sword_art")
	if floor_num == 6:
		board.set_meta("scenic_stage_id", "stage_tianheng_summit")
	elif floor_num == 7:
		board.set_meta("scenic_stage_id", "stage_north_pass_snow")

	var prof := Chapter1BuildSystem.compute_combat_profile(state, free_practice)
	prof = _apply_boons_to_profile(prof, run.get("boons", []) as Array)
	if "oath_keen" in oaths_arr:
		prof["start_qi"] = maxi(20, int(prof.get("start_qi", 65)) - 15)
		prof["bonus_power"] = int(prof.get("bonus_power", 0)) + 2
	Chapter1BuildSystem.apply_profile_to_board(board, prof)

	var h_ratio := clampf(float(run.get("hero_hp_ratio", 1.0)), 0.35, 1.0)
	var a_ratio := clampf(float(run.get("ally_hp_ratio", 1.0)), 0.35, 1.0)
	if board.units.size() > 0:
		var hmax := int(board.units[0].get("max_hp", 30))
		board.units[0]["hp"] = clampi(maxi(8, int(round(float(hmax) * h_ratio))), 1, hmax)
	if board.units.size() > 1:
		var amax := int(board.units[1].get("max_hp", 24))
		board.units[1]["hp"] = clampi(maxi(8, int(round(float(amax) * a_ratio))), 1, amax)
	return board
