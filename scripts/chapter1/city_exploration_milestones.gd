extends RefCounted
class_name CityExplorationMilestones

## 双城探索里程碑与赏格：
##   - 统计成都 / 杭州行旅坊市游历、风物故事、日志见闻与城中暗匣启封进度
##   - 达标即解锁专属名号并自动发放钱文、理解与心情加成，收录于「风物志 · 山川双城志」

const SAVE_PATH := "user://shu_city_milestones_v1.json"

const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const TreasureLayer := preload("res://scripts/chapter1/city_treasure_layer.gd")
const MonthDirector := preload("res://scripts/chapter1/xiake_month_director.gd")

const MILESTONES: Array[Dictionary] = [
	{
		"id": "cd_m1",
		"city": "chengdu",
		"title": "锦官初探 · 蜀道风物客",
		"req_text": "游历成都坊市至少 4 处（或见闻日志达 2 条）",
		"reward_text": "钱文 +60 · 理解 +1",
		"req_kind": "stops_or_journal",
		"stops": 4,
		"journal": 2,
		"silver": 60,
		"understanding": 1,
		"mood": 0,
	},
	{
		"id": "cd_m2",
		"city": "chengdu",
		"title": "万里茶市 · 锦江听书人",
		"req_text": "成都故事完结至少 2 段（或日志见闻达 4 条）",
		"reward_text": "钱文 +90 · 理解 +2",
		"req_kind": "stories_or_journal",
		"stories": 2,
		"journal": 4,
		"silver": 90,
		"understanding": 2,
		"mood": 0,
	},
	{
		"id": "cd_m3",
		"city": "chengdu",
		"title": "蜀城寻宝 · 锦匣藏玉客",
		"req_text": "寻得成都城中暗匣至少 2 处",
		"reward_text": "钱文 +120 · 心情 +12",
		"req_kind": "treasures",
		"treasures": 2,
		"silver": 120,
		"understanding": 0,
		"mood": 12,
	},
	{
		"id": "hz_m1",
		"city": "hangzhou",
		"title": "临安初游 · 西湖问柳客",
		"req_text": "游历杭州见闻日志至少 3 条（或触发城中机缘 3 项）",
		"reward_text": "钱文 +60 · 理解 +1",
		"req_kind": "hz_progress",
		"journal": 3,
		"flags": 3,
		"silver": 60,
		"understanding": 1,
		"mood": 0,
	},
	{
		"id": "hz_m2",
		"city": "hangzhou",
		"title": "烟雨南屏 · 湖山剑心客",
		"req_text": "杭州见闻日志至少 6 条（或城中标记达 6 项）",
		"reward_text": "钱文 +90 · 理解 +2",
		"req_kind": "hz_progress",
		"journal": 6,
		"flags": 6,
		"silver": 90,
		"understanding": 2,
		"mood": 0,
	},
	{
		"id": "hz_m3",
		"city": "hangzhou",
		"title": "钱塘探宝 · 灵泉得宝客",
		"req_text": "寻得杭州城中暗匣至少 2 处",
		"reward_text": "钱文 +120 · 心情 +12",
		"req_kind": "treasures",
		"treasures": 2,
		"silver": 120,
		"understanding": 0,
		"mood": 12,
	},
]


static func load_progress(save_path := SAVE_PATH) -> Dictionary:
	var base := {"unlocked": {}}
	if not FileAccess.file_exists(save_path):
		return base
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		return base
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		var u_raw: Variant = (parsed as Dictionary).get("unlocked", {})
		if u_raw is Dictionary:
			base["unlocked"] = (u_raw as Dictionary).duplicate(true)
	return base


static func save_progress(data: Dictionary, save_path := SAVE_PATH) -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()


