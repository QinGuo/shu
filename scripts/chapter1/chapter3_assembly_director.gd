extends RefCounted
class_name Chapter3AssemblyDirector

## 第三章「中原武林大会」三阵名宿连战与终章登顶控制器：
##   1. 第一阵 · 中州刀剑会（沈听岚助阵）
##   2. 第二阵 · 江南琴剑会（顾云舟助阵）
##   3. 决胜阵 · 中原宗师台（唐小棠助阵，苍玄剑主 × 余观涛双宗师联手）

const SAVE_PATH := "user://shu_chapter3_assembly.json"
const CourtyardHumanRules := preload("res://scripts/chapter1/courtyard_human_rules.gd")
const WentianRules := preload("res://scripts/chapter1/wentian_boss_rules.gd")
const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const ScenicStage := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")
const MonthDirector := preload("res://scripts/chapter1/xiake_month_director.gd")
const CityMilestones := preload("res://scripts/chapter1/city_exploration_milestones.gd")
const Chapter2Director := preload("res://scripts/chapter1/chapter2_director.gd")
const RomanceStateCls := preload("res://scripts/chapter1/shu_romance_state.gd")

const STOPS: Array[Dictionary] = [
	{
		"id": "ch3_round1_blade_sect",
		"num": 1,
		"title": "第一阵 · 中州刀剑会",
		"place": "蜀山秋场 · 金秋大比高台",
		"stage_id": "stage_autumn_arena",
		"hour": "申时",
		"recommended_comp": "tinglan",
		"recommended_label": "沈听岚",
		"boss": "西川刀主 · 陆沉舟 × 青松外院剑客",
		"pre_scene": "story_ch3_r1_pre",
		"reward_silver": 160,
		"title_award": "刀剑首座",
		"round_limit": 9,
		"terrain_rule": "【场地玄机 · 战鼓震阵】鼓台周边每回合攻击 +1，先手压住重刀节奏！",
		"ringside_dispatch": "场边助阵：苏阿禾与锦江神射手已核明兵刃药盒；蜀锦织坊花千络、杜甫草堂裴清辞与蜀山赤松子各遣人备妥丝甲与丹露。",
		"cast_ids": ["ch2_lu_chenzhou", "tinglan", "su_ahe", "jinjiang_archer"],
		"hint": "战鼓阵内攻势暴涨，先破重刀蓄势再清外院快剑！",
		"open_log": "【中原大会 · 第一阵】金秋战鼓雷动，西川刀主陆沉舟携快剑手登台立威！",
		"win_msg": "陆沉舟抱拳服礼：「中原第一阵，蜀山双剑名不虚传！」",
		"obstacles": [[2, 0], [3, 4]],
		"barricades": [{"id": "wooden_gate", "name": "大会战鼓架", "pos": [2, 2], "hp": 6, "max_hp": 6}],
		"enemies": [
			{
				"id": "ch2_lu_chenzhou",
				"name": "西川刀主·陆沉舟",
				"short_name": "陆沉舟",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 2],
				"hp": 34,
				"max_hp": 34,
				"attack": {"label": "断水重刀", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "lu_heavy_cleave", "label": "开山劈风刀", "effect": "push", "range": 1, "damage": 5, "push_distance": 1, "cooldown": 2},
					{"id": "lu_flurry", "label": "三叠浪刀", "effect": "flurry", "range": 1, "damage": 4, "followup_damage": 2, "cooldown": 2},
				],
			},
			{
				"id": "shushan_rival",
				"name": "青松外院剑客",
				"short_name": "外院剑",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 3],
				"hp": 22,
				"max_hp": 22,
				"attack": {"label": "青松直刺", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
	},
	{
		"id": "ch3_round2_jiangnan_alliance",
		"num": 2,
		"title": "第二阵 · 江南琴剑会",
		"place": "临安西湖 · 断桥烟雨廊",
		"stage_id": "stage_hangzhou_westlake",
		"hour": "酉时",
		"recommended_comp": "yunzhou",
		"recommended_label": "顾云舟",
		"boss": "听剑楼主 · 谢清秋 × 西湖琴客",
		"pre_scene": "story_ch3_r2_pre",
		"reward_silver": 180,
		"title_award": "江左名剑",
		"round_limit": 9,
		"terrain_rule": "【场地玄机 · 湖风荷影】踏定柳岸回廊每回合回复真气 +8，反制十连快招！",
		"ringside_dispatch": "场边助阵：清溪茶博士与柳叔于断桥画舫递出茶资线报；曲院风荷柳千盏抱酒押阵，花港观鱼沈秋水观潮守翼。",
		"cast_ids": ["ch2_xie_qingqiu", "xihu_musician", "yunzhou", "tea_doctor"],
		"hint": "湖风轻灵、弦音远袭，善用顾云舟「墨阵」断招绕背！",
		"open_log": "【中原大会 · 第二阵】西湖断桥烟柳轻斜，听剑楼主谢清秋与西湖琴客摆下连环琴剑阵！",
		"win_msg": "谢清秋收扇一笑：「十方连招分寸破不入你的护势，江南这一阵算你赢！」",
		"obstacles": [[2, 1], [3, 3]],
		"barricades": [{"id": "wooden_gate", "name": "断桥石栏", "pos": [2, 2], "hp": 6, "max_hp": 6}],
		"enemies": [
			{
				"id": "ch2_xie_qingqiu",
				"name": "听剑楼主·谢清秋",
				"short_name": "谢清秋",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 2],
				"hp": 34,
				"max_hp": 34,
				"attack": {"label": "墨竹点穴扇", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "xie_fan_flurry", "label": "听剑十连招", "effect": "flurry", "range": 1, "damage": 4, "followup_damage": 3, "cooldown": 2},
					{"id": "xie_lake_pierce", "label": "西湖穿风刺", "effect": "pierce", "range": 2, "damage": 5, "cooldown": 2},
				],
			},
			{
				"id": "xihu_flute_scholar",
				"name": "西湖琴客",
				"short_name": "琴客",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 1],
				"hp": 24,
				"max_hp": 24,
				"attack": {"label": "碧波断音", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
	},
	{
		"id": "ch3_round3_grandmaster",
		"num": 3,
		"title": "决胜阵 · 中原宗师台",
		"place": "江南名山 · 苍玄古剑坛",
		"stage_id": "stage_cangxuan_altar",
		"hour": "酉时",
		"recommended_comp": "xiaotang",
		"recommended_label": "唐小棠",
		"boss": "苍玄剑主 × 师叔余观涛（双宗师）",
		"pre_scene": "story_ch3_r3_pre",
		"reward_silver": 260,
		"title_award": "中原剑首",
		"round_limit": 11,
		"terrain_rule": "【场地玄机 · 古坛星石】石阵共鸣削弱护体剑罡，配合唐小棠回春打持久战！",
		"ringside_dispatch": "场边见证：问天剑灵玄霄于云海重台遥观蜀山今代剑骨。",
		"cast_ids": ["ch2_cangyuan_boss", "ch2_guantao_master", "xiaotang", "xuanxiao"],
		"hint": "双宗师压阵且古坛剑主自带 3 层剑罡：先碎盾稳血，再逐一击破！",
		"open_log": "【中原大会 · 决胜阵】苍玄剑主与师叔余观涛联手试剑！过此一关，方成当代剑首！",
		"win_msg": "双宗师同时收剑颔首：「青出于蓝而胜于蓝，今日中原剑首当归蜀山！」",
		"obstacles": [[2, 0], [3, 4]],
		"barricades": [{"id": "wooden_gate", "name": "苍玄试剑碑", "pos": [2, 2], "hp": 8, "max_hp": 8}],
		"enemies": [
			{
				"id": "ch2_cangyuan_boss",
				"name": "苍玄剑主·剑灵",
				"short_name": "苍玄剑主",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 2],
				"hp": 40,
				"max_hp": 40,
				"shield": 3,
				"attack": {"label": "苍玄天剑", "effect": "strike", "range": 1, "damage": 6},
				"arsenal": [
					{"id": "cangyuan_thunder", "label": "古坛惊雷斩", "effect": "uppercut", "range": 2, "damage": 6, "break_guard": true, "cooldown": 2},
				],
			},
			{
				"id": "ch2_guantao_master",
				"name": "宗师·余观涛",
				"short_name": "余观涛",
				"team": "enemy",
				"role": "raider",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 3],
				"hp": 32,
				"max_hp": 32,
				"attack": {"label": "青松沉劲", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "guantao_push", "label": "老剑压锋", "effect": "push", "range": 1, "damage": 5, "push_distance": 1, "cooldown": 2},
				],
			},
		],
	},
]

