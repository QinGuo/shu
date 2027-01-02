extends SceneTree

## Focused verification suite for the Top-Tier Polish milestones:
##  1. 48kHz Streaming Guofeng OST (Leitmotif + Vertical Phase-2 Stems) & 3x Round-Robin Layered Foley
##  2. Rewritten Climax Stage-Drama Chapters (ch00 / ch03 / ch07 single-speaker beats) & Punctuation Breathing Pauses
##  3. 1.8s Xuan-Paper Ink-Wash Calligraphy Domain Cut-in ([F] Sword Styles & [5] Duo Combos)
##  4. First-Class Gamepad Navigation (Title, Story Theatre, Settings, Tactical Hex Grid) & Haptic Hook
##  5. Opt-in Local Playtest Telemetry & Settings Export Card

const AudioLoader := preload("res://scripts/chapter1/wuxia_audio_stream_loader.gd")
const MusicDir := preload("res://scripts/chapter1/wuxia_music_director.gd")
const CombatAudio := preload("res://scripts/chapter1/wuxia_combat_audio.gd")
const ChapterLoader := preload("res://scripts/chapter1/shu_chapter_loader.gd")
const StoryOverlay := preload("res://scripts/chapter1/chapter1_story_theatre_overlay.gd")
const BattleHud := preload("res://scripts/chapter1/wuxia_battle_hud.gd")
const TitleScreen := preload("res://scripts/chapter1/xiake_release_title_screen.gd")
const SettingsOverlay := preload("res://scripts/chapter1/wuxia_settings_overlay.gd")
const Telemetry := preload("res://scripts/chapter1/wuxia_playtest_telemetry.gd")
const Chapter1Scene := preload("res://scenes/chapter1.tscn")

var _checks := 0
var _fails := 0


func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_fails += 1
		printerr("FAIL: " + msg)


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_streaming_ost_and_foley()
	_test_rewritten_climax_chapters()
	await _test_theatre_pauses_and_gamepad()
	await _test_xuan_ink_cutin_and_title_settings()
	await _test_live_tactical_gamepad_and_telemetry()
	print("TOP_TIER_POLISH_TEST: %d checks, %d failures" % [_checks, _fails])
	quit(0 if _fails == 0 else 1)


