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
	if not pack.is_empty():
		await _mod_chapter1_battle_and_park()
	await _mod_tea_street_roam()
	await _mod_city_actor_locomotion()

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

	# --- Module 3: 3D HD-2D tactical battle & 14-stage physical shadows ---
	var t_b := Time.get_ticks_msec()
	_check(ScenicCls.STAGE_STANDEE_LIGHTING.size() == 14,
		"All 14 STAGE_STANDEE_LIGHTING shadow profiles present (got %d)" % ScenicCls.STAGE_STANDEE_LIGHTING.size())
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
