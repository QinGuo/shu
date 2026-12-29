extends RefCounted
class_name ShushanAchievementsDirector

## 「蜀山功业碑」十项江湖成就里程碑追踪与持久化（user://shu_achievements_v1.json）。

const SAVE_PATH := "user://shu_achievements_v1.json"
const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const Chapter2Dir := preload("res://scripts/chapter1/chapter2_director.gd")
const PuzzleDir := preload("res://scripts/chapter1/shushan_puzzle_director.gd")
const Chapter3Dir := preload("res://scripts/chapter1/chapter3_assembly_director.gd")
const MonthDirector := preload("res://scripts/chapter1/xiake_month_director.gd")
const CityMilestones := preload("res://scripts/chapter1/city_exploration_milestones.gd")

const ENSEMBLE_SCENE_IDS: Array[String] = [
	"story_ensemble_three_blades_night",
	"story_ensemble_secret_keepers",
	"story_ensemble_wanli_scabbard",
]
const ALL_ENSEMBLE_SCENE_IDS: Array[String] = [
	"story_ensemble_three_blades_night",
	"story_ensemble_secret_keepers",
	"story_ensemble_wanli_scabbard",
	"story_ensemble_umbrella_and_wine",
	"story_ensemble_qingcheng_embers",
]

const ACHIEVEMENTS: Array[Dictionary] = [
	{"id": "ach_first_win", "title": "初阵试锋", "desc": "胜出任意一场 3D 手操战棋对局", "reward": "称号：蜀山新锐"},
	{"id": "ach_flawless", "title": "不动如松", "desc": "以高气血（80% 以上）完胜一场战局", "reward": "称号：青松剑骨"},
	{"id": "ach_swift_clear", "title": "疾风破阵", "desc": "三回合内（<= 3 拍）闪电清场取胜", "reward": "称号：疾风快剑"},
	{"id": "ach_shatter_master", "title": "破势高手", "desc": "累计在战棋中破招或碎盾达 3 次以上", "reward": "称号：识破百招"},
	{"id": "ach_forge_insc", "title": "名匠刻印", "desc": "在成都或杭州铺面炼成任意一枚随身剑印", "reward": "称号：锦官剑印"},
	{"id": "ach_bond_awaken", "title": "同门合璧", "desc": "完成任意一位同门情义演剧并觉醒二阶合击", "reward": "称号：双剑齐名"},
	{"id": "ach_puzzle_clear", "title": "残局初通", "desc": "破开「蜀山残局谱」任意一局", "reward": "称号：问心棋客"},
	{"id": "ach_puzzle_all", "title": "五局全破", "desc": "全破「蜀山残局谱」全部 5 关定格战棋", "reward": "称号：残局宗师"},
	{"id": "ach_ch2_clear", "title": "出蜀留名", "desc": "在第二章「出蜀入江湖」连破成都、杭州、苍玄三关", "reward": "称号：江湖扬名"},
	{"id": "ach_ch3_champion", "title": "中原剑首", "desc": "全破第三章「中原武林大会」三场名宿决战", "reward": "称号：当代剑首"},
	{"id": "ach_grandmaster_clear", "title": "无双剑宗", "desc": "在「无双剑宗」难度下胜出任意一场 3D 战棋", "reward": "称号：无双剑宗"},
	{"id": "ach_secret_saint_boss", "title": "问鼎剑心", "desc": "胜出二周目隐境「蜀山剑心问鼎」终试", "reward": "称号：问鼎剑首"},
	{"id": "ach_year_graduate", "title": "岁终问剑", "desc": "完成「蜀山一年养成」十二月历程并出山", "reward": "称号：岁寒剑客"},
	{"id": "ach_four_seasons_bonds", "title": "四季同心", "desc": "在一年养成中累计完成至少 4 幕同门四季情义", "reward": "称号：四季知交"},
	{"id": "ach_six_arts_master", "title": "六艺通明", "desc": "在蜀山六艺中累计精进精通至少 3 项技艺", "reward": "称号：六艺宗师"},
	{"id": "ach_dual_city_explorer", "title": "双城行者", "desc": "在成都与杭州双城累计达成至少 3 项游历里程碑", "reward": "称号：双城名士"},
	{"id": "ach_chuxi_qinglan", "title": "伞剑晴澜", "desc": "完成杭州林楚汐「听雨破相」或西湖终幕情义", "reward": "称号：西湖执伞人"},
	{"id": "ach_hongying_ginkgo", "title": "赤卫银杏", "desc": "完成成都祝红缨「锦里并肩」或银杏终幕情义", "reward": "称号：锦里护锋客"},
	{"id": "ach_mo_unmask", "title": "青城卸面", "desc": "于天衡绝顶或论剑塔六层击破残戏客莫笑生", "reward": "称号：破相剑心"},
	{"id": "ach_xiao_zhige", "title": "止戈问道", "desc": "胜出天衡绝顶「归寂封剑」双煞决战", "reward": "称号：止戈剑宗"},
	{"id": "ach_north_pass_guardian", "title": "山河脊梁", "desc": "胜出第三章「雁门北关赴援」四人终章合战", "reward": "称号：雁门剑首"},
	{"id": "ach_sandbox_all9_master", "title": "九阵演武通", "desc": "在自由演武沙盘胜出全部 9 套守阵首领（含雁门铁兵）", "reward": "称号：九阵剑首"},
	{"id": "ach_theatre_chronicler", "title": "江湖戏本录", "desc": "在剧情剧场阅历至少 3 幕演剧并开启前情对白回看", "reward": "称号：戏台知音"},
	{"id": "ach_ensemble_all3", "title": "松崖夜话", "desc": "阅毕全部 3 幕人物群像合演（松崖三剑 / 藏经斋 / 万里桥）", "reward": "称号：群像知心"},
	{"id": "ach_ensemble_all5", "title": "五幕群像录", "desc": "阅毕全部 5 幕人物群像宿命合演（含听雨伞与红缨酒 / 青城残火夜）", "reward": "称号：江湖知命人"},
]


