extends SceneTree

## Comprehensive Fast Auditor v2 for Shu:
##   MOD 1: Exhaustive Mainline (Ch0-Ch9, 39 external scenes + 52 STORY_SCENES) & Side-Quest
##          Graph / Asset / Portrait / Shops / Scenes / Verdict Audit
##   MOD 2: Full-Repository Web-Bundled FontFile Glyph Scanner (excludes OS SystemFont)
##   MOD 3: Multi-Resolution Live UI Geometry, Cross-Container Overlap, FPS Badge Overlap,
##          Text Clip/Squash, Orphan-Node Leak Audit & Non-Blocking DISPLAY=:0 Screenshots
##          across 34+ overlays/stages at 1600x900 (4K 16:9), 1440x900 (16:10), 844x390 (mobile)
##
## Optional CLI flag:
##   -- --capture-dir /abs/path/to/shots   (uses RenderingServer.force_draw(true), DPMS-safe)

const LoaderScript := preload("res://addons/cultivation_mode/partner_opening_pack_loader.gd")
const ChapterLoaderCls := preload("res://scripts/chapter1/shu_chapter_loader.gd")
const JourneyDirCls := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const BuildSystemCls := preload("res://scripts/chapter1/chapter1_build_system.gd")
const VerdictCls := preload("res://scripts/chapter1/shu_verdict_generator.gd")
const PersonaCls := preload("res://scripts/chapter1/shu_persona_state.gd")
const ChronicleCls := preload("res://scripts/chapter1/shu_chronicle_ledger.gd")
const SessionCls := preload("res://scripts/chapter1/chapter1_session.gd")
const ActorCls := preload("res://scripts/chapter1/xiake_character_actor.gd")
const WestLakeCls := preload("res://scripts/chapter1/westlake_ten_views_director.gd")
const ChengduViewsCls := preload("res://scripts/chapter1/chengdu_bashu_views_director.gd")
const StrollCls := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
const MonthCls := preload("res://scripts/chapter1/xiake_month_director.gd")
const Ch2Cls := preload("res://scripts/chapter1/chapter2_director.gd")
const Ch3Cls := preload("res://scripts/chapter1/chapter3_assembly_director.gd")
const PuzzleCls := preload("res://scripts/chapter1/shushan_puzzle_director.gd")
const TowerCls := preload("res://scripts/chapter1/sword_tower_director.gd")
const DailyTrialCls := preload("res://scripts/chapter1/shushan_daily_trial_director.gd")
const ScenicCls := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")
const SettingsStoreCls := preload("res://scripts/chapter1/wuxia_settings_store.gd")

const WEB_FONT_PATHS := [
	"res://assets/fonts/ShuCultivationEngineSerif.ttf",
	"res://assets/fonts/ShuChapter1Serif.otf",
	"res://assets/fonts/ShuCultivationSwordSerif.ttf",
	"res://assets/fonts/ShuDemoSerif.ttf",
	"res://assets/fonts/ShuDialogueLabSerif.ttf",
	"res://assets/fonts/ShuHangzhouSerif.ttf",
	"res://assets/fonts/ShuChengduDistrictSerif.ttf",
	"res://assets/fonts/ShuFirstJourneySerif.ttf",
]

const FORBIDDEN_SYSTEM_TAGS := ["MBTI", "INFP", "ENFJ", "INTJ", "INFJ", "ENFP", "ENTJ", "ISFJ", "ESFJ", "ISTJ", "ESTJ", "ISTP", "ESTP", "ISFP", "ESFP", "INTP", "ENTP", "[好感", "[蒙尘", "[善", "[恶"]
const BAD_TEXT_TOKENS := ["<null>", "Object#", "[Object", "%s", "%d", "TODO:", "FIXME:"]

const HANDLED_JOURNEY_ACTIONS := {
	"_story_ch0_resume": true,
	"_story_shushan_initiation": true,
	"_journey_courtyard_battle": true,
	"_story_ch2_after_courtyard": true,
	"_journey_wentian_battle": true,
	"_story_depart_shushan": true,
	"_journey_enter_chengdu": true,
	"_journey_enter_hangzhou": true,
	"_journey_city_battle_chengdu": true,
	"_journey_city_battle_hangzhou": true,
	"_journey_ch2_chengdu": true,
	"_story_ch4_post_trial": true,
	"_journey_ch2_hangzhou": true,
	"_story_ch5_post_duel": true,
	"_journey_finale_battle": true,
	"_story_ch6_post_altar": true,
	"_journey_ch7_summit": true,
	"_journey_ch7_resolution": true,
	"_journey_ch8_north_pass": true,
	"_story_ch8_post_pass": true,
	"_story_ch9_epilogue": true,
	"_journey_open_verdict": true,
	"_journey_open_ending": true,
	"_open_build": true,
	"ch0_teahouse_skirmish": true,
	"ch2_workshop_skirmish": true,
}

const COMPACT_CAPTURE_SURFACES := {
	"title": true,
	"story_init": true,
	"story_ch7": true,
	"build": true,
	"battle": true,
	"century_park": true,
	"cultivation_hub": true,
	"chengdu_host": true,
	"hangzhou_host": true,
	"tea_walk": true,
	"promise_camp": true,
}

var _checks := 0
var _failures := 0
var _warnings := 0
var _failure_msgs: Array[String] = []
var _warning_msgs: Array[String] = []
var _capture_dir := ""
var _valid_scenic_ids := {}
var _ui_counts := {"OOB": 0, "BTN_OVERLAP": 0, "FPS_OVERLAP": 0, "TEXT_SQUASH": 0, "TEXT_CLIP": 0, "TINY_BTN": 0, "BAD_TEXT": 0, "ORPHAN_LEAK": 0}
var _start_msec := 0
var _timed_out := false


func _init() -> void:
	_start_msec = Time.get_ticks_msec()
	var uargs := OS.get_cmdline_user_args()
	for i in range(uargs.size()):
		if uargs[i] == "--capture-dir" and i + 1 < uargs.size():
			_capture_dir = uargs[i + 1]
	if not _capture_dir.is_empty():
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		root.mode = Window.MODE_WINDOWED
	call_deferred("_run")


func _check(cond: bool, label: String) -> void:
	_checks += 1
	if not cond:
		_failures += 1
		if _failure_msgs.size() < 250:
			_failure_msgs.append(label)
		push_error("AUDIT_FAIL: " + label)
		print("  [FAIL] " + label)


func _warn(cat: String, label: String) -> void:
	_warnings += 1
	if _ui_counts.has(cat):
		_ui_counts[cat] = int(_ui_counts[cat]) + 1
	if _warning_msgs.size() < 400:
		_warning_msgs.append("[%s] %s" % [cat, label])
	print("  [WARN:%s] %s" % [cat, label])


func _is_watchdog_expired() -> bool:
	if _timed_out:
		return true
	if Time.get_ticks_msec() - _start_msec > 95000:
		_timed_out = true
		_check(false, "Audit watchdog expired (>95s)")
		return true
	return false


func _run() -> void:
	print("=== Shu Exhaustive Quest, Glyph, Leak & Multi-Resolution UI Audit v2 ===")
	for e: Dictionary in ScenicCls.STAGE_CATALOG:
		_valid_scenic_ids[str(e.get("id", ""))] = true

	var orig_settings := SettingsStoreCls.load_settings()

	var pack := _audit_all_quests_and_assets()
	if not _is_watchdog_expired():
		_audit_all_repo_web_font_glyphs()
	if not _is_watchdog_expired() and not pack.is_empty():
		await _audit_live_ui_surfaces(pack)

	SettingsStoreCls.save_settings(orig_settings)

	var elapsed_sec := float(Time.get_ticks_msec() - _start_msec) * 0.001
	print("")
	print("=== AUDIT SUMMARY ===")
	print("UI_ISSUE_COUNTS: %s" % JSON.stringify(_ui_counts))
	print("CHECKS=%d FAILURES=%d WARNINGS=%d ELAPSED=%.2fs" % [_checks, _failures, _warnings, elapsed_sec])
	if _failures > 0:
		print("--- FIRST FAILURES ---")
		for i in range(mini(40, _failure_msgs.size())):
			print("  %d. %s" % [i + 1, _failure_msgs[i]])
	quit(1 if _failures > 0 else 0)