const NORTH_PASS_FINALE_STOP: Dictionary = {
	"id": "ch3_north_pass_finale",
	"num": 4,
	"title": "★ 终章合战 · 雁门北关赴援",
	"place": "雁门北关 · 风雪城头",
	"stage_id": "stage_north_pass_snow",
	"hour": "辰时",
	"recommended_comp": "hongying",
	"recommended_label": "祝红缨 × 萧止戈 × 莫笑生",
	"boss": "塞外铁兵统领 × 朝堂权贵密使（3 敌大阵）",
	"pre_scene": "story_ch3_north_pass_pre",
	"post_scene": "story_ch3_north_pass_post",
	"reward_silver": 320,
	"title_award": "山河脊梁",
	"round_limit": 12,
	"terrain_rule": "【场地玄机 · 雁门雪墙】城墙后方减伤 +1，萧止戈前压挡箭、莫笑生破暗使！",
	"ringside_dispatch": "全线赴援：花千络护送天蚕丝冬甲抵关，司徒清墨、厉苍崖、苍澜客与赤松子同守后山剑路，柳千盏、沈秋水与裴清辞亦自双城驰援。",
	"cast_ids": ["hongying", "ally_xiaozhige", "ally_moxiaosheng", "chuxi"],
	"hint": "四人并肩镇关！萧止戈护关抗伤、莫笑生侧击断招、主角携双城红颜直取塞外统领！",
	"open_log": "【北境终章合战】雁门北关风雪漫天！归正守关的萧止戈与奇袭助阵的莫笑生随你并肩迎击塞外铁兵与朝堂密使！",
	"win_msg": "北境铁兵退散！萧止戈柱剑笑望朝阳，莫笑生扯碎密函，群侠终守住这片山河脊梁！",
	"obstacles": [[2, 0], [3, 4]],
	"barricades": [{"id": "wooden_gate", "name": "北关守关木栅", "pos": [2, 2], "hp": 10, "max_hp": 10}],
	"extra_allies": [
		{
			"id": "ally_xiaozhige",
			"name": "萧止戈",
			"short_name": "萧止戈",
			"team": "player",
			"pos": [1, 1],
			"hp": 38,
			"max_hp": 38,
			"shield": 2,
			"power": 6,
		},
		{
			"id": "ally_moxiaosheng",
			"name": "莫笑生",
			"short_name": "莫笑生",
			"team": "player",
			"pos": [1, 4],
			"hp": 30,
			"max_hp": 30,
			"power": 6,
		},
	],
	"enemies": [
		{
			"id": "north_iron_general",
			"name": "塞外铁兵统领",
			"short_name": "铁兵统领",
			"team": "enemy",
			"role": "commander",
			"weapon": "blade",
			"advances": true,
			"pos": [4, 2],
			"hp": 42,
			"max_hp": 42,
			"shield": 3,
			"attack": {"label": "塞外裂甲刀", "effect": "strike", "range": 1, "damage": 6},
			"arsenal": [
				{"id": "north_cleave", "label": "铁壁横扫", "effect": "push", "range": 1, "damage": 6, "push_distance": 1, "cooldown": 2},
				{"id": "north_storm", "label": "寒风突阵", "effect": "uppercut", "range": 2, "damage": 7, "break_guard": true, "cooldown": 2},
			],
		},
		{
			"id": "north_heavy_vanguard",
			"name": "北境重甲铁盾",
			"short_name": "重甲盾卫",
			"team": "enemy",
			"role": "vanguard",
			"weapon": "blade",
			"advances": true,
			"pos": [4, 3],
			"hp": 30,
			"max_hp": 30,
			"shield": 2,
			"attack": {"label": "铁盾压击", "effect": "push", "range": 1, "damage": 5},
		},
		{
			"id": "court_corrupt_envoy",
			"name": "朝堂权贵密使",
			"short_name": "朝堂密使",
			"team": "enemy",
			"role": "ranged",
			"weapon": "staff",
			"advances": true,
			"pos": [5, 1],
			"hp": 26,
			"max_hp": 26,
			"attack": {"label": "密诏暗箭", "effect": "pierce", "range": 3, "damage": 5},
		},
	],
}


