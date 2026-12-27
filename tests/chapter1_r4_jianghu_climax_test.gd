extends SceneTree

const PackLoader := preload("res://addons/cultivation_mode/pack_loader.gd")
const SaveStoreCls := preload("res://addons/cultivation_mode/save_store.gd")
const SessionCls := preload("res://scripts/chapter1/chapter1_session.gd")
const JourneyDir := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const Ch2Dir := preload("res://scripts/chapter1/chapter2_director.gd")
const Ch3Dir := preload("res://scripts/chapter1/chapter3_assembly_director.gd")
const BuildSys := preload("res://scripts/chapter1/chapter1_build_system.gd")
const WentianRules := preload("res://scripts/chapter1/wentian_boss_rules.gd")
const VerdictCls := preload("res://scripts/chapter1/shu_verdict_generator.gd")
const EndingGalleryCls := preload("res://scripts/chapter1/xiake_ending_gallery.gd")
const ChapterLoader := preload("res://scripts/chapter1/shu_chapter_loader.gd")

const PREV_R3_FINGERPRINT := "6cf6ab0bf359c3ccb848ab230ec80f3788eb047bdf5d5d3825efbdcc651a968e"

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
	print("=== Round 4 Jianghu Climax (Ch5-Ch8 + Verdict Sword Imprints) Verification ===")
	ChapterLoader.clear_cache()

	var loaded: Dictionary = PackLoader.new().load_pack("res://games/shu_chapter1/game.json")
	_check(bool(loaded.get("ok", false)), "Loads shu_chapter1 pack cleanly")
	if not bool(loaded.get("ok", false)):
		quit(1)
		return
	var pack: Dictionary = loaded.get("pack", {}) as Dictionary

	# 1. Round 3 (ca5d5ba) checkpoint fingerprint migration via real SaveStore envelope
	var prev_list: Array = ((pack.get("previous_checkpoints", {}) as Dictionary).get("1.0.0", []) as Array)
	_check(PREV_R3_FINGERPRINT in prev_list, "previous_checkpoints[1.0.0] retains Round 3 fingerprint")
	var sess_mig := SessionCls.new()
	_check(bool(sess_mig.configure(pack).get("ok", false)), "Configures Chapter1Session")
	var store_mig := SaveStoreCls.new()
	store_mig.base_dir = "user://test_runs/r4_mig_%d" % Time.get_ticks_usec()
	_check(bool(store_mig.save_session(sess_mig).get("ok", false)), "Saves initial checkpoint via SaveStore")
	var chk_path: String = store_mig._slot_path(pack, 0)
	var env: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(chk_path)) as Dictionary
	var pld: Dictionary = JSON.parse_string(str(env["payload_json"])) as Dictionary
	pld["content_fingerprint"] = PREV_R3_FINGERPRINT
	env["payload_json"] = JSON.stringify(pld)
	env["checksum"] = str(env["payload_json"]).sha256_text()
	var fw := FileAccess.open(chk_path, FileAccess.WRITE)
	fw.store_string(JSON.stringify(env))
	fw.close()
	var sess_load := SessionCls.new()
	sess_load.configure(pack)
	var mig_res: Dictionary = store_mig.load_session(sess_load)
	_check(bool(mig_res.get("ok", false)), "Round 3 fingerprint migrates cleanly through SaveStore into Round 4 pack")

	# 2. Chapter 5 Hangzhou two-stage split, dynamic prep choices, and 7-ch parity
	var sess_hz := SessionCls.new()
	sess_hz.configure(pack)
	var fl: Dictionary = sess_hz.state["flags"] as Dictionary
	fl["journey_mode"] = true
	fl["ch0_completed"] = true
	fl["campaign_ten_chapter"] = true
	fl["journey_hangzhou_arrived"] = true
	fl["hangzhou_visited"] = true
	fl["hangzhou_trial_won"] = true

	_check(JourneyDir.pending_hangzhou_pre_duel_scene(fl) == "story_ch5_m5_gushan",
		"10-ch Hangzhou post-trial starts at story_ch5_m5_gushan")
	var r_gu := JourneyDir.apply_story_choice("story_ch5_m5_gushan", 0, sess_hz.state, sess_hz.persona_state, sess_hz.chronicle_ledger)
	_check(bool(r_gu.get("ok", false)) and str(r_gu.get("next_action", "")) == "story_ch5_l4_shushan_letter",
		"story_ch5_m5_gushan advances to story_ch5_l4_shushan_letter")
	var aff_cx_before_dup := int((sess_hz.state["stats"] as Dictionary).get("affinity_chuxi", 0))
	var r_gu_dup := JourneyDir.apply_story_choice("story_ch5_m5_gushan", 0, sess_hz.state, sess_hz.persona_state, sess_hz.chronicle_ledger)
	_check(not bool(r_gu_dup.get("ok", false)) and int((sess_hz.state["stats"] as Dictionary).get("affinity_chuxi", 0)) == aff_cx_before_dup,
		"story_ch5_m5_gushan blocks duplicate reward farming in journey_mode")
	_check(JourneyDir.pending_hangzhou_pre_duel_scene(fl) == "story_ch5_l4_shushan_letter",
		"Mid-stage-1 refresh resumes at story_ch5_l4_shushan_letter")
	var r_lt := JourneyDir.apply_story_choice("story_ch5_l4_shushan_letter", 0, sess_hz.state, sess_hz.persona_state, sess_hz.chronicle_ledger)
	_check(bool(r_lt.get("ok", false)) and str(r_lt.get("next_action", "")) == "",
		"Stage 1 story_ch5_l4_shushan_letter returns cleanly to Hangzhou scroll (empty next_action)")
	_check(JourneyDir.pending_hangzhou_pre_duel_scene(fl) == "story_ch5_m5_fire_and_c4",
		"Stage 2 resumes at story_ch5_m5_fire_and_c4")
	var r_fi := JourneyDir.apply_story_choice("story_ch5_m5_fire_and_c4", 0, sess_hz.state, sess_hz.persona_state, sess_hz.chronicle_ledger)
	_check(bool(r_fi.get("ok", false)) and str(r_fi.get("next_action", "")) == "story_ch5_q_yunzhou_map",
		"story_ch5_m5_fire_and_c4 advances to story_ch5_q_yunzhou_map")
	var r_mp := JourneyDir.apply_story_choice("story_ch5_q_yunzhou_map", 0, sess_hz.state, sess_hz.persona_state, sess_hz.chronicle_ledger)
	_check(bool(r_mp.get("ok", false)) and str(r_mp.get("next_action", "")) == "story_ch5_xie_pavilion_prep",
		"story_ch5_q_yunzhou_map chains into story_ch5_xie_pavilion_prep")
	fl["shop_hz_longjing_bought"] = true
	var prep_hz_sc := JourneyDir.get_story_scene("story_ch5_xie_pavilion_prep", fl)
	var prep_hz_choices: Array = prep_hz_sc.get("choices", []) as Array
	_check(prep_hz_choices.size() >= 4, "story_ch5_xie_pavilion_prep adds city boon and Chuxi invite choices (got %d)" % prep_hz_choices.size())
	var r_pr := JourneyDir.apply_story_choice("story_ch5_xie_pavilion_prep", 2, sess_hz.state, sess_hz.persona_state, sess_hz.chronicle_ledger)
	_check(bool(r_pr.get("ok", false)) and JourneyDir.active_hangzhou_boon_from_flags(fl) == "city_hz",
		"Choosing Hangzhou city boon sets active_hangzhou_boon_from_flags == city_hz")
	_check(JourneyDir.pending_hangzhou_pre_duel_scene(fl) == "",
		"Completed Ch5 prep clears pending_hangzhou_pre_duel_scene")

	# 7-chapter Hangzhou parity
	var fl7 := {"journey_mode": true, "journey_hangzhou_arrived": true, "hangzhou_visited": true, "hangzhou_trial_won": true}
	_check(JourneyDir.pending_hangzhou_pre_duel_scene(fl7) == "story_ch2_hangzhou_pre",
		"7-ch Hangzhou starts at story_ch2_hangzhou_pre")
	var sc7_pre := JourneyDir.get_story_scene("story_ch2_hangzhou_pre", fl7)
	var ch7_pre0: Dictionary = (sc7_pre.get("choices", []) as Array)[0] as Dictionary
	_check(str(ch7_pre0.get("next_action", "")) == "story_ch5_xie_pavilion_prep",
		"7-ch story_ch2_hangzhou_pre chains into story_ch5_xie_pavilion_prep")

	# 3. ch2_hangzhou_pavilion WentianBossRules, 10-round limit, decoy umbrella & beat reply
	var hz_board := Ch2Dir.make_ch2_board("ch2_hangzhou_pavilion", sess_hz.state, false, "city_hz")
	_check(hz_board is WentianRules, "ch2_hangzhou_pavilion uses WentianBossRules")
	var hz_wt := hz_board as WentianRules
	if hz_wt != null:
		_check(hz_wt.beat_limit == 10, "ch2_hangzhou_pavilion enforces 10-round limit (got %d)" % hz_wt.beat_limit)
		_check(hz_wt.sanctum_kind == "hangzhou_pavilion" and hz_wt.sanctum_boss >= 0, "hz sanctum_kind == hangzhou_pavilion")
		_check(hz_wt.get_mechanism_cells().has(Vector2i(2, 1)), "lotus_decoy_umbrella mounted at open cell [2, 1]")
		hz_wt.sanctum_active = true
		var hz_lock := hz_wt.start_sanctum_round()
		_check(not hz_lock.is_empty() and "听剑" in str(hz_lock.get("label", "")), "Xie Qingqiu telegraphs Phase 1听剑 lock")
		var evs_hz: Array[Dictionary] = []
		_check(hz_wt.trigger_arena_mechanism(Vector2i(2, 1), 0, evs_hz), "Triggers lotus_decoy_umbrella mechanism")
		_check(not evs_hz.is_empty() and str(evs_hz[0].get("wentian", "")) == "stone_break", "Decoy umbrella breaks Xie Qingqiu lock as stone_break")
		_check(hz_wt.units[hz_wt.sanctum_boss]["sword_shield"] == 0, "Decoy umbrella strips Xie Qingqiu sword_shield")
		# Force Phase 2 two-cell lock
		hz_wt.units[hz_wt.sanctum_boss]["hp"] = int(hz_wt.units[hz_wt.sanctum_boss]["max_hp"]) / 2
		hz_wt._check_phase_transition()
		hz_wt.tick += 3
		var hz_lock2 := hz_wt.start_sanctum_round()
		_check(hz_wt.boss_phase == 2 and (hz_lock2.get("cells", []) as Array).size() == 2,
			"Xie Qingqiu Phase 2 upgrades to 2-cell扇剑 lock")

	sess_hz.record_hangzhou_pavilion_fact({"beat": 7, "kind": "stone_break", "actor": "江砚秋", "target": "谢清秋"})
	var fl_post_hz := fl.duplicate(true)
	fl_post_hz["_hangzhou_pavilion_fact"] = sess_hz.hangzhou_pavilion_review_fact()
	var hz_post_sc := JourneyDir.get_story_scene("story_ch5_m5_post_duel", fl_post_hz)
	_check("第7拍" in str((hz_post_sc["beats"] as Array)[0]["text"]) and "碧荷诱饵伞" in str((hz_post_sc["beats"] as Array)[0]["text"]),
		"story_ch5_m5_post_duel echoes beat 7 decoy umbrella break")
	var r_hz_post := JourneyDir.apply_story_choice("story_ch5_m5_post_duel", 0, sess_hz.state, sess_hz.persona_state, sess_hz.chronicle_ledger)
	_check(bool(r_hz_post.get("ok", false)) and bool((sess_hz.state["flags"] as Dictionary).get("loadout_fan_ink", false)),
		"story_ch5_m5_post_duel Choice 0 quick-equips fan_ink")
	var fl7_post := {"journey_mode": true, "_hangzhou_pavilion_fact": {"beat": 5, "kind": "dodged"}}
	var hz7_post_sc := JourneyDir.get_story_scene("story_ch2_hangzhou_post", fl7_post)
	_check("第5拍" in str((hz7_post_sc["beats"] as Array)[0]["text"]), "7-ch story_ch2_hangzhou_post echoes beat 5 dodge")

	# 4. Ch6 Cangxuan Altar & Ch7 Tianheng Summit sanctum mechanics + post-battle memory
	var cx_board := Ch2Dir.make_ch2_board("ch2_ancient_altar", sess_hz.state, false, "") as WentianRules
	_check(cx_board != null and cx_board.sanctum_kind == "cangxuan_altar", "ch2_ancient_altar uses cangxuan_altar sanctum_kind")
	if cx_board != null:
		cx_board.sanctum_active = true
		var cx_lock := cx_board.start_sanctum_round()
		_check("苍玄" in str(cx_lock.get("label", "")), "Cangyuan telegraphs 苍玄 lock")
		var evs_cx: Array[Dictionary] = []
		cx_board.trigger_arena_mechanism(Vector2i(2, 1), 0, evs_cx)
		_check(not evs_cx.is_empty() and str(evs_cx[0].get("wentian", "")) == "stone_break", "Beichen monolith breaks Cangyuan lock")
	sess_hz.record_cangxuan_altar_fact({"beat": 6, "kind": "stone_break", "actor": "江砚秋", "target": "沉元"})
	var fl_cx_post := fl.duplicate(true)
	fl_cx_post["_cangxuan_altar_fact"] = sess_hz.cangxuan_altar_review_fact()
	var cx_post_sc := JourneyDir.get_story_scene("story_ch2_altar_post", fl_cx_post)
	_check("第6拍" in str((cx_post_sc["beats"] as Array)[-1]["text"]), "Ch6 confession echoes beat 6 star monolith break")

	var th_board := Ch2Dir.make_ch2_board("ch2_tianheng_summit", sess_hz.state, false, "balance") as WentianRules
	_check(th_board != null and th_board.sanctum_kind == "tianheng_summit", "ch2_tianheng_summit uses tianheng_summit sanctum_kind")
	if th_board != null:
		th_board.sanctum_active = true
		var th_lock := th_board.start_sanctum_round()
		_check("止戈" in str(th_lock.get("label", "")), "Xiao Zhige telegraphs 止戈 lock")
		var evs_th: Array[Dictionary] = []
		th_board.trigger_arena_mechanism(Vector2i(2, 1), 0, evs_th)
		th_board.trigger_arena_mechanism(Vector2i(3, 3), 0, evs_th)
		_check(evs_th.any(func(ev: Dictionary) -> bool: return "双柱齐破" in str(ev.get("form_label", ""))),
			"Twin summit pillars trigger 双柱齐破 combo")
	sess_hz.record_tianheng_summit_fact({"beat": 9, "kind": "guarded", "actor": "江砚秋", "target": "萧止戈"})
	var fl_th_post := {"_tianheng_summit_fact": sess_hz.tianheng_summit_review_fact()}
	var th_post_sc := JourneyDir.get_story_scene("story_tianheng_summit_post", fl_th_post)
	_check("第9拍" in str((th_post_sc["beats"] as Array)[-1]["text"]), "Ch7 summit post echoes beat 9 guarded clash")

	# 5. Ch8 Yanmen North Pass 3-route sluice wedges / fire wedges + post-battle memory
	var st_right := {"flags": {"rm_active": true}}
	var np_r := Ch3Dir.make_ch3_board(pack, "ch3_north_pass_finale", st_right, false, true) as WentianRules
	_check(np_r != null and np_r.sanctum_kind == "north_pass" and np_r.get_mechanism_cells().size() == 2,
		"North Pass righteous mounts 2 culvert reverse wedges")
	if np_r != null:
		np_r.sanctum_active = true
		var np_lock := np_r.start_sanctum_round()
		_check("破城" in str(np_lock.get("label", "")), "North Pass iron general telegraphs 破城 lock")
		var evs_np: Array[Dictionary] = []
		np_r.trigger_arena_mechanism(Vector2i(2, 1), 0, evs_np)
		np_r.trigger_arena_mechanism(Vector2i(3, 3), 0, evs_np)
		_check(evs_np.any(func(ev: Dictionary) -> bool: return "三楔尽退" in str(ev.get("form_label", ""))),
			"Righteous dual wedges trigger 三楔尽退·寒潮灌阵")

	var st_iron := {"flags": {"rm_active": true, "rm_h4_seal": true, "rm_c4_post": true, "rm_c5_swallow": true, "rm_dark_iron": true}, "stats": {}}
	var np_i := Ch3Dir.make_ch3_board(pack, "ch3_north_pass_finale", st_iron, false, true) as WentianRules
	_check(np_i != null and np_i.get_mechanism_cells().size() == 1 and not np_i.cover_available,
		"North Pass iron mounts 1 deadbolt wedge and keeps solo cover_available == false")

	var st_opera := {"flags": {"rm_active": true, "rm_h4_seal": true, "rm_c4_post": true, "rm_c5_swallow": true, "rm_dark_opera": true}, "stats": {}}
	var np_o := Ch3Dir.make_ch3_board(pack, "ch3_north_pass_finale", st_opera, false, true) as WentianRules
	_check(np_o != null and np_o.get_mechanism_cells().size() == 2 and int(np_o.gate.get("max_hp", 0)) == 3,
		"North Pass opera mounts 2 fire wedges and keeps gate.max_hp == 3")
	if np_o != null:
		var evs_op: Array[Dictionary] = []
		np_o.trigger_arena_mechanism(Vector2i(2, 1), 0, evs_op)
		np_o.trigger_arena_mechanism(Vector2i(3, 3), 0, evs_op)
		_check(evs_op.any(func(ev: Dictionary) -> bool: return "双桩连爆" in str(ev.get("form_label", ""))),
			"Opera dual wedges trigger 双桩连爆·火吞连营")

	sess_hz.record_north_pass_fact({"beat": 8, "kind": "stone_break", "actor": "江砚秋", "target": "铁兵统领"})
	var fl_np_post := fl.duplicate(true)
	fl_np_post["_north_pass_fact"] = sess_hz.north_pass_review_fact()
	var np_post_sc := JourneyDir.get_story_scene("story_ch3_north_pass_post", fl_np_post)
	_check("第8拍" in str((np_post_sc["beats"] as Array)[-1]["text"]), "Ch8 north pass post echoes beat 8 sluice wedge break")

	# 6. ShuVerdictGenerator sword_imprints (zero-hallucination empty + authentic epithet) + Gallery UI
	var v_empty := VerdictCls.generate({}, null, null)
	var imp_empty: Dictionary = v_empty.get("sword_imprints", {}) as Dictionary
	_check(not bool(imp_empty.get("has_imprints", true)) and (imp_empty.get("stamps", []) as Array).is_empty(),
		"Empty session produces zero hallucinated sword imprints")

	var v_full := VerdictCls.generate(sess_hz.state, sess_hz.persona_state, sess_hz.chronicle_ledger)
	var imp_full: Dictionary = v_full.get("sword_imprints", {}) as Dictionary
	_check(bool(imp_full.get("has_imprints", false)) and str(imp_full.get("style_title", "")) == "借物破局·机巧入剑",
		"Recorded stone_break duels classify style as 借物破局·机巧入剑 (got %s)" % str(imp_full.get("style_title", "")))
	_check((imp_full.get("stamps", []) as Array).size() == 4, "sword_imprints records exactly 4 duel witness stamps")
	_check("借物破局·机巧入剑" in str(v_full.get("verdict_poem", "")), "verdict_poem weaves authentic combat epithet")

	var gal := EndingGalleryCls.new()
	gal._verdict_legacy_path = "user://test_runs/r4_ngp_%d.json" % Time.get_ticks_usec()
	root.add_child(gal)
	gal.open_gallery(sess_hz, false, null, "verdict")
	await process_frame
	var found_imp_hdr := false
	for node: Node in gal.find_children("*", "Label", true, false):
		if "十二 · 此世剑印" in (node as Label).text:
			found_imp_hdr = true
			break
	_check(found_imp_hdr, "XiakeEndingGallery Verdict tab renders 十二 · 此世剑印 section")
	gal.queue_free()
	await process_frame

	print("CHAPTER1_R4_JIANGHU_CLIMAX: %d checks, %d failures" % [_checks, _failures])
	quit(0 if _failures == 0 else 1)