# ==============================================================================
# MODULE 1: Exhaustive Mainline & Side-Quest Graph + Resource Audit
# ==============================================================================

func _collect_valid_scene_ids(extra_pack_scenes: Dictionary) -> Dictionary:
	var out := {}
	for i in range(10):
		var ch := ChapterLoaderCls.load_chapter("ch%02d" % i)
		var sc: Dictionary = ch.get("scenes", {}) as Dictionary
		for k: Variant in sc.keys():
			out[str(k)] = true
	for k: Variant in JourneyDirCls.STORY_SCENES.keys():
		out[str(k)] = true
	for v: Dictionary in WestLakeCls.TEN_VIEWS:
		out[str(v.get("story_scene_id", ""))] = true
	for a: Dictionary in WestLakeCls.HANGZHOU_MAIN_ACTS:
		out[str(a.get("story_scene_id", ""))] = true
		out[str(a.get("post_story_id", ""))] = true
	for s: Dictionary in WestLakeCls.HANGZHOU_SIDE_QUESTS:
		out[str(s.get("story_id", ""))] = true
	for v2: Dictionary in ChengduViewsCls.BASHU_TEN_VIEWS:
		out[str(v2.get("story_scene_id", ""))] = true
	for a2: Dictionary in ChengduViewsCls.CHENGDU_MAIN_ACTS:
		out[str(a2.get("story_scene_id", ""))] = true
		out[str(a2.get("post_story_id", ""))] = true
	for s2: Dictionary in ChengduViewsCls.CHENGDU_SIDE_QUESTS:
		out[str(s2.get("story_id", ""))] = true
	for k2: Variant in extra_pack_scenes.keys():
		out[str(k2)] = true
	return out


func _audit_story_scene_dict(scene_id: String, sc: Dictionary, valid_scenes: Dictionary, variant_tag: String) -> void:
	var ctx := "%s[%s]" % [scene_id, variant_tag]
	_check(not sc.is_empty(), "Scene %s resolves non-empty" % ctx)
	if sc.is_empty():
		return
	var beats: Array = sc.get("beats", []) as Array
	_check(not beats.is_empty(), "Scene %s has beats" % ctx)
	var bd := str(sc.get("backdrop", ""))
	if not bd.is_empty():
		_check(ResourceLoader.exists(bd), "Scene %s backdrop exists: %s" % [ctx, bd])
	var cg := str(sc.get("cg_path", ""))
	if not cg.is_empty():
		_check(ResourceLoader.exists(cg), "Scene %s cg_path exists: %s" % [ctx, cg])

	for bi in range(beats.size()):
		if not (beats[bi] is Dictionary):
			_check(false, "Scene %s beat[%d] is Dictionary" % [ctx, bi])
			continue
		var b: Dictionary = beats[bi] as Dictionary
		var txt := str(b.get("text", "")).strip_edges()
		_check(not txt.is_empty(), "Scene %s beat[%d] text non-empty" % [ctx, bi])
		for tok: String in BAD_TEXT_TOKENS:
			if tok in txt:
				_check(false, "Scene %s beat[%d] contains bad token '%s': %s" % [ctx, bi, tok, txt.left(60)])
		for ftag: String in FORBIDDEN_SYSTEM_TAGS:
			if ftag in txt:
				_check(false, "Scene %s beat[%d] leaks forbidden tag '%s'" % [ctx, bi, ftag])
		var h_expr := str(b.get("hero_expr", "neutral"))
		_check(ActorCls.get_expression_texture("jiang", h_expr) != null,
			"Scene %s beat[%d] hero portrait jiang/%s resolves" % [ctx, bi, h_expr])
		var npc_id := str(b.get("npc_id", ""))
		if not npc_id.is_empty() and npc_id != "jiang":
			var n_expr := str(b.get("npc_expr", "neutral"))
			_check(ActorCls.get_expression_texture(npc_id, n_expr) != null,
				"Scene %s beat[%d] npc portrait %s/%s resolves" % [ctx, bi, npc_id, n_expr])

	var choices: Array = sc.get("choices", []) as Array
	for ci in range(choices.size()):
		var ch: Dictionary = choices[ci] as Dictionary
		var lbl := str(ch.get("label", "")).strip_edges()
		_check(not lbl.is_empty(), "Scene %s choice[%d] label non-empty" % [ctx, ci])
		for tok: String in BAD_TEXT_TOKENS:
			if tok in lbl:
				_check(false, "Scene %s choice[%d] contains bad token '%s'" % [ctx, ci, tok])
		for ftag: String in FORBIDDEN_SYSTEM_TAGS:
			if ftag in lbl:
				_check(false, "Scene %s choice[%d] leaks forbidden tag '%s'" % [ctx, ci, ftag])
		var na := str(ch.get("next_action", ""))
		if not na.is_empty():
			var na_ok := HANDLED_JOURNEY_ACTIONS.has(na) or valid_scenes.has(na)
			_check(na_ok, "Scene %s choice[%d] next_action '%s' resolves" % [ctx, ci, na])
		if ch.has("early_ending") and ch["early_ending"] is Dictionary:
			var ee: Dictionary = ch["early_ending"] as Dictionary
			_check(
				not str(ee.get("id", "")).is_empty()
				and not str(ee.get("title", "")).is_empty()
				and (not str(ee.get("flag", "")).is_empty() or not str(ee.get("seal_name", "")).is_empty()),
				"Scene %s choice[%d] early_ending has id/title/flag" % [ctx, ci]
			)