static func find_stop(stop_id: String) -> Dictionary:
	if stop_id == "ch3_north_pass_finale":
		return NORTH_PASS_FINALE_STOP.duplicate(true)
	for s: Dictionary in STOPS:
		if str(s.get("id", "")) == stop_id:
			return s.duplicate(true)
	return {}


static func load_progress(path := SAVE_PATH) -> Dictionary:
	var out := {"cleared": [], "finale_seen": false}
	if not FileAccess.file_exists(path):
		return out
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return out
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		var raw_c: Variant = (parsed as Dictionary).get("cleared", [])
		if raw_c is Array:
			out["cleared"] = (raw_c as Array).duplicate()
		out["finale_seen"] = bool((parsed as Dictionary).get("finale_seen", false))
	return out


static func save_progress(data: Dictionary, path := SAVE_PATH) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()


static func cleared_count(prog: Dictionary) -> int:
	var arr: Array = prog.get("cleared", []) as Array
	var n := 0
	for s: Dictionary in STOPS:
		if str(s["id"]) in arr:
			n += 1
	return n


static func is_stop_won(stop_id: String, prog: Dictionary) -> bool:
	return stop_id in (prog.get("cleared", []) as Array)


static func is_stop_unlocked(stop_id: String, prog: Dictionary, free_practice := true) -> bool:
	if free_practice:
		return true
	match stop_id:
		"ch3_round1_blade_sect":
			return true
		"ch3_round2_jiangnan_alliance":
			return is_stop_won("ch3_round1_blade_sect", prog)
		"ch3_round3_grandmaster":
			return is_stop_won("ch3_round2_jiangnan_alliance", prog)
		"ch3_north_pass_finale":
			return is_stop_won("ch3_round3_grandmaster", prog) or bool(Chapter2Director.load_progress().get("tianheng_summit_won", false))
	return false


