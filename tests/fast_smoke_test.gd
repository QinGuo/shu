extends SceneTree

## Fast Modular Smoke Test Suite for Shu (< 30s headless target).
## Instantiates scenes/chapter1.tscn ONLY ONCE and covers:
##   1. Pack, Ch0/Ch1 JSON, Persona & SHU1: save round-trip
##   2. 4K plates/CGs/busts & 2x character sprite atlas invariants
##   3. 3D HD-2D tactical battle, 2x standees & 14-stage physical shadows
##   4. Century Park 2D roam, 2x animations & silhouette shadows
##   5. Tea Street 2D roam, Ye Zhixian 2x atlas & silhouette shadows
##   6. Chengdu/Hangzhou city actor 2x locomotion & projected shadows

const LoaderScript := preload("res://addons/cultivation_mode/partner_opening_pack_loader.gd")
const ChapterLoaderCls := preload("res://scripts/chapter1/shu_chapter_loader.gd")
const PersonaCls := preload("res://scripts/chapter1/shu_persona_state.gd")
const SessionCls := preload("res://scripts/chapter1/chapter1_session.gd")
const SaveOverlayCls := preload("res://scripts/chapter1/chapter1_save_overlay.gd")
const StandeeCls := preload("res://scripts/chapter1/hd2d_standee_fighter.gd")
const MotionCls := preload("res://scripts/chapter1/wuxia_character_motion.gd")
const ScenicCls := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")
const SettingsStoreCls := preload("res://scripts/chapter1/wuxia_settings_store.gd")
const RoamShadowCls := preload("res://scripts/chapter1/roam_silhouette_shadow.gd")
const ChengduActorCls := preload("res://addons/cultivation_mode/chengdu_actor.gd")

const TIME_BUDGET_SEC := 30.0

var _checks := 0
var _failures := 0


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, label: String) -> void:
	_checks += 1
	if not cond:
		_failures += 1
		push_error("SMOKE_FAIL: " + label)
		print("SMOKE_FAIL: " + label)


func _run() -> void:
	var t_total := Time.get_ticks_msec()
	print("=== Shu Fast Smoke Test ===")

	var pack := _mod_pack_narrative_and_save()
	_mod_art_and_atlas_invariants()
	await _mod_web_font_glyphs_for_gfx_hud()
	if not pack.is_empty():
		_mod_mainline_15_scenic_integration(pack)
		await _mod_chapter1_battle_and_park()
	await _mod_tea_street_roam()
	await _mod_city_actor_locomotion()
	await _mod_tactical_upgrades_and_z_order()

	var elapsed_sec := float(Time.get_ticks_msec() - t_total) * 0.001
	_check(elapsed_sec < TIME_BUDGET_SEC, "Fast smoke suite finishes in < %.1fs (got %.2fs)" % [TIME_BUDGET_SEC, elapsed_sec])
	print("FAST_SMOKE_TEST: %d checks, %d failures in %.2fs" % [_checks, _failures, elapsed_sec])
	quit(1 if _failures > 0 else 0)


func _mod_pack_narrative_and_save() -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var loader := LoaderScript.new()
	var loaded := loader.load_pack("res://games/shu_chapter1/game.json")
	_check(bool(loaded.get("ok", false)), "shu_chapter1 pack loads with zero errors")
	if not bool(loaded.get("ok", false)):
		return {}
	var pack: Dictionary = loaded["pack"] as Dictionary
	_check(not pack.has("base_manifest"), "shu_chapter1 pack is flattened (no base_manifest)")
	_check(pack.scenes.has("mountain_gate") and pack.scenes.has("tea.sword_terrace") and pack.scenes.has("tea.old_courtyard"),
		"core chapter1 & tea scenes registered")

	ChapterLoaderCls.clear_cache()
	var ch0 := ChapterLoaderCls.load_chapter("ch00")
	var ch1 := ChapterLoaderCls.load_chapter("ch01")
	_check(str(ch0.get("chapter_id", "")) == "ch00" and str(ch1.get("chapter_id", "")) == "ch01",
		"ch00 and ch01 external JSON chapters load cleanly")

	var ps := PersonaCls.new()
	ps.observe("smoke_1", {"EI": -1, "SN": -1, "TF": -1, "JP": 1}, "p1")
	ps.observe("smoke_2", {"EI": -1, "SN": -1, "TF": -1, "JP": 1}, "p1")
	var ev := ps.evaluate()
	_check(str(ev.get("code", "")) == "INFJ", "ShuPersonaState evaluates INFJ cleanly")

	var sess := SessionCls.new()
	_check(bool(sess.configure(pack).get("ok", false)), "Chapter1Session configures cleanly")
	var code := SaveOverlayCls.encode_save_code(sess.snapshot(), {}, sess)
	var dec := SaveOverlayCls.decode_save_code(code, pack)
	_check(code.begins_with("SHU1:") and bool(dec.get("ok", false)), "SHU1: save code encode/decode round-trip")
	var restored := SessionCls.new()
	restored.configure(pack)
	_check(bool(restored.restore(dec["snapshot"] as Dictionary).get("ok", false)), "Chapter1Session.restore accepts SHU1: snapshot")

	print("  [MOD 1 pack/narrative/save] %d ms" % (Time.get_ticks_msec() - t0))
	return pack


func _check_tex_dim(path: String, w: int, h: int, label: String = "") -> Texture2D:
	var tx := ResourceLoader.load(path) as Texture2D
	var desc := label if not label.is_empty() else "%s loads at %dx%d" % [path.get_file(), w, h]
	_check(tx != null and tx.get_width() == w and tx.get_height() == h,
		"%s (got %s)" % [desc, ("%dx%d" % [tx.get_width(), tx.get_height()]) if tx != null else "null"])
	return tx