static func _newly_unlocked_titles(before_ids: Array, after_ids: Array) -> Array[String]:
	var newly: Array[String] = []
	for aid_v: Variant in after_ids:
		var aid := str(aid_v)
		if not (aid in before_ids):
			for ad: Dictionary in ACHIEVEMENTS:
				if str(ad["id"]) == aid:
					newly.append(str(ad["title"]))
					break
	return newly


static func load_records(path := SAVE_PATH) -> Dictionary:
	var out := {
		"wins": 0,
		"flawless_wins": 0,
		"swift_wins": 0,
		"total_breaks": 0,
		"unlocked_ids": [],
		"equipped_title_id": "",
		"sandbox_cleared_squads": [],
		"theatre_scenes_viewed": [],
		"theatre_history_opened": false,
		"battle_stars": {},
		"three_star_battles": 0,
	}
	if not FileAccess.file_exists(path):
		return out
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return out
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		for k: Variant in (parsed as Dictionary).keys():
			out[k] = (parsed as Dictionary)[k]
	return out


static func save_records(data: Dictionary, path := SAVE_PATH) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()


static func record_battle_feats(summary: Dictionary, path := SAVE_PATH) -> Array[String]:
	var rec := load_records(path)
	var before_ids: Array = (rec.get("unlocked_ids", []) as Array).duplicate()
	var brk := int(summary.get("charge_breaks", 0))
	rec["total_breaks"] = int(rec.get("total_breaks", 0)) + brk
	if bool(summary.get("won", false)):
		rec["wins"] = int(rec.get("wins", 0)) + 1
		if float(summary.get("hp_ratio", 0.0)) >= 0.80:
			rec["flawless_wins"] = int(rec.get("flawless_wins", 0)) + 1
		if int(summary.get("rounds", 99)) <= 3:
			rec["swift_wins"] = int(rec.get("swift_wins", 0)) + 1
	var uids: Array = (rec.get("unlocked_ids", []) as Array).duplicate()
	if int(rec.get("wins", 0)) >= 1 and not ("ach_first_win" in uids):
		uids.append("ach_first_win")
	if int(rec.get("flawless_wins", 0)) >= 1 and not ("ach_flawless" in uids):
		uids.append("ach_flawless")
	if int(rec.get("swift_wins", 0)) >= 1 and not ("ach_swift_clear" in uids):
		uids.append("ach_swift_clear")
	if int(rec.get("total_breaks", 0)) >= 3 and not ("ach_shatter_master" in uids):
		uids.append("ach_shatter_master")
	if bool(summary.get("won", false)) and str(summary.get("difficulty", "")) == "grandmaster" and not ("ach_grandmaster_clear" in uids):
		uids.append("ach_grandmaster_clear")
	if bool(summary.get("won", false)) and str(summary.get("spar_id", "")) == "spar_ngplus_sword_saint" and not ("ach_secret_saint_boss" in uids):
		uids.append("ach_secret_saint_boss")
	rec["unlocked_ids"] = uids
	save_records(rec, path)
	return _newly_unlocked_titles(before_ids, uids)