static func record_round_win(stop_id: String, path := SAVE_PATH) -> Dictionary:
	var prog := load_progress(path)
	var arr: Array = (prog.get("cleared", []) as Array).duplicate()
	var first_win := not (stop_id in arr)
	if first_win:
		arr.append(stop_id)
	prog["cleared"] = arr
	save_progress(prog, path)
	return {"first_win": first_win, "progress": prog}


static func year_bond_cheer_for(state: Dictionary, comp_id := "") -> Dictionary:
	if state.is_empty():
		return {"active": false, "atk_bonus": 0, "qi_bonus": 0, "total_bonds": 0, "title": "", "cheer_line": "", "bonus_desc": ""}
	var flags := state.get("flags", {}) as Dictionary
	var is_year := MonthDirector.is_year_mode(state) or bool(flags.get("year_graduated", false))
	var counts := {}
	var total_bonds := 0
	var best_cid := "tinglan"
	var best_cnt := -1
	for cid: String in ["tinglan", "xiaotang", "yunzhou"]:
		var c_n := MonthDirector.completed_year_bond_count(state, cid)
		counts[cid] = c_n
		total_bonds += c_n
		if c_n > best_cnt:
			best_cnt = c_n
			best_cid = cid
	var active := is_year or total_bonds > 0 or bool(flags.get("month_graduated", false))
	if not active:
		return {"active": false, "atk_bonus": 0, "qi_bonus": 0, "total_bonds": 0, "title": "", "cheer_line": "", "bonus_desc": ""}
	var focus_cid := comp_id if not comp_id.is_empty() else best_cid
	var atk_bonus := 1 if (total_bonds >= 2 or bool(flags.get("year_graduated", false))) else 0
	var qi_bonus := 15
	var cheers := {
		"tinglan": "沈听岚长剑出鞘半寸：「从蜀山踏雪到中原高台，今天这一阵，我们依旧左右同进！」",
		"xiaotang": "唐小棠扬起药囊含笑抬眼：「三山十派的车轮战又如何？有我给你们护脉续气，尽管放手出招！」",
		"yunzhou": "顾云舟合扇微笑：「一年春夏磨出的合契，今天正好借中原群侠的剑，试它个剑意尽展。」",
	}
	return {
		"active": true,
		"focus_comp": focus_cid,
		"atk_bonus": atk_bonus,
		"qi_bonus": qi_bonus,
		"total_bonds": total_bonds,
		"title": "★ 蜀山四季同修共鸣 · 同门高台助阵（已结情义 %d 幕）" % total_bonds,
		"cheer_line": str(cheers.get(focus_cid, cheers["tinglan"])),
		"bonus_desc": "大会增益：全员起手真气 +%d · 主角攻击 +%d" % [qi_bonus, atk_bonus],
	}


static func resolve_north_pass_route(state: Dictionary) -> String:
	var fl: Dictionary = state.get("flags", {}) as Dictionary
	if fl.is_empty():
		return "righteous"
	var rs: RefCounted = RomanceStateCls.from_flags(fl)
	if rs == null:
		return "righteous"
	var ev: Dictionary = rs.call("evaluate") as Dictionary
	return str(ev.get("effective_route", "righteous"))