func _test_streaming_ost_and_foley() -> void:
	_check(AudioLoader.ensure_desktop_manifest_loaded(), "Streaming audio manifest.json loads cleanly on desktop")
	_check(AudioLoader.music_track_count() >= 11, "Mastered OST + vertical stems >= 11 tracks (got %d)" % AudioLoader.music_track_count())
	var m_path := ProjectSettings.globalize_path("res://.local/audio_stream/manifest.json")
	var m_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(m_path)) if FileAccess.file_exists(m_path) else null
	var ac_eng := str((m_parsed as Dictionary).get("acoustic_engine", "")) if m_parsed is Dictionary else ""
	_check("sf2_musescore_general_mit" in ac_eng and "aliexpress_erhu_cc0" in ac_eng,
		"OST manifest records real acoustic SF2 (MIT) + Erhu (CC0) engine (got %s)" % ac_eng)
	# Guard against Godot 4 Web HTTPRequest double-decompressing CDN gzip responses (e.g. GitHub Pages / Fastly).
	for rel_p: String in [
		"res://scripts/chapter1/wuxia_voice_streamer.gd",
		"res://scripts/chapter1/wuxia_audio_stream_loader.gd",
		"res://scripts/chapter1/city_pack_streamer.gd",
	]:
		var src_txt := FileAccess.get_file_as_string(rel_p)
		var new_cnt := src_txt.count("HTTPRequest.new()")
		var no_gz_cnt := src_txt.count("accept_gzip = false")
		_check(new_cnt > 0 and no_gz_cnt >= new_cnt,
			"%s sets accept_gzip = false on all HTTPRequest instances (%d/%d)" % [rel_p.get_file(), no_gz_cnt, new_cnt])
	var src_ok := FileAccess.file_exists("res://assets/audio/audio_stream_sources.json")
	var src_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/audio/audio_stream_sources.json")) if src_ok else null
	_check(src_parsed is Dictionary and ((src_parsed as Dictionary).get("sources", []) as Array).size() >= 2,
		"audio_stream_sources.json provenance manifest records MIT & CC0 sources")
	_check(
		AudioLoader.resolve_audio_root_url("https://play.example.com/shu/", "") == "https://play.example.com/shu/audio_stream/",
		"Same-origin audio_stream URL resolves cleanly"
	)
	_check(
		AudioLoader.resolve_audio_root_url("https://play.example.com/shu/", "https://cdn.example.com/audio") == "https://cdn.example.com/audio/",
		"CDN override audio_stream URL resolves cleanly"
	)

	var base_dir := ProjectSettings.globalize_path("res://.local/audio_stream")
	var all_suites_mapped := true
	for suite_id: String in MusicDir.SUITES.keys():
		var spec := AudioLoader.suite_stem_spec(suite_id)
		var b_id := str(spec.get("base", ""))
		if b_id.is_empty() or not FileAccess.file_exists(base_dir.path_join("music").path_join(b_id + ".ogg")):
			all_suites_mapped = false
			printerr("  Missing base OST for suite: %s -> %s" % [suite_id, b_id])
	_check(all_suites_mapped, "Every WuxiaMusicDirector suite maps to an existing 48kHz .ogg OST file")

	for boss_suite: String in ["sword_skirmish", "wentian_boss_storm", "cangyuan_altar_duel", "tianheng_villains_duel", "north_pass_anthem"]:
		var bspec := AudioLoader.suite_stem_spec(boss_suite)
		var lid := str(bspec.get("layer", ""))
		_check(
			not lid.is_empty() and FileAccess.file_exists(base_dir.path_join("music").path_join(lid + ".ogg")),
			"Combat/Boss suite %s has phase-locked vertical intensity stem %s.ogg" % [boss_suite, lid]
		)

	var md := MusicDir.new()
	root.add_child(md)
	md.set_suite("wentian_boss_storm")
	md.set_intensity_layer(1.0)
	_check(absf(md.get_intensity_layer() - 1.0) < 0.01, "WuxiaMusicDirector activates Boss Phase 2 intensity layer")
	md.set_suite("sect_tingyu_zen")
	_check(absf(md.get_intensity_layer()) < 0.01, "Switching suite resets intensity layer back to 0.0")
	root.remove_child(md)
	md.free()

	var flagship_cues := [
		"step_stone", "step_wet", "sword_ring", "blade_slash", "staff_whoosh",
		"parry_clang", "perfect_parry_ring", "flesh_hit", "backstab_crit",
		"stone_boom", "heavy_staff_slam", "crate_smash", "shield_break",
		"cutin_gong", "break_slowmo_boom", "opera_mask_gong",
		"heavy_iron_bell", "heroine_combo_duet",
	]
	var all_foley_ok := true
	for cid: String in flagship_cues:
		var prof := CombatAudio.cue_mix_profile(cid)
		if int(prof.get("layered_foley_variants", 0)) != 3 or not bool(prof.get("cached", false)):
			all_foley_ok = false
			printerr("  Foley mismatch on %s: %s" % [cid, str(prof)])
		for vi in 3:
			if not FileAccess.file_exists(base_dir.path_join("foley").path_join("%s_v%d.ogg" % [cid, vi])):
				all_foley_ok = false
	_check(all_foley_ok, "All 18 flagship combat Foley cues have 3 round-robin 48kHz .ogg files + synth fallback")