static func claim_battle_star_reward(summary: Dictionary, path := SAVE_PATH) -> Dictionary:
	var won := bool(summary.get("won", false))
	var stars := 0
	for ch_v: Variant in (summary.get("challenges", []) as Array):
		if ch_v is Dictionary and bool((ch_v as Dictionary).get("done", false)):
			stars += 1
	if bool(summary.get("is_puzzle", false)) or bool(summary.get("is_tutorial", false)) or not won:
		return {
			"stars": stars,
			"prev_best": 0,
			"new_best": stars,
			"bonus_silver": 0,
			"first_3star": false,
			"three_star_total": 0,
			"label": "",
		}
	var bkey := str(summary.get("spar_id", "")).strip_edges()
	if bkey.is_empty():
		bkey = str(summary.get("stage_id", "")).strip_edges()
	if bkey.is_empty():
		bkey = str(summary.get("stage_title", "general_duel")).strip_edges()
	var rec := load_records(path)
	var star_map: Dictionary = (rec.get("battle_stars", {}) as Dictionary).duplicate(true)
	var prev_best := int(star_map.get(bkey, 0))
	var new_best := maxi(prev_best, stars)
	var tier_now := 28 if stars >= 3 else (12 if stars == 2 else 0)
	var tier_prev := 28 if prev_best >= 3 else (12 if prev_best == 2 else 0)
	var bonus_silver := maxi(0, tier_now - tier_prev)
	if bonus_silver == 0 and stars >= 3 and not bool(summary.get("all_arts_practice", false)):
		bonus_silver = 6
	var first_3star := (stars >= 3 and prev_best < 3)
	star_map[bkey] = new_best
	var total_3 := 0
	for v: Variant in star_map.values():
		if int(v) >= 3:
			total_3 += 1
	rec["battle_stars"] = star_map
	rec["three_star_battles"] = total_3
	save_records(rec, path)
	var label := ""
	if first_3star:
		label = "★ 三星满贯首成 · 侠道赏银 +%d 文（累计满星 %d 阵）" % [bonus_silver, total_3]
	elif bonus_silver > 0 and stars == 2:
		label = "★ 二星佳评达成 · 侠道赏银 +%d 文" % bonus_silver
	elif bonus_silver > 0:
		label = "★ 三星完美复战 · 侠道赏银 +%d 文" % bonus_silver
	return {
		"battle_key": bkey,
		"stars": stars,
		"prev_best": prev_best,
		"new_best": new_best,
		"bonus_silver": bonus_silver,
		"first_3star": first_3star,
		"three_star_total": total_3,
		"label": label,
	}


static func best_stars_for_battle(battle_key: String, path := SAVE_PATH) -> int:
	return int((load_records(path).get("battle_stars", {}) as Dictionary).get(battle_key, 0))


static func total_three_star_battles(path := SAVE_PATH) -> int:
	return int(load_records(path).get("three_star_battles", 0))


static func star_badge_text(stars: int) -> String:
	if stars <= 0:
		return ""
	var s := clampi(stars, 1, 3)
	return "★".repeat(s) + "〇".repeat(3 - s)


static func best_stars_from_map(star_map: Dictionary, keys: Array) -> int:
	var best := 0
	for k_v: Variant in keys:
		var ks := str(k_v).strip_edges()
		if not ks.is_empty():
			best = maxi(best, int(star_map.get(ks, 0)))
	return clampi(best, 0, 3)


