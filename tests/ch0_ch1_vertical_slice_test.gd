extends SceneTree

## Phase 3 Automated Test Suite:
##  1. ShuChapterLoader external Ch0/Ch1 JSON loading, 12 origin x breakout -> 6 talents, pure-wuxia invariants
##  2. ShuPersonaState deduplication, 3-phase tracking, confidence evaluation, and 16 titles
##  3. ShuChronicleLedger + Chapter1Session + SaveOverlay SHU1: round-trip
##  4. Chapter1StoryTheatreOverlay early-ending confirm/cancel/card/NG+/rewind for all 4 Ch0 early endings
##  5. Ch0TeahouseSkirmishDirector HP >= 6 floor & 1-round Shen Tinglan scabbard-parry victory
##  6. Live Chapter1ModeView Ch0->Ch1 vertical slice walkthrough (StartPrologueSliceButton -> Ch0 1-4 + skirmish -> Ch1 1-4)

const LoaderScript := preload("res://addons/cultivation_mode/partner_opening_pack_loader.gd")
const ChapterLoaderCls := preload("res://scripts/chapter1/shu_chapter_loader.gd")
const PersonaCls := preload("res://scripts/chapter1/shu_persona_state.gd")
const ChronicleCls := preload("res://scripts/chapter1/shu_chronicle_ledger.gd")
const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const SessionCls := preload("res://scripts/chapter1/chapter1_session.gd")
const SaveOverlayCls := preload("res://scripts/chapter1/chapter1_save_overlay.gd")
const NgPlusCls := preload("res://scripts/chapter1/chapter1_ngplus.gd")
const StoryTheatreCls := preload("res://scripts/chapter1/chapter1_story_theatre_overlay.gd")
const JourneyDirCls := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const Ch0SkirmishCls := preload("res://scripts/chapter1/ch0_teahouse_skirmish_director.gd")

var _checks := 0
var _failures := 0
var _pack: Dictionary = {}