func _mod_art_and_atlas_invariants() -> void:
	var t0 := Time.get_ticks_msec()

	# 4K/2.5K battle plates, story CGs, busts & park bg
	_check_tex_dim("res://assets/art/battle_plates/plate_shushan_courtyard.webp", 2560, 1440)
	_check_tex_dim("res://assets/art/battle_plates/plate_century_music_square.webp", 2560, 1440)
	_check_tex_dim("res://assets/art/ending_cgs/cg_story_villains_showdown.webp", 2560, 1440)
	_check_tex_dim("res://assets/art/ending_cgs/cg_story_baishi.webp", 2560, 1440)
	_check_tex_dim("res://assets/art/stroll_scenes/stroll_teahouse_rain.webp", 2560, 1440)
	_check_tex_dim("res://assets/art/chapter1_cast/busts/jiang_smile.webp", 1024, 1024)
	_check_tex_dim("res://assets/art/xiake_ui/century_park_bg.webp", 3200, 1280)

	# 2x character sprite sheets & authored_atlas_scale == 2.0
	_check_tex_dim("res://assets/art/chapter1_cast/jiang_idle_unified.webp", 546, 1024)
	_check_tex_dim("res://assets/art/chapter1_cast/jiang_dorsal_idle.webp", 546, 1024)
	_check_tex_dim("res://assets/art/chapter1_cast/boss_moxiaosheng.webp", 768, 768)
	_check_tex_dim("res://assets/art/chapter1_cast/boss_xiaozhige.webp", 768, 768)

	var j_loco := _check_tex_dim("res://assets/art/chapter1_cast/jiang_locomotion.webp", 3072, 1152)
	var jd_loco := _check_tex_dim("res://assets/art/chapter1_cast/jiang_dorsal_locomotion.webp", 3072, 1152)
	var cx_loco := _check_tex_dim("res://assets/art/chapter1_cast/chuxi_locomotion.webp", 3072, 1152)
	var hy_loco := _check_tex_dim("res://assets/art/chapter1_cast/hongying_locomotion.webp", 3072, 1152)
	var j_poses := _check_tex_dim("res://assets/art/chapter1_cast/hd2d_poses_jiang.webp", 7168, 1088)
	var h_poses := _check_tex_dim("res://assets/art/chapter1_cast/hd2d_poses_heroines.webp", 5376, 3264)
	var v_poses := _check_tex_dim("res://assets/art/chapter1_cast/hd2d_poses_villains.webp", 5376, 1632)
	var u6 := _check_tex_dim("res://assets/art/chapter1_cast/park_unified_cast_6.webp", 3072, 640)
	var beasts := _check_tex_dim("res://assets/art/chapter1_cast/hd2d_poses_park_beasts.webp", 2048, 1024)

	for pair: Array in [
		[j_loco, "jiang_locomotion"],
		[jd_loco, "jiang_dorsal_locomotion"],
		[cx_loco, "chuxi_locomotion"],
		[hy_loco, "hongying_locomotion"],
		[j_poses, "hd2d_poses_jiang"],
		[h_poses, "hd2d_poses_heroines"],
		[v_poses, "hd2d_poses_villains"],
		[u6, "park_unified_cast_6"],
		[beasts, "hd2d_poses_park_beasts"],
	]:
		var tx: Texture2D = pair[0] as Texture2D
		var nm := str(pair[1])
		_check(tx != null and is_equal_approx(StandeeCls.authored_atlas_scale(tx), 2.0) and is_equal_approx(MotionCls.authored_atlas_scale(tx), 2.0),
			"%s authored_atlas_scale == 2.0 in Standee & Motion" % nm)

	# Untouched 1x pose atlases stay <= 4096 WebGL safe limit & scale == 1.0
	for p_1x: String in [
		"res://assets/art/chapter1_cast/hd2d_poses_allies.webp",
		"res://assets/art/chapter1_cast/hd2d_poses_rivals.webp",
		"res://assets/art/chapter1_cast/hd2d_poses_bosses.webp",
	]:
		var tx1 := ResourceLoader.load(p_1x) as Texture2D
		_check(tx1 != null and tx1.get_width() <= 4096 and tx1.get_height() <= 4096 and is_equal_approx(StandeeCls.authored_atlas_scale(tx1), 1.0),
			"1x atlas %s stays <=4096 and scale==1.0" % p_1x.get_file())

	print("  [MOD 2 4K/2x art invariants] %d ms" % (Time.get_ticks_msec() - t0))