static func best_stars_matching_from_map(star_map: Dictionary, prefix: String, suffix := "") -> int:
	var best := 0
	for k_v: Variant in star_map.keys():
		var ks := str(k_v)
		if (prefix.is_empty() or ks.begins_with(prefix)) and (suffix.is_empty() or ks.ends_with(suffix)):
			best = maxi(best, int(star_map.get(ks, 0)))
	return clampi(best, 0, 3)


static func record_sandbox_squad_win(squad_id: String, path := SAVE_PATH) -> Array[String]:
	if squad_id.is_empty():
		return []
	var rec := load_records(path)
	var before_ids: Array = (rec.get("unlocked_ids", []) as Array).duplicate()
	var uids: Array = before_ids.duplicate()
	var sqs: Array = (rec.get("sandbox_cleared_squads", []) as Array).duplicate()
	if not (squad_id in sqs):
		sqs.append(squad_id)
	rec["sandbox_cleared_squads"] = sqs
	if sqs.size() >= 9 and not ("ach_sandbox_all9_master" in uids):
		uids.append("ach_sandbox_all9_master")
	rec["unlocked_ids"] = uids
	save_records(rec, path)
	return _newly_unlocked_titles(before_ids, uids)



static func record_theatre_activity(scene_id: String, opened_history := false, path := SAVE_PATH) -> Array[String]:
	var rec := load_records(path)
	var before_ids: Array = (rec.get("unlocked_ids", []) as Array).duplicate()
	var uids: Array = before_ids.duplicate()
	var scenes: Array = (rec.get("theatre_scenes_viewed", []) as Array).duplicate()
	if not scene_id.is_empty() and not (scene_id in scenes):
		scenes.append(scene_id)
	rec["theatre_scenes_viewed"] = scenes
	var hist_ok := bool(rec.get("theatre_history_opened", false)) or opened_history
	rec["theatre_history_opened"] = hist_ok
	if scenes.size() >= 3 and hist_ok and not ("ach_theatre_chronicler" in uids):
		uids.append("ach_theatre_chronicler")
	var ens_c := 0
	for esid: String in ENSEMBLE_SCENE_IDS:
		if esid in scenes:
			ens_c += 1
	if ens_c >= ENSEMBLE_SCENE_IDS.size() and not ("ach_ensemble_all3" in uids):
		uids.append("ach_ensemble_all3")
	var ens5_c := 0
	for esid5: String in ALL_ENSEMBLE_SCENE_IDS:
		if esid5 in scenes:
			ens5_c += 1
	if ens5_c >= ALL_ENSEMBLE_SCENE_IDS.size() and not ("ach_ensemble_all5" in uids):
		uids.append("ach_ensemble_all5")
	rec["unlocked_ids"] = uids
	save_records(rec, path)
	return _newly_unlocked_titles(before_ids, uids)