func _check(cond: bool, label: String) -> void:
	_checks += 1
	if not cond:
		_failures += 1
		push_error("FAIL: " + label)
		print("FAIL: " + label)


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	print("=== Ch0 + Ch1 Vertical Slice Test Suite ===")
	var loader := LoaderScript.new()
	var loaded := loader.load_pack("res://games/shu_chapter1/game.json")
	_check(bool(loaded.get("ok", false)), "Pack loads cleanly with new Ch0/Ch1 initial_flags")
	_pack = loaded.get("pack", {}) as Dictionary

	_test_chapter_loader_and_invariants()
	_test_persona_state()
	_test_chronicle_and_shu1_round_trip()
	await _test_early_endings_and_rewind()
	_test_ch0_teahouse_skirmish()
	await _test_live_vertical_slice_walkthrough()
	await _test_ten_chapter_ui_flow()

	_check(_checks >= 55, "Executed full vertical slice test matrix (checks=%d)" % _checks)
	print("Ch0+Ch1 vertical slice tests finished: %d check(s), %d failure(s)." % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


func _test_chapter_loader_and_invariants() -> void:
	ChapterLoaderCls.clear_cache()
	var ch0 := ChapterLoaderCls.load_chapter("ch00")
	var ch1 := ChapterLoaderCls.load_chapter("ch01")
	_check(not ch0.is_empty() and str(ch0.get("chapter_id", "")) == "ch00", "Ch0 external JSON loads cleanly")
	_check(not ch1.is_empty() and str(ch1.get("chapter_id", "")) == "ch01", "Ch1 external JSON loads cleanly")

	# Verify 4 origins x 3 breakouts cover all 6 real talents in BuildSystem
	var seen_talents := {}
	var valid_talents := {}
	for t: Dictionary in BuildSystem.TALENTS:
		valid_talents[str(t.get("id", ""))] = true
	for ori: String in ["tea", "escort", "scribe", "herb"]:
		for brk: String in ["block", "evade", "wit"]:
			var tid := ChapterLoaderCls.resolve_origin_breakout_talent(ori, brk)
			_check(valid_talents.has(tid), "Origin %s x %s resolves valid talent (%s)" % [ori, brk, tid])
			seen_talents[tid] = true
	_check(seen_talents.size() == 6, "All 6 BuildSystem talents reachable via Ch0 4x3 matrix (count=%d)" % seen_talents.size())

	# Pure wuxia / secrecy invariants: never expose 萧止戈 or stat/MBTI system tags in Ch0/Ch1 JSON text
	var raw_ch0 := FileAccess.get_file_as_string("res://trunk/chapters/ch00_teahouse_rain.json")
	var raw_ch1 := FileAccess.get_file_as_string("res://trunk/chapters/ch01_shushan_initiation.json")
	var combined := raw_ch0 + "\n" + raw_ch1
	_check(not ("萧止戈" in combined), "Ch0/Ch1 never expose '萧止戈' prematurely")
	for forbidden: String in ["[善", "[恶", "[蒙尘", "[好感", "MBTI", "[INTJ", "[INFJ"]:
		_check(not (forbidden in combined), "Ch0/Ch1 UI text hides raw system tag: " + forbidden)

	# Origin variants dynamically personalize beats
	var brk_escort := ChapterLoaderCls.get_scene("story_ch0_breakout", {"rm_origin_escort": true})
	var brk_tea := ChapterLoaderCls.get_scene("story_ch0_breakout", {"rm_origin_escort": false})
	var txt_e := str(((brk_escort.get("beats", []) as Array)[0] as Dictionary).get("text", ""))
	var txt_t := str(((brk_tea.get("beats", []) as Array)[0] as Dictionary).get("text", ""))
	_check("扁担" in txt_e and "茶灶" in txt_t or "茶棚" in txt_t, "Origin variants tailor story_ch0_breakout beat text")

	# E2E backward compatibility on story_shushan_initiation (4 beats without Ch0, 4 beats with Ch0)
	var pre_init := JourneyDirCls.get_story_scene("story_shushan_initiation", {})
	var post_init := JourneyDirCls.get_story_scene("story_shushan_initiation", {"ch0_completed": true, "rm_origin_scribe": true})
	_check((pre_init.get("beats", []) as Array).size() == 4, "Default story_shushan_initiation retains exactly 4 beats for E2E")
	_check((post_init.get("beats", []) as Array).size() == 4 and (post_init.get("choices", []) as Array).size() == 3,
		"Post-Ch0 story_shushan_initiation retains 4 beats & offers 3 sword paths without overwriting talent")


func _test_persona_state() -> void:
	_check(PersonaCls.PERSONA_TITLES.size() == 16, "All 16 wuxia persona titles defined")
	var ps := PersonaCls.new()
	var ev0 := ps.evaluate()
	_check(bool(ev0.get("is_undetermined", false)) and str(ev0.get("code", "")) == "XXXX", "Fresh persona starts undetermined")

	# Deduplication check
	var added1 := ps.observe("obs_ch0_origin_react", {"EI": 1, "TF": -1}, "p1")
	var added2 := ps.observe("obs_ch0_origin_react", {"EI": 1, "TF": -1}, "p1")
	_check(added1 and not added2 and int(ps.axes["EI"]) == 1, "Duplicate obs_id ignored without double-counting")

	# Reach clear INFJ across 8 observations in p1
	ps.reset()
	ps.observe("obs_1", {"EI": -1, "SN": -1}, "p1")
	ps.observe("obs_2", {"EI": -1, "SN": -1}, "p1")
	ps.observe("obs_3", {"TF": -1, "JP": 1}, "p1")
	ps.observe("obs_4", {"TF": -1, "JP": 1}, "p1")
	var ev1 := ps.evaluate()
	_check(str(ev1.get("code", "")) == "INFJ" and str(ev1.get("title", "")) == "观心剑隐",
		"Persona evaluates INFJ -> 观心剑隐 cleanly")
	_check((ps.phases.get("p1", {}) as Dictionary).get("obs_count", 0) == 4, "Phase p1 snapshot recorded")

	# Mixed zero-sum axis check
	ps.observe("obs_5", {"EI": 2}, "p1")
	var ev_mix := ps.evaluate()
	_check(bool(ev_mix.get("is_mixed", false)) and str(ev_mix.get("title", "")) == PersonaCls.MIXED_TITLE,
		"Zero-sum axis transitions cleanly to mixed title")

	var round_p := PersonaCls.from_dict(ps.to_dict())
	_check(round_p.observed_ids.size() == 5 and round_p.evaluate().get("code", "") == ev_mix.get("code", ""),
		"Persona to_dict/from_dict round-trip exact")


func _test_chronicle_and_shu1_round_trip() -> void:
	var sess := SessionCls.new()
	var cfg := sess.configure(_pack)
	_check(bool(cfg.get("ok", false)), "Session configures cleanly")
	sess.enable_journey_mode()

	var fl := sess.state.get("flags", {}) as Dictionary
	JourneyDirCls.apply_story_choice("story_ch0_teahouse_open", 1, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch0_breakout", 1, sess.state, sess.persona_state, sess.chronicle_ledger)
	_check(bool(fl.get("talent_qinggong", false)), "Escort x Evade resolves talent_qinggong dynamically")
	_check(sess.chronicle_ledger.has_event("ev_ch0_origin_escort") and sess.chronicle_ledger.has_event("ev_ch0_break_evade"),
		"Chronicle ledger records Ch0 origin and breakout provenance")
	_check(sess.chronicle_ledger.events_by_chapter(0).size() == 2, "Chronicle filters chapter 0 events accurately")

	# SHU1 encode / decode round-trip preserving flags + persona + chronicle
	var code := SaveOverlayCls.encode_save_code(sess.snapshot(), {}, sess)
	_check(code.begins_with("SHU1:"), "SaveOverlay encodes SHU1 code with session narrative bundle")
	var dec := SaveOverlayCls.decode_save_code(code, _pack)
	_check(bool(dec.get("ok", false)), "SaveOverlay decode_save_code validates Ch0 session snapshot cleanly")
	var chron_out := dec.get("chronicles", {}) as Dictionary
	_check(chron_out.get("narrative") is Dictionary, "SHU1 envelope includes narrative bundle")

	var restored := SessionCls.new()
	restored.configure(_pack)
	var r_res := restored.restore(dec["snapshot"] as Dictionary)
	_check(bool(r_res.get("ok", false)), "Chapter1Session.restore accepts decoded snapshot")
	restored.import_narrative_bundle(chron_out.get("narrative", {}) as Dictionary)
	_check(restored.persona_state.observed_ids.size() == 2 and restored.chronicle_ledger.has_event("ev_ch0_break_evade"),
		"Persona and Chronicle round-trip cleanly via SHU1 code")


func _test_early_endings_and_rewind() -> void:
	var ngp_path := "user://test_runs/ch0_ngp_%d.json" % Time.get_ticks_usec()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://test_runs"))
	var early_specs: Array = [
		["story_ch0_teahouse_open", 4, "ending_prologue_peaceful_life"],
		["story_ch0_breakout", 3, "ending_prologue_bronze_lackey"],
		["story_ch0_oath_and_dawn", 4, "ending_prologue_stay_town"],
		["story_ch0_mist_pass", 2, "ending_prologue_chase_mist"],
	]
	for spec: Array in early_specs:
		var sid := str(spec[0])
		var cidx := int(spec[1])
		var eid := str(spec[2])
		var ov := StoryTheatreCls.new()
		var caught := []
		ov.early_ending_reached.connect(func(got_id: String, _got_flag: String, got_title: String) -> void:
			caught.append(got_id)
			NgPlusCls.record_early_ending(got_id, got_title, ngp_path)
		)
		root.add_child(ov)
		ov.open_scene(sid, null, {})
		var beat_cnt: int = (JourneyDirCls.get_story_scene(sid, {}).get("beats", []) as Array).size()
		for _i: int in range(beat_cnt - 1):
			var nb := ov.find_child("StoryNextBeatButton", true, false) as Button
			if nb != null:
				nb.pressed.emit()
				await process_frame
		var cbtn := ov.find_child("StoryChoiceBtn_%d" % cidx, true, false) as Button
		_check(cbtn != null, "Early ending button mounts on " + sid)
		if cbtn != null:
			cbtn.pressed.emit()
			await process_frame
			var conf := ov.find_child("EarlyEndingConfirmPanel", true, false)
			var cancel_b := ov.find_child("EarlyEndingCancelBtn", true, false) as Button
			_check(conf != null and cancel_b != null, "Confirm modal opens before locking " + eid)
			if cancel_b != null:
				cancel_b.pressed.emit()
				await process_frame
			# Re-select and confirm
			var cbtn2 := ov.find_child("StoryChoiceBtn_%d" % cidx, true, false) as Button
			if cbtn2 != null:
				cbtn2.pressed.emit()
				await process_frame
			var ok_b := ov.find_child("EarlyEndingConfirmBtn", true, false) as Button
			if ok_b != null:
				ok_b.pressed.emit()
				await process_frame
			var rw_b := ov.find_child("EarlyEndingRewindBtn", true, false) as Button
			_check(eid in caught and rw_b != null, "Confirmed early ending emits signal & shows rewind for " + eid)
			if rw_b != null:
				rw_b.pressed.emit()
				await process_frame
			_check(ov.find_child("EarlyEndingCardPanel", true, false) == null and ov.find_child("StoryChoiceBtn_0", true, false) != null,
				"Rewind cleanly returns player to mainline choices for " + sid)
			if sid == "story_ch0_teahouse_open":
				ov.size = Vector2(1440.0, 900.0)
				ov.call("_apply_responsive_layout")
				var cbox := ov.find_child("StoryChoicesBox", true, false) as GridContainer
				var cb_test := ov.find_child("StoryChoiceBtn_0", true, false) as Button
				var cb_font_sz := cb_test.get_theme_font_size("font_size") if cb_test != null else 0
				_check(cbox != null and cbox.columns == 2, "Ch0 5-choice screen uses 2 readable columns on desktop (never 3)")
				_check(cb_test != null and cb_font_sz >= 16 and cb_test.custom_minimum_size.y >= 64.0,
					"Ch0 5-choice buttons use >=16px legible font & >=64px height (got %d / %.0f)" % [cb_font_sz, cb_test.custom_minimum_size.y if cb_test != null else 0.0])
				ov.size = Vector2(390.0, 844.0)
				ov.call("_apply_responsive_layout")
				_check(cbox != null and cbox.columns == 1, "Ch0 5-choice screen stacks into 1 full-width column on narrow portrait")
		ov.queue_free()
		await process_frame

	var leg := NgPlusCls.load_legacy(ngp_path)
	var early_list: Array = leg.get("early_endings", []) as Array
	_check(early_list.size() == 4 and int(leg.get("clears", 0)) == 0,
		"All 4 Ch0 early endings sealed in NG+ legacy without counting as full clear")


func _test_ch0_teahouse_skirmish() -> void:
	var board := Ch0SkirmishCls.make_ch0_board(_pack, {"flags": {"rm_origin_escort": true}})
	_check(board != null and bool(board.get_meta("ch0_tutorial_skirmish", false)), "Ch0 tutorial board constructs cleanly")
	var ally_cnt := 0
	var thug_cnt := 0
	for u: Dictionary in board.units:
		if int(u.get("team", 1)) == 0:
			ally_cnt += 1
		elif not bool(u.get("cargo", false)) and str(u.get("id", "")) != "wooden_gate":
			thug_cnt += 1
	_check(ally_cnt == 2 and thug_cnt == 2 and int(board.units[0]["hp"]) == 24,
		"Ch0 board spawns 2 allies + 2 thugs cleanly")

	# Force Jiang to low HP before advancing to verify HP >= 6 floor
	board.units[0]["hp"] = 2
	board.advance()
	_check(int(board.units[0]["hp"]) >= 6, "Ch0 tutorial enforces Jiang HP >= 6 floor")
	while board.outcome.is_empty() and board.tick < 5:
		board.advance()
	_check(board.outcome == "胜" and board.tick <= 3, "Ch0 skirmish resolves with Shen Tinglan scabbard victory in <= 1 round (tick=%d)" % board.tick)


func _test_live_vertical_slice_walkthrough() -> void:
	var packed_scene := load("res://scenes/chapter1.tscn") as PackedScene
	_check(packed_scene != null, "scenes/chapter1.tscn loads for live Ch0->Ch1 walkthrough")
	var v := packed_scene.instantiate()
	var tag := "vs_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://test_runs/e2e_" + tag
	v.set("city_save_prefix", "user://test_runs/e2e_vcity_" + tag)
	v.set("save_slots_dir", "user://test_runs/e2e_vslots_" + tag)
	v.set("legacy_path", "user://test_runs/e2e_vleg_" + tag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame

	v.call("_request_prologue_slice_start")
	await process_frame
	await process_frame

	var sess: RefCounted = v.get("_session") as RefCounted
	_check(sess != null and bool(sess.call("is_journey_mode")), "Prologue slice launches journey session")

	# Ch0 Act 1: Origin (0: Tea worker)
	await _play_theatre_choice(v, 0)
	# Ch0 Act 2: Breakout (2: Wit) -> resolves talent_qiaoshou (tea x wit) -> launches Ch0 skirmish
	await _play_theatre_choice(v, 2)
	var fl: Dictionary = (sess.get("state") as Dictionary).get("flags", {}) as Dictionary
	_check(bool(fl.get("talent_qiaoshou", false)) and bool(fl.get("ch0_feng_liu_saved", false)),
		"Ch0 Act 2 unlocks tea x wit = talent_qiaoshou & seeds Feng Liu")

	var skirmish_view: Node = v.get("_formation") as Node
	_check(skirmish_view != null and str(skirmish_view.name) == "Ch0TeahouseSkirmish",
		"Ch0 Act 2 seamlessly launches Ch0TeahouseSkirmish")
	if skirmish_view != null:
		skirmish_view.closed.emit()
		await process_frame
		await process_frame
	_check(bool(fl.get("ch0_skirmish_done", false)), "Ch0 skirmish closure sets ch0_skirmish_done and opens Act 3")

	# Ch0 Act 3: Oath (0: protect -> sets rm_oath_* = false, jianxin_choice_* untouched)
	await _play_theatre_choice(v, 0)
	_check(not bool(fl.get("jianxin_choice_shield", false)) and not bool(fl.get("jianxin_choice_blade", false)),
		"Ch0 Act 3 oath does not pollute Ch7 jianxin_choice flags")

	# Ch0 Act 4: Mist pass (0: observe heavy sword -> ch0_completed = true -> opens Ch1 initiation)
	await _play_theatre_choice(v, 0)
	_check(bool(fl.get("ch0_completed", false)), "Ch0 Act 4 marks ch0_completed and opens Ch1 initiation")

	# Ch1 Act 1: Baishi post-Ch0 (choice 1: sword_guard -> preserves talent_qiaoshou!)
	var ov_ch1 := v.get("_story_theatre_overlay") as Control
	_check(ov_ch1 != null and str(ov_ch1.get("_scene_id")) == "story_shushan_initiation",
		"Ch0 Act 4 transitions automatically into Ch1 story_shushan_initiation")
	await _play_theatre_choice(v, 1)
	_check(bool(fl.get("ch1_sword_guard", false)) and bool(fl.get("ch1_letter_read", false)) and bool(fl.get("talent_qiaoshou", false)),
		"Ch1 initiation sets sword path without overwriting Ch0 talent_qiaoshou")

	# Ch1 Act 2: Fellows & Water (0) -> Act 3: Guicha & Stele (1) -> Act 4: Zhou Reply (0)
	await _play_theatre_choice(v, 0)
	await _play_theatre_choice(v, 1)
	await _play_theatre_choice(v, 0)

	var p_obs: Array = sess.persona_state.observed_ids
	var c_entries: Array = sess.chronicle_ledger.entries
	_check(bool(fl.get("ch1_fellows_met", false)) and bool(fl.get("ch1_guicha_acquired", false))
		and bool(fl.get("ch1_stele_tea_seen", false)) and bool(fl.get("ch1_zhou_reply_read", false))
		and bool(fl.get("ch1_early_dawn_stance_set", false)),
		"All Ch1 vertical slice narrative flags completed cleanly")
	_check(p_obs.size() == 8, "Hidden persona recorded all 8 p1 observations across Ch0 (4) + Ch1 (4) (got=%d)" % p_obs.size())
	_check(c_entries.size() >= 8, "Chronicle ledger captured >= 8 Ch0+Ch1 events (got=%d)" % c_entries.size())

	v.queue_free()
	await process_frame


func _test_ten_chapter_ui_flow() -> void:
	# 1. Unified Title Onboarding CTA starts Ch0 (10-chapter mainline) + modal hotkey guard
	var packed_scene := load("res://scenes/chapter1.tscn") as PackedScene
	var v := packed_scene.instantiate()
	var tag := "tench_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://test_runs/e2e_" + tag
	v.set("city_save_prefix", "user://test_runs/e2e_tcity_" + tag)
	v.set("save_slots_dir", "user://test_runs/e2e_tslots_" + tag)
	v.set("legacy_path", "user://test_runs/e2e_tleg_" + tag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame

	var new_btn := v.find_child("ReleaseNewJourneyBtn", true, false) as Button
	if new_btn != null:
		new_btn.pressed.emit()
		await process_frame
	var confirm_btn := v.find_child("OnboardConfirmStartBtn", true, false) as Button
	_check(confirm_btn != null, "Title ReleaseOnboardingModal mounts OnboardConfirmStartBtn")
	if confirm_btn != null:
		confirm_btn.pressed.emit()
		await process_frame
		await process_frame

	var sess: RefCounted = v.get("_session") as RefCounted
	var fl_s := (sess.get("state") as Dictionary).get("flags", {}) as Dictionary if sess != null else {}
	var ov := v.get("_story_theatre_overlay") as Control
	_check(sess != null and bool(sess.call("is_journey_mode")) and bool(fl_s.get("campaign_ten_chapter", false))
		and ov != null and str(ov.get("_scene_id")) == "story_ch0_teahouse_open",
		"Primary OnboardConfirmStartBtn starts unified 10-chapter mainline at story_ch0_teahouse_open")

	_check(bool(v.call("_is_story_modal_blocking")), "Story theatre overlay activates _is_story_modal_blocking()")
	var kev := InputEventKey.new()
	kev.keycode = KEY_K
	kev.pressed = true
	v.call("_unhandled_key_input", kev)
	await process_frame
	_check(v.get("_build_overlay") == null, "Hotkey K does not open BuildOverlay over active StoryTheatreOverlay")

	# 2. Full 10-chapter JourneyDirector.compute_status progression Ch0 -> Ch9
	var st := {"scene": "tingyu_corridor", "stats": {"sword": 0}, "counts": {}, "flags": {"campaign_ten_chapter": true}}
	var jfl: Dictionary = st["flags"] as Dictionary
	var j0 := JourneyDirCls.compute_status(st)
	_check(int(j0.get("chapter", -1)) == 0 and (j0.get("chapters", []) as Array).size() == 10 and str(j0.get("next_action_id", "")) == "_story_ch0_resume",
		"10-ch status Ch0 points to _story_ch0_resume")
	jfl["ch0_completed"] = true
	var j1 := JourneyDirCls.compute_status(st)
	_check(int(j1.get("chapter", -1)) == 1 and str(j1.get("next_action_id", "")) == "_story_shushan_initiation",
		"10-ch status Ch1 points to _story_shushan_initiation")
	jfl["journey_initiated"] = true
	(st["stats"] as Dictionary)["sword"] = 3
	var j2_bat := JourneyDirCls.compute_status(st)
	_check(int(j2_bat.get("chapter", -1)) == 2 and str(j2_bat.get("next_action_id", "")) == "_journey_courtyard_battle",
		"10-ch status Ch2 points to _journey_courtyard_battle")
	jfl["courtyard_human_won"] = true
	var j2_shop := JourneyDirCls.compute_status(st)
	_check(int(j2_shop.get("chapter", -1)) == 2 and str(j2_shop.get("next_action_id", "")) == "_story_ch2_after_courtyard",
		"10-ch status Ch2 post-courtyard points to _story_ch2_after_courtyard")
	jfl["ch2_workshop_resolved"] = true
	var j3_bat := JourneyDirCls.compute_status(st)
	_check(int(j3_bat.get("chapter", -1)) == 3 and str(j3_bat.get("next_action_id", "")) == "_journey_wentian_battle",
		"10-ch status Ch3 points to _journey_wentian_battle")
	jfl["wentian_boss_won"] = true
	var j3_dep := JourneyDirCls.compute_status(st)
	_check(int(j3_dep.get("chapter", -1)) == 3 and str(j3_dep.get("next_action_id", "")) == "_story_depart_shushan",
		"10-ch status Ch3 post-wentian points to _story_depart_shushan")
	jfl["journey_departed_shushan"] = true
	jfl["ch3_fengliu_knife_found"] = true
	var j4 := JourneyDirCls.compute_status(st)
	_check(int(j4.get("chapter", -1)) == 4 and str(j4.get("next_action_id", "")) == "_journey_enter_chengdu",
		"10-ch status Ch4 points to _journey_enter_chengdu")
	jfl["journey_chengdu_arrived"] = true
	jfl["journey_in_chengdu"] = true
	jfl["chengdu_escort_won"] = true
	var j4_duel := JourneyDirCls.compute_status(st)
	_check(int(j4_duel.get("chapter", -1)) == 4 and str(j4_duel.get("next_action_id", "")) == "_journey_ch2_chengdu",
		"10-ch status Ch4 post-escort points to _journey_ch2_chengdu")
	jfl["ch2_chengdu_won"] = true
	var j4_post := JourneyDirCls.compute_status(st)
	_check(int(j4_post.get("chapter", -1)) == 4 and str(j4_post.get("next_action_id", "")) == "_story_ch4_post_trial",
		"10-ch status Ch4 post-duel points to _story_ch4_post_trial")
	jfl["journey_chengdu_cleared"] = true
	jfl["journey_hangzhou_arrived"] = true
	jfl["hangzhou_visited"] = true
	jfl["hangzhou_trial_won"] = true
	jfl["ch2_hangzhou_won"] = true
	jfl["journey_hangzhou_cleared"] = true
	var j6_bat := JourneyDirCls.compute_status(st)
	_check(int(j6_bat.get("chapter", -1)) == 6 and str(j6_bat.get("next_action_id", "")) == "_journey_finale_battle",
		"10-ch status Ch6 points to _journey_finale_battle")
	jfl["ch2_altar_won"] = true
	var j6_post := JourneyDirCls.compute_status(st)
	_check(int(j6_post.get("chapter", -1)) == 6 and str(j6_post.get("next_action_id", "")) == "_story_ch6_post_altar",
		"10-ch status Ch6 post-altar points to _story_ch6_post_altar")
	jfl["ch6_l5_firepit_done"] = true
	var j7_sum := JourneyDirCls.compute_status(st)
	_check(int(j7_sum.get("chapter", -1)) == 7 and str(j7_sum.get("next_action_id", "")) == "_journey_ch7_summit",
		"10-ch status Ch7 points to _journey_ch7_summit")
	jfl["ch2_tianheng_summit_won"] = true
	var j7_res := JourneyDirCls.compute_status(st)
	_check(int(j7_res.get("chapter", -1)) == 7 and str(j7_res.get("next_action_id", "")) == "_journey_ch7_resolution",
		"10-ch status Ch7 post-summit points to _journey_ch7_resolution")
	jfl["ch7_resolution_done"] = true
	var j8_np := JourneyDirCls.compute_status(st)
	_check(int(j8_np.get("chapter", -1)) == 8 and str(j8_np.get("next_action_id", "")) == "_journey_ch8_north_pass",
		"10-ch status Ch8 points to _journey_ch8_north_pass")
	jfl["ch3_north_pass_won"] = true
	var j8_post := JourneyDirCls.compute_status(st)
	_check(int(j8_post.get("chapter", -1)) == 8 and str(j8_post.get("next_action_id", "")) == "_story_ch8_post_pass",
		"10-ch status Ch8 post-win points to _story_ch8_post_pass")
	jfl["ch8_north_pass_settled"] = true
	var j9_ep := JourneyDirCls.compute_status(st)
	_check(int(j9_ep.get("chapter", -1)) == 9 and str(j9_ep.get("next_action_id", "")) == "_story_ch9_epilogue",
		"10-ch status Ch9 points to _story_ch9_epilogue")
	jfl["journey_completed"] = true
	var j9_done := JourneyDirCls.compute_status(st)
	_check(int(j9_done.get("chapter", -1)) == 9 and bool(j9_done.get("all_done", false)) and str(j9_done.get("next_action_id", "")) == "_journey_open_verdict",
		"10-ch status Ch9 completed reaches all_done and points to _journey_open_verdict")

	# 3. Ch8 pre-battle scenes must NOT auto-chain post-battle before the battle
	for pre_sid: String in ["story_ch8_m8_north_pass_pre", "story_ch8_m10_dark_iron_pre", "story_ch8_m10_dark_opera_pre"]:
		var sc_pre := ChapterLoaderCls.get_scene(pre_sid, {})
		var ch_pre := (sc_pre.get("choices", []) as Array)[0] as Dictionary
		_check(str(ch_pre.get("next_action", "bad")).is_empty() and not bool((ch_pre.get("flags", {}) as Dictionary).get("ch3_north_pass_won", false)),
			"Ch8 pre-battle scene %s has empty next_action and does not pre-set ch3_north_pass_won" % pre_sid)
	for post_sid: String in ["story_ch8_m8_north_pass_post", "story_ch8_m10_dark_iron_post", "story_ch8_m10_dark_opera_post"]:
		var sc_post := ChapterLoaderCls.get_scene(post_sid, {})
		var ch_post := (sc_post.get("choices", []) as Array)[0] as Dictionary
		_check(bool((ch_post.get("flags", {}) as Dictionary).get("ch3_north_pass_won", false)),
			"Ch8 post-battle scene %s sets ch3_north_pass_won" % post_sid)

	# 4. CityCompanionBanterPill does NOT overlap CampaignCityBanner in campaign mode
	var box := Control.new()
	box.size = Vector2(1440, 900)
	root.add_child(box)
	var ban_hz := JourneyDirCls.build_city_campaign_banner(j4.get("hangzhou_banner", {}) as Dictionary, true, Callable(), Callable())
	box.add_child(ban_hz)
	v.call("_mount_city_companion_banner", box, "hangzhou", true)
	await process_frame
	var banter_p := box.find_child("CityCompanionBanterPill", true, false) as Control
	if banter_p != null:
		_check(not banter_p.get_global_rect().intersects(ban_hz.get_global_rect()),
			"CityCompanionBanterPill does not overlap CampaignCityBanner in campaign mode")
	box.queue_free()

	v.queue_free()
	await process_frame


func _play_theatre_choice(view: Node, choice_idx: int) -> void:
	var ov := view.get("_story_theatre_overlay") as Control
	if ov == null:
		return
	var guard := 0
	while ov.find_child("StoryChoiceBtn_%d" % choice_idx, true, false) == null and guard < 20:
		guard += 1
		var nb := ov.find_child("StoryNextBeatButton", true, false) as Button
		if nb != null:
			nb.pressed.emit()
		await process_frame
	var cb := ov.find_child("StoryChoiceBtn_%d" % choice_idx, true, false) as Button
	_check(cb != null, "Theatre beat advances to choice %d" % choice_idx)
	if cb != null:
		cb.pressed.emit()
		await process_frame
		await process_frame