func _mod_chapter1_battle_and_park() -> void:
	var t_mod := Time.get_ticks_msec()
	var packed_scene := load("res://scenes/chapter1.tscn") as PackedScene
	_check(packed_scene != null, "scenes/chapter1.tscn loads cleanly")
	if packed_scene == null:
		return

	var lib := packed_scene.instantiate() as Control
	var rtag := "smoke_" + str(Time.get_ticks_usec())
	lib.set("save_base_dir", "user://e2e_ch1_" + rtag)
	lib.set("city_save_prefix", "user://e2e_city_" + rtag)
	lib.set("save_slots_dir", "user://e2e_slots_" + rtag)
	lib.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(lib)
	await process_frame

	# --- Module 3: 3D HD-2D tactical battle & 29-stage physical shadows ---
	var t_b := Time.get_ticks_msec()
	_check(ScenicCls.STAGE_STANDEE_LIGHTING.size() == 29,
		"All 29 STAGE_STANDEE_LIGHTING shadow profiles present (got %d)" % ScenicCls.STAGE_STANDEE_LIGHTING.size())
	lib.call("open_scenic_battle_stage", "stage_pine_cliff")
	await process_frame
	await process_frame

	var fv := lib.get("_formation") as Control
	var stg := fv.get("_field") as Control if fv != null else null
	_check(stg != null, "Scenic battle stage created")
	if stg != null:
		var vp := stg.get("_viewport") as SubViewport
		var cam := stg.get("_camera") as Camera3D
		var scale_f := float(stg.call("_desired_viewport_render_scale"))
		_check(vp != null and cam != null and scale_f >= 1.49,
			"Battle SubViewport supersampled >= 1.5x (got %.2f)" % scale_f)
		if cam != null:
			var wp := Vector3(0.5, 0.8, 0.2)
			var sp := stg.call("_unproject_to_stage", wp) as Vector2
			var vp_pt := stg.call("_stage_to_viewport_point", sp) as Vector2
			var err := (vp_pt - cam.unproject_position(wp)).length()
			_check(err < 0.5, "Battle unproject round-trip error < 0.5px (got %.4f)" % err)

		var standees: Dictionary = stg.get("_standees") as Dictionary
		_check(standees.size() >= 4 and standees.has(0) and standees.has(1),
			"Battle mounts >= 4 HD-2D standees (got %d)" % standees.size())
		if standees.has(0) and standees.has(1):
			var st0 := standees[0] as Node3D
			var st1 := standees[1] as Node3D
			var sz0 := st0.get("_card_world_size") as Vector2
			var sz1 := st1.get("_card_world_size") as Vector2
			_check(absf(sz0.y - 1.66) <= 0.05 and absf(sz1.y - 1.60) <= 0.05,
				"2x standees preserve exact world heights (jiang=%.2f, tinglan=%.2f)" % [sz0.y, sz1.y])

			var sun_sh := st0.find_child("StandeeSunShadow", true, false) as MeshInstance3D
			var cnt_sh := st0.find_child("StandeeContactShadow", true, false) as MeshInstance3D
			_check(sun_sh != null and cnt_sh != null and sun_sh.visible,
				"StandeeSunShadow & StandeeContactShadow mounted and visible")

			# Dorsal camera-orbit switch (before locomotion tween starts)
			st0.call("set_facing_world", Vector3(0.0, 0.0, -1.0))
			var t0_cur := st0.get("_current_tex") as Texture2D
			_check(bool(st0.call("is_dorsal_view_active")) and t0_cur != null and "jiang_dorsal" in t0_cur.resource_path,
				"Standee switches to dorsal sprite when facing up-board")

			# Verify 2x locomotion walk (row 0, y=0) vs run (row 1, y=576)
			st0.call("set_facing_world", Vector3(1.0, 0.0, 0.0))
			st0.call("play_step", 0.18, st0.create_tween(), 0.0)
			var tw_run := st0.get("_locomotion_tween") as Tween
			if tw_run != null:
				tw_run.custom_step(0.05)
			var reg_run := st0.get("_current_region") as Rect2
			st0.call("play_step", 0.28, st0.create_tween(), 0.0)
			var tw_walk := st0.get("_locomotion_tween") as Tween
			if tw_walk != null:
				tw_walk.custom_step(0.05)
			var reg_walk := st0.get("_current_region") as Rect2
			_check(is_equal_approx(reg_run.position.y, 576.0) and is_equal_approx(reg_walk.position.y, 0.0) and is_equal_approx(reg_walk.size.x, 512.0),
				"2x standee locomotion slices walk y=0 and run y=576 at 512x576/cell (walk=%s, run=%s)" % [str(reg_walk), str(reg_run)])

		stg.call("switch_scenic_stage", "stage_autumn_arena")
		await process_frame
		_check(str(stg.get("scenic_stage_id")) == "stage_autumn_arena", "Switched scenic battle stage to stage_autumn_arena")

		# Verify BattleSettingsDrawer controls & live 12/6/4-tap shadow tier + viewport scale cap switching
		var orig_st := SettingsStoreCls.load_settings()
		_check(fv != null and fv.find_child("BattleGfxTierButton", true, false) != null and fv.find_child("BattleFpsToggleButton", true, false) != null,
			"BattleSettingsDrawer mounts BattleGfxTierButton & BattleFpsToggleButton")
		var fps_badge := lib.find_child("LiveFpsHudBadge", true, false) as Control
		_check(fps_badge != null and not fps_badge.visible, "LiveFpsHudBadge exists and defaults hidden")

		var bal_st := SettingsStoreCls.set_val("graphics_quality", "balanced")
		lib.call("_on_settings_changed", bal_st)
		var bal_scale := float(stg.call("_desired_viewport_render_scale"))
		_check(StandeeCls.global_shadow_taps == 6 and RoamShadowCls.global_shadow_taps == 6 and ChengduActorCls.global_shadow_taps == 6 and bal_scale <= 1.36,
			"balanced tier switches shadows to 6-tap & vp scale <= 1.36 (got %.2f)" % bal_scale)

		var lite_st := SettingsStoreCls.set_val("graphics_quality", "lite")
		lite_st["show_fps"] = true
		lite_st = SettingsStoreCls.save_settings(lite_st)
		lib.call("_on_settings_changed", lite_st)
		var lite_scale := float(stg.call("_desired_viewport_render_scale"))
		_check(StandeeCls.global_shadow_taps == 4 and RoamShadowCls.global_shadow_taps == 4 and ChengduActorCls.global_shadow_taps == 4 and lite_scale <= 1.01 and fps_badge != null and fps_badge.visible,
			"lite tier switches shadows to 4-tap, vp scale <= 1.01 (got %.2f) & shows LiveFpsHudBadge" % lite_scale)

		var restored_st := SettingsStoreCls.save_settings(orig_st)
		lib.call("_on_settings_changed", restored_st)
		_check(StandeeCls.global_shadow_taps == 12 and float(stg.call("_desired_viewport_render_scale")) >= 1.49,
			"Restoring default settings restores 12-tap shadows & >=1.5x battle supersampling")

		# Verify Tactical Combat Upgrade Trio (朱砂锁格拆招 + 击退撞人双破背 + 0耗气真合璧/同门护翼)
		var mc := fv.find_child("Hd2dManualTacticsController", true, false) as Node
		var brd := fv.get("_battle") as RefCounted
		if mc != null and brd != null and (brd.units as Array).size() >= 4:
			fv.set("_running", true)
			mc.call("set_manual_mode", true)
			mc.call("_enter_manual_combat_session")
			await process_frame
			var grid_n := mc.call("_tactical_grid") as Node
			var auto_locks: Array = mc.call("get_all_locked_danger_cells") as Array
			var grid_locks: Array = grid_n.call("get_locked_cells") as Array if (grid_n != null and grid_n.has_method("get_locked_cells")) else []
			_check(not auto_locks.is_empty() and grid_locks.size() == auto_locks.size(),
				"Enemy cinnabar locked kill-zones auto-seed and sync to WuxiaTacticalHexGrid (count=%d)" % auto_locks.size())

			# Park extra units safely out of test lanes
			for ui_k in range(4, (brd.units as Array).size()):
				(brd.units[ui_k] as Dictionary)["cell"] = Vector2i(5, mini(4, ui_k - 1))
			(brd.units[0] as Dictionary)["cell"] = Vector2i(1, 2)
			(brd.units[0] as Dictionary)["hp"] = 24
			(brd.units[0] as Dictionary)["max_hp"] = 24
			(brd.units[1] as Dictionary)["cell"] = Vector2i(0, 4)
			(brd.units[2] as Dictionary)["cell"] = Vector2i(2, 2)
			(brd.units[2] as Dictionary)["hp"] = 80
			(brd.units[2] as Dictionary)["max_hp"] = 80
			(brd.units[3] as Dictionary)["cell"] = Vector2i(3, 2)
			(brd.units[3] as Dictionary)["hp"] = 80
			(brd.units[3] as Dictionary)["max_hp"] = 80

			# 1a. Dodge whiff -> enemy exposes flaw (`杀招落空·露破绽`)
			var whiff_cells: Array[Vector2i] = [Vector2i(1, 0)]
			mc.call("set_enemy_locked_intent", 2, whiff_cells, "裂地横斩", 6, 0)
			var lock_ev1: Array[Dictionary] = []
			var lk_d1: Dictionary = (mc.get("_enemy_locked_intents") as Dictionary)[2]
			mc.call("_execute_single_locked_enemy_strike", 2, lk_d1, lock_ev1)
			_check(int((mc.get("_battle_stats") as Dictionary).get("lock_dodges", 0)) >= 1 and bool(mc.call("has_status", 2, "flaw")),
				"Dodging enemy locked zone triggers 杀招落空 and inflicts 破绽 on locking enemy")

			# 1b. Friendly-fire intercept (`借刀误伤`) -> hits enemy 3 standing inside locked cell
			var ff_cells: Array[Vector2i] = [Vector2i(3, 2)]
			mc.call("set_enemy_locked_intent", 2, ff_cells, "流箭锁阵", 5, 0)
			var hp_e3_before_ff := int((brd.units[3] as Dictionary)["hp"])
			var lock_ev2: Array[Dictionary] = []
			var lk_d2: Dictionary = (mc.get("_enemy_locked_intents") as Dictionary)[2]
			mc.call("_execute_single_locked_enemy_strike", 2, lk_d2, lock_ev2)
			_check(int((mc.get("_battle_stats") as Dictionary).get("friendly_fire_tricks", 0)) >= 1 and int((brd.units[3] as Dictionary)["hp"]) < hp_e3_before_ff,
				"Enemy locked strike hitting another enemy triggers 借刀误伤 friendly-fire damage")

			# 2. Knockback enemy-into-enemy domino crash -> dual +3 damage + forced back-exposure (`+35% 背袭`)
			mc.set("_pending_after_anim", Callable())
			mc.set("_active_hero", 0)
			mc.set("_hero_moved", false)
			mc.set("_turn_phase", "player_input")
			var fac_map: Dictionary = mc.get("_unit_facing") as Dictionary
			fac_map[2] = Vector2.LEFT
			fac_map[3] = Vector2.LEFT
			var pos_pre: Dictionary = mc.call("_positioning_info", Vector2i(1, 2), 2) as Dictionary
			var hp_e3_pre_crash := int((brd.units[3] as Dictionary)["hp"])
			var push_sk := {"id": "huilan_sweep", "label": "回澜横扫", "qi": 0, "cd": 0, "range": 1, "shape": "single_push", "push": 1, "mult": 1.0}
			var push_tgt: Array[Vector2i] = [Vector2i(2, 2)]
			mc.call("_execute_hero_skill", push_sk, Vector2i(2, 2), push_tgt, push_tgt)
			var pos_post2: Dictionary = mc.call("_positioning_info", Vector2i(1, 2), 2) as Dictionary
			var pos_post3: Dictionary = mc.call("_positioning_info", Vector2i(1, 2), 3) as Dictionary
			_check(
				float(pos_pre.get("mult", 1.0)) <= 1.01
				and int((mc.get("_battle_stats") as Dictionary).get("collision_chains", 0)) >= 1
				and int((brd.units[3] as Dictionary)["hp"]) == hp_e3_pre_crash - 3
				and float(pos_post2.get("mult", 1.0)) >= 1.34
				and float(pos_post3.get("mult", 1.0)) >= 1.34,
				"Knockback domino collision deals +3 to collided foe and spins BOTH foes to expose backs (+35% backstab)"
			)

			# 3. Zero-Qi bespoke Pincer Duet (`寒梅合璧`) & Side-by-Side Aegis (`同门护翼`)
			mc.set("_pending_after_anim", Callable())
			mc.set("_active_hero", 0)
			mc.set("_hero_moved", false)
			mc.set("_turn_phase", "player_input")
			(mc.get("_flank_followup_used_round") as Dictionary).clear()
			(brd.units[1] as Dictionary)["cell"] = Vector2i(2, 1)
			(brd.units[1] as Dictionary)["hp"] = 20
			var basic_sk: Dictionary = mc.call("_find_skill", 0, "basic_slash") as Dictionary
			mc.call("_execute_hero_skill", basic_sk, Vector2i(2, 2), push_tgt, push_tgt)
			var duets_after_pincer := int((mc.get("_battle_stats") as Dictionary).get("pos_duets", 0))

			mc.set("_aegis_guard_used_round", false)
			(brd.units[1] as Dictionary)["cell"] = Vector2i(1, 1)
			var hp_e2_pre_rip := int((brd.units[2] as Dictionary)["hp"])
			var dummy_ev := {"type": "hit", "index": 2, "target": 0, "damage": 5}
			var rip_evs: Array[Dictionary] = []
			var saved_aegis := int(mc.call("_apply_aegis_guard_if_ready", 0, 2, 5, dummy_ev, rip_evs))
			_check(
				duets_after_pincer >= 1
				and saved_aegis == 2
				and not rip_evs.is_empty()
				and int((brd.units[2] as Dictionary)["hp"]) == hp_e2_pre_rip - 2,
				"Zero-Qi bespoke Pincer Duet & Side-by-Side Aegis (-2 dmg + 2 counter-riposte) trigger cleanly"
			)

		lib.call("_close_formation")
		await process_frame
	print("  [MOD 3 3D battle/standees/shadows] %d ms" % (Time.get_ticks_msec() - t_b))

	# --- Module 4: Century Park 2D roam & silhouette shadows ---
	var t_p := Time.get_ticks_msec()
	lib.call("_open_century_park")
	await process_frame
	var park := lib.get("_century_park_stage") as Control
	_check(park != null and park.visible, "CenturyParkStage opens cleanly")
	if park != null:
		var pspr := park.get("_player_sprite") as TextureRect
		_check(pspr != null and pspr.texture != null and str(pspr.texture.resource_path).ends_with("jiang_idle_unified.webp") and pspr.size.y >= 152.0 and pspr.size.y <= 160.0,
			"Park idle uses 2x jiang_idle_unified.webp at normalized 152..160px height (h=%.1f)" % (pspr.size.y if pspr != null else -1.0))

		park.set_run_mode(false)
		park.set("_target_pos", Vector2(560.0, 775.0))
		park.set("_click_wants_run", false)
		park.set("_moving", true)
		park.call("_process", 0.08)
		var w_atl := (pspr.texture as AtlasTexture) if pspr != null else null
		_check(park.get_player_motion_state() == "walk" and w_atl != null and w_atl.region.size == Vector2(512.0, 576.0),
			"Park walk slices 2x jiang_locomotion.webp at 512x576 (got %s)" % (str(w_atl.region) if w_atl != null else "null"))

		park.set_run_mode(true)
		park.set("_target_pos", Vector2(760.0, 775.0))
		park.set("_moving", true)
		park.call("_process", 0.08)
		var r_atl := (pspr.texture as AtlasTexture) if pspr != null else null
		_check(park.get_player_motion_state() == "run" and r_atl != null and is_equal_approx(r_atl.region.position.y, 576.0),
			"Park run slices 2x row 1 at y=576 (got %s)" % (str(r_atl.region) if r_atl != null else "null"))

		var l1 := bool(park.call("trigger_park_combat_move", "light"))
		var c_atl := (pspr.texture as AtlasTexture) if pspr != null else null
		_check(l1 and c_atl != null and c_atl.atlas != null and str(c_atl.atlas.resource_path).ends_with("hd2d_poses_jiang.webp") and c_atl.region.size.x >= 500.0,
			"Park light attack uses 2x hd2d_poses_jiang.webp (got %s)" % (str(c_atl.region) if c_atl != null else "null"))

		park.call("_process", 0.75)
		park.call("_apply_player_avatar", "chuxi")
		park.set_run_mode(false)
		park.set("_target_pos", Vector2(1500.0, 825.0))
		park.set("_moving", true)
		park.call("_process", 0.08)
		var cx_atl := (pspr.texture as AtlasTexture) if pspr != null else null
		_check(cx_atl != null and cx_atl.atlas != null and str(cx_atl.atlas.resource_path).ends_with("chuxi_locomotion.webp") and cx_atl.region.size == Vector2(512.0, 576.0),
			"Park Chuxi morph walk slices 2x chuxi_locomotion.webp at 512x576")
		park.call("_apply_player_avatar", "")

		var psh := park.get("_player_shadow") as Control
		var pls := park.call("get_player_lighting_state") as Dictionary
		_check(psh != null and bool(psh.call("has_silhouette")) and pls.has("sun_offset"),
			"Park player mounts RoamSilhouetteShadow with active silhouette & sun_offset")
		lib.call("_close_century_park")
		await process_frame
	print("  [MOD 4 Century Park roam/shadows] %d ms" % (Time.get_ticks_msec() - t_p))

	lib.queue_free()
	await process_frame
	print("  [MOD 3+4 single chapter1.tscn total] %d ms" % (Time.get_ticks_msec() - t_mod))