static func evaluate_all(state: Dictionary = {}, free_practice := true, path := SAVE_PATH) -> Dictionary:
	var rec := load_records(path)
	var uids: Array = (rec.get("unlocked_ids", []) as Array).duplicate()
	var flags: Dictionary = BuildSystem.get_sandbox_flags() if (free_practice or state.is_empty()) else (state.get("flags", {}) as Dictionary)

	var any_insc := false
	for insc: Dictionary in BuildSystem.WEAPON_INSCRIPTIONS:
		if bool(flags.get(str(insc.get("flag", "")), false)):
			any_insc = true
			break
	if any_insc and not ("ach_forge_insc" in uids):
		uids.append("ach_forge_insc")

	var any_bond := false
	for cid: String in ["tinglan", "xiaotang", "yunzhou"]:
		if bool(flags.get("bond_oath_%s_done" % cid, false)):
			any_bond = true
			break
	if not any_bond and (bool(flags.get("heroine_chuxi_3_done", false)) or bool(flags.get("heroine_hongying_3_done", false))):
		any_bond = true
	if any_bond and not ("ach_bond_awaken" in uids):
		uids.append("ach_bond_awaken")

	var pz_c := PuzzleDir.cleared_count(PuzzleDir.load_progress())
	if pz_c >= 1 and not ("ach_puzzle_clear" in uids):
		uids.append("ach_puzzle_clear")
	if pz_c >= PuzzleDir.PUZZLES.size() and not ("ach_puzzle_all" in uids):
		uids.append("ach_puzzle_all")

	var ch2_prog := Chapter2Dir.load_progress()
	var ch3_prog := Chapter3Dir.load_progress()
	if Chapter2Dir.cleared_count(ch2_prog) >= 3 and not ("ach_ch2_clear" in uids):
		uids.append("ach_ch2_clear")

	if Chapter3Dir.cleared_count(ch3_prog) >= 3 and not ("ach_ch3_champion" in uids):
		uids.append("ach_ch3_champion")

	var sb_flags := BuildSystem.get_sandbox_flags()
	if (bool(ch2_prog.get("chuxi_duet_won", false)) or bool(flags.get("heroine_chuxi_3_done", false)) or bool(sb_flags.get("heroine_chuxi_3_done", false))) and not ("ach_chuxi_qinglan" in uids):
		uids.append("ach_chuxi_qinglan")
	if (bool(ch2_prog.get("hongying_duet_won", false)) or bool(flags.get("heroine_hongying_3_done", false)) or bool(sb_flags.get("heroine_hongying_3_done", false))) and not ("ach_hongying_ginkgo" in uids):
		uids.append("ach_hongying_ginkgo")
	var ng_cls: GDScript = load("res://scripts/chapter1/chapter1_ngplus.gd") as GDScript
	var leg_rec: Dictionary = (ng_cls.call("load_legacy") as Dictionary) if ng_cls != null else {}
	if (bool(ch2_prog.get("tianheng_summit_won", false)) or bool(flags.get("villain_moxiaosheng_4_done", false)) or bool(sb_flags.get("villain_moxiaosheng_4_done", false)) or int(leg_rec.get("tower_best_floor", 0)) >= 6) and not ("ach_mo_unmask" in uids):
		uids.append("ach_mo_unmask")
	if (bool(ch2_prog.get("tianheng_summit_won", false)) or bool(flags.get("villain_xiaozhige_4_done", false)) or bool(sb_flags.get("villain_xiaozhige_4_done", false))) and not ("ach_xiao_zhige" in uids):
		uids.append("ach_xiao_zhige")
	if (Chapter3Dir.is_stop_won("ch3_north_pass_finale", ch3_prog) or bool(flags.get("ch3_north_pass_won", false)) or bool(sb_flags.get("ch3_north_pass_won", false))) and not ("ach_north_pass_guardian" in uids):
		uids.append("ach_north_pass_guardian")
	if (bool(flags.get("spar_ngplus_sword_saint_won", false)) or bool(sb_flags.get("spar_ngplus_sword_saint_won", false))) and not ("ach_secret_saint_boss" in uids):
		uids.append("ach_secret_saint_boss")

	if (bool(flags.get("year_graduated", false)) or bool(sb_flags.get("year_graduated", false))) and not ("ach_year_graduate" in uids):
		uids.append("ach_year_graduate")

	var yb_cnt := MonthDirector.completed_year_bond_count({"flags": flags})
	if yb_cnt >= 4 and not ("ach_four_seasons_bonds" in uids):
		uids.append("ach_four_seasons_bonds")

	var arts_master_n := 0
	for art_k: String in ["herb", "tea", "sword", "forge", "calligraphy", "fishing"]:
		if bool(flags.get("art_%s_master" % art_k, false)):
			arts_master_n += 1
	if arts_master_n >= 3 and not ("ach_six_arts_master" in uids):
		uids.append("ach_six_arts_master")

	if CityMilestones.unlocked_count(CityMilestones.load_progress()) >= 3 and not ("ach_dual_city_explorer" in uids):
		uids.append("ach_dual_city_explorer")

	if (rec.get("sandbox_cleared_squads", []) as Array).size() >= 9 and not ("ach_sandbox_all9_master" in uids):
		uids.append("ach_sandbox_all9_master")

	if (rec.get("theatre_scenes_viewed", []) as Array).size() >= 3 and bool(rec.get("theatre_history_opened", false)) and not ("ach_theatre_chronicler" in uids):
		uids.append("ach_theatre_chronicler")

	var ens_eval_n := 0
	var viewed_list := rec.get("theatre_scenes_viewed", []) as Array
	for esid_e: String in ENSEMBLE_SCENE_IDS:
		if esid_e in viewed_list:
			ens_eval_n += 1
	if ens_eval_n >= ENSEMBLE_SCENE_IDS.size() and not ("ach_ensemble_all3" in uids):
		uids.append("ach_ensemble_all3")
	var ens5_eval_n := 0
	for esid5_e: String in ALL_ENSEMBLE_SCENE_IDS:
		if esid5_e in viewed_list:
			ens5_eval_n += 1
	if ens5_eval_n >= ALL_ENSEMBLE_SCENE_IDS.size() and not ("ach_ensemble_all5" in uids):
		uids.append("ach_ensemble_all5")

	if uids.size() != (rec.get("unlocked_ids", []) as Array).size():
		rec["unlocked_ids"] = uids
		save_records(rec, path)

	var eq_id := str(rec.get("equipped_title_id", ""))
	if not eq_id.is_empty() and not (eq_id in uids):
		eq_id = ""
	var eq_label := title_name_for(eq_id)

	var items: Array[Dictionary] = []
	var un_count := 0
	for ad: Dictionary in ACHIEVEMENTS:
		var aid := str(ad["id"])
		var ok := aid in uids
		if ok:
			un_count += 1
		var copy := ad.duplicate(true)
		copy["unlocked"] = ok
		copy["equipped"] = (ok and aid == eq_id)
		copy["title_name"] = title_name_for(aid)
		if aid == "ach_sandbox_all9_master":
			copy["progress_text"] = "进度：%d / 9 套敌阵" % mini(9, (rec.get("sandbox_cleared_squads", []) as Array).size())
		elif aid == "ach_theatre_chronicler":
			copy["progress_text"] = "进度：%d / 3 幕 · %s" % [
				mini(3, (rec.get("theatre_scenes_viewed", []) as Array).size()),
				"回看已启" if bool(rec.get("theatre_history_opened", false)) else "待启回看",
			]
		elif aid == "ach_ensemble_all3":
			copy["progress_text"] = "进度：%d / 3 幕合演" % ens_eval_n
		elif aid == "ach_ensemble_all5":
			copy["progress_text"] = "进度：%d / 5 幕合演" % ens5_eval_n
		items.append(copy)
	return {
		"unlocked_count": un_count,
		"total": ACHIEVEMENTS.size(),
		"items": items,
		"stats": rec,
		"equipped_title_id": eq_id,
		"equipped_title": eq_label,
	}


