extends SceneTree

const PackLoader := preload("res://addons/cultivation_mode/pack_loader.gd")
const SessionCls := preload("res://scripts/chapter1/chapter1_session.gd")
const JourneyDir := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const Ch2Dir := preload("res://scripts/chapter1/chapter2_director.gd")
const BuildSys := preload("res://scripts/chapter1/chapter1_build_system.gd")
const WentianRules := preload("res://scripts/chapter1/wentian_boss_rules.gd")
const TacticsCtrl := preload("res://scripts/chapter1/hd2d_manual_tactics_controller.gd")
const TowerDir := preload("res://scripts/chapter1/sword_tower_director.gd")
const ChapterLoader := preload("res://scripts/chapter1/shu_chapter_loader.gd")

const PREV_R2_FINGERPRINT := "e85f54c6b7e8d36127547147ac06b309315141e64533fda6b14f40fbf8dc252e"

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
	print("=== Round 3 Chengdu Lu Chenzhou & Ch4 Flow Verification ===")
	ChapterLoader.clear_cache()

	var loader := PackLoader.new()
	var loaded: Dictionary = loader.load_pack("res://games/shu_chapter1/game.json")
	_check(bool(loaded.get("ok", false)), "Loads shu_chapter1 pack cleanly")
	if not bool(loaded.get("ok", false)):
		quit(1)
		return
	var pack: Dictionary = loaded.get("pack", {}) as Dictionary

	# 1. Round 2 checkpoint fingerprint migration via real SaveStore envelope
	var prev_list: Array = ((pack.get("previous_checkpoints", {}) as Dictionary).get("1.0.0", []) as Array)
	_check(PREV_R2_FINGERPRINT in prev_list, "previous_checkpoints[1.0.0] retains Round 2 fingerprint")
	var sess_mig := SessionCls.new()
	_check(bool(sess_mig.configure(pack).get("ok", false)), "Configures Chapter1Session")
	var SaveStoreCls := preload("res://addons/cultivation_mode/save_store.gd")
	var store_mig := SaveStoreCls.new()
	store_mig.base_dir = "user://test_runs/r3_mig_%d" % Time.get_ticks_usec()
	_check(bool(store_mig.save_session(sess_mig).get("ok", false)), "Saves initial checkpoint via SaveStore")
	var chk_path := store_mig._slot_path(pack, 0)
	var env: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(chk_path)) as Dictionary
	var pld: Dictionary = JSON.parse_string(str(env["payload_json"])) as Dictionary
	pld["content_fingerprint"] = PREV_R2_FINGERPRINT
	env["payload_json"] = JSON.stringify(pld)
	env["checksum"] = str(env["payload_json"]).sha256_text()
	var fw := FileAccess.open(chk_path, FileAccess.WRITE)
	fw.store_string(JSON.stringify(env))
	fw.close()
	var sess_load := SessionCls.new()
	sess_load.configure(pack)
	var mig_res: Dictionary = store_mig.load_session(sess_load)
	_check(bool(mig_res.get("ok", false)), "Round 2 fingerprint migrates cleanly through SaveStore into Round 3 pack")

	# 2. 10-chapter Ch4 two-stage split, resume pointer, and idempotency
	var sess_ch4 := SessionCls.new()
	sess_ch4.configure(pack)
	var fl: Dictionary = sess_ch4.state["flags"] as Dictionary
	fl["journey_mode"] = true
	fl["ch0_completed"] = true
	fl["campaign_ten_chapter"] = true
	fl["journey_initiated"] = true
	fl["courtyard_human_won"] = true
	fl["ch2_workshop_resolved"] = true
	fl["wentian_boss_won"] = true
	fl["journey_departed_shushan"] = true
	fl["ch3_fengliu_knife_found"] = true
	fl["journey_chengdu_arrived"] = true
	fl["chengdu_visited"] = true
	fl["journey_in_chengdu"] = true
	fl["chengdu_escort_won"] = true

	_check(JourneyDir.pending_chengdu_pre_duel_scene(fl) == "story_ch4_m4_bridge",
		"10-ch post-escort starts at story_ch4_m4_bridge")
	var r_br := JourneyDir.apply_story_choice("story_ch4_m4_bridge", 0, sess_ch4.state, sess_ch4.persona_state, sess_ch4.chronicle_ledger)
	_check(bool(r_br.get("ok", false)) and str(r_br.get("next_action", "")) == "story_ch4_h2_nine_lamps",
		"story_ch4_m4_bridge advances to story_ch4_h2_nine_lamps")
	var aff_before_dup := int((sess_ch4.state["stats"] as Dictionary).get("affinity_hongying", 0))
	var r_br_dup := JourneyDir.apply_story_choice("story_ch4_m4_bridge", 0, sess_ch4.state, sess_ch4.persona_state, sess_ch4.chronicle_ledger)
	_check(not bool(r_br_dup.get("ok", false)) and int((sess_ch4.state["stats"] as Dictionary).get("affinity_hongying", 0)) == aff_before_dup,
		"story_ch4_m4_bridge blocks duplicate reward farming in journey_mode")

	_check(JourneyDir.pending_chengdu_pre_duel_scene(fl) == "story_ch4_h2_nine_lamps",
		"Mid-chain refresh after bridge resumes at story_ch4_h2_nine_lamps")
	var r_lamp := JourneyDir.apply_story_choice("story_ch4_h2_nine_lamps", 0, sess_ch4.state, sess_ch4.persona_state, sess_ch4.chronicle_ledger)
	_check(bool(r_lamp.get("ok", false)) and str(r_lamp.get("next_action", "")) == "story_ch4_h1_h4_decision",
		"story_ch4_h2_nine_lamps advances to story_ch4_h1_h4_decision")

	var r_port := JourneyDir.apply_story_choice("story_ch4_h1_h4_decision", 0, sess_ch4.state, sess_ch4.persona_state, sess_ch4.chronicle_ledger)
	_check(bool(r_port.get("ok", false)) and str(r_port.get("next_action", "")) == "",
		"Stage 1 port decision returns to Chengdu city scroll (empty next_action)")
	var st_mid := JourneyDir.compute_status(sess_ch4.state)
	var cd_ban_mid := st_mid.get("chengdu_banner", {}) as Dictionary
	_check(str(cd_ban_mid.get("next_id", "")) == "_journey_ch2_chengdu" and "陆沉舟" in str(cd_ban_mid.get("next_label", "")) and "夜市巡诊" in str(cd_ban_mid.get("next_label", "")),
		"Stage 1->2 banner keeps _journey_ch2_chengdu & includes 陆沉舟")

	_check(JourneyDir.pending_chengdu_pre_duel_scene(fl) == "story_ch4_q_xiaotang_clinic",
		"Stage 2 resumes at story_ch4_q_xiaotang_clinic")
	var r_cl := JourneyDir.apply_story_choice("story_ch4_q_xiaotang_clinic", 0, sess_ch4.state, sess_ch4.persona_state, sess_ch4.chronicle_ledger)
	_check(bool(r_cl.get("ok", false)) and str(r_cl.get("next_action", "")) == "story_ch4_lu_arena_prep",
		"story_ch4_q_xiaotang_clinic flows into story_ch4_lu_arena_prep")
	_check(JourneyDir.pending_chengdu_pre_duel_scene(fl) == "story_ch4_lu_arena_prep",
		"Pending scene after clinic is story_ch4_lu_arena_prep")

	# Dynamic prep choices: city boon + Hongying ally option
	fl["bashu_view_wuhou_shrine_won"] = true
	var prep_sc := JourneyDir.get_story_scene("story_ch4_lu_arena_prep", fl)
	var prep_choices: Array = prep_sc.get("choices", []) as Array
	_check(prep_choices.size() >= 4, "story_ch4_lu_arena_prep adds city boon and Hongying ally choices when unlocked (got %d)" % prep_choices.size())
	var r_prep := JourneyDir.apply_story_choice("story_ch4_lu_arena_prep", 2, sess_ch4.state, sess_ch4.persona_state, sess_ch4.chronicle_ledger)
	_check(bool(r_prep.get("ok", false)) and JourneyDir.active_chengdu_boon_from_flags(fl) == "city_cd",
		"Picking city boon sets active_chengdu_boon_from_flags == city_cd")

	# 3. 10-ch Chengdu auto-companion switch (tinglan -> xiaotang), respecting manual override
	var packed := load("res://scenes/chapter1.tscn") as PackedScene
	var v_comp := packed.instantiate()
	var tag := "r3_comp_%d" % Time.get_ticks_usec()
	v_comp.save_base_dir = "user://test_runs/" + tag
	v_comp.set("city_save_prefix", "user://test_runs/city_" + tag)
	v_comp.set("save_slots_dir", "user://test_runs/slots_" + tag)
	root.add_child(v_comp)
	await process_frame
	v_comp._session = sess_ch4
	v_comp._view_mode = "game"
	_check(BuildSys.active_companion_id(fl) == "tinglan", "Initial default companion before Chengdu arrival is tinglan")
	v_comp.call("_ensure_chengdu_journey_companion")
	_check(BuildSys.active_companion_id(fl) == "xiaotang" and bool(fl.get("ch4_companion_auto_set", false)),
		"10-ch Chengdu arrival auto-switches default tinglan to traveling xiaotang")
	BuildSys.select_companion(fl, sess_ch4.state, "hongying", false)
	v_comp.call("_ensure_chengdu_journey_companion")
	_check(BuildSys.active_companion_id(fl) == "hongying",
		"Manual companion choice hongying is preserved on subsequent Chengdu checks")
	v_comp.queue_free()
	await process_frame

	# 4. Lu Chenzhou Boss Mechanics (WentianBossRules + iron_lock + half-HP floor + 2-cell cleave + SwordTower unaffected)
	var b_lu := Ch2Dir.make_ch2_board("ch2_chengdu_arena", sess_ch4.snapshot(), false, "city_cd")
	_check(b_lu != null and b_lu is WentianRules, "ch2_chengdu_arena uses WentianBossRules")
	var w_lu := b_lu as WentianRules
	_check(w_lu.sanctum_kind == "chengdu_arena" and w_lu.sanctum_boss == 2,
		"Lu Chenzhou sanctum_kind=chengdu_arena, sanctum_boss=2")
	_check(w_lu.mechanisms.size() == 1 and str(w_lu.mechanisms[0].get("effect_kind", "")) == "iron_lock" and (w_lu.mechanisms[0].get("cell") as Vector2i) == Vector2i(2, 1),
		"ch2_chengdu_arena mounts 观台玄铁暗锁 at Vector2i(2, 1)")
	w_lu.sanctum_active = true
	var lock1 := w_lu.start_sanctum_round()
	_check(not lock1.is_empty() and str(lock1.get("label", "")) == "初刀·西川开山斩" and (lock1.get("cells", []) as Array).size() == 1,
		"Phase 1 Lu Chenzhou locks 1-cell 初刀·西川开山斩")
	var boss_u: Dictionary = w_lu.units[2]
	var max_hp_lu := int(boss_u["max_hp"])
	_check(w_lu.damage_capacity(boss_u) == max_hp_lu - max_hp_lu / 2,
		"Phase 1 damage_capacity protects Lu Chenzhou half-HP stance floor")
	# Trigger iron_lock mechanism
	w_lu.units[0]["hp"] = 10
	w_lu.units[0]["qi"] = 30
	var mech_evs: Array[Dictionary] = []
	var triggered := w_lu.trigger_arena_mechanism(Vector2i(2, 1), 0, mech_evs)
	_check(triggered and not mech_evs.is_empty() and str(mech_evs[0].get("wentian", "")) == "stone_break",
		"Triggering iron_lock breaks active lock with stone_break event")
	_check(int(w_lu.units[0]["hp"]) == 13 and int(w_lu.units[0]["qi"]) == 45 and w_lu.sanctum_lock.is_empty(),
		"iron_lock heals +3 HP, grants +15 Qi, and clears sanctum_lock")
	# Trigger Phase 2 transition at 50% HP without unlocking Wentian sword art
	boss_u["hp"] = max_hp_lu / 2
	w_lu.on_manual_player_events([])
	_check(w_lu.boss_phase == 2 and not w_lu.wentian_unlocked and int(boss_u.get("sword_shield", 0)) == 2,
		"Lu Chenzhou enters Phase 2 (shield=2) without unlocking Wentian sword art")
	w_lu.tick = 10
	var lock2 := w_lu.start_sanctum_round()
	_check(str(lock2.get("label", "")) == "第三刀·断浪裂台斩" and (lock2.get("cells", []) as Array).size() >= 2,
		"Phase 2 Lu Chenzhou telegraphs 2-cell 第三刀·断浪裂台斩")
	# SwordTower encounters unaffected
	var raw_enc := Ch2Dir.load_encounters()
	_check(not ((raw_enc.get("ch2_chengdu_arena", {}) as Dictionary).has("mechanisms")),
		"Raw chapter2_encounters.json remains clean for SwordTowerDirector")

	# 5. KEY_ESCAPE cancels active skill before leaving battle, and requires 2nd press to leave active battle
	var mock_view := Control.new()
	mock_view.set_script(preload("res://scripts/formation_skirmish/formation_skirmish_view.gd"))
	mock_view.name = "Chapter2Battle"
	mock_view.set_meta("chengdu_arena_trial", true)
	root.add_child(mock_view)
	await process_frame
	var leave_btn := Button.new()
	leave_btn.name = "LeaveButton"
	mock_view.add_child(leave_btn)
	mock_view.set("_leave", leave_btn)
	mock_view.set("_running", true)
	var left_hits := [0]
	leave_btn.pressed.connect(func() -> void: left_hits[0] += 1)
	var ctrl: Node = TacticsCtrl.new()
	mock_view.add_child(ctrl)
	ctrl.set("_view", mock_view)
	ctrl.set("_battle", w_lu)
	ctrl.set("manual_mode", true)
	ctrl.set("_turn_phase", "player_input")
	ctrl.set("_active_hero", 0)
	var h_skills: Array = ctrl.call("_skills_for_hero", 0)
	var def_sid := str(h_skills[0].get("id", "basic_slash")) if not h_skills.is_empty() else "basic_slash"
	var alt_sid := str(h_skills[1].get("id", "songfeng_pierce")) if h_skills.size() > 1 else "songfeng_pierce"
	ctrl.set("_selected_skill_id", alt_sid)
	var esc_ev := InputEventKey.new()
	esc_ev.pressed = true
	esc_ev.keycode = KEY_ESCAPE
	ctrl.call("_unhandled_key_input", esc_ev)
	_check(str(ctrl.get("_selected_skill_id")) == def_sid and left_hits[0] == 0,
		"1st Esc during non-default skill selection resets to default skill without leaving battle")
	ctrl.call("_unhandled_key_input", esc_ev)
	_check(left_hits[0] == 0, "1st Esc at default skill prompts confirmation instead of instant leave")
	ctrl.call("_unhandled_key_input", esc_ev)
	_check(left_hits[0] == 1, "2nd Esc within 3s leaves active battle cleanly (hits=%d, last_ms=%s, running=%s)" % [left_hits[0], str(ctrl.get("_last_esc_leave_prompt_msec")), str(mock_view.get("_running"))])
	mock_view.queue_free()
	await process_frame

	# 6. Auto-pilot iron_lock awareness check (board at [1,2], lock at [2,1], hero hasn't moved)
	var b_ap := Ch2Dir.make_ch2_board("ch2_chengdu_arena", {}, true, "atk") as WentianRules
	b_ap.sanctum_active = true
	b_ap.units[2]["cell"] = Vector2i(5, 3) # Push Lu slightly out of melee so move+lock matters
	b_ap.units[3]["cell"] = Vector2i(5, 4)
	var lock_ap := b_ap.start_sanctum_round()
	_check(not lock_ap.is_empty(), "Auto-pilot test seeds Lu Chenzhou lock")
	var ctrl_ap: Node = TacticsCtrl.new()
	root.add_child(ctrl_ap)
	ctrl_ap.set("_battle", b_ap)
	ctrl_ap.set("_wentian", b_ap)
	ctrl_ap.set("manual_mode", true)
	ctrl_ap.set("_turn_phase", "player_input")
	ctrl_ap.set("_active_hero", 0)
	ctrl_ap.set("_hero_moved", false)
	ctrl_ap.set("_unit_qi", {0: 60, 1: 60})
	ctrl_ap.set("_unit_cd", {0: {}, 1: {}})
	var reach_ap: Array[Vector2i] = [Vector2i(2, 2), Vector2i(1, 1), Vector2i(0, 2)]
	ctrl_ap.set("_reachable_hexes", reach_ap)
	ctrl_ap.set("_enemy_locked_intents", {2: lock_ap})
	var mech_triggered_on_move := [false]
	b_ap.mechanism_triggered.connect(func(_c: Vector2i, _l: String) -> void: mech_triggered_on_move[0] = true)
	var ap_ran := bool(ctrl_ap.call("run_auto_pilot_turn_now"))
	_check(ap_ran and bool(mech_triggered_on_move[0]),
		"Auto-pilot prioritizes stepping adjacent to iron_lock when Lu Chenzhou locks heavy strike")
	ctrl_ap.queue_free()
	await process_frame

	# 7. Quick-equip 《断水斩浪刀》 + beat-reactive post-duel praise + home-letter flag
	fl["ch2_chengdu_won"] = true
	(sess_ch4.state["stats"] as Dictionary)["sword"] = 14
	fl["mentor_lesson_heard"] = true
	fl["courtyard_human_won"] = true
	fl["loadout_songfeng"] = true
	fl["loadout_huilan"] = true
	fl["loadout_tiaoyue"] = true
	fl["loadout_guiyuan"] = true
	fl["loadout_blade_wave"] = false
	var eq_res := BuildSys.quick_equip_martial_slot(fl, sess_ch4.state, "blade_wave", false)
	_check(bool(eq_res.get("ok", false)) and bool(fl.get("loadout_blade_wave", false)) and str(eq_res.get("swapped_out", "")) == "guiyuan_array",
		"quick_equip_martial_slot swaps 4th slot cleanly when Sword Box is full (got %s)" % JSON.stringify(eq_res))
	sess_ch4.record_chengdu_arena_fact({"kind": "stone_break", "beat": 7, "actor": "江砚秋", "target": "陆沉舟", "damage": 5})
	fl["_chengdu_arena_fact"] = sess_ch4.chengdu_arena_review_fact()
	var post_10 := JourneyDir.get_story_scene("story_ch4_m4_post_trial", fl)
	_check("第7拍" in str((post_10.get("beats", []) as Array)[0].get("text", "")),
		"10-ch post-duel dialogue quotes recorded beat number (第7拍)")
	var post_7 := JourneyDir.get_story_scene("story_ch2_chengdu_post", fl)
	_check("第7拍" in str((post_7.get("beats", []) as Array)[0].get("text", "")),
		"7-ch post-duel dialogue quotes recorded beat number (第7拍)")
	var r_post := JourneyDir.apply_story_choice("story_ch4_m4_post_trial", 0, sess_ch4.state, sess_ch4.persona_state, sess_ch4.chronicle_ledger)
	_check(bool(r_post.get("ok", false)) and bool(fl.get("journey_chengdu_cleared", false)) and bool(fl.get("ch4_shushan_home_letter_sent", false)),
		"10-ch post-duel Choice 0 sets journey_chengdu_cleared & ch4_shushan_home_letter_sent")

	print("Round 3 Chengdu Lu Arena tests finished: %d check(s), %d failure(s)." % [_checks, _failures])
	quit(1 if _failures > 0 else 0)