func _audit_all_quests_and_assets() -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var loader := LoaderScript.new()
	var loaded := loader.load_pack("res://games/shu_chapter1/game.json")
	_check(bool(loaded.get("ok", false)), "Pack res://games/shu_chapter1/game.json loads cleanly")
	if not bool(loaded.get("ok", false)):
		return {}
	var pack: Dictionary = loaded.get("pack", {}) as Dictionary
	var pack_scenes: Dictionary = pack.get("scenes", {}) as Dictionary
	var valid_scenes := _collect_valid_scene_ids(pack_scenes)

	# 1. All 10 external JSON chapters (ch00..ch09)
	ChapterLoaderCls.clear_cache()
	var ext_scene_count := 0
	var flag_variants := {
		"default": {},
		"escort_L": {"ch0_completed": true, "rm_active": true, "rm_origin_escort": true, "rm_break_evade": true, "rm_promise_target": "L", "rm_harm_l": true, "rm_patch_l": true},
		"scribe_H": {"ch0_completed": true, "rm_active": true, "rm_origin_scribe": true, "rm_break_wit": true, "rm_promise_target": "H", "rm_shadow_heart": 75, "rm_dark_iron": true},
		"herb_C": {"ch0_completed": true, "rm_active": true, "rm_origin_herb": true, "rm_promise_target": "C", "rm_shadow_heart": 75, "rm_dark_opera": true},
	}
	for ch_i in range(10):
		var cid := "ch%02d" % ch_i
		var ch_data := ChapterLoaderCls.load_chapter(cid)
		_check(not ch_data.is_empty(), "External chapter %s loads" % cid)
		var scenes: Dictionary = ch_data.get("scenes", {}) as Dictionary
		for sid_v: Variant in scenes.keys():
			var sid := str(sid_v)
			ext_scene_count += 1
			for vtag: String in flag_variants.keys():
				var sc := ChapterLoaderCls.get_scene(sid, flag_variants[vtag] as Dictionary)
				_audit_story_scene_dict(sid, sc, valid_scenes, vtag)

	# 2. All internal STORY_SCENES
	var internal_scene_count := 0
	for sid_v: Variant in JourneyDirCls.STORY_SCENES.keys():
		var sid := str(sid_v)
		internal_scene_count += 1
		var fl := {}
		if sid == "story_ch7_post_resolution":
			fl = {"rm_active": true, "rm_shadow_heart": 75, "rm_harm_l": true, "rm_harm_h": true, "rm_harm_c_stall": true}
		elif sid == "story_ch7_three_heroines_eve":
			fl = {"rm_active": true, "rm_harm_l": true, "rm_harm_h": true, "rm_harm_c_stall": true}
		elif sid == "story_ch3_north_pass_pre":
			fl = {"sword_heart_stance": "middle_way"}
		var sc := JourneyDirCls.get_story_scene(sid, fl)
		_audit_story_scene_dict(sid, sc, valid_scenes, "internal")

	# 3. 4x3 origin x breakout -> 6 talents
	var valid_talents := {}
	for t: Dictionary in BuildSystemCls.TALENTS:
		valid_talents[str(t.get("id", ""))] = true
	var seen_talents := {}
	for ori: String in ["tea", "escort", "scribe", "herb"]:
		for brk: String in ["block", "evade", "wit"]:
			var tid := ChapterLoaderCls.resolve_origin_breakout_talent(ori, brk)
			_check(valid_talents.has(tid), "Origin %s x %s -> valid talent %s" % [ori, brk, tid])
			seen_talents[tid] = true
	_check(seen_talents.size() == 6, "4x3 origin/breakout matrix covers all 6 talents")

	# 4. 5-route full 10-chapter state machine + verdict check
	var routes := [
		{"name": "righteous_L_patched", "extra": {"rm_promise_target": "L", "rm_harm_l": true, "rm_patch_l": true, "ch7_resolution_done": true}},
		{"name": "righteous_H", "extra": {"rm_promise_target": "H", "ch7_resolution_done": true}},
		{"name": "righteous_C", "extra": {"rm_promise_target": "C", "ch7_resolution_done": true}},
		{"name": "dark_iron", "extra": {"rm_shadow_heart": 80, "rm_dark_iron": true, "rm_ch7_committed": true}},
		{"name": "dark_opera", "extra": {"rm_shadow_heart": 80, "rm_dark_opera": true, "rm_ch7_committed": true}},
	]
	for rt: Dictionary in routes:
		var rname := str(rt["name"])
		var st := {"scene": "tingyu_corridor", "stats": {"sword": 3, "cultivation": 3, "understanding": 3, "mood": 65}, "counts": {}, "flags": {"campaign_ten_chapter": true, "rm_active": true}}
		var fl: Dictionary = st["flags"] as Dictionary
		var step_flags := [
			{"ch0_completed": true},
			{"journey_initiated": true},
			{"courtyard_human_won": true, "ch2_workshop_resolved": true},
			{"wentian_boss_won": true, "journey_departed_shushan": true, "ch3_fengliu_knife_found": true},
			{"journey_chengdu_arrived": true, "chengdu_escort_won": true, "ch2_chengdu_won": true, "journey_chengdu_cleared": true},
			{"journey_hangzhou_arrived": true, "hangzhou_visited": true, "hangzhou_trial_won": true, "ch2_hangzhou_won": true, "journey_hangzhou_cleared": true},
			{"ch2_altar_won": true, "ch6_l5_firepit_done": true},
			{"ch2_tianheng_summit_won": true},
			{"ch3_north_pass_won": true, "ch8_north_pass_settled": true},
			{"journey_completed": true},
		]
		var extra: Dictionary = rt["extra"] as Dictionary
		for step_i in range(step_flags.size()):
			var js_before := JourneyDirCls.compute_status(st)
			_check(int(js_before.get("chapter", -1)) == step_i and not str(js_before.get("next_action_id", "")).is_empty(),
				"Route %s ch%d reports valid next_action_id (%s)" % [rname, step_i, str(js_before.get("next_action_id", ""))])
			var patch: Dictionary = step_flags[step_i] as Dictionary
			for pk: Variant in patch.keys():
				fl[pk] = patch[pk]
			if step_i == 7:
				for ek: Variant in extra.keys():
					fl[ek] = extra[ek]
		var js_end := JourneyDirCls.compute_status(st)
		_check(bool(js_end.get("all_done", false)), "Route %s reaches all_done=true" % rname)
		var ps := PersonaCls.new()
		ps.observe("r_" + rname, {"EI": -1, "SN": 1, "TF": -1, "JP": 1}, "p3")
		var ch_l := ChronicleCls.new()
		ch_l.record("ev_route_" + rname, 9, "终卷", "走完%s" % rname, {})
		var vd := VerdictCls.generate(st, ps, ch_l)
		_check(not vd.is_empty() and str(vd.get("closing_inscription", "")).length() > 0,
			"Verdict generated for route %s (keys=%d)" % [rname, vd.size()])

	# 5. scenes.json backgrounds + activities.json scene refs + shops.json integrity
	var sc_raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://games/shu_chapter1/scenes.json"))
	if sc_raw is Dictionary:
		var sc_dict := sc_raw as Dictionary
		for sk_v: Variant in sc_dict.keys():
			var sk := str(sk_v)
			var sd := sc_dict[sk_v] as Dictionary
			var bg := str(sd.get("background", ""))
			if not bg.is_empty():
				_check(ResourceLoader.exists(bg), "scenes.json['%s'] background exists: %s" % [sk, bg])
			var fg_v: Variant = sd.get("foreground", "")
			var fg := str(fg_v.get("texture", "")) if fg_v is Dictionary else str(fg_v)
			if not fg.is_empty():
				_check(ResourceLoader.exists(fg), "scenes.json['%s'] foreground exists: %s" % [sk, fg])

	var acts_raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://games/shu_chapter1/activities.json"))
	var pack_acts: Dictionary = acts_raw as Dictionary if acts_raw is Dictionary else {}
	for ak_v: Variant in pack_acts.keys():
		var ak := str(ak_v)
		var ad_v: Variant = pack_acts[ak_v]
		if ad_v is Dictionary:
			var ad := ad_v as Dictionary
			for sc_key: String in ["scene", "transition_scene"]:
				var target_sc := str(ad.get(sc_key, ""))
				if not target_sc.is_empty():
					_check(pack_scenes.has(target_sc), "activities.json['%s'].%s='%s' exists in pack.scenes" % [ak, sc_key, target_sc])

	var shops_raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://games/shu_chapter1/shops.json"))
	_check(shops_raw is Dictionary, "shops.json parses as Dictionary")
	var shop_item_count := 0
	if shops_raw is Dictionary:
		var sdict := shops_raw as Dictionary
		for shop_id_v: Variant in sdict.keys():
			var shop_id := str(shop_id_v)
			var shop_obj := sdict[shop_id_v] as Dictionary
			var items: Array = shop_obj.get("items", []) as Array
			_check(not str(shop_obj.get("title", "")).is_empty() and not items.is_empty(),
				"shops.json['%s'] has title and non-empty items" % shop_id)
			for it_v: Variant in items:
				var it := it_v as Dictionary
				shop_item_count += 1
				var iid := str(it.get("id", ""))
				_check(
					not iid.is_empty()
					and not str(it.get("name", "")).is_empty()
					and not str(it.get("flag", "")).is_empty()
					and not str(it.get("effect", "")).is_empty()
					and int(it.get("price", 0)) > 0,
					"shops.json['%s'] item '%s' has id/name/flag/effect/price>0" % [shop_id, iid]
				)

	# 6. Tea side quest JSON (9 stages, 38 actions) + City Treasures scene refs
	var quests_raw := FileAccess.get_file_as_string("res://games/shu_chapter1/quests.json")
	var quests_d: Variant = JSON.parse_string(quests_raw)
	_check(quests_d is Dictionary and (quests_d as Dictionary).has("tea"), "quests.json parses with 'tea' block")
	if quests_d is Dictionary:
		var tea_q: Dictionary = (quests_d as Dictionary).get("tea", {}) as Dictionary
		var t_actions: Array = tea_q.get("actions", []) as Array
		for ta: Variant in t_actions:
			var aid := str(ta)
			_check(pack_acts.has(aid), "Tea quest action '%s' exists in activities.json" % aid)
		var t_stages: Array = tea_q.get("stages", []) as Array
		_check(t_stages.size() == 9, "Tea quest has 9 stages (got %d)" % t_stages.size())

	var ChengduDistrictsCls := load("res://addons/cultivation_mode/shu_chengdu_districts.gd")
	var hz_scenes_d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://games/shu_hangzhou/scenes.json"))
	var hz_scene_ids := {}
	if hz_scenes_d is Dictionary:
		for k: Variant in (hz_scenes_d as Dictionary).keys():
			hz_scene_ids[str(k)] = true
	var treas_d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://games/shu_chapter1/city_treasures.json"))
	if treas_d is Dictionary:
		for city_k: String in ["chengdu", "hangzhou"]:
			var arr: Array = (treas_d as Dictionary).get(city_k, []) as Array
			for item_v: Variant in arr:
				if item_v is Dictionary:
					var item: Dictionary = item_v as Dictionary
					var sc_ref := str(item.get("scene", ""))
					if not sc_ref.is_empty():
						var sc_ok := bool(ChengduDistrictsCls.call("contains", sc_ref)) if city_k == "chengdu" else hz_scene_ids.has(sc_ref)
						_check(sc_ok,
							"city_treasures[%s] item '%s' references valid scene '%s'" % [city_k, str(item.get("id", "?")), sc_ref])

	# 7. Hangzhou West Lake & Chengdu Bashu views/acts/side-quests
	for group: Array in [
		["WestLake", WestLakeCls, WestLakeCls.TEN_VIEWS, WestLakeCls.HANGZHOU_MAIN_ACTS, WestLakeCls.HANGZHOU_SIDE_QUESTS],
		["Chengdu", ChengduViewsCls, ChengduViewsCls.BASHU_TEN_VIEWS, ChengduViewsCls.CHENGDU_MAIN_ACTS, ChengduViewsCls.CHENGDU_SIDE_QUESTS],
	]:
		var gname := str(group[0])
		var gcls: Object = group[1]
		var views_arr: Array = group[2]
		var acts_arr: Array = group[3]
		var sq_arr: Array = group[4]
		for v: Dictionary in views_arr:
			var vid := str(v.get("id", ""))
			var st_id := str(v.get("story_scene_id", ""))
			if not st_id.is_empty():
				var sc := gcls.call("get_story_scene", st_id) as Dictionary
				_audit_story_scene_dict(gname + ":" + st_id, sc, valid_scenes, "view")
			var b: RefCounted = gcls.call("make_battle_board", pack, vid, {}, true) as RefCounted
			_check(b != null and (b.get("units") as Array).size() >= 2, "%s view '%s' builds valid battle board" % [gname, vid])
		for a: Dictionary in acts_arr:
			for k: String in ["story_scene_id", "post_story_id"]:
				var sid := str(a.get(k, ""))
				if not sid.is_empty():
					var sc_a := JourneyDirCls.get_story_scene(sid, {})
					_check(not sc_a.is_empty(), "%s main act '%s' %s='%s' resolves" % [gname, str(a.get("id", "")), k, sid])
		for sq: Dictionary in sq_arr:
			var sid := str(sq.get("story_id", ""))
			if not sid.is_empty():
				var sc_s := JourneyDirCls.get_story_scene(sid, {})
				_check(not sc_s.is_empty(), "%s side quest '%s' story_id='%s' resolves" % [gname, str(sq.get("id", "")), sid])

	# 8. Stroll scenes, side quests, bonds, dispatches, spars, encounters
	for sc_d: Dictionary in StrollCls.STROLL_SCENES:
		var bg_p := str(sc_d.get("bg_path", ""))
		if not bg_p.is_empty():
			_check(ResourceLoader.exists(bg_p), "Stroll scene bg exists: %s" % bg_p)
	for enc: Dictionary in StrollCls.ENCOUNTERS:
		var eid := str(enc.get("id", "?"))
		var beats: Array = StrollCls.build_dialogue_beats(enc, {"flags": {}, "stats": {}}, true)
		_check(not beats.is_empty(), "Stroll encounter '%s' builds dialogue beats" % eid)
		var comp := str(enc.get("companion", ""))
		if not comp.is_empty() and comp != "jiang" and comp != "ensemble":
			_check(ActorCls.get_expression_texture(comp, "neutral") != null,
				"Stroll encounter '%s' companion portrait '%s' resolves" % [eid, comp])

	# 9. Month/Year events, Ch2, Ch3, Puzzles, Sword Tower, Daily Trial
	var month_ev_ids := {}
	for row: Dictionary in MonthCls.TURN_SCHEDULE:
		var ev_id := str(row.get("event_id", ""))
		if not ev_id.is_empty():
			month_ev_ids[ev_id] = true
	for row: Dictionary in MonthCls.YEAR_SCHEDULE:
		var ev_id := str(row.get("event_id", ""))
		if not ev_id.is_empty():
			month_ev_ids[ev_id] = true
	for ev_id: String in month_ev_ids.keys():
		var ev := MonthCls.build_event_spec(ev_id, {"stats": {"mood": 60, "sword": 3}, "flags": {}, "counts": {}})
		_check(not ev.is_empty() and not (ev.get("choices", []) as Array).is_empty(),
			"Month/Year event '%s' resolves with choices" % ev_id)

	var all_ch2_stops: Array = Ch2Cls.STOPS.duplicate()
	all_ch2_stops.append_array(Ch2Cls.HEROINE_DUET_STOPS)
	all_ch2_stops.append(Ch2Cls.TIANHENG_SUMMIT_STOP)
	all_ch2_stops.append(Ch2Cls.NGPLUS_STOP)
	for stp: Dictionary in all_ch2_stops:
		var sid := str(stp.get("id", ""))
		var stg_key := Ch2Cls.stage_id_for_stop(sid)
		var stg_id := stg_key if _valid_scenic_ids.has(stg_key) else ScenicCls.stage_id_for_battle(stg_key)
		_check(_valid_scenic_ids.has(stg_id), "Ch2 stop '%s' maps to valid scenic stage '%s' (via '%s')" % [sid, stg_id, stg_key])
		var brd := Ch2Cls.make_ch2_board(sid, {"stats": {"sword": 3}, "flags": {}}, true)
		_check(brd != null and (brd.get("units") as Array).size() >= 2, "Ch2 stop '%s' builds valid board" % sid)

	var all_ch3_stops: Array = Ch3Cls.STOPS.duplicate()
	all_ch3_stops.append(Ch3Cls.NORTH_PASS_FINALE_STOP)
	for stp: Dictionary in all_ch3_stops:
		var sid := str(stp.get("id", ""))
		var brd := Ch3Cls.make_ch3_board(pack, sid, {"stats": {"sword": 4}, "flags": {}}, true)
		_check(brd != null and (brd.get("units") as Array).size() >= 2, "Ch3 stop '%s' builds valid board" % sid)

	for puz: Dictionary in PuzzleCls.PUZZLES:
		var pid := str(puz.get("id", ""))
		var brd := PuzzleCls.make_puzzle_board(pack, pid, {"stats": {"sword": 3}, "flags": {}}, true)
		_check(brd != null and (brd.get("units") as Array).size() >= 2, "Puzzle '%s' builds valid board" % pid)

	var t_run := TowerCls.new_run()
	for fn in range(1, TowerCls.total_floor_count() + 1):
		t_run["floor"] = fn
		var brd := TowerCls.make_floor_board(t_run, {"stats": {"sword": 4}, "flags": {}}, true)
		_check(brd != null and (brd.get("units") as Array).size() >= 2, "SwordTower floor %d builds valid board" % fn)

	var dspec := DailyTrialCls.daily_spec("2026-12-22")
	var dbrd := DailyTrialCls.make_daily_board(pack, "2026-12-22", {"stats": {"sword": 3}, "flags": {}}, true)
	_check(dbrd != null and (dbrd.get("units") as Array).size() >= 2 and _valid_scenic_ids.has(str(dspec.get("stage_id", ""))),
		"DailyTrial builds valid board & scenic stage (%s)" % str(dspec.get("stage_id", "")))

	print("  [MOD 1 quests/story/assets] ext_scenes=%d internal_scenes=%d shops=%d routes=5 month_events=%d ch2=%d ch3=%d puzzles=%d tower=%d (%d ms)" % [
		ext_scene_count, internal_scene_count, shop_item_count, month_ev_ids.size(),
		all_ch2_stops.size(), all_ch3_stops.size(), PuzzleCls.PUZZLES.size(), TowerCls.total_floor_count(),
		Time.get_ticks_msec() - t0
	])
	return pack