static func title_name_for(ach_id: String) -> String:
	if ach_id.is_empty():
		return ""
	for ad: Dictionary in ACHIEVEMENTS:
		if str(ad.get("id", "")) == ach_id:
			var rw := str(ad.get("reward", ""))
			if rw.begins_with("称号："):
				return rw.substr(3)
			return rw
	return ""


static func equipped_title_id(path := SAVE_PATH) -> String:
	var rec := load_records(path)
	var eq_id := str(rec.get("equipped_title_id", ""))
	if eq_id.is_empty():
		return ""
	var uids: Array = rec.get("unlocked_ids", []) as Array
	return eq_id if (eq_id in uids) else ""


static func equipped_title_label(path := SAVE_PATH) -> String:
	return title_name_for(equipped_title_id(path))


static func equip_title(ach_id: String, path := SAVE_PATH) -> Dictionary:
	var rec := load_records(path)
	if ach_id.is_empty():
		rec["equipped_title_id"] = ""
		save_records(rec, path)
		return {"ok": true, "equipped_title_id": "", "title": ""}
	var uids: Array = rec.get("unlocked_ids", []) as Array
	if not (ach_id in uids):
		return {"ok": false, "equipped_title_id": str(rec.get("equipped_title_id", "")), "title": ""}
	rec["equipped_title_id"] = ach_id
	save_records(rec, path)
	return {"ok": true, "equipped_title_id": ach_id, "title": title_name_for(ach_id)}
