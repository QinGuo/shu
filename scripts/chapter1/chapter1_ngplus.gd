extends RefCounted

## 《蜀道侠客行》二周目传承与「第二章 · 出蜀入江湖」尾声叙事。
## 使用 user://shu_chapter1_ngplus.json 记录通关次数、可继承钱文与跨派武学标记。

const LEGACY_PATH := "user://shu_chapter1_ngplus.json"
const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const Chapter3Dir := preload("res://scripts/chapter1/chapter3_assembly_director.gd")


static func load_legacy(path := LEGACY_PATH) -> Dictionary:
	var out := {
		"clears": 0,
		"carry_silver": 0,
		"best_ending": "",
		"blade_unlocked": false,
		"palm_unlocked": false,
		"fan_unlocked": false,
		"tower_best_floor": 0,
		"tower_clears": 0,
		"tower_oath_clears": 0,
		"month_clears": 0,
		"month_best_score": 0,
		"month_best_grade": "",
		"month_best_title": "",
		"month_master_clears": 0,
		"month_tingyu_unlocked": false,
		"month_cangya_unlocked": false,
		"month_duo_won": false,
		"month_wentian_won": false,
		"unlocked_endings": [],
		"unlocked_titles": [],
		"unlocked_inscriptions": [],
		"active_inscription": "",
		"awakened_oaths": [],
		"wentian_inherited": false,
		"ch3_champion": false,
		"master_mode_pref": false,
		"legacy_runs": [],
		"heroine_bonds": [],
		"villain_clues": [],
		"tianheng_cleared": false,
		"north_pass_cleared": false,
		"ngplus_villain_allies_unlocked": false,
		"early_endings": [],
		"verdict_history": [],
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
			out[k] = parsed[k]
	return out


static func save_legacy(data: Dictionary, path := LEGACY_PATH) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()


static func record_tower_progress(cleared_floor: int, completed_all: bool, path := LEGACY_PATH, with_oath := false) -> Dictionary:
	var cur := load_legacy(path)
	cur["tower_best_floor"] = maxi(int(cur.get("tower_best_floor", 0)), cleared_floor)
	if completed_all:
		cur["tower_clears"] = int(cur.get("tower_clears", 0)) + 1
		if with_oath:
			cur["tower_oath_clears"] = int(cur.get("tower_oath_clears", 0)) + 1
	save_legacy(cur, path)
	return cur


static func record_early_ending(ending_id: String, title: String, path := LEGACY_PATH) -> Dictionary:
	var cur := load_legacy(path)
	var eid := ending_id.strip_edges()
	if not eid.is_empty():
		var early: Array = (cur.get("early_endings", []) as Array).duplicate()
		if not (eid in early):
			early.append(eid)
		cur["early_endings"] = early
		var unlocked: Array = (cur.get("unlocked_endings", []) as Array).duplicate()
		if not (eid in unlocked):
			unlocked.append(eid)
		cur["unlocked_endings"] = unlocked
		if not title.is_empty() and str(cur.get("best_ending", "")).is_empty():
			cur["best_ending"] = title
		save_legacy(cur, path)
	return cur


static func record_verdict(verdict: Dictionary, path := LEGACY_PATH) -> Dictionary:
	var cur := load_legacy(path)
	if verdict.is_empty():
		return cur
	var hist: Array = (cur.get("verdict_history", []) as Array).duplicate()
	var final_d: Dictionary = verdict.get("final_ending", {}) as Dictionary
	var persona_d: Dictionary = verdict.get("persona", {}) as Dictionary
	var orig_d: Dictionary = verdict.get("origin", {}) as Dictionary
	var sw_d: Dictionary = verdict.get("sword_heart", {}) as Dictionary
	var rom_d: Dictionary = verdict.get("romance", {}) as Dictionary
	var rec := {
		"run_seq": hist.size() + 1,
		"ending_id": str(final_d.get("id", "")),
		"ending_title": str(final_d.get("title", "")),
		"persona_title": str(persona_d.get("title", "")),
		"origin_label": str(orig_d.get("label", "")),
		"stance": str(sw_d.get("sword_heart_stance", "")),
		"romance_summary": str(rom_d.get("ending_title", "")),
		"theme_tone": str(verdict.get("theme_tone", "warm_gold")),
		"verdict_poem": str(verdict.get("verdict_poem", "")),
	}
	hist.append(rec)
	if hist.size() > 8:
		hist = hist.slice(hist.size() - 8, hist.size())
	cur["verdict_history"] = hist
	save_legacy(cur, path)
	return cur


static func record_clear(summary: Dictionary, flags: Dictionary, path := LEGACY_PATH) -> Dictionary:
	var cur := load_legacy(path)
	cur["clears"] = int(cur.get("clears", 0)) + 1
	var stats: Dictionary = summary.get("stats", {}) as Dictionary
	var sil := clampi(int(stats.get("silver", 0)), 0, 200)
	cur["carry_silver"] = maxi(int(cur.get("carry_silver", 0)), sil)
	var ending: Dictionary = summary.get("ending", {}) as Dictionary
	if not ending.is_empty():
		cur["best_ending"] = str(ending.get("title", ""))
	if bool(flags.get("chengdu_escort_won", false)) or bool(flags.get("ngplus_blade_unlocked", false)):
		cur["blade_unlocked"] = true
	if int(stats.get("cultivation", 0)) >= 15 or bool(flags.get("art_tea_won", false)) or bool(flags.get("ngplus_palm_unlocked", false)):
		cur["palm_unlocked"] = true
	if bool(flags.get("hangzhou_trial_won", false)) or bool(flags.get("event_yunzhou_bond_done", false)) or bool(flags.get("ngplus_fan_unlocked", false)):
		cur["fan_unlocked"] = true
	_merge_extended_legacy(cur, flags)
	save_legacy(cur, path)
	return cur


static func _merge_extended_legacy(cur: Dictionary, flags: Dictionary) -> void:
	var insc_arr: Array = (cur.get("unlocked_inscriptions", []) as Array).duplicate()
	for it: Dictionary in BuildSystem.WEAPON_INSCRIPTIONS:
		var iid := str(it.get("id", ""))
		if bool(flags.get(str(it.get("flag", "")), false)) and not iid.is_empty() and not (iid in insc_arr):
			insc_arr.append(iid)
	cur["unlocked_inscriptions"] = insc_arr
	var act_i := str(flags.get("active_weapon_inscription", ""))
	if not act_i.is_empty():
		cur["active_inscription"] = act_i

	var oath_arr: Array = (cur.get("awakened_oaths", []) as Array).duplicate()
	for cid: String in ["tinglan", "xiaotang", "yunzhou"]:
		if bool(flags.get("bond_oath_%s_done" % cid, false)) and not (cid in oath_arr):
			oath_arr.append(cid)
	cur["awakened_oaths"] = oath_arr

	if bool(flags.get("wentian_sword_inherited", false)):
		cur["wentian_inherited"] = true
	if bool(flags.get("ngplus_blade_unlocked", false)):
		cur["blade_unlocked"] = true
	if bool(flags.get("ngplus_palm_unlocked", false)):
		cur["palm_unlocked"] = true
	if bool(flags.get("ngplus_fan_unlocked", false)):
		cur["fan_unlocked"] = true
	if bool(flags.get("month_style_tingyu_unlocked", false)) or bool(flags.get("equip_style_tingyu", false)):
		cur["month_tingyu_unlocked"] = true
	if bool(flags.get("month_style_cangya_unlocked", false)) or bool(flags.get("equip_style_cangya", false)):
		cur["month_cangya_unlocked"] = true
	var hb_arr: Array = (cur.get("heroine_bonds", []) as Array).duplicate()
	for hb_flag: String in [
		"companion_chuxi", "companion_hongying",
		"heroine_chuxi_1_done", "heroine_chuxi_2_done", "heroine_chuxi_3_done",
		"heroine_hongying_1_done", "heroine_hongying_2_done", "heroine_hongying_3_done",
	]:
		if bool(flags.get(hb_flag, false)) and not (hb_flag in hb_arr):
			hb_arr.append(hb_flag)
	cur["heroine_bonds"] = hb_arr
	var vc_arr: Array = (cur.get("villain_clues", []) as Array).duplicate()
	for vc_flag: String in [
		"villain_moxiaosheng_1_done", "villain_moxiaosheng_2_done", "villain_moxiaosheng_3_done", "villain_moxiaosheng_4_done",
		"villain_xiaozhige_1_done", "villain_xiaozhige_2_done", "villain_xiaozhige_3_done", "villain_xiaozhige_4_done",
	]:
		if bool(flags.get(vc_flag, false)) and not (vc_flag in vc_arr):
			vc_arr.append(vc_flag)
	cur["villain_clues"] = vc_arr
	if bool(flags.get("ch2_tianheng_summit_won", false)) or bool(flags.get("tianheng_summit_won", false)):
		cur["tianheng_cleared"] = true
		cur["ngplus_villain_allies_unlocked"] = true
	if bool(flags.get("ch3_north_pass_won", false)):
		cur["north_pass_cleared"] = true
		cur["ngplus_villain_allies_unlocked"] = true
	if bool(flags.get("equip_charm_jianxin_gourd", false)) or (bool(flags.get("spar_waterfall_pool_won", false)) and bool(flags.get("westlake_view_lotus_yard_won", false))):
		cur["heirloom_jianxin_gourd"] = true


static func sync_legacy_from_progress(state: Dictionary = {}, path := LEGACY_PATH, ch3_path := Chapter3Dir.SAVE_PATH) -> Dictionary:
	var cur := load_legacy(path)
	if not state.is_empty() and state.get("flags") is Dictionary:
		_merge_extended_legacy(cur, state.get("flags", {}) as Dictionary)
	_merge_extended_legacy(cur, BuildSystem.get_sandbox_flags())
	var ch2_cls: GDScript = load("res://scripts/chapter1/chapter2_director.gd") as GDScript
	if ch2_cls != null:
		var ch2_prog: Dictionary = ch2_cls.call("load_progress") as Dictionary
		if bool(ch2_prog.get("tianheng_summit_won", false)):
			cur["tianheng_cleared"] = true
			cur["ngplus_villain_allies_unlocked"] = true
	var ch3_prog := Chapter3Dir.load_progress(ch3_path)
	if Chapter3Dir.cleared_count(ch3_prog) >= 3:
		cur["ch3_champion"] = true
		cur["clears"] = maxi(1, int(cur.get("clears", 0)))
	if Chapter3Dir.is_stop_won("ch3_north_pass_finale", ch3_prog):
		cur["north_pass_cleared"] = true
		cur["ngplus_villain_allies_unlocked"] = true
	if not (cur.get("unlocked_inscriptions", []) as Array).is_empty() or not (cur.get("awakened_oaths", []) as Array).is_empty() or bool(cur.get("wentian_inherited", false)):
		cur["carry_silver"] = maxi(120, int(cur.get("carry_silver", 0)))
	save_legacy(cur, path)
	return cur


static func build_inheritance_preview(path := LEGACY_PATH) -> Dictionary:
	var leg := load_legacy(path)
	var insc_c := (leg.get("unlocked_inscriptions", []) as Array).size()
	var oath_c := (leg.get("awakened_oaths", []) as Array).size()
	var style_c := 0
	for k: String in ["blade_unlocked", "palm_unlocked", "fan_unlocked", "month_tingyu_unlocked", "month_cangya_unlocked"]:
		if bool(leg.get(k, false)):
			style_c += 1
	var wentian := bool(leg.get("wentian_inherited", false))
	var v_allies := bool(leg.get("ngplus_villain_allies_unlocked", false))
	var clue_c := (leg.get("villain_clues", []) as Array).size()
	var clears := int(leg.get("clears", 0))
	var sil := int(leg.get("carry_silver", 0))
	if sil <= 0 and (clears > 0 or insc_c > 0 or oath_c > 0 or wentian):
		sil = 120
	var has_any := clears > 0 or int(leg.get("month_clears", 0)) > 0 or insc_c > 0 or oath_c > 0 or style_c > 0 or wentian or v_allies or clue_c > 0
	var extra_w := " · 含问天旧剑" if wentian else ""
	var extra_v := " · 萧止戈/莫笑生自由助阵" if v_allies else ""
	var line := "二周目可继承：随身剑印 %d 枚 · 同门觉醒 %d 人 · 跨派绝学 %d 门%s%s · 起步钱文 +%d 文" % [
		insc_c, oath_c, style_c, extra_w, extra_v, sil,
	]
	if not has_any:
		line = "二周目传承未开启：通关任意主线、炼成剑印或立约觉醒同门后，点右上方「★ 传承二周目开新局」即可携装入江湖"
	return {
		"has_any": has_any,
		"insc_count": insc_c,
		"oath_count": oath_c,
		"style_count": style_c,
		"wentian": wentian,
		"villain_allies_unlocked": v_allies,
		"clue_count": clue_c,
		"carry_silver": sil,
		"clears": clears,
		"summary_line": line,
	}


static func apply_to_new_run(session: RefCounted, path := LEGACY_PATH, force_inherit := false) -> Dictionary:
	var leg := load_legacy(path)
	var insc_arr: Array = leg.get("unlocked_inscriptions", []) as Array
	var oath_arr: Array = leg.get("awakened_oaths", []) as Array
	var hb_arr: Array = leg.get("heroine_bonds", []) as Array
	var vc_arr: Array = leg.get("villain_clues", []) as Array
	var v_allies_ok := bool(leg.get("ngplus_villain_allies_unlocked", false))
	var has_ext := (not insc_arr.is_empty()) or (not oath_arr.is_empty()) or bool(leg.get("wentian_inherited", false)) or v_allies_ok or (not vc_arr.is_empty())
	if session == null or (not force_inherit and int(leg.get("clears", 0)) <= 0 and int(leg.get("month_clears", 0)) <= 0 and not has_ext):
		return {"applied": false, "silver": 0, "styles": [], "inscriptions": [], "oaths": [], "wentian": false, "villain_allies_unlocked": false, "clues": 0}
	var st: Variant = session.get("state")
	if not (st is Dictionary):
		return {"applied": false, "silver": 0, "styles": [], "inscriptions": [], "oaths": [], "wentian": false}
	var d: Dictionary = st
	var flags: Dictionary = d.get("flags", {}) as Dictionary
	var stats: Dictionary = d.get("stats", {}) as Dictionary
	var bonus_silver := clampi(int(leg.get("carry_silver", 0)), 0, 220)
	if bonus_silver <= 0 and (force_inherit or has_ext or int(leg.get("clears", 0)) > 0):
		bonus_silver = 120
	if bonus_silver > 0:
		stats["silver"] = clampi(int(stats.get("silver", 0)) + bonus_silver, 0, 9999)
	flags["ngplus_inherited"] = true
	var styles: Array[String] = []
	if bool(leg.get("blade_unlocked", false)):
		flags["ngplus_blade_unlocked"] = true
		styles.append("断水斩浪刀")
	if bool(leg.get("palm_unlocked", false)):
		flags["ngplus_palm_unlocked"] = true
		styles.append("青城云掌")
	if bool(leg.get("fan_unlocked", false)):
		flags["ngplus_fan_unlocked"] = true
		styles.append("墨竹点穴扇")
	if bool(leg.get("month_tingyu_unlocked", false)):
		flags["month_style_tingyu_unlocked"] = true
		styles.append("听雨快剑")
	if bool(leg.get("month_cangya_unlocked", false)):
		flags["month_style_cangya_unlocked"] = true
		styles.append("苍崖重剑")
	var sb_flags: Dictionary = BuildSystem.get_sandbox_flags()
	var insc_names: Array[String] = []
	for iid_v: Variant in insc_arr:
		var iid := str(iid_v)
		var meta := BuildSystem.inscription_meta(iid)
		if not meta.is_empty():
			var ikey := str(meta.get("flag", ""))
			sb_flags[ikey] = true
			if flags.has(ikey):
				flags[ikey] = true
			insc_names.append(str(meta.get("name", iid)))
	var act_i := str(leg.get("active_inscription", ""))
	if act_i.is_empty() and not insc_arr.is_empty():
		act_i = str(insc_arr[0])
	if not act_i.is_empty():
		sb_flags["active_weapon_inscription"] = act_i
	var oath_names: Array[String] = []
	for cid_v: Variant in oath_arr:
		var cid := str(cid_v)
		if cid in ["tinglan", "xiaotang", "yunzhou"]:
			sb_flags["bond_oath_%s_done" % cid] = true
			sb_flags["combo_%s_unlocked" % cid] = true
			if flags.has("combo_%s_unlocked" % cid):
				flags["combo_%s_unlocked" % cid] = true
			oath_names.append("沈听岚" if cid == "tinglan" else ("唐小棠" if cid == "xiaotang" else "顾云舟"))
	var w_inh := bool(leg.get("wentian_inherited", false))
	if w_inh and flags.has("wentian_sword_inherited"):
		flags["wentian_sword_inherited"] = true
	for hb_v: Variant in hb_arr:
		var hbk := str(hb_v)
		if not hbk.is_empty():
			sb_flags[hbk] = true
			flags[hbk] = true
	for vc_v: Variant in vc_arr:
		var vck := str(vc_v)
		if not vck.is_empty():
			sb_flags[vck] = true
			flags[vck] = true
	if v_allies_ok:
		sb_flags["ngplus_villain_allies_unlocked"] = true
		flags["ngplus_villain_allies_unlocked"] = true
	if bool(leg.get("heirloom_jianxin_gourd", false)) or int(leg.get("clears", 0)) > 0:
		sb_flags["equip_charm_jianxin_gourd"] = true
		if flags.has("equip_charm_jianxin_gourd"):
			flags["equip_charm_jianxin_gourd"] = true
	return {
		"applied": true,
		"silver": bonus_silver,
		"styles": styles,
		"inscriptions": insc_names,
		"oaths": oath_names,
		"wentian": w_inh,
		"villain_allies_unlocked": v_allies_ok,
		"clues": vc_arr.size(),
		"clears": int(leg.get("clears", 0)),
	}


static func set_master_mode_pref(enabled: bool, path := LEGACY_PATH) -> Dictionary:
	var cur := load_legacy(path)
	cur["master_mode_pref"] = enabled
	save_legacy(cur, path)
	return cur


static func record_month_graduation(state: Dictionary, grad: Dictionary, path := LEGACY_PATH) -> Dictionary:
	var cur := load_legacy(path)
	cur["month_clears"] = int(cur.get("month_clears", 0)) + 1
	cur["clears"] = maxi(int(cur.get("clears", 0)), int(cur["month_clears"]))
	var flags: Dictionary = state.get("flags", {}) as Dictionary
	var stats: Dictionary = state.get("stats", {}) as Dictionary
	var score := int(grad.get("total_score", 0))
	var grade := str(grad.get("overall_grade", "平"))
	var o_title := str(grad.get("overall_title", "初入蜀山"))
	var h_title := str(grad.get("hero_title", "初入蜀山"))
	if score >= int(cur.get("month_best_score", 0)):
		cur["month_best_score"] = score
		cur["month_best_grade"] = grade
		cur["month_best_title"] = o_title
	var is_master := bool(flags.get("month_master_mode", false))
	if is_master:
		cur["month_master_clears"] = int(cur.get("month_master_clears", 0)) + 1
	var sil_carry := clampi(int(stats.get("silver", 0)) / 2, 60, 220)
	cur["carry_silver"] = maxi(int(cur.get("carry_silver", 0)), sil_carry)
	if bool(flags.get("month_style_tingyu_unlocked", false)) or bool(flags.get("equip_style_tingyu", false)):
		cur["month_tingyu_unlocked"] = true
	if bool(flags.get("month_style_cangya_unlocked", false)) or bool(flags.get("equip_style_cangya", false)):
		cur["month_cangya_unlocked"] = true
	if bool(flags.get("spar_duo_masters_won", false)):
		cur["month_duo_won"] = true
	if bool(flags.get("wentian_boss_won", false)):
		cur["month_wentian_won"] = true
	if bool(flags.get("chengdu_escort_won", false)) or bool(flags.get("ngplus_blade_unlocked", false)):
		cur["blade_unlocked"] = true
	if int(stats.get("cultivation", 0)) >= 15 or bool(flags.get("art_tea_won", false)) or bool(flags.get("ngplus_palm_unlocked", false)):
		cur["palm_unlocked"] = true
	if bool(flags.get("hangzhou_trial_won", false)) or bool(flags.get("event_yunzhou_bond_done", false)) or bool(flags.get("ngplus_fan_unlocked", false)):
		cur["fan_unlocked"] = true

	var ev_data: Dictionary = grad.get("endings_eval", {}) as Dictionary
	var primary: Dictionary = ev_data.get("primary", {}) as Dictionary
	var primary_title := str(primary.get("title", "青衫出蜀 · 初入江湖"))
	if not primary_title.is_empty():
		cur["best_ending"] = primary_title

	var u_endings: Array = (cur.get("unlocked_endings", []) as Array).duplicate()
	for row_v: Variant in (ev_data.get("endings", []) as Array):
		if row_v is Dictionary and bool((row_v as Dictionary).get("unlocked", false)):
			var eid := str((row_v as Dictionary).get("id", ""))
			if not eid.is_empty() and eid not in u_endings:
				u_endings.append(eid)
	cur["unlocked_endings"] = u_endings

	var u_titles: Array = (cur.get("unlocked_titles", []) as Array).duplicate()
	if not h_title.is_empty() and h_title not in u_titles:
		u_titles.append(h_title)
	cur["unlocked_titles"] = u_titles

	var runs: Array = (cur.get("legacy_runs", []) as Array).duplicate()
	runs.push_front({
		"score": score,
		"grade": grade,
		"title": o_title,
		"hero_title": h_title,
		"style_name": str(grad.get("style_name", "松风正剑")),
		"primary_ending": primary_title,
		"master_mode": is_master,
	})
	if runs.size() > 6:
		runs.resize(6)
	cur["legacy_runs"] = runs
	_merge_extended_legacy(cur, flags)
	save_legacy(cur, path)
	return cur


static func apply_month_legacy(session: RefCounted, enable_master_mode := false, path := LEGACY_PATH) -> Dictionary:
	var leg := load_legacy(path)
	if session == null:
		return {"applied": false, "master_mode": enable_master_mode, "silver": 0, "styles": [], "insight_bonus": 0}
	var st: Variant = session.get("state")
	if not (st is Dictionary):
		return {"applied": false, "master_mode": enable_master_mode, "silver": 0, "styles": [], "insight_bonus": 0}
	var d: Dictionary = st
	var flags: Dictionary = d.get("flags", {}) as Dictionary
	var stats: Dictionary = d.get("stats", {}) as Dictionary
	if flags.has("month_master_mode"):
		flags["month_master_mode"] = enable_master_mode
	if int(leg.get("month_clears", 0)) <= 0 and int(leg.get("clears", 0)) <= 0:
		return {"applied": false, "master_mode": enable_master_mode, "silver": 0, "styles": [], "insight_bonus": 0}
	if flags.has("month_legacy_inherited"):
		flags["month_legacy_inherited"] = true
	if flags.has("ngplus_inherited"):
		flags["ngplus_inherited"] = true
	var bonus_silver := clampi(int(leg.get("carry_silver", 0)), 60, 220) + (60 if (bool(leg.get("month_duo_won", false)) or bool(leg.get("month_wentian_won", false))) else 0)
	stats["silver"] = clampi(int(stats.get("silver", 0)) + bonus_silver, 0, 9999)
	var styles: Array[String] = []
	if bool(leg.get("month_tingyu_unlocked", false)) and flags.has("month_style_tingyu_unlocked"):
		flags["month_style_tingyu_unlocked"] = true
		styles.append("听雨快剑")
	if bool(leg.get("month_cangya_unlocked", false)) and flags.has("month_style_cangya_unlocked"):
		flags["month_style_cangya_unlocked"] = true
		styles.append("苍崖重剑")
	if bool(leg.get("blade_unlocked", false)) and flags.has("ngplus_blade_unlocked"):
		flags["ngplus_blade_unlocked"] = true
	if bool(leg.get("palm_unlocked", false)) and flags.has("ngplus_palm_unlocked"):
		flags["ngplus_palm_unlocked"] = true
	if bool(leg.get("fan_unlocked", false)) and flags.has("ngplus_fan_unlocked"):
		flags["ngplus_fan_unlocked"] = true
	var sb_m: Dictionary = BuildSystem.get_sandbox_flags()
	for iid_v: Variant in (leg.get("unlocked_inscriptions", []) as Array):
		var iid := str(iid_v)
		var meta := BuildSystem.inscription_meta(iid)
		if not meta.is_empty():
			var ikey := str(meta.get("flag", ""))
			sb_m[ikey] = true
			if flags.has(ikey):
				flags[ikey] = true
	var act_m := str(leg.get("active_inscription", ""))
	if not act_m.is_empty():
		sb_m["active_weapon_inscription"] = act_m
	for cid_v: Variant in (leg.get("awakened_oaths", []) as Array):
		var cid := str(cid_v)
		if cid in ["tinglan", "xiaotang", "yunzhou"]:
			sb_m["bond_oath_%s_done" % cid] = true
			sb_m["combo_%s_unlocked" % cid] = true
			if flags.has("combo_%s_unlocked" % cid):
				flags["combo_%s_unlocked" % cid] = true
	if bool(leg.get("wentian_inherited", false)) and flags.has("wentian_sword_inherited"):
		flags["wentian_sword_inherited"] = true
	return {
		"applied": true,
		"master_mode": enable_master_mode,
		"silver": bonus_silver,
		"styles": styles,
		"insight_bonus": 1,
		"month_clears": int(leg.get("month_clears", 0)),
		"best_score": int(leg.get("month_best_score", 0)),
	}


static func chapter2_epilogue(summary: Dictionary) -> Dictionary:
	var ending: Dictionary = summary.get("ending", {}) as Dictionary
	var end_id := str(ending.get("id", "lone"))
	var comp_line := "出蜀之日，山风吹动青袍，江砚秋背剑独下青石长阶。"
	match end_id:
		"tinglan":
			comp_line = "出蜀清晨，沈听岚已在山门石亭等了半刻：「成都与杭州的渡口风浪大，这次还是我替你看后背。」"
		"xiaotang":
			comp_line = "唐小棠背着满篮川蜀干药小跑跟上：「药单我都誊好两份了，一路上谁也别想受寒伤着。」"
		"yunzhou":
			comp_line = "顾云舟将三日行录封成一卷收入袖中，微笑展扇：「蜀山首章才算起笔，江湖传闻正从下一卷开始。」"
	var routes: Array[String] = [
		comp_line,
		"锦江来信：成都万里桥行栈传回密帖，西川刀客门正邀各派少侠于秋日共议《川蜀武林录》。",
		"临安约期：杭州西湖断桥剑客留下茶佩约信，言明年春水初生之时，于听剑楼前再较十招。",
		"问天余响：归茶旧剑的剑纹仍隐隐发亮，似与江南某处古剑坛遥相呼应……",
	]
	return {
		"title": "第二章预告 · 出蜀入江湖",
		"routes": routes,
	}