static func make_ch3_board(chapter: Dictionary, stop_id: String, state: Dictionary = {}, free_practice := true, use_recommended_comp := true) -> CourtyardHumanRules:
	var spec := find_stop(stop_id)
	if spec.is_empty():
		return null
	var rel := str(chapter.get("courtyard_human_encounter", "res://games/shu_chapter1/courtyard_human_encounter.json"))
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(rel))
	if not (parsed is Dictionary):
		return null
	var definition: Dictionary = (parsed as Dictionary).duplicate(true)
	var r_lim := int(spec.get("round_limit", 9))
	var np_route := resolve_north_pass_route(state) if stop_id == "ch3_north_pass_finale" else "righteous"
	definition["id"] = stop_id
	definition["round_limit"] = r_lim
	definition["obstacles"] = (spec.get("obstacles", [[2, 0], [3, 4]]) as Array).duplicate(true)
	if np_route == "opera":
		definition["barricades"] = [{"id": "wooden_gate", "name": "烧焦敌营木拒马", "pos": [2, 2], "hp": 3, "max_hp": 3}]
	else:
		definition["barricades"] = (spec.get("barricades", []) as Array).duplicate(true)
	var pres := {
		"title": "中原武林大会 · " + str(spec.get("title", "")),
		"win": str(spec.get("win_msg", "大胜破阵！")),
		"loss": "大会切磋暂且退阵，整顿剑印经脉后可再登高台！",
		"open_log": str(spec.get("open_log", "")),
	}
	if np_route == "iron":
		pres = {
			"title": "雁门北关 · 孤锋独剑镇关（岔路甲）",
			"win": "铁锋连斩强敌，敌军溃散，城头却只剩天衡铁卫无声跪迎。",
			"loss": "强袭受挫退返中军整兵，重整剑势再破雁门！",
			"open_log": "【孤锋独剑】昔日同道已尽数退开阵外。你独提重锋立于雪关正中，剑势暴涨而四下死寂——此战无人并肩，唯有以绝对之力强压全关！",
		}
	elif np_route == "opera":
		pres = {
			"title": "雁门北关 · 双面奇袭敌营（岔路乙）",
			"win": "奇袭痛快淋漓，敌营主旗应声而断——回首关城却已被野火吞去半边。",
			"loss": "奇袭暂退暗巷重振，整顿双面丝线杀招后再入夜营！",
			"open_log": "【双面奇袭】你与莫笑生戴起双副白瓷笑面弃守侧翼、直扑敌营中军！丝线合击凌厉无匹，身后城门却已亮起滚滚火光！",
		}
	definition["presentation"] = pres

	var rec_comp := str(spec.get("recommended_comp", "tinglan"))
	var new_units: Array = []
	for u: Variant in (definition.get("units", []) as Array):
		if not (u is Dictionary):
			continue
		var ud := (u as Dictionary).duplicate(true)
		if str(ud.get("team", "")) == "player":
			if np_route == "iron" and new_units.size() >= 1:
				continue
			if new_units.size() == 1:
				if np_route == "opera":
					ud["id"] = "ally_moxiaosheng"
					ud["name"] = "莫笑生"
				elif use_recommended_comp:
					ud["id"] = rec_comp
			new_units.append(ud)
	if np_route == "righteous":
		for au: Variant in (spec.get("extra_allies", []) as Array):
			if au is Dictionary:
				new_units.append((au as Dictionary).duplicate(true))
	for eu: Variant in (spec.get("enemies", []) as Array):
		if eu is Dictionary:
			new_units.append((eu as Dictionary).duplicate(true))
	definition["units"] = new_units
	if stop_id == "ch3_north_pass_finale":
		if np_route == "iron":
			definition["mechanisms"] = [
				{"id": "gate_iron_deadbolt", "name": "城门千斤断闸栓", "pos": [2, 1], "effect_kind": "sluice_wedge"},
			]
		elif np_route == "opera":
			definition["mechanisms"] = [
				{"id": "camp_fire_wedge_a", "name": "敌营火油木楔", "pos": [2, 1], "effect_kind": "fire_wedge"},
				{"id": "camp_fire_wedge_b", "name": "粮道引火暗桩", "pos": [3, 3], "effect_kind": "fire_wedge"},
			]
		else:
			definition["mechanisms"] = [
				{"id": "culvert_wedge_west", "name": "西涵洞逆木楔", "pos": [2, 1], "effect_kind": "sluice_wedge"},
				{"id": "culvert_wedge_east", "name": "东水门死闸楔", "pos": [3, 3], "effect_kind": "sluice_wedge"},
			]

	var board: CourtyardHumanRules = WentianRules.new() if stop_id == "ch3_north_pass_finale" else CourtyardHumanRules.new()
	board.cover_available = (np_route != "iron")
	board.record_opening = true
	board.record_south_blocks = (np_route != "iron")
	board.record_review = true
	if not board.configure(definition).ok:
		return null
	board.set_meta("spar_id", stop_id)
	if np_route == "iron":
		board.deploy_count = 1

	var prof := BuildSystem.compute_combat_profile(state, free_practice)
	if not free_practice and np_route == "righteous":
		var yc3 := year_bond_cheer_for(state, rec_comp if use_recommended_comp else "")
		if bool(yc3.get("active", false)):
			prof["bonus_power"] = int(prof.get("bonus_power", 0)) + int(yc3.get("atk_bonus", 0))
			prof["start_qi"] = mini(100, int(prof.get("start_qi", 65)) + int(yc3.get("qi_bonus", 0)))
	var dcity := CityMilestones.dual_city_tournament_bonus()
	if bool(dcity.get("active", false)) and np_route == "righteous":
		prof["bonus_hp"] = int(prof.get("bonus_hp", 0)) + int(dcity.get("hp_bonus", 0))
		prof["start_qi"] = mini(100, int(prof.get("start_qi", 65)) + int(dcity.get("qi_bonus", 0)))
	if np_route == "iron":
		prof["bonus_power"] = int(prof.get("bonus_power", 0)) + 4
		prof["bonus_hp"] = int(prof.get("bonus_hp", 0)) + 14
		prof["damage_reduction"] = int(prof.get("damage_reduction", 0)) + 1
		prof["start_qi"] = 100
	elif np_route == "opera":
		prof["bonus_power"] = int(prof.get("bonus_power", 0)) + 3
		prof["start_qi"] = 100
		prof["companion_id"] = "ally_moxiaosheng"
		prof["companion_name"] = "莫笑生"
		prof["companion_unit_name"] = "莫笑生"
		prof["companion_reach"] = 2
	elif use_recommended_comp:
		prof["companion_id"] = rec_comp
		for cmp: Dictionary in BuildSystem.COMPANIONS:
			if str(cmp["id"]) == rec_comp:
				prof["companion_name"] = str(cmp["name"])
				prof["companion_unit_name"] = str(cmp["unit_name"])
				prof["companion_reach"] = int(cmp["reach"])
				break
	BuildSystem.apply_profile_to_board(board, prof)

	if np_route == "iron" and not board.units.is_empty():
		board.units[0]["sword_shield"] = int(board.units[0].get("sword_shield", 0)) + 3
	elif np_route == "opera" and board.units.size() > 1:
		board.units[1]["hp"] = 34
		board.units[1]["max_hp"] = 34
		board.units[1]["power"] = 9
		board.units[1]["sword_shield"] = 1
	elif np_route == "righteous":
		var a_defs: Array = spec.get("extra_allies", []) as Array
		for uidx_a: int in range(board.units.size()):
			var bu_a: Dictionary = board.units[uidx_a]
			var bu_id := str(bu_a.get("id", ""))
			for adef_v: Variant in a_defs:
				if adef_v is Dictionary and str((adef_v as Dictionary).get("id", "")) == bu_id:
					var adef := adef_v as Dictionary
					if adef.has("shield"):
						bu_a["sword_shield"] = int(adef.get("shield", 0))
					if adef.has("hp"):
						bu_a["hp"] = int(adef.get("hp", 30))
						bu_a["max_hp"] = int(adef.get("max_hp", 30))
	var e_defs: Array = spec.get("enemies", []) as Array
	var e_cursor := 0
	for uidx: int in range(board.units.size()):
		var bu: Dictionary = board.units[uidx]
		if int(bu.get("team", 0)) == 1 and e_cursor < e_defs.size():
			var edef: Dictionary = e_defs[e_cursor] as Dictionary
			if edef.has("shield"):
				bu["sword_shield"] = int(edef.get("shield", 0))
			e_cursor += 1
	board.beat_limit = r_lim
	board.set_meta("ch3_stop_id", stop_id)
	if stop_id == "ch3_north_pass_finale":
		board.set_meta("north_pass_route", np_route)
		board.set_meta("sanctum_trial_kind", "north_pass")
	board.set_meta("scenic_stage_id", str(spec.get("stage_id", ScenicStage.stage_id_for_battle(stop_id))))
	return board