# ==============================================================================
# MODULE 2: Full-Repository Web-Bundled FontFile Glyph Scanner
# ==============================================================================

func _walk_files(dir_path: String, out: Array[String]) -> void:
	var da := DirAccess.open(dir_path)
	if da == null:
		return
	da.list_dir_begin()
	var nm := da.get_next()
	while not nm.is_empty():
		if not nm.begins_with("."):
			var full := dir_path.path_join(nm)
			if da.current_is_dir():
				_walk_files(full, out)
			elif nm.ends_with(".gd") or nm.ends_with(".json"):
				out.append(full)
		nm = da.get_next()
	da.list_dir_end()


func _audit_all_repo_web_font_glyphs() -> void:
	var t0 := Time.get_ticks_msec()
	var web_fonts: Array[FontFile] = []
	for fp: String in WEB_FONT_PATHS:
		var wf := load(fp) as FontFile
		if wf != null:
			web_fonts.append(wf)
	_check(web_fonts.size() == WEB_FONT_PATHS.size(), "Loaded all %d Web-bundled FontFiles" % WEB_FONT_PATHS.size())

	var roots := [
		"res://trunk/chapters",
		"res://games/shu_chapter1",
		"res://games/shu_chengdu",
		"res://games/shu_hangzhou",
		"res://scripts/chapter1",
		"res://scripts/formation_skirmish",
		"res://addons/cultivation_mode",
	]
	var files: Array[String] = []
	for r: String in roots:
		_walk_files(r, files)

	var str_re := RegEx.new()
	str_re.compile("\"([^\"\\\\]*(?:\\\\.[^\"\\\\]*)*)\"")

	var glyph_origin := {}
	for path: String in files:
		if path.contains("test"):
			continue
		var txt := FileAccess.get_file_as_string(path)
		if path.ends_with(".json"):
			var ln := 1
			for i in range(txt.length()):
				var cp := txt.unicode_at(i)
				if cp == 10:
					ln += 1
				elif cp >= 32 and cp < 0x1F000 and not glyph_origin.has(cp):
					glyph_origin[cp] = "%s:%d" % [path.get_file(), ln]
		else:
			var lines := txt.split("\n")
			for li in range(lines.size()):
				var line := lines[li]
				var stripped := line.strip_edges()
				if stripped.begins_with("#") or stripped.begins_with("push_error") or stripped.begins_with("print("):
					continue
				for m in str_re.search_all(line):
					var s := m.get_string(1)
					for ci in range(s.length()):
						var cp := s.unicode_at(ci)
						if cp >= 32 and cp < 0x1F000 and not glyph_origin.has(cp):
							glyph_origin[cp] = "%s:%d" % [path.get_file(), li + 1]

	var missing: Array[String] = []
	var missing_details: Array[String] = []
	for cp_v: Variant in glyph_origin.keys():
		var cp := int(cp_v)
		if cp == 0xFEFF or cp == 0x200B or cp == 0x200C or cp == 0x200D:
			continue
		var ok := false
		for wf: FontFile in web_fonts:
			if wf.has_char(cp):
				ok = true
				break
		if not ok:
			var ch := String.chr(cp)
			missing.append(ch)
			if missing_details.size() < 40:
				missing_details.append("'%s'(U+%04X @ %s)" % [ch, cp, str(glyph_origin[cp])])

	if not missing.is_empty():
		print("  [MISSING_WEB_GLYPHS] count=%d sample=%s" % [missing.size(), ", ".join(missing_details)])
		_check(false, "Web-bundled FontFiles missing %d glyph(s) across repo (first: %s)" % [missing.size(), ", ".join(missing_details.slice(0, 10))])
	else:
		_check(true, "Web-bundled FontFiles cover 100%% of %d unique glyphs across %d files" % [glyph_origin.size(), files.size()])

	print("  [MOD 2 web font glyphs] files=%d unique_chars=%d missing=%d (%d ms)" % [
		files.size(), glyph_origin.size(), missing.size(), Time.get_ticks_msec() - t0
	])


