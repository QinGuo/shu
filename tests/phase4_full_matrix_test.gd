extends SceneTree

## Phase 4 Full Matrix Regression Suite:
##  1. All 10 external JSON chapters (ch00-ch09) load cleanly, assets exist, next_action links resolve, & Ch0 campaign routing works
##  2. All 10 classic branches (R1-R10) + 4 R7-B scarred variants validated through Ch0-Ch9 scenes & ShuVerdictGenerator
##  3. 4 origins x persona trajectories (INTJ / ENFP / mixed / undetermined) & zero-hallucination provenance
##  4. Ch8/Ch9 dark-iron (Yanqiu/Hongying spare_key_holder) & dark-opera variants + Ch9 promise_variants
##  5. XiakeEndingGallery "verdict" tab UI mount + MBTI footnote default-collapsed/toggle + SHU1 mid-campaign round-trip & NG+ verdict history

const LoaderScript := preload("res://addons/cultivation_mode/partner_opening_pack_loader.gd")
const ChapterLoaderCls := preload("res://scripts/chapter1/shu_chapter_loader.gd")
const RomanceStateCls := preload("res://scripts/chapter1/shu_romance_state.gd")
const PersonaCls := preload("res://scripts/chapter1/shu_persona_state.gd")
const ChronicleCls := preload("res://scripts/chapter1/shu_chronicle_ledger.gd")
const VerdictCls := preload("res://scripts/chapter1/shu_verdict_generator.gd")
const JourneyDirCls := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const SessionCls := preload("res://scripts/chapter1/chapter1_session.gd")
const SaveOverlayCls := preload("res://scripts/chapter1/chapter1_save_overlay.gd")
const NgPlusCls := preload("res://scripts/chapter1/chapter1_ngplus.gd")
const EndingGalleryCls := preload("res://scripts/chapter1/xiake_ending_gallery.gd")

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
	print("=== Phase 4 Full Matrix Regression Suite ===")
	var loader := LoaderScript.new()
	var loaded := loader.load_pack("res://games/shu_chapter1/game.json")
	_check(bool(loaded.get("ok", false)), "Base pack loads cleanly")
	_pack = loaded.get("pack", {}) as Dictionary

	_test_all_ten_chapters_integrity()
	_test_dark_and_promise_scene_variants()
	_test_ten_branches_plus_r7b_and_verdict()
	_test_persona_trajectories_and_provenance()
	await _test_ending_gallery_verdict_tab_and_roundtrip()

	_check(_checks >= 120, "Executed full Phase 4 matrix assertions (checks=%d)" % _checks)
	print("Phase 4 full matrix tests finished: %d check(s), %d failure(s)." % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


func _make_clean_flags() -> Dictionary:
	var fl: Dictionary = (_pack.get("initial_flags", {}) as Dictionary).duplicate(true)
	fl["ch0_completed"] = true
	return fl


func _test_all_ten_chapters_integrity() -> void:
	ChapterLoaderCls.clear_cache()
	var all_scene_ids: Dictionary = {}
	for i: int in range(10):
		var ch_id := "ch%02d" % i
		var ch_d := ChapterLoaderCls.load_chapter(ch_id)
		_check(not ch_d.is_empty() and str(ch_d.get("chapter_id", "")) == ch_id, "External chapter %s loads cleanly" % ch_id)
		var scenes: Dictionary = ch_d.get("scenes", {}) as Dictionary
		_check(not scenes.is_empty(), "%s defines non-empty scenes" % ch_id)
		for sid: Variant in scenes.keys():
			all_scene_ids[str(sid)] = scenes[sid]
			var sd: Dictionary = scenes[sid] as Dictionary
			var bp := str(sd.get("backdrop", ""))
			_check(not bp.is_empty() and ResourceLoader.exists(bp), "%s backdrop exists: %s" % [str(sid), bp])
			var cgp := str(sd.get("cg_path", ""))
			if not cgp.is_empty():
				_check(ResourceLoader.exists(cgp), "%s cg_path exists: %s" % [str(sid), cgp])
			var raw_dump := JSON.stringify(sd)
			_check(not ("MBTI" in raw_dump) and not ("[善" in raw_dump) and not ("[恶" in raw_dump),
				"%s hides MBTI/alignment tags from player UI" % str(sid))

	# Verify all next_action targets inside ch00..ch09 resolve
	for sid: Variant in all_scene_ids.keys():
		var sd: Dictionary = all_scene_ids[sid] as Dictionary
		for ch: Variant in (sd.get("choices", []) as Array):
			if ch is Dictionary:
				var na := str((ch as Dictionary).get("next_action", ""))
				if na.begins_with("story_ch"):
					_check(all_scene_ids.has(na), "%s next_action resolves cleanly: %s" % [str(sid), na])

	# Verify ch0_completed routing in Chapter1FullJourneyDirector + fallback when ch0_completed == false
	var fl_ch0 := _make_clean_flags()
	var mapped_ch2 := JourneyDirCls.get_story_scene("story_shushan_after_courtyard", fl_ch0)
	_check(str(mapped_ch2.get("scene_id", "")) == "story_ch2_m2_iron_wedge", "ch0_completed routes courtyard post to Ch2 M2")
	var mapped_ch7 := JourneyDirCls.get_story_scene("story_tianheng_summit_pre", fl_ch0)
	_check(str(mapped_ch7.get("scene_id", "")) == "story_ch7_m7_summit_debate", "ch0_completed routes Tianheng pre to Ch7 M7")
	var mapped_ch8_dark := JourneyDirCls.get_story_scene("story_ch3_north_pass_pre", {"ch0_completed": true, "rm_dark_iron": true})
	_check(str(mapped_ch8_dark.get("scene_id", "")) == "story_ch8_m10_dark_iron_pre", "ch0_completed + rm_dark_iron routes Ch8 pre to dark iron")
	var legacy_ch7 := JourneyDirCls.get_story_scene("story_tianheng_summit_pre", {"ch0_completed": false})
	_check(str(legacy_ch7.get("chapter", "")).begins_with("终局主线"), "Legacy ch0_completed=false preserves STORY_SCENES compatibility")


func _test_dark_and_promise_scene_variants() -> void:
	# Ch8 dark iron key_variants (Yanqiu vs Hongying)
	var sc_y := ChapterLoaderCls.get_scene("story_ch8_m10_dark_iron_post", {
		"rm_active": true, "rm_h4_seal": false, "rm_h2_b": false, "rm_dark_iron": true,
	})
	var txt_y := str(((sc_y.get("beats", []) as Array)[0] as Dictionary).get("text", ""))
	_check("血泥" in txt_y, "Dark iron Hongying beat renders spare key into blood mud when holder == Yanqiu")

	var sc_h := ChapterLoaderCls.get_scene("story_ch8_m10_dark_iron_post", {
		"rm_active": true, "rm_h4_seal": true, "rm_dark_iron": true,
	})
	var txt_h := str(((sc_h.get("beats", []) as Array)[0] as Dictionary).get("text", ""))
	_check("红缨发带" in txt_h, "Dark iron Hongying beat renders cut headband when holder == Hongying")

	# Ch9 promise_variants (normal vs patched — L harm is rm_l5_a, L trust/aff >= 2 needs rm_l2_a = false & rm_l4_official = false)
	var fl_l_pat := {
		"rm_active": true, "rm_l2_a": false, "rm_l4_official": false, "rm_l5_a": true, "rm_patch_l": true, "rm_promise_l": true,
	}
	var sc_l_pat := ChapterLoaderCls.get_scene("story_ch9_m9_spring_trial_and_bell", fl_l_pat)
	var txt_l_pat := str(((sc_l_pat.get("beats", []) as Array)[2] as Dictionary).get("text", ""))
	_check("带疤相守" in txt_l_pat and "挡箭落疤" in txt_l_pat, "Ch9 epilogue injects L patched promise_variant accurately")

	# Verify Ch7 stance choice sets sword_heart_stance WITHOUT overwriting Ch0 rm_oath_*
	var st_walk := {"flags": {"rm_active": true, "rm_oath_hypocrisy": false, "rm_oath_middle": false, "ch0_completed": true}, "stats": {}}
	JourneyDirCls.apply_story_choice("story_ch7_m7_address_burn", 1, st_walk)
	_check(str((st_walk["flags"] as Dictionary).get("sword_heart_stance", "")) == "break_hypocrisy", "Ch7 stance choice writes independent sword_heart_stance")
	_check(not bool((st_walk["flags"] as Dictionary).get("rm_oath_hypocrisy", false)), "Ch7 stance does NOT overwrite Ch0 rm_oath_*")


func _play_full_walkthrough(origin_idx: int, oath_idx: int, l2_idx: int, h4_idx: int, c4_idx: int, c5_idx: int, ch7_stance_idx: int, post_ch7_patch: Dictionary, promise_target: String) -> Dictionary:
	var sess := SessionCls.new()
	sess.configure(_pack)
	var fl: Dictionary = sess.state["flags"] as Dictionary
	JourneyDirCls.apply_story_choice("story_ch0_teahouse_open", origin_idx, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch0_breakout", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	fl["ch0_skirmish_done"] = true
	sess.chronicle_ledger.record("ev_ch0_skirmish_won", 0, "战阵", "夜雨茶寮挡住差役。", {})
	JourneyDirCls.apply_story_choice("story_ch0_oath_and_dawn", oath_idx, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch0_mist_pass", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch1_baishi_post_ch0", 1, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch1_fellows_and_water", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch1_guicha_and_stele", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch1_zhou_reply", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch2_m2_iron_wedge", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch2_l2_slow_half_inch", l2_idx, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch3_m3_flashback", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch3_l3_departure_tea", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch4_m4_bridge", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch4_h1_h4_decision", h4_idx, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch4_m4_post_trial", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch5_m5_gushan", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch5_m5_fire_and_c4", c4_idx, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch5_m5_post_duel", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch6_m6_sluice_model", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch6_c5_l5_confession", c5_idx, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch7_m7_summit_debate", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch7_m7_address_burn", ch7_stance_idx, sess.state, sess.persona_state, sess.chronicle_ledger)
	for fk: Variant in post_ch7_patch.keys():
		fl[str(fk)] = post_ch7_patch[fk]
	if promise_target == "L":
		fl["rm_promise_l"] = true
	elif promise_target == "H":
		fl["rm_promise_h"] = true
	elif promise_target == "C":
		fl["rm_promise_c"] = true

	var rs: RefCounted = RomanceStateCls.from_flags(fl)
	var ev: Dictionary = rs.call("evaluate") as Dictionary
	var route := str(ev.get("effective_route", "righteous"))
	if route == "iron":
		JourneyDirCls.apply_story_choice("story_ch8_m10_dark_iron_pre", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
		JourneyDirCls.apply_story_choice("story_ch8_m10_dark_iron_post", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
		JourneyDirCls.apply_story_choice("story_ch9_m10_dark_iron_epilogue", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	elif route == "opera":
		JourneyDirCls.apply_story_choice("story_ch8_m10_dark_opera_pre", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
		JourneyDirCls.apply_story_choice("story_ch8_m10_dark_opera_post", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
		JourneyDirCls.apply_story_choice("story_ch9_m10_dark_opera_epilogue", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	else:
		JourneyDirCls.apply_story_choice("story_ch8_m8_north_pass_pre", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
		JourneyDirCls.apply_story_choice("story_ch8_m8_north_pass_post", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
		JourneyDirCls.apply_story_choice("story_ch9_m9_spring_trial_and_bell", 0, sess.state, sess.persona_state, sess.chronicle_ledger)

	return {
		"session": sess,
		"eval": ev,
		"verdict": VerdictCls.generate(sess.state, sess.persona_state, sess.chronicle_ledger),
	}


func _assert_verdict_shape(v: Dictionary, label: String) -> void:
	for req_k: String in [
		"origin", "martial_journey", "sword_heart", "persona", "key_decisions",
		"companions", "romance", "saved_people", "harms_caused", "deepest_regret",
		"highlights", "final_ending", "verdict_poem", "closing_inscription",
	]:
		_check(v.has(req_k), "%s verdict has section '%s'" % [label, req_k])
	_check(str(v.get("closing_inscription", "")) == VerdictCls.CLOSING_INSCRIPTION,
		"%s closing inscription exact match" % label)


func _test_ten_branches_plus_r7b_and_verdict() -> void:
	# R1 Clean Solo, R2 Confidants, R3 Tinglan, R4 Hongying, R5 Chuxi, R6 Active Solo,
	# R7 Unhealed Solo, R8 Turn-back righteous (sh=60), R9 Dark Iron, R10 Dark Opera
	# Plus 4x R7-B Scarred (L patched, H patched, C ledger patched, C miasma patched)
	var specs := [
		["R1_clean_solo", 0, 0, 1, 0, 0, 0, 0, {"rm_active": false, "rm_l2_a": true, "rm_l4_official": true, "rm_h2_b": true, "rm_h5_official": true, "rm_c2_a": true}, "none", "ending_north_pass_guardians"],
		["R2_confidants_hearth", 1, 1, 1, 0, 0, 0, 1, {}, "none", "ending_confidants_hearth"],
		["R3_tinglan_bond", 0, 0, 1, 0, 0, 0, 0, {}, "L", "ending_tinglan_bond"],
		["R4_hongying_bond", 1, 0, 1, 0, 0, 0, 0, {}, "H", "ending_hongying_blade"],
		["R5_chuxi_bond", 2, 2, 1, 0, 0, 0, 2, {}, "C", "ending_chuxi_umbrella"],
		["R6_active_solo", 3, 2, 1, 0, 0, 0, 2, {}, "none", "ending_confidants_hearth"],
		["R7_unhealed_solo", 0, 0, 1, 1, 0, 0, 0, {}, "H", "ending_parted_solitude"],
		["R8_turn_back_sh60", 0, 3, 1, 1, 1, 0, 0, {"rm_patch_h": true, "rm_patch_c": true}, "L", "ending_tinglan_bond"],
		["R9_dark_iron", 1, 3, 1, 1, 1, 0, 0, {"rm_dark_iron": true}, "none", "ending_dark_iron_tyrant"],
		["R10_dark_opera", 2, 3, 1, 1, 1, 0, 0, {"rm_dark_opera": true}, "none", "ending_dark_crimson_opera"],
		["R7B_L_patched", 0, 0, 1, 0, 0, 0, 0, {"rm_l5_a": true, "rm_patch_l": true}, "L", "ending_tinglan_bond"],
		["R7B_H_patched", 1, 0, 1, 1, 0, 0, 0, {"rm_patch_h": true}, "H", "ending_hongying_blade"],
		["R7B_C_ledger_patched", 2, 0, 1, 0, 1, 0, 0, {"rm_patch_c": true}, "C", "ending_chuxi_umbrella"],
		["R7B_C_miasma_patched", 3, 0, 1, 0, 0, 1, 0, {"rm_patch_c": true, "rm_patch_c_confess": true}, "C", "ending_chuxi_umbrella"],
	]
	for sp: Array in specs:
		var res := _play_full_walkthrough(int(sp[1]), int(sp[2]), int(sp[3]), int(sp[4]), int(sp[5]), int(sp[6]), int(sp[7]), sp[8] as Dictionary, str(sp[9]))
		var ev: Dictionary = res["eval"] as Dictionary
		var v: Dictionary = res["verdict"] as Dictionary
		var end_id := str((ev.get("ending", {}) as Dictionary).get("id", ""))
		_check(end_id == str(sp[10]), "%s resolves ending_id=%s (got=%s)" % [str(sp[0]), str(sp[10]), end_id])
		_assert_verdict_shape(v, str(sp[0]))
		if str(sp[0]) == "R3_tinglan_bond":
			_check(bool((v["harms_caused"] as Dictionary).get("no_harm_record", false)), "Clean R3 run reports no_harm_record == true")
		if str(sp[0]) == "R9_dark_iron":
			_check(str(v.get("theme_tone", "")) == "cold_ink" and not bool((v["harms_caused"] as Dictionary).get("no_harm_record", true)),
				"R9 Dark Iron uses cold_ink tone & records real harms")
		if str(sp[0]) == "R10_dark_opera":
			var saved_ops: Array = v.get("saved_people", []) as Array
			_check(not ("竹篱井孤独阿婆（火前护离）" in saved_ops),
				"R10 provenance: exposed C4 omits竹篱井阿婆 from saved_people (no hallucination)")


func _test_persona_trajectories_and_provenance() -> void:
	# Undetermined
	var p_empty := PersonaCls.new()
	var v_empty := VerdictCls.generate({}, p_empty, ChronicleCls.new())
	_check(bool((v_empty["persona"] as Dictionary).get("is_undetermined", false)), "Empty session yields undetermined persona")
	_check((v_empty["saved_people"] as Array).is_empty(), "Empty chronicle/flags yields zero fabricated saved_people")

	# Mixed balanced axes
	var p_mix := PersonaCls.new()
	p_mix.observe("m1", {"EI": 1, "SN": 1, "TF": 1, "JP": 1}, "p1")
	p_mix.observe("m2", {"EI": -1, "SN": -1, "TF": -1, "JP": -1}, "p2")
	var v_mix := VerdictCls.generate({}, p_mix, null)
	_check(bool((v_mix["persona"] as Dictionary).get("is_mixed", false)) and str((v_mix["persona"] as Dictionary).get("title", "")) == "云水游侠",
		"Balanced opposing choices yield 云水游侠 mixed title")

	# INTJ + ENFP distinct phase trajectories
	var p_intj := PersonaCls.new()
	p_intj.observe("i1", {"EI": -1, "SN": -1, "TF": 1, "JP": 1}, "p1")
	p_intj.observe("i2", {"EI": -1, "SN": -1, "TF": 1, "JP": 1}, "p2")
	p_intj.observe("i3", {"EI": -1, "SN": -1, "TF": 1, "JP": 1}, "p3")
	var v_intj := VerdictCls.generate({}, p_intj, null)
	_check(str((v_intj["persona"] as Dictionary).get("code", "")) == "INTJ" and str((v_intj["persona"] as Dictionary).get("title", "")) == "弈局剑客",
		"INTJ trajectory yields 弈局剑客")

	var p_enfp := PersonaCls.new()
	p_enfp.observe("e1", {"EI": 1, "SN": -1, "TF": -1, "JP": -1}, "p1")
	p_enfp.observe("e2", {"EI": 1, "SN": -1, "TF": -1, "JP": -1}, "p2")
	var v_enfp := VerdictCls.generate({}, p_enfp, null)
	_check(str((v_enfp["persona"] as Dictionary).get("code", "")) == "ENFP" and str((v_enfp["persona"] as Dictionary).get("title", "")) == "乘风浪客",
		"ENFP trajectory yields 乘风浪客")
	_check("仅录本局行迹，不测人心" in str((v_enfp["persona"] as Dictionary).get("mbti_note", "")),
		"MBTI note includes non-clinical disclaimer")


func _test_ending_gallery_verdict_tab_and_roundtrip() -> void:
	# Run R3 walkthrough & verify SHU1 mid/end round-trip
	var res := _play_full_walkthrough(2, 1, 1, 0, 0, 0, 1, {}, "L")
	var sess: RefCounted = res["session"] as RefCounted
	var tmp_ng := "user://test_runs/p4_ngp_%d.json" % Time.get_ticks_usec()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://test_runs"))
	var ng_res := NgPlusCls.record_verdict(res["verdict"] as Dictionary, tmp_ng)
	_check((ng_res.get("verdict_history", []) as Array).size() == 1, "Chapter1NgPlus.record_verdict persists verdict summary")

	var code := SaveOverlayCls.encode_save_code(sess.snapshot(), {}, sess)
	var dec := SaveOverlayCls.decode_save_code(code, _pack)
	_check(bool(dec.get("ok", false)), "SHU1 full 10-chapter state round-trip decodes cleanly")
	var rest := SessionCls.new()
	rest.configure(_pack)
	rest.restore(dec["snapshot"] as Dictionary)
	var chron_out := dec.get("chronicles", {}) as Dictionary
	rest.import_narrative_bundle(chron_out.get("narrative", {}) as Dictionary)
	_check(rest.persona_state.observed_ids.size() >= 10, "SHU1 restore retains full p1-p3 persona observations (got=%d)" % rest.persona_state.observed_ids.size())
	_check(rest.chronicle_ledger.entries.size() >= 10, "SHU1 restore retains full Ch0-Ch9 chronicle ledger (got=%d)" % rest.chronicle_ledger.entries.size())

	# Mount XiakeEndingGallery on "verdict" tab
	var gal := EndingGalleryCls.new()
	root.add_child(gal)
	gal.open_gallery(rest, false, null, "verdict")
	await process_frame
	var v_root := gal.find_child("EndingVerdictTabRoot", true, false) as Control
	var mbti_btn := gal.find_child("VerdictMbtiToggleBtn", true, false) as Button
	var mbti_lbl := gal.find_child("VerdictMbtiFootnoteLbl", true, false) as Label
	var insc_lbl := gal.find_child("VerdictClosingInscriptionLbl", true, false) as Label
	_check(v_root != null and v_root.visible, "XiakeEndingGallery opens Verdict tab visibly")
	_check(mbti_lbl != null and not mbti_lbl.visible, "MBTI footnote is hidden/collapsed by default")
	if mbti_btn != null:
		mbti_btn.pressed.emit()
		await process_frame
	_check(mbti_lbl != null and mbti_lbl.visible, "Clicking VerdictMbtiToggleBtn expands MBTI footnote")
	_check(insc_lbl != null and insc_lbl.text == VerdictCls.CLOSING_INSCRIPTION, "Verdict tab renders closing inscription")

	gal.queue_free()
	await process_frame
	if FileAccess.file_exists(tmp_ng):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_ng))