func _mod_tea_street_roam() -> void:
	var t0 := Time.get_ticks_msec()
	var TeaCls := load("res://scripts/chapter1/tea_walk_stage.gd") as GDScript
	var tea := TeaCls.new() as Control
	root.add_child(tea)
	await process_frame
	tea.call("setup", {"scene_id": "tea.sword_terrace", "flags": {}})
	tea.call("_process", 0.05)

	var j_spr := tea.get("_jiang_sprite") as TextureRect
	var y_spr := tea.get("_ye_sprite") as TextureRect
	var j_sh := tea.get("_jiang_shadow") as Control
	var j_refl := tea.get("_jiang_reflection") as TextureRect
	var y_atl := y_spr.texture as AtlasTexture if y_spr != null else null
	var j_mat := j_spr.material as ShaderMaterial if j_spr != null else null
	_check(y_atl != null and y_atl.region == Rect2(144.0, 48.0, 222.0, 564.0),
		"TeaWalkStage slices Ye Zhixian at 2x Rect2(144,48,222,564) (got %s)" % (str(y_atl.region) if y_atl != null else "null"))
	_check(j_mat != null and bool(j_mat.get_shader_parameter("has_normal_map")) and j_refl != null and j_refl.visible and j_sh != null and bool(j_sh.call("has_silhouette")),
		"TeaWalkStage keeps normal map, planar reflection & RoamSilhouetteShadow")

	var st_ls := tea.call("get_player_lighting_state") as Dictionary
	var tea_motion := tea.get("_motion") as RefCounted
	if tea_motion != null:
		tea_motion.call("update_dorsal_from_dir", Vector2(0.0, -1.0))
		tea_motion.call("step", 0.05, true, true)
		tea.call("_sync_jiang_motion_visual")
	var j_atl := j_spr.texture as AtlasTexture if j_spr != null else null
	_check(j_atl != null and j_atl.atlas != null and "jiang_dorsal_locomotion" in j_atl.atlas.resource_path and j_atl.region.size == Vector2(512.0, 576.0),
		"TeaWalkStage dorsal run slices 2x jiang_dorsal_locomotion at 512x576")

	tea.call("setup", {"scene_id": "tea.old_courtyard", "flags": {}, "actor_pos": Vector2(400.0, 600.0)})
	tea.call("_process", 0.05)
	var cy_ls := tea.call("get_player_lighting_state") as Dictionary
	_check((st_ls.get("sun_offset", Vector2.ZERO) as Vector2).x > 0.0 and (cy_ls.get("sun_offset", Vector2.ZERO) as Vector2).x < 0.0,
		"TeaWalkStage sun_offset.x flips cleanly between sword_terrace and old_courtyard")

	tea.queue_free()
	await process_frame
	print("  [MOD 5 Tea Street roam/shadows] %d ms" % (Time.get_ticks_msec() - t0))