static func claimed_treasure_count(city_id: String, state: Dictionary = {}, free_practice := true) -> int:
	var flags: Dictionary = BuildSystem.get_sandbox_flags() if (free_practice or state.is_empty()) else (state.get("flags", {}) as Dictionary)
	var cnt := 0
	for e_v: Variant in TreasureLayer.all_entries(city_id):
		if e_v is Dictionary and bool(flags.get(str((e_v as Dictionary).get("flag", "")), false)):
			cnt += 1
	return cnt


static func unlocked_count(progress: Dictionary, city_id: String = "") -> int:
	var um: Dictionary = progress.get("unlocked", {}) as Dictionary
	var n := 0
	for m: Dictionary in MILESTONES:
		if not city_id.is_empty() and str(m.get("city", "")) != city_id:
			continue
		if bool(um.get(str(m.get("id", "")), false)):
			n += 1
	return n


static func _meets(m: Dictionary, summary: Dictionary, treasures_n: int) -> bool:
	var rk := str(m.get("req_kind", ""))
	var stops := int(summary.get("visited_stops", 0))
	var stories := int(summary.get("stories_closed", 0))
	var journal := int(summary.get("journal_entries", 0))
	var fl := int(summary.get("flags_true", 0))
	match rk:
		"stops_or_journal":
			return stops >= int(m.get("stops", 4)) or journal >= int(m.get("journal", 2))
		"stories_or_journal":
			return stories >= int(m.get("stories", 2)) or journal >= int(m.get("journal", 4))
		"hz_progress":
			return journal >= int(m.get("journal", 3)) or fl >= int(m.get("flags", 3))
		"treasures":
			return treasures_n >= int(m.get("treasures", 2))
	return false


static func evaluate_and_claim(city_id: String, summary: Dictionary, state: Dictionary = {}, free_practice := true, save_path := SAVE_PATH) -> Dictionary:
	var prog := load_progress(save_path)
	var um: Dictionary = (prog.get("unlocked", {}) as Dictionary).duplicate(true)
	var tr_n := claimed_treasure_count(city_id, state, free_practice)
	var newly: Array[Dictionary] = []
	for m: Dictionary in MILESTONES:
		if str(m.get("city", "")) != city_id:
			continue
		var mid := str(m.get("id", ""))
		if bool(um.get(mid, false)):
			continue
		if _meets(m, summary, tr_n):
			um[mid] = true
			newly.append(m)
			var silv := int(m.get("silver", 0))
			var und := int(m.get("understanding", 0))
			var mood := int(m.get("mood", 0))
			if silv != 0:
				BuildSystem.add_stat(state, "silver", silv, free_practice or state.is_empty())
			if und != 0:
				BuildSystem.add_stat(state, "understanding", und, free_practice or state.is_empty())
			if mood != 0:
				BuildSystem.add_stat(state, "mood", mood, free_practice or state.is_empty())
	if not newly.is_empty():
		prog["unlocked"] = um
		save_progress(prog, save_path)
	var titles: Array[String] = []
	for nm: Dictionary in newly:
		titles.append(str(nm.get("title", "")))
	return {
		"newly_unlocked": newly,
		"titles": titles,
		"progress": prog,
	}