# ==============================================================================
# MODULE 3: Multi-Resolution Cross-Container UI, FPS Badge & Leak Auditor
# ==============================================================================

func _has_clipping_ancestor(node: Node, stop_at: Node) -> bool:
	var p := node.get_parent()
	while p != null and p != stop_at:
		if p is ScrollContainer:
			return true
		if p is Control and (p as Control).clip_contents:
			return true
		p = p.get_parent()
	return false


func _effective_visible_rect(node: Control, stop_at: Node) -> Rect2:
	var r := node.get_global_rect()
	var p := node.get_parent()
	while p != null and p != stop_at:
		if p is ScrollContainer or (p is Control and (p as Control).clip_contents):
			var pr := (p as Control).get_global_rect()
			if not r.intersects(pr):
				return Rect2(r.position, Vector2.ZERO)
			r = r.intersection(pr)
		p = p.get_parent()
	return r


func _is_decorative_name(nm: String) -> bool:
	for k: String in ["Vert", "Seal", "Stamp", "Pillar", "Marquee", "Ticker", "Parallax", "Weather", "Floating", "Toast", "Callout", "Damage"]:
		if k in nm:
			return true
	return false


func _is_hotspot_button(b: BaseButton) -> bool:
	var nm := str(b.name)
	if nm.begins_with("ActorButton_") or "Hotspot" in nm or "Hitbox" in nm or "Backdrop" in nm:
		return true
	if b is Button and (b as Button).flat and (b as Button).text.strip_edges().is_empty():
		return true
	return false


func _is_descendant_of(a: Node, b: Node) -> bool:
	var p := a.get_parent()
	while p != null:
		if p == b:
			return true
		p = p.get_parent()
	return false


func _find_topmost_modal_root(surface_root: Control, vp_area: float) -> Control:
	var best: Control = null
	var best_z := -999999
	var stack: Array[Node] = []
	for ch: Node in surface_root.get_children():
		stack.append(ch)
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if not (n is Control):
			continue
		var c := n as Control
		if not c.visible or c.modulate.a <= 0.05:
			continue
		if c.mouse_filter == Control.MOUSE_FILTER_STOP and c.get_child_count() > 0:
			var r := c.get_global_rect()
			var nm := str(c.name)
			if r.size.x * r.size.y >= vp_area * 0.50 and ("Modal" in nm or "Confirm" in nm or "Overlay" in nm or "CardPanel" in nm):
				var eff_z := c.z_index if not c.z_as_relative else (c.z_index + 10)
				if eff_z >= best_z:
					best_z = eff_z
					best = c
		for ch2: Node in c.get_children():
			stack.append(ch2)
	return best if best != null else surface_root


func _fmt_rect(r: Rect2) -> String:
	return "(%.0f,%.0f %.0fx%.0f)" % [r.position.x, r.position.y, r.size.x, r.size.y]