func _mod_city_actor_locomotion() -> void:
	var t0 := Time.get_ticks_msec()
	var gs := GDScript.new()
	gs.source_code = "extends Node3D\nfunc logical_to_world(p: Vector2) -> Vector3:\n\treturn Vector3(p.x / 52.0, 0.0, p.y / 52.0)\n"
	gs.reload()
	var host := Node3D.new()
	host.set_script(gs)
	root.add_child(host)

	var ActorCls := load("res://addons/cultivation_mode/chengdu_actor.gd")
	var actor := ActorCls.new() as Node3D
	host.add_child(actor)
	actor.call("setup", host, "player", {"model": "res://__missing__/jiang-town.glb", "idle": "TownIdle", "scale": 0.74}, Vector2(200.0, 260.0))

	var spr := actor.find_child("PlayerLocomotionSprite", true, false) as Sprite3D
	var csh := actor.find_child("PlayerContactShadow", true, false) as MeshInstance3D
	var ssh := actor.find_child("PlayerSunSilhouetteShadow", true, false) as MeshInstance3D
	_check(spr != null and csh != null and ssh != null, "City actor mounts Sprite3D & dual 3D ground shadows")

	var pt := Vector2(200.0, 260.0)
	var tt := 0.0
	for _i in 5:
		tt += 0.05
		pt += Vector2(2.0, -14.0)
		actor.call("sync", pt, pt.y, true, tt)
	var up_ok := spr != null and spr.region_enabled and spr.region_rect.size == Vector2(512.0, 576.0) and str(spr.texture.resource_path).ends_with("jiang_dorsal_locomotion.webp")
	var body_world_h := (spr.region_rect.size.y * spr.pixel_size) if spr != null else 0.0
	_check(up_ok and body_world_h >= 1.25 and body_world_h <= 1.55,
		"City uphill dorsal walk slices 2x 512x576 while preserving world stature (h=%.2fm)" % body_world_h)

	tt += 0.05
	actor.call("sync", pt, pt.y, false, tt)
	_check(spr != null and not spr.region_enabled and str(spr.texture.resource_path).ends_with("jiang_dorsal_idle.webp"),
		"City uphill idle uses 2x jiang_dorsal_idle.webp")

	for _i in 6:
		tt += 0.05
		pt += Vector2(2.0, 14.0)
		actor.call("sync", pt, pt.y, true, tt)
	_check(spr != null and spr.region_rect.size == Vector2(512.0, 576.0) and str(spr.texture.resource_path).ends_with("jiang_locomotion.webp"),
		"City downhill front walk switches back to 2x jiang_locomotion.webp")

	actor.call("set_companion_follower", "chuxi")
	var fol := host.find_child("CompanionFollowerSprite_chuxi", true, false) as Sprite3D
	_check(fol != null and fol.region_rect.size == Vector2(512.0, 576.0),
		"City companion follower chuxi mounts 2x 512x576 locomotion sheet")

	host.queue_free()
	await process_frame
	print("  [MOD 6 City actor 2x/shadows] %d ms" % (Time.get_ticks_msec() - t0))


func _mod_web_font_glyphs_for_gfx_hud() -> void:
	var t0 := Time.get_ticks_msec()
	var web_fonts: Array[FontFile] = []
	for fp_str: String in [
		"res://assets/fonts/ShuCultivationEngineSerif.ttf",
		"res://assets/fonts/ShuChapter1Serif.otf",
		"res://assets/fonts/ShuCultivationSwordSerif.ttf",
		"res://assets/fonts/ShuDemoSerif.ttf",
		"res://assets/fonts/ShuDialogueLabSerif.ttf",
		"res://assets/fonts/ShuHangzhouSerif.ttf",
		"res://assets/fonts/ShuChengduDistrictSerif.ttf",
		"res://assets/fonts/ShuFirstJourneySerif.ttf",
	]:
		var wf := load(fp_str) as FontFile
		if wf != null:
			web_fonts.append(wf)
	var sample_chars := "画面与阴影档位（实时切换软阴影采样、超采样与环境粒子）12采样物理软阴影、1.5倍超采样、前景视差与完整粒子6采样轻量软阴影、1.35倍超采样，4K大屏更稳帧4采样精简软阴影、原生1倍画面，关闭前景视差与多余粒子实时帧率浮标：左下角显示帧率、帧耗时与阴影档位（快捷键 F3）画质：全效高配均衡顺滑省电轻盈帧率浮标：开关已开启已关闭60 FPS · 16.7ms[]圆润字号与界面比例（桌面 4K 即时缩放，手机横屏自动适配）紧凑细腻舒适大字特大护眼设计高 960px，视野更广，适合小屏近看900px + 全端圆润大字（推荐默认）810px，文字与面板再放大 11%，4K 远坐更省力当前档位：人声配音音量重听对白宋锦剑心判词签小红书竖版保存高清海报复制配文与话题返回画卷七章速通"
	var missing_glyphs: Array[String] = []
	for i in sample_chars.length():
		var cp := sample_chars.unicode_at(i)
		var has_web := false
		for wf2 in web_fonts:
			if wf2.has_char(cp):
				has_web = true
				break
		if not has_web:
			var ch := sample_chars.substr(i, 1)
			if not missing_glyphs.has(ch):
				missing_glyphs.append(ch)
	_check(missing_glyphs.is_empty(),
		"Web-bundled FontFiles cover 100%% of new gfx/shadow/FPS/font-scale UI glyphs (missing: %s)" % ",".join(missing_glyphs))
	var fs_presets: Dictionary = WuxiaSettingsStore.FONT_SCALE_PRESETS
	_check(fs_presets.has("compact") and fs_presets.has("comfort") and fs_presets.has("large")
		and int(WuxiaSettingsStore.font_scale_profile("comfort").get("desktop_design_h", 0)) == 900,
		"WuxiaSettingsStore exposes compact/comfort/large rounded font scale presets")
	var sett_ov := WuxiaSettingsOverlay.new()
	sett_ov.open_settings(null)
	_check(sett_ov.find_child("FontScaleBtn_comfort", true, false) != null
		and sett_ov.find_child("FontScaleBtn_large", true, false) != null
		and sett_ov.find_child("FontScaleBtn_compact", true, false) != null,
		"WuxiaSettingsOverlay renders all 3 font scale preset buttons")
	_check(is_equal_approx(float(WuxiaSettingsStore.defaults().get("voice_volume", -1.0)), 0.90)
		and sett_ov.find_child("VoicePresetBtn_90", true, false) != null
		and sett_ov.find_child("VoicePresetBtn_mute", true, false) != null,
		"WuxiaSettingsStore & Overlay expose voice_volume default=0.90 and presets")
	sett_ov.free()
	var vs := preload("res://scripts/chapter1/wuxia_voice_streamer.gd")
	var local_vdir := ProjectSettings.globalize_path("res://.local/voices")
	if FileAccess.file_exists(local_vdir.path_join("manifest.json")):
		vs.prefetch_manifest(null)
		var ch0_sc := ShuChapterLoader.get_scene("story_ch0_teahouse_open", {})
		var ch0_beats: Array = ch0_sc.get("beats", []) as Array
		var ch0_line := str((ch0_beats[0] as Dictionary).get("text", "")) if not ch0_beats.is_empty() else ""
		_check(not ch0_line.is_empty() and vs.has_voice_for_text(ch0_line), "WuxiaVoiceStreamer resolves Chapter 0 Beat 0 voice clip")
		var m_doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(local_vdir.path_join("manifest.json")))
		var m_cnt := int((m_doc as Dictionary).get("clip_count", 0)) if m_doc is Dictionary else 0
		_check(m_cnt >= 145, "Full 10-chapter voice manifest has >= 145 clips (got %d)" % m_cnt)
		var bark_p := local_vdir.path_join("bark_jiang_sig.ogg")
		if FileAccess.file_exists(bark_p):
			var st_bark := AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes(bark_p))
			_check(st_bark != null and st_bark.get_length() > 0.5, "bark_jiang_sig.ogg decodes via AudioStreamOggVorbis (>0.5s)")
	var PosterCls := preload("res://scripts/chapter1/wuxia_jianxin_poster_overlay.gd")
	var pov := PosterCls.new()
	var ps_test := PersonaCls.new()
	ps_test.observe("p1", {"EI": -1, "SN": -1, "TF": -1, "JP": -1}, "p1")
	ps_test.observe("p2", {"EI": -1, "SN": -1, "TF": -1, "JP": -1}, "p2")
	pov.open_poster({"flags": {"journey_initiated": true, "rm_origin_escort": true}, "stats": {"affinity_chuxi": 60}}, ps_test, null, null)
	var cap_txt := str(pov.call("build_xiaohongshu_caption"))
	var exp_res: Dictionary = await pov.call("export_poster_png")
	_check(cap_txt.contains("#蜀道侠客行") and bool(exp_res.get("ok", false)) and int(exp_res.get("bytes", 0)) > 1000,
		"WuxiaJianxinPosterOverlay renders caption and headless 1080x1440 PNG cleanly")
	pov.free()
	print("  [MOD 2b gfx/FPS Web font glyphs] %d ms" % (Time.get_ticks_msec() - t0))


