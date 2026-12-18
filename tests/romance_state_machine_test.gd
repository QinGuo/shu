extends SceneTree
## Headless unit & regression test suite for ShuRomanceState, serialization,
## save backward-compatibility, and Chapter 7 Promise Camp state contracts.

const RomanceCls := preload("res://scripts/chapter1/shu_romance_state.gd")
const Chapter1SessionCls := preload("res://scripts/chapter1/chapter1_session.gd")
const SaveOverlayCls := preload("res://scripts/chapter1/chapter1_save_overlay.gd")
const PackLoaderCls := preload("res://addons/cultivation_mode/pack_loader.gd")
const CampStageCls := preload("res://scripts/chapter1/tianheng_promise_camp_stage.gd")
const JourneyDirCls := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const EndingGalCls := preload("res://scripts/chapter1/xiake_ending_gallery.gd")

var _failures := 0
var _checks := 0


func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_failures += 1
		push_error("FAIL: %s" % msg)
		print("FAIL: %s" % msg)


func _initialize() -> void:
	print("=== shu_romance_state headless regression suite ===")
	_test_simulator_t1_to_t10()
	_test_all_16_shadow_heart_combos()
	_test_origins_talents_and_presets()
	_test_json_and_flag_round_trip()
	_test_session_and_shu1_backward_compat()
	await _test_ch7_promise_camp_eve_and_ending_gallery()
	await _test_ch0_to_ch7_theatre_end_to_end()
	_test_e04bf3c_alignment_and_stance_separation()
	_check(_checks >= 135, "All assertion checks actually executed (count=%d)" % _checks)
	print("Romance unit tests finished: %d check(s), %d failure(s)." % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


func _eval(patch: Dictionary) -> Dictionary:
	return RomanceCls.new(patch).evaluate()


func _test_simulator_t1_to_t10() -> void:
	# T1: R7-B 听岚抢信带疤闭环
	var t1 := _eval({
		"l2_choice": "B",
		"l4_reply": "private",
		"l5_choice": "A",
		"patch_l": true,
		"promise_target": "L",
	})
	_check(
		int((t1["trust"] as Dictionary)["L"]) == 2
		and int((t1["affection"] as Dictionary)["L"]) == 2
		and str((t1["harm_post"] as Dictionary)["L"]) == "patched"
		and bool((t1["eligible"] as Dictionary)["L"])
		and str(t1["promise_target"]) == "L"
		and str((t1["ending"] as Dictionary)["badge"]) == "R7-B 补救相守",
		"T1: R7-B Tinglan patched closed loop"
	)

	# T2: R7-B 红缨封埠带疤闭环
	var t2 := _eval({
		"h2_choice": "A",
		"h4_choice": "seal",
		"h5_reply": "private",
		"patch_h": true,
		"promise_target": "H",
	})
	_check(
		int((t2["trust"] as Dictionary)["H"]) == 2
		and int((t2["affection"] as Dictionary)["H"]) == 2
		and str((t2["harm_post"] as Dictionary)["H"]) == "patched"
		and str(t2["spare_key_holder"]) == "Hongying"
		and bool((t2["eligible"] as Dictionary)["H"])
		and str(t2["promise_target"]) == "H",
		"T2: R7-B Hongying patched closed loop preserves spareKeyHolder=Hongying"
	)

	# T3: 前情：贴址 + 分担 (ledger 补救)
	var t3 := _eval({
		"c2_choice": "B",
		"c4_choice": "post",
		"c5_choice": "share",
		"patch_c": true,
		"promise_target": "C",
	})
	_check(
		str(t3["c_harm_cause"]) == "ledger"
		and str((t3["harm_post"] as Dictionary)["C"]) == "patched"
		and int((t3["trust"] as Dictionary)["C"]) == 2
		and int((t3["affection"] as Dictionary)["C"]) == 2
		and bool(t3["ch7_cut_by_yanqiu"])
		and "临安你不顾活人" in str(t3["l5_text"])
		and "贴址疏离版" in str(t3["ch5_end_text"])
		and "柳巷" in str((t3["ending"] as Dictionary)["body"]),
		"T3: Chuxi ledger post + share + Ch7 patch"
	)

	# T4: 前情：遮址 + 饮煞 (miasma 散煞+补坦白)
	var t4 := _eval({
		"c2_choice": "B",
		"c4_choice": "mask",
		"c5_choice": "swallow",
		"patch_c": true,
		"patch_c_confess": true,
		"promise_target": "C",
	})
	_check(
		str(t4["c_harm_cause"]) == "miasma"
		and str((t4["harm_post"] as Dictionary)["C"]) == "patched"
		and int((t4["trust"] as Dictionary)["C"]) == 2
		and int((t4["affection"] as Dictionary)["C"]) == 2
		and not ("贴上了长街" in str(t4["l5_text"]))
		and "剑才拔了一半" in str(t4["l5_text"])
		and "替你扶着靶子" in str((t4["ending"] as Dictionary)["body"]),
		"T4: Chuxi mask + miasma + confess patch without L5 cross-misattribution"
	)

	# T5: 前情：双错 (both 永久锁死)
	var t5 := _eval({
		"c2_choice": "B",
		"c4_choice": "post",
		"c5_choice": "swallow",
		"patch_c": true,
		"patch_c_confess": true,
		"promise_target": "C",
	})
	_check(
		str(t5["c_harm_cause"]) == "both"
		and str((t5["harm_post"] as Dictionary)["C"]) == "unhealed"
		and not bool((t5["eligible"] as Dictionary)["C"])
		and str(t5["promise_target"]) == "none"
		and not bool((t5["dark_high"] as Dictionary)["C"])
		and "临安你不顾活人" in str(t5["l5_text"]),
		"T5: Chuxi both errors permanently unhealable"
	)

	# T6: 前情：双善 (none 常规相守)
	var t6 := _eval({
		"c2_choice": "B",
		"c4_choice": "mask",
		"c5_choice": "share",
		"promise_target": "C",
	})
	_check(
		str(t6["c_harm_cause"]) == "none"
		and str((t6["harm_post"] as Dictionary)["C"]) == "none"
		and int((t6["trust"] as Dictionary)["C"]) == 3
		and int((t6["affection"] as Dictionary)["C"]) == 2
		and not ("临安" in str(t6["l5_text"]))
		and "遮址共担版" in str(t6["ch5_end_text"])
		and not bool(t6["ch7_cut_by_yanqiu"]),
		"T6: Chuxi clean route"
	)

	# T7: 单测：听岚 L2选A + L4公文 + L5尊重 (trust=2, aff=1, 不得定情)
	var t7 := _eval({
		"l2_choice": "A",
		"l4_reply": "official",
		"l5_choice": "B",
		"promise_target": "L",
	})
	_check(
		int((t7["trust"] as Dictionary)["L"]) == 2
		and int((t7["affection"] as Dictionary)["L"]) == 1
		and str((t7["harm_post"] as Dictionary)["L"]) == "none"
		and not bool((t7["eligible"] as Dictionary)["L"])
		and str(t7["promise_target"]) == "none",
		"T7: Tinglan trust=2, affection=1 still ineligible for promise"
	)

	# T8: 单测：楚汐 C2不回应 + 遮址 + 饮煞不坦白
	var t8 := _eval({
		"c2_choice": "A",
		"c4_choice": "mask",
		"c5_choice": "swallow",
		"patch_c": true,
		"patch_c_confess": false,
		"promise_target": "C",
	})
	_check(
		int((t8["trust"] as Dictionary)["C"]) == 1
		and int((t8["affection"] as Dictionary)["C"]) == 0
		and str((t8["harm_post"] as Dictionary)["C"]) == "patched"
		and not bool((t8["eligible"] as Dictionary)["C"])
		and str(t8["promise_target"]) == "none",
		"T8: Chuxi patched without C2 reply / confess stays ineligible"
	)

	# T9: 暗线 60 分 (0+4+5)：楚汐贴址却坦白恶念
	var t9 := _eval({
		"prologue_oath": "show_force",
		"h4_choice": "seal",
		"c4_choice": "post",
		"c5_choice": "share",
		"c2_choice": "B",
		"ch7_route": "opera",
		"promise_target": "C",
	})
	_check(
		int(t9["shadow_heart"]) == 60
		and str(t9["effective_route"]) == "opera"
		and str(t9["dark_route"]) == "opera"
		and bool((t9["dark_high"] as Dictionary)["C"])
		and str(t9["promise_target"]) == "none"
		and not ("婚" in str((t9["ending"] as Dictionary)["body"])),
		"T9: Shadow=60 (Ch0+Ch4+Ch5) unlocks opera with darkHigh.C=true and no promise"
	)

	# T10: 暗线 65 分 (0+5+6)：红缨未封埠进高情义
	var t10 := _eval({
		"prologue_oath": "show_force",
		"h2_choice": "A",
		"h4_choice": "release",
		"h5_reply": "private",
		"c4_choice": "post",
		"c5_choice": "swallow",
		"ch7_route": "iron",
	})
	_check(
		int(t10["shadow_heart"]) == 65
		and str(t10["effective_route"]) == "iron"
		and str(t10["dark_route"]) == "iron"
		and bool((t10["dark_high"] as Dictionary)["H"])
		and str(t10["spare_key_holder"]) == "Yanqiu"
		and "红发带" in str(t10["ch8_text"]),
		"T10: Shadow=65 (Ch0+Ch5+Ch6) iron route keeps Yanqiu spare key -> red ribbon dialogue"
	)


func _test_all_16_shadow_heart_combos() -> void:
	var unlocked_combos := 0
	var c_dark_high_combos := 0
	var count := 0
	for ch0_dark: bool in [false, true]:
		for ch4_dark: bool in [false, true]:
			for ch5_dark: bool in [false, true]:
				for ch6_dark: bool in [false, true]:
					count += 1
					var expected_shadow := (10 if ch0_dark else 0) + (25 if ch4_dark else 0) + (25 if ch5_dark else 0) + (30 if ch6_dark else 0)
					var input_iron := {
						"prologue_oath": "show_force" if ch0_dark else "protect_folk",
						"h4_choice": "seal" if ch4_dark else "release",
						"c4_choice": "post" if ch5_dark else "mask",
						"c5_choice": "swallow" if ch6_dark else "share",
						"c2_choice": "B",
						"ch7_route": "iron",
						"promise_target": "L",
					}
					var res_iron := _eval(input_iron)
					_check(int(res_iron["shadow_heart"]) == expected_shadow,
						"16-combo shadow exact total (%s)" % str([ch0_dark, ch4_dark, ch5_dark, ch6_dark]))
					var should_unlock := expected_shadow >= 60
					_check(bool(res_iron["dark_unlocked"]) == should_unlock,
						"16-combo dark_unlocked at %d" % expected_shadow)
					if should_unlock:
						unlocked_combos += 1
						_check(str(res_iron["effective_route"]) == "iron" and str(res_iron["promise_target"]) == "none",
							"Unlocked dark route blocks promise_target")
						if bool((res_iron["dark_high"] as Dictionary)["C"]):
							c_dark_high_combos += 1
							_check(ch0_dark and ch4_dark and ch5_dark and not ch6_dark and expected_shadow == 60,
								"Only 0+4+5=60 unlocks C high-affection on dark route")
						# Turning back to righteous is always allowed even when shadow >= 60
						var turn_back := input_iron.duplicate()
						turn_back["ch7_route"] = "righteous"
						var res_turn := _eval(turn_back)
						_check(str(res_turn["effective_route"]) == "righteous" and str(res_turn["dark_route"]) == "none" and bool((res_turn["eligible"] as Dictionary)["L"]),
							"Shadow >= 60 still allows turning back to righteous at Ch7")
					else:
						_check(str(res_iron["effective_route"]) == "righteous" and str(res_iron["dark_route"]) == "none",
							"Shadow < 60 clamps ch7_route='iron' back to righteous")
	_check(count == 16 and unlocked_combos == 5 and c_dark_high_combos == 1,
		"16 shadow combinations verified: exact 5 unlock dark (>=60) and exact 1 yields C darkHigh")


func _test_origins_talents_and_presets() -> void:
	var seen_talents := {}
	var seen_relics := {}
	for ori: String in ["tea", "escort", "scribe", "herb"]:
		for brk: String in ["block", "evade", "wit"]:
			var ev := _eval({"origin": ori, "breakout": brk})
			seen_talents[str(ev["talent_id"])] = true
			seen_relics[str(ev["relic"])] = true
	_check(seen_talents.size() == 6 and seen_relics.size() == 4,
		"12 origin x breakout pairs cover all 6 talents and 4 heirloom relics")

	# Ch7 pre-patch vs post-patch boundary check: patched H resets key to Hongying; dark_high ignores Ch7 patch
	var patch_before_dark := _eval({
		"prologue_oath": "show_force",
		"h4_choice": "seal",
		"c4_choice": "post",
		"patch_h": true,
		"ch7_route": "iron",
	})
	_check(not bool((patch_before_dark["dark_high"] as Dictionary)["H"]) and str((patch_before_dark["harm_post"] as Dictionary)["H"]) == "unhealed",
		"Dark route skips Ch7 patch and uses pre-patch harm_pre for dark_high")

	# Mutually exclusive solo paths: 1+ eligible but promise='none' -> ending_confidants_hearth; 0 eligible w/ harm -> ending_parted_solitude
	var r6 := _eval({"promise_target": "none"})
	_check(str((r6["ending"] as Dictionary)["id"]) == "ending_confidants_hearth",
		"All eligible + promise_target='none' yields ending_confidants_hearth")
	var parted := _eval({"l5_choice": "A", "patch_l": false, "promise_target": "H"})
	_check(str(parted["promise_target"]) == "H" and str((parted["harm_post"] as Dictionary)["L"]) == "unhealed",
		"Choosing unharmed partner H when L is unhealed keeps L unhealed")
	var all_harm_none := _eval({"l5_choice": "A", "h4_choice": "seal", "c5_choice": "swallow", "promise_target": "L"})
	_check(str(all_harm_none["promise_target"]) == "none" and str((all_harm_none["ending"] as Dictionary)["id"]) == "ending_parted_solitude",
		"All unhealed forces promise_target='none' and ending_parted_solitude")


func _test_json_and_flag_round_trip() -> void:
	var rs: Variant = RomanceCls.new({
		"origin": "scribe",
		"breakout": "wit",
		"prologue_oath": "show_force",
		"h2_choice": "B",
		"h4_choice": "seal",
		"c2_choice": "B",
		"c4_choice": "post",
		"c5_choice": "share",
		"ch7_route": "opera",
		"ch7_committed": true,
	})
	var json_str: String = rs.to_json_string()
	var rs2: Variant = RomanceCls.from_json_string(json_str)
	_check(rs2.to_dict() == rs.to_dict(), "to_json_string -> from_json_string preserves exact evaluated state")

	var bad_input: Variant = RomanceCls.from_dict({"origin": "pirate", "breakout": "fly", "trust": {"L": 99}, "promise_target": "Z"})
	_check(str(bad_input.get("origin")) == "tea" and str(bad_input.get("breakout")) == "block" and str(bad_input.get("promise_target")) == "none",
		"from_dict sanitizes invalid enum inputs gracefully")

	var fl := {}
	rs.write_to_flags(fl, true)
	var rs_from_fl: Variant = RomanceCls.from_flags(fl)
	_check(rs_from_fl.to_dict() == rs.to_dict(), "write_to_flags -> from_flags round-trips exact state in bools only")
	for fk: Variant in fl.keys():
		_check(fl[fk] is bool, "Encoded romance flag %s is strict bool" % str(fk))


func _test_session_and_shu1_backward_compat() -> void:
	var loader: Variant = PackLoaderCls.new()
	var loaded: Dictionary = loader.load_pack("res://games/shu_chapter1/game.json")
	_check(bool(loaded.get("ok", false)), "PackLoader loads shu_chapter1 cleanly with rm_* initial_flags")
	var pack: Dictionary = loaded.get("pack", {}) as Dictionary

	var s1: Variant = Chapter1SessionCls.new()
	var cfg1: Dictionary = s1.configure(pack)
	_check(bool(cfg1.get("ok", false)) and bool(s1.start_new().get("ok", false)),
		"Chapter1Session configures and starts new game cleanly")
	var ev_apply: Dictionary = s1.apply_romance_choices({
		"origin": "escort",
		"breakout": "block",
		"h2_choice": "A",
		"h4_choice": "seal",
		"h5_reply": "private",
		"patch_h": true,
		"promise_target": "H",
	}, true)
	_check(str(ev_apply["promise_target"]) == "H" and str((ev_apply["harm_post"] as Dictionary)["H"]) == "patched",
		"Chapter1Session.apply_romance_choices applies T2 state cleanly")

	# Session snapshot -> restore round-trip
	var snap: Dictionary = s1.snapshot()
	var s2: Variant = Chapter1SessionCls.new()
	s2.configure(pack)
	var res2: Dictionary = s2.restore(snap)
	_check(bool(res2.get("ok", false)), "Chapter1Session.restore accepts snapshot with rm_* flags")
	var ev2: Dictionary = s2.evaluate_romance()
	_check(
		str((ev2["choices"] as Dictionary)["origin"]) == "escort"
		and str(ev2["promise_target"]) == "H"
		and bool(ev2["ch7_committed"])
		and str((ev2["ending"] as Dictionary)["id"]) == "ending_hongying_blade",
		"Restored session preserves exact Chapter 7 romance promise & origin"
	)

	# SHU1 encode / decode round-trip
	var code: String = SaveOverlayCls.encode_save_code(snap)
	var dec: Dictionary = SaveOverlayCls.decode_save_code(code, pack)
	_check(bool(dec.get("ok", false)), "SaveOverlay encodes & decodes SHU1 bundle with romance flags")
	var s_dec: Variant = Chapter1SessionCls.new()
	s_dec.configure(pack)
	var res_dec: Dictionary = s_dec.restore(dec.get("snapshot", {}) as Dictionary)
	var rs_dec: Variant = s_dec.get_romance_state()
	_check(bool(res_dec.get("ok", false)) and str(rs_dec.get("promise_target")) == "H",
		"SHU1 decoded snapshot restores exact Chapter 7 romance promise")

	# Backward compatibility: legacy snapshot without rm_* flags + non-bool sword_heart_stance + talent_wuxue
	var legacy_snap := (s1.snapshot() as Dictionary).duplicate(true)
	var leg_flags: Dictionary = legacy_snap.get("flags", {}) as Dictionary
	for k: String in RomanceCls.ALL_ROMANCE_FLAG_KEYS:
		leg_flags.erase(k)
	leg_flags["talent_wuxue"] = true
	leg_flags["jianxin_choice_blade"] = true
	leg_flags["sword_heart_stance"] = "break_hypocrisy"
	var s_leg: Variant = Chapter1SessionCls.new()
	s_leg.configure(pack)
	var res_leg: Dictionary = s_leg.restore(legacy_snap)
	_check(bool(res_leg.get("ok", false)), "Legacy snapshot without rm_* flags & with string sword_heart_stance restores cleanly")
	var rs_leg: Variant = s_leg.get_romance_state()
	_check(
		str(rs_leg.get("origin")) == "scribe"
		and str(rs_leg.get("breakout")) == "wit"
		and str(rs_leg.get("prologue_oath")) == "break_hypocrisy"
		and not (s_leg.state.get("flags", {}) as Dictionary).has("sword_heart_stance"),
		"Legacy restore infers origin/breakout/oath and cleans non-bool sword_heart_stance"
	)


func _test_ch7_promise_camp_eve_and_ending_gallery() -> void:
	# 1. 【群芳·雪夜三约】has zero romance gate and dynamically shows cool boundary lines on unhealed harm
	var bad_flags := {}
	var bad_rs: Variant = RomanceCls.new({
		"l2_choice": "A",
		"h2_choice": "B",
		"h4_choice": "seal",
		"c2_choice": "A",
		"c4_choice": "post",
		"c5_choice": "swallow",
	})
	bad_rs.write_to_flags(bad_flags, true)
	var eve_scene: Dictionary = JourneyDirCls.get_story_scene("story_ch7_three_heroines_eve", bad_flags)
	var eve_beats: Array = eve_scene.get("beats", []) as Array
	_check(
		not eve_scene.is_empty()
		and eve_beats.size() >= 6
		and "封埠" in str((eve_beats[eve_beats.size() - 1] as Dictionary).get("text", "")),
		"Ch7 Three Heroines Eve runs with zero romance gate & appends unhealed cool boundary beat"
	)

	# 2. Ch7 post resolution choices show dark fork only when shadow >= 60
	var low_flags := {}
	RomanceCls.new({"h4_choice": "seal"}).write_to_flags(low_flags, true)
	var low_res: Dictionary = JourneyDirCls.get_story_scene("story_ch7_post_resolution", low_flags)
	_check((low_res.get("choices", []) as Array).size() == 2,
		"Shadow < 60 offers patch/righteous choices with NO dark forks")

	var hi_flags := {}
	RomanceCls.new({"prologue_oath": "show_force", "h4_choice": "seal", "c4_choice": "post"}).write_to_flags(hi_flags, true)
	var hi_res: Dictionary = JourneyDirCls.get_story_scene("story_ch7_post_resolution", hi_flags)
	_check((hi_res.get("choices", []) as Array).size() == 4,
		"Shadow >= 60 exposes righteous + patch + iron + opera fork choices")

	# 3. Interactive Chapter 7 Snow-Step Camp Slice (3 corners, 30s countdown, walk, handover, double-lock block)
	var stage: Control = CampStageCls.new()
	root.add_child(stage)
	await process_frame

	var captured := []
	stage.connect("promise_completed", func(res: Dictionary) -> void:
		captured.append(res)
	)

	# 3a: Patched Tinglan + Escort heirloom ("粗布缠手护腕")
	stage.call("present", {
		"origin": "escort",
		"l2_choice": "B",
		"l4_reply": "private",
		"l5_choice": "A",
		"patch_l": true,
	}, false)
	stage.call("step_simulation", 1.5)
	var snap_a: Dictionary = stage.call("get_camp_snapshot") as Dictionary
	_check(absf(float(snap_a["time_left"]) - 28.5) < 0.15,
		"30s camp countdown ticks down cleanly during exploration")

	stage.call("open_corner_dialogue", "L")
	var snap_dlg: Dictionary = stage.call("get_camp_snapshot") as Dictionary
	stage.call("step_simulation", 2.0) # timer pauses while dialog open
	var snap_paused: Dictionary = stage.call("get_camp_snapshot") as Dictionary
	_check(
		absf(float(snap_paused["time_left"]) - float(snap_dlg["time_left"])) < 0.05
		and bool(snap_dlg["accept_visible"])
		and "粗布缠手护腕" in str(stage.get("_dialog_accept_btn").text),
		"Opening corner L pauses timer, displays escort relic & enables patched handover"
	)

	stage.call("confirm_handover", "L")
	_check(bool((stage.call("get_camp_snapshot") as Dictionary)["epilogue_open"]),
		"Handover opens peaceful departure epilogue without jealousy")
	stage.call("finish_and_emit")
	_check(captured.size() == 1 and str((captured[0] as Dictionary)["promise_target"]) == "L",
		"Promise camp emits promise_target='L' cleanly")

	# 3b: Chuxi double-error ('both') blocks handover button in Corner C, and 30s timeout resolves 'none'
	captured.clear()
	stage.call("present", {
		"origin": "scribe",
		"c2_choice": "B",
		"c4_choice": "post",
		"c5_choice": "swallow",
		"patch_c": true,
		"patch_c_confess": true,
	}, false)
	stage.call("open_corner_dialogue", "C")
	var snap_c: Dictionary = stage.call("get_camp_snapshot") as Dictionary
	_check(
		not bool(snap_c["accept_visible"])
		and str((snap_c["harm_post"] as Dictionary)["C"]) == "unhealed",
		"Chuxi both-lock hides handover option in South Eaves corner"
	)
	stage.call("_close_corner_dialogue")
	stage.call("step_simulation", 31.0)
	_check(bool((stage.call("get_camp_snapshot") as Dictionary)["epilogue_open"]) and str((stage.call("get_camp_snapshot") as Dictionary)["promise_target"]) == "none",
		"30s timeout defaults safely to promise_target='none' solo departure")
	stage.call("finish_and_emit")
	_check(captured.size() == 1 and str((captured[0] as Dictionary)["promise_target"]) == "none",
		"Timeout departure emits promise_target='none'")

	stage.queue_free()
	await process_frame

	# 4. EndingGallery mutual exclusion + dark route single scroll lock
	var f_promise_h := {}
	RomanceCls.new({
		"h2_choice": "A", "h4_choice": "seal", "h5_reply": "private",
		"patch_h": true, "promise_target": "H", "ch7_committed": true,
	}).write_to_flags(f_promise_h, true)
	f_promise_h["heroine_chuxi_4_done"] = true
	f_promise_h["heroine_hongying_4_done"] = true
	f_promise_h["sq_tinglan_3_done"] = true
	var ev_h: Dictionary = EndingGalCls.evaluate_endings({"flags": f_promise_h, "stats": {"affinity_chuxi": 90, "affinity_hongying": 90, "affinity_tinglan": 90}}, false)
	var unlocked_h := {}
	for er: Variant in (ev_h.get("endings", []) as Array):
		var d: Dictionary = er as Dictionary
		if bool(d.get("unlocked", false)):
			unlocked_h[str(d["id"])] = str(d.get("title", ""))
	_check(
		unlocked_h.has("ending_hongying_blade")
		and "带疤" in str(unlocked_h["ending_hongying_blade"])
		and not unlocked_h.has("ending_chuxi_umbrella")
		and not unlocked_h.has("ending_tinglan_bond")
		and str((ev_h.get("primary", {}) as Dictionary).get("id", "")) == "ending_hongying_blade",
		"EndingGallery enforces partner mutual exclusion and displays patched R7-B title"
	)

	var f_opera := {}
	RomanceCls.new({
		"prologue_oath": "show_force", "h4_choice": "seal", "c4_choice": "post",
		"c5_choice": "share", "ch7_route": "opera", "ch7_committed": true,
	}).write_to_flags(f_opera, true)
	f_opera["ch3_north_pass_won"] = true
	f_opera["ch2_tianheng_summit_won"] = true
	f_opera["heroine_chuxi_4_done"] = true
	var ev_op: Dictionary = EndingGalCls.evaluate_endings({"flags": f_opera, "stats": {"affinity_chuxi": 90}}, false)
	var unlocked_op := {}
	for er2: Variant in (ev_op.get("endings", []) as Array):
		var d2: Dictionary = er2 as Dictionary
		if bool(d2.get("unlocked", false)):
			unlocked_op[str(d2["id"])] = true
	_check(
		unlocked_op.has("ending_dark_crimson_opera")
		and not unlocked_op.has("ending_north_pass_guardians")
		and not unlocked_op.has("ending_chuxi_umbrella")
		and str((ev_op.get("primary", {}) as Dictionary).get("id", "")) == "ending_dark_crimson_opera",
		"EndingGallery dark opera locks out righteous & partner scrolls"
	)

	var f_hearth := {}
	RomanceCls.new({"promise_target": "none", "ch7_committed": true}).write_to_flags(f_hearth, true)
	var ev_hearth: Dictionary = EndingGalCls.evaluate_endings({"flags": f_hearth, "stats": {}}, false)
	var unlocked_hearth := {}
	for er3: Variant in (ev_hearth.get("endings", []) as Array):
		if bool((er3 as Dictionary).get("unlocked", false)):
			unlocked_hearth[str((er3 as Dictionary)["id"])] = true
	_check(
		unlocked_hearth.has("ending_confidants_hearth")
		and not unlocked_hearth.has("ending_tinglan_bond")
		and not unlocked_hearth.has("ending_parted_solitude"),
		"EndingGallery unlocks ending_confidants_hearth on R6 solo choice"
	)


func _test_ch0_to_ch7_theatre_end_to_end() -> void:
	var loader: Variant = PackLoaderCls.new()
	var pack: Dictionary = (loader.load_pack("res://games/shu_chapter1/game.json") as Dictionary).get("pack", {}) as Dictionary

	# Path 1: Ch0 -> Ch6 -> Ch7 R7-B Tinglan Patched driven purely via JourneyDirector choices
	var s1: Variant = Chapter1SessionCls.new()
	s1.configure(pack)
	s1.start_new()
	var st1: Dictionary = s1.state
	var path1_steps: Array[Array] = [
		["story_shushan_initiation", 0], # escort + block + protect_folk
		["story_shushan_after_courtyard", 0], # L2=B
		["story_ch2_chengdu_pre", 0], # H4=release
		["story_ch2_chengdu_post", 0], # H2=A, L4=private
		["story_ch2_hangzhou_pre", 0], # C2=B, H5=private
		["story_ch2_hangzhou_post", 0], # C4=mask
		["story_ch2_altar_pre", 0], # C5=share
		["story_ch2_altar_post", 1], # L5=A (unhealed)
		["story_ch7_three_heroines_eve", 0],
		["story_ch7_post_resolution", 0], # Righteous patch all repairable harms
	]
	for pair: Array in path1_steps:
		var r: Dictionary = JourneyDirCls.apply_story_choice(str(pair[0]), int(pair[1]), st1)
		_check(bool(r.get("ok", false)), "Path1 applies %s choice %d cleanly" % [str(pair[0]), int(pair[1])])

	var stage: Control = CampStageCls.new()
	root.add_child(stage)
	await process_frame
	var camp_out: Array = []
	stage.connect("promise_completed", func(res: Dictionary) -> void: camp_out.append(res))
	stage.call("present", st1.get("flags", {}) as Dictionary, false)
	stage.call("open_corner_dialogue", "L")
	stage.call("confirm_handover", "L")
	stage.call("finish_and_emit")
	stage.queue_free()
	await process_frame

	_check(camp_out.size() == 1, "Path1 camp emitted promise_completed")
	var ev_p1: Dictionary = s1.apply_romance_choices(camp_out[0] as Dictionary, true)
	_check(
		str((ev_p1.get("choices", {}) as Dictionary).get("origin", "")) == "escort"
		and str((ev_p1.get("harm_post", {}) as Dictionary).get("L", "")) == "patched"
		and str(ev_p1.get("promise_target", "")) == "L",
		"Path1 Ch0-Ch7 Theatre + Camp settles escort + patched Tinglan promise"
	)

	var gal_p1: Dictionary = EndingGalCls.evaluate_endings(st1, false)
	var unlocked_p1 := {}
	for er: Variant in (gal_p1.get("endings", []) as Array):
		var d: Dictionary = er as Dictionary
		if bool(d.get("unlocked", false)):
			unlocked_p1[str(d["id"])] = str(d.get("title", ""))
	_check(
		unlocked_p1.has("ending_tinglan_bond")
		and "带疤" in str(unlocked_p1["ending_tinglan_bond"])
		and not unlocked_p1.has("ending_hongying_blade")
		and not unlocked_p1.has("ending_chuxi_umbrella")
		and not unlocked_p1.has("ending_dark_iron_tyrant")
		and not unlocked_p1.has("ending_dark_crimson_opera"),
		"Path1 EndingGallery unlocks patched Tinglan and blocks H/C/Dark endings"
	)
	var s1_copy: Variant = Chapter1SessionCls.new()
	s1_copy.configure(pack)
	_check(bool((s1_copy.restore(s1.snapshot()) as Dictionary).get("ok", false)),
		"Path1 full session snapshot restores cleanly with zero non-bool flags")

	# Path 2: Ch0 -> Ch6 -> Ch7 Shadow=60 Dark Opera with darkHigh.C == true
	var s2: Variant = Chapter1SessionCls.new()
	s2.configure(pack)
	s2.start_new()
	var st2: Dictionary = s2.state
	var path2_pre_altar: Array[Array] = [
		["story_shushan_initiation", 3], # herb + evade + show_force (+10)
		["story_shushan_after_courtyard", 0], # L2=B
		["story_ch2_chengdu_pre", 1], # H4=seal (+25)
		["story_ch2_chengdu_post", 0], # H2=A, L4=private
		["story_ch2_hangzhou_pre", 0], # C2=B, H5=private
		["story_ch2_hangzhou_post", 1], # C4=post (+25 -> total 60)
		["story_ch2_altar_pre", 0], # C5=share (c_confessed_dark_thought = true)
	]
	for pair2: Array in path2_pre_altar:
		var r2: Dictionary = JourneyDirCls.apply_story_choice(str(pair2[0]), int(pair2[1]), st2)
		_check(bool(r2.get("ok", false)), "Path2 applies %s choice %d cleanly" % [str(pair2[0]), int(pair2[1])])

	var l5_scene: Dictionary = JourneyDirCls.get_story_scene("story_ch2_altar_post", st2.get("flags", {}) as Dictionary)
	var l5_beats: Array = l5_scene.get("beats", []) as Array
	var l5_last_txt := str((l5_beats[l5_beats.size() - 1] as Dictionary).get("text", ""))
	_check(
		"封了祝掌柜的码头" in l5_last_txt and "临安你不顾活人" in l5_last_txt,
		"Path2 story_ch2_altar_post appends accurate dynamic L5 questioning for H4+C4"
	)

	JourneyDirCls.apply_story_choice("story_ch2_altar_post", 0, st2) # L5=B
	JourneyDirCls.apply_story_choice("story_ch7_three_heroines_eve", 0, st2)
	var fork_scene: Dictionary = JourneyDirCls.get_story_scene("story_ch7_post_resolution", st2.get("flags", {}) as Dictionary)
	_check((fork_scene.get("choices", []) as Array).size() == 4,
		"Path2 shadow=60 exposes 4 choices (patch, turn-back, iron, opera)")
	JourneyDirCls.apply_story_choice("story_ch7_post_resolution", 3, st2) # opera

	var ev_p2: Dictionary = s2.evaluate_romance()
	_check(
		int(ev_p2.get("shadow_heart", 0)) == 60
		and str(ev_p2.get("effective_route", "")) == "opera"
		and bool((ev_p2.get("dark_high", {}) as Dictionary).get("C", false))
		and str(ev_p2.get("promise_target", "")) == "none",
		"Path2 Ch0-Ch7 yields shadow=60, effective_route=opera, dark_high.C=true, promise=none"
	)

	var gal_p2: Dictionary = EndingGalCls.evaluate_endings(st2, false)
	var unlocked_p2 := {}
	for er2: Variant in (gal_p2.get("endings", []) as Array):
		var d2: Dictionary = er2 as Dictionary
		if bool(d2.get("unlocked", false)):
			unlocked_p2[str(d2["id"])] = true
	_check(
		str((gal_p2.get("primary", {}) as Dictionary).get("id", "")) == "ending_dark_crimson_opera"
		and unlocked_p2.has("ending_dark_crimson_opera")
		and not unlocked_p2.has("ending_tinglan_bond")
		and not unlocked_p2.has("ending_hongying_blade")
		and not unlocked_p2.has("ending_chuxi_umbrella")
		and not unlocked_p2.has("ending_dark_iron_tyrant"),
		"Path2 EndingGallery locks ending_dark_crimson_opera as primary and blocks righteous scrolls"
	)
	var s2_copy: Variant = Chapter1SessionCls.new()
	s2_copy.configure(pack)
	_check(bool((s2_copy.restore(s2.snapshot()) as Dictionary).get("ok", false)),
		"Path2 full session snapshot restores cleanly with zero non-bool flags")


func _test_e04bf3c_alignment_and_stance_separation() -> void:
	# 1. prologue_oath (Ch0) and sword_heart_stance (Ch7) stay independent across flags & SHU1 round-trip
	var loader: Variant = PackLoaderCls.new()
	var loaded: Dictionary = loader.load_pack("res://games/shu_chapter1/game.json")
	var pack: Dictionary = loaded.get("pack", {}) as Dictionary
	var rs_sep: Variant = RomanceCls.new({
		"prologue_oath": "protect_folk",
		"sword_heart_stance": "break_hypocrisy",
		"ch7_route": "righteous",
	})
	var ev_sep: Dictionary = rs_sep.evaluate()
	_check(
		str(ev_sep.get("sword_heart_stance", "")) == "break_hypocrisy"
		and not bool(ev_sep.get("oath_matches_stance", true)),
		"e04bf3c: RomanceState keeps Ch0 oath and Ch7 sword_heart_stance separate"
	)

	var sep_flags := {}
	rs_sep.write_to_flags(sep_flags, true)
	var rs_from: Variant = RomanceCls.from_flags(sep_flags)
	_check(
		str(rs_from.get("prologue_oath")) == "protect_folk"
		and str(rs_from.get("sword_heart_stance")) == "break_hypocrisy",
		"e04bf3c: from_flags restores protect_folk oath alongside break_hypocrisy Ch7 stance"
	)

	var sess: Variant = Chapter1SessionCls.new()
	sess.configure(pack)
	var sess_flags: Dictionary = sess.state.get("flags", {}) as Dictionary
	rs_sep.write_to_flags(sess_flags, true)
	var code: String = SaveOverlayCls.encode_save_code(sess.snapshot())
	var dec: Dictionary = SaveOverlayCls.decode_save_code(code, pack)
	_check(bool(dec.get("ok", false)), "e04bf3c: SHU1 encode/decode succeeds with stance flags")
	var sess2: Variant = Chapter1SessionCls.new()
	sess2.configure(pack)
	sess2.restore(dec.get("snapshot", {}) as Dictionary)
	var rs2: Variant = sess2.get_romance_state()
	_check(
		str(rs2.get("prologue_oath")) == "protect_folk"
		and str(rs2.get("sword_heart_stance")) == "break_hypocrisy",
		"e04bf3c: SHU1 snapshot preserves Ch0 oath and Ch7 stance separately"
	)

	# 2. story_tianheng_summit_pre choice writes jianxin_choice_* without overwriting rm_oath_*
	var st_dir: Dictionary = {"stats": {}, "flags": {"rm_active": true, "rm_oath_force": false}}
	JourneyDirCls.apply_story_choice("story_tianheng_summit_pre", 1, st_dir) # break_hypocrisy
	var d_flags: Dictionary = st_dir.get("flags", {}) as Dictionary
	var rs_dir: Variant = RomanceCls.from_flags(d_flags)
	_check(
		bool(d_flags.get("jianxin_choice_blade", false))
		and not bool(d_flags.get("rm_oath_hypocrisy", false))
		and str(rs_dir.get("prologue_oath")) == "protect_folk"
		and str(rs_dir.get("sword_heart_stance")) == "break_hypocrisy",
		"e04bf3c: Ch7 story_tianheng_summit_pre stance does not mutate Ch0 rm_oath_*"
	)

	# 3. Dark route B (opera) Tinglan 《移人》 uses 蜀山掌门正印 and not 青松木牌
	var ev_op := _eval({
		"prologue_oath": "show_force",
		"h4_choice": "seal",
		"c4_choice": "post",
		"c5_choice": "share",
		"ch7_route": "opera",
	})
	var ch8_op := str(ev_op.get("ch8_text", ""))
	_check(
		"掌门正印" in ch8_op and not ("青松木牌" in ch8_op),
		"e04bf3c: Dark route opera 《移人》 uses Shushan master seal rather than pine token"
	)

	# 4. Mixed unhealed/patched epilogue preserves unhealed other heroine distance note
	var ev_mix := _eval({
		"h2_choice": "A",
		"h4_choice": "seal",
		"h5_reply": "private",
		"patch_h": true,
		"c4_choice": "post",
		"ch7_route": "righteous",
		"promise_target": "H",
	})
	var mix_others := str((ev_mix.get("ending", {}) as Dictionary).get("others", ""))
	_check(
		str(ev_mix.get("promise_target", "")) == "H"
		and str((ev_mix.get("harm_post", {}) as Dictionary).get("C", "")) == "unhealed"
		and "林楚汐因伤未愈保持十步外敬礼距离" in mix_others,
		"e04bf3c: Mixed harm ending preserves unhealed distance note for non-promised heroine"
	)