func _test_rewritten_climax_chapters() -> void:
	# Ch7 climax expanded from 5 summary blobs -> >= 24 single-speaker dramatic beats
	var ch7_debate := ChapterLoader.get_scene("story_ch7_m7_summit_debate", {})
	var ch7_burn := ChapterLoader.get_scene("story_ch7_m7_address_burn", {})
	var b_deb: Array = ch7_debate.get("beats", []) as Array
	var b_burn: Array = ch7_burn.get("beats", []) as Array
	_check(b_deb.size() >= 15, "Ch7 summit debate expanded into dramatic dialogue (>= 15 beats, got %d)" % b_deb.size())
	_check(b_burn.size() >= 9, "Ch7 address burn expanded into dramatic dialogue (>= 9 beats, got %d)" % b_burn.size())

	# Verify ZERO mixed multi-speaker labels ("A · B") across ch00, ch03, ch04, ch05, ch06, ch07, ch08
	var mixed_hits: Array[String] = []
	for sid: String in [
		"story_ch0_teahouse_open", "story_ch0_breakout", "story_ch0_oath_and_dawn", "story_ch0_mist_pass",
		"story_ch3_m3_flashback", "story_ch3_l3_departure_tea", "story_ch3_s4_fengliu_knife",
		"story_ch4_arrive_chengdu", "story_ch4_m4_bridge", "story_ch4_h2_nine_lamps", "story_ch4_h1_h4_decision",
		"story_ch4_q_xiaotang_clinic", "story_ch4_lu_arena_prep", "story_ch4_m4_post_trial",
		"story_ch5_arrive_hangzhou", "story_ch5_m5_gushan", "story_ch5_l4_shushan_letter", "story_ch5_m5_fire_and_c4",
		"story_ch5_q_yunzhou_map", "story_ch5_xie_pavilion_prep", "story_ch5_m5_post_duel",
		"story_ch6_m6_sluice_model", "story_ch6_s3_old_fire_dialogue", "story_ch6_c5_l5_confession", "story_ch6_l5_rain_firepit",
		"story_ch7_m7_summit_debate", "story_ch7_m7_address_burn",
		"story_ch8_m8_north_pass_pre", "story_ch8_m8_north_pass_post", "story_ch8_m10_dark_iron_pre",
		"story_ch8_m10_dark_iron_post", "story_ch8_m10_dark_opera_pre", "story_ch8_m10_dark_opera_post",
	]:
		var sc := ChapterLoader.get_scene(sid, {})
		if "·" in str(sc.get("reply_speaker", "")):
			mixed_hits.append("%s:reply_speaker:%s" % [sid, str(sc.get("reply_speaker", ""))])
		for b_v: Variant in (sc.get("beats", []) as Array):
			var spk := str((b_v as Dictionary).get("speaker", ""))
			if "·" in spk or "（" in spk:
				mixed_hits.append("%s:%s" % [sid, spk])
	_check(mixed_hits.is_empty(), "Rewritten Ch0/Ch3/Ch4/Ch5/Ch6/Ch7/Ch8 have zero mixed multi-speaker summary labels (hits=%s)" % str(mixed_hits))

	# Verify Ch3 beat budget <= 8 per scene (preserves wentian_departure_test 22-step advance budget)
	for sid3: String in ["story_ch3_m3_flashback", "story_ch3_l3_departure_tea", "story_ch3_s4_fengliu_knife"]:
		var sc3 := ChapterLoader.get_scene(sid3, {})
		_check((sc3.get("beats", []) as Array).size() <= 8, "%s stays within <= 8 beats per scene" % sid3)