func _mod_mainline_15_scenic_integration(pack: Dictionary) -> void:
	var t0 := Time.get_ticks_msec()
	var JourneyCls := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
	var Ch2Cls := preload("res://scripts/chapter1/chapter2_director.gd")
	var StreamerCls := preload("res://scripts/chapter1/city_pack_streamer.gd")
	var init_fl: Dictionary = pack.get("initial_flags", {}) as Dictionary
	var expected_flags := [
		"spar_cangjing_pavilion_won", "spar_jianzhong_cliff_won", "spar_waterfall_pool_won", "spar_snow_stargaze_won", "spar_alchemy_court_won",
		"bashu_view_brocade_guild_won", "bashu_view_wuhou_shrine_won", "bashu_view_dufu_caotang_won", "bashu_view_qingyang_palace_won", "bashu_view_xue_tao_river_won",
		"westlake_view_lotus_yard_won", "westlake_view_autumn_moon_won", "westlake_view_huagang_won", "westlake_view_leifeng_won", "westlake_view_three_pools_won",
	]
	var all_fl_ok := true
	for fk: String in expected_flags:
		if not init_fl.has(fk):
			all_fl_ok = false
	_check(all_fl_ok, "All 15 mainline scenic victory flags declared in game.json initial_flags")

	var plate_map_ok := true
	for stg_id: String in StreamerCls.NEW_SCENIC_PLATE_PACK.keys():
		var spec: Dictionary = StreamerCls.NEW_SCENIC_PLATE_PACK[stg_id] as Dictionary
		var fake_path := "res://assets/art/" + "battle_plates/" + str(spec.get("file", ""))
		if str(StreamerCls.stage_id_for_plate_path(fake_path)) != stg_id:
			plate_map_ok = false
	_check(StreamerCls.NEW_SCENIC_PLATE_PACK.size() == 21 and plate_map_ok, "CityPackStreamer.stage_id_for_plate_path maps all 21 sub-pack plates")

	var st1 := {"scene": "tingyu_corridor", "stats": {}, "counts": {}, "flags": {"campaign_ten_chapter": true, "ch0_completed": true}}
	var j1 := JourneyCls.compute_status(st1)
	var st4 := {"scene": "tingyu_corridor", "stats": {}, "counts": {}, "flags": {"campaign_ten_chapter": true, "ch0_completed": true, "journey_initiated": true, "courtyard_human_won": true, "ch2_workshop_resolved": true, "wentian_boss_won": true, "journey_departed_shushan": true, "bashu_view_wuhou_shrine_won": true}}
	var j4 := JourneyCls.compute_status(st4)
	var st9 := {"scene": "tingyu_corridor", "stats": {}, "counts": {}, "flags": {"campaign_ten_chapter": true, "ch0_completed": true, "journey_initiated": true, "courtyard_human_won": true, "ch2_workshop_resolved": true, "wentian_boss_won": true, "journey_departed_shushan": true, "ch2_chengdu_won": true, "journey_chengdu_cleared": true, "ch2_hangzhou_won": true, "journey_hangzhou_cleared": true, "ch2_altar_won": true, "ch6_l5_firepit_done": true, "ch2_tianheng_summit_won": true, "ch7_resolution_done": true, "ch3_north_pass_won": true, "ch8_north_pass_settled": true}}
	var j9 := JourneyCls.compute_status(st9)
	_check((j1.get("shushan_scenic_nodes", []) as Array).size() == 2
		and (j9.get("shushan_scenic_nodes", []) as Array).size() == 5
		and ((j4.get("chengdu_banner", {}) as Dictionary).get("scenic_nodes", []) as Array).size() == 5
		and ((j4.get("hangzhou_banner", {}) as Dictionary).get("scenic_nodes", []) as Array).size() == 5
		and int((j4.get("scenic_progress", {}) as Dictionary).get("chengdu", 0)) == 1,
		"10-ch JourneyDirector wires Shushan (Ch1=2, Ch9=5), Chengdu (5), Hangzhou (5) scenic nodes & per-save progress")

	_check(Ch2Cls.scenic_chain_for_stop("ch2_chengdu_arena").size() == 5
		and Ch2Cls.scenic_chain_for_stop("ch2_hangzhou_pavilion").size() == 5
		and Ch2Cls.scenic_chain_for_stop("ch2_ngplus_guantao").size() == 5,
		"Chapter2Director links 5-stage scenic chains for Chengdu, Hangzhou & Shushan")

	var all_ch_txt := ""
	for ci in range(1, 10):
		var cp: String = str(ChapterLoaderCls.CHAPTER_PATHS.get("ch%02d" % ci, ""))
		if not cp.is_empty():
			all_ch_txt += FileAccess.get_file_as_string(cp)
	var missing_cast: Array[String] = []
	for cname: String in ["司徒清墨", "厉苍崖", "苍澜客", "赤松子", "花千络", "裴清辞", "柳千盏", "沈秋水"]:
		if not (cname in all_ch_txt):
			missing_cast.append(cname)
	_check(missing_cast.is_empty(), "Ch01-Ch09 mainline JSON weaves all 8 new characters (missing: %s)" % ",".join(missing_cast))
	print("  [MOD 2c mainline 15-stage integration] %d ms" % (Time.get_ticks_msec() - t0))


