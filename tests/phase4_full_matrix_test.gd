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
const Ch2DirCls := preload("res://scripts/chapter1/chapter2_director.gd")
const Ch3DirCls := preload("res://scripts/chapter1/chapter3_assembly_director.gd")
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
	print("=== Phase 4 Full Matrix Regression Suite ===")
	var loader := LoaderScript.new()
	var loaded := loader.load_pack("res://games/shu_chapter1/game.json")
	_check(bool(loaded.get("ok", false)), "Base pack loads cleanly")
	_pack = loaded.get("pack", {}) as Dictionary

	_test_all_ten_chapters_integrity()
	_test_dark_and_promise_scene_variants()
	_test_polish_features_and_variants()
	_test_ab_milestone()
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


func _test_polish_features_and_variants() -> void:
	# 1. Bespoke Song-ink-wash Story CGs wired in Ch0, Ch4, Ch9 & EndingGallery
	for sc_pair: Array in [
		["story_ch0_breakout", "res://assets/art/ending_cgs/cg_story_ch0_teahouse_rain.webp"],
		["story_ch4_h1_h4_decision", "res://assets/art/ending_cgs/cg_story_ch4_wanli_bridge.webp"],
		["story_ch9_m9_spring_trial_and_bell", "res://assets/art/ending_cgs/cg_story_ch9_new_bell_bridge.webp"],
	]:
		var sc_cg := ChapterLoaderCls.get_scene(str(sc_pair[0]), {})
		var p_exp := str(sc_pair[1])
		_check(str(sc_cg.get("cg_path", "")) == p_exp and ResourceLoader.exists(p_exp),
			"%s binds existing bespoke CG %s" % [str(sc_pair[0]), p_exp])
	var gal_paths: Array[String] = []
	for g_spec: Dictionary in EndingGalleryCls.STORY_CG_GALLERY:
		gal_paths.append(str(g_spec.get("path", "")))
	for cg_exp: String in [
		EndingGalleryCls.CG_CH0_TEAHOUSE_RAIN,
		EndingGalleryCls.CG_CH4_WANLI_BRIDGE,
		EndingGalleryCls.CG_CH9_NEW_BELL_BRIDGE,
	]:
		_check(cg_exp in gal_paths and ResourceLoader.exists(cg_exp), "EndingGallery lists bespoke CG %s" % cg_exp)

	# 2. Ch4 & Ch5 all 4 origin_variants + subtle persona_variants
	var ch4_texts: Dictionary = {}
	var ch5_texts: Dictionary = {}
	for o_spec: Array in [
		["tea", {}],
		["escort", {"rm_origin_escort": true}],
		["scribe", {"rm_origin_scribe": true}],
		["herb", {"rm_origin_herb": true}],
	]:
		var oname := str(o_spec[0])
		var ofl: Dictionary = o_spec[1] as Dictionary
		var s4 := ChapterLoaderCls.get_scene("story_ch4_m4_bridge", ofl)
		var s5 := ChapterLoaderCls.get_scene("story_ch5_m5_gushan", ofl)
		ch4_texts[oname] = str(((s4.get("beats", []) as Array)[2] as Dictionary).get("text", ""))
		ch5_texts[oname] = str(((s5.get("beats", []) as Array)[0] as Dictionary).get("text", ""))
	var uniq4: Dictionary = {}
	var uniq5: Dictionary = {}
	for ok: Variant in ch4_texts.keys():
		uniq4[str(ch4_texts[ok])] = true
		uniq5[str(ch5_texts[ok])] = true
	_check(uniq4.size() == 4, "Ch4 origin_variants produce 4 distinct texts")
	_check(uniq5.size() == 4, "Ch5 origin_variants produce 4 distinct texts")

	var s4_s := ChapterLoaderCls.get_scene("story_ch4_h1_h4_decision", {"_persona_axes": {"SN": {"letter": "S"}}})
	var s4_n := ChapterLoaderCls.get_scene("story_ch4_h1_h4_decision", {"_persona_axes": {"SN": {"letter": "N"}}})
	var t4_s := str(((s4_s.get("beats", []) as Array)[1] as Dictionary).get("text", ""))
	var t4_n := str(((s4_n.get("beats", []) as Array)[1] as Dictionary).get("text", ""))
	_check(t4_s != t4_n and "清单" in t4_s and "太过凑巧" in t4_n, "Ch4 persona_variants differentiate S vs N monologues")
	_check(not ("MBTI" in t4_s) and not ("MBTI" in t4_n), "Ch4 persona_variants never expose MBTI labels")

	var s5_t := ChapterLoaderCls.get_scene("story_ch5_m5_fire_and_c4", {"_persona_axes": {"TF": {"letter": "T"}}})
	var s5_f := ChapterLoaderCls.get_scene("story_ch5_m5_fire_and_c4", {"_persona_axes": {"TF": {"letter": "F"}}})
	var t5_t := str(((s5_t.get("beats", []) as Array)[1] as Dictionary).get("text", ""))
	var t5_f := str(((s5_f.get("beats", []) as Array)[1] as Dictionary).get("text", ""))
	_check(t5_t != t5_f and "罪证链" in t5_t and "喉头瞬间发紧" in t5_f, "Ch5 persona_variants differentiate T vs F reactions")

	# 3. Ch8 stance_variants, dark_high_variants, and Shen Tinglan Ch0 oath_variants
	var stance_seen: Dictionary = {}
	for st_id: String in ["protect_folk", "break_hypocrisy", "middle_way"]:
		var sc8 := ChapterLoaderCls.get_scene("story_ch8_m8_north_pass_pre", {"sword_heart_stance": st_id})
		var b_txt := str(((sc8.get("beats", []) as Array)[2] as Dictionary).get("text", ""))
		stance_seen[b_txt] = true
	_check(stance_seen.size() == 3, "Ch8 West Gate stance_variants yield 3 distinct scenes")

	var di_hi := ChapterLoaderCls.get_scene("story_ch8_m10_dark_iron_post", {
		"rm_active": true, "rm_dark_iron": true, "rm_l2_a": false, "rm_l4_official": false, "rm_c2_a": false,
	})
	var di_std := ChapterLoaderCls.get_scene("story_ch8_m10_dark_iron_post", {
		"rm_active": true, "rm_dark_iron": true, "rm_l2_a": true, "rm_l5_a": true, "rm_c2_a": true,
	})
	var di_hi_l := str(((di_hi.get("beats", []) as Array)[1] as Dictionary).get("text", ""))
	var di_std_l := str(((di_std.get("beats", []) as Array)[1] as Dictionary).get("text", ""))
	var di_hi_c := str(((di_hi.get("beats", []) as Array)[2] as Dictionary).get("text", ""))
	var di_std_c := str(((di_std.get("beats", []) as Array)[2] as Dictionary).get("text", ""))
	_check(di_hi_l != di_std_l and "渗血" in di_hi_l, "Ch8 Dark Iron differentiates L_high vs L_std")
	_check(di_hi_c != di_std_c and "最后一划" in di_hi_c, "Ch8 Dark Iron differentiates C_high vs C_std")

	var op_oaths: Dictionary = {}
	for o_flags: Dictionary in [
		{"rm_active": true, "rm_dark_opera": true},
		{"rm_active": true, "rm_dark_opera": true, "rm_oath_hypocrisy": true},
		{"rm_active": true, "rm_dark_opera": true, "rm_oath_middle": true},
		{"rm_active": true, "rm_dark_opera": true, "rm_oath_force": true},
	]:
		var op_sc := ChapterLoaderCls.get_scene("story_ch8_m10_dark_opera_post", o_flags)
		op_oaths[str(((op_sc.get("beats", []) as Array)[1] as Dictionary).get("text", ""))] = true
	_check(op_oaths.size() == 4, "Ch8 Dark Opera Tinglan 《移人》 echoes all 4 distinct Ch0 prologue_oaths")

	var op_hi := ChapterLoaderCls.get_scene("story_ch8_m10_dark_opera_post", {
		"rm_active": true, "rm_dark_opera": true, "rm_h2_b": false, "rm_h5_official": false, "rm_c2_a": false,
	})
	var op_std := ChapterLoaderCls.get_scene("story_ch8_m10_dark_opera_post", {
		"rm_active": true, "rm_dark_opera": true, "rm_h2_b": true, "rm_h4_seal": true, "rm_c2_a": true,
	})
	_check(str(((op_hi.get("beats", []) as Array)[0] as Dictionary).get("text", "")) != str(((op_std.get("beats", []) as Array)[0] as Dictionary).get("text", "")),
		"Ch8 Dark Opera differentiates H_high vs H_std")
	_check(str(((op_hi.get("beats", []) as Array)[2] as Dictionary).get("text", "")) != str(((op_std.get("beats", []) as Array)[2] as Dictionary).get("text", "")),
		"Ch8 Dark Opera differentiates C_high vs C_std")