func _inspect_control_tree(surface_root: Control, surface_name: String, res_tag: String, fps_badge: Control = null) -> void:
	if surface_root == null or not is_instance_valid(surface_root) or not surface_root.is_visible_in_tree():
		return
	var vp_size := surface_root.get_viewport_rect().size
	if vp_size.x <= 1.0 or vp_size.y <= 1.0:
		return
	var vp_rect := Rect2(Vector2.ZERO, vp_size)
	var vp_area := vp_size.x * vp_size.y
	var scan_root := _find_topmost_modal_root(surface_root, vp_area)

	var active_buttons: Array[Dictionary] = []
	var stack: Array[Node] = [scan_root]

	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if not (n is Control):
			for ch: Node in n.get_children():
				stack.append(ch)
			continue
		var c := n as Control
		if not c.visible or c.modulate.a <= 0.02 or c.self_modulate.a <= 0.02:
			continue
		if c == fps_badge:
			continue
		var rect := c.get_global_rect()
		var clipped := _has_clipping_ancestor(c, surface_root)
		var nm := str(c.name)

		if c is BaseButton:
			var b := c as BaseButton
			var b_area := rect.size.x * rect.size.y
			var is_bg_dismiss := b_area > vp_area * 0.50
			if not is_bg_dismiss and rect.size.x > 0.5 and rect.size.y > 0.5:
				if not _is_hotspot_button(b):
					var eff_r := _effective_visible_rect(b, surface_root)
					if eff_r.size.x >= 2.0 and eff_r.size.y >= 2.0:
						active_buttons.append({"btn": b, "rect": eff_r})
				if not clipped:
					var tol := 8.0
					if rect.position.x < -tol or rect.position.y < -tol or rect.end.x > vp_rect.size.x + tol or rect.end.y > vp_rect.size.y + tol:
						_warn("OOB", "[%s][%s] Button '%s' out of %s (rect=%s)" % [res_tag, surface_name, nm, str(vp_size), _fmt_rect(rect)])
			if b is Button:
				var btn := b as Button
				var bt := btn.text.strip_edges()
				if not bt.is_empty():
					if rect.size.x < 24.0 or rect.size.y < 20.0:
						_warn("TINY_BTN", "[%s][%s] Button '%s' tiny (%s) text='%s'" % [res_tag, surface_name, nm, str(rect.size.round()), bt.left(24)])
					if btn.clip_text or btn.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING:
						var bf := btn.get_theme_font("font")
						var bfs := btn.get_theme_font_size("font_size")
						if bf != null and rect.size.x > 4.0:
							var need_w := bf.get_string_size(bt, HORIZONTAL_ALIGNMENT_LEFT, -1, bfs).x
							if need_w > rect.size.x + 12.0:
								_warn("TEXT_CLIP", "[%s][%s] Button '%s' clips text (need=%.0fpx have=%.0fpx text='%s')" % [res_tag, surface_name, nm, need_w, rect.size.x, bt.left(24)])
					for tok: String in BAD_TEXT_TOKENS:
						if tok in bt:
							_warn("BAD_TEXT", "[%s][%s] Button '%s' has token '%s': %s" % [res_tag, surface_name, nm, tok, bt.left(40)])

		elif c is Label:
			var l := c as Label
			var txt := l.text.strip_edges()
			if not txt.is_empty():
				for tok: String in BAD_TEXT_TOKENS:
					if tok in txt:
						_warn("BAD_TEXT", "[%s][%s] Label '%s' has token '%s': %s" % [res_tag, surface_name, nm, tok, txt.left(40)])
				if not clipped and not _is_decorative_name(nm):
					var tol_l := 12.0
					if rect.position.x < -tol_l or rect.position.y < -tol_l or rect.end.x > vp_rect.size.x + tol_l or rect.end.y > vp_rect.size.y + tol_l:
						_warn("OOB", "[%s][%s] Label '%s' out of %s (rect=%s text='%s')" % [res_tag, surface_name, nm, str(vp_size), _fmt_rect(rect), txt.left(20)])
				if l.autowrap_mode != TextServer.AUTOWRAP_OFF and txt.length() >= 5 and rect.size.x > 0.0 and rect.size.x < 24.0 and rect.size.y > 68.0 and not _is_decorative_name(nm):
					_warn("TEXT_SQUASH", "[%s][%s] Label '%s' squashed (%s) text='%s'" % [res_tag, surface_name, nm, str(rect.size.round()), txt.left(24)])

		for ch: Node in c.get_children():
			stack.append(ch)

	# Cross-container pairwise overlap among all visible active buttons on this surface
	var btn_count := active_buttons.size()
	for i in range(btn_count):
		var d1: Dictionary = active_buttons[i]
		var b1: BaseButton = d1["btn"] as BaseButton
		var r1: Rect2 = d1["rect"] as Rect2
		for j in range(i + 1, btn_count):
			var d2: Dictionary = active_buttons[j]
			var b2: BaseButton = d2["btn"] as BaseButton
			var r2: Rect2 = d2["rect"] as Rect2
			if not r1.intersects(r2):
				continue
			var inter := r1.intersection(r2)
			if inter.size.x > 6.0 and inter.size.y > 6.0:
				if _is_descendant_of(b1, b2) or _is_descendant_of(b2, b1):
					continue
				_warn("BTN_OVERLAP", "[%s][%s] '%s' %s overlaps '%s' %s (inter=%s)" % [
					res_tag, surface_name, str(b1.name), _fmt_rect(r1), str(b2.name), _fmt_rect(r2), str(inter.size.round())
				])

	# LiveFpsHudBadge overlap check when visible
	if fps_badge != null and is_instance_valid(fps_badge) and fps_badge.is_visible_in_tree():
		var fr := fps_badge.get_global_rect()
		for d: Dictionary in active_buttons:
			var b: BaseButton = d["btn"] as BaseButton
			var br: Rect2 = d["rect"] as Rect2
			if fr.intersects(br):
				var fi := fr.intersection(br)
				if fi.size.x > 4.0 and fi.size.y > 4.0:
					_warn("FPS_OVERLAP", "[%s][%s] LiveFpsHudBadge %s overlaps '%s' %s (inter=%s)" % [
						res_tag, surface_name, _fmt_rect(fr), str(b.name), _fmt_rect(br), str(fi.size.round())
					])


func _settle(frames := 2) -> void:
	for _i in range(frames):
		await process_frame


func _maybe_capture(res_tag: String, surface_name: String) -> void:
	if _capture_dir.is_empty():
		return
	if res_tag != "1600x900" and not (res_tag == "844x390" and COMPACT_CAPTURE_SURFACES.has(surface_name)):
		return
	# Use RenderingServer.force_draw(true) instead of frame_post_draw so locked/DPMS X11 :0 never hangs
	RenderingServer.force_draw(true)
	await process_frame
	RenderingServer.force_draw(true)
	var img := root.get_texture().get_image()
	if img != null and not img.is_empty():
		var safe := surface_name.replace("/", "_").replace(" ", "_")
		img.save_png(_capture_dir.path_join("%s__%s.png" % [res_tag, safe]))


func _audit_surface(res_tag: String, surface_name: String, node: Control, fps_badge: Control = null) -> void:
	_check(node != null and is_instance_valid(node), "[%s] Surface '%s' opened validly" % [res_tag, surface_name])
	if node != null and is_instance_valid(node):
		_inspect_control_tree(node, surface_name, res_tag, fps_badge)
		await _maybe_capture(res_tag, surface_name)