func _mod_tactical_upgrades_and_z_order() -> void:
	var t0 := Time.get_ticks_msec()
	var ch2_ov := (load("res://scripts/chapter1/chapter2_jianghu_overlay.gd") as GDScript).new() as Control
	var tower_ov := (load("res://scripts/chapter1/sword_tower_overlay.gd") as GDScript).new() as Control
	var puzzle_ov := (load("res://scripts/chapter1/shushan_puzzle_overlay.gd") as GDScript).new() as Control
	var daily_ov := (load("res://scripts/chapter1/shushan_daily_trial_overlay.gd") as GDScript).new() as Control
	var build_ov := (load("res://scripts/chapter1/chapter1_build_overlay.gd") as GDScript).new() as Control
	var set_ov := WuxiaSettingsOverlay.new()
	var save_ov := SaveOverlayCls.new()
	var codex_ov := (load("res://scripts/chapter1/chapter1_codex_overlay.gd") as GDScript).new() as Control
	var theatre_ov := (load("res://scripts/chapter1/chapter1_story_theatre_overlay.gd") as GDScript).new() as Control
	_check(tower_ov.z_index > ch2_ov.z_index and puzzle_ov.z_index > ch2_ov.z_index and daily_ov.z_index > ch2_ov.z_index,
		"Sub-overlays (Tower/Puzzle/Daily) render above Chapter2JianghuOverlay (%d/%d/%d > %d)" % [tower_ov.z_index, puzzle_ov.z_index, daily_ov.z_index, ch2_ov.z_index])
	_check(build_ov.z_index > tower_ov.z_index and set_ov.z_index > build_ov.z_index and save_ov.z_index > build_ov.z_index and codex_ov.z_index > build_ov.z_index and theatre_ov.z_index > set_ov.z_index,
		"Overlay z-order hierarchy holds (Build=%d < Settings/Save/Codex=%d/%d/%d < Theatre=%d)" % [build_ov.z_index, set_ov.z_index, save_ov.z_index, codex_ov.z_index, theatre_ov.z_index])
	for n in [ch2_ov, tower_ov, puzzle_ov, daily_ov, build_ov, set_ov, save_ov, codex_ov, theatre_ov]:
		n.free()

	# Check WuxiaBattleHud bottom-right action box width keeps HudFacingButton inside 1600x900
	var HudCls := load("res://scripts/chapter1/wuxia_battle_hud.gd") as GDScript
	var hud := HudCls.new() as Control
	root.add_child(hud)
	hud.call("_build")
	hud.visible = true
	await process_frame
	var act_box := hud.find_child("HudActionBox", true, false) as Control
	var face_btn := hud.find_child("HudFacingButton", true, false) as Control
	var w_ok := act_box != null and (act_box.offset_right - act_box.offset_left) >= 320.0
	var f_ok := face_btn != null and face_btn.get_global_rect().end.x <= hud.get_global_rect().end.x
	_check(w_ok and f_ok, "WuxiaBattleHud HudActionBox fits utility buttons inside viewport (w=%.1f, face_end=%.1f, vp_end=%.1f)" % [
		(act_box.offset_right - act_box.offset_left) if act_box != null else 0.0,
		face_btn.get_global_rect().end.x if face_btn != null else -1.0,
		hud.get_global_rect().end.x
	])
	hud.queue_free()
	await process_frame

	# Check build-defining Sword Style flags, Chivalric 3-Star evaluation, Banner Shatter & Causality
	var BuildCls := load("res://scripts/chapter1/chapter1_build_system.gd") as GDScript
	var prof_sf: Dictionary = BuildCls.compute_combat_profile({"flags": {}}, false)
	var prof_ty: Dictionary = BuildCls.compute_combat_profile({"flags": {"month_style_tingyu_unlocked": true, "equip_style_tingyu": true}}, false)
	var prof_cy: Dictionary = BuildCls.compute_combat_profile({"flags": {"month_style_cangya_unlocked": true, "equip_style_cangya": true}}, false)
	_check(bool(prof_sf.get("style_songfeng_duet_discount", false))
		and bool(prof_ty.get("style_tingyu_whiff_riposte", false))
		and bool(prof_cy.get("style_cangya_crash_rebound", false)),
		"BuildSystem exposes all 3 style mechanism flags (songfeng/tingyu/cangya)")

	var CtrlCls := load("res://scripts/chapter1/hd2d_manual_tactics_controller.gd") as GDScript
	var BoardCls := load("res://scripts/formation_skirmish/formation_skirmish.gd") as GDScript
	var ctrl: Node = CtrlCls.new() as Node
	var b: RefCounted = BoardCls.new() as RefCounted
	b.set("board_size", Vector2i(7, 5))
	var test_units: Array[Dictionary] = [
		{"id": "jiang", "name": "江砚秋", "short_name": "砚秋", "team": 0, "hp": 20, "max_hp": 20, "power": 5, "cell": Vector2i(1, 2)},
		{"id": "tinglan", "name": "沈听岚", "short_name": "听岚", "team": 0, "hp": 18, "max_hp": 18, "power": 4, "cell": Vector2i(1, 3)},
		{"id": "xihu_flute_scholar", "name": "琴师", "short_name": "琴师", "team": 1, "hp": 12, "max_hp": 12, "power": 3, "cell": Vector2i(4, 2)},
		{"id": "blade_a", "name": "刀客甲", "short_name": "刀甲", "team": 1, "hp": 14, "max_hp": 14, "power": 4, "cell": Vector2i(3, 2)},
		{"id": "blade_b", "name": "刀客乙", "short_name": "刀乙", "team": 1, "hp": 14, "max_hp": 14, "power": 4, "cell": Vector2i(4, 3)},
	]
	b.set("units", test_units)
	b.set_meta("scenic_stage_id", "stage_chengdu_jinli")
	ctrl.set("_battle", b)
	ctrl.set("_build_profile", prof_sf.duplicate(true))
	ctrl.call("_init_enemy_banner_bearer")
	_check(int(ctrl.get("_enemy_banner_idx")) == 2 and int(test_units[3].get("sword_shield", 0)) >= 1,
		"Enemy banner bearer (idx=2) buffs adjacent ally shield on battle start")
	ctrl.call("_grant_songfeng_partner_boon", 1)
	var disc_skills: Array = ctrl.call("_skills_for_hero", 1) as Array
	var qi_ok := false
	for dsk_v: Variant in disc_skills:
		if dsk_v is Dictionary and bool((dsk_v as Dictionary).get("qi_discounted", false)):
			qi_ok = true
	_check(qi_ok and bool(ctrl.call("has_status", 1, "ward")),
		"Songfeng duet boon grants companion ward and discounted positive-Qi skills")
	ctrl.call("_check_enemy_banner_shatter", 2, "测试破阵")
	_check(bool(ctrl.call("has_status", 3, "flaw")) and bool(ctrl.call("has_status", 4, "flaw")),
		"Shattering enemy banner bearer inflicts flaw on nearby foes")
	ctrl.set("_manual_round", 2)
	ctrl.call("_trigger_jianghu_causality_for_round")
	_check(int(ctrl.get("_causality_wet_push_round")) == 2 and bool(ctrl.call("has_status", 2, "wet_slow")),
		"Chengdu Round 2 causality triggers teahouse splash (wet_slow + +1 push)")
	ctrl.set("_build_profile", prof_ty.duplicate(true))
	var evs_whiff: Array[Dictionary] = []
	var hp_before_w := int(test_units[3]["hp"])
	ctrl.call("_execute_single_locked_enemy_strike", 3, {"cells": [Vector2i(5, 4)], "label": "空挥锁斩", "damage": 5, "target_idx": 0}, evs_whiff)
	_check(int(test_units[3]["hp"]) == hp_before_w - 3 and bool(ctrl.call("has_status", 3, "wet_slow")),
		"Tingyu whiff riposte deals 3 damage and applies wet_slow")
	var ch_arr: Array = ctrl.call("evaluate_battle_challenges") as Array
	var ch_counter_done := false
	for ch_v: Variant in ch_arr:
		if ch_v is Dictionary and str((ch_v as Dictionary).get("id", "")) == "counter" and bool((ch_v as Dictionary).get("done", false)):
			ch_counter_done = true
	_check(ch_arr.size() == 3 and ch_counter_done, "Chivalric 3-star challenges evaluate counter star done cleanly")
	_check((ctrl.call("_current_banner_cells") as Array).is_empty(), "Shattering banner clears _current_banner_cells()")

	var GridCls := load("res://scripts/chapter1/wuxia_tactical_hex_grid.gd") as GDScript
	var grid := GridCls.new() as Node3D
	var bcells: Array[Vector2i] = [Vector2i(4, 2)]
	grid.call("set_banner_cells", bcells)
	_check((grid.call("get_banner_cells") as Array) == bcells, "WuxiaTacticalHexGrid stores golden banner emblem cell")
	grid.free()

	var AchCls := load("res://scripts/chapter1/shushan_achievements_director.gd") as GDScript
	var tmp_ach := "user://smoke_ach_%d.json" % Time.get_ticks_usec()
	var sum_3 := {"won": true, "spar_id": "smoke_b1", "challenges": [{"done": true}, {"done": true}, {"done": true}]}
	var sum_1 := {"won": true, "spar_id": "smoke_b2", "challenges": [{"done": true}, {"done": false}, {"done": false}]}
	var r_first: Dictionary = AchCls.call("claim_battle_star_reward", sum_3, tmp_ach) as Dictionary
	var r_repeat: Dictionary = AchCls.call("claim_battle_star_reward", sum_3, tmp_ach) as Dictionary
	var r_one: Dictionary = AchCls.call("claim_battle_star_reward", sum_1, tmp_ach) as Dictionary
	_check(int(r_first.get("bonus_silver", -1)) == 28 and bool(r_first.get("first_3star", false))
		and int(r_repeat.get("bonus_silver", -1)) == 6
		and int(r_one.get("bonus_silver", -1)) == 0
		and int(AchCls.call("best_stars_for_battle", "smoke_b1", tmp_ach)) == 3
		and int(AchCls.call("total_three_star_battles", tmp_ach)) == 1
		and (AchCls.get_script_constant_map().get("ACHIEVEMENTS", []) as Array).size() == 25,
		"3-star chivalric reward persists (+28/+6/+0), updates total_three_star_battles & keeps ACHIEVEMENTS==25")
	if FileAccess.file_exists(tmp_ach):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_ach))

	var local_vdir := ProjectSettings.globalize_path("res://.local/voices")
	var new_barks := [
		"bark_jiang_crash", "bark_jiang_borrow", "bark_jiang_banner_break",
		"bark_tinglan_duet", "bark_tinglan_guard", "bark_hongying_duet",
		"bark_chuxi_duet", "bark_xiaotang_duet", "bark_yunzhou_duet",
		"bark_causality_jinli_tea",
	]
	var bad_barks: Array[String] = []
	for bk: String in new_barks:
		var bp := local_vdir.path_join(bk + ".ogg")
		if not FileAccess.file_exists(bp):
			bad_barks.append(bk + ":missing")
			continue
		var st_b := AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes(bp))
		if st_b == null or st_b.get_length() <= 0.4:
			bad_barks.append(bk + ":bad_ogg")
	_check(bad_barks.is_empty(), "All 10 bespoke tactical/causality Ogg Vorbis barks decode (>0.4s) (bad: %s)" % ",".join(bad_barks))

	# Verify full-game voice closure (manifest >= 851, ch2_01/ch2_02 + xiaotang F0 < 255.0)
	var m_path := local_vdir.path_join("manifest.json")
	var m_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(m_path)) if FileAccess.file_exists(m_path) else null
	var m_clips: Dictionary = (m_parsed as Dictionary).get("clips", {}) if m_parsed is Dictionary else {}
	var ch2_keys := ["ch2_01_b00", "ch2_01_b01", "ch2_02_b00", "bark_xiaotang_duet"]
	var bad_ch2: Array[String] = []
	for ck: String in ch2_keys:
		var cp := local_vdir.path_join(ck + ".ogg")
		if not FileAccess.file_exists(cp):
			bad_ch2.append(ck + ":missing")
			continue
		var st_c := AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes(cp))
		if st_c == null or st_c.get_length() <= 0.5:
			bad_ch2.append(ck + ":short_or_bad")
	var xt_f0 := float((m_clips.get("bark_xiaotang_duet", {}) as Dictionary).get("f0_hz", 999.0))
	_check(m_clips.size() >= 852 and bad_ch2.is_empty() and xt_f0 >= 175.0 and xt_f0 < 255.0,
		"Voice manifest closure (>=852 clips, actual=%d), ch2 beats decode (bad=%s), bark_xiaotang_duet f0=%.1f in [175,255)" % [m_clips.size(), ",".join(bad_ch2), xt_f0])
	var f0_fixed_ids := ["gd_8416d24f1064", "ch4_03_b00", "bark_hongying_liuhuo"]
	var bad_fixed: Array[String] = []
	for fk: String in f0_fixed_ids:
		var fp := local_vdir.path_join(fk + ".ogg")
		if not FileAccess.file_exists(fp):
			bad_fixed.append(fk + ":missing")
			continue
		var st_f := AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes(fp))
		if st_f == null or st_f.get_length() <= 0.5:
			bad_fixed.append(fk + ":short_or_bad")
		var ff0 := float((m_clips.get(fk, {}) as Dictionary).get("f0_hz", 999.0))
		if ff0 >= 260.0:
			bad_fixed.append("%s:f0=%.1f" % [fk, ff0])
	_check(bad_fixed.is_empty(), "Re-recorded female F0 outliers decode (>0.5s) and stay < 260.0 Hz (bad: %s)" % ",".join(bad_fixed))

	# Verify star badge helpers, deterministic tower_floor_N meta & overlay star rendering
	_check(str(AchCls.call("star_badge_text", 3)) == "★★★"
		and str(AchCls.call("star_badge_text", 2)) == "★★〇"
		and str(AchCls.call("star_badge_text", 0)) == "",
		"star_badge_text formats ★★★ / ★★〇 / empty cleanly without missing glyphs")
	var TowerDirCls := load("res://scripts/chapter1/sword_tower_director.gd") as GDScript
	var f2_board: RefCounted = TowerDirCls.call("make_floor_board", {"floor": 2}, {}, true)
	_check(f2_board != null and str(f2_board.get_meta("spar_id", "")) == "tower_floor_2",
		"SwordTowerDirector floor 2 board stamps deterministic spar_id=tower_floor_2")

	var tmp_ov_ach := "user://smoke_ov_ach_%d.json" % Time.get_ticks_usec()
	AchCls.call("claim_battle_star_reward", {"won": true, "spar_id": "tower_floor_1", "challenges": [{"done": true}, {"done": true}, {"done": true}]}, tmp_ov_ach)
	var AchOvCls := load("res://scripts/chapter1/shushan_achievements_overlay.gd") as GDScript
	var ach_ov := AchOvCls.new() as Control
	ach_ov.call("present", {}, true, null, tmp_ov_ach)
	var ach_lbl := ach_ov.find_child("AchProgressLabel", true, false) as Label
	_check(ach_lbl != null and ach_lbl.text.contains("侠道满星 1 阵"),
		"ShushanAchievementsOverlay header displays cumulative 侠道满星 count")
	ach_ov.free()

	var TowerOvCls := load("res://scripts/chapter1/sword_tower_overlay.gd") as GDScript
	var tw_ov := TowerOvCls.new() as Control
	tw_ov.set("achievements_save_path", tmp_ov_ach)
	tw_ov.call("present", {"floor": 2, "cleared_floors": 1, "completed": false, "defeated": false, "boons": [], "oaths": []}, {"sword_name": "青松木剑"}, {"tower_best_floor": 1, "tower_clears": 0}, true)
	var tw_found_star := false
	for ch_lbl: Node in tw_ov.find_children("*", "Label", true, false):
		if (ch_lbl as Label).text.contains("★★★"):
			tw_found_star = true
			break
	_check(tw_found_star, "SwordTowerOverlay floor card renders persisted ★★★ badge")
	tw_ov.free()
	if FileAccess.file_exists(tmp_ov_ach):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_ov_ach))

	ctrl.free()
	print("  [MOD 7 tactical upgrades & z-order] %d ms" % (Time.get_ticks_msec() - t0))