static func companion_city_note(city_id: String, state: Dictionary = {}, free_practice := true) -> Dictionary:
	var flags: Dictionary = BuildSystem.get_sandbox_flags() if (free_practice or state.is_empty()) else (state.get("flags", {}) as Dictionary)
	var comp_id := BuildSystem.active_companion_id(flags)
	if not BuildSystem.is_companion_unlocked(comp_id, state, free_practice):
		comp_id = "tinglan"
	var cname := "沈听岚"
	for cmp: Dictionary in BuildSystem.COMPANIONS:
		if str(cmp.get("id", "")) == comp_id:
			cname = str(cmp.get("unit_name", cname))
			break
	var bond_n := MonthDirector.completed_year_bond_count({"flags": flags}, comp_id)
	var is_year := MonthDirector.is_year_mode({"flags": flags}) or bool(flags.get("year_graduated", false))
	var boosted := bond_n >= 1 or is_year
	var is_cd := (city_id == "chengdu")
	var banter_lines := {
		"tinglan_cd_boost": "沈听岚并肩行过锦官长街：「从蜀山霜雪一路同行到这里，万里桥畔的刀风剑气，你我一起去看看。」",
		"tinglan_cd_base": "沈听岚按剑随行万里桥畔：「锦官城人声热闹，坊市暗藏高人，咱们细细走一遍。」",
		"tinglan_hz_boost": "沈听岚望向西湖烟柳微微笑道：「山外竟有这般温润水墨风光，走吧，断桥听剑楼前我仍守你左翼。」",
		"tinglan_hz_base": "沈听岚立在断桥微风里颔首：「江南剑路轻灵多变，咱们在湖畔茶坊先打听些消息。」",
		"xiaotang_cd_boost": "唐小棠轻拍百草药箱笑道：「一年山居练出的辨药手艺终于派上大用场啦，成都茶肆与药铺都带我逛一逛！」",
		"xiaotang_cd_base": "唐小棠东张西望笑道：「锦官城满街都是竹叶青茶香与蜀绣铺子，咱们先去坊市淘点好东西！」",
		"xiaotang_hz_boost": "唐小棠指着龙井茶山眉眼弯弯：「比蜀山后山还清灵的雨前新芽呢！游历见闻攒够了，大会定更稳当。」",
		"xiaotang_hz_base": "唐小棠提着小药囊雀跃道：「听闻杭州河坊有古方良药，咱们顺着湖堤一路找过去吧！」",
		"yunzhou_cd_boost": "顾云舟展扇轻点锦江舆图：「四季棋谱收尽，这锦官五十四坊正合以游历作布局，且看今日有何机缘。」",
		"yunzhou_cd_base": "顾云舟合扇一笑：「成都织坊与货栈之间藏着不少风物线索，咱们沿街多听几段掌故。」",
		"yunzhou_hz_boost": "顾云舟看着烟雨孤山吟道：「钱塘十景入画，正好添进你我下山后的江湖见闻录里，破局再增三分胜算。」",
		"yunzhou_hz_base": "顾云舟抬袖指点画舫码头：「西湖文风最盛，书坊墨肆里说不定有失传剑谱残页。」",
	}
	var key := "%s_%s_%s" % [comp_id, ("cd" if is_cd else "hz"), ("boost" if boosted else "base")]
	var silver_pct := 20 if boosted else 0
	var city_cn := "成都 · 锦官坊市" if is_cd else "杭州 · 临安西湖"
	var headline := "%s 同门伴游 · %s" % [cname, city_cn]
	var bonus_desc := ("已承四季情义（%d 幕）：里程碑赏银 +25 文 · 双城底蕴计入第三章大会" % bond_n) if boosted else "双城游历见闻可累积里程碑并汇入第三章武林大会"
	return {
		"active": true,
		"city_id": city_id,
		"companion_id": comp_id,
		"companion_name": cname,
		"bond_count": bond_n,
		"silver_boost_pct": silver_pct,
		"headline": headline,
		"banter": str(banter_lines.get(key, banter_lines["tinglan_cd_base"])),
		"bonus_desc": bonus_desc,
	}


static func dual_city_tournament_bonus(progress: Dictionary = {}) -> Dictionary:
	var prog := progress if not progress.is_empty() else load_progress()
	var cnt := unlocked_count(prog)
	var hp_b := 4 if cnt >= 2 else 0
	var qi_b := 10 if cnt >= 3 else 0
	return {
		"active": cnt >= 2,
		"count": cnt,
		"hp_bonus": hp_b,
		"qi_bonus": qi_b,
		"desc": "★ 双城游历底蕴（已达 %d 项里程碑）：中原大会全员气血 +%d · 起手真气 +%d" % [cnt, hp_b, qi_b],
	}
