extends SceneTree

## Story Graph & Anti-Softlock Live Verification Suite (Layer 3 + Runtime Exporter):
##  1. Exports full runtime graph metadata (chapters, scenes, Ch0 mapping, Shushan/Chengdu/Hangzhou side quests, bonds, dispatches, Ch2/Ch3 stops)
##     to JSON at OS.get_environment("SHU_GRAPH_EXPORT") or /tmp/shu_story_graph_runtime.json.
##  2. Validates all side-quest / bond / dispatch / city-act references against live data tables.
##  3. Drives scenes/chapter1.tscn live UI end-to-end across 4 full Ch0 -> Ch9 -> 《江湖判词》 routes:
##     - righteous_tinglan (Tea x Wit, Promise L, includes battle-defeat & early-dismiss recovery check)
##     - righteous_chuxi_patched (Scribe x Block, Ch2 workshop skirmish, C4 ledger harm + Ch7 scar patch, Promise C)
##     - dark_iron (Escort x Block, shadow >= 60, Ch7 iron split, Ch8/Ch9 iron epilogue)
##     - dark_opera (Herb x Evade, shadow >= 60, Ch7 opera split, Ch8/Ch9 opera epilogue)

const JourneyDirCls := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const ChapterLoaderCls := preload("res://scripts/chapter1/shu_chapter_loader.gd")
const StrollCls := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
const ChengduDirCls := preload("res://scripts/chapter1/chengdu_bashu_views_director.gd")
const HangzhouDirCls := preload("res://scripts/chapter1/westlake_ten_views_director.gd")
const Ch2DirCls := preload("res://scripts/chapter1/chapter2_director.gd")
const Ch3DirCls := preload("res://scripts/chapter1/chapter3_assembly_director.gd")
const RomanceStateCls := preload("res://scripts/chapter1/shu_romance_state.gd")
const VerdictCls := preload("res://scripts/chapter1/shu_verdict_generator.gd")
const SaveOverlayCls := preload("res://scripts/chapter1/chapter1_save_overlay.gd")

var _checks := 0
var _failures := 0