func _test_ab_milestone() -> void:
	# 1. Part A: 4 new climax/dark CGs wired in Ch5/Ch6/Ch9 + 17-entry STORY_CG_GALLERY
	for sc_pair: Array in [
		["story_ch5_m5_fire_and_c4", "res://assets/art/ending_cgs/cg_story_ch5_tingyu_fire.webp"],
		["story_ch6_m6_sluice_model", "res://assets/art/ending_cgs/cg_story_ch6_sluice_altar.webp"],
		["story_ch9_m10_dark_iron_epilogue", "res://assets/art/ending_cgs/cg_story_ch9_dark_iron_tea.webp"],
		["story_ch9_m10_dark_opera_epilogue", "res://assets/art/ending_cgs/cg_story_ch9_dark_opera_stage.webp"],
	]:
		var sc_cg := ChapterLoaderCls.get_scene(str(sc_pair[0]), {})
		var p_exp := str(sc_pair[1])
		_check(str(sc_cg.get("cg_path", "")) == p_exp and ResourceLoader.exists(p_exp),
			"A+B %s binds new CG %s" % [str(sc_pair[0]), p_exp])
	var gal_paths: Array[String] = []
	for g_spec: Dictionary in EndingGalleryCls.STORY_CG_GALLERY:
		gal_paths.append(str(g_spec.get("path", "")))
	for cg_exp: String in [
		EndingGalleryCls.CG_CH5_TINGYU_FIRE,
		EndingGalleryCls.CG_CH6_SLUICE_ALTAR,
		EndingGalleryCls.CG_CH9_DARK_IRON_TEA,
		EndingGalleryCls.CG_CH9_DARK_OPERA_STAGE,
	]:
		_check(cg_exp in gal_paths and ResourceLoader.exists(cg_exp), "EndingGallery includes A+B CG %s" % cg_exp)
	_check(EndingGalleryCls.STORY_CG_GALLERY.size() == 17, "STORY_CG_GALLERY has 17 entries total")

	# 2. Part A: Differentiated Ch8 North Pass Tactical Routes (Righteous / Dark Iron / Dark Opera)
	var b_right := Ch3DirCls.make_ch3_board(_pack, "ch3_north_pass_finale", {"flags": {"ch0_completed": true}}, false, true)
	_check(b_right != null and str(b_right.get_meta("north_pass_route")) == "righteous", "North Pass righteous board keeps righteous meta")
	var p_right := 0
	for bu: Variant in b_right.units:
		if bu is Dictionary and int((bu as Dictionary).get("team", 1)) == 0:
			p_right += 1
	_check(p_right == 4 and int(b_right.gate.get("max_hp", 0)) == 10, "North Pass righteous mounts 4 allies & 10HP gate (got %d)" % p_right)

	var st_iron := {"flags": {"rm_active": true, "rm_h4_seal": true, "rm_c4_post": true, "rm_c5_swallow": true, "rm_dark_iron": true}, "stats": {}}
	var b_iron := Ch3DirCls.make_ch3_board(_pack, "ch3_north_pass_finale", st_iron, false, true)
	_check(b_iron != null and str(b_iron.get_meta("north_pass_route")) == "iron", "North Pass dark iron resolves solo meta")
	var iron_players: Array = []
	for bu: Variant in b_iron.units:
		if bu is Dictionary and int((bu as Dictionary).get("team", 1)) == 0:
			iron_players.append(bu)
	_check(iron_players.size() == 1 and str((iron_players[0] as Dictionary).get("id", "")) == "jiang" and not b_iron.cover_available,
		"North Pass Dark Iron fields Jiang solo without companion cover")
	_check(int((iron_players[0] as Dictionary).get("sword_shield", 0)) >= 3 and int((iron_players[0] as Dictionary).get("power", 0)) > int((b_right.units[0] as Dictionary).get("power", 0)),
		"North Pass Dark Iron solo Jiang gains elevated attack & shield")

	var st_opera := {"flags": {"rm_active": true, "rm_h4_seal": true, "rm_c4_post": true, "rm_c5_swallow": true, "rm_dark_opera": true}, "stats": {}}
	var b_opera := Ch3DirCls.make_ch3_board(_pack, "ch3_north_pass_finale", st_opera, false, true)
	_check(b_opera != null and str(b_opera.get_meta("north_pass_route")) == "opera", "North Pass dark opera resolves twin-mask meta")
	var opera_players: Array = []
	for bu: Variant in b_opera.units:
		if bu is Dictionary and int((bu as Dictionary).get("team", 1)) == 0:
			opera_players.append(bu)
	_check(opera_players.size() == 2 and str((opera_players[1] as Dictionary).get("id", "")) == "ally_moxiaosheng",
		"North Pass Dark Opera fields Jiang + Mo Xiaosheng raid duo")
	_check(int((opera_players[1] as Dictionary).get("power", 0)) >= 9 and int(b_opera.gate.get("max_hp", 99)) == 3 and str(b_opera.gate.get("name", "")) == "烧焦敌营木拒马",
		"North Pass Dark Opera boosts Mo Xiaosheng power & lowers camp gate HP=3")

	# 3. Part B: 3 Multi-Path Quests, Companion Highlights & Verdict Provenance + SHU1 Round-Trip
	for qpair: Array in [
		["story_ch2_q_ferry_workshop", 4],
		["story_ch4_q_xiaotang_clinic", 3],
		["story_ch5_q_yunzhou_map", 3],
	]:
		var qsc := ChapterLoaderCls.get_scene(str(qpair[0]), {})
		_check((qsc.get("choices", []) as Array).size() >= int(qpair[1]),
			"%s offers >= %d distinct resolution paths" % [str(qpair[0]), int(qpair[1])])

	var sess_ab := SessionCls.new()
	sess_ab.configure(_pack)
	JourneyDirCls.apply_story_choice("story_ch2_q_ferry_workshop", 1, sess_ab.state, sess_ab.persona_state, sess_ab.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch3_s4_fengliu_knife", 0, sess_ab.state, sess_ab.persona_state, sess_ab.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch4_h2_nine_lamps", 0, sess_ab.state, sess_ab.persona_state, sess_ab.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch4_q_xiaotang_clinic", 0, sess_ab.state, sess_ab.persona_state, sess_ab.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch5_l4_shushan_letter", 0, sess_ab.state, sess_ab.persona_state, sess_ab.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch5_q_yunzhou_map", 0, sess_ab.state, sess_ab.persona_state, sess_ab.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch6_s3_old_fire_dialogue", 0, sess_ab.state, sess_ab.persona_state, sess_ab.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch6_l5_rain_firepit", 1, sess_ab.state, sess_ab.persona_state, sess_ab.chronicle_ledger)
	var fl_ab: Dictionary = sess_ab.state["flags"] as Dictionary
	_check(bool(fl_ab.get("ch2_workshop_resolved", false)) and bool(fl_ab.get("ch3_fengliu_knife_found", false)) and bool(fl_ab.get("ch4_h2_nine_lamps_done", false)) and bool(fl_ab.get("ch4_xiaotang_clinic_done", false)) and bool(fl_ab.get("ch5_l4_letter_done", false)) and bool(fl_ab.get("ch5_yunzhou_map_done", false)) and bool(fl_ab.get("ch6_s3_old_fire_seen", false)) and bool(fl_ab.get("ch6_l5_firepit_done", false)),
		"Part B & Ch3/Ch4/Ch5/Ch6 scene flags recorded cleanly on Session state")

	# Ch6 Ancient Altar Beichen/Nanming monoliths + Dual-Star Grand Resonance check
	var b_altar: RefCounted = Ch2DirCls.make_ch2_board("ch2_ancient_altar", {}, true)
	_check(b_altar != null and (b_altar.get("mechanisms") as Array).size() == 2,
		"ch2_ancient_altar mounts 2 star monolith mechanisms")
	if b_altar != null:
		var u0_before_pwr := int((b_altar.get("units") as Array)[0].get("power", 5))
		var ev_star1: Array[Dictionary] = []
		var ok_beichen := bool(b_altar.call("trigger_arena_mechanism", Vector2i(2, 1), 0, ev_star1))
		var u0_after_b: Dictionary = (b_altar.get("units") as Array)[0] as Dictionary
		_check(ok_beichen and int(u0_after_b.get("power", 0)) == u0_before_pwr + 1 and int(u0_after_b.get("sword_shield", 0)) >= 1,
			"beichen_monolith grants living allies +1 power & sword_shield >= 1")
		_check(not ev_star1.is_empty() and str((ev_star1[0] as Dictionary).get("form_label", "")) == "北辰星石·截流破罡",
			"beichen_monolith emits 北辰星石·截流破罡 strike label")
		u0_after_b["hp"] = int(u0_after_b.get("max_hp", 32)) - 6
		var hp_before_n := int(u0_after_b["hp"])
		var ev_star2: Array[Dictionary] = []
		var ok_nanming := bool(b_altar.call("trigger_arena_mechanism", Vector2i(3, 3), 0, ev_star2))
		var hp_after_n := int((b_altar.get("units") as Array)[0].get("hp", 0))
		_check(ok_nanming and hp_after_n == hp_before_n + 5 and str((ev_star2[0] as Dictionary).get("form_label", "")) == "南明星石·点星回春",
			"nanming_monolith heals allies +5 HP & emits 南明星石·点星回春")
		_check(ev_star2.size() == 2 and str((ev_star2[1] as Dictionary).get("form_label", "")) == "星宿双石合鸣·护门破阵",
			"Activating both star monoliths triggers Dual-Star Grand Resonance bonus strike")

	# Ch4 H2->H4 and Ch5 C2->L4 chaining & independence checks
	var ch4_b := ChapterLoaderCls.get_scene("story_ch4_m4_bridge", {})
	var ch4_b_ch: Array = ch4_b.get("choices", []) as Array
	_check(not ch4_b_ch.is_empty() and str((ch4_b_ch[0] as Dictionary).get("next_action", "")) == "story_ch4_h2_nine_lamps",
		"story_ch4_m4_bridge chains next_action to story_ch4_h2_nine_lamps")
	var ch4_h2 := ChapterLoaderCls.get_scene("story_ch4_h2_nine_lamps", {})
	var ch4_h2_ch: Array = ch4_h2.get("choices", []) as Array
	_check(ch4_h2_ch.size() >= 2 and str((ch4_h2_ch[0] as Dictionary).get("next_action", "")) == "story_ch4_h1_h4_decision" and str((ch4_h2_ch[1] as Dictionary).get("next_action", "")) == "story_ch4_h1_h4_decision",
		"story_ch4_h2_nine_lamps chains both choices to story_ch4_h1_h4_decision")
	var sess_h2h4 := SessionCls.new()
	sess_h2h4.configure(_pack)
	JourneyDirCls.apply_story_choice("story_ch4_h2_nine_lamps", 1, sess_h2h4.state, sess_h2h4.persona_state, sess_h2h4.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch4_h1_h4_decision", 0, sess_h2h4.state, sess_h2h4.persona_state, sess_h2h4.chronicle_ledger)
	var fl_h2h4: Dictionary = sess_h2h4.state["flags"] as Dictionary
	_check(bool(fl_h2h4.get("rm_h2_b", false)) and not bool(fl_h2h4.get("rm_h4_seal", true)),
		"Decoupled H2=aloof + H4=release keeps rm_h2_b=true & rm_h4_seal=false")

	var ch5_g := ChapterLoaderCls.get_scene("story_ch5_m5_gushan", {})
	var ch5_g_ch: Array = ch5_g.get("choices", []) as Array
	_check(ch5_g_ch.size() >= 2 and str((ch5_g_ch[0] as Dictionary).get("next_action", "")) == "story_ch5_l4_shushan_letter" and str((ch5_g_ch[1] as Dictionary).get("next_action", "")) == "story_ch5_l4_shushan_letter",
		"story_ch5_m5_gushan chains both choices to story_ch5_l4_shushan_letter")
	var ch5_l4 := ChapterLoaderCls.get_scene("story_ch5_l4_shushan_letter", {})
	var ch5_l4_ch: Array = ch5_l4.get("choices", []) as Array
	_check(ch5_l4_ch.size() >= 2 and str((ch5_l4_ch[0] as Dictionary).get("next_action", "")) == "story_ch5_m5_fire_and_c4" and str((ch5_l4_ch[1] as Dictionary).get("next_action", "")) == "story_ch5_m5_fire_and_c4",
		"story_ch5_l4_shushan_letter chains both choices to story_ch5_m5_fire_and_c4")
	var sess_c2l4 := SessionCls.new()
	sess_c2l4.configure(_pack)
	JourneyDirCls.apply_story_choice("story_ch5_m5_gushan", 1, sess_c2l4.state, sess_c2l4.persona_state, sess_c2l4.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch5_l4_shushan_letter", 0, sess_c2l4.state, sess_c2l4.persona_state, sess_c2l4.chronicle_ledger)
	var fl_c2l4: Dictionary = sess_c2l4.state["flags"] as Dictionary
	_check(bool(fl_c2l4.get("rm_c2_a", false)) and not bool(fl_c2l4.get("rm_l4_official", true)),
		"Decoupled C2=proxy + L4=private keeps rm_c2_a=true & rm_l4_official=false")

	# Ch3 S4 next_action & 4 origin_variants + Ch6 S3 / decoupled C5->L5 flow checks
	var ch3_tea := ChapterLoaderCls.get_scene("story_ch3_l3_departure_tea", {})
	var ch3_tea_choices: Array = ch3_tea.get("choices", []) as Array
	_check(not ch3_tea_choices.is_empty() and str((ch3_tea_choices[0] as Dictionary).get("next_action", "")) == "story_ch3_s4_fengliu_knife",
		"story_ch3_l3_departure_tea chains next_action to story_ch3_s4_fengliu_knife")
	var knife_texts: Array[String] = []
	for orig_f: Dictionary in [{}, {"rm_origin_escort": true}, {"rm_origin_scribe": true}, {"rm_origin_herb": true}]:
		var ksc := ChapterLoaderCls.get_scene("story_ch3_s4_fengliu_knife", orig_f)
		var kb: Array = ksc.get("beats", []) as Array
		if kb.size() >= 2:
			knife_texts.append(str((kb[1] as Dictionary).get("text", "")))
	_check(knife_texts.size() == 4 and knife_texts[0] != knife_texts[1] and knife_texts[1] != knife_texts[2] and knife_texts[2] != knife_texts[3],
		"story_ch3_s4_fengliu_knife renders 4 distinct origin_variants")
	_check((ChapterLoaderCls.get_scene("story_ch3_s4_fengliu_knife", {}).get("choices", []) as Array).size() >= 3,
		"story_ch3_s4_fengliu_knife offers >= 3 investigation choices")

	var ch6_sluice := ChapterLoaderCls.get_scene("story_ch6_m6_sluice_model", {})
	var ch6_s_ch: Array = ch6_sluice.get("choices", []) as Array
	_check(ch6_s_ch.size() >= 2 and str((ch6_s_ch[0] as Dictionary).get("next_action", "")) == "story_ch6_s3_old_fire_dialogue" and str((ch6_s_ch[1] as Dictionary).get("next_action", "")) == "story_ch6_s3_old_fire_dialogue",
		"story_ch6_m6_sluice_model chains both choices to story_ch6_s3_old_fire_dialogue")
	var ch6_c5 := ChapterLoaderCls.get_scene("story_ch6_c5_l5_confession", {})
	var ch6_c5_ch: Array = ch6_c5.get("choices", []) as Array
	_check(ch6_c5_ch.size() >= 2 and str((ch6_c5_ch[0] as Dictionary).get("next_action", "")) == "story_ch6_l5_rain_firepit" and str((ch6_c5_ch[1] as Dictionary).get("next_action", "")) == "story_ch6_l5_rain_firepit",
		"story_ch6_c5_l5_confession chains both choices to story_ch6_l5_rain_firepit")

	var sess_decouple := SessionCls.new()
	sess_decouple.configure(_pack)
	JourneyDirCls.apply_story_choice("story_ch6_c5_l5_confession", 0, sess_decouple.state, sess_decouple.persona_state, sess_decouple.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch6_l5_rain_firepit", 1, sess_decouple.state, sess_decouple.persona_state, sess_decouple.chronicle_ledger)
	var fl_dec1: Dictionary = sess_decouple.state["flags"] as Dictionary
	_check(not bool(fl_dec1.get("rm_c5_swallow", true)) and bool(fl_dec1.get("rm_l5_a", false)),
		"Decoupled C5=share + L5=grab yields rm_c5_swallow=false, rm_l5_a=true")

	var sess_decouple2 := SessionCls.new()
	sess_decouple2.configure(_pack)
	JourneyDirCls.apply_story_choice("story_ch6_c5_l5_confession", 1, sess_decouple2.state, sess_decouple2.persona_state, sess_decouple2.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch6_l5_rain_firepit", 0, sess_decouple2.state, sess_decouple2.persona_state, sess_decouple2.chronicle_ledger)
	var fl_dec2: Dictionary = sess_decouple2.state["flags"] as Dictionary
	_check(bool(fl_dec2.get("rm_c5_swallow", false)) and not bool(fl_dec2.get("rm_l5_a", true)),
		"Decoupled C5=miasma + L5=stand_left yields rm_c5_swallow=true, rm_l5_a=false")

	var l5_dyn_sc := JourneyDirCls.get_story_scene("story_ch6_l5_rain_firepit", {"rm_active": true, "rm_h4_seal": true})
	_check((l5_dyn_sc.get("beats", []) as Array).size() == 4,
		"story_ch6_l5_rain_firepit dynamically appends Shen Tinglan l5_text beat on prior harm")

	# Ch7 Tianheng Summit dual-boss pillars (guicha_lock & silk_anchor + Twin-Pillar Summit Break)
	var b_summit: RefCounted = Ch2DirCls.make_ch2_board("ch2_tianheng_summit", {}, true)
	_check(b_summit != null and (b_summit.get("mechanisms") as Array).size() == 2,
		"ch2_tianheng_summit mounts 2 summit pillar mechanisms")
	if b_summit != null:
		var s_units: Array = b_summit.get("units") as Array
		var xiao_hp0 := int((s_units[2] as Dictionary).get("hp", 40))
		var mo_hp0 := int((s_units[3] as Dictionary).get("hp", 32))
		var ev_sum1: Array[Dictionary] = []
		var ok_guicha := bool(b_summit.call("trigger_arena_mechanism", Vector2i(2, 1), 0, ev_sum1))
		_check(ok_guicha and int((s_units[2] as Dictionary).get("shield", 9)) == 0 and int((s_units[2] as Dictionary).get("sword_shield", 9)) == 0 and int((s_units[2] as Dictionary).get("hp", 0)) == xiao_hp0 - 5,
			"guicha_lock_pillar shatters Xiao Zhige shield/sword_shield and deals 5 resonance damage")
		_check(int((s_units[0] as Dictionary).get("sword_shield", 0)) >= 1 and not ev_sum1.is_empty() and str((ev_sum1[0] as Dictionary).get("form_label", "")) == "归茶嵌扣·归寂阵滞",
			"guicha_lock_pillar grants ally sword_shield >= 1 & emits 归茶嵌扣·归寂阵滞")
		(s_units[0] as Dictionary)["hp"] = int((s_units[0] as Dictionary).get("max_hp", 34)) - 5
		var hp_pre_silk := int((s_units[0] as Dictionary)["hp"])
		var pwr_pre_silk := int((s_units[0] as Dictionary).get("power", 5))
		var ev_sum2: Array[Dictionary] = []
		var ok_silk := bool(b_summit.call("trigger_arena_mechanism", Vector2i(3, 3), 0, ev_sum2))
		_check(ok_silk and int((s_units[0] as Dictionary).get("hp", 0)) == hp_pre_silk + 4 and int((s_units[0] as Dictionary).get("power", 0)) == pwr_pre_silk + 1,
			"silk_anchor_pillar heals allies +4 HP & Twin-Pillar Break grants +1 ally power")
		_check(int((s_units[3] as Dictionary).get("shield", 9)) == 0 and int((s_units[3] as Dictionary).get("hp", 0)) == mo_hp0 - 9 and int((s_units[2] as Dictionary).get("hp", 0)) == xiao_hp0 - 9,
			"Twin-Pillar Summit Break hits both Xiao Zhige & Mo Xiaosheng for 4 extra damage")
		var ev2_labels: Array[String] = []
		for evi: Dictionary in ev_sum2:
			ev2_labels.append(str(evi.get("form_label", "")))
		_check(("断丝落剑·破相夺势" in ev2_labels) and ("双柱齐破·三女按剑护众" in ev2_labels),
			"silk_anchor_pillar & Twin-Pillar Summit Break emit expected form labels")

	# Ch2 Workshop micro-skirmish (story_ch2_q_ferry_workshop choice 3 + board + verdict + SHU1)
	var ch2_ws_sc := ChapterLoaderCls.get_scene("story_ch2_q_ferry_workshop", {})
	var ch2_ws_ch: Array = ch2_ws_sc.get("choices", []) as Array
	_check(ch2_ws_ch.size() >= 4 and str((ch2_ws_ch[3] as Dictionary).get("next_action", "")) == "ch2_workshop_skirmish",
		"story_ch2_q_ferry_workshop choice 3 chains to ch2_workshop_skirmish")
	var b_ws: RefCounted = Ch0SkirmishCls.make_ch2_workshop_board(_pack, {})
	_check(b_ws != null and (b_ws.get("units") as Array).size() >= 4 and str((b_ws.get("units") as Array)[1].get("id", "")) == "workshop_thug_a" and str((b_ws.get("units") as Array)[2].get("id", "")) == "workshop_thug_b",
		"make_ch2_workshop_board builds playable micro-skirmish with Jiang, 2 thugs, and chisel_crate")

	# Ch7 Frozen Maltose beats in story_ch7_three_heroines_eve
	var eve_maltose := JourneyDirCls.get_story_scene("story_ch7_three_heroines_eve", {})
	var eve_dump := JSON.stringify(eve_maltose)
	_check(("麦芽糖" in eve_dump) and ("女儿买的糖" in eve_dump),
		"story_ch7_three_heroines_eve includes the two packs of frozen Sichuan maltose payoff")

	(sess_ab.state["flags"] as Dictionary)["ch2_workshop_duel_won"] = true
	sess_ab.chronicle_ledger.record("ev_ch2_workshop_duel_won", 2, "封坊退敌", "夜探青石封坊当街拔剑退敌，护回周师傅半筐老梨木凿。", {})

	var v_ab := VerdictCls.generate(sess_ab.state, sess_ab.persona_state, sess_ab.chronicle_ledger)
	var saved_ab: Array = v_ab.get("saved_people", []) as Array
	var hl_ab: Array = v_ab.get("highlights", []) as Array
	var harm_ab: Array = (v_ab.get("harms_caused", {}) as Dictionary).get("items", []) as Array
	_check("锦官夜市染瘴脚夫（与唐小棠协力救治）" in saved_ab, "Tang Xiaotang clinic adds real porter rescue provenance")
	_check(("｜".join(hl_ab)).contains("老梨木凿") and ("｜".join(hl_ab)).contains("九盏长明灯") and ("｜".join(hl_ab)).contains("唐小棠") and ("｜".join(hl_ab)).contains("顾云舟") and ("｜".join(hl_ab)).contains("木刻刀") and ("｜".join(hl_ab)).contains("清规旧火"),
		"Workshop duel, nine lamps, Tang Xiaotang, Gu Yunzhou, Feng Liu knife & S3 old-fire highlights appear in ShuVerdictGenerator when completed")
	_check(("｜".join(harm_ab)).contains("沈听岚"), "L5 grab scroll records real Tinglan harm provenance")
	var v_clean := VerdictCls.generate({"flags": {}}, PersonaCls.new(), ChronicleCls.new())
	var clean_hl_joined := "｜".join(v_clean.get("highlights", []) as Array)
	_check(not clean_hl_joined.contains("老梨木凿") and not clean_hl_joined.contains("九盏长明灯") and not clean_hl_joined.contains("唐小棠") and not clean_hl_joined.contains("木刻刀") and not clean_hl_joined.contains("清规旧火"),
		"ShuVerdictGenerator never hallucinates skipped Ch2/Ch3/Ch4/Ch6 highlights")

	var code_ab := SaveOverlayCls.encode_save_code(sess_ab.snapshot(), {}, sess_ab)
	var dec_ab := SaveOverlayCls.decode_save_code(code_ab, _pack)
	var dec_fl: Dictionary = (dec_ab.get("snapshot", {}) as Dictionary).get("flags", {}) as Dictionary
	_check(bool(dec_ab.get("ok", false)) and bool(dec_fl.get("ch2_workshop_duel_won", false)) and bool(dec_fl.get("ch4_h2_nine_lamps_done", false)) and bool(dec_fl.get("ch5_l4_letter_done", false)) and bool(dec_fl.get("ch5_yunzhou_map_done", false)) and bool(dec_fl.get("ch3_fengliu_knife_found", false)) and bool(dec_fl.get("ch6_s3_old_fire_seen", false)) and bool(dec_fl.get("ch6_l5_firepit_done", false)),
		"SHU1 save/load preserves all Part B & Ch2/Ch3/Ch4/Ch5/Ch6 flags")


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
	JourneyDirCls.apply_story_choice("story_ch3_s4_fengliu_knife", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch4_m4_bridge", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	var h2_idx := 1 if bool(post_ch7_patch.get("rm_h2_b", false)) else 0
	JourneyDirCls.apply_story_choice("story_ch4_h2_nine_lamps", h2_idx, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch4_h1_h4_decision", h4_idx, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch4_m4_post_trial", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch5_m5_gushan", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	var l4_idx := 1 if bool(post_ch7_patch.get("rm_l4_official", false)) else 0
	JourneyDirCls.apply_story_choice("story_ch5_l4_shushan_letter", l4_idx, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch5_m5_fire_and_c4", c4_idx, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch5_m5_post_duel", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch6_m6_sluice_model", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch6_s3_old_fire_dialogue", 0, sess.state, sess.persona_state, sess.chronicle_ledger)
	JourneyDirCls.apply_story_choice("story_ch6_c5_l5_confession", c5_idx, sess.state, sess.persona_state, sess.chronicle_ledger)
	var l5_idx := 1 if bool(post_ch7_patch.get("rm_l5_a", false)) else 0
	JourneyDirCls.apply_story_choice("story_ch6_l5_rain_firepit", l5_idx, sess.state, sess.persona_state, sess.chronicle_ledger)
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

	# Mount XiakeEndingGallery on "verdict" tab with NG+ history path
	var gal := EndingGalleryCls.new()
	gal._verdict_legacy_path = tmp_ng
	root.add_child(gal)
	gal.open_gallery(rest, false, null, "verdict")
	await process_frame
	var v_root := gal.find_child("EndingVerdictTabRoot", true, false) as Control
	var cg_scroll := gal.find_child("CgThumbScroll", true, false) as ScrollContainer
	var mbti_btn := gal.find_child("VerdictMbtiToggleBtn", true, false) as Button
	var mbti_lbl := gal.find_child("VerdictMbtiFootnoteLbl", true, false) as Label
	var insc_lbl := gal.find_child("VerdictClosingInscriptionLbl", true, false) as Label
	var hist_lbl := gal.find_child("VerdictHistoryTextLbl", true, false) as Label
	_check(v_root != null and v_root.visible, "XiakeEndingGallery opens Verdict tab visibly")
	_check(cg_scroll != null, "XiakeEndingGallery mounts CgThumbScroll for 17 CGs")
	_check(mbti_lbl != null and not mbti_lbl.visible, "MBTI footnote is hidden/collapsed by default")
	if mbti_btn != null:
		mbti_btn.pressed.emit()
		await process_frame
	_check(mbti_lbl != null and mbti_lbl.visible, "Clicking VerdictMbtiToggleBtn expands MBTI footnote")
	_check(insc_lbl != null and insc_lbl.text == VerdictCls.CLOSING_INSCRIPTION, "Verdict tab renders closing inscription")
	_check(hist_lbl != null and "第1次：" in hist_lbl.text and "剑心[" in hist_lbl.text, "VerdictHistoryCard renders persisted NG+ history")
	var v_sc := gal.find_child("VerdictScrollContainer", true, false) as ScrollContainer
	_check(v_sc != null, "Verdict tab mounts VerdictScrollContainer")
	if v_sc != null:
		var prev_y := v_sc.scroll_vertical
		var ev_pg := InputEventKey.new()
		ev_pg.keycode = KEY_PAGEDOWN
		ev_pg.pressed = true
		gal._unhandled_input(ev_pg)
		await process_frame
		_check(v_sc.scroll_vertical >= prev_y, "KEY_PAGEDOWN scrolls VerdictScrollContainer without error")

	gal.queue_free()
	await process_frame
	if FileAccess.file_exists(tmp_ng):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_ng))