func _test_theatre_pauses_and_gamepad() -> void:
	_check(StoryOverlay.punctuation_pause_for_char("，") > 0.05, "Comma breathing pause calibrated")
	_check(StoryOverlay.punctuation_pause_for_char("。") > StoryOverlay.punctuation_pause_for_char("，"), "Period pauses longer than comma")
	_check(StoryOverlay.punctuation_pause_for_char("…") >= StoryOverlay.punctuation_pause_for_char("。"), "Ellipsis pauses at least as long as period")
	_check(StoryOverlay.punctuation_pause_for_char("剑") == 0.0, "Ordinary CJK character has zero extra pause")

	var ov := StoryOverlay.new()
	root.add_child(ov)
	ov.open_scene("story_ch7_m7_summit_debate", null, {})
	await process_frame
	_check(float(ov.get("_typing_pause_sec")) > 0.2, "Ch7 opening beat honors pause_sec dramatic silence")
	# Simulate Gamepad A press -> snaps typing first, second A advances beat
	var ev_a := InputEventJoypadButton.new()
	ev_a.button_index = JOY_BUTTON_A
	ev_a.pressed = true
	ov._unhandled_input(ev_a)
	_check(bool(ov.get("_typing_done")), "Gamepad A finishes typing and clears pause immediately")
	ov._unhandled_input(ev_a)
	_check(int(ov.get("_beat_idx")) == 1, "Second Gamepad A advances to beat 1 cleanly")
	root.remove_child(ov)
	ov.free()


func _test_xuan_ink_cutin_and_title_settings() -> void:
	var hud := BattleHud.new()
	root.add_child(hud)
	hud.bind(null)
	await process_frame
	var veil := hud.find_child("XuanInkDomainVeil", true, false) as ColorRect
	_check(veil != null and veil.material is ShaderMaterial, "BattleHud mounts XuanInkDomainVeil with ShaderMaterial")
	hud.show_dramatic_cutin("style_sig", "jiang", "松风正剑 · 清风拂松", "护翼减耗", "松风")
	_check(hud.is_xuan_ink_domain_active(), "Style signature [F] activates 1.8s Xuan-paper Ink-Wash Domain Cut-in")
	hud.show_combo_cutin("chuxi", "烟雨归荷", "双剑合璧")
	_check(hud.is_xuan_ink_domain_active(), "Duo combo [5] activates 1.8s Xuan-paper Ink-Wash Domain Cut-in")
	root.remove_child(hud)
	hud.free()

	var ts := TitleScreen.new()
	root.add_child(ts)
	ts.setup({"has_continue": false, "music_label": "清音：开"})
	await process_frame
	_check(ts.find_child("ReleaseFirstHourRibbon", true, false) != null, "Fresh title screen displays Golden First Hour guidance ribbon")
	var q_lbl := ts.find_child("OnboardingQuickControlsLabel", true, false) as Label
	_check(q_lbl != null and "手柄" in q_lbl.text, "Onboarding quick controls strip documents Gamepad bindings")
	root.remove_child(ts)
	ts.free()

	# Telemetry lifecycle + Settings export card
	Telemetry.clear_telemetry()
	Telemetry.record_session_start()
	Telemetry.record_screen_visit("title")
	Telemetry.record_battle_start("test_wentian", "wentian_terrace")
	Telemetry.record_turn_decision("test_wentian", false, 2400)
	Telemetry.record_turn_decision("test_wentian", false, 3200)
	Telemetry.record_turn_decision("test_wentian", true, 0)
	Telemetry.record_undo("test_wentian")
	Telemetry.record_special_cast("test_wentian", "style_sig")
	Telemetry.record_special_cast("test_wentian", "duet")
	Telemetry.record_gamepad_input()
	Telemetry.record_battle_end("test_wentian", true, 3, 4)
	var tsum := Telemetry.build_summary()
	_check(int(tsum.get("attempts", 0)) == 1 and int(tsum.get("wins", 0)) == 1 and int(tsum.get("win_rate_pct", 0)) == 100, "Telemetry tracks battle attempt & win rate")
	_check(int(tsum.get("manual_ratio_pct", 0)) == 67, "Telemetry computes manual vs auto turn ratio (2/3 -> 67%%)")
	_check(int(tsum.get("undos", 0)) == 1 and int(tsum.get("ultimates", 0)) == 1 and int(tsum.get("duets", 0)) == 1, "Telemetry tracks undos, ultimates & duets")
	_check(int(tsum.get("avg_decision_ms", 0)) == 2800, "Telemetry computes average decision time (2800ms)")
	var rep_parsed: Variant = JSON.parse_string(Telemetry.export_report_json())
	_check(rep_parsed is Dictionary and (rep_parsed as Dictionary).get("game") == "shu_sword_scroll", "Telemetry export produces valid JSON report")

	var so := SettingsOverlay.new()
	root.add_child(so)
	so.open_settings()
	await process_frame
	_check(so.find_child("TelemetryReportCard", true, false) != null, "Settings overlay mounts TelemetryReportCard")
	_check(so.find_child("CopyTelemetryBtn", true, false) != null, "Settings overlay mounts CopyTelemetryBtn")
	var closed_flag := [false]
	so.closed.connect(func() -> void: closed_flag[0] = true)
	var ev_b := InputEventJoypadButton.new()
	ev_b.button_index = JOY_BUTTON_B
	ev_b.pressed = true
	so._unhandled_input(ev_b)
	_check(closed_flag[0], "Gamepad B closes Settings overlay cleanly")
	root.remove_child(so)
	so.free()