func _audit_live_ui_surfaces(pack: Dictionary) -> void:
	var t0 := Time.get_ticks_msec()
	var orphans_start := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))

	var packed_scene := load("res://scenes/chapter1.tscn") as PackedScene
	_check(packed_scene != null, "scenes/chapter1.tscn loads cleanly")
	if packed_scene == null:
		return

	var lib := packed_scene.instantiate() as Control
	var rtag := "audit2_" + str(Time.get_ticks_usec())
	lib.set("save_base_dir", "user://test_runs/e2e_ch1_" + rtag)
	lib.set("city_save_prefix", "user://test_runs/e2e_city_" + rtag)
	lib.set("save_slots_dir", "user://test_runs/e2e_slots_" + rtag)
	lib.set("legacy_path", "user://test_runs/e2e_legacy_" + rtag + ".json")
	root.add_child(lib)
	await _settle(3)

	# Enable LiveFpsHudBadge during audit so we catch any top-bar overlap
	var fps_st := SettingsStoreCls.set_val("show_fps", true)
	lib.call("_on_settings_changed", fps_st)
	var fps_badge := lib.find_child("LiveFpsHudBadge", true, false) as Control

	var res_configs := [
		{"tag": "1600x900", "size": Vector2i(1600, 900), "csize": Vector2i(1600, 900)},
		{"tag": "1440x900", "size": Vector2i(1440, 900), "csize": Vector2i(1440, 900)},
		{"tag": "844x390", "size": Vector2i(844, 390), "csize": Vector2i(1558, 720)},
	]

	for rc: Dictionary in res_configs:
		if _is_watchdog_expired():
			break
		var res_tag := str(rc["tag"])
		var target_sz: Vector2i = rc["size"] as Vector2i
		var target_cs: Vector2i = rc["csize"] as Vector2i
		root.size = target_sz
		root.content_scale_size = target_cs
		if lib.has_method("_apply_compact_landscape_scale"):
			lib.call("_apply_compact_landscape_scale")
		await _settle(2)

		# 1. Release Title Screen
		if lib.find_child("XiakeReleaseTitleScreen", true, false) == null:
			lib.call("_mount_release_title_screen")
			await _settle(2)
		await _audit_surface(res_tag, "title", lib.find_child("XiakeReleaseTitleScreen", true, false) as Control, fps_badge)

		# 2. Onboarding Modal
		var new_btn := lib.find_child("ReleaseNewJourneyBtn", true, false) as Button
		if new_btn != null:
			new_btn.pressed.emit()
			await _settle(2)
			var ob_modal := lib.find_child("ReleaseOnboardingModal", true, false) as Control
			await _audit_surface(res_tag, "onboarding", ob_modal, fps_badge)
			if ob_modal != null:
				var close_ob := ob_modal.find_child("CloseOnboardingBtn", true, false) as Button
				if close_ob != null:
					close_ob.pressed.emit()
				else:
					ob_modal.visible = false
				await _settle(1)

		# 3-10. Global overlays
		lib.call("_open_home_guide", 0)
		await _settle(2)
		await _audit_surface(res_tag, "home_guide", lib.get("_home_guide_overlay") as Control, fps_badge)
		lib.call("_close_home_guide")
		await _settle(1)

		lib.call("_open_settings_overlay")
		await _settle(2)
		await _audit_surface(res_tag, "settings", lib.get("_settings_overlay") as Control, fps_badge)
		lib.call("_close_settings_overlay")
		await _settle(1)

		lib.call("_open_save_overlay")
		await _settle(2)
		await _audit_surface(res_tag, "save_slots", lib.get("_save_overlay") as Control, fps_badge)
		lib.call("_close_save_overlay")
		await _settle(1)

		lib.call("_open_codex_overlay")
		await _settle(2)
		await _audit_surface(res_tag, "codex", lib.get("_codex_overlay") as Control, fps_badge)
		lib.call("_close_codex_overlay")
		await _settle(1)

		lib.call("_open_cast_dossier_overlay", "lu_chenzhou")
		await _settle(2)
		await _audit_surface(res_tag, "cast_dossier", lib.get("_cast_dossier_overlay") as Control, fps_badge)
		lib.call("_close_cast_dossier_overlay")
		await _settle(1)

		lib.call("_open_song_grand_map_overlay", "chengdu")
		await _settle(2)
		await _audit_surface(res_tag, "song_grand_map", lib.get("_song_grand_map_overlay") as Control, fps_badge)
		lib.call("_close_song_grand_map_overlay")
		await _settle(1)

		lib.call("_open_achievements_overlay")
		await _settle(2)
		await _audit_surface(res_tag, "achievements", lib.get("_achievements_overlay") as Control, fps_badge)
		lib.call("_close_achievements_overlay")
		await _settle(1)

		lib.call("_open_ending_gallery", true, "banter")
		await _settle(2)
		await _audit_surface(res_tag, "ending_banter", lib.get("_ending_gallery_overlay") as Control, fps_badge)
		lib.call("_close_ending_gallery")
		await _settle(1)

		lib.call("_open_ending_gallery", true, "verdict")
		await _settle(2)
		var eg_v := lib.get("_ending_gallery_overlay") as Control
		await _audit_surface(res_tag, "ending_verdict", eg_v, fps_badge)
		if eg_v != null:
			eg_v.call("_open_jianxin_poster")
			await _settle(2)
			var p_ov := eg_v.get_node_or_null("WuxiaJianxinPosterOverlay") as Control
			if p_ov != null:
				await _audit_surface(res_tag, "jianxin_poster", p_ov, fps_badge)
				p_ov.queue_free()
				await _settle(1)
		lib.call("_close_ending_gallery")
		await _settle(1)

		# 11. Story Theatre: 4-choice initiation
		lib.call("_open_story_theatre", "story_shushan_initiation")
		await _settle(2)
		var st_ov := lib.get("_story_theatre_overlay") as Control
		if st_ov != null:
			var guard := 0
			while st_ov.find_child("StoryChoiceBtn_0", true, false) == null and guard < 12:
				guard += 1
				var nb := st_ov.find_child("StoryNextBeatButton", true, false) as Button
				if nb == null:
					break
				nb.pressed.emit()
				await _settle(1)
		await _audit_surface(res_tag, "story_init", st_ov, fps_badge)
		lib.call("_close_story_theatre")
		await _settle(1)

		# 12. Story Theatre: Ch7 4-choice dark/patch resolution
		var prev_sess_s: RefCounted = lib.get("_session") as RefCounted
		var tmp_ch7 := SessionCls.new()
		tmp_ch7.configure(pack)
		var fl7: Dictionary = (tmp_ch7.state as Dictionary).get("flags", {}) as Dictionary
		fl7["rm_active"] = true
		fl7["rm_shadow_heart"] = 75
		fl7["rm_harm_l"] = true
		lib.set("_session", tmp_ch7)
		lib.set("_view_mode", "game")
		lib.call("_open_story_theatre", "story_ch7_post_resolution")
		await _settle(2)
		var st_ch7 := lib.get("_story_theatre_overlay") as Control
		if st_ch7 != null:
			var guard7 := 0
			while st_ch7.find_child("StoryChoiceBtn_0", true, false) == null and guard7 < 12:
				guard7 += 1
				var nb7 := st_ch7.find_child("StoryNextBeatButton", true, false) as Button
				if nb7 == null:
					break
				nb7.pressed.emit()
				await _settle(1)
		await _audit_surface(res_tag, "story_ch7", st_ch7, fps_badge)
		lib.call("_close_story_theatre")
		await _settle(1)

		# 13. Story Theatre: Ch0 Early-Ending Confirm Modal
		lib.call("_open_story_theatre", "story_ch0_teahouse_open")
		await _settle(2)
		var st_ee := lib.get("_story_theatre_overlay") as Control
		if st_ee != null:
			var guard_ee := 0
			while st_ee.find_child("StoryChoiceBtn_4", true, false) == null and guard_ee < 14:
				guard_ee += 1
				var nbe := st_ee.find_child("StoryNextBeatButton", true, false) as Button
				if nbe == null:
					break
				nbe.pressed.emit()
				await _settle(1)
			var cb4 := st_ee.find_child("StoryChoiceBtn_4", true, false) as Button
			if cb4 != null:
				cb4.pressed.emit()
				await _settle(2)
		await _audit_surface(res_tag, "story_early_ending", st_ee, fps_badge)
		lib.call("_close_story_theatre")
		lib.set("_session", prev_sess_s)
		lib.set("_view_mode", "library")
		lib.call("_render")
		await _settle(1)

		# 14-20. Core Mode Overlays (Build, Shop, Minigame, Stroll, Summary, Finale, BattleReport)
		lib.call("_open_build_overlay", true)
		await _settle(2)
		await _audit_surface(res_tag, "build", lib.get("_build_overlay") as Control, fps_badge)
		lib.call("_close_build_overlay")
		await _settle(1)

		lib.call("_open_shop_overlay", "chengdu")
		await _settle(2)
		var shop_ov := lib.get("_shop_overlay") as Control
		await _audit_surface(res_tag, "shop_chengdu", shop_ov, fps_badge)
		if is_instance_valid(shop_ov):
			shop_ov.queue_free()
			lib.set("_shop_overlay", null)
		await _settle(1)

		lib.call("_open_minigame", "herb", true)
		await _settle(2)
		await _audit_surface(res_tag, "minigame_herb", lib.get("_minigame_overlay") as Control, fps_badge)
		lib.call("_close_minigame")
		await _settle(1)

		lib.call("_open_stroll_encounter", "tinglan", true, "stroll_corridor", "")
		await _settle(2)
		await _audit_surface(res_tag, "stroll", lib.get("_stroll_overlay") as Control, fps_badge)
		lib.call("_close_stroll_encounter")
		await _settle(1)

		var tmp_s := SessionCls.new()
		tmp_s.configure(pack)
		lib.set("_session", tmp_s)
		lib.call("_open_three_day_summary")
		await _settle(2)
		await _audit_surface(res_tag, "three_day_summary", lib.get("_summary_overlay") as Control, fps_badge)
		lib.call("_close_three_day_summary")
		await _settle(1)

		lib.call("_open_slice_finale")
		await _settle(2)
		await _audit_surface(res_tag, "slice_finale", lib.get("_slice_finale_overlay") as Control, fps_badge)
		lib.call("_close_slice_finale")
		await _settle(1)

		lib.call("_open_battle_report", {"won": true, "title": "松院试锋", "rounds": 3, "mvp": "江砚秋", "silver": 45})
		await _settle(2)
		await _audit_surface(res_tag, "battle_report", lib.get("_battle_report_overlay") as Control, fps_badge)
		lib.call("_close_battle_report")
		await _settle(1)

		lib.call("_open_month_almanac")
		await _settle(2)
		await _audit_surface(res_tag, "month_almanac", lib.get("_month_almanac_overlay") as Control, fps_badge)
		lib.call("_close_month_almanac")
		await _settle(1)

		lib.call("_open_month_graduation")
		await _settle(2)
		await _audit_surface(res_tag, "month_graduation", lib.get("_month_graduation_overlay") as Control, fps_badge)
		lib.call("_close_month_graduation")
		await _settle(1)

		lib.call("_open_legacy_hall")
		await _settle(2)
		await _audit_surface(res_tag, "legacy_hall", lib.get("_legacy_hall_overlay") as Control, fps_badge)
		lib.call("_close_legacy_hall")
		await _settle(1)

		lib.call("_open_month_event", "year_ev_01")
		await _settle(2)
		await _audit_surface(res_tag, "month_event", lib.get("_month_event_overlay") as Control, fps_badge)
		lib.call("_close_month_event")
		await _settle(1)

		lib.set("_session", prev_sess_s)

		# 21-27. Endgame / Side-Mode Overlays
		lib.call("_open_chapter2_overlay", false)
		await _settle(2)
		await _audit_surface(res_tag, "chapter2", lib.get("_ch2_overlay") as Control, fps_badge)
		lib.call("_close_chapter2_overlay")
		await _settle(1)

		lib.call("_open_chapter3_overlay")
		await _settle(2)
		await _audit_surface(res_tag, "chapter3", lib.get("_ch3_overlay") as Control, fps_badge)
		lib.call("_close_chapter3_overlay")
		await _settle(1)

		lib.call("_open_tower_overlay", false)
		await _settle(2)
		await _audit_surface(res_tag, "sword_tower", lib.get("_tower_overlay") as Control, fps_badge)
		lib.call("_close_tower_overlay")
		await _settle(1)

		lib.call("_open_puzzle_overlay")
		await _settle(2)
		await _audit_surface(res_tag, "puzzles", lib.get("_puzzle_overlay") as Control, fps_badge)
		lib.call("_close_puzzle_overlay")
		await _settle(1)

		lib.call("_open_daily_trial_overlay", "")
		await _settle(2)
		await _audit_surface(res_tag, "daily_trial", lib.get("_daily_trial_overlay") as Control, fps_badge)
		lib.call("_close_daily_trial_overlay")
		await _settle(1)

		lib.call("_open_sandbox_arena_overlay", {})
		await _settle(2)
		await _audit_surface(res_tag, "sandbox_arena", lib.get("_sandbox_arena_overlay") as Control, fps_badge)
		lib.call("_close_sandbox_arena_overlay")
		await _settle(1)

		lib.call("_open_ten_stages_gallery")
		await _settle(2)
		var ts_ov := lib.get("_ten_stages_overlay") as Control
		await _audit_surface(res_tag, "ten_stages_gallery", ts_ov, fps_badge)
		if is_instance_valid(ts_ov):
			ts_ov.queue_free()
			lib.set("_ten_stages_overlay", null)
		await _settle(1)

		# 28-32. Chronicles & Roam Stages
		lib.call("_open_chengdu_chronicle_overlay", "views")
		await _settle(2)
		await _audit_surface(res_tag, "chengdu_chronicle", lib.get("_chengdu_chronicle_overlay") as Control, fps_badge)
		lib.call("_close_chengdu_chronicle_overlay")
		await _settle(1)

		lib.call("_open_westlake_ten_views_overlay", "views")
		await _settle(2)
		await _audit_surface(res_tag, "westlake_ten_views", lib.get("_westlake_ten_views_overlay") as Control, fps_badge)
		lib.call("_close_westlake_ten_views_overlay")
		await _settle(1)

		lib.call("_open_century_park")
		await _settle(2)
		await _audit_surface(res_tag, "century_park", lib.get("_century_park_stage") as Control, fps_badge)
		lib.call("_close_century_park")
		await _settle(1)

		lib.call("_open_tea_walk_direct")
		await _settle(2)
		var tea := lib.get("_tea_walk_stage") as Control
		await _audit_surface(res_tag, "tea_walk", tea, fps_badge)
		if is_instance_valid(tea):
			tea.queue_free()
			lib.set("_tea_walk_stage", null)
		await _settle(1)

		lib.call("_open_tianheng_promise_camp", true)
		await _settle(2)
		var camp := lib.get("_promise_camp_stage") as Control
		await _audit_surface(res_tag, "promise_camp", camp, fps_badge)
		if is_instance_valid(camp):
			camp.queue_free()
			lib.set("_promise_camp_stage", null)
		await _settle(1)

		# 33. 3D Scenic Battle + BattleSettingsDrawer open
		lib.call("open_scenic_battle_stage", "stage_pine_cliff")
		await _settle(3)
		var fv := lib.get("_formation") as Control
		if fv != null:
			var drawer := fv.find_child("BattleSettingsDrawer", true, false) as Control
			if drawer != null:
				drawer.visible = true
			await _settle(1)
		await _audit_surface(res_tag, "battle", fv, fps_badge)
		lib.call("_close_formation")
		await _settle(1)

		print("  [MOD 3 UI audit @ %s] done" % res_tag)

	# 34. Live 2D Cultivation Hub (launch once, resize across all 3 resolutions)
	if not _is_watchdog_expired():
		lib.call("_perform_launch", 0, "full_journey")
		await _settle(3)
		lib.call("_close_story_theatre")
		await _settle(2)
		for rc: Dictionary in res_configs:
			var rt := str(rc["tag"])
			root.size = rc["size"] as Vector2i
			root.content_scale_size = rc["csize"] as Vector2i
			if lib.has_method("_apply_compact_landscape_scale"):
				lib.call("_apply_compact_landscape_scale")
			await _settle(2)
			await _audit_surface(rt, "cultivation_hub", lib.get("_screen") as Control, fps_badge)

	# 35-36. Twin City Hosts (instantiate each ONCE, resize across all 3 resolutions)
	for city_id: String in ["chengdu", "hangzhou"]:
		if _is_watchdog_expired():
			break
		lib.call("_open_city_host", city_id, true)
		await _settle(4)
		var host := lib.get("_active_city_host") as Control
		for rc: Dictionary in res_configs:
			var rt := str(rc["tag"])
			root.size = rc["size"] as Vector2i
			root.content_scale_size = rc["csize"] as Vector2i
			if lib.has_method("_apply_compact_landscape_scale"):
				lib.call("_apply_compact_landscape_scale")
			await _settle(2)
			await _audit_surface(rt, city_id + "_host", host, fps_badge)
		lib.call("_close_city_host", city_id, {})
		await _settle(2)

	lib.queue_free()
	await _settle(3)
	var orphans_end := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	if orphans_end > orphans_start:
		_warn("ORPHAN_LEAK", "Orphan nodes increased during UI audit: %d -> %d (+%d)" % [orphans_start, orphans_end, orphans_end - orphans_start])
	print("  [MOD 3 multi-res UI total] orphans=%d->%d (%d ms)" % [orphans_start, orphans_end, Time.get_ticks_msec() - t0])