func _check(cond: bool, label: String) -> void:
	_checks += 1
	if not cond:
		_failures += 1
		push_error("FAIL: " + label)
		print("FAIL: " + label)


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	print("=== Story Graph Audit & Live 4-Route Verification ===")
	ChapterLoaderCls.clear_cache()

	var export_data := _collect_runtime_metadata()
	_verify_side_quest_references(export_data)

	var route_traces: Array[Dictionary] = []
	for cfg: Dictionary in [
		{
			"id": "righteous_tinglan",
			"title": "正线守正 · 沈听岚线（茶坊×巧计）",
			"test_recovery": true,
			"promise_target": "L",
			"choice_map": {
				"story_ch0_teahouse_open": 0,
				"story_ch0_breakout": 2,
				"story_ch0_oath_and_dawn": 0,
				"story_ch0_mist_pass": 0,
				"story_ch1_baishi_post_ch0": 0,
				"story_ch1_fellows_and_water": 0,
				"story_ch1_guicha_and_stele": 0,
				"story_ch1_zhou_reply": 0,
				"story_ch2_q_ferry_workshop": 0,
				"story_ch2_l2_slow_half_inch": 1,
				"story_ch4_h2_nine_lamps": 0,
				"story_ch4_h1_h4_decision": 0,
				"story_ch5_m5_gushan": 0,
				"story_ch5_l4_shushan_letter": 0,
				"story_ch5_m5_fire_and_c4": 0,
				"story_ch6_m6_sluice_model": 0,
				"story_ch6_c5_l5_confession": 0,
				"story_ch6_l5_rain_firepit": 0,
				"story_ch7_m7_address_burn": 0,
			},
		},
		{
			"id": "righteous_chuxi_patched",
			"title": "正线带疤重圆 · 林楚汐线（书生×硬挡）",
			"test_recovery": false,
			"promise_target": "C",
			"choice_map": {
				"story_ch0_teahouse_open": 2,
				"story_ch0_breakout": 0,
				"story_ch0_oath_and_dawn": 0,
				"story_ch0_mist_pass": 0,
				"story_ch1_baishi_post_ch0": 1,
				"story_ch1_fellows_and_water": 1,
				"story_ch1_guicha_and_stele": 1,
				"story_ch1_zhou_reply": 1,
				"story_ch2_q_ferry_workshop": 3,
				"story_ch2_l2_slow_half_inch": 1,
				"story_ch4_h2_nine_lamps": 0,
				"story_ch4_h1_h4_decision": 0,
				"story_ch5_m5_gushan": 0,
				"story_ch5_l4_shushan_letter": 0,
				"story_ch5_m5_fire_and_c4": 1,
				"story_ch6_m6_sluice_model": 0,
				"story_ch6_c5_l5_confession": 0,
				"story_ch6_l5_rain_firepit": 0,
				"story_ch7_m7_address_burn": 2,
				"story_ch7_post_resolution": 0,
			},
		},
		{
			"id": "dark_iron",
			"title": "黑化甲 · 孤锋镇世（镖局×硬挡）",
			"test_recovery": false,
			"promise_target": "none",
			"dark_route": "iron",
			"choice_map": {
				"story_ch0_teahouse_open": 1,
				"story_ch0_breakout": 0,
				"story_ch0_oath_and_dawn": 3,
				"story_ch0_mist_pass": 1,
				"story_ch1_baishi_post_ch0": 0,
				"story_ch2_q_ferry_workshop": 1,
				"story_ch2_l2_slow_half_inch": 0,
				"story_ch4_h1_h4_decision": 1,
				"story_ch5_m5_fire_and_c4": 1,
				"story_ch6_c5_l5_confession": 1,
				"story_ch7_m7_address_burn": 1,
			},
		},
		{
			"id": "dark_opera",
			"title": "黑化乙 · 双面焚戏（采药×轻功）",
			"test_recovery": false,
			"promise_target": "none",
			"dark_route": "opera",
			"choice_map": {
				"story_ch0_teahouse_open": 3,
				"story_ch0_breakout": 1,
				"story_ch0_oath_and_dawn": 1,
				"story_ch0_mist_pass": 1,
				"story_ch1_baishi_post_ch0": 2,
				"story_ch2_q_ferry_workshop": 2,
				"story_ch2_l2_slow_half_inch": 0,
				"story_ch4_h1_h4_decision": 1,
				"story_ch5_m5_fire_and_c4": 1,
				"story_ch6_c5_l5_confession": 1,
				"story_ch7_m7_address_burn": 1,
			},
		},
	]:
		var tr := await _drive_mainline_route(cfg)
		route_traces.append(tr)

	export_data["live_routes"] = route_traces
	export_data["checks"] = _checks
	export_data["failures"] = _failures

	var export_path := OS.get_environment("SHU_GRAPH_EXPORT").strip_edges()
	if export_path.is_empty():
		export_path = "/tmp/shu_story_graph_runtime.json"
	var f := FileAccess.open(export_path, FileAccess.WRITE)
	_check(f != null, "Exports runtime story graph JSON to %s" % export_path)
	if f != null:
		f.store_string(JSON.stringify(export_data, "  "))
		f.close()

	print("Story graph audit tests finished: %d check(s), %d failure(s)." % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


func _collect_runtime_metadata() -> Dictionary:
	var story_scenes_meta: Dictionary = {}
	for k: Variant in JourneyDirCls.STORY_SCENES.keys():
		var sid := str(k)
		var sc: Dictionary = JourneyDirCls.STORY_SCENES[k] as Dictionary
		var choices_out: Array = []
		for ch: Variant in (sc.get("choices", []) as Array):
			if ch is Dictionary:
				var cd := ch as Dictionary
				choices_out.append({
					"label": str(cd.get("label", "")),
					"next_action": str(cd.get("next_action", "")),
					"flags": (cd.get("flags", {}) as Dictionary).keys(),
					"early_ending": str((cd.get("early_ending", {}) as Dictionary).get("id", "")),
				})
		story_scenes_meta[sid] = {
			"chapter": str(sc.get("chapter", "")),
			"title": str(sc.get("title", "")),
			"next_action": str(sc.get("next_action", "")),
			"finish_flags": (sc.get("finish_flags", {}) as Dictionary).keys(),
			"choices": choices_out,
		}

	var mapping_keys := [
		"story_shushan_initiation",
		"story_shushan_after_courtyard",
		"story_depart_shushan",
		"story_ch2_chengdu_pre",
		"story_ch2_chengdu_post",
		"story_ch2_hangzhou_pre",
		"story_ch2_hangzhou_post",
		"story_ch2_altar_pre",
		"story_ch2_altar_post",
		"story_tianheng_summit_pre",
		"story_ch3_north_pass_pre",
		"story_ch3_north_pass_post",
	]
	var ch0_mapping: Dictionary = {}
	for mk: String in mapping_keys:
		ch0_mapping[mk] = {
			"righteous": JourneyDirCls._mapped_ch0_campaign_scene_id(mk, {"ch0_completed": true}),
			"iron": JourneyDirCls._mapped_ch0_campaign_scene_id(mk, {"ch0_completed": true, "rm_dark_iron": true}),
			"opera": JourneyDirCls._mapped_ch0_campaign_scene_id(mk, {"ch0_completed": true, "rm_dark_opera": true}),
		}

	var all_enc_ids: Dictionary = {}
	for arr: Variant in [
		StrollCls.ENCOUNTERS,
		StrollCls.HEROINE_STORY_ENCOUNTERS,
		StrollCls.VILLAIN_STORY_ENCOUNTERS,
		StrollCls.CROSS_CITY_CHAIN_ENCOUNTERS,
		StrollCls.SERENDIPITY_ENCOUNTERS,
		StrollCls.CITY_SERENDIPITY_ENCOUNTERS,
	]:
		if arr is Array:
			for item: Variant in (arr as Array):
				if item is Dictionary:
					var eid := str((item as Dictionary).get("id", ""))
					if not eid.is_empty():
						all_enc_ids[eid] = str((item as Dictionary).get("speaker", ""))

	var heroine_meta: Array = []
	for h: Variant in StrollCls.HEROINE_STORY_ENCOUNTERS:
		if h is Dictionary:
			var hd := h as Dictionary
			heroine_meta.append({
				"id": str(hd.get("id", "")),
				"heroine_id": str(hd.get("heroine_id", "")),
				"act": int(hd.get("act", 0)),
				"city_id": str(hd.get("city_id", "")),
				"scene_id": str(hd.get("scene_id", "")),
				"req_flag": str(hd.get("req_flag", "")),
				"flag": str(hd.get("flag", "")),
				"title": str(hd.get("speaker", "")),
			})

	var villain_meta: Array = []
	for vi: Variant in StrollCls.VILLAIN_STORY_ENCOUNTERS:
		if vi is Dictionary:
			var vd := vi as Dictionary
			villain_meta.append({
				"id": str(vd.get("id", "")),
				"villain_id": str(vd.get("villain_id", "")),
				"act": int(vd.get("act", 0)),
				"city_id": str(vd.get("city_id", "")),
				"scene_id": str(vd.get("scene_id", "")),
				"req_flag": str(vd.get("req_flag", "")),
				"flag": str(vd.get("flag", "")),
				"title": str(vd.get("speaker", "")),
			})

	var cross_meta: Array = []
	for cm: Variant in StrollCls.CROSS_CITY_CHAIN_ENCOUNTERS:
		if cm is Dictionary:
			var cd := cm as Dictionary
			cross_meta.append({
				"id": str(cd.get("id", "")),
				"city_id": str(cd.get("city_id", "")),
				"scene_id": str(cd.get("scene_id", "")),
				"req_flag": str(cd.get("req_flag", "")),
				"flag": str(cd.get("flag", "")),
				"title": str(cd.get("speaker", "")),
			})

	var resolved_city_scenes: Array[String] = []
	for act_list: Array in [ChengduDirCls.CHENGDU_MAIN_ACTS, HangzhouDirCls.HANGZHOU_MAIN_ACTS]:
		for act_v: Variant in act_list:
			var act := act_v as Dictionary
			for k_s: String in ["story_scene_id", "post_story_id"]:
				var sid_c := str(act.get(k_s, ""))
				if not sid_c.is_empty() and not JourneyDirCls.get_story_scene(sid_c, {"ch0_completed": true}).is_empty() and not (sid_c in resolved_city_scenes):
					resolved_city_scenes.append(sid_c)
	for sq_list: Array in [ChengduDirCls.CHENGDU_SIDE_QUESTS, HangzhouDirCls.HANGZHOU_SIDE_QUESTS]:
		for sq_v: Variant in sq_list:
			var sq := sq_v as Dictionary
			var sid_sq := str(sq.get("story_id", ""))
			if not sid_sq.is_empty() and not JourneyDirCls.get_story_scene(sid_sq, {"ch0_completed": true}).is_empty() and not (sid_sq in resolved_city_scenes):
				resolved_city_scenes.append(sid_sq)

	return {
		"ten_chapters": JourneyDirCls.TEN_CHAPTERS.duplicate(true),
		"story_scenes": story_scenes_meta,
		"ch0_scene_mapping": ch0_mapping,
		"shushan_side_quests": StrollCls.SIDE_QUESTS.duplicate(true),
		"companion_bonds": StrollCls.COMPANION_BONDS.duplicate(true),
		"dispatches": StrollCls.DISPATCHES.duplicate(true),
		"heroine_arcs": heroine_meta,
		"villain_arcs": villain_meta,
		"cross_city_arcs": cross_meta,
		"all_encounter_ids": all_enc_ids.keys(),
		"chengdu_main_acts": ChengduDirCls.CHENGDU_MAIN_ACTS.duplicate(true),
		"chengdu_side_quests": ChengduDirCls.CHENGDU_SIDE_QUESTS.duplicate(true),
		"hangzhou_main_acts": HangzhouDirCls.HANGZHOU_MAIN_ACTS.duplicate(true),
		"hangzhou_side_quests": HangzhouDirCls.HANGZHOU_SIDE_QUESTS.duplicate(true),
		"resolved_city_scenes": resolved_city_scenes,
		"ch2_stops": Ch2DirCls.STOPS.duplicate(true),
		"ch3_stops": Ch3DirCls.STOPS.duplicate(true),
	}


func _verify_side_quest_references(meta: Dictionary) -> void:
	var enc_set: Dictionary = {}
	for eid: Variant in (meta.get("all_encounter_ids", []) as Array):
		enc_set[str(eid)] = true

	for sq: Variant in StrollCls.SIDE_QUESTS:
		if not (sq is Dictionary):
			continue
		for step: Variant in ((sq as Dictionary).get("steps", []) as Array):
			var sd := step as Dictionary
			var eid := str(sd.get("enc_id", ""))
			_check(enc_set.has(eid), "Shushan SIDE_QUEST step '%s' resolves to valid encounter" % eid)

	for cb: Variant in StrollCls.COMPANION_BONDS:
		if not (cb is Dictionary):
			continue
		for t: Variant in ((cb as Dictionary).get("tiers", []) as Array):
			var td := t as Dictionary
			var eid := str(td.get("enc_id", ""))
			_check(enc_set.has(eid), "Companion bond tier '%s' resolves to valid encounter" % eid)

	for dp: Variant in StrollCls.DISPATCHES:
		if not (dp is Dictionary):
			continue
		var dpd := dp as Dictionary
		var did := str(dpd.get("id", ""))
		_check(enc_set.has(did), "Dispatch '%s' resolves to valid encounter" % did)

	for act_list: Array in [ChengduDirCls.CHENGDU_MAIN_ACTS, HangzhouDirCls.HANGZHOU_MAIN_ACTS]:
		for act_v: Variant in act_list:
			var act := act_v as Dictionary
			var sid := str(act.get("story_scene_id", ""))
			var psid := str(act.get("post_story_id", ""))
			var stop_id := str(act.get("ch2_stop_id", ""))
			if not sid.is_empty():
				var sdata := JourneyDirCls.get_story_scene(sid, {"ch0_completed": true})
				_check(not sdata.is_empty(), "City main act '%s' story '%s' resolves cleanly" % [str(act.get("id", "")), sid])
			if not psid.is_empty():
				var pdata := JourneyDirCls.get_story_scene(psid, {"ch0_completed": true})
				_check(not pdata.is_empty(), "City main act '%s' post_story '%s' resolves cleanly" % [str(act.get("id", "")), psid])
			if not stop_id.is_empty():
				var st_stop := Ch2DirCls.find_stop(stop_id)
				_check(not st_stop.is_empty(), "City main act '%s' ch2_stop '%s' exists" % [str(act.get("id", "")), stop_id])

	for sq_list: Array in [ChengduDirCls.CHENGDU_SIDE_QUESTS, HangzhouDirCls.HANGZHOU_SIDE_QUESTS]:
		for sq_v: Variant in sq_list:
			var sq := sq_v as Dictionary
			var kind := str(sq.get("kind", ""))
			if kind == "encounter":
				var eid := str(sq.get("enc_id", ""))
				_check(enc_set.has(eid), "City side quest '%s' enc_id '%s' resolves cleanly" % [str(sq.get("id", "")), eid])
			elif kind == "story":
				var sid := str(sq.get("story_id", ""))
				var sdata := JourneyDirCls.get_story_scene(sid, {"ch0_completed": true})
				_check(not sdata.is_empty(), "City side quest '%s' story_id '%s' resolves cleanly" % [str(sq.get("id", "")), sid])


func _drive_mainline_route(cfg: Dictionary) -> Dictionary:
	var rid := str(cfg.get("id", "route"))
	var choice_map := cfg.get("choice_map", {}) as Dictionary
	var visited: Array[String] = []

	var packed := load("res://scenes/chapter1.tscn") as PackedScene
	var v := packed.instantiate()
	var tag := "audit_%s_%d" % [rid, Time.get_ticks_usec()]
	v.save_base_dir = "user://test_runs/e2e_" + tag
	v.set("city_save_prefix", "user://test_runs/e2e_city_" + tag)
	v.set("save_slots_dir", "user://test_runs/e2e_slots_" + tag)
	v.set("legacy_path", "user://test_runs/e2e_leg_" + tag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame

	# Start strictly from Title -> Onboarding Modal -> Primary Red CTA
	var new_btn := v.find_child("ReleaseNewJourneyBtn", true, false) as Button
	_check(new_btn != null, "%s: Title has ReleaseNewJourneyBtn" % rid)
	if new_btn != null:
		new_btn.pressed.emit()
		await process_frame
	var confirm_btn := v.find_child("OnboardConfirmStartBtn", true, false) as Button
	_check(confirm_btn != null, "%s: OnboardingModal has OnboardConfirmStartBtn" % rid)
	if confirm_btn != null:
		confirm_btn.pressed.emit()
		await process_frame
		await process_frame

	var sess: RefCounted = v.get("_session") as RefCounted
	_check(sess != null and bool(sess.call("is_journey_mode")), "%s: Launches unified journey session" % rid)

	var tested_loss_recovery := false
	var tested_dismiss_recovery := false
	var dark_route := str(cfg.get("dark_route", ""))
	var promise_target := str(cfg.get("promise_target", "none"))
	var safety := 0

	while safety < 140:
		safety += 1
		# 1. Ending gallery reached -> done!
		var eg := v.get("_ending_gallery_overlay") as Control
		if eg != null:
			visited.append("ui:ending_gallery")
			break

		# 2. Promise Camp active (Tianheng Ch7 righteous)
		var camp := v.get("_promise_camp_stage") as Control
		if camp != null:
			visited.append("ui:tianheng_promise_camp:" + promise_target)
			if promise_target in ["L", "H", "C"]:
				camp.call("confirm_handover", promise_target)
			else:
				camp.call("confirm_solo")
			camp.call("finish_and_emit")
			await process_frame
			await process_frame
			continue

		# 3. Battle formation active
		var fm := v.get("_formation") as Control
		if fm != null:
			var fname := str(fm.name)
			var board := fm.get("_battle") as RefCounted
			if bool(cfg.get("test_recovery", false)) and not tested_loss_recovery and fname == "CourtyardHumanSkirmish":
				tested_loss_recovery = true
				if board != null:
					board.set("outcome", "负")
				fm.closed.emit()
				await process_frame
				await process_frame
				var rec_st := JourneyDirCls.compute_status(sess.get("state") as Dictionary)
				_check(str(rec_st.get("next_action_id", "")) == "_journey_courtyard_battle",
					"%s: Defeat on courtyard skirmish does not softlock (remains _journey_courtyard_battle)" % rid)
				visited.append("recovery:battle_defeat_ok")
				continue
			visited.append("battle:" + fname)
			if board != null:
				board.set("outcome", "胜")
			fm.closed.emit()
			await process_frame
			await process_frame
			continue

		# 4. Story theatre overlay active
		var ov := v.get("_story_theatre_overlay") as Control
		if ov != null:
			var cur_sid := str(ov.get("_scene_id"))
			var sc_def := ov.get("_scene_def") as Dictionary
			var resolved_sid := str(sc_def.get("scene_id", cur_sid)) if sc_def is Dictionary else cur_sid
			if resolved_sid.is_empty():
				resolved_sid = cur_sid
			if bool(cfg.get("test_recovery", false)) and not tested_dismiss_recovery and cur_sid == "story_shushan_after_courtyard":
				tested_dismiss_recovery = true
				ov.closed.emit()
				await process_frame
				await process_frame
				var dis_st := JourneyDirCls.compute_status(sess.get("state") as Dictionary)
				_check(str(dis_st.get("next_action_id", "")) == "_story_ch2_after_courtyard",
					"%s: Closing Ch2 post-courtyard theatre early recovers cleanly to _story_ch2_after_courtyard" % rid)
				visited.append("recovery:theatre_dismiss_ok")
				continue
			visited.append("story:" + resolved_sid)
			var desired_idx := 0
			var desired_substr := ""
			if (cur_sid == "story_ch7_post_resolution" or resolved_sid == "story_ch7_post_resolution") and not dark_route.is_empty():
				desired_substr = "岔路甲" if dark_route == "iron" else "岔路二"
			elif choice_map.has(resolved_sid):
				desired_idx = int(choice_map[resolved_sid])
			elif choice_map.has(cur_sid):
				desired_idx = int(choice_map[cur_sid])
			await _advance_active_theatre(ov, desired_idx, desired_substr)
			continue

		# 5. Otherwise advance via live HUD button matching compute_status()
		var cur_state := sess.get("state") as Dictionary
		var j_st := JourneyDirCls.compute_status(cur_state)
		var next_id := str(j_st.get("next_action_id", ""))
		visited.append("hud:" + next_id)
		_check(not next_id.is_empty(), "%s: Non-empty next_action_id while advancing (ch=%s)" % [rid, str(j_st.get("chapter", ""))])
		if next_id.is_empty():
			break
		if bool(j_st.get("all_done", false)) and next_id == "_journey_open_verdict":
			v.call("_on_journey_advance", next_id)
			await process_frame
			await process_frame
			continue

		# Ensure visible tracker / city banner button exists and matches expected path
		var ch_host := v.get("_active_city_host") as Control
		if ch_host != null:
			var ban_btn := ch_host.find_child("BannerNextBattleBtn", true, false) as Button
			_check(ban_btn != null, "%s: City host mounts BannerNextBattleBtn for '%s'" % [rid, next_id])
			if ban_btn != null:
				ban_btn.pressed.emit()
			else:
				v.call("_on_journey_advance", next_id)
		else:
			var adv_btn := v.find_child("JourneyQuickAdvanceButton", true, false) as Button
			_check(adv_btn != null, "%s: Shushan hub mounts JourneyQuickAdvanceButton for '%s'" % [rid, next_id])
			if adv_btn != null:
				adv_btn.pressed.emit()
			else:
				v.call("_on_journey_advance", next_id)
		await process_frame
		await process_frame

	var final_state := sess.get("state") as Dictionary if sess != null else {}
	var final_fl := final_state.get("flags", {}) as Dictionary
	var final_j := JourneyDirCls.compute_status(final_state)
	var rs_final: RefCounted = RomanceStateCls.from_flags(final_fl)
	var ev_final: Dictionary = rs_final.call("evaluate") as Dictionary
	var verdict := VerdictCls.generate(final_state, sess.get("persona_state"), sess.get("chronicle_ledger"))
	var end_title := str((verdict.get("final_ending", {}) as Dictionary).get("title", ""))
	var eg_open := v.get("_ending_gallery_overlay") != null

	_check(bool(final_j.get("all_done", false)) and int(final_j.get("chapter", -1)) == 9,
		"%s: Reaches Ch9 all_done cleanly (ch=%s, visited=%d)" % [rid, str(final_j.get("chapter", -1)), visited.size()])
	var save_rt := sess.call("restore", sess.call("snapshot")) as Dictionary if sess != null else {"ok": false}
	_check(bool(save_rt.get("ok", false)), "%s: Final session snapshot/restore round-trip valid (%s)" % [rid, str(save_rt.get("reason", ""))])
	_check(eg_open, "%s: Automatically opens XiakeEndingGallery at Ch9 finale" % rid)
	_check(str(verdict.get("closing_inscription", "")) == VerdictCls.CLOSING_INSCRIPTION,
		"%s: Generates valid 《江湖判词》 with closing inscription" % rid)

	if rid == "righteous_tinglan":
		_check(str(ev_final.get("effective_route", "")) == "righteous" and str(ev_final.get("promise_target", "")) == "L",
			"%s: Ending route=righteous promise_target=L (got %s/%s)" % [rid, str(ev_final.get("effective_route", "")), str(ev_final.get("promise_target", ""))])
	elif rid == "righteous_chuxi_patched":
		_check(str(ev_final.get("effective_route", "")) == "righteous" and str(ev_final.get("promise_target", "")) == "C"
			and str((ev_final.get("harm_state", {}) as Dictionary).get("C", "")) == "patched",
			"%s: Ending route=righteous promise_target=C harm_C=patched" % rid)
	elif rid == "dark_iron":
		_check(str(ev_final.get("effective_route", "")) == "iron",
			"%s: Ending route=iron (got %s)" % [rid, str(ev_final.get("effective_route", ""))])
	elif rid == "dark_opera":
		_check(str(ev_final.get("effective_route", "")) == "opera",
			"%s: Ending route=opera (got %s)" % [rid, str(ev_final.get("effective_route", ""))])

	v.queue_free()
	await process_frame
	return {
		"id": rid,
		"title": str(cfg.get("title", rid)),
		"steps_count": visited.size(),
		"steps": visited,
		"final_chapter": int(final_j.get("chapter", -1)),
		"all_done": bool(final_j.get("all_done", false)),
		"effective_route": str(ev_final.get("effective_route", "")),
		"promise_target": str(ev_final.get("promise_target", "")),
		"ending_title": end_title,
		"ending_gallery_opened": eg_open,
	}


func _find_choice_idx_by_text(ov: Control, substr: String) -> int:
	var btns := ov.find_children("StoryChoiceBtn_*", "Button", true, false)
	for bn: Node in btns:
		if bn is Button and substr in (bn as Button).text:
			return int(str(bn.name).replace("StoryChoiceBtn_", ""))
	return 0


func _advance_active_theatre(ov: Control, preferred_choice_idx: int, desired_substr: String = "") -> void:
	var guard := 0
	while is_instance_valid(ov) and guard < 24:
		guard += 1
		var target_idx := preferred_choice_idx
		if not desired_substr.is_empty() and ov.find_child("StoryChoiceBtn_0", true, false) != null:
			target_idx = _find_choice_idx_by_text(ov, desired_substr)
		var cbtn := ov.find_child("StoryChoiceBtn_%d" % target_idx, true, false) as Button
		if cbtn != null:
			cbtn.pressed.emit()
			await process_frame
			await process_frame
			return
		var c0 := ov.find_child("StoryChoiceBtn_0", true, false) as Button
		if c0 != null:
			c0.pressed.emit()
			await process_frame
			await process_frame
			return
		var fb := ov.find_child("StoryFinishButton", true, false) as Button
		if fb != null:
			fb.pressed.emit()
			await process_frame
			await process_frame
			return
		var nb := ov.find_child("StoryNextBeatButton", true, false) as Button
		if nb != null:
			nb.pressed.emit()
			await process_frame
			continue
		await process_frame
	await process_frame