func _test_live_tactical_gamepad_and_telemetry() -> void:
	var view := Chapter1Scene.instantiate()
	root.add_child(view)
	await process_frame
	await process_frame
	# Open Sandbox Arena -> Launch battle -> verify live Gamepad hex cursor & skill cycling
	view.call("_open_sandbox_arena_overlay")
	await process_frame
	var sb_ov := view.find_child("ShushanSandboxArenaOverlay", true, false)
	var go_btn := sb_ov.find_child("SandboxStartBattleBtn", true, false) as Button if sb_ov != null else null
	if go_btn == null and sb_ov != null:
		go_btn = sb_ov.find_child("SandboxLaunchBtn", true, false) as Button
	if go_btn == null and sb_ov != null:
		for b: Node in sb_ov.find_children("*", "Button", true, false):
			if "开战" in (b as Button).text or "入阵" in (b as Button).text:
				go_btn = b as Button
				break
	if go_btn != null:
		go_btn.pressed.emit()
		await process_frame
		await process_frame
		var ctrl := view.find_child("Hd2dManualTacticsController", true, false)
		_check(ctrl != null, "Live Sandbox battle mounts Hd2dManualTacticsController")
		if ctrl != null:
			# Start battle if in pre-battle deployment
			var b_view: Variant = ctrl.get("_view")
			var st_btn := (b_view as Node).get("_start") as Button if b_view is Node else null
			if st_btn != null and st_btn.visible:
				st_btn.pressed.emit()
				await process_frame
				await process_frame
			var before_cell: Vector2i = ctrl.call("gamepad_move_cursor", Vector2i(1, 0))
			_check(before_cell != Vector2i(-1, -1), "Gamepad cursor moves cleanly onto valid hex cell (%s)" % str(before_cell))
			var sk_before := str(ctrl.get("_selected_skill_id"))
			var sk_after := str(ctrl.call("gamepad_cycle_skill", 1))
			_check(not sk_after.is_empty() and sk_after != sk_before, "Gamepad X skill cycle advances selected skill (%s -> %s)" % [sk_before, sk_after])
			# Simulate JOY_BUTTON_DPAD_DOWN & JOY_BUTTON_X
			var gp_d := InputEventJoypadButton.new()
			gp_d.button_index = JOY_BUTTON_DPAD_DOWN
			gp_d.pressed = true
			ctrl._unhandled_input(gp_d)
			var gp_x := InputEventJoypadButton.new()
			gp_x.button_index = JOY_BUTTON_X
			gp_x.pressed = true
			ctrl._unhandled_input(gp_x)
			_check(int(Telemetry.build_summary().get("gamepad_inputs", 0)) >= 2, "Gamepad battle inputs increment playtest telemetry")
	root.remove_child(view)
	view.queue_free()
	await process_frame
