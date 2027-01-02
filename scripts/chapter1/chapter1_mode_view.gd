extends "res://scripts/formation_skirmish/practice_cover_mode_view.gd"

## Unified Chapter 1 ("蜀山三日") root view.
## - Flattens all 184 v274 feature flags directly in code (zero 263-layer .tscn chain).
## - M1: Courtyard real-human 2v2 short skirmish (cover practice + formal back_mountain battle).
## - M2: Persistent Tingyu/Mountain Gate/Back Mountain atmosphere, rain audio, cats,
##       and full 《两盏茶》 (stages A-I + past memories + silent two-cup pour ending).
## - M3: Uncle Yu Guantao, Tang Xiaotang, Gu Yunzhou, Ferry Ledger town case,
##       and non-graded "蜀山三日 · 首章小结" retrospective overlay.

const Chapter1Session := preload("res://scripts/chapter1/chapter1_session.gd")
const CourtyardHumanStage := preload("res://scripts/chapter1/courtyard_human_stage.gd")
const SwordCourtHd2dStage := preload("res://scripts/chapter1/sword_court_hd2d_stage.gd")
const CourtyardWoodenHd2dStage := preload("res://scripts/chapter1/courtyard_wooden_hd2d_stage.gd")
const StoneBridgeHd2dStage := preload("res://scripts/chapter1/stone_bridge_hd2d_stage.gd")
const BambooTrialHd2dStage := preload("res://scripts/chapter1/bamboo_trial_hd2d_stage.gd")
const WentianBossHd2dStage := preload("res://scripts/chapter1/wentian_boss_hd2d_stage.gd")
const ChengduWanliHd2dStage := preload("res://scripts/chapter1/chengdu_wanli_hd2d_stage.gd")
const HangzhouWestLakeHd2dStage := preload("res://scripts/chapter1/hangzhou_westlake_hd2d_stage.gd")
const WuxiaScenicBattleStage := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")
const Hd2dManualTacticsController := preload("res://scripts/chapter1/hd2d_manual_tactics_controller.gd")
const Chapter1BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const Chapter1BuildOverlay := preload("res://scripts/chapter1/chapter1_build_overlay.gd")
const Chapter1SliceDirector := preload("res://scripts/chapter1/chapter1_slice_director.gd")
const Chapter1FullJourneyDirector := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const Ch0TeahouseSkirmishDirector := preload("res://scripts/chapter1/ch0_teahouse_skirmish_director.gd")
const Chapter1StoryTheatreOverlay := preload("res://scripts/chapter1/chapter1_story_theatre_overlay.gd")
const Chapter1HomeGuideOverlay := preload("res://scripts/chapter1/chapter1_home_guide_overlay.gd")
const XiakeCharacterActor := preload("res://scripts/chapter1/xiake_character_actor.gd")
const VisualWidgets := preload("res://scripts/chapter1/wuxia_visual_widgets.gd")
const WuxiaMusicDirector := preload("res://scripts/chapter1/wuxia_music_director.gd")
const WuxiaAmbientSoundscape := preload("res://scripts/chapter1/wuxia_ambient_soundscape.gd")
const WuxiaUiPolish := preload("res://scripts/chapter1/wuxia_ui_polish.gd")
const Chapter1Atmosphere := preload("res://scripts/chapter1/chapter1_atmosphere.gd")
const Chapter1TeaController := preload("res://scripts/chapter1/chapter1_tea_controller.gd")
const Chapter1SummaryOverlay := preload("res://scripts/chapter1/chapter1_summary_overlay.gd")
const Chapter1TownWalker := preload("res://scripts/chapter1/chapter1_town_walker.gd")
const Chapter1SaveOverlay := preload("res://scripts/chapter1/chapter1_save_overlay.gd")
const Chapter1CodexOverlay := preload("res://scripts/chapter1/chapter1_codex_overlay.gd")
const XiakeCastDossierOverlay := preload("res://scripts/chapter1/xiake_cast_dossier_overlay.gd")
const CityPackStreamer := preload("res://scripts/chapter1/city_pack_streamer.gd")
const WuxiaBattleHud := preload("res://scripts/chapter1/wuxia_battle_hud.gd")
const MinigameOverlay := preload("res://scripts/chapter1/chapter1_minigame_overlay.gd")
const StrollEncounters := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
const ShopOverlay := preload("res://scripts/chapter1/chapter1_shop_overlay.gd")
const CityTreasureLayer := preload("res://scripts/chapter1/city_treasure_layer.gd")
const Chapter1NgPlus := preload("res://scripts/chapter1/chapter1_ngplus.gd")
const Chapter2Director := preload("res://scripts/chapter1/chapter2_director.gd")
const Chapter2JianghuOverlay := preload("res://scripts/chapter1/chapter2_jianghu_overlay.gd")
const SwordTowerDirector := preload("res://scripts/chapter1/sword_tower_director.gd")
const SwordTowerOverlay := preload("res://scripts/chapter1/sword_tower_overlay.gd")
const ShushanPuzzleDirector := preload("res://scripts/chapter1/shushan_puzzle_director.gd")
const ShushanPuzzleOverlay := preload("res://scripts/chapter1/shushan_puzzle_overlay.gd")
const WuxiaSettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
const WuxiaVoiceStreamer := preload("res://scripts/chapter1/wuxia_voice_streamer.gd")
const WuxiaSettingsOverlay := preload("res://scripts/chapter1/wuxia_settings_overlay.gd")
const WuxiaPlaytestTelemetry := preload("res://scripts/chapter1/wuxia_playtest_telemetry.gd")
const Hd2dStandeeFighter := preload("res://scripts/chapter1/hd2d_standee_fighter.gd")
const RoamSilhouetteShadow := preload("res://scripts/chapter1/roam_silhouette_shadow.gd")
const ChengduActor := preload("res://addons/cultivation_mode/chengdu_actor.gd")
const ShushanAchievementsDirector := preload("res://scripts/chapter1/shushan_achievements_director.gd")
const ShushanAchievementsOverlay := preload("res://scripts/chapter1/shushan_achievements_overlay.gd")
const Chapter3AssemblyDirector := preload("res://scripts/chapter1/chapter3_assembly_director.gd")
const Chapter3AssemblyOverlay := preload("res://scripts/chapter1/chapter3_assembly_overlay.gd")
const XiakeCultivationStage := preload("res://scripts/chapter1/xiake_cultivation_stage.gd")
const XiakeEndingGallery := preload("res://scripts/chapter1/xiake_ending_gallery.gd")
const XiakeReleaseTitleScreen := preload("res://scripts/chapter1/xiake_release_title_screen.gd")
const XiakeMonthDirector := preload("res://scripts/chapter1/xiake_month_director.gd")
const XiakeMonthEventOverlay := preload("res://scripts/chapter1/xiake_month_event_overlay.gd")
const XiakeSeasonalWeather := preload("res://scripts/chapter1/xiake_seasonal_weather.gd")
const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const ShushanDailyTrialDirector := preload("res://scripts/chapter1/shushan_daily_trial_director.gd")
const ShushanDailyTrialOverlay := preload("res://scripts/chapter1/shushan_daily_trial_overlay.gd")
const ShushanSandboxArenaDirector := preload("res://scripts/chapter1/shushan_sandbox_arena_director.gd")
const ShushanSandboxArenaOverlay := preload("res://scripts/chapter1/shushan_sandbox_arena_overlay.gd")
const CityExplorationMilestones := preload("res://scripts/chapter1/city_exploration_milestones.gd")
const TeaWalkStage := preload("res://scripts/chapter1/tea_walk_stage.gd")
const CenturyParkStage := preload("res://scripts/chapter1/century_park_stage.gd")
const XiakeSongGrandMapOverlay := preload("res://scripts/chapter1/xiake_song_grand_map_overlay.gd")
const BattleEntryTransition := preload("res://scripts/chapter1/battle_entry_transition_overlay.gd")
const WestLakeTenViewsDirector := preload("res://scripts/chapter1/westlake_ten_views_director.gd")
const WestLakeTenViewsOverlay := preload("res://scripts/chapter1/westlake_ten_views_overlay.gd")
const ChengduBashuViewsDirector := preload("res://scripts/chapter1/chengdu_bashu_views_director.gd")
const ChengduChronicleOverlay := preload("res://scripts/chapter1/chengdu_chronicle_overlay.gd")
const ShuRomanceStateCls := preload("res://scripts/chapter1/shu_romance_state.gd")
const TianhengPromiseCampStage := preload("res://scripts/chapter1/tianheng_promise_camp_stage.gd")
const WuxiaJianxinPosterOverlay := preload("res://scripts/chapter1/wuxia_jianxin_poster_overlay.gd")

const V274_TRUE_FLAGS := [
	"animate_wheeled_charge", "articulated_bandit_attacks", "bridge_aftermath", "bridge_arrival_orders",
	"bridge_arrival_scene", "bridge_bandit_models", "bridge_basket_contact", "bridge_cargo_history",
	"bridge_combat_focus", "bridge_compare_retreats", "bridge_delivery_handoff", "bridge_deployment_drag",
	"bridge_dialogue", "bridge_dispatch_packing_comparison", "bridge_dispatch_rehearsal", "bridge_grounded_steps",
	"bridge_guard_comparison", "bridge_guard_order", "bridge_guard_rehearsal", "bridge_guard_result_comparison",
	"bridge_opening_forecast", "bridge_opening_scene", "bridge_persistent_relay_lineup", "bridge_placement_trial",
	"bridge_push_landings", "bridge_receipt_routes", "bridge_report_redeployment", "bridge_report_rehearsal",
	"bridge_result_highlights", "bridge_retreat_motion", "bridge_returning_tide", "bridge_site_lighting",
	"clarify_wooden_exchanges", "compact_bridge_deployment", "compact_duel_receipt_banner", "compact_duel_ui",
	"compare_wooden_rehearsals", "connected_duel_court", "deployment_preview_picker", "duel_arrival_choice",
	"duel_clay_roofs", "duel_closing_courtesy", "duel_contact_staging", "duel_court_surroundings",
	"duel_defeat_coaching", "duel_defeat_journey", "duel_dialogue", "duel_exchange_comparison",
	"duel_ground_readout", "duel_jiang_guard", "duel_landing_forecast", "duel_live_exchange_card",
	"duel_opening_forecast", "duel_opening_orders", "duel_practice_pierce", "duel_receipt_retry",
	"duel_sound_effects", "duel_terrain_readout", "escort_focus_nameplates", "first_departure_shortcut",
	"first_duel_court_arrivals", "first_duel_receipt_actions", "first_duel_receipt_rehearsal", "first_duel_town_route",
	"first_duel_win_archive", "first_trial_preparation", "formal_battle_review", "formal_companion_guard",
	"formal_contact_effects", "formal_contact_log", "formal_impact_feedback", "formal_mobile_challenge",
	"formal_playback_controls", "formation_beat_step", "formation_blade_trails", "formation_entrance_camera",
	"formation_keyboard_deployment", "formation_live_exchange_cues", "formation_native_deployment_touch",
	"formation_paused_beat_summary", "formation_review_attack_replay", "formation_review_close_up",
	"full_field_battles", "inspect_wooden_reach", "jiang_combat_motion", "journey_morning_handoff",
	"manual_hex_rehearsal", "manual_opening_comparison", "mobile_wooden_rehearsal", "mountain_court_for_duels",
	"preview_mobile_routes", "preview_wooden_routes", "remember_wooden_opening", "river_tag_receipt_routes",
	"river_tag_tradeoff", "shared_bridge_rehearsal", "show_guard_difference_board", "show_pine_gate_collapse",
	"solid_escort_basket", "solid_wooden_figures", "staged_duels", "staged_guard_battles",
	"staggered_wooden_rehearsal", "tinglan_duel_recoil", "title_bridge_rehearsal", "title_duel_practice",
	"title_trial_practice", "trial_archive_review", "trial_arrival", "trial_basket_orders",
	"trial_combat_focus", "trial_corridor_study", "trial_deployment_details", "trial_guard_detail",
	"trial_intent_cue", "trial_knot_comparison", "trial_knot_cue", "trial_morning_preview",
	"trial_morning_review", "trial_opening_forecast", "trial_opening_guide", "trial_pine_comparison",
	"trial_result_comparison", "trial_return_debrief", "trial_wooden_figures", "use_battlefield_cover",
	"use_tinglan_duel_model", "use_training_courtyard", "use_veranda_courtyard", "use_wooden_mentor_review",
	"use_wooden_rehearsal", "windup_mobile_charge", "wooden_arrival_roles", "wooden_arrival_route_preview",
	"wooden_charge_departure_preview", "wooden_charge_readability", "wooden_charge_review_link",
	"wooden_charge_route_choice", "wooden_charge_tile_feedback", "wooden_charge_trace", "wooden_combat_focus",
	"wooden_compare_jiang_routes", "wooden_contact_readout", "wooden_contact_result", "wooden_courtyard_approach",
	"wooden_courtyard_arrival", "wooden_courtyard_charge_contact", "wooden_courtyard_exchange_readout",
	"wooden_courtyard_overview", "wooden_courtyard_pine_shadows", "wooden_courtyard_portrayal",
	"wooden_courtyard_time", "wooden_debrief_handoff", "wooden_deployment_drag", "wooden_drag_contact_preview",
	"wooden_duel_pine_followup", "wooden_edge_hud", "wooden_entry_from_duel", "wooden_focus_ground",
	"wooden_focus_nameplates", "wooden_formation_cover", "wooden_ground_actions", "wooden_grounded_steps",
	"wooden_learning_review", "wooden_linked_courtyard", "wooden_live_courtyard_camera", "wooden_mentor_archive",
	"wooden_opening_target", "wooden_opening_trace", "wooden_paved_courtyard", "wooden_pine_lesson",
	"wooden_pine_trial", "wooden_push_landings", "wooden_quiet_courtyard", "wooden_review_comparison",
	"wooden_simple_deployment", "wooden_south_block_review", "wooden_south_redeployment", "wooden_south_terrace",
	"wooden_sweep_retry", "wooden_terrain_inspection", "wooden_winning_pine_study", "wooden_winning_review",
	"wrap_receipt_actions",
]

var _atmosphere: Chapter1Atmosphere
var _tea_ctrl: Chapter1TeaController
var _music_director: WuxiaMusicDirector
var _ambient_soundscape: WuxiaAmbientSoundscape
var _summary_overlay: Chapter1SummaryOverlay
var _build_overlay: Chapter1BuildOverlay
var _save_overlay: Chapter1SaveOverlay
var _codex_overlay: Chapter1CodexOverlay
var _cast_dossier_overlay: XiakeCastDossierOverlay
var _song_grand_map_overlay: XiakeSongGrandMapOverlay
var _song_map_return_landmark: String = ""
var _ch2_overlay: Chapter2JianghuOverlay
var _tower_overlay: SwordTowerOverlay
var _puzzle_overlay: ShushanPuzzleOverlay
var _daily_trial_overlay: Control
var _sandbox_arena_overlay: Control
var _settings_overlay: WuxiaSettingsOverlay
var _fps_hud_badge: PanelContainer = null
var _fps_hud_label: Label = null
var _achievements_overlay: ShushanAchievementsOverlay
var _ch3_overlay: Chapter3AssemblyOverlay
var _last_battle_launch: Dictionary = {}
var _xiake_stage: XiakeCultivationStage
var _xiake_prev_stats: Dictionary = {}
var _xiake_open_popover: String = ""
var _xiake_show_stats_scroll: bool = false
var _xiake_slice_collapsed: bool = false
var _xiake_walk_positions: Dictionary = {}
var _tea_walk_stage: TeaWalkStage
var _tea_walk_positions: Dictionary = {}
var _tea_walk_cams: Dictionary = {}
var _tea_walk_journal_open: bool = false
var _century_park_stage: CenturyParkStage
var _century_park_state: Dictionary = {}
var _shanxia_journal_open: bool = false
var _slice_finale_overlay: PanelContainer
var _story_theatre_overlay: Chapter1StoryTheatreOverlay
var _promise_camp_stage: Control
var _ink_curtain: PanelContainer
var _ink_curtain_tween: Tween
var _battle_entry_overlay: Control
var _westlake_ten_views_overlay: WestLakeTenViewsOverlay
var _pending_westlake_backdrop: String = ""
var _restoring_save_snapshot: bool = false
var _pending_hangzhou_post_story_id: String = ""
var _chengdu_chronicle_overlay: ChengduChronicleOverlay
var _open_chengdu_overlay_after_city_load: bool = false
var _pending_bashu_backdrop: String = ""
var _pending_chengdu_post_story_id: String = ""
var _open_city_overlay_tab_after_load: String = "views"
var _viewed_theatre_ids: Dictionary = {}
var _open_westlake_overlay_after_city_load: bool = false
var _home_guide_overlay: Chapter1HomeGuideOverlay
var _ten_stages_overlay: PanelContainer
var _month_event_overlay: XiakeMonthEventOverlay
var _month_almanac_overlay: PanelContainer
var _month_drill_overlay: PanelContainer
var _month_graduation_overlay: PanelContainer
var _battle_report_overlay: PanelContainer
var _legacy_hall_overlay: PanelContainer
var _pending_serendipity_enc: Dictionary = {}
var _summary_auto_shown_run: String = ""
var legacy_path: String = Chapter1NgPlus.LEGACY_PATH
var _pending_ngplus_journey: bool = false
var _human_duel_formal: bool = false
var _wentian_formal: bool = false
var _ch2_from_campaign: bool = false
var _tower_from_campaign: bool = false
var _tower_run: Dictionary = {}
var _active_city_host: Control
var _active_city_id: String = ""
var _city_from_campaign: bool = false
var _pending_post_city: String = ""
var city_save_prefix: String = "user://shu"
var save_slots_dir: String = "user://shu_chapter1_slots"
var _title_debug_mode: bool = false
var _known_martial_keys: Array[String] = []


func _reset_martial_snapshot() -> void:
	if _session == null:
		_known_martial_keys = []
		return
	_known_martial_keys = Chapter1BuildSystem.snapshot_unlocked_martial_keys(_snapshot(), false)


func _sync_and_announce_martial_unlocks() -> Array[Dictionary]:
	if _session == null or _view_mode != "game":
		return []
	var st_val: Variant = _session.get("state")
	if not (st_val is Dictionary) or (st_val as Dictionary).is_empty():
		return []
	var newly := Chapter1BuildSystem.sync_newly_unlocked_skills(st_val as Dictionary, _known_martial_keys, false)
	_known_martial_keys = Chapter1BuildSystem.snapshot_unlocked_martial_keys(st_val as Dictionary, false)
	if not newly.is_empty():
		var names: Array[String] = []
		for item: Dictionary in newly:
			var nm := str(item.get("label", ""))
			if bool(item.get("auto_equipped", false)) and str(item.get("kind", "")) == "skill":
				nm += "(已入匣)"
			names.append("「%s」" % nm)
		WuxiaUiSfx.play(self, "style_awaken", -5.0)
		_set_status("★ 习得新武学：%s！" % "、".join(names), false)
		if _store != null and bool(_session.call("can_save")):
			_store.call("save_session", _session)
	return newly


func _set_title_debug_mode(enabled: bool) -> void:
	if _title_debug_mode == enabled:
		return
	_title_debug_mode = enabled
	_render()


func _init() -> void:
	edition_label = "v0.5.0 · 蜀山三日"
	save_base_dir = "user://shu_chapter1"
	catalog_path = "res://games/chapter1_catalog.json"
	resident_heights = {
		"he_shouchuan": 1.48,
		"liu_zhiheng": 1.43,
		"luo_songnian": 1.46,
		"su_ahe": 1.24,
		"zhou_xiaoman": 1.11,
	}
	court_illustration = preload("res://assets/art/tinglan/court-portrait.webp")
	var jiang_glb := "res://assets/art/" + "sword_jiang/" + "study.glb"
	if not OS.has_feature("web") and ResourceLoader.exists(jiang_glb):
		jiang_battle_model = load(jiang_glb) as PackedScene
	bridge_stage = StoneBridgeHd2dStage
	wooden_courtyard_stage = CourtyardWoodenHd2dStage
	trial_stage = BambooTrialHd2dStage
	for flag_name: String in V274_TRUE_FLAGS:
		set(flag_name, true)


func _ready() -> void:
	_install_compact_landscape_scale()
	_atmosphere = Chapter1Atmosphere.new()
	_atmosphere.name = "Chapter1Atmosphere"
	add_child(_atmosphere)
	_atmosphere.setup(self, Callable(self, "_atmosphere_attention_busy"))
	_atmosphere.status_hint.connect(func(msg: String) -> void: _set_status(msg, false))

	_tea_ctrl = Chapter1TeaController.new()
	_tea_ctrl.name = "Chapter1TeaController"
	add_child(_tea_ctrl)
	_tea_ctrl.setup(self)
	_tea_ctrl.inspect_finished.connect(_on_tea_memory_finished)

	_music_director = WuxiaMusicDirector.new()
	_music_director.name = "WuxiaMusicDirector"
	add_child(_music_director)
	WuxiaPlaytestTelemetry.record_session_start()
	_ambient_soundscape = WuxiaAmbientSoundscape.new()
	_ambient_soundscape.name = "WuxiaAmbientSoundscape"
	add_child(_ambient_soundscape)
	var init_st: Dictionary = WuxiaSettingsStore.load_settings()
	_ambient_soundscape.apply_volume_linear(float(init_st.get("ambient_volume", 0.75)))
	_ensure_fps_hud_badge()
	_sync_graphics_settings(init_st)

	var city_poll := Timer.new()
	city_poll.name = "CityTreasurePoll"
	city_poll.wait_time = 0.35
	city_poll.autostart = true
	city_poll.timeout.connect(_poll_city_treasure_layer)
	add_child(city_poll)

	super._ready()
	call_deferred("_prefetch_sword_arts_web")
	call_deferred("_prefetch_voice_manifest_web")


func _prefetch_sword_arts_web() -> void:
	if not OS.has_feature("web") or DisplayServer.get_name() == "headless":
		return
	# Defer background sword_arts.pck streaming by 2.5s so opening audio/voice manifests and first OST/voice clip get 100% bandwidth.
	if get_node_or_null("SwordArtsDeferTimer") != null:
		return
	var t := Timer.new()
	t.name = "SwordArtsDeferTimer"
	t.one_shot = true
	t.wait_time = 2.5
	t.timeout.connect(func() -> void:
		if is_instance_valid(t):
			t.queue_free()
		if is_inside_tree():
			CityPackStreamer.prefetch_sword_arts_pack(self)
	)
	add_child(t)
	t.start()


func _prefetch_voice_manifest_web() -> void:
	WuxiaVoiceStreamer.prefetch_manifest(self)


static func _sharpen_font_file(ff: FontFile, embolden_strength: float = 0.11) -> void:
	if ff == null:
		return
	ff.hinting = TextServer.HINTING_NORMAL
	ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	ff.set_embolden(0, embolden_strength)


func _make_theme() -> Theme:
	var t := super._make_theme()
	var primary := load(FONT_PATH) as FontFile
	if primary != null:
		_sharpen_font_file(primary)
		var composite := primary.duplicate() as FontFile
		_sharpen_font_file(composite)
		var fallbacks: Array[Font] = []
		for path: String in [
			"res://assets/fonts/ShuChapter1Serif.otf",
			"res://assets/fonts/ShuCultivationSwordSerif.ttf",
			"res://assets/fonts/ShuDemoSerif.ttf",
			"res://assets/fonts/ShuDialogueLabSerif.ttf",
			"res://assets/fonts/ShuHangzhouSerif.ttf",
			"res://assets/fonts/ShuChengduDistrictSerif.ttf",
			"res://assets/fonts/ShuFirstJourneySerif.ttf",
		]:
			if ResourceLoader.exists(path):
				var f := load(path) as Font
				if f != null:
					if f is FontFile:
						_sharpen_font_file(f as FontFile)
					fallbacks.append(f)
		var sys_font := SystemFont.new()
		sys_font.font_names = PackedStringArray([
			"PingFang SC", "Hiragino Maru Gothic ProN", "Noto Sans CJK SC",
			"Source Han Sans SC", "Microsoft YaHei", "sans-serif",
		])
		fallbacks.append(sys_font)
		composite.fallbacks = fallbacks
		t.default_font = composite
	return t


func _create_session(pack: Dictionary) -> RefCounted:
	if not _is_chapter_pack(pack):
		return super._create_session(pack)
	var session := Chapter1Session.new()
	_configure_wooden_session(session)
	session.enable_trial_study = trial_corridor_study
	session.archive_trial_review = trial_archive_review
	session.report_trial_knot = trial_knot_cue
	session.enable_practice_preparation = first_trial_preparation
	return session


func _create_town_walker() -> Control:
	return Chapter1TownWalker.new()


func _atmosphere_attention_busy() -> bool:
	if is_instance_valid(_active_city_host):
		return true
	if _view_mode != "game" or _session == null:
		return _view_mode != "library" or _show_all_chapters or is_instance_valid(_formation) or is_instance_valid(_build_overlay) or is_instance_valid(_home_guide_overlay)
	if is_instance_valid(_formation) or is_instance_valid(_summary_overlay) or is_instance_valid(_build_overlay) or is_instance_valid(_slice_finale_overlay) or is_instance_valid(_story_theatre_overlay) or is_instance_valid(_home_guide_overlay) or (_tea_ctrl != null and _tea_ctrl.is_reader_open()):
		return true
	if not _confirmation.is_empty() or _is_performing() or _is_quest_active():
		return true
	return str(_snapshot().get("phase", "")) != "ready"


func _render() -> void:
	if _atmosphere != null:
		_atmosphere.park_stages()
	super._render()
	WuxiaUiPolish.decorate_screen(_screen, _current_pack() if _session != null else _featured_pack(), _session)
	_sync_music_suite()
	if _view_mode != "game" or _session == null:
		_xiake_stage = null
		if _view_mode == "library" and not _show_all_chapters and is_instance_valid(_screen):
			if not _title_debug_mode and not _featured_pack().is_empty():
				_mount_release_title_screen()
			elif _atmosphere != null:
				var cover_surf := _screen.find_child("CoverLiveSurface", true, false) as Control
				if cover_surf != null:
					_atmosphere.attach_to_surface("tingyu_corridor", cover_surf, 1)
		_raise_active_overlays()
		return
	var state := _snapshot()
	var scene_id := str(state.get("scene", ""))
	if not _pending_post_city.is_empty() and str(state.get("phase", "")) == "ready" and not is_instance_valid(_active_city_host):
		var target_city := _pending_post_city
		_pending_post_city = ""
		_open_city_host(target_city, true)
		return
	if (_is_xiake_cultivation_active() or _is_tea_walk_active() or _is_shanxia_town_active()) and is_instance_valid(_screen):
		if is_instance_valid(_body_margin):
			for m_side: String in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
				_body_margin.add_theme_constant_override(m_side, 0)
		var page_l := _screen.find_child("PageLayout", true, false) as BoxContainer
		if page_l != null:
			page_l.add_theme_constant_override("separation", 0)
		var legacy_drawer := _screen.find_child("SystemMenuDrawer", true, false) as Control
		if legacy_drawer != null and legacy_drawer.get_parent() != _screen:
			legacy_drawer.reparent(_screen, false)
		var legacy_hdr := _screen.find_child("HeaderPanel", true, false) as Control
		if legacy_hdr != null:
			if legacy_hdr.get_parent() != null:
				legacy_hdr.get_parent().remove_child(legacy_hdr)
			legacy_hdr.queue_free()
		if _system_menu_open:
			_position_system_menu.call_deferred()
	else:
		_inject_left_build_summary_card(state)
		_post_render_cultivation(state)
		var ch1_pre := _session as Chapter1Session
		if ch1_pre != null and ch1_pre.is_slice_mode() and not ch1_pre.is_journey_mode() and not _is_quest_active() and is_instance_valid(_left_column):
			if _left_column.get_node_or_null("SliceTrackerPanel") == null:
				var s_card := Chapter1SliceDirector.build_slice_tracker_card(
					state,
					_input_busy or _is_performing() or str(state.get("phase", "")) != "ready",
					_on_slice_quick_advance
				)
				_left_column.add_child(s_card)
				_left_column.move_child(s_card, 0)

	# Attach persistent live atmosphere/ambient-life stage into _scene_surface
	if _atmosphere != null and is_instance_valid(_scene_surface):
		_atmosphere.attach_to_surface(scene_id, _scene_surface, int(state.get("slot", 0)))
		var s_season := XiakeSeasonalWeather.season_for_state(state)
		_atmosphere.set_season(s_season if (XiakeMonthDirector.is_year_mode(state) or XiakeMonthDirector.is_month_mode(state)) else "")

	# Show Uncle Yu Guantao dynamically in mountain_gate when present
	if scene_id == "mountain_gate" and is_instance_valid(_scene_surface):
		_maybe_add_guantao_actor()

	# Attach procedural amber tea-fill surfaces on tea.sword_terrace ending stage (legacy 2-col view only)
	if scene_id == "tea.sword_terrace" and not _is_tea_walk_active() and _tea_ctrl != null and is_instance_valid(_scene_surface):
		_tea_ctrl.attach_cup_tea_fills(_scene_surface, state.get("flags", {}))

	# Launch Courtyard Real-Human Skirmish or Wentian Boss Skirmish if active in session
	var ch1 := _session as Chapter1Session
	if ch1 != null and ch1.is_wentian_boss_active() and not is_instance_valid(_formation):
		_open_wentian_boss_view(ch1.wentian_boss_board, true)
		return
	if ch1 != null and ch1.is_courtyard_human_active() and not is_instance_valid(_formation):
		_open_courtyard_human_view(ch1.courtyard_human_board, true)
		return

	# Auto-open Slice Finale or Three-Day Summary when milestone reached in ready phase
	if ch1 != null and str(state.get("phase", "")) == "ready" and not _is_quest_active() and not is_instance_valid(_formation):
		var flags_now: Dictionary = state.get("flags", {})
		if ch1.is_slice_mode() and not ch1.is_journey_mode() and bool(flags_now.get("wentian_boss_won", false)) and not bool(flags_now.get("slice_finale_seen", false)):
			ch1.state["flags"]["slice_finale_seen"] = true
			_open_slice_finale()
			return
		var run_id := str(state.get("run_id", ""))
		if ch1.is_three_day_milestone_reached() and not bool(flags_now.get("slow_roam_mode", false)) and _summary_auto_shown_run != run_id:
			_summary_auto_shown_run = run_id
			_open_three_day_summary()
	_raise_active_overlays()


func _raise_active_overlays() -> void:
	for ov: Variant in [_century_park_stage, _summary_overlay, _ch2_overlay, _tower_overlay, _puzzle_overlay, _daily_trial_overlay, _sandbox_arena_overlay, _ch3_overlay, _achievements_overlay, _settings_overlay, _ending_gallery_overlay, _stroll_overlay, _minigame_overlay, _build_overlay, _codex_overlay, _song_grand_map_overlay, _cast_dossier_overlay, _save_overlay, _westlake_ten_views_overlay, _chengdu_chronicle_overlay, _slice_finale_overlay, _battle_report_overlay, _month_graduation_overlay, _legacy_hall_overlay, _month_almanac_overlay, _month_drill_overlay, _month_event_overlay, _story_theatre_overlay, _promise_camp_stage, _home_guide_overlay]:
		if ov is Control and is_instance_valid(ov) and (ov as Control).get_parent() == self:
			move_child(ov as Control, -1)
	if is_instance_valid(_fps_hud_badge) and _fps_hud_badge.visible and _fps_hud_badge.get_parent() == self:
		move_child(_fps_hud_badge, -1)
	_sync_fps_hud_badge_layout()


func _mount_release_title_screen() -> void:
	if not is_instance_valid(_screen):
		return
	var existing := _screen.get_node_or_null("XiakeReleaseTitleScreen")
	if existing != null:
		existing.queue_free()

	var scene_bg := _screen.find_child("SceneBackground", true, false) as TextureRect
	var cover_tex: Texture2D = scene_bg.texture if scene_bg != null else null
	var cont_btn := _screen.find_child("PackContinueButton_0", true, false) as Button
	var save_lbl := _screen.find_child("FirstChapterSave", true, false) as Label
	var has_slot_save := false
	for slot_i: int in [1, 2, 3]:
		if FileAccess.file_exists("%s/slot_%d.json" % [save_slots_dir, slot_i]):
			has_slot_save = true
			break
	var has_cont := (cont_btn != null) or has_slot_save
	var cont_sum := ""
	if save_lbl != null and not save_lbl.text.strip_edges().is_empty():
		cont_sum = save_lbl.text.strip_edges()
	elif has_slot_save:
		cont_sum = "读取已保存的江湖卷宗"

	var leg := Chapter1NgPlus.load_legacy(legacy_path)
	var clears := int(leg.get("clears", 0))
	var m_clears := int(leg.get("month_clears", 0))
	var leg_badge := ""
	if clears > 0:
		leg_badge = "已通关 %d 周目 · 功业传承已启" % clears
	elif m_clears > 0:
		leg_badge = "一月功业 %d 局 · 最高 %d 分" % [m_clears, int(leg.get("month_best_score", 0))]

	var rel_confirm: Control = _build_confirmation_panel("ReleaseConfirmation") if not _confirmation.is_empty() else null
	var rel := XiakeReleaseTitleScreen.new()
	_screen.add_child(rel)
	var on_continue_cb := func() -> void:
		if is_instance_valid(cont_btn):
			cont_btn.pressed.emit()
		else:
			_open_save_overlay()
	rel.setup({
		"cover_tex": cover_tex,
		"has_continue": has_cont,
		"continue_summary": cont_sum,
		"legacy_badge": leg_badge,
		"equipped_title": ShushanAchievementsDirector.equipped_title_label(),
		"music_label": _music_director.music_button_label() if _music_director != null else "清音：开",
		"confirm_ctrl": rel_confirm,
		"on_continue": on_continue_cb,
		"on_start_journey": _request_full_journey_start,
		"on_start_prologue": _request_prologue_slice_start,
		"on_start_year": _request_year_cultivation_start,
		"on_open_save": _open_save_overlay,
		"on_open_codex": _open_codex_overlay,
		"on_open_world_map": func() -> void: _open_song_grand_map_overlay(),
		"on_open_cast": func() -> void: _open_cast_dossier_overlay(),
		"on_open_achievements": _open_achievements_overlay,
		"on_open_ending_gallery": func() -> void: _open_ending_gallery(false, "banter"),
		"on_open_settings": _open_settings_overlay,
		"on_open_guide": func() -> void: _open_home_guide(0),
		"on_toggle_music": _on_toggle_music,
		"on_enter_century_park": _open_century_park,
		"on_enter_debug": func() -> void: _set_title_debug_mode(true),
		"on_settings_changed": func() -> void: _on_settings_changed(WuxiaSettingsStore.load_settings()),
	})
	if _atmosphere != null and rel.get_live_surface() != null:
		_atmosphere.attach_to_surface("tingyu_corridor", rel.get_live_surface(), 1)


func _build_header() -> PanelContainer:
	var header := super._build_header()
	var top_row := header.find_child("HeaderTopRow", true, false) as HBoxContainer
	if _view_mode == "library" and not _featured_pack().is_empty() and not _show_all_chapters and top_row != null:
		var htitle_lib := header.find_child("HeaderTitle", true, false) as Label
		if htitle_lib != null:
			htitle_lib.text = "蜀 · 蜀山三日"
			htitle_lib.add_theme_font_size_override("font_size", 24)
		var sub_badge := Label.new()
		sub_badge.name = "LibraryHeaderSubtitle"
		sub_badge.text = "完整江湖 · 蜀山×双城×战棋"
		sub_badge.add_theme_font_size_override("font_size", 15)
		sub_badge.add_theme_color_override("font_color", Color("#336255"))
		sub_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		top_row.add_theme_constant_override("separation", 5)
		top_row.add_child(sub_badge)
		var eq_hdr_t := ShushanAchievementsDirector.equipped_title_label()
		if not eq_hdr_t.is_empty():
			var eq_hdr_p := PanelContainer.new()
			eq_hdr_p.name = "EquippedTitleHeaderBadge"
			eq_hdr_p.add_theme_stylebox_override("panel", _panel_style(Color("#7a271d"), Color("#d8b666"), 6, 1, 5))
			var eq_hdr_l := _make_label("「%s」" % eq_hdr_t, 14, Color("#fff3cf"), false)
			eq_hdr_p.add_child(eq_hdr_l)
			top_row.add_child(eq_hdr_p)

		var lib_locked := not _confirmation.is_empty() or _input_busy
		var rel_back_btn := _make_button("← 返回发行首页", "ReturnToReleaseTitleButton", func() -> void: _set_title_debug_mode(false), lib_locked)
		rel_back_btn.focus_mode = Control.FOCUS_ALL
		rel_back_btn.custom_minimum_size.y = 34
		rel_back_btn.add_theme_font_size_override("font_size", 15)
		rel_back_btn.add_theme_stylebox_override("normal", _panel_style(Color("#74281f"), Color("#ffd678"), 5, 1, 8))
		rel_back_btn.add_theme_stylebox_override("hover", _panel_style(Color("#8f3328"), Color("#ffe596"), 5, 1, 8))
		for rcn: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			rel_back_btn.add_theme_color_override(rcn, Color("#fff8e4"))
		top_row.add_child(rel_back_btn)

		var lib_spacer := Control.new()
		lib_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_row.add_child(lib_spacer)

		if _music_director != null:
			var m_lib_btn := _make_button(_music_director.music_button_label(), "LibraryMusicToggle", _on_toggle_music, lib_locked)
			m_lib_btn.focus_mode = Control.FOCUS_ALL
			m_lib_btn.custom_minimum_size.y = 32
			m_lib_btn.add_theme_font_size_override("font_size", 15)
			top_row.add_child(m_lib_btn)

		var g_lib_btn := _make_button("新手引导[H]", "OpenHomeGuideHeaderButton", func() -> void: _open_home_guide(0), lib_locked)
		g_lib_btn.focus_mode = Control.FOCUS_ALL
		g_lib_btn.custom_minimum_size.y = 32
		g_lib_btn.add_theme_font_size_override("font_size", 15)
		g_lib_btn.add_theme_stylebox_override("normal", _panel_style(Color("#255849"), Color("#d8b666"), 5, 1, 6))
		g_lib_btn.add_theme_stylebox_override("hover", _panel_style(Color("#31705d"), Color("#ffe596"), 5, 1, 6))
		for gcn: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			g_lib_btn.add_theme_color_override(gcn, Color("#fff8e4"))
		top_row.add_child(g_lib_btn)

		var b_lib_btn := _make_button("剑心配装[K]", "LibraryBuildHeaderButton", func() -> void: _open_build_overlay(true), lib_locked)
		b_lib_btn.focus_mode = Control.FOCUS_ALL
		b_lib_btn.custom_minimum_size.y = 32
		b_lib_btn.add_theme_font_size_override("font_size", 15)
		top_row.add_child(b_lib_btn)

		var c_lib_btn := _make_button("风物志[J]", "OpenCodexHeaderButton", _open_codex_overlay, lib_locked)
		c_lib_btn.focus_mode = Control.FOCUS_ALL
		c_lib_btn.custom_minimum_size.y = 32
		c_lib_btn.add_theme_font_size_override("font_size", 15)
		top_row.add_child(c_lib_btn)

		var cast_lib_btn := _make_button("人物志[P]", "OpenCastDossierButton", func() -> void: _open_cast_dossier_overlay(), lib_locked)
		cast_lib_btn.focus_mode = Control.FOCUS_ALL
		cast_lib_btn.custom_minimum_size.y = 32
		cast_lib_btn.add_theme_font_size_override("font_size", 15)
		top_row.add_child(cast_lib_btn)

		var map_lib_btn := _make_button("山河舆图", "OpenSongGrandMapHeaderButton", func() -> void: _open_song_grand_map_overlay(), lib_locked)
		map_lib_btn.focus_mode = Control.FOCUS_ALL
		map_lib_btn.custom_minimum_size.y = 32
		map_lib_btn.add_theme_font_size_override("font_size", 15)
		map_lib_btn.tooltip_text = "展开手绘×写实宋代山河大地图，总览蜀山、成都、三峡与临安并一键启程"
		top_row.add_child(map_lib_btn)

		var park_lib_btn := _make_button("世纪公园", "OpenCenturyParkHeaderButton", _open_century_park, lib_locked)
		park_lib_btn.focus_mode = Control.FOCUS_ALL
		park_lib_btn.custom_minimum_size.y = 32
		park_lib_btn.add_theme_font_size_override("font_size", 15)
		park_lib_btn.add_theme_stylebox_override("normal", _panel_style(Color("#1f5a47"), Color("#d8b666"), 5, 1, 7))
		park_lib_btn.add_theme_stylebox_override("hover", _panel_style(Color("#277059"), Color("#ffe596"), 5, 1, 7))
		for pcn: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			park_lib_btn.add_theme_color_override(pcn, Color("#fff8e4"))
		top_row.add_child(park_lib_btn)

		var s_lib_btn := _make_button("存档簿[F5]", "OpenSaveBookHeaderButton", _open_save_overlay, lib_locked)
		s_lib_btn.focus_mode = Control.FOCUS_ALL
		s_lib_btn.custom_minimum_size.y = 32
		s_lib_btn.add_theme_font_size_override("font_size", 15)
		top_row.add_child(s_lib_btn)

		var ach_lib_btn := _make_button("功业碑", "OpenAchievementsHeaderButton", _open_achievements_overlay, lib_locked)
		ach_lib_btn.focus_mode = Control.FOCUS_ALL
		ach_lib_btn.custom_minimum_size.y = 32
		ach_lib_btn.add_theme_font_size_override("font_size", 15)
		top_row.add_child(ach_lib_btn)

		var set_lib_btn := _make_button("设置", "OpenSettingsHeaderButton", _open_settings_overlay, lib_locked)
		set_lib_btn.focus_mode = Control.FOCUS_ALL
		set_lib_btn.custom_minimum_size.y = 32
		set_lib_btn.add_theme_font_size_override("font_size", 15)
		top_row.add_child(set_lib_btn)

		if _catalog.size() > 1:
			var cat_btn := _make_button("旧版篇章", "LibraryCatalogHeaderButton", _open_chapter_catalog.bind(true), lib_locked)
			cat_btn.focus_mode = Control.FOCUS_ALL
			cat_btn.custom_minimum_size.y = 32
			cat_btn.add_theme_font_size_override("font_size", 15)
			top_row.add_child(cat_btn)
		return header

	if _view_mode != "game" or _session == null or not _is_chapter_pack(_current_pack()):
		return header
	if top_row == null:
		return header

	# Update title to 《两盏茶》 upon completing the sidequest while still on terrace
	var flags: Dictionary = _snapshot().get("flags", {})
	if bool(flags.get("tea_active", false)) and bool(flags.get("tea_quest_complete", false)):
		var htitle := header.find_child("HeaderTitle", true, false) as Label
		if htitle != null:
			htitle.text = "《两盏茶》"

	var locked := _input_busy or _is_performing() or is_instance_valid(_formation)
	if _atmosphere != null:
		var weather_btn := _make_button("天色：" + _atmosphere.weather_label(), "Chapter1WeatherToggle", _on_toggle_weather, locked)
		weather_btn.focus_mode = Control.FOCUS_ALL
		top_row.add_child(weather_btn)

		var audio_label := "雨声：开" if _atmosphere.audio_enabled else "雨声：关"
		var audio_btn := _make_button(audio_label, "Chapter1AmbientAudioToggle", _on_toggle_ambient_audio, locked)
		audio_btn.focus_mode = Control.FOCUS_ALL
		top_row.add_child(audio_btn)

	if _music_director != null:
		var music_btn := _make_button(_music_director.music_button_label(), "Chapter1MusicToggle", _on_toggle_music, locked)
		music_btn.focus_mode = Control.FOCUS_ALL
		top_row.add_child(music_btn)

	if _session is Chapter1Session and not _is_quest_active():
		var prof_hdr := Chapter1BuildSystem.compute_combat_profile(_snapshot(), false)
		var build_txt := "剑心行囊●" if int(prof_hdr.get("insight_available", 0)) > 0 else "剑心行囊"
		var build_btn := _make_button(build_txt, "Chapter1BuildButton", _on_open_campaign_build_pressed, locked)
		build_btn.focus_mode = Control.FOCUS_ALL
		build_btn.tooltip_text = "打开「剑心·行囊」：点亮周天经脉穴位、执持随身名剑信物、查看战场药散与战前四式配招（快捷键 K）"
		top_row.add_child(build_btn)

		var summary_btn := _make_button("三日行记", "Chapter1SummaryButton", _open_three_day_summary, locked)
		summary_btn.focus_mode = Control.FOCUS_ALL
		top_row.add_child(summary_btn)

		var codex_btn := _make_button("风物志[J]", "OpenCodexHeaderButton", _open_codex_overlay, locked)
		codex_btn.focus_mode = Control.FOCUS_ALL
		top_row.add_child(codex_btn)

		var cast_btn := _make_button("人物志[P]", "OpenCastDossierButton", func() -> void: _open_cast_dossier_overlay(), locked)
		cast_btn.focus_mode = Control.FOCUS_ALL
		top_row.add_child(cast_btn)

		var gmap_btn := _make_button("山河舆图", "OpenSongGrandMapHeaderButton", func() -> void: _open_song_grand_map_overlay(), locked)
		gmap_btn.focus_mode = Control.FOCUS_ALL
		top_row.add_child(gmap_btn)

		var save_book_btn := _make_button("存档簿[F5]", "OpenSaveBookHeaderButton", _open_save_overlay, locked)
		save_book_btn.focus_mode = Control.FOCUS_ALL
		top_row.add_child(save_book_btn)
	top_row.add_theme_constant_override("separation", 5)
	for hchild: Node in top_row.get_children():
		if hchild is Button:
			(hchild as Button).add_theme_font_size_override("font_size", 16)
	_declutter_header(top_row)
	header.custom_minimum_size.y = 66
	return header


const HEADER_SEAL_BUTTONS := ["Chapter1BuildButton", "OpenCodexHeaderButton", "OpenSaveBookHeaderButton"]
var _system_menu_open := false


## 河洛式顶栏：只留时辰签 + 精力/心情 + 三枚印章 + ◆ 菜单，其余收进 SystemMenuDrawer。
func _declutter_header(top_row: HBoxContainer) -> void:
	var state := _snapshot()
	var moved: Array[Button] = []
	for ch: Node in top_row.get_children():
		if ch is Button and str(ch.name) not in HEADER_SEAL_BUTTONS:
			moved.append(ch as Button)
	# Lantern clock chip styling
	for ch2: Node in top_row.get_children():
		if ch2 is Label:
			(ch2 as Label).add_theme_color_override("font_color", Color("#8a392c"))
			(ch2 as Label).add_theme_font_size_override("font_size", 18)
			(ch2 as Label).text = "◆ " + (ch2 as Label).text
			(ch2 as Label).name = "LanternClockLabel"
			break
	var mini := VBoxContainer.new()
	mini.name = "HeaderVitalsBox"
	mini.visible = get_viewport_rect().size.x >= 1120.0
	mini.add_theme_constant_override("separation", 2)
	mini.custom_minimum_size.x = 150
	for pair: Array in [["精力", "energy", Color("#5B9B91")], ["心情", "mood", Color("#D08A5A")]]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		var lbl := _make_label("%s %d" % [str(pair[0]), int(state.get("stats", {}).get(str(pair[1]), 0))], 15, INK, false)
		lbl.custom_minimum_size.x = 58
		row.add_child(lbl)
		var bar := ProgressBar.new()
		bar.name = "HeaderVital_" + str(pair[1])
		bar.custom_minimum_size = Vector2(84, 9)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.show_percentage = false
		bar.max_value = 100
		bar.value = int(state.get("stats", {}).get(str(pair[1]), 0))
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color("#e3d8c2")
		bg.set_corner_radius_all(4)
		var fg := StyleBoxFlat.new()
		fg.bg_color = pair[2]
		fg.set_corner_radius_all(4)
		bar.add_theme_stylebox_override("background", bg)
		bar.add_theme_stylebox_override("fill", fg)
		row.add_child(bar)
		mini.add_child(row)
	top_row.add_child(mini)
	var clock_lbl := top_row.get_node_or_null("LanternClockLabel")
	if clock_lbl != null:
		top_row.move_child(mini, clock_lbl.get_index() + 1)

	var drawer := PanelContainer.new()
	drawer.name = "SystemMenuDrawer"
	drawer.top_level = true
	drawer.z_index = 60
	drawer.visible = _system_menu_open
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color("#f7f1e3")
	ds.border_color = Color("#8e7952")
	ds.set_border_width_all(2)
	ds.set_corner_radius_all(6)
	ds.set_content_margin_all(10)
	ds.shadow_color = Color(0, 0, 0, 0.25)
	ds.shadow_size = 6
	drawer.add_theme_stylebox_override("panel", ds)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 5)
	drawer.add_child(dv)
	dv.add_child(_make_label("系统菜单 · Esc 合上", 17, TEAL, false))
	for b: Button in moved:
		b.reparent(dv, false)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(220, 34)
	top_row.add_child(drawer)

	var gear := _make_button("◆ 菜单", "SystemMenuButton", _toggle_system_menu)
	gear.focus_mode = Control.FOCUS_ALL
	gear.add_theme_font_size_override("font_size", 16)
	gear.tooltip_text = "存读档、新开局、切换篇章、天色/雨声/清音、三日行记、今日行程、剑谱与江湖志"
	top_row.add_child(gear)
	if _system_menu_open:
		_position_system_menu.call_deferred()


func _is_story_modal_blocking() -> bool:
	return (
		is_instance_valid(_story_theatre_overlay)
		or is_instance_valid(_promise_camp_stage)
		or is_instance_valid(_ending_gallery_overlay)
		or is_instance_valid(_slice_finale_overlay)
	)


func _close_system_menu_if_open() -> void:
	if _system_menu_open:
		_toggle_system_menu()


func _toggle_system_menu() -> void:
	_system_menu_open = not _system_menu_open
	var drawer := _screen.find_child("SystemMenuDrawer", true, false) as Control if is_instance_valid(_screen) else null
	if drawer != null:
		drawer.visible = _system_menu_open
		if _system_menu_open:
			_position_system_menu()


func _position_system_menu() -> void:
	if not is_instance_valid(_screen):
		return
	var drawer := _screen.find_child("SystemMenuDrawer", true, false) as Control
	var gear := _screen.find_child("SystemMenuButton", true, false) as Control
	if drawer == null or gear == null:
		return
	drawer.reset_size()
	var w := maxf(drawer.get_combined_minimum_size().x, 240.0)
	drawer.global_position = Vector2(gear.global_position.x + gear.size.x - w, gear.global_position.y + gear.size.y + 4)


func _build_library_view() -> Control:
	var page := super._build_library_view()
	if _show_all_chapters or _featured_pack().is_empty():
		return page
	var spread := page.find_child("FirstChapterCover", true, false) as HBoxContainer
	if spread == null or spread.get_child_count() < 2:
		return page
	spread.add_theme_constant_override("separation", 16)
	var old_art := spread.get_child(0) as TextureRect
	if old_art == null:
		return page

	var frame := PanelContainer.new()
	frame.name = "CoverArtFrame"
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var fst := StyleBoxFlat.new()
	fst.bg_color = Color("#1e2d28")
	fst.border_color = Color("#8f7a54")
	fst.set_border_width_all(2)
	fst.set_corner_radius_all(8)
	fst.set_content_margin_all(3)
	frame.add_theme_stylebox_override("panel", fst)

	var surf := Control.new()
	surf.name = "CoverLiveSurface"
	surf.clip_contents = true
	surf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	surf.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(surf)

	old_art.name = "SceneBackground"
	old_art.reparent(surf, false)
	old_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Live Hero & Mentor Characters framing the central Shu mountain painting
	var cover_hero := XiakeCharacterActor.new()
	cover_hero.name = "HomeCoverHeroActor"
	cover_hero.configure("jiang", null, true)
	cover_hero.set_expression("happy", "sparkle", false, false)
	cover_hero.set_speaking(false)
	cover_hero.anchor_left = 0.05
	cover_hero.anchor_right = 0.33
	cover_hero.anchor_top = 0.38
	cover_hero.anchor_bottom = 0.80
	cover_hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover_hero.z_index = 6
	surf.add_child(cover_hero)

	var cover_mentor := XiakeCharacterActor.new()
	cover_mentor.name = "HomeCoverMentorActor"
	cover_mentor.configure("mentor", null, false)
	cover_mentor.set_expression("happy", "none", false, false)
	cover_mentor.set_speaking(false)
	cover_mentor.anchor_left = 0.66
	cover_mentor.anchor_right = 0.94
	cover_mentor.anchor_top = 0.38
	cover_mentor.anchor_bottom = 0.80
	cover_mentor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover_mentor.z_index = 6
	surf.add_child(cover_mentor)

	# Top State-Aware Welcome Onboarding Plaque
	var has_resume_save := page.find_child("PackContinueButton_0", true, false) != null
	var cover_leg := Chapter1NgPlus.load_legacy(legacy_path)
	var has_legacy_clear := int(cover_leg.get("clears", 0)) > 0 or int(cover_leg.get("month_clears", 0)) > 0
	var welcome_title := "◆ 初入蜀山 · 掌门叶知闲引路"
	var welcome_body := "初次来访？点右侧「开启完整江湖」从蜀山拜师起步，全程附七章指引与一键开战！"
	if has_legacy_clear:
		welcome_title = "◆ 功业传承已启 · 欢迎重返蜀山"
		welcome_body = "少侠已立江湖名声！可开启传承周目、直探双城悬案，或赴青城论剑塔再试剑锋。"
	elif has_resume_save:
		welcome_title = "◆ 剑心续程 · 检测到江湖存档"
		welcome_body = "山门灯火尚温！可点右侧「继续存档」续游当前进度，或重开「完整江湖」体验全七章。"

	var welcome_card := PanelContainer.new()
	welcome_card.name = "HomeWelcomeGuideCard"
	welcome_card.anchor_left = 0.02
	welcome_card.anchor_right = 0.98
	welcome_card.anchor_top = 0.02
	welcome_card.anchor_bottom = 0.02
	welcome_card.offset_top = 0.0
	welcome_card.offset_bottom = 82.0
	welcome_card.z_index = 12
	var wst := StyleBoxFlat.new()
	wst.bg_color = Color(0.08, 0.14, 0.12, 0.86)
	wst.border_color = Color("#e0bf72")
	wst.set_border_width_all(2)
	wst.set_corner_radius_all(8)
	wst.content_margin_left = 14
	wst.content_margin_right = 12
	wst.content_margin_top = 8
	wst.content_margin_bottom = 8
	welcome_card.add_theme_stylebox_override("panel", wst)

	var whbox := HBoxContainer.new()
	whbox.add_theme_constant_override("separation", 12)
	welcome_card.add_child(whbox)
	var wtxt_v := VBoxContainer.new()
	wtxt_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wtxt_v.add_theme_constant_override("separation", 3)
	whbox.add_child(wtxt_v)
	wtxt_v.add_child(_make_label(welcome_title, 17, Color("#ffd97d"), false))
	var wbody_l := _make_label(welcome_body, 14, Color("#f2f6ef"), true)
	wtxt_v.add_child(wbody_l)

	var guide_open_btn := _make_button("★ 新手玩法指南 ▶", "OpenHomeGuideButton", func() -> void: _open_home_guide(0), not _confirmation.is_empty())
	guide_open_btn.custom_minimum_size = Vector2(160, 42)
	guide_open_btn.focus_mode = Control.FOCUS_ALL
	guide_open_btn.add_theme_font_size_override("font_size", 16)
	guide_open_btn.add_theme_stylebox_override("normal", _panel_style(Color("#255849"), Color("#ffe082"), 6, 2, 8))
	guide_open_btn.add_theme_stylebox_override("hover", _panel_style(Color("#31705d"), Color("#fff2b2"), 6, 2, 8))
	for wcn: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		guide_open_btn.add_theme_color_override(wcn, Color("#fff8e4"))
	whbox.add_child(guide_open_btn)
	surf.add_child(welcome_card)

	# Bottom translucent Song-ink 3-Station Journey Ribbon (clickable into Home Guide tabs)
	var ribbon := PanelContainer.new()
	ribbon.name = "CoverSliceActRibbon"
	ribbon.anchor_left = 0.02
	ribbon.anchor_right = 0.98
	ribbon.anchor_top = 1.0
	ribbon.anchor_bottom = 1.0
	ribbon.offset_top = -104.0
	ribbon.offset_bottom = -10.0
	ribbon.mouse_filter = Control.MOUSE_FILTER_STOP
	ribbon.z_index = 12
	var rst := StyleBoxFlat.new()
	rst.bg_color = Color(0.08, 0.14, 0.12, 0.88)
	rst.border_color = Color("#d2b068")
	rst.set_border_width_all(2)
	rst.set_corner_radius_all(8)
	rst.content_margin_left = 12
	rst.content_margin_right = 12
	rst.content_margin_top = 7
	rst.content_margin_bottom = 7
	ribbon.add_theme_stylebox_override("panel", rst)

	var rvbox := VBoxContainer.new()
	rvbox.add_theme_constant_override("separation", 5)
	ribbon.add_child(rvbox)
	var r_hdr := HBoxContainer.new()
	r_hdr.add_theme_constant_override("separation", 8)
	rvbox.add_child(r_hdr)
	var r1 := _make_label("◆ 完整江湖七章一览 · 从拜入蜀山到双城终战", 15, Color("#f2d488"), false)
	r1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_hdr.add_child(r1)
	r_hdr.add_child(_make_label("点击站点查看对应指南", 13, Color("#b9d6c6"), false))

	var station_row := HBoxContainer.new()
	station_row.add_theme_constant_override("separation", 8)
	rvbox.add_child(station_row)
	for st_spec: Array in [
		[0, "一 · 蜀山拜师习剑", "立志 · 松院 · 问天", 0, "res://assets/art/xiake_ui/icon_martial.webp"],
		[1, "二 · 成都杭州游历", "坊市 · 偶遇 · 战名宿", 3, "res://assets/art/xiake_ui/icon_travel.webp"],
		[2, "三 · 战棋决战苍玄", "破罡 · 合击 · 八结局", 2, "res://assets/art/xiake_ui/sub_sword.webp"],
	]:
		var st_idx := int(st_spec[0])
		var target_tab := int(st_spec[3])
		var st_btn := _make_button("", "HomeStationBtn_%d" % st_idx, func() -> void: _open_home_guide(target_tab), not _confirmation.is_empty())
		st_btn.tooltip_text = "%s\n%s" % [str(st_spec[1]), str(st_spec[2])]
		st_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		st_btn.custom_minimum_size.y = 50
		st_btn.focus_mode = Control.FOCUS_ALL
		st_btn.add_theme_stylebox_override("normal", _panel_style(Color(0.14, 0.25, 0.21, 0.94), Color("#c69a47"), 6, 1, 6))
		st_btn.add_theme_stylebox_override("hover", _panel_style(Color(0.20, 0.34, 0.28, 0.98), Color("#ffe082"), 6, 1, 6))
		_attach_btn_visual(st_btn, str(st_spec[4]), str(st_spec[1]), str(st_spec[2]), 26, Color("#fff8e4"), Color("#c8ddd0"))
		station_row.add_child(st_btn)
	surf.add_child(ribbon)

	spread.add_child(frame)
	spread.move_child(frame, 0)
	return page


func _build_chapter_actions(pack: Dictionary) -> PanelContainer:
	var panel := super._build_chapter_actions(pack)
	if not _is_chapter_pack(pack):
		return panel
	panel.custom_minimum_size.x = 576
	panel.add_theme_stylebox_override("panel", WuxiaUiPolish.scroll_panel_style(Color("#f7f1e3"), Color("#8e7952"), 8, 2, 16, true))

	var actions := panel.get_child(0) as VBoxContainer
	actions.add_theme_constant_override("separation", 6)

	var title_lbl := actions.find_child("FirstChapterTitle", true, false) as Label
	if title_lbl != null:
		title_lbl.text = "蜀道侠客行"
		title_lbl.add_theme_font_size_override("font_size", 30)

	var leg := Chapter1NgPlus.load_legacy(legacy_path)
	var copy_lbl := actions.get_child(1) as Label
	if copy_lbl != null and pack.get("id") == "shu_chapter1":
		var m_cl := int(leg.get("month_clears", 0))
		var u_cnt := (leg.get("unlocked_endings", []) as Array).size()
		var leg_txt := ""
		if m_cl > 0:
			leg_txt = " · ★一月功业%d局(最高%d分·%d/8结局)" % [m_cl, int(leg.get("month_best_score", 0)), u_cnt]
		elif int(leg.get("clears", 0)) > 0:
			leg_txt = " · ★已通关%d周目(可继承%d文)" % [int(leg.get("clears", 0)), int(leg.get("carry_silver", 0))]
		copy_lbl.text = "2D 水墨山居与成都·杭州双城长卷 × 3D 立体六角战棋 · 完整七章江湖版" + leg_txt
		copy_lbl.add_theme_font_size_override("font_size", 16)
		copy_lbl.add_theme_color_override("font_color", Color("#336255"))

	# Remove expanding spacer so our structured 4-tier layout never pushes items off-screen
	for ch_sp: Node in actions.get_children():
		if ch_sp is Control and not (ch_sp is Container) and not (ch_sp is Label) and not (ch_sp is Button):
			ch_sp.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			ch_sp.custom_minimum_size.y = 0

	var locked := not _confirmation.is_empty()
	var start_btn := actions.find_child("PackStartButton_0", true, false) as Button
	var cont_btn := actions.find_child("PackContinueButton_0", true, false) as Button
	var save_lbl := actions.find_child("FirstChapterSave", true, false) as Label
	var old_cat_btn := actions.find_child("FirstChapterCatalog", true, false) as Button
	if old_cat_btn != null:
		old_cat_btn.hide()

	# Tier 1: Featured Complete Playable 7-Chapter Hero Card
	var slice_card := PanelContainer.new()
	slice_card.name = "PlayableSliceHeroCard"
	slice_card.add_theme_stylebox_override("panel", WuxiaUiPolish.scroll_panel_style(Color("#efe5cf"), Color("#b88e42"), 7, 2, 8, false))
	var sc_vbox := VBoxContainer.new()
	sc_vbox.add_theme_constant_override("separation", 4)
	slice_card.add_child(sc_vbox)

	var sc_hdr := HBoxContainer.new()
	sc_hdr.add_theme_constant_override("separation", 8)
	sc_vbox.add_child(sc_hdr)
	var rec_pill := PanelContainer.new()
	rec_pill.add_theme_stylebox_override("panel", _panel_style(Color("#74281f"), Color("#ffd678"), 4, 1, 3))
	var rec_lbl := _make_label("★ 新手首推 · 完整主线", 13, Color("#fff8e4"), false)
	rec_pill.add_child(rec_lbl)
	sc_hdr.add_child(rec_pill)
	var sc_hint := _make_label("点下方红金按钮即从拜师起步", 13, Color("#255849"), false)
	sc_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	sc_hdr.add_child(sc_hint)

	# Visual 3-Step Campaign Icon Pill Trail inside PlayableSliceHeroCard
	var trail_row := HBoxContainer.new()
	trail_row.add_theme_constant_override("separation", 6)
	sc_vbox.add_child(trail_row)
	var trail_steps := [
		["res://assets/art/xiake_ui/icon_martial.webp", "1. 蜀山拜师"],
		["res://assets/art/xiake_ui/icon_travel.webp", "2. 成都·杭州"],
		["res://assets/art/xiake_ui/sub_sword.webp", "3. 苍玄终战"],
	]
	for ti: int in range(trail_steps.size()):
		var t_pill := PanelContainer.new()
		t_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_pill.add_theme_stylebox_override("panel", _panel_style(Color("#f7f1e3"), Color("#c7b185"), 5, 1, 4))
		var t_hb := HBoxContainer.new()
		t_hb.add_theme_constant_override("separation", 5)
		t_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		t_pill.add_child(t_hb)
		var itex := VisualWidgets.load_icon_tex(str(trail_steps[ti][0]))
		if itex != null:
			var itr := TextureRect.new()
			itr.texture = itex
			itr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			itr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			itr.custom_minimum_size = Vector2(18, 18)
			t_hb.add_child(itr)
		t_hb.add_child(_make_label(str(trail_steps[ti][1]), 14, Color("#2a221b"), false))
		trail_row.add_child(t_pill)
		if ti < trail_steps.size() - 1:
			var arr := _make_label("→", 15, Color("#8a3529"), false)
			trail_row.add_child(arr)

	var hero_prologue_btn := _make_button("★ 开启十章完整主线 · 溪畔夜雨 → 蜀山 → 成杭 → 雁门（全语音）", "StartPrologueSliceButton", _request_prologue_slice_start, locked)
	hero_prologue_btn.focus_mode = Control.FOCUS_ALL
	hero_prologue_btn.custom_minimum_size.y = 40
	hero_prologue_btn.add_theme_font_size_override("font_size", 17)
	var hero_box := StyleBoxFlat.new()
	hero_box.bg_color = Color("#74281f")
	hero_box.border_color = Color("#ffd678")
	hero_box.set_border_width_all(2)
	hero_box.set_corner_radius_all(6)
	hero_box.set_content_margin_all(7)
	hero_prologue_btn.add_theme_stylebox_override("normal", hero_box)
	var hero_hover := hero_box.duplicate() as StyleBoxFlat
	hero_hover.bg_color = Color("#8f3328")
	hero_prologue_btn.add_theme_stylebox_override("hover", hero_hover)
	for cname: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		hero_prologue_btn.add_theme_color_override(cname, Color("#fff8e4"))
	sc_vbox.add_child(hero_prologue_btn)

	var sub_campaign_row := HBoxContainer.new()
	sub_campaign_row.add_theme_constant_override("separation", 6)
	sc_vbox.add_child(sub_campaign_row)

	if cont_btn != null:
		cont_btn.reparent(sub_campaign_row, false)
		cont_btn.text = "继续存档"
		cont_btn.custom_minimum_size.y = 33
		cont_btn.add_theme_font_size_override("font_size", 14)
		cont_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var hero_slice_btn := _make_button("四幕快速切片", "StartPlayableSliceButton", _request_playable_slice_start, locked)
	hero_slice_btn.focus_mode = Control.FOCUS_ALL
	hero_slice_btn.custom_minimum_size.y = 33
	hero_slice_btn.add_theme_font_size_override("font_size", 14)
	hero_slice_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_slice_btn.add_theme_stylebox_override("normal", _panel_style(Color("#3a5a52"), Color("#8ac0aa"), 5, 1, 5))
	hero_slice_btn.add_theme_stylebox_override("hover", _panel_style(Color("#476e64"), Color("#ffe596"), 5, 1, 5))
	for cname_s: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		hero_slice_btn.add_theme_color_override(cname_s, Color("#fff8e4"))
	sub_campaign_row.add_child(hero_slice_btn)

	var hero_journey_btn := _make_button("七章直达（跳序章）", "StartFullJourneyButton", _request_full_journey_start, locked)
	hero_journey_btn.focus_mode = Control.FOCUS_ALL
	hero_journey_btn.custom_minimum_size.y = 33
	hero_journey_btn.add_theme_font_size_override("font_size", 14)
	hero_journey_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_journey_btn.add_theme_stylebox_override("normal", _panel_style(Color("#255849"), Color("#d8b668"), 5, 1, 5))
	hero_journey_btn.add_theme_stylebox_override("hover", _panel_style(Color("#2f6e5b"), Color("#ffe596"), 5, 1, 5))
	for cname_p: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		hero_journey_btn.add_theme_color_override(cname_p, Color("#fff8e4"))
	sub_campaign_row.add_child(hero_journey_btn)

	if start_btn != null:
		start_btn.reparent(sub_campaign_row, false)
		start_btn.text = "三日自由山居"
		start_btn.custom_minimum_size.y = 33
		start_btn.add_theme_font_size_override("font_size", 14)
		start_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var st_normal := _panel_style(Color("#2f594d"), Color("#2f594d"), 5, 1, 5)
		var st_hover := _panel_style(Color("#3b6e60"), Color("#3b6e60"), 5, 1, 5)
		start_btn.add_theme_stylebox_override("normal", st_normal)
		start_btn.add_theme_stylebox_override("hover", st_hover)
		for cname2: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			start_btn.add_theme_color_override(cname2, Color("#f7f2e6"))
	if save_lbl != null:
		save_lbl.reparent(sc_vbox, false)
		save_lbl.add_theme_font_size_override("font_size", 14)

	actions.add_child(slice_card)
	actions.move_child(slice_card, 2)

	# Tier 1.5: Prominent Shushan Cultivation World & Side-Quests Direct Entry
	var shushan_card := PanelContainer.new()
	shushan_card.name = "ShushanWorldDirectCard"
	shushan_card.add_theme_stylebox_override("panel", WuxiaUiPolish.scroll_panel_style(Color("#e8f0e8"), Color("#c69a47"), 7, 2, 8, false))
	var sh_v := VBoxContainer.new()
	sh_v.add_theme_constant_override("separation", 5)
	shushan_card.add_child(sh_v)
	var sh_desc := _make_label("蜀山养成世界 · 四季十二月完整剧情 / 支线 / 传书 / 切磋茶市", 14, Color("#23493e"), true)
	sh_v.add_child(sh_desc)
	var m_start_row := HBoxContainer.new()
	m_start_row.add_theme_constant_override("separation", 6)
	sh_v.add_child(m_start_row)

	var y_start_btn := _make_button("★ 蜀山一年养成（四季十二月剧情）", "StartYearCultivationButton", _request_year_cultivation_start, locked)
	y_start_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	y_start_btn.custom_minimum_size.y = 38
	y_start_btn.add_theme_font_size_override("font_size", 15)
	var m_norm := _panel_style(Color("#7c3e18"), Color("#ffd678"), 6, 2, 6)
	var m_hov := _panel_style(Color("#994d20"), Color("#ffe69c"), 6, 2, 6)
	y_start_btn.add_theme_stylebox_override("normal", m_norm)
	y_start_btn.add_theme_stylebox_override("hover", m_hov)
	for ycn: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		y_start_btn.add_theme_color_override(ycn, Color("#fff8e4"))
	m_start_row.add_child(y_start_btn)

	var m_start_btn := _make_button("一月快养", "StartMonthCultivationButton", _request_month_cultivation_start, locked)
	m_start_btn.tooltip_text = "体验霜秋一月九旬紧凑养成"
	m_start_btn.custom_minimum_size = Vector2(88, 38)
	m_start_btn.add_theme_font_size_override("font_size", 14)
	m_start_btn.add_theme_stylebox_override("normal", _panel_style(Color("#543b1e"), Color("#ffd678"), 6, 1, 5))
	m_start_btn.add_theme_stylebox_override("hover", _panel_style(Color("#6b4c28"), Color("#ffe69c"), 6, 1, 5))
	for mcn: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		m_start_btn.add_theme_color_override(mcn, Color("#fff8e4"))
	m_start_row.add_child(m_start_btn)

	var leg_btn := _make_button("◆ 功业录", "OpenLegacyHallButton", func() -> void: _open_legacy_hall(), locked)
	leg_btn.custom_minimum_size = Vector2(84, 38)
	leg_btn.add_theme_font_size_override("font_size", 14)
	leg_btn.add_theme_stylebox_override("normal", _panel_style(Color("#3a2b1c"), Color("#ffd678"), 6, 2, 6))
	leg_btn.add_theme_stylebox_override("hover", _panel_style(Color("#543d27"), Color("#ffe69c"), 6, 2, 6))
	for lcn: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		leg_btn.add_theme_color_override(lcn, Color("#fff8e4"))
	m_start_row.add_child(leg_btn)
	var sh_row := HBoxContainer.new()
	sh_row.add_theme_constant_override("separation", 8)
	sh_v.add_child(sh_row)
	for sb_spec: Array in [
		["蜀山五景闲逛", "慢养自由世界", "OpenShushanWorldDirectButton", "stroll", Color("#255849"), Color("#31705d"), "res://assets/art/xiake_ui/icon_stroll.webp"],
		["蜀山八大支线", "传书故事直达", "OpenShushanQuestsDirectButton", "journal", Color("#7c2a22"), Color("#99362c"), "res://assets/art/xiake_ui/icon_journal.webp"],
	]:
		var tab_id := str(sb_spec[3])
		var b := _make_button("", str(sb_spec[2]), func() -> void: _enter_shushan_world(tab_id), locked)
		b.tooltip_text = "%s · %s" % [str(sb_spec[0]), str(sb_spec[1])]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 40
		var bs := StyleBoxFlat.new()
		bs.bg_color = sb_spec[4] as Color
		bs.border_color = Color("#ffd678")
		bs.set_border_width_all(2)
		bs.set_corner_radius_all(6)
		bs.set_content_margin_all(4)
		var bh := bs.duplicate() as StyleBoxFlat
		bh.bg_color = sb_spec[5] as Color
		b.add_theme_stylebox_override("normal", bs)
		b.add_theme_stylebox_override("hover", bh)
		_attach_btn_visual(b, str(sb_spec[6]), str(sb_spec[0]), str(sb_spec[1]), 24, Color("#fff8e4"), Color("#ffe596"))
		sh_row.add_child(b)
	actions.add_child(shushan_card)
	actions.move_child(shushan_card, slice_card.get_index() + 1)

	var route_strip := PanelContainer.new()
	route_strip.name = "OnboardingRouteStrip"
	route_strip.custom_minimum_size.y = 28
	var rs_style := StyleBoxFlat.new()
	rs_style.bg_color = Color("#ede3ce")
	rs_style.border_color = Color("#b89c64")
	rs_style.set_border_width_all(1)
	rs_style.set_corner_radius_all(5)
	rs_style.content_margin_left = 8
	rs_style.content_margin_right = 8
	rs_style.content_margin_top = 2
	rs_style.content_margin_bottom = 2
	route_strip.add_theme_stylebox_override("panel", rs_style)
	var rs_row := HBoxContainer.new()
	rs_row.add_theme_constant_override("separation", 6)
	route_strip.add_child(rs_row)
	rs_row.add_child(_make_label("新手速览：", 13, Color("#4a3b2a"), false))
	for step_spec: Array in [
		[0, "1.游玩路线"],
		[1, "2.核心操作"],
		[2, "3.战棋心法"],
		[3, "4.双城神兵"],
	]:
		var sp_idx := int(step_spec[0])
		var sp_btn := _make_button(str(step_spec[1]), "OnboardingStepBtn_%d" % sp_idx, func() -> void: _open_home_guide(sp_idx), locked)
		sp_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp_btn.custom_minimum_size.y = 22
		sp_btn.focus_mode = Control.FOCUS_ALL
		sp_btn.add_theme_font_size_override("font_size", 13)
		sp_btn.add_theme_stylebox_override("normal", _panel_style(Color("#f7f1e3"), Color("#b89c64"), 4, 1, 2))
		sp_btn.add_theme_stylebox_override("hover", _panel_style(Color("#fff9ea"), Color("#8a3529"), 4, 1, 2))
		for sbc: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			sp_btn.add_theme_color_override(sbc, Color("#2a221b"))
		rs_row.add_child(sp_btn)
	actions.add_child(route_strip)
	actions.move_child(route_strip, shushan_card.get_index() + 1)

	# Tier 2: Dual 2D Cities Direct Entry (Chengdu & Hangzhou)
	var city_hdr := HBoxContainer.new()
	var c_title := _make_label("双城行旅 · 二维长卷漫游", 18, INK, false)
	c_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	city_hdr.add_child(c_title)
	city_hdr.add_child(_make_label("2D 名城百人风物 · 战棋直连", 14, TEAL, false))
	actions.add_child(city_hdr)
	actions.move_child(city_hdr, route_strip.get_index() + 1)

	var city_grid := GridContainer.new()
	city_grid.name = "CityDirectGrid"
	city_grid.columns = 2
	city_grid.add_theme_constant_override("h_separation", 8)
	city_grid.add_theme_constant_override("v_separation", 5)
	actions.add_child(city_grid)
	actions.move_child(city_grid, city_hdr.get_index() + 1)

	var chengdu_btn := _make_direct_feature_btn("锦官行旅 · 成都城", "54坊 · 105街坊 · 24故事", "OpenChengduCityDirectButton", func() -> void: _open_city_host("chengdu", false), Color("#26434a"), Color("#94d2bd"), locked, "res://assets/art/xiake_ui/icon_travel.webp")
	var hangzhou_btn := _make_direct_feature_btn("临安行旅 · 杭州城", "54景 · 100街坊 · 20故事", "OpenHangzhouCityDirectButton", func() -> void: _open_city_host("hangzhou", false), Color("#243f54"), Color("#8ecae6"), locked, "res://assets/art/xiake_ui/icon_stroll.webp")
	chengdu_btn.custom_minimum_size.y = 44
	hangzhou_btn.custom_minimum_size.y = 44
	city_grid.add_child(chengdu_btn)
	city_grid.add_child(hangzhou_btn)

	var ch2_btn := _make_direct_feature_btn("第二章 · 出蜀入江湖（三关实战）", "成都 / 杭州 / 古剑坛 / 青城论剑塔", "OpenChapter2DirectButton", func() -> void: _open_chapter2_overlay(false), Color("#3b2840"), Color("#ffd27d"), locked, "res://assets/art/xiake_ui/sub_sword.webp")
	ch2_btn.custom_minimum_size.y = 44
	actions.add_child(ch2_btn)
	actions.move_child(ch2_btn, city_grid.get_index() + 1)

	# Tier 3 & 4: Streamlined collapsible drawer keeping all quick-trial nodes in tree for instant access & E2E
	var trials_drawer := VBoxContainer.new()
	trials_drawer.name = "TitleFreeTrialsDrawer"
	trials_drawer.visible = false
	trials_drawer.add_theme_constant_override("separation", 6)

	var trials_toggle := _make_button("◆ 自由试炼 / 首领单关 / 四阵演练（展开） ▶", "TitleFreeTrialsToggle", func() -> void:
		trials_drawer.visible = not trials_drawer.visible
		var tbtn := actions.find_child("TitleFreeTrialsToggle", true, false) as Button
		if tbtn != null:
			tbtn.text = "◆ 自由试炼 / 首领单关 / 四阵演练（收起）" if trials_drawer.visible else "◆ 自由试炼 / 首领单关 / 四阵演练（展开） ▶"
	, locked)
	trials_toggle.custom_minimum_size.y = 34
	trials_toggle.add_theme_font_size_override("font_size", 15)
	trials_toggle.add_theme_stylebox_override("normal", _panel_style(Color("#ebe1cc"), Color("#9a855c"), 5, 1, 6))
	trials_toggle.add_theme_stylebox_override("hover", _panel_style(Color("#f4ebd7"), Color("#b88e42"), 5, 1, 6))
	trials_toggle.add_theme_color_override("font_color", Color("#4a3b2a"))
	actions.add_child(trials_toggle)
	actions.move_child(trials_toggle, ch2_btn.get_index() + 1)
	actions.add_child(trials_drawer)
	actions.move_child(trials_drawer, trials_toggle.get_index() + 1)

	var trials_scroll := ScrollContainer.new()
	trials_scroll.name = "TitleFreeTrialsScroll"
	trials_scroll.custom_minimum_size = Vector2(0, 204)
	trials_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	trials_drawer.add_child(trials_scroll)

	var trials_inner := VBoxContainer.new()
	trials_inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	trials_inner.add_theme_constant_override("separation", 5)
	trials_scroll.add_child(trials_inner)

	var direct_hdr := HBoxContainer.new()
	var d_title := _make_label("核心模块独立直达", 17, INK, false)
	d_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	direct_hdr.add_child(d_title)
	direct_hdr.add_child(_make_label("试炼全开 · 即点即玩", 14, TEAL, false))
	trials_inner.add_child(direct_hdr)

	var featured_grid := GridContainer.new()
	featured_grid.name = "FeaturedTrialsGrid"
	featured_grid.columns = 2
	featured_grid.add_theme_constant_override("h_separation", 8)
	featured_grid.add_theme_constant_override("v_separation", 5)
	trials_inner.add_child(featured_grid)

	var sandbox_btn := _make_direct_feature_btn(
		"★ 自由演武沙盘",
		"11景×3同门×5敌阵自选",
		"OpenSandboxArenaBtn",
		_open_sandbox_arena_overlay,
		Color("#1e4d3b"),
		Color("#a8efc8"),
		locked
	)
	sandbox_btn.custom_minimum_size.y = 40
	featured_grid.add_child(sandbox_btn)

	var daily_btn := _make_direct_feature_btn(
		"★ 每日蜀山试剑帖",
		"今日种子榜单 · 复制战报",
		"OpenDailyTrialDirectButton",
		_open_daily_trial_overlay,
		Color("#1e3633"),
		Color("#b6eed4"),
		locked
	)
	daily_btn.custom_minimum_size.y = 40
	featured_grid.add_child(daily_btn)

	var ten_stages_btn := _make_direct_feature_btn(
		"◆ 名景演武台 · 29大战场",
		"蜀山13景 / 成都6景 / 西湖6景 / 绝顶北关",
		"OpenTenStagesGalleryBtn",
		_open_ten_stages_gallery,
		Color("#253632"),
		Color("#f3cf74"),
		locked
	)
	ten_stages_btn.custom_minimum_size.y = 40
	featured_grid.add_child(ten_stages_btn)

	var puzzles_btn := _make_direct_feature_btn(
		"◆ 蜀山残局谱 · 8关残局",
		"限回合破蓄碎盾 · 地形定格破阵",
		"OpenShushanPuzzlesBtn",
		_open_puzzle_overlay,
		Color("#2e241b"),
		Color("#ffdf8e"),
		locked
	)
	puzzles_btn.custom_minimum_size.y = 40
	featured_grid.add_child(puzzles_btn)

	var tea_walk_btn := _make_direct_feature_btn(
		"★ 《两盏茶》 · 问天峰漫游重制",
		"剑台与旧院单景行走 · 靠近热点查看对话",
		"DebugOpenTeaWalkButton",
		_open_tea_walk_direct,
		Color("#1f4238"),
		Color("#ffe29a"),
		locked
	)
	tea_walk_btn.custom_minimum_size.y = 40
	trials_inner.add_child(tea_walk_btn)

	var park_direct_btn := _make_direct_feature_btn(
		"★ 世纪公园 · 现代彩蛋与全员28角色调试广场",
		"喷泉草坪 / 镜天湖 / 世纪钟 / 银杏道 · 全28人自由交谈与即时3D开战",
		"DebugOpenCenturyParkButton",
		_open_century_park,
		Color("#1f5a47"),
		Color("#b9f6d4"),
		locked
	)
	park_direct_btn.custom_minimum_size.y = 40
	trials_inner.add_child(park_direct_btn)

	var ch3_btn := _make_direct_feature_btn(
		"★ 第三章 · 中原武林大会（3场名宿决战）",
		"三同门轮番助阵（听岚 → 云舟 → 小棠） · 连克苍玄与师叔双宗师",
		"OpenChapter3AssemblyBtn",
		_open_chapter3_overlay,
		Color("#3c1f1a"),
		Color("#ffd882"),
		locked
	)
	ch3_btn.custom_minimum_size.y = 38
	trials_inner.add_child(ch3_btn)

	var direct_grid := GridContainer.new()
	direct_grid.name = "SliceDirectGrid"
	direct_grid.columns = 2
	direct_grid.add_theme_constant_override("h_separation", 8)
	direct_grid.add_theme_constant_override("v_separation", 5)
	trials_inner.add_child(direct_grid)

	var build_sandbox_btn := _make_direct_feature_btn("◆ 剑心 · 行囊配装", "周天经脉 / 名剑药散 / 剑匣", "OpenSandboxBuildOverlay", func() -> void: _open_build_overlay(true), Color("#1f4036"), Color("#a8dab8"), locked)
	var boss_btn := _make_direct_feature_btn("★ 问天剑坛 · 首领战", "多阶段剑罡 / 剑石破招", "OpenWentianBossPractice", _open_wentian_boss_practice, Color("#4d201c"), Color("#ffd573"), locked)
	var human_btn := _make_direct_feature_btn("松院真人 · 2v2 交锋", "四系武学切换 / 手操战棋", "OpenCourtyardHumanPractice", _open_courtyard_human_practice, Color("#273b34"), Color("#86bfa8"), locked)
	var showcase_btn := _make_direct_feature_btn("武学身法 · 招式连演", "立体浮雕立绘 / 绕背升龙", "OpenHd2dShowcaseDemo", _open_hd2d_showcase_demo, Color("#2a4a3d"), Color("#ebd082"), locked)
	for db: Button in [build_sandbox_btn, boss_btn, human_btn, showcase_btn]:
		db.custom_minimum_size.y = 40
	direct_grid.add_child(build_sandbox_btn)
	direct_grid.add_child(boss_btn)
	direct_grid.add_child(human_btn)
	direct_grid.add_child(showcase_btn)

	# Tier 4: Compact 4-Column Classic Tactical Drills Row inside drawer (reparent heading cleanly so no orphan label remains)
	var prac_title := actions.find_child("PracticeCoverTitle", true, false) as Label
	if prac_title != null:
		prac_title.text = "四阵演练"
		prac_title.add_theme_font_size_override("font_size", 17)
		var prac_heading := prac_title.get_parent()
		if prac_heading is HBoxContainer and prac_heading != actions:
			for hc: Node in prac_heading.get_children():
				if hc is Label and hc != prac_title:
					(hc as Label).add_theme_font_size_override("font_size", 14)
			prac_heading.reparent(trials_inner, false)
		else:
			prac_title.reparent(trials_inner, false)

	var practice := actions.find_child("PracticeCoverCards", true, false) as GridContainer
	if practice != null:
		practice.reparent(trials_inner, false)
		practice.columns = 4
		practice.add_theme_constant_override("h_separation", 7)
		practice.add_theme_constant_override("v_separation", 5)
		for child: Node in practice.get_children():
			if child is Button:
				var btn := child as Button
				btn.custom_minimum_size = Vector2(124, 90)
				btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				if btn.get_child_count() > 0:
					var vb := btn.get_child(0) as VBoxContainer
					if vb != null:
						vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 4)
						if vb.get_child_count() >= 3:
							var art := vb.get_child(0) as Control
							if art is TextureRect:
								art.custom_minimum_size.y = 40
							if vb.get_child(1) is Label:
								(vb.get_child(1) as Label).add_theme_font_size_override("font_size", 16)
							if vb.get_child(2) is Label:
								var h_lbl := vb.get_child(2) as Label
								h_lbl.add_theme_font_size_override("font_size", 13)
								h_lbl.clip_text = true
	if not locked:
		hero_journey_btn.call_deferred("grab_focus")
	return panel


func _attach_btn_visual(btn: Button, icon_path: String, title_t: String, sub_t: String, icon_sz: int = 24, title_col: Color = Color("#fff7e4"), sub_col: Color = Color("#d8e3da")) -> void:
	var hb := HBoxContainer.new()
	hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	hb.add_theme_constant_override("separation", 8)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(hb)

	var tex := VisualWidgets.load_icon_tex(icon_path)
	if tex != null:
		var fr := PanelContainer.new()
		fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		fr.add_theme_stylebox_override("panel", _panel_style(Color(0.08, 0.12, 0.11, 0.72), Color("#c69a47"), 5, 1, 2))
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(icon_sz, icon_sz)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fr.add_child(tr)
		hb.add_child(fr)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	vb.add_theme_constant_override("separation", 1)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(vb)

	var t_lbl := Label.new()
	t_lbl.text = title_t
	t_lbl.add_theme_font_size_override("font_size", 15)
	t_lbl.add_theme_color_override("font_color", title_col)
	t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(t_lbl)

	if not sub_t.is_empty():
		var s_lbl := Label.new()
		s_lbl.text = sub_t
		s_lbl.clip_text = true
		s_lbl.add_theme_font_size_override("font_size", 13)
		s_lbl.add_theme_color_override("font_color", sub_col)
		s_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(s_lbl)


func _make_direct_feature_btn(title_t: String, sub_t: String, node_name: String, cb: Callable, bg: Color, border: Color, locked: bool, icon_path: String = "") -> Button:
	var btn := Button.new()
	btn.name = node_name
	btn.text = "" if not icon_path.is_empty() else ("%s\n%s" % [title_t, sub_t])
	btn.tooltip_text = "%s\n%s" % [title_t, sub_t]
	btn.disabled = locked
	btn.focus_mode = Control.FOCUS_ALL
	btn.custom_minimum_size = Vector2(240, 48)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size", 15)
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(1)
	st.set_corner_radius_all(6)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 5
	st.content_margin_bottom = 5
	btn.add_theme_stylebox_override("normal", st)
	var hv := st.duplicate() as StyleBoxFlat
	hv.bg_color = bg.lightened(0.14)
	btn.add_theme_stylebox_override("hover", hv)
	for cname: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		btn.add_theme_color_override(cname, Color("#fff7e4"))
	if not icon_path.is_empty():
		_attach_btn_visual(btn, icon_path, title_t, sub_t, 24, Color("#fff7e4"), border)
	_register_control(btn)
	if cb.is_valid():
		btn.pressed.connect(cb)
	return btn


func _build_quest_progress_panel(quest: Dictionary) -> PanelContainer:
	var panel := super._build_quest_progress_panel(quest)
	var body := _panel_body(panel)
	var state := _snapshot()
	var flags: Dictionary = state.get("flags", {})
	if quest.get("id") == "tea" and bool(flags.get("tea_quest_complete", false)):
		var header_lbl := body.get_child(0) as Label
		if header_lbl != null:
			header_lbl.text = "《两盏茶》"

	# Render enabled quest progression / scene-travel menu actions (excluding rest & return).
	var rest_id := str(quest.get("rest_action", ""))
	var return_id := str(quest.get("return_action", ""))
	var run_id := str(state.get("run_id", ""))
	var rev := int(state.get("revision", -1))
	for act: Dictionary in _session.call("available_actions"):
		var aid := str(act.get("id", ""))
		if aid == rest_id or aid == return_id or not bool(act.get("enabled", false)):
			continue
		var btn := _make_button(
			str(act.get("label", aid)),
			"QuestStep_" + aid,
			Callable(self, "_run_quest_action").bind(aid, run_id, rev),
			_input_busy or _is_performing()
		)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.focus_mode = Control.FOCUS_ALL
		btn.custom_minimum_size.y = 40
		body.add_child(btn)
	return panel


func _inspect_quest_object(object_id: String, captured_run_id: String, captured_revision: int) -> void:
	if _session != null and _tea_ctrl != null and _session.has_method("available_objects"):
		for obj: Dictionary in _session.call("available_objects"):
			if str(obj.get("id", "")) == object_id and _tea_ctrl.should_use_memory_reader(obj):
				_tea_ctrl.open_memory_object(obj)
				return
	super._inspect_quest_object(object_id, captured_run_id, captured_revision)


func _on_tea_memory_finished(object_id: String) -> void:
	if _session == null:
		return
	var state := _snapshot()
	super._inspect_quest_object(object_id, str(state.get("run_id", "")), int(state.get("revision", -1)))


func _execute_quest_object_action(object_id: String, action_id: String, captured_run_id: String, captured_revision: int) -> void:
	if action_id == "tea_fill_second" and _tea_ctrl != null and not _tea_ctrl.can_fill_second_cup():
		_set_status("静静等一会儿，再添第二杯。", false)
		return
	super._execute_quest_object_action(object_id, action_id, captured_run_id, captured_revision)
	if _tea_ctrl != null:
		var flags: Dictionary = _snapshot().get("flags", {})
		if action_id == "tea_fill_first" and bool(flags.get("tea_cup_first_filled", false)):
			_tea_ctrl.note_cup_filled(1)
		elif action_id == "tea_fill_second" and bool(flags.get("tea_cup_second_filled", false)):
			_tea_ctrl.note_cup_filled(2)


func _run_quest_action(action_id: String, captured_run_id: String, captured_revision: int) -> void:
	if action_id == "tea_return" and _tea_ctrl != null and not _tea_ctrl.can_return_after_ending():
		_set_status("两杯茶刚刚添满，静静停留片刻。", false)
		return
	super._run_quest_action(action_id, captured_run_id, captured_revision)


func _fill_journal_leads(content: VBoxContainer, state: Dictionary) -> void:
	super._fill_journal_leads(content, state)
	var ch1 := _session as Chapter1Session
	if ch1 == null:
		return
	var ferry := ch1.ferry_case_status()
	if not ferry.is_empty():
		var clues := []
		var flags: Dictionary = state.get("flags", {})
		if bool(flags.get("ferry_clue_receipt", false)): clues.append("周小满渡口收条")
		if bool(flags.get("ferry_clue_book", false)): clues.append("柳知衡旧簿笔迹")
		if bool(flags.get("ferry_clue_herbs", false)): clues.append("罗松年干姜验色")
		var detail := ferry
		if not clues.is_empty():
			detail += "\n已查见闻：" + "、".join(clues)
		_journal_entry(content, "渡口旧单", detail, "Chapter1FerryJournal")
	var flags_all: Dictionary = state.get("flags", {})
	var mountain_notes: Array[String] = []
	if bool(flags_all.get("uncle_guantao_met", false)):
		mountain_notes.append("山门见过余观涛师叔")
	elif int(state.get("day", 1)) >= 2:
		mountain_notes.append("第二日起去山门庭院闲逛，可逢余观涛师叔")
	if bool(flags_all.get("herb_lore_learned", false)):
		mountain_notes.append("随唐小棠习得「山草辨潮」")
	if bool(flags_all.get("archive_sense_learned", false)):
		mountain_notes.append("同顾云舟习得「对册辨微」")
	if bool(flags_all.get("tea_quest_complete", false)):
		mountain_notes.append("已走完问天峰《两盏茶》")
	if not mountain_notes.is_empty():
		_journal_entry(content, "山门见闻", "；".join(mountain_notes) + "。", "Chapter1MountainJournal")
	var city_notes: Array[String] = []
	if bool(flags_all.get("chengdu_visited", false)):
		city_notes.append("成都锦官城（" + ("已收行旅见闻" if bool(flags_all.get("chengdu_chronicled", false)) else "已启程漫游") + "）")
	if bool(flags_all.get("hangzhou_visited", false)):
		city_notes.append("杭州临安城（" + ("已收西湖见闻" if bool(flags_all.get("hangzhou_chronicled", false)) else "已启程漫游") + "）")
	if not city_notes.is_empty():
		_journal_entry(content, "双城行旅", "；".join(city_notes) + "。", "Chapter1CitiesJournal")


func _maybe_add_guantao_actor() -> void:
	var ch1 := _session as Chapter1Session
	if ch1 == null or not ch1.uncle_guantao_present():
		return
	var tex := load("res://assets/art/chapter1_cast/uncle_guantao.webp") as Texture2D
	if tex == null:
		return
	var sprite := TextureRect.new()
	sprite.name = "UncleGuantaoDynamicActor"
	sprite.texture = tex
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sprite.z_index = 3
	_scene_surface.add_child(sprite)
	var place := func() -> void:
		if not is_instance_valid(sprite) or not is_instance_valid(_scene_surface):
			return
		var sz := _scene_surface.size
		var h := sz.y * 0.65
		var w := h * (float(tex.get_width()) / maxf(1.0, float(tex.get_height())))
		sprite.size = Vector2(w, h)
		sprite.position = Vector2(sz.x * 0.39 - w * 0.5, sz.y * 0.90 - h)
	place.call()
	_scene_surface.resized.connect(place)


func _on_toggle_weather() -> void:
	if _atmosphere == null:
		return
	var next_w := _atmosphere.cycle_weather()
	_set_status("天色切换为「%s」（不耗游戏时辰）。" % _atmosphere.weather_label(), false)
	_render()


func _on_toggle_ambient_audio() -> void:
	if _atmosphere == null:
		return
	var on := _atmosphere.toggle_audio()
	_set_status("听雨廊环境音已%s。" % ("开启" if on else "关闭"), false)
	_render()


func _on_toggle_music() -> void:
	if _music_director == null:
		return
	var on := _music_director.toggle_music()
	_set_status("山门清音曲声已%s。" % ("开启" if on else "关闭"), false)
	_render()


func _sync_music_suite() -> void:
	if _music_director == null:
		return
	var st_now: Dictionary = WuxiaSettingsStore.load_settings()
	if _ambient_soundscape != null and is_instance_valid(_ambient_soundscape):
		_ambient_soundscape.apply_volume_linear(float(st_now.get("ambient_volume", 0.75)))
	if is_instance_valid(_formation):
		_music_director.set_external_mute(false)
		if _ambient_soundscape != null and is_instance_valid(_ambient_soundscape):
			_ambient_soundscape.set_external_mute(false)
		var b_node: Variant = _formation.get("_battle")
		var b_id := str(b_node.get("id")) if (b_node != null and b_node.get("id") != null) else ""
		var active_suite := ""
		if b_id in ["ch3_round3_grandmaster", "spar_ngplus_sword_saint"]:
			active_suite = "ch3_grandmaster_showdown"
		else:
			var meta_suite := str(_formation.get_meta("music_suite", ""))
			if not meta_suite.is_empty():
				active_suite = meta_suite
			else:
				active_suite = "wentian_boss_storm" if _formation.name == "WentianBossSkirmish" else "sword_skirmish"
		_music_director.set_suite(active_suite)
		_sync_ambient_soundscape(active_suite)
		return
	if is_instance_valid(_active_city_host):
		_music_director.set_external_mute(true)
		if _ambient_soundscape != null and is_instance_valid(_ambient_soundscape):
			_ambient_soundscape.set_external_mute(true)
		return
	_music_director.set_external_mute(false)
	if _ambient_soundscape != null and is_instance_valid(_ambient_soundscape):
		_ambient_soundscape.set_external_mute(false)
	if is_instance_valid(_tower_overlay) and _tower_overlay.visible:
		var tw_suite := SwordTowerDirector.music_suite_for_floor(int(_tower_run.get("floor", 1)))
		_music_director.set_suite(tw_suite)
		_sync_ambient_soundscape(tw_suite)
		return
	if is_instance_valid(_ch3_overlay) and _ch3_overlay.visible:
		_music_director.set_suite("ch3_grandmaster_showdown")
		_sync_ambient_soundscape("ch3_grandmaster_showdown")
		return
	if is_instance_valid(_story_theatre_overlay) and _story_theatre_overlay.visible:
		var st_sid := str(_story_theatre_overlay.get("_scene_id"))
		WuxiaPlaytestTelemetry.record_screen_visit("story:" + st_sid)
		var st_suite := "shushan_spring_blossom"
		if "courtyard" in st_sid or "tourney" in st_sid:
			st_suite = "autumn_drum_march"
		elif "ch7_m7" in st_sid or "tianheng" in st_sid or "ch6_" in st_sid or "departure" in st_sid or "ch3_l3" in st_sid:
			st_suite = "shushan_winter_frost"
		elif "ch8_" in st_sid or "north_pass" in st_sid:
			st_suite = "north_pass_anthem"
		elif "ch0_" in st_sid:
			st_suite = "shushan_autumn_maple"
		elif "ch5_" in st_sid or "hangzhou" in st_sid:
			st_suite = "hangzhou_westlake_rain"
		elif "ch4_" in st_sid or "chengdu" in st_sid:
			st_suite = "chengdu_jinjiang_breeze"
		elif "two_cups" in st_sid or "tea" in st_sid:
			st_suite = "two_cups_elegy"
		_music_director.set_suite(st_suite)
		_sync_ambient_soundscape(st_suite)
		return
	if is_instance_valid(_month_event_overlay) and _month_event_overlay.visible:
		var ev_id_m := str(_month_event_overlay.get("_event_id"))
		var ev_suite := "autumn_drum_march" if ("tourney" in ev_id_m or "ev_08" in ev_id_m) else "shushan_spring_blossom"
		_music_director.set_suite(ev_suite)
		_sync_ambient_soundscape(ev_suite)
		return
	if is_instance_valid(_ending_gallery_overlay):
		_music_director.set_suite("shushan_festival_night")
		_sync_ambient_soundscape("shushan_festival_night")
		return
	if is_instance_valid(_stroll_overlay):
		_music_director.set_suite("shushan_festival_night")
		var stroll_sid := str(_stroll_overlay.get("_active_scene_id"))
		var stroll_tod := StrollEncounters.active_tod_id(_snapshot() if _session != null else {}, false)
		if _ambient_soundscape != null and is_instance_valid(_ambient_soundscape):
			_ambient_soundscape.set_bed(WuxiaAmbientSoundscape.bed_for_context(stroll_sid, stroll_tod), stroll_tod)
		return
	if is_instance_valid(_ch2_overlay) and _ch2_overlay.visible:
		var ch2_suite := Chapter2Director.music_suite_for_stop(_ch2_overlay.selected_stop_id())
		_music_director.set_suite(ch2_suite)
		_sync_ambient_soundscape(ch2_suite)
		return
	if _view_mode != "game" or _session == null:
		WuxiaPlaytestTelemetry.record_screen_visit("title")
		_music_director.set_suite("title_cloud_peaks")
		_sync_ambient_soundscape("title_cloud_peaks")
		return
	var st_cur := _snapshot()
	var sc := str(st_cur.get("scene", ""))
	if sc.begins_with("tea."):
		_music_director.set_suite("two_cups_elegy")
		_sync_ambient_soundscape("two_cups_elegy")
	elif sc == "shanxia_town":
		_music_director.set_suite("shanxia_market_breeze")
		_sync_ambient_soundscape("shanxia_market_breeze")
	elif XiakeMonthDirector.is_year_mode(st_cur):
		var y_season := XiakeSeasonalWeather.season_for_state(st_cur)
		_music_director.set_suite(WuxiaMusicDirector.suite_for_season(y_season))
		if _ambient_soundscape != null and is_instance_valid(_ambient_soundscape):
			_ambient_soundscape.set_bed(WuxiaAmbientSoundscape.bed_for_season(y_season), StrollEncounters.active_tod_id(st_cur, false))
	else:
		_music_director.set_suite("sect_tingyu_zen")
		_sync_ambient_soundscape("sect_tingyu_zen")


func _sync_ambient_soundscape(suite_id: String) -> void:
	if _ambient_soundscape == null or not is_instance_valid(_ambient_soundscape):
		return
	var stage_id := ""
	if is_instance_valid(_formation):
		var b_node: Variant = _formation.get("_battle")
		if b_node is Object and (b_node as Object).has_meta("scenic_stage_id"):
			stage_id = str((b_node as Object).get_meta("scenic_stage_id", ""))
		elif _formation.has_meta("scenic_stage_id"):
			stage_id = str(_formation.get_meta("scenic_stage_id", ""))
	var bed_id := WuxiaAmbientSoundscape.bed_for_context(suite_id, stage_id)
	_ambient_soundscape.set_bed(bed_id)


func _fade_in_control(ctrl: Control, dur: float = 0.22) -> void:
	if not is_instance_valid(ctrl) or not is_inside_tree():
		return
	ctrl.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(ctrl, "modulate:a", 1.0, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _play_ink_transition(title_text: String = "", fast_exit: bool = false) -> void:
	if not is_instance_valid(_ink_curtain):
		_ink_curtain = PanelContainer.new()
		_ink_curtain.name = "InkTransitionCurtain"
		_ink_curtain.z_index = 95
		_ink_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ink_curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.05, 0.08, 0.07, 0.92)
		st.border_color = Color("#d8b668")
		st.set_border_width_all(2)
		_ink_curtain.add_theme_stylebox_override("panel", st)
		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_ink_curtain.add_child(cc)
		var v := VBoxContainer.new()
		v.name = "InkTransitionBanner"
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 8)
		cc.add_child(v)
		var top_line := ColorRect.new()
		top_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_line.custom_minimum_size = Vector2(220, 2)
		top_line.color = Color("#d8b668")
		v.add_child(top_line)
		var lbl := _make_label("水墨入卷", 26, Color("#fff5d8"), false)
		lbl.name = "InkTransitionLabel"
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(lbl)
		var bot_line := ColorRect.new()
		bot_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bot_line.custom_minimum_size = Vector2(220, 2)
		bot_line.color = Color("#d8b668")
		v.add_child(bot_line)
		add_child(_ink_curtain)
		_raise_active_overlays()
	var banner := _ink_curtain.find_child("InkTransitionBanner", true, false) as Control
	var lbl_n := _ink_curtain.find_child("InkTransitionLabel", true, false) as Label
	if banner != null:
		banner.visible = not fast_exit
	if lbl_n != null and not fast_exit:
		lbl_n.text = title_text if not title_text.is_empty() else "水墨入卷"
	_ink_curtain.visible = true
	_ink_curtain.modulate = Color(1, 1, 1, 0.58 if fast_exit else 0.88)
	if not is_inside_tree():
		return
	if _ink_curtain_tween != null and _ink_curtain_tween.is_valid():
		_ink_curtain_tween.kill()
	_ink_curtain_tween = create_tween()
	_ink_curtain_tween.tween_property(_ink_curtain, "modulate:a", 0.0, 0.24 if fast_exit else 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_ink_curtain_tween.tween_callback(func() -> void:
		if is_instance_valid(_ink_curtain):
			_ink_curtain.visible = false
	)


func _play_battle_entry_transition(view: Control, board: RefCounted) -> void:
	if not is_instance_valid(view) or not is_inside_tree():
		return
	if not is_instance_valid(_battle_entry_overlay):
		_battle_entry_overlay = BattleEntryTransition.new()
		_battle_entry_overlay.name = "BattleEntryTransitionOverlay"
		if _theme_resource != null:
			_battle_entry_overlay.theme = _theme_resource
		add_child(_battle_entry_overlay)
	elif _theme_resource != null and _battle_entry_overlay.theme == null:
		_battle_entry_overlay.theme = _theme_resource
	_raise_active_overlays()
	var spec: Dictionary = BattleEntryTransition.build_entry_spec(view, board)
	_battle_entry_overlay.call("present_battle_entry", spec)
	call_deferred("_refresh_battle_entry_title", view)


func _refresh_battle_entry_title(view: Control) -> void:
	if is_instance_valid(_battle_entry_overlay) and is_instance_valid(view) and _formation == view:
		if _battle_entry_overlay.has_method("refresh_title_if_set"):
			_battle_entry_overlay.call("refresh_title_if_set", view)


func _open_hd2d_showcase_demo() -> void:
	if _view_mode != "library" or _show_all_chapters or is_instance_valid(_formation) or _input_busy or not _confirmation.is_empty():
		return
	var pack := _featured_pack()
	if pack.is_empty():
		return
	var helper := Chapter1Session.new()
	var board := helper.make_courtyard_human_practice(pack)
	if board == null:
		_set_status("无法打开演武场。", true)
		return
	_open_courtyard_human_view(board, false, true)


func _open_courtyard_human_practice() -> void:
	if _view_mode != "library" or _show_all_chapters or is_instance_valid(_formation) or _input_busy or not _confirmation.is_empty():
		return
	var pack := _featured_pack()
	if pack.is_empty():
		return
	var helper := Chapter1Session.new()
	var board := helper.make_courtyard_human_practice(pack)
	if board == null:
		_set_status("无法打开松院真人交锋。", true)
		return
	_open_courtyard_human_view(board, false, false)


func _open_wentian_boss_practice() -> void:
	if _view_mode != "library" or _show_all_chapters or is_instance_valid(_formation) or _input_busy or not _confirmation.is_empty():
		return
	var pack := _featured_pack()
	if pack.is_empty():
		return
	var helper := Chapter1Session.new()
	var board := helper.make_wentian_boss_practice(pack)
	if board == null:
		_set_status("无法打开问天剑坛试炼。", true)
		return
	_open_wentian_boss_view(board, false)


func _configure_paired_duel(view: DuelView, dialogue_id: String) -> void:
	super._configure_paired_duel(view, dialogue_id)
	view.stage_script = SwordCourtHd2dStage
	call_deferred("_decorate_standard_battle_view", view)


func _configure_wooden_view(view: WoodenView) -> void:
	super._configure_wooden_view(view)
	view.z_as_relative = false
	view.z_index = 1280
	if view.name != "CourtyardHumanSkirmish" and view.name != "WentianBossSkirmish" and view.name != "CityBattleTrial" and view.name != "Chapter2Battle":
		view.stage_script = CourtyardWoodenHd2dStage
		call_deferred("_decorate_standard_battle_view", view)


func _configure_bridge_view(view: EscortView) -> void:
	super._configure_bridge_view(view)
	view.stage_script = StoneBridgeHd2dStage
	call_deferred("_decorate_standard_battle_view", view)


func _configure_trial_view(view: TrialView) -> void:
	super._configure_trial_view(view)
	view.stage_script = BambooTrialHd2dStage
	call_deferred("_decorate_standard_battle_view", view)


func _decorate_standard_battle_view(view: Control) -> void:
	if not is_instance_valid(view) or view.name == "CourtyardHumanSkirmish":
		return
	if view.find_child("ToggleCourtyardWeatherButton", true, false) != null:
		return
	var stage := view.get("_field") as Control
	var leave_btn := view.get("_leave") as Button
	if stage == null or leave_btn == null or leave_btn.get_parent() == null or not stage.has_method("cycle_courtyard_weather"):
		return
	var header := leave_btn.get_parent()

	var weather_btn := Button.new()
	weather_btn.name = "ToggleCourtyardWeatherButton"
	var init_preset := str(stage.call("current_weather_preset")) if stage.has_method("current_weather_preset") else "morning_clear"
	var init_lbl := "酉时·夜雨" if init_preset == "night_rain" else ("申时·残阳" if init_preset == "sunset_glow" else "辰时·晨光")
	weather_btn.text = "[N]%s" % init_lbl
	weather_btn.focus_mode = Control.FOCUS_ALL
	weather_btn.tooltip_text = "实时切换战场时辰与天气光影：辰时晨光 / 申时残阳长影 / 酉时夜雨灯火湿石（快捷键 N）"
	weather_btn.add_theme_font_size_override("font_size", 16)
	weather_btn.add_theme_color_override("font_color", Color("#eef6ff"))
	var w_box := StyleBoxFlat.new()
	w_box.bg_color = Color("#1b2a4a") if init_preset == "night_rain" else (Color("#543122") if init_preset == "sunset_glow" else Color("#243d4d"))
	w_box.border_color = Color("#74a8ff") if init_preset == "night_rain" else (Color("#ffb36b") if init_preset == "sunset_glow" else Color("#82c8e8"))
	w_box.set_border_width_all(1)
	w_box.set_corner_radius_all(4)
	w_box.content_margin_left = 7
	w_box.content_margin_right = 7
	w_box.content_margin_top = 4
	w_box.content_margin_bottom = 4
	weather_btn.add_theme_stylebox_override("normal", w_box)
	var w_hover := w_box.duplicate() as StyleBoxFlat
	w_hover.bg_color = Color("#31546b")
	weather_btn.add_theme_stylebox_override("hover", w_hover)
	weather_btn.pressed.connect(func() -> void:
		if is_instance_valid(stage):
			stage.call("cycle_courtyard_weather")
	)
	if stage.has_signal("weather_changed"):
		stage.connect("weather_changed", func(preset_id: String, w_lbl: String) -> void:
			if is_instance_valid(weather_btn):
				weather_btn.text = "[N]%s" % w_lbl
				if preset_id == "sunset_glow":
					w_box.bg_color = Color("#543122")
					w_box.border_color = Color("#ffb36b")
				elif preset_id == "night_rain":
					w_box.bg_color = Color("#1b2a4a")
					w_box.border_color = Color("#74a8ff")
				else:
					w_box.bg_color = Color("#243d4d")
					w_box.border_color = Color("#82c8e8")
		)
	header.add_child(weather_btn)
	header.move_child(weather_btn, leave_btn.get_index())

	var cam_reset_btn := Button.new()
	cam_reset_btn.name = "ResetCourtyardCameraButton"
	cam_reset_btn.text = "视角复位"
	cam_reset_btn.focus_mode = Control.FOCUS_ALL
	cam_reset_btn.tooltip_text = "自由运镜：\n· 平移视角：W A S D / 方向键 / 鼠标左键拖动\n· 旋转与高低：鼠标右键(或中键)拖动 / [ ] 或 U O 旋转 / Shift+方向键\n· 远近缩放：鼠标滑轮 / 双指缩放 / + - 键\n· 一键复位：点击此按钮 / Backspace / Home / 双击中键"
	cam_reset_btn.add_theme_font_size_override("font_size", 16)
	cam_reset_btn.add_theme_color_override("font_color", Color("#e5f4ec"))
	var cam_box := StyleBoxFlat.new()
	cam_box.bg_color = Color("#243832")
	cam_box.border_color = Color("#6fa896")
	cam_box.set_border_width_all(1)
	cam_box.set_corner_radius_all(4)
	cam_box.content_margin_left = 7
	cam_box.content_margin_right = 7
	cam_box.content_margin_top = 4
	cam_box.content_margin_bottom = 4
	cam_reset_btn.add_theme_stylebox_override("normal", cam_box)
	var cam_hover := cam_box.duplicate() as StyleBoxFlat
	cam_hover.bg_color = Color("#314f46")
	cam_reset_btn.add_theme_stylebox_override("hover", cam_hover)
	cam_reset_btn.pressed.connect(func() -> void:
		if is_instance_valid(stage):
			stage.call("reset_camera_view")
	)
	if stage.has_signal("camera_view_changed"):
		stage.connect("camera_view_changed", func(_yd: float, _pd: float, _zr: float, is_custom: bool) -> void:
			if is_instance_valid(cam_reset_btn):
				cam_box.bg_color = Color("#4a3b1e") if is_custom else Color("#243832")
				cam_box.border_color = Color("#f2cd74") if is_custom else Color("#6fa896")
				cam_reset_btn.add_theme_color_override("font_color", Color("#fff5d6") if is_custom else Color("#e5f4ec"))
		)
	header.add_child(cam_reset_btn)
	header.move_child(cam_reset_btn, leave_btn.get_index())

	var toggle := Button.new()
	toggle.name = "ToggleHd2dModeButton"
	toggle.text = "2D/3D"
	toggle.focus_mode = Control.FOCUS_ALL
	toggle.tooltip_text = "实时切换人物表现：HD-2D 立体浮雕立绘 / 3D 模型对比"
	toggle.add_theme_font_size_override("font_size", 16)
	toggle.add_theme_color_override("font_color", Color("#f2e7ce"))
	var box := StyleBoxFlat.new()
	box.bg_color = Color("#27473c")
	box.border_color = Color("#8dc5af")
	box.set_border_width_all(1)
	box.set_corner_radius_all(4)
	box.content_margin_left = 7
	box.content_margin_right = 7
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	toggle.add_theme_stylebox_override("normal", box)
	var hover_box := box.duplicate() as StyleBoxFlat
	hover_box.bg_color = Color("#345d4e")
	toggle.add_theme_stylebox_override("hover", hover_box)
	toggle.pressed.connect(func() -> void:
		if not is_instance_valid(stage):
			return
		var next_hd := not bool(stage.get("use_hd2d_standees"))
		stage.call("set_hd2d_mode", next_hd)
		toggle.text = "2D/3D" if next_hd else "3D/2D"
	)
	header.add_child(toggle)
	header.move_child(toggle, leave_btn.get_index())

	_attach_battle_music_and_manual_tactics(view, header, leave_btn)

	var shortcut_listener := _MoveHotkeyListener.new()
	shortcut_listener.hotkey_actions = {
		KEY_N: func() -> void:
			if is_instance_valid(weather_btn):
				weather_btn.pressed.emit(),
	}
	view.add_child(shortcut_listener)
	_sync_music_suite()


func _attach_battle_music_and_manual_tactics(view: Control, header: Node, leave_btn: Button, showcase := false) -> void:
	if header is HBoxContainer:
		(header as HBoxContainer).add_theme_constant_override("separation", 5)
	var t_lbl := view.get("_title_label") as Label
	if t_lbl != null:
		t_lbl.add_theme_font_size_override("font_size", 22)

	var is_free_battle := (_view_mode != "game" or _session == null)
	if view.name == "CourtyardHumanSkirmish":
		is_free_battle = not _human_duel_formal
	elif view.name == "WentianBossSkirmish":
		is_free_battle = not _wentian_formal

	var b_board := view.get("_battle") as RefCounted
	if b_board != null and not b_board.has_meta("puzzle_spec") and not b_board.has_meta("sandbox_spec"):
		var prof := Chapter1BuildSystem.compute_combat_profile(_snapshot() if not is_free_battle else {}, is_free_battle)
		Chapter1BuildSystem.apply_profile_to_board(b_board, prof)
		if view.has_method("_refresh_lineup"):
			view.call("_refresh_lineup")
		if view.has_method("_update_routes"):
			view.call("_update_routes")

	if header != null and leave_btn != null and view.find_child("BattleBuildOverlayButton", true, false) == null:
		var build_b := Button.new()
		build_b.name = "BattleBuildOverlayButton"
		build_b.text = "[K]配装"
		build_b.focus_mode = Control.FOCUS_ALL
		build_b.tooltip_text = "战前打开「剑心·行囊」调配周天经脉、名剑信物与四式剑匣（开战前实时生效）"
		build_b.add_theme_font_size_override("font_size", 15)
		build_b.add_theme_color_override("font_color", Color("#184738"))
		build_b.add_theme_color_override("font_hover_color", Color("#103227"))
		build_b.add_theme_color_override("font_pressed_color", Color("#103227"))
		var bbox := StyleBoxFlat.new()
		bbox.bg_color = Color(0.88, 0.95, 0.91, 0.80)
		bbox.border_color = Color(0.42, 0.62, 0.54, 0.70)
		bbox.set_border_width_all(1)
		bbox.set_corner_radius_all(12)
		bbox.content_margin_left = 10
		bbox.content_margin_right = 10
		bbox.content_margin_top = 4
		bbox.content_margin_bottom = 4
		var bbox_h := bbox.duplicate() as StyleBoxFlat
		bbox_h.bg_color = Color(0.82, 0.92, 0.87, 0.90)
		build_b.add_theme_stylebox_override("normal", bbox)
		build_b.add_theme_stylebox_override("hover", bbox_h)
		build_b.add_theme_stylebox_override("pressed", bbox_h)
		build_b.pressed.connect(func() -> void:
			if is_instance_valid(view) and not bool(view.get("_running")):
				_open_build_overlay(is_free_battle)
		)
		header.add_child(build_b)
		header.move_child(build_b, leave_btn.get_index())
		var st_btn := view.get("_start") as Button
		if st_btn != null:
			st_btn.pressed.connect(func() -> void:
				if is_instance_valid(build_b):
					build_b.hide()
			)

	if _music_director != null and header != null and leave_btn != null:
		var m_btn := Button.new()
		m_btn.name = "BattleMusicToggleButton"
		m_btn.text = _music_director.music_button_label()
		m_btn.focus_mode = Control.FOCUS_ALL
		m_btn.tooltip_text = "切换战场山门清音竹鼓动态曲声"
		m_btn.add_theme_font_size_override("font_size", 16)
		m_btn.add_theme_color_override("font_color", Color("#f7ecd0"))
		var mbox := StyleBoxFlat.new()
		mbox.bg_color = Color("#36281c")
		mbox.border_color = Color("#d8b068")
		mbox.set_border_width_all(1)
		mbox.set_corner_radius_all(4)
		mbox.content_margin_left = 7
		mbox.content_margin_right = 7
		mbox.content_margin_top = 4
		mbox.content_margin_bottom = 4
		m_btn.add_theme_stylebox_override("normal", mbox)
		m_btn.pressed.connect(func() -> void:
			if _music_director != null:
				_music_director.toggle_music()
				m_btn.text = _music_director.music_button_label()
		)
		header.add_child(m_btn)
		header.move_child(m_btn, leave_btn.get_index())

	if view.get_node_or_null("Hd2dManualTacticsController") == null:
		var inherited_w := false
		if _session != null:
			inherited_w = bool(_snapshot().get("flags", {}).get("wentian_sword_inherited", false))
		var manual_ctrl := Hd2dManualTacticsController.new()
		manual_ctrl.name = "Hd2dManualTacticsController"
		view.add_child(manual_ctrl)
		manual_ctrl.attach(view, inherited_w)
		manual_ctrl.battle_settled.connect(func(summary: Dictionary) -> void:
			var feats := ShushanAchievementsDirector.record_battle_feats(summary)
			var s_rew: Dictionary = summary.get("star_reward", {}) as Dictionary
			var bonus_sil := int(s_rew.get("bonus_silver", 0))
			if bonus_sil > 0:
				_reward_battle_win(_session == null, bonus_sil)
			var parts: Array[String] = []
			var s_lbl := str(s_rew.get("label", ""))
			if not s_lbl.is_empty():
				parts.append(s_lbl)
			if not feats.is_empty():
				parts.append("★ 功业碑立新名录：%s" % "、".join(feats))
			if not parts.is_empty():
				_set_status(" ｜ ".join(parts), false)
		)
		manual_ctrl.rematch_requested.connect(_on_battle_rematch_requested)
		manual_ctrl.practice_tier_cycle_requested.connect(func(next_tier_id: String) -> void:
			var cfg_prev: Dictionary = _last_battle_launch.get("cfg", {}) as Dictionary
			var comp_now := str(cfg_prev.get("companion_id", "tinglan"))
			var next_cfg := ShushanSandboxArenaDirector.make_music_square_duel_config(comp_now, next_tier_id)
			_close_formation()
			call_deferred("_relaunch_battle_from_spec", {"kind": "century_park", "cfg": next_cfg, "is_free": true})
		)
		var field_ctl := view.get("_field") as Control
		if field_ctl != null and field_ctl.get_node_or_null("WuxiaBattleHud") == null:
			var hud := WuxiaBattleHud.new()
			field_ctl.add_child(hud)
			hud.bind(manual_ctrl)
			hud.restart_battle_requested.connect(func() -> void: _on_battle_rematch_requested(false))
		if not showcase:
			manual_ctrl.set_manual_mode(true)
	_sync_companion_court_line(view)
	_build_battle_settings_drawer(view, header, leave_btn)


const COMPANION_COURT_LINES := {
	"xiaotang": "银针药囊都备好了。砚秋，你正面破阵，我在后头替你看着伤势。",
	"yunzhou": "此阵生门我已推演过一遍。你先手破势，我随后点穴补位。",
	"chuxi": "听闻剑气急躁易乱，我以荷风清音替你稳住阵脚。按 E 即可换伞护阵。",
	"hongying": "哈哈！江砚秋，敢不敢比谁先挑翻对面？按 E 随时切双刀破阵！",
}
const STAGE_COURT_OPENING_LINES := {
	"stage_wentian_altar": "中路镇剑石台挡道，击响剑石可借天雷破罡。",
	"stage_chengdu_wanli": "蜀锦货箱后伏着弓手，逼到江栏边缘可重创！",
	"stage_hangzhou_westlake": "白石栏横在中路，踏荷风石格可回气防绕背！",
	"stage_cangxuan_altar": "中路石牌坊遮挡视线，占稳古碑阵眼添剑威。",
	"stage_tingyu_rain": "青石湿滑难立，抢占廊檐格回气兼震退对手。",
	"stage_bamboo_pavilion": "墨竹石坪藏黑白棋眼，抢占阵眼可护体回气。",
	"stage_herb_valley": "灵泉药鼎清气四散，踏灵泉格可疗伤清异常。",
	"stage_market_street": "暮色街摊木匣林立，踏灯笼巧步格绕后夹击。",
	"stage_qingcheng_gate": "山门铜炉香火未绝，占住铜炉格可护体加气。",
	"stage_autumn_arena": "校场战鼓正鸣，踏响鼓位可提振全队并回气！",
	"stage_century_music_square": "音乐喷泉水雾清凉，踏喷泉灵韵格回气+20，正宜放手试验各路武艺！",
	"stage_tianheng_summit": "天衡绝顶封剑铜阵正旋，踏阵眼可聚气迎敌，莫笑生随时换面反制！",
	"stage_north_pass_snow": "雁门北关风雪漫城，抢占暖火格护体增锋，借城栏逼退塞外敌阵！",
	"stage_shushan_cangjing": "藏经松阁银杏落金，抢占墨韵石格每回合回气+16兼增移步！",
	"stage_shushan_jianzhong": "剑陵断崖残剑低鸣，站残剑共鸣格攻击+25%并破绽敌手！",
	"stage_shushan_waterfall": "飞瀑洗剑潭石坪湿滑，震退敌手多退一格，逼落潭边更重创！",
	"stage_shushan_snow_peak": "瑶雪观星台寒月如霜，占星台阵眼可获护体并回气+15！",
	"stage_shushan_alchemy": "丹霞炼炉坪紫烟暖照，炉火格攻击+20%并每回合回血+3！",
	"stage_chengdu_brocade": "蜀锦织坊彩绸飘扬，借染架巧步格移步+1且侧背袭+20%！",
	"stage_chengdu_wuhou": "武侯祠古柏遮天，站柏影格可获护体并增攻击+15%！",
	"stage_chengdu_caotang": "杜甫草堂修竹清幽，踏竹影格回气+16并获护体稳守！",
	"stage_chengdu_qingyang": "青羊宫八卦青石坛宏敞，阵眼攻击+20%并每回合回血+3！",
	"stage_chengdu_xuetao": "薛涛竹汀江风微雨，湿汀震退+1格且逼退江边+5伤！",
	"stage_hangzhou_lotus_yard": "曲院风荷酒香满庭，踏荷风酒格回气+18并清异常！",
	"stage_hangzhou_autumn_moon": "平湖秋月镜台映月，站镜月格攻击+20%并回气+12！",
	"stage_hangzhou_huagang": "花港观鱼红枫映池，踏锦池格移步+1并每回合回血+3！",
	"stage_hangzhou_leifeng": "雷峰夕照金霞压塔，塔影格提振全队攻击+20%且逼退+4伤！",
	"stage_hangzhou_three_pools": "三潭印月孤洲灯影，占灯影格回气+15并护体，逼水+4伤！",
}
const FELLOW_SPAR_COURT_LINES := {
	"tinglan": "听岚剑招稳重，咱们分路试探，点到为止。",
	"xiaotang": "小棠银针精于持久战，须抢先近身断她调息。",
	"yunzhou": "云舟推演棋眼极快，别让他稳占阵眼成势。",
	"guantao": "余师叔沉稳老练，只求见招拆招、护住中宫！",
}
const COMPANION_PORTRAITS := {
	"tinglan": "res://assets/art/chapter1_cast/busts/tinglan_smile.webp",
	"xiaotang": "res://assets/art/chapter1_cast/busts/xiaotang_smile.webp",
	"yunzhou": "res://assets/art/chapter1_cast/busts/yunzhou_smile.webp",
	"chuxi": "res://assets/art/chapter1_cast/busts/chuxi_smile.webp",
	"hongying": "res://assets/art/chapter1_cast/busts/hongying_smile.webp",
}


func _sync_companion_court_line(view: Control) -> void:
	if not is_instance_valid(view):
		return
	var board := view.get("_battle") as RefCounted
	if board == null:
		return
	var units: Array = board.get("units")
	if units.size() < 2 or not (units[1] is Dictionary):
		return
	var ally: Dictionary = units[1]
	var cid := str(ally.get("id", "tinglan"))
	if cid not in ["tinglan", "xiaotang", "yunzhou", "chuxi", "hongying"]:
		return
	var speaker_name := str(ally.get("name", "沈听岚"))
	var tex: Texture2D = court_illustration
	if COMPANION_PORTRAITS.has(cid) and ResourceLoader.exists(str(COMPANION_PORTRAITS[cid])):
		tex = load(str(COMPANION_PORTRAITS[cid])) as Texture2D
	view.set("court_speaker", speaker_name)
	view.set("court_illustration", tex)

	var stage_id := str(view.get_meta("scenic_stage_id", ""))
	if stage_id.is_empty():
		var fld: Variant = view.get("_field")
		if fld != null and is_instance_valid(fld):
			stage_id = str((fld as Object).get("scenic_stage_id"))
	var fellow_target := str(board.get_meta("fellow_spar_target", ""))
	var resolved_opening := ""
	if view.get_meta("wentian_trial", false):
		match str(view.get_meta("wentian_lesson", "")):
			"guard", "together": resolved_opening = "松院那回，咱俩就是并肩接的剑。靠近我，能少挨四点。"
			"dodge", "friendly_fire": resolved_opening = "还记得松院那一步吗？让开红格，留给他的剑。"
			"gate", "flank": resolved_opening = "松院能破阵，这里也能。绕到他背后，趁蓄势断招。"
			_: resolved_opening = "红格锁地。让开，或与我并肩接剑。靠近青石也能断招。"
	elif not fellow_target.is_empty() and FELLOW_SPAR_COURT_LINES.has(fellow_target):
		resolved_opening = str(FELLOW_SPAR_COURT_LINES[fellow_target])
	elif not stage_id.is_empty() and STAGE_COURT_OPENING_LINES.has(stage_id):
		resolved_opening = str(STAGE_COURT_OPENING_LINES[stage_id])
	elif COMPANION_COURT_LINES.has(cid):
		resolved_opening = str(COMPANION_COURT_LINES[cid])

	var cd_val: Variant = view.get("court_dialogue")
	if cd_val is Dictionary:
		var cd: Dictionary = cd_val
		if not cd.has("_tinglan_opening"):
			cd["_tinglan_opening"] = str(cd.get("opening", ""))
		if resolved_opening.is_empty():
			resolved_opening = str(cd["_tinglan_opening"])
		cd["opening"] = resolved_opening
	var cl: Variant = view.get("_court_line")
	if cl != null and is_instance_valid(cl) and (cl as Object).has_method("set_speaker"):
		(cl as Object).call("set_speaker", speaker_name, tex)
		if (cl as Control).visible and not resolved_opening.is_empty() and int(board.get("tick")) == 0:
			(cl as Object).call("set_line", resolved_opening)
	var title_lbl := view.find_child("CompanionMovesTitle", true, false) as Label
	if title_lbl != null:
		title_lbl.text = "◇%s武学" % str(ally.get("short_name", "听岚"))


func _build_battle_settings_drawer(view: Control, header: Node, leave_btn: Button) -> void:
	if header == null or leave_btn == null or view.find_child("BattleSettingsDrawer", true, false) != null:
		return
	var drawer := PanelContainer.new()
	drawer.name = "BattleSettingsDrawer"
	drawer.visible = false
	drawer.z_index = 40
	drawer.anchor_left = 1.0
	drawer.anchor_right = 1.0
	drawer.offset_left = -300
	drawer.offset_right = -12
	drawer.offset_top = 52
	var dstyle := StyleBoxFlat.new()
	dstyle.bg_color = Color(0.97, 0.95, 0.91, 0.88)
	dstyle.border_color = Color(0.68, 0.64, 0.52, 0.72)
	dstyle.set_border_width_all(1)
	dstyle.set_corner_radius_all(8)
	dstyle.set_content_margin_all(10)
	drawer.add_theme_stylebox_override("panel", dstyle)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	drawer.add_child(vb)
	var ttl := Label.new()
	ttl.text = "战场设置"
	ttl.add_theme_font_size_override("font_size", 17)
	ttl.add_theme_color_override("font_color", Color("#5c4318"))
	vb.add_child(ttl)
	var make_light_pill := func(bg: Color, brd: Color, rad := 12, bw := 1, px := 11, py := 4) -> StyleBoxFlat:
		var st := StyleBoxFlat.new()
		st.bg_color = bg
		st.border_color = brd
		st.set_border_width_all(bw)
		st.set_corner_radius_all(rad)
		st.content_margin_left = px
		st.content_margin_right = px
		st.content_margin_top = py
		st.content_margin_bottom = py
		return st
	var apply_light_pill := func(btn: Button, bg_n: Color, brd_n: Color, f_n: Color, bg_h: Color, brd_h: Color, f_h: Color, rad := 12, bw := 1, px := 11, py := 4) -> void:
		btn.add_theme_stylebox_override("normal", make_light_pill.call(bg_n, brd_n, rad, bw, px, py))
		btn.add_theme_stylebox_override("hover", make_light_pill.call(bg_h, brd_h, rad, bw, px, py))
		btn.add_theme_stylebox_override("pressed", make_light_pill.call(bg_h.darkened(0.04), brd_h, rad, 2, px, py))
		btn.add_theme_color_override("font_color", f_n)
		btn.add_theme_color_override("font_hover_color", f_h)
		btn.add_theme_color_override("font_pressed_color", f_h)
	var names := ["ToggleManualTacticsButton", "BattleSoundToggle", "ToggleCourtyardWeatherButton", "ResetCourtyardCameraButton", "ToggleHd2dModeButton", "BattleMusicToggleButton", "ToggleAutoCycleCombatButton", "ToggleAutoShowcaseButton"]
	for nm: String in names:
		var b := header.find_child(nm, false, false) as Control
		if b == null:
			continue
		b.reparent(vb, false)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if b is Button:
			apply_light_pill.call(b as Button, Color(0.96, 0.94, 0.90, 0.80), Color(0.58, 0.66, 0.62, 0.58), Color("#1f2e28"), Color(0.87, 0.94, 0.90, 0.90), Color(0.40, 0.60, 0.52, 0.72), Color("#122a22"), 8, 1, 10, 5)
	var move_bar := view.find_child("CourtyardMoveBar", true, false) as Control
	if move_bar != null:
		var mv_btn := Button.new()
		mv_btn.name = "ToggleMoveCatalogButton"
		mv_btn.toggle_mode = true
		mv_btn.button_pressed = move_bar.visible
		mv_btn.text = "招式谱（演武按钮栏）"
		apply_light_pill.call(mv_btn, Color(0.96, 0.94, 0.90, 0.80), Color(0.58, 0.66, 0.62, 0.58), Color("#1f2e28"), Color(0.87, 0.94, 0.90, 0.90), Color(0.40, 0.60, 0.52, 0.72), Color("#122a22"), 8, 1, 10, 5)
		mv_btn.toggled.connect(func(on: bool) -> void:
			if is_instance_valid(move_bar):
				move_bar.set_meta("show_pref", on)
				move_bar.visible = on
		)
		vb.add_child(mv_btn)
	var gfx_btn := Button.new()
	gfx_btn.name = "BattleGfxTierButton"
	gfx_btn.focus_mode = Control.FOCUS_NONE
	gfx_btn.add_theme_font_size_override("font_size", 15)
	var cur_gfx := WuxiaSettingsStore.graphics_profile()
	gfx_btn.text = "画质：%s（%d采样）" % [str(cur_gfx.get("label", "全效高配")), int(cur_gfx.get("shadow_taps", 12))]
	apply_light_pill.call(gfx_btn, Color(0.96, 0.94, 0.90, 0.80), Color(0.58, 0.66, 0.62, 0.58), Color("#1f2e28"), Color(0.87, 0.94, 0.90, 0.90), Color(0.40, 0.60, 0.52, 0.72), Color("#122a22"), 8, 1, 10, 5)
	gfx_btn.pressed.connect(func() -> void:
		var new_st := WuxiaSettingsStore.cycle_graphics_quality()
		_on_settings_changed(new_st)
	)
	vb.add_child(gfx_btn)
	var fps_btn := Button.new()
	fps_btn.name = "BattleFpsToggleButton"
	fps_btn.focus_mode = Control.FOCUS_NONE
	fps_btn.add_theme_font_size_override("font_size", 15)
	fps_btn.text = "帧率浮标：%s [F3]" % ("开" if bool(WuxiaSettingsStore.get_val("show_fps", false)) else "关")
	apply_light_pill.call(fps_btn, Color(0.96, 0.94, 0.90, 0.80), Color(0.58, 0.66, 0.62, 0.58), Color("#1f2e28"), Color(0.87, 0.94, 0.90, 0.90), Color(0.40, 0.60, 0.52, 0.72), Color("#122a22"), 8, 1, 10, 5)
	fps_btn.pressed.connect(func() -> void:
		var cur_f := bool(WuxiaSettingsStore.get_val("show_fps", false))
		var new_st := WuxiaSettingsStore.set_val("show_fps", not cur_f)
		_on_settings_changed(new_st)
	)
	vb.add_child(fps_btn)
	view.add_child(drawer)
	var gear := Button.new()
	gear.name = "BattleSettingsButton"
	gear.text = "◆ 设置"
	gear.focus_mode = Control.FOCUS_NONE
	gear.add_theme_font_size_override("font_size", 15)
	apply_light_pill.call(gear, Color(0.97, 0.95, 0.91, 0.76), Color(0.58, 0.66, 0.62, 0.62), Color("#1d4236"), Color(0.88, 0.95, 0.91, 0.88), Color(0.40, 0.60, 0.52, 0.74), Color("#122a22"), 12, 1, 11, 4)
	apply_light_pill.call(leave_btn, Color(0.97, 0.91, 0.89, 0.78), Color(0.78, 0.56, 0.50, 0.66), Color("#7d2e22"), Color(0.98, 0.86, 0.83, 0.88), Color(0.77, 0.41, 0.34, 0.76), Color("#631f16"), 12, 1, 11, 4)
	gear.pressed.connect(func() -> void:
		if is_instance_valid(drawer):
			drawer.visible = not drawer.visible
	)
	var mc := view.get_node_or_null("Hd2dManualTacticsController")
	if mc != null:
		var auto_mode_btn := Button.new()
		auto_mode_btn.name = "BattleAutoModeButton"
		auto_mode_btn.focus_mode = Control.FOCUS_NONE
		auto_mode_btn.add_theme_font_size_override("font_size", 15)
		var sync_auto_btn := func(is_auto_pilot: bool) -> void:
			if not is_instance_valid(auto_mode_btn):
				return
			auto_mode_btn.text = "■ 自动中 [B]" if is_auto_pilot else "▶ 自动 [B]"
			auto_mode_btn.tooltip_text = "当前正在回合战棋自动托管，点击或按 B 随时接管手操" if is_auto_pilot else "开启回合战棋自动托管，自动走位放招（快捷键 B）"
			if not is_auto_pilot:
				apply_light_pill.call(auto_mode_btn, Color(0.97, 0.95, 0.91, 0.76), Color(0.58, 0.66, 0.62, 0.62), Color("#1d4236"), Color(0.88, 0.95, 0.91, 0.88), Color(0.40, 0.60, 0.52, 0.74), Color("#122a22"), 12, 1, 11, 4)
			else:
				apply_light_pill.call(auto_mode_btn, Color(0.99, 0.92, 0.80, 0.88), Color("#c49746"), Color("#8c3b19"), Color(1.0, 0.94, 0.84, 0.94), Color("#b5822a"), Color("#6b280e"), 12, 2, 11, 4)
		auto_mode_btn.pressed.connect(func() -> void:
			if is_instance_valid(mc):
				if mc.has_method("toggle_auto_pilot"):
					mc.call("toggle_auto_pilot")
				else:
					mc.call("set_manual_mode", not bool(mc.get("manual_mode")))
		)
		if mc.has_signal("auto_pilot_changed"):
			mc.connect("auto_pilot_changed", func(on: bool) -> void: sync_auto_btn.call(on))
		if mc.has_signal("manual_mode_changed"):
			mc.connect("manual_mode_changed", func(on: bool) -> void:
				if is_instance_valid(auto_mode_btn):
					auto_mode_btn.visible = not on
			)
		header.add_child(auto_mode_btn)
		header.move_child(auto_mode_btn, leave_btn.get_index())
		sync_auto_btn.call(bool(mc.get("auto_pilot_enabled")))
		auto_mode_btn.visible = not bool(mc.get("manual_mode"))
	header.add_child(gear)
	header.move_child(gear, leave_btn.get_index())
	leave_btn.text = "← 返廊" if (_view_mode == "game" and _session != null) else "← 返回"
	leave_btn.focus_mode = Control.FOCUS_NONE
	leave_btn.tooltip_text = "退出战场（快捷键 Esc）"
	leave_btn.add_theme_font_size_override("font_size", 15)


func _close_formation() -> void:
	if is_instance_valid(_battle_entry_overlay) and _battle_entry_overlay.has_method("dismiss_immediately"):
		_battle_entry_overlay.call("dismiss_immediately")
	super._close_formation()
	if is_instance_valid(_active_city_host):
		if is_instance_valid(_screen):
			_screen.hide()
		_active_city_host.show()
		_fade_in_control(_active_city_host, 0.22)
		_raise_active_overlays()
	elif is_instance_valid(_tower_overlay):
		_tower_overlay.show()
		_fade_in_control(_tower_overlay, 0.22)
		_raise_active_overlays()
	elif is_instance_valid(_ch2_overlay):
		_ch2_overlay.show()
		_fade_in_control(_ch2_overlay, 0.22)
		_raise_active_overlays()
	elif is_instance_valid(_screen) and _screen.visible:
		_fade_in_control(_screen, 0.22)
	_play_ink_transition("", true)
	_sync_and_announce_martial_unlocks()
	_sync_music_suite()


func _open_wentian_boss_view(board: WoodenSession.WoodenFormation, formal: bool) -> void:
	if OS.has_feature("web") and not CityPackStreamer.is_sword_arts_ready():
		CityPackStreamer.ensure_sword_arts_pack_overlay(self, _theme_resource, func() -> void: _open_wentian_boss_view(board, formal))
		return
	_last_battle_launch = {"kind": "wentian", "is_free": not formal}
	_wentian_formal = formal
	var view := WoodenView.new()
	view.name = "WentianBossSkirmish"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	view.stage_script = WentianBossHd2dStage
	var ch1 := _session as Chapter1Session
	view.set_meta("wentian_trial", true)
	if formal and ch1 != null and ch1.is_journey_mode():
		view.set_meta("wentian_lesson", ch1.courtyard_review_fact().get("kind", ""))
	view.courtyard_hour = _clock_position_text(_snapshot(), false) if formal else "申时"
	view.setup(board)
	if formal:
		view.closed.connect(_on_wentian_boss_closed.bind(view, board))
	else:
		view.closed.connect(_close_formation)
	_formation = view
	_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	if view._title_label != null:
		view._title_label.text = "问天剑坛 · 守坛剑灵试炼"
	_sync_music_suite()
	_fade_in_control(view, 0.22)


func _open_courtyard_human_view(board: WoodenSession.WoodenFormation, formal: bool, start_showcase := false) -> void:
	_last_battle_launch = {"kind": "courtyard", "is_free": not formal}
	_human_duel_formal = formal
	var view := WoodenView.new()
	view.name = "CourtyardHumanSkirmish"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	view.stage_script = CourtyardHumanStage
	view.courtyard_hour = _clock_position_text(_snapshot(), false) if formal else "辰时"
	var ch1 := _session as Chapter1Session
	view.set_meta("mentor_review_enabled", formal and ch1 != null and ch1.is_journey_mode() and not bool(ch1.state.flags.get("courtyard_human_won", false)))
	view.setup(board)
	if formal:
		view.closed.connect(_on_courtyard_human_closed.bind(view, board))
	else:
		view.closed.connect(_close_formation)
	_formation = view
	_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, start_showcase)
	_fade_in_control(view, 0.22)


func _decorate_courtyard_human_view(view: WoodenView, board: WoodenSession.WoodenFormation, start_showcase := false) -> void:
	if view._deployment_goal != null:
		view._deployment_goal.text = "WASD/右键运镜" if start_showcase else "%d 拍破阵 · 右键运镜" % board.beat_limit
		view._deployment_goal.add_theme_font_size_override("font_size", 15)
		view._deployment_goal.clip_text = true
		view._deployment_goal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var stage := view._field as CourtyardHumanStage
	var auto_btn: Button = null

	if stage != null and view._leave != null and view._leave.get_parent() != null:
		var header := view._leave.get_parent()

		auto_btn = Button.new()
		auto_btn.name = "ToggleAutoShowcaseButton"
		auto_btn.text = "▶ 自动连演"
		auto_btn.focus_mode = Control.FOCUS_ALL
		auto_btn.tooltip_text = "自动轮播全部 HD-2D 招式与六角战格（也可随时点下方任意招式立即单发！）"
		auto_btn.add_theme_font_size_override("font_size", 16)
		auto_btn.add_theme_color_override("font_color", Color("#fff6d6"))
		var demo_box := StyleBoxFlat.new()
		demo_box.bg_color = Color("#4a381d")
		demo_box.border_color = Color("#f3cd74")
		demo_box.set_border_width_all(1)
		demo_box.set_corner_radius_all(4)
		demo_box.content_margin_left = 8
		demo_box.content_margin_right = 8
		demo_box.content_margin_top = 4
		demo_box.content_margin_bottom = 4
		auto_btn.add_theme_stylebox_override("normal", demo_box)
		var demo_hover := demo_box.duplicate() as StyleBoxFlat
		demo_hover.bg_color = Color("#634b26")
		auto_btn.add_theme_stylebox_override("hover", demo_hover)
		auto_btn.pressed.connect(func() -> void:
			if not is_instance_valid(stage) or view._running:
				return
			var next_state := not stage.is_auto_showcase()
			if next_state and view._court_line != null:
				view._court_line.hide()
			stage.set_auto_showcase(next_state)
		)
		stage.auto_showcase_changed.connect(func(on: bool) -> void:
			if is_instance_valid(auto_btn):
				auto_btn.text = "■ 连演中(暂停)" if on else "▶ 自动连演"
				demo_box.bg_color = Color("#2c5c49") if on else Color("#4a381d")
				demo_box.border_color = Color("#9ef5d2") if on else Color("#f3cd74")
		)
		header.add_child(auto_btn)
		header.move_child(auto_btn, view._leave.get_index())

		var cycle_btn := Button.new()
		cycle_btn.name = "ToggleAutoCycleCombatButton"
		var init_cycle := bool(board.get("auto_cycle_forms")) if board.has_method("set_auto_cycle_forms") else true
		cycle_btn.text = "[M]自动变招:开" if init_cycle else "[M]锁定单招"
		cycle_btn.focus_mode = Control.FOCUS_ALL
		cycle_btn.tooltip_text = "开启后，实战中每拍根据距离与战况自动轮换不同剑法与大招（快捷键 M；随时点招式仍可插队指定下一招！）"
		cycle_btn.add_theme_font_size_override("font_size", 16)
		cycle_btn.add_theme_color_override("font_color", Color("#eafff5"))
		var cyc_box := StyleBoxFlat.new()
		cyc_box.bg_color = Color("#1f4d3d") if init_cycle else Color("#353834")
		cyc_box.border_color = Color("#7ef2c4") if init_cycle else Color("#7d857d")
		cyc_box.set_border_width_all(1)
		cyc_box.set_corner_radius_all(4)
		cyc_box.content_margin_left = 7
		cyc_box.content_margin_right = 7
		cyc_box.content_margin_top = 4
		cyc_box.content_margin_bottom = 4
		cycle_btn.add_theme_stylebox_override("normal", cyc_box)
		var cyc_hover := cyc_box.duplicate() as StyleBoxFlat
		cyc_hover.bg_color = Color("#2c6954")
		cycle_btn.add_theme_stylebox_override("hover", cyc_hover)
		var toggle_cycle_fn := func() -> void:
			if not board.has_method("set_auto_cycle_forms"):
				return
			var next_cyc := not bool(board.get("auto_cycle_forms"))
			board.call("set_auto_cycle_forms", next_cyc)
			cycle_btn.text = "[M]自动变招:开" if next_cyc else "[M]锁定单招"
			cyc_box.bg_color = Color("#1f4d3d") if next_cyc else Color("#353834")
			cyc_box.border_color = Color("#7ef2c4") if next_cyc else Color("#7d857d")
		cycle_btn.pressed.connect(toggle_cycle_fn)
		header.add_child(cycle_btn)
		header.move_child(cycle_btn, view._leave.get_index())

		var weather_btn := Button.new()
		weather_btn.name = "ToggleCourtyardWeatherButton"
		weather_btn.text = "[N]辰时·晨光"
		weather_btn.focus_mode = Control.FOCUS_ALL
		weather_btn.tooltip_text = "实时切换松院时辰与天气光影：辰时晨光 / 申时残阳长影 / 酉时夜雨灯火湿石（快捷键 N）"
		weather_btn.add_theme_font_size_override("font_size", 16)
		weather_btn.add_theme_color_override("font_color", Color("#eef6ff"))
		var w_box := StyleBoxFlat.new()
		w_box.bg_color = Color("#243d4d")
		w_box.border_color = Color("#82c8e8")
		w_box.set_border_width_all(1)
		w_box.set_corner_radius_all(4)
		w_box.content_margin_left = 7
		w_box.content_margin_right = 7
		w_box.content_margin_top = 4
		w_box.content_margin_bottom = 4
		weather_btn.add_theme_stylebox_override("normal", w_box)
		var w_hover := w_box.duplicate() as StyleBoxFlat
		w_hover.bg_color = Color("#31546b")
		weather_btn.add_theme_stylebox_override("hover", w_hover)
		weather_btn.pressed.connect(func() -> void:
			if not is_instance_valid(stage):
				return
			stage.cycle_courtyard_weather()
		)
		stage.weather_changed.connect(func(preset_id: String, w_lbl: String) -> void:
			if is_instance_valid(weather_btn):
				weather_btn.text = "[N]%s" % w_lbl
				if preset_id == "sunset_glow":
					w_box.bg_color = Color("#543122")
					w_box.border_color = Color("#ffb36b")
				elif preset_id == "night_rain":
					w_box.bg_color = Color("#1b2a4a")
					w_box.border_color = Color("#74a8ff")
				else:
					w_box.bg_color = Color("#243d4d")
					w_box.border_color = Color("#82c8e8")
			if is_instance_valid(header) and header.get_child_count() > 0 and header.get_child(0) is Label:
				var title_prefix := str(view.get_meta("battle_title_prefix")) if view.has_meta("battle_title_prefix") else ("问天剑坛 · 守坛剑灵试炼" if view.name == "WentianBossSkirmish" else "松院真人交锋")
				(header.get_child(0) as Label).text = "%s · %s" % [title_prefix, w_lbl.split("·")[0]]
		)
		header.add_child(weather_btn)
		header.move_child(weather_btn, view._leave.get_index())

		var cam_reset_btn := Button.new()
		cam_reset_btn.name = "ResetCourtyardCameraButton"
		cam_reset_btn.text = "视角复位"
		cam_reset_btn.focus_mode = Control.FOCUS_ALL
		cam_reset_btn.tooltip_text = "自由运镜：\n· 平移视角：W A S D / 方向键 / 鼠标左键拖动\n· 旋转与高低：鼠标右键(或中键)拖动 / [ ] 或 U O 旋转 / Shift+方向键\n· 远近缩放：鼠标滑轮 / 双指缩放 / + - 键\n· 一键复位：点击此按钮 / Backspace / Home / 双击中键"
		cam_reset_btn.add_theme_font_size_override("font_size", 16)
		cam_reset_btn.add_theme_color_override("font_color", Color("#e5f4ec"))
		var cam_box := StyleBoxFlat.new()
		cam_box.bg_color = Color("#243832")
		cam_box.border_color = Color("#6fa896")
		cam_box.set_border_width_all(1)
		cam_box.set_corner_radius_all(4)
		cam_box.content_margin_left = 7
		cam_box.content_margin_right = 7
		cam_box.content_margin_top = 4
		cam_box.content_margin_bottom = 4
		cam_reset_btn.add_theme_stylebox_override("normal", cam_box)
		var cam_hover := cam_box.duplicate() as StyleBoxFlat
		cam_hover.bg_color = Color("#314f46")
		cam_reset_btn.add_theme_stylebox_override("hover", cam_hover)
		cam_reset_btn.pressed.connect(func() -> void:
			if is_instance_valid(stage):
				stage.reset_camera_view()
		)
		stage.camera_view_changed.connect(func(_yd: float, _pd: float, _zr: float, is_custom: bool) -> void:
			if is_instance_valid(cam_reset_btn):
				cam_box.bg_color = Color("#4a3b1e") if is_custom else Color("#243832")
				cam_box.border_color = Color("#f2cd74") if is_custom else Color("#6fa896")
				cam_reset_btn.add_theme_color_override("font_color", Color("#fff5d6") if is_custom else Color("#e5f4ec"))
		)
		header.add_child(cam_reset_btn)
		header.move_child(cam_reset_btn, view._leave.get_index())

		var toggle := Button.new()
		toggle.name = "ToggleHd2dModeButton"
		toggle.text = "2D/3D"
		toggle.focus_mode = Control.FOCUS_ALL
		toggle.tooltip_text = "实时切换松院人物表现：HD-2D 纸片立绘 / 3D 模型对比"
		toggle.add_theme_font_size_override("font_size", 16)
		toggle.add_theme_color_override("font_color", Color("#f2e7ce"))
		var box := StyleBoxFlat.new()
		box.bg_color = Color("#27473c")
		box.border_color = Color("#8dc5af")
		box.set_border_width_all(1)
		box.set_corner_radius_all(4)
		box.content_margin_left = 7
		box.content_margin_right = 7
		box.content_margin_top = 4
		box.content_margin_bottom = 4
		toggle.add_theme_stylebox_override("normal", box)
		var hover_box := box.duplicate() as StyleBoxFlat
		hover_box.bg_color = Color("#345d4e")
		toggle.add_theme_stylebox_override("hover", hover_box)
		toggle.pressed.connect(func() -> void:
			if not is_instance_valid(stage):
				return
			stage.set_hd2d_mode(not stage.use_hd2d_standees)
			toggle.text = "2D/3D" if stage.use_hd2d_standees else "3D/2D"
		)
		header.add_child(toggle)
		header.move_child(toggle, view._leave.get_index())

	if view._battle_footer == null or view._battle_footer.get_parent() == null:
		return

	var move_panel := PanelContainer.new()
	move_panel.name = "CourtyardMoveBar"
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#14201ce8")
	panel_style.border_color = Color("#6b9985")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(5)
	panel_style.content_margin_left = 10
	panel_style.content_margin_right = 10
	panel_style.content_margin_top = 5
	panel_style.content_margin_bottom = 5
	move_panel.add_theme_stylebox_override("panel", panel_style)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 3)
	move_panel.add_child(vbox)

	var pill_normal := StyleBoxFlat.new()
	pill_normal.bg_color = Color("#202e29")
	pill_normal.border_color = Color("#4a685c")
	pill_normal.set_border_width_all(1)
	pill_normal.set_corner_radius_all(4)
	pill_normal.content_margin_left = 7
	pill_normal.content_margin_right = 7
	pill_normal.content_margin_top = 2
	pill_normal.content_margin_bottom = 2

	var pill_ult := pill_normal.duplicate() as StyleBoxFlat
	pill_ult.bg_color = Color("#362a1c")
	pill_ult.border_color = Color("#d4ad5b")

	var pill_staff := pill_normal.duplicate() as StyleBoxFlat
	pill_staff.bg_color = Color("#322315")
	pill_staff.border_color = Color("#b87c38")

	var pill_blade := pill_normal.duplicate() as StyleBoxFlat
	pill_blade.bg_color = Color("#311722")
	pill_blade.border_color = Color("#ba3b58")

	var pill_active := StyleBoxFlat.new()
	pill_active.bg_color = Color("#2f6351")
	pill_active.border_color = Color("#ffe596")
	pill_active.set_border_width_all(2)
	pill_active.set_corner_radius_all(4)
	pill_active.content_margin_left = 7
	pill_active.content_margin_right = 7
	pill_active.content_margin_top = 2
	pill_active.content_margin_bottom = 2

	var pill_hover := pill_normal.duplicate() as StyleBoxFlat
	pill_hover.bg_color = Color("#2e483f")
	pill_hover.border_color = Color("#9be3c6")

	var jiang_row := HBoxContainer.new()
	jiang_row.add_theme_constant_override("separation", 5)
	var jiang_title := _make_label("◆砚秋剑招", 15, Color("#b7ead4"), false)
	jiang_title.custom_minimum_size.x = 72
	jiang_row.add_child(jiang_title)
	var jiang_pills := HFlowContainer.new()
	jiang_pills.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	jiang_pills.add_theme_constant_override("h_separation", 4)
	jiang_pills.add_theme_constant_override("v_separation", 2)
	jiang_row.add_child(jiang_pills)
	vbox.add_child(jiang_row)

	var tinglan_row := HBoxContainer.new()
	tinglan_row.add_theme_constant_override("separation", 5)
	var tinglan_title := _make_label("◇%s武学" % str((board.units[1] as Dictionary).get("short_name", "听岚")) if board.units.size() > 1 else "◇同门武学", 15, Color("#8eeeff"), false)
	tinglan_title.name = "CompanionMovesTitle"
	tinglan_title.custom_minimum_size.x = 72
	tinglan_row.add_child(tinglan_title)
	var tinglan_pills := HFlowContainer.new()
	tinglan_pills.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tinglan_pills.add_theme_constant_override("h_separation", 4)
	tinglan_pills.add_theme_constant_override("v_separation", 2)
	tinglan_row.add_child(tinglan_pills)
	vbox.add_child(tinglan_row)

	var rival_row := HBoxContainer.new()
	rival_row.add_theme_constant_override("separation", 5)
	var rival_title := _make_label("◆棍刀武学", 15, Color("#ffbe78"), false)
	rival_title.custom_minimum_size.x = 72
	rival_row.add_child(rival_title)
	var rival_pills := HFlowContainer.new()
	rival_pills.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rival_pills.add_theme_constant_override("h_separation", 4)
	rival_pills.add_theme_constant_override("v_separation", 2)
	rival_row.add_child(rival_pills)
	vbox.add_child(rival_row)
	rival_row.visible = start_showcase

	var desc_lbl := _make_label("", 14, Color("#e4decb"), true, "CourtyardMoveDesc")
	vbox.add_child(desc_lbl)

	var rival_specs: Array[Dictionary] = [
		{"id": "staff_mountain_push", "hk": "R", "kc": KEY_R, "label": "崩山横棍", "kind": "staff", "desc": "【青崖重棍】拔棍横扫，裂地碎石震退 1 格并断招。"},
		{"id": "staff_whirl_sweep", "hk": "T", "kc": KEY_T, "label": "盘龙扫堂棍", "kind": "staff", "desc": "【青崖重棍】沉腰马步 190 度巨棍横扫，震裂前方双人！"},
		{"id": "staff_sky_crack", "hk": "Y", "kc": KEY_Y, "label": "千钧劈山棍", "kind": "staff", "desc": "【镇山绝技】金箍重棍擎天怒砸，熔岩地裂巨石崩起破防！"},
		{"id": "blade_shadow_lunge", "hk": "F", "kc": KEY_F, "label": "疾风掠影刀", "kind": "blade", "desc": "【松门快刀】血影瞬步贴身，黑芯弯月刀罡一闪贯阵！"},
		{"id": "blade_whirl_flurry", "hk": "G", "kc": KEY_G, "label": "松影回旋刀", "kind": "blade", "desc": "【绝命快刀】拔刀旋身双弧，腥红血月三重裂空二连斩！"},
		{"id": "blade_sever_pulse", "hk": "H", "kc": KEY_H, "label": "断水截脉刀", "kind": "blade", "desc": "【松门快刀】逆刃贴地挑斩，血月刀罡破除守势并断脉！"},
	]
	var rival_desc_map: Dictionary = {}
	for rspec: Dictionary in rival_specs:
		rival_desc_map[str(rspec.id)] = "%s：%s" % [str(rspec.label), str(rspec.desc)]

	var jiang_buttons: Dictionary = {}
	var comp_buttons: Dictionary = {}
	var rival_buttons: Dictionary = {}
	var hotkey_actions: Dictionary = {}
	var ult_ids := ["nine_heavens_thunder", "myriad_swords_return", "dual_taiji_array", "tinglan_frost_blossom"]
	var active_showcase_id := [""]
	var active_rival_id := [""]

	var sync_move_ui := func() -> void:
		for fid: String in jiang_buttons:
			var b: Button = jiang_buttons[fid]
			var selected: bool = (board.chosen == fid and active_showcase_id[0] == "") or (active_showcase_id[0] == fid)
			var base_st := pill_ult if fid in ult_ids else pill_normal
			b.add_theme_stylebox_override("normal", pill_active if selected else base_st)
			b.add_theme_color_override("font_color", Color("#fff9e6") if selected else (Color("#ffe29a") if fid in ult_ids else Color("#d2ddd2")))
		var chosen_comp := str(board.get("chosen_companion")) if board.has_method("companion_form") else ""
		for cid: String in comp_buttons:
			var cb: Button = comp_buttons[cid]
			var selected_c: bool = (chosen_comp == cid and active_showcase_id[0] == "") or (active_showcase_id[0] == cid)
			var base_cst := pill_ult if cid in ult_ids else pill_normal
			cb.add_theme_stylebox_override("normal", pill_active if selected_c else base_cst)
			cb.add_theme_color_override("font_color", Color("#fff9e6") if selected_c else (Color("#9ef4ff") if cid in ult_ids else Color("#d2ddd2")))
		for rspec2: Dictionary in rival_specs:
			var rid2 := str(rspec2.id)
			if rival_buttons.has(rid2):
				var rb: Button = rival_buttons[rid2]
				var sel_r: bool = (active_showcase_id[0] == rid2) or (active_rival_id[0] == rid2)
				var is_st := str(rspec2.kind) == "staff"
				rb.add_theme_stylebox_override("normal", pill_active if sel_r else (pill_staff if is_st else pill_blade))
				rb.add_theme_color_override("font_color", Color("#fff9e6") if sel_r else (Color("#ffd08e") if is_st else Color("#ffaec0")))
		var mode_tag := "【实战四系实时变招】" if view._running else "【点任意四系招式即刻演示】"
		if rival_desc_map.has(active_showcase_id[0]):
			desc_lbl.text = "%s %s" % [mode_tag, str(rival_desc_map[active_showcase_id[0]])]
			return
		var j_sk := board.form(board.chosen)
		var j_desc := "%s %s：%s" % [mode_tag, str(j_sk.get("label", "剑招")), str(j_sk.get("description", ""))]
		if board.has_method("companion_form") and not chosen_comp.is_empty():
			var c_sk: Dictionary = board.call("companion_form", chosen_comp)
			j_desc += "  |  %s：%s" % [str(c_sk.get("label", "")), str(c_sk.get("description", ""))]
		if rival_desc_map.has(active_rival_id[0]):
			j_desc += "  |  对手：%s" % str(rival_desc_map[active_rival_id[0]])
		desc_lbl.text = j_desc

	var j_keys: Array[String] = ["", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "E"]
	var j_keycodes: Array[int] = [0, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0, KEY_E]
	var j_idx := 0
	for skill: Dictionary in board.learned_forms:
		var fid := str(skill.id)
		var hk: String = j_keys[j_idx] if j_idx < j_keys.size() else ""
		var kc: int = j_keycodes[j_idx] if j_idx < j_keycodes.size() else 0
		j_idx += 1
		var btn := Button.new()
		btn.name = "JiangMove_" + fid
		btn.text = ("[%s]%s" % [hk, str(skill.label)]) if not hk.is_empty() else str(skill.label)
		btn.tooltip_text = str(skill.get("description", ""))
		btn.focus_mode = Control.FOCUS_ALL
		btn.add_theme_font_size_override("font_size", 14)
		btn.add_theme_stylebox_override("hover", pill_hover)
		var trigger_j := func() -> void:
			active_showcase_id[0] = fid
			board.choose_form(fid)
			sync_move_ui.call()
			if not view._running and is_instance_valid(stage):
				if view._court_line != null:
					view._court_line.hide()
				stage.play_showcase_move(fid, true)
			elif view.has_method("_refresh_forms"):
				view.call("_refresh_forms")
		btn.pressed.connect(trigger_j)
		btn.mouse_entered.connect(func() -> void:
			if is_instance_valid(stage) and not view._running:
				stage.preview_showcase_move_hexes(fid)
		)
		if kc != 0:
			hotkey_actions[kc] = trigger_j
		jiang_pills.add_child(btn)
		jiang_buttons[fid] = btn

	var c_keys: Array[String] = ["", "Z", "X", "C", "V", "Q"]
	var c_keycodes: Array[int] = [0, KEY_Z, KEY_X, KEY_C, KEY_V, KEY_Q]
	if board.has_method("companion_form"):
		var comp_list: Array = board.get("companion_forms")
		var c_idx := 0
		for cskill: Dictionary in comp_list:
			var cid := str(cskill.id)
			var chk: String = c_keys[c_idx] if c_idx < c_keys.size() else ""
			var ckc: int = c_keycodes[c_idx] if c_idx < c_keycodes.size() else 0
			c_idx += 1
			var cbtn := Button.new()
			cbtn.name = "TinglanMove_" + cid
			cbtn.text = ("[%s]%s" % [chk, str(cskill.label)]) if not chk.is_empty() else str(cskill.label)
			cbtn.tooltip_text = str(cskill.get("description", ""))
			cbtn.focus_mode = Control.FOCUS_ALL
			cbtn.add_theme_font_size_override("font_size", 14)
			cbtn.add_theme_stylebox_override("hover", pill_hover)
			var trigger_c := func() -> void:
				active_showcase_id[0] = cid
				board.call("choose_companion_form", cid)
				sync_move_ui.call()
				if not view._running and is_instance_valid(stage):
					if view._court_line != null:
						view._court_line.hide()
					stage.play_showcase_move(cid, true)
			cbtn.pressed.connect(trigger_c)
			cbtn.mouse_entered.connect(func() -> void:
				if is_instance_valid(stage) and not view._running:
					stage.preview_showcase_move_hexes(cid)
			)
			if ckc != 0:
				hotkey_actions[ckc] = trigger_c
			tinglan_pills.add_child(cbtn)
			comp_buttons[cid] = cbtn

	for rspec: Dictionary in rival_specs:
		var rid := str(rspec.id)
		var rhk := str(rspec.hk)
		var rkc := int(rspec.kc)
		var rbtn := Button.new()
		rbtn.name = "RivalMove_" + rid
		rbtn.text = "[%s]%s" % [rhk, str(rspec.label)]
		rbtn.tooltip_text = str(rspec.desc)
		rbtn.focus_mode = Control.FOCUS_ALL
		rbtn.add_theme_font_size_override("font_size", 14)
		rbtn.add_theme_stylebox_override("hover", pill_hover)
		var trigger_r := func() -> void:
			active_showcase_id[0] = rid
			active_rival_id[0] = rid
			if board.has_method("choose_enemy_form"):
				board.call("choose_enemy_form", rid)
			sync_move_ui.call()
			if not view._running and is_instance_valid(stage):
				if view._court_line != null:
					view._court_line.hide()
				stage.play_showcase_move(rid, true)
		rbtn.pressed.connect(trigger_r)
		rbtn.mouse_entered.connect(func() -> void:
			if is_instance_valid(stage) and not view._running:
				stage.preview_showcase_move_hexes(rid)
		)
		if rkc != 0:
			hotkey_actions[rkc] = trigger_r
		rival_pills.add_child(rbtn)
		rival_buttons[rid] = rbtn

	if is_instance_valid(stage):
		stage.showcase_move_triggered.connect(func(mid: String) -> void:
			active_showcase_id[0] = mid
			if rival_buttons.has(mid):
				active_rival_id[0] = mid
			elif not board.form(mid).is_empty():
				board.choose_form(mid)
			elif board.has_method("choose_companion_form"):
				board.call("choose_companion_form", mid)
			sync_move_ui.call()
		)
		stage.live_combat_move_cast.connect(func(actor_idx: int, form_id: String, _form_lbl: String) -> void:
			if form_id.is_empty():
				return
			if actor_idx == 0:
				active_showcase_id[0] = form_id
			elif actor_idx >= 2:
				active_rival_id[0] = form_id
			sync_move_ui.call()
		)

	var cycle_toggle_btn := view.find_child("ToggleAutoCycleCombatButton", true, false) as Button
	if cycle_toggle_btn != null:
		hotkey_actions[KEY_M] = func() -> void:
			cycle_toggle_btn.pressed.emit()
			sync_move_ui.call()
		cycle_toggle_btn.pressed.connect(func() -> void: sync_move_ui.call())

	var weather_toggle_btn := view.find_child("ToggleCourtyardWeatherButton", true, false) as Button
	if weather_toggle_btn != null:
		hotkey_actions[KEY_N] = func() -> void:
			weather_toggle_btn.pressed.emit()

	sync_move_ui.call()
	var outer_layout := view._battle_footer.get_parent()
	outer_layout.add_child(move_panel)
	outer_layout.move_child(move_panel, view._battle_footer.get_index())
	move_panel.set_meta("show_pref", start_showcase)
	move_panel.visible = start_showcase

	# Hide move panel only if the post-battle review screen opens
	if view._review_footer != null:
		view._review_footer.visibility_changed.connect(func() -> void:
			if is_instance_valid(move_panel) and is_instance_valid(view._review_footer):
				move_panel.visible = (not view._review_footer.visible) and bool(move_panel.get_meta("show_pref", false))
		)
	if view._start != null:
		view._start.pressed.connect(func() -> void:
			if is_instance_valid(auto_btn):
				auto_btn.hide()
			sync_move_ui.call()
		)

	# Attach 1-key shortcut listener (1-9, 0, Q, E, Z, X, C, V) right onto the skirmish view!
	var shortcut_listener := _MoveHotkeyListener.new()
	shortcut_listener.hotkey_actions = hotkey_actions
	view.add_child(shortcut_listener)

	if view._leave != null and view._leave.get_parent() != null:
		_attach_battle_music_and_manual_tactics(view, view._leave.get_parent(), view._leave, start_showcase)

	if board.has_signal("wentian_art_unlocked"):
		var on_art_unlocked := func() -> void:
			if not is_instance_valid(jiang_pills) or jiang_buttons.has("wentian_sever_illusion"):
				return
			var wbtn := Button.new()
			wbtn.name = "JiangMove_wentian_sever_illusion"
			wbtn.text = "★问天归真剑"
			wbtn.tooltip_text = "【问天传承绝学】万载剑意贯霄轰落，直接震碎护体剑罡并破招！"
			wbtn.add_theme_font_size_override("font_size", 14)
			wbtn.add_theme_stylebox_override("normal", pill_ult)
			wbtn.add_theme_stylebox_override("hover", pill_hover)
			wbtn.add_theme_color_override("font_color", Color("#ffe596"))
			wbtn.pressed.connect(func() -> void:
				active_showcase_id[0] = "wentian_sever_illusion"
				board.choose_form("wentian_sever_illusion")
				sync_move_ui.call()
				if not view._running and is_instance_valid(stage):
					stage.play_showcase_move("wentian_sever_illusion", true)
			)
			jiang_pills.add_child(wbtn)
			jiang_buttons["wentian_sever_illusion"] = wbtn
			sync_move_ui.call()
		# The callback captures the RefCounted board through sync_move_ui. Remove
		# only this view's connection, including when the art never unlocks.
		board.connect("wentian_art_unlocked", on_art_unlocked)
		view.tree_exiting.connect(func() -> void:
			if board.is_connected("wentian_art_unlocked", on_art_unlocked):
				board.disconnect("wentian_art_unlocked", on_art_unlocked)
		, CONNECT_ONE_SHOT)

	_sync_music_suite()

	if stage is WuxiaScenicBattleStage:
		_mount_scenic_terrain_and_tour_ui(view, stage as WuxiaScenicBattleStage, view.name == "ScenicBattleStageView")

	if start_showcase and is_instance_valid(stage):
		if view._court_line != null:
			view._court_line.hide()
		stage.call_deferred("set_auto_showcase", true)

	if not start_showcase and view.name != "ScenicBattleStageView":
		_play_battle_entry_transition(view, board)


func _on_wentian_boss_closed(view: WoodenView, board: WoodenSession.WoodenFormation) -> void:
	if _formation != view:
		return
	var report_data := {}
	var m_ctrl := view.get_node_or_null("Hd2dManualTacticsController")
	if m_ctrl != null and m_ctrl.has_method("get_battle_report"):
		report_data = (m_ctrl.call("get_battle_report") as Dictionary).duplicate(true)
	var ch1 := _session as Chapter1Session
	var msg_out := "问天剑坛试炼已结算。"
	var show_month_rep := false
	var won_w := false
	if ch1 != null and ch1.is_wentian_boss_active():
		if not str(board.outcome).is_empty():
			won_w = str(board.outcome) in ["胜", "victory"]
			var res := ch1.finish_wentian_boss("", view.wentian_review_fact() if won_w else {})
			if bool(res.get("ok", false)):
				if won_w:
					_reward_battle_win(false, 50)
				msg_out = str(res.get("message", "问天剑坛试炼已结算。"))
				_set_status(msg_out, false)
				show_month_rep = ch1.is_month_mode()
				if ch1.is_journey_mode() and str(ch1.state.get("phase", "")) == "result":
					ch1.call("acknowledge_result")
			else:
				_set_status(str(res.get("reason", "结算未完成。")), true)
		else:
			ch1.cancel_wentian_boss()
	var settlement_seen := bool(view.get_meta("_settlement_seen_by_player", false))
	_close_formation()
	_render()
	if ch1 != null and ch1.is_journey_mode() and won_w:
		if _store != null and bool(ch1.call("can_save")):
			_store.call("save_session", ch1)
		if not Chapter1FullJourneyDirector.pending_departure_scene(ch1.state.flags).is_empty():
			_resume_wentian_journey()
			return
	if show_month_rep and not settlement_seen and not report_data.is_empty():
		report_data["battle_title"] = "问天古坛 · 玄霄试剑"
		report_data["won"] = won_w
		report_data["reward_text"] = msg_out
		_open_battle_report(report_data)


func _on_courtyard_human_closed(view: WoodenView, board: WoodenSession.WoodenFormation) -> void:
	if _formation != view:
		return
	var ch1 := _session as Chapter1Session
	var begin_review := false
	if ch1 != null and ch1.is_courtyard_human_active():
		if not str(board.outcome).is_empty():
			var won_h := str(board.outcome) in ["胜", "victory"]
			var first := bool(view.get_meta("mentor_review_enabled", false))
			var fact: Dictionary = view.call("mentor_review_fact") if first and won_h and view.has_method("mentor_review_fact") else {}
			var res := ch1.finish_courtyard_human("", fact)
			if bool(res.get("ok", false)):
				if won_h:
					_reward_battle_win(false)
					begin_review = first and bool(ch1.state.flags.get("courtyard_review_pending", false))
				_set_status(str(res.get("message", "松院真人交锋已结算。")), false)
				if ch1.is_journey_mode() and str(ch1.state.get("phase", "")) == "result":
					ch1.call("acknowledge_result")
					if _store != null and ch1.can_save():
						_store.call("save_session", ch1)
			else:
				_set_status(str(res.get("reason", "结算未完成。")), true)
		else:
			ch1.cancel_courtyard_human()
	_close_formation()
	_render()
	if begin_review:
		_open_story_theatre("story_ch2_mentor_review")


func _open_three_day_summary() -> void:
	var ch1 := _session as Chapter1Session
	if ch1 == null or is_instance_valid(_summary_overlay):
		return
	if _system_menu_open:
		_toggle_system_menu()
	var summ := ch1.three_day_summary()
	if int(summ.get("day", 1)) >= 3:
		Chapter1NgPlus.record_clear(summ, _snapshot().get("flags", {}) as Dictionary, legacy_path)
	_summary_overlay = Chapter1SummaryOverlay.new()
	if _theme_resource != null:
		_summary_overlay.theme = _theme_resource
	add_child(_summary_overlay)
	_summary_overlay.present(summ)
	_summary_overlay.continue_roaming.connect(_close_three_day_summary)
	_summary_overlay.start_new_journey.connect(_restart_from_summary)
	_summary_overlay.start_ng_plus.connect(_start_ng_plus_from_summary)
	_summary_overlay.enter_chapter2.connect(func() -> void:
		_close_three_day_summary()
		_open_chapter2_overlay(true)
	)
	_summary_overlay.enter_ending_gallery.connect(func() -> void:
		_close_three_day_summary()
		_open_ending_gallery(false, "banter")
	)
	_summary_overlay.open_jianxin_poster.connect(func() -> void:
		var st_p: Dictionary = _snapshot() if _session != null else {}
		var pv: RefCounted = (_session.get("persona_state") as RefCounted) if _session != null and _session.get("persona_state") is RefCounted else null
		var cv: RefCounted = (_session.get("chronicle_ledger") as RefCounted) if _session != null and _session.get("chronicle_ledger") is RefCounted else null
		var old_p := get_node_or_null("WuxiaJianxinPosterOverlay")
		if is_instance_valid(old_p):
			old_p.queue_free()
		var pov := WuxiaJianxinPosterOverlay.new()
		add_child(pov)
		pov.open_poster(st_p, pv, cv, _theme_resource)
	)


func _close_three_day_summary() -> void:
	if is_instance_valid(_summary_overlay):
		_summary_overlay.queue_free()
		_summary_overlay = null


func _open_chapter2_overlay(from_campaign: bool) -> void:
	if is_instance_valid(_ch2_overlay):
		_ch2_overlay.queue_free()
		_ch2_overlay = null
	_ch2_from_campaign = from_campaign and _session != null
	var ov := Chapter2JianghuOverlay.new()
	if _theme_resource != null:
		ov.theme = _theme_resource
	add_child(ov)
	_ch2_overlay = ov
	var st := _snapshot() if _ch2_from_campaign else {}
	var flgs: Dictionary = st.get("flags", {}) if _ch2_from_campaign else Chapter1BuildSystem.get_sandbox_flags()
	var prof := Chapter1BuildSystem.compute_combat_profile(st, not _ch2_from_campaign)
	ov.present(Chapter2Director.load_progress(), prof, not _ch2_from_campaign, _theme_resource, flgs, "", st)
	ov.launch_ch2_battle.connect(_launch_ch2_battle)
	ov.companion_selected.connect(_on_ch2_companion_selected)
	ov.stop_selected.connect(func(_sid: String) -> void: _sync_music_suite())
	ov.open_stop_drama_requested.connect(func(scene_id: String, auto_launch_stop: String, boon_id: String) -> void:
		_open_story_theatre(scene_id, func() -> void:
			if not auto_launch_stop.is_empty():
				_launch_ch2_battle(auto_launch_stop, boon_id)
		)
	)
	ov.open_tower_requested.connect(func() -> void: _open_tower_overlay(_ch2_from_campaign))
	ov.open_puzzles_requested.connect(_open_puzzle_overlay)
	ov.open_daily_trial_requested.connect(_open_daily_trial_overlay)
	ov.open_chapter3_requested.connect(_open_chapter3_overlay)
	ov.open_scenic_stage_requested.connect(func(stage_id: String) -> void:
		if _ch2_from_campaign and _session != null:
			_city_from_campaign = true
		if is_instance_valid(_ch2_overlay):
			_ch2_overlay.hide()
		open_scenic_stage_story_and_battle(stage_id)
	)
	ov.open_build_requested.connect(func() -> void: _open_build_overlay(not _ch2_from_campaign))
	ov.closed.connect(_close_chapter2_overlay)
	_raise_active_overlays()
	_sync_music_suite()


func _close_chapter2_overlay() -> void:
	if is_instance_valid(_ch2_overlay):
		_ch2_overlay.queue_free()
		_ch2_overlay = null
	if is_instance_valid(_screen) and not is_instance_valid(_active_city_host) and not is_instance_valid(_tower_overlay):
		_screen.show()
	_sync_music_suite()


func _ensure_chengdu_journey_companion() -> void:
	var ch1 := _session as Chapter1Session
	if ch1 == null or not ch1.is_journey_mode():
		return
	var fl: Dictionary = ch1.state.get("flags", {}) as Dictionary
	var changed := false
	var is_ten := bool(fl.get("ch0_completed", false)) or bool(fl.get("campaign_ten_chapter", false))
	if is_ten and not bool(fl.get("ch4_companion_auto_set", false)):
		fl["ch4_companion_auto_set"] = true
		changed = true
		if Chapter1BuildSystem.active_companion_id(fl) == "tinglan":
			Chapter1BuildSystem.select_companion(fl, ch1.state, "xiaotang", false)
	if changed and _store != null and bool(ch1.call("can_save")):
		_store.call("save_session", ch1)


func _ensure_hangzhou_journey_companion() -> void:
	var ch1 := _session as Chapter1Session
	if ch1 == null or not ch1.is_journey_mode():
		return
	var fl: Dictionary = ch1.state.get("flags", {}) as Dictionary
	var changed := false
	var is_ten := bool(fl.get("ch0_completed", false)) or bool(fl.get("campaign_ten_chapter", false))
	if is_ten and bool(fl.get("journey_hangzhou_arrived", false)) and not bool(fl.get("ch5_companion_auto_set", false)):
		fl["ch5_companion_auto_set"] = true
		changed = true
		if Chapter1BuildSystem.active_companion_id(fl) in ["tinglan", "xiaotang"]:
			Chapter1BuildSystem.select_companion(fl, ch1.state, "yunzhou", false)
	if changed and _store != null and bool(ch1.call("can_save")):
		_store.call("save_session", ch1)


func _launch_ch2_battle(stop_id: String, boon_id: String) -> void:
	if _formation != null:
		return
	var free_p := not (_ch2_from_campaign and _session != null)
	if not free_p and stop_id.begins_with("ch2_chengdu"):
		_ensure_chengdu_journey_companion()
	elif not free_p and stop_id.begins_with("ch2_hangzhou"):
		_ensure_hangzhou_journey_companion()
	var st := _snapshot() if not free_p else {}
	var board := Chapter2Director.make_ch2_board(stop_id, st, free_p, boon_id)
	if board == null:
		_set_status("无法开启第二章「出蜀入江湖」关卡战局。", true)
		return
	var stage_id := Chapter2Director.stage_id_for_stop(stop_id)
	var scenic_id := WuxiaScenicBattleStage.stage_id_for_battle(stop_id)
	if not CityPackStreamer.is_stage_plate_ready(scenic_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, scenic_id, _theme_resource, func() -> void: _launch_ch2_battle(stop_id, boon_id))
		return
	_last_battle_launch = {"kind": "ch2", "stop_id": stop_id, "boon_id": boon_id, "is_free": free_p}
	_human_duel_formal = not free_p
	var view := WoodenView.new()
	view.name = "Chapter2Battle"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	_apply_scenic_stage_to_view(view, scenic_id)
	view.courtyard_hour = str(WuxiaScenicBattleStage.catalog_entry(scenic_id).get("hour", "申时"))
	if stop_id == "ch2_chengdu_arena":
		view.set_meta("wentian_trial", true)
		view.set_meta("chengdu_arena_trial", true)
		view.set_meta("sanctum_trial_kind", "chengdu_arena")
	elif stop_id == "ch2_hangzhou_pavilion":
		view.set_meta("wentian_trial", true)
		view.set_meta("sanctum_trial_kind", "hangzhou_pavilion")
	elif stop_id == "ch2_ancient_altar":
		view.set_meta("wentian_trial", true)
		view.set_meta("sanctum_trial_kind", "cangxuan_altar")
	elif stop_id == "ch2_tianheng_summit":
		view.set_meta("wentian_trial", true)
		view.set_meta("sanctum_trial_kind", "tianheng_summit")
	view.setup(board)
	view.closed.connect(_on_ch2_battle_closed.bind(view, board, stop_id))
	_formation = view
	if is_instance_valid(_active_city_host):
		_active_city_host.hide()
	if is_instance_valid(_ch2_overlay):
		_ch2_overlay.hide()
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	var pres := Chapter2Director.stop_presentation(stop_id)
	var battle_title := str(pres.get("title", "出蜀江湖战"))
	view.set_meta("battle_title_prefix", battle_title)
	view.set_meta("music_suite", Chapter2Director.music_suite_for_stop(stop_id))
	if view._title_label != null:
		view._title_label.text = battle_title
	if stage_id in ["chengdu", "hangzhou"]:
		var stg := view._field as CourtyardHumanStage
		if stg != null and stg.has_method("set_courtyard_weather"):
			stg.call("set_courtyard_weather", "night_rain" if stage_id == "chengdu" else "sunset_glow")
	_sync_music_suite()


func _on_ch2_battle_closed(view: WoodenView, board: WoodenSession.WoodenFormation, stop_id: String) -> void:
	if _formation != view:
		return
	var free_p := not (_ch2_from_campaign and _session != null)
	var won := str(board.outcome) in ["胜", "victory"]
	var reward_msg := ""
	if won:
		Chapter2Director.record_stop_win(stop_id)
		var sil := 260 if stop_id == "ch2_tianheng_summit" else (180 if stop_id == "ch2_ngplus_guantao" else 150)
		_reward_battle_win(free_p, sil)
		reward_msg = Chapter2Director.apply_stop_rewards(stop_id, _session, free_p)
		if not free_p and _session is Chapter1Session:
			var ch1_win := _session as Chapter1Session
			var c_flags: Dictionary = ch1_win.state.get("flags", {}) as Dictionary
			match stop_id:
				"ch2_chengdu_arena":
					c_flags["ch2_chengdu_won"] = true
					ch1_win.record_chengdu_arena_fact(view.wentian_review_fact())
				"ch2_hangzhou_pavilion":
					c_flags["ch2_hangzhou_won"] = true
					ch1_win.record_hangzhou_pavilion_fact(view.wentian_review_fact())
				"ch2_ancient_altar":
					c_flags["ch2_altar_won"] = true
					c_flags["ch6_altar_witnessed"] = true
					ch1_win.record_cangxuan_altar_fact(view.wentian_review_fact())
				"ch2_ngplus_guantao": c_flags["ch2_guantao_won"] = true
				"ch2_chengdu_hongying_duet":
					c_flags["hongying_duet_won"] = true
					c_flags["companion_hongying"] = true
				"ch2_hangzhou_chuxi_duet":
					c_flags["chuxi_duet_won"] = true
					c_flags["companion_chuxi"] = true
				"ch2_tianheng_summit":
					c_flags["ch2_tianheng_summit_won"] = true
					c_flags["ch7_summit_witnessed"] = true
					c_flags["ngplus_villain_allies_unlocked"] = true
					c_flags["villain_moxiaosheng_4_done"] = true
					c_flags["villain_xiaozhige_4_done"] = true
					c_flags["companion_chuxi"] = true
					c_flags["companion_hongying"] = true
					ch1_win.record_tianheng_summit_fact(view.wentian_review_fact())
			if _store != null and bool(_session.call("can_save")):
				_store.call("save_session", _session)
		if stop_id == "ch2_hangzhou_chuxi_duet":
			WestLakeTenViewsDirector.record_main_act_battle("hz_main_2")
		elif stop_id == "ch2_hangzhou_pavilion":
			WestLakeTenViewsDirector.record_main_act_battle("hz_main_4")
		elif stop_id == "ch2_chengdu_hongying_duet":
			ChengduBashuViewsDirector.record_main_act_battle("cd_main_2")
		elif stop_id == "ch2_chengdu_arena":
			ChengduBashuViewsDirector.record_main_act_battle("cd_main_4")
		if stop_id == "ch2_tianheng_summit":
			var sb_f := Chapter1BuildSystem.get_sandbox_flags() as Dictionary
			sb_f["ch2_tianheng_summit_won"] = true
			sb_f["ngplus_villain_allies_unlocked"] = true
			Chapter1NgPlus.sync_legacy_from_progress(_snapshot() if _session != null else {}, legacy_path)
	_close_formation()
	if is_instance_valid(_active_city_host):
		_active_city_host.show()
		_sync_city_journey_banner()
		_sync_hangzhou_quest_ui()
		_sync_chengdu_quest_ui()
	if is_instance_valid(_ch2_overlay):
		_ch2_overlay.show()
		var st := _snapshot() if not free_p else {}
		var flgs: Dictionary = st.get("flags", {}) if not free_p else Chapter1BuildSystem.get_sandbox_flags()
		var prof := Chapter1BuildSystem.compute_combat_profile(st, free_p)
		_ch2_overlay.present(Chapter2Director.load_progress(), prof, free_p, _theme_resource, flgs, stop_id if won else "", st)
		var pres := Chapter2Director.stop_presentation(stop_id)
		if is_instance_valid(_ch2_overlay._status_lbl):
			_ch2_overlay._status_lbl.text = reward_msg if not reward_msg.is_empty() else (str(pres.get("win", "此关已破！")) if won else str(pres.get("loss", "整备后再战。")))
	_render()
	_raise_active_overlays()
	_sync_music_suite()
	var pending_post := _pending_hangzhou_post_story_id
	_pending_hangzhou_post_story_id = ""
	if won and not pending_post.is_empty():
		_open_story_theatre(pending_post, func() -> void:
			_sync_hangzhou_quest_ui()
		)
	var pending_cd_post := _pending_chengdu_post_story_id
	_pending_chengdu_post_story_id = ""
	if won and not pending_cd_post.is_empty():
		_open_story_theatre(pending_cd_post, func() -> void:
			_sync_chengdu_quest_ui()
		)
	var ch1_after := _session as Chapter1Session
	if won and stop_id == "ch2_tianheng_summit":
		_open_story_theatre("story_tianheng_summit_post", func() -> void:
			_on_ch7_tianheng_summit_resolved(free_p)
		)
	elif won and not free_p and ch1_after != null and ch1_after.is_journey_mode():
		var c_fl_after := ch1_after.state.get("flags", {}) as Dictionary
		var is_ten_ch_after := bool(c_fl_after.get("ch0_completed", false)) or bool(c_fl_after.get("campaign_ten_chapter", false))
		if stop_id == "ch2_chengdu_arena" and is_ten_ch_after and not bool(c_fl_after.get("journey_chengdu_cleared", false)) and pending_cd_post != "story_ch2_chengdu_post":
			_open_story_theatre("story_ch2_chengdu_post", func() -> void:
				_sync_city_journey_banner()
			)
		elif stop_id == "ch2_chengdu_arena" and not is_ten_ch_after and not bool(c_fl_after.get("ch2_chengdu_post_done", false)) and pending_cd_post != "story_ch2_chengdu_post":
			_open_story_theatre("story_ch2_chengdu_post", func() -> void:
				_sync_city_journey_banner()
			)
		elif stop_id == "ch2_hangzhou_pavilion" and is_ten_ch_after and not bool(c_fl_after.get("journey_hangzhou_cleared", false)) and pending_post != "story_ch2_hangzhou_post":
			_open_story_theatre("story_ch2_hangzhou_post", func() -> void:
				_sync_city_journey_banner()
			)
		elif stop_id == "ch2_hangzhou_pavilion" and not is_ten_ch_after and not bool(c_fl_after.get("ch2_hangzhou_post_done", false)) and pending_post != "story_ch2_hangzhou_post":
			_open_story_theatre("story_ch2_hangzhou_post", func() -> void:
				_sync_city_journey_banner()
			)
		elif stop_id == "ch2_ancient_altar":
			if is_ten_ch_after:
				_open_story_theatre("story_ch2_altar_post")
			else:
				Chapter1NgPlus.record_clear(ch1_after.three_day_summary(), c_fl_after, legacy_path)
				if not bool(c_fl_after.get("journey_completed", false)):
					_open_story_theatre("story_journey_epilogue", func() -> void: _open_ending_gallery(false, "banter"))


func _apply_companion_pick(comp_id: String, from_campaign: bool) -> void:
	var free_p := not (from_campaign and _session != null)
	var st := _snapshot() if not free_p else {}
	var flgs: Dictionary = Chapter1BuildSystem.get_sandbox_flags()
	if not free_p:
		var st_val: Variant = _session.get("state")
		if st_val is Dictionary and (st_val as Dictionary).get("flags") is Dictionary:
			flgs = (st_val as Dictionary)["flags"] as Dictionary
	var res := Chapter1BuildSystem.select_companion(flgs, st, comp_id, free_p)
	if bool(res.get("ok", false)) and not free_p and _store != null and _session != null and bool(_session.call("can_save")):
		_store.call("save_session", _session)
	_set_status(str(res.get("message", "")), not bool(res.get("ok", false)))


func _on_ch2_companion_selected(comp_id: String) -> void:
	_apply_companion_pick(comp_id, _ch2_from_campaign)
	if is_instance_valid(_ch2_overlay):
		var free_p := not (_ch2_from_campaign and _session != null)
		var st := _snapshot() if not free_p else {}
		var flgs: Dictionary = st.get("flags", {}) if not free_p else Chapter1BuildSystem.get_sandbox_flags()
		var prof := Chapter1BuildSystem.compute_combat_profile(st, free_p)
		_ch2_overlay.present(Chapter2Director.load_progress(), prof, free_p, _theme_resource, flgs, "", st)
	_raise_active_overlays()


func _open_tower_overlay(from_campaign: bool) -> void:
	_tower_from_campaign = from_campaign and _session != null
	if _tower_run.is_empty():
		_tower_run = SwordTowerDirector.new_run()
	if not is_instance_valid(_tower_overlay):
		var tv := SwordTowerOverlay.new()
		if _theme_resource != null:
			tv.theme = _theme_resource
		add_child(tv)
		_tower_overlay = tv
		tv.launch_floor_requested.connect(_launch_tower_floor)
		tv.boon_picked.connect(_on_tower_boon_picked)
		tv.oath_toggled.connect(_on_tower_oath_toggled)
		tv.companion_selected.connect(_on_tower_companion_selected)
		tv.reset_run_requested.connect(_on_tower_reset)
		tv.open_build_requested.connect(func() -> void: _open_build_overlay(not _tower_from_campaign))
		tv.closed.connect(_close_tower_overlay)
	_tower_overlay.show()
	_refresh_tower_overlay()
	_raise_active_overlays()
	_sync_music_suite()


func _close_tower_overlay() -> void:
	if is_instance_valid(_tower_overlay):
		_tower_overlay.queue_free()
		_tower_overlay = null
	if is_instance_valid(_ch2_overlay) and _ch2_overlay.visible:
		var free_p := not (_ch2_from_campaign and _session != null)
		var st := _snapshot() if not free_p else {}
		var flgs: Dictionary = st.get("flags", {}) if not free_p else Chapter1BuildSystem.get_sandbox_flags()
		var prof := Chapter1BuildSystem.compute_combat_profile(st, free_p)
		_ch2_overlay.present(Chapter2Director.load_progress(), prof, free_p, _theme_resource, flgs, "", st)
	elif is_instance_valid(_screen) and not is_instance_valid(_active_city_host):
		_screen.show()
	_raise_active_overlays()
	_sync_music_suite()


func _refresh_tower_overlay() -> void:
	if not is_instance_valid(_tower_overlay):
		return
	var free_p := not (_tower_from_campaign and _session != null)
	var st := _snapshot() if not free_p else {}
	var prof := Chapter1BuildSystem.compute_combat_profile(st, free_p)
	_tower_overlay.present(_tower_run, prof, Chapter1NgPlus.load_legacy(legacy_path), free_p, _theme_resource, st)


func _on_tower_companion_selected(comp_id: String) -> void:
	_apply_companion_pick(comp_id, _tower_from_campaign)
	_refresh_tower_overlay()
	_raise_active_overlays()


func _on_tower_boon_picked(boon_id: String) -> void:
	_tower_run = SwordTowerDirector.apply_boon_pick(_tower_run, boon_id)
	_refresh_tower_overlay()
	_raise_active_overlays()


func _on_tower_oath_toggled(oath_id: String) -> void:
	_tower_run = SwordTowerDirector.toggle_oath(_tower_run, oath_id)
	_refresh_tower_overlay()
	_raise_active_overlays()


func _on_tower_reset() -> void:
	_tower_run = SwordTowerDirector.new_run()
	_refresh_tower_overlay()
	_raise_active_overlays()
	_sync_music_suite()


func _launch_tower_floor(floor_num: int) -> void:
	if _formation != null:
		return
	var fnum := clampi(floor_num, 1, SwordTowerDirector.total_floor_count())
	_tower_run["floor"] = fnum
	var free_p := not (_tower_from_campaign and _session != null)
	var st := _snapshot() if not free_p else {}
	var board := SwordTowerDirector.make_floor_board(_tower_run, st, free_p)
	if board == null:
		_set_status("无法开启青城论剑塔第 %d 层战局。" % fnum, true)
		return
	_last_battle_launch = {"kind": "tower", "floor_num": fnum, "is_free": free_p}
	_human_duel_formal = not free_p
	var fdef := SwordTowerDirector.floor_def(fnum)
	var stage_id := str(fdef.get("stage_id", "courtyard"))
	var scenic_id := WuxiaScenicBattleStage.stage_id_for_battle(str(fdef.get("id", stage_id)))
	if not CityPackStreamer.is_stage_plate_ready(scenic_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, scenic_id, _theme_resource, func() -> void: _launch_tower_floor(floor_num))
		return
	var view := WoodenView.new()
	view.name = "SwordTowerBattle"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	_apply_scenic_stage_to_view(view, scenic_id)
	view.courtyard_hour = str(fdef.get("hour", WuxiaScenicBattleStage.catalog_entry(scenic_id).get("hour", "申时")))
	view.setup(board)
	view.closed.connect(_on_tower_battle_closed.bind(view, board, fnum))
	_formation = view
	if is_instance_valid(_tower_overlay):
		_tower_overlay.hide()
	if is_instance_valid(_ch2_overlay):
		_ch2_overlay.hide()
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	var battle_title := "论剑塔 · " + str(fdef.get("title", "试锋"))
	view.set_meta("battle_title_prefix", battle_title)
	view.set_meta("music_suite", SwordTowerDirector.music_suite_for_floor(fnum))
	if view._title_label != null:
		view._title_label.text = battle_title
	var weather := str(fdef.get("weather", "clear"))
	if weather != "clear":
		var stg := view._field as CourtyardHumanStage
		if stg != null and stg.has_method("set_courtyard_weather"):
			stg.call("set_courtyard_weather", weather)
	_sync_music_suite()


func _on_tower_battle_closed(view: WoodenView, board: WoodenSession.WoodenFormation, floor_num: int) -> void:
	if _formation != view:
		return
	var free_p := not (_tower_from_campaign and _session != null)
	var won := str(board.outcome) in ["胜", "victory"]
	_tower_run = SwordTowerDirector.record_floor_result(_tower_run, floor_num, won, board)
	if won:
		var has_oath := not (_tower_run.get("oaths", []) as Array).is_empty()
		Chapter1NgPlus.record_tower_progress(floor_num, floor_num >= SwordTowerDirector.FLOORS.size(), legacy_path, has_oath)
		var base_silver := float(SwordTowerDirector.floor_def(floor_num).get("silver", 80))
		var reward_silver := int(round(base_silver * SwordTowerDirector.silver_bonus_multiplier(_tower_run)))
		_reward_battle_win(free_p, reward_silver)
	if bool(_tower_run.get("completed", false)) or bool(_tower_run.get("defeated", false)):
		var st_h := _snapshot() if (not free_p and _session != null) else {}
		var prof_h := Chapter1BuildSystem.compute_combat_profile(st_h, free_p)
		SwordTowerDirector.record_hall_entry(_tower_run, prof_h)
	_close_formation()
	_refresh_tower_overlay()
	_render()
	_raise_active_overlays()
	_sync_music_suite()


func _open_puzzle_overlay() -> void:
	if is_instance_valid(_formation):
		return
	if not is_instance_valid(_puzzle_overlay):
		var ov := ShushanPuzzleOverlay.new()
		if _theme_resource != null:
			ov.theme = _theme_resource
		add_child(ov)
		_puzzle_overlay = ov
		ov.launch_puzzle_requested.connect(_launch_puzzle_battle)
		ov.closed.connect(_close_puzzle_overlay)
	_puzzle_overlay.show()
	_puzzle_overlay.present(ShushanPuzzleDirector.load_progress(), _theme_resource)
	_raise_active_overlays()
	_sync_music_suite()


func _close_puzzle_overlay() -> void:
	if is_instance_valid(_puzzle_overlay):
		_puzzle_overlay.queue_free()
		_puzzle_overlay = null
	if is_instance_valid(_screen) and not is_instance_valid(_ch2_overlay) and not is_instance_valid(_active_city_host):
		_screen.show()
	_raise_active_overlays()
	_sync_music_suite()


func _launch_puzzle_battle(puzzle_id: String) -> void:
	if is_instance_valid(_formation):
		return
	var pack := _current_pack() if _session != null else _featured_pack()
	if pack.is_empty():
		return
	var is_free := (_session == null)
	var st := _snapshot() if not is_free else {}
	var board := ShushanPuzzleDirector.make_puzzle_board(pack, puzzle_id, st, is_free)
	if board == null:
		_set_status("无法开启「蜀山残局谱」战局。", true)
		return
	var spec := ShushanPuzzleDirector.puzzle_by_id(puzzle_id)
	var scenic_id := str(spec.get("stage_id", WuxiaScenicBattleStage.stage_id_for_battle(puzzle_id)))
	if not CityPackStreamer.is_stage_plate_ready(scenic_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, scenic_id, _theme_resource, func() -> void: _launch_puzzle_battle(puzzle_id))
		return
	_last_battle_launch = {"kind": "puzzle", "puzzle_id": puzzle_id, "is_free": is_free}
	_human_duel_formal = not is_free
	var view := WoodenView.new()
	view.name = "ShushanPuzzleBattle"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	_apply_scenic_stage_to_view(view, scenic_id)
	view.courtyard_hour = str(spec.get("hour", WuxiaScenicBattleStage.catalog_entry(scenic_id).get("hour", "申时")))
	view.setup(board)
	view.closed.connect(_on_puzzle_battle_closed.bind(view, board, puzzle_id))
	_formation = view
	if is_instance_valid(_puzzle_overlay):
		_puzzle_overlay.hide()
	if is_instance_valid(_ch2_overlay):
		_ch2_overlay.hide()
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	var battle_title := "蜀山残局 · " + str(spec.get("title", "试锋"))
	view.set_meta("battle_title_prefix", battle_title)
	view.set_meta("music_suite", str(WuxiaScenicBattleStage.catalog_entry(scenic_id).get("music_suite", "sword_skirmish")))
	if view._title_label != null:
		view._title_label.text = battle_title
	_sync_music_suite()
	call_deferred("_auto_start_puzzle_manual_mode", view)


func _auto_start_puzzle_manual_mode(view: WoodenView) -> void:
	if not is_instance_valid(view) or _formation != view:
		return
	var ctrl := view.find_child("Hd2dManualTacticsController", true, false)
	if ctrl != null and ctrl.has_method("set_manual_mode"):
		ctrl.call("set_manual_mode", true)
	if view._start is Button and not bool(view._running):
		(view._start as Button).pressed.emit()


func _on_puzzle_battle_closed(view: WoodenView, board: WoodenSession.WoodenFormation, puzzle_id: String) -> void:
	if _formation != view:
		return
	var is_free := (_session == null)
	var won := str(board.outcome) in ["胜", "victory"]
	if won:
		var rec := ShushanPuzzleDirector.record_clear(puzzle_id, maxi(1, int(board.tick)))
		var spec := ShushanPuzzleDirector.puzzle_by_id(puzzle_id)
		var reward := int(spec.get("reward_silver", 80))
		if bool(rec.get("first_clear", false)):
			_reward_battle_win(is_free, reward)
			_set_status("★ 首破残局「%s」（%d 回合），获赏 %d 钱文！" % [str(spec.get("title", "")), int(rec.get("best_rounds", 1)), reward], false)
		else:
			_reward_battle_win(is_free, 25)
			_set_status("再破残局「%s」（最快 %d 回合）！" % [str(spec.get("title", "")), int(rec.get("best_rounds", 1))], false)
		if not is_free and _store != null and _session != null and bool(_session.call("can_save")):
			_store.call("save_session", _session)
	_close_formation()
	if not is_instance_valid(_puzzle_overlay):
		_open_puzzle_overlay()
	else:
		_puzzle_overlay.show()
		_puzzle_overlay.present(ShushanPuzzleDirector.load_progress(), _theme_resource)
	_render()
	_raise_active_overlays()
	_sync_music_suite()


func _open_daily_trial_overlay(last_share_text: String = "") -> void:
	if is_instance_valid(_formation):
		return
	if not is_instance_valid(_daily_trial_overlay):
		var ov := ShushanDailyTrialOverlay.new()
		if _theme_resource != null:
			ov.theme = _theme_resource
		add_child(ov)
		_daily_trial_overlay = ov
		ov.launch_daily_requested.connect(_launch_daily_trial_battle)
		ov.closed.connect(_close_daily_trial_overlay)
	var spec := ShushanDailyTrialDirector.daily_spec()
	var prog := ShushanDailyTrialDirector.load_progress()
	_daily_trial_overlay.show()
	_daily_trial_overlay.call("present", spec, prog, _theme_resource, last_share_text)
	_raise_active_overlays()
	_sync_music_suite()


func _close_daily_trial_overlay() -> void:
	if is_instance_valid(_daily_trial_overlay):
		_daily_trial_overlay.queue_free()
		_daily_trial_overlay = null
	if is_instance_valid(_screen) and not is_instance_valid(_ch2_overlay) and not is_instance_valid(_active_city_host):
		_screen.show()
	_raise_active_overlays()
	_sync_music_suite()


func _launch_daily_trial_battle(date_key: String = "") -> void:
	if is_instance_valid(_formation):
		return
	var dkey := date_key if not date_key.is_empty() else ShushanDailyTrialDirector.today_date_key()
	var pack := _current_pack() if _session != null else _featured_pack()
	if pack.is_empty():
		return
	var is_free := (_session == null)
	var st := _snapshot() if not is_free else {}
	var board := ShushanDailyTrialDirector.make_daily_board(pack, dkey, st, is_free)
	if board == null:
		_set_status("无法开启「每日蜀山试剑帖」战局。", true)
		return
	var spec := ShushanDailyTrialDirector.daily_spec(dkey)
	var scenic_id := str(spec.get("stage_id", "stage_pine_cliff"))
	if not CityPackStreamer.is_stage_plate_ready(scenic_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, scenic_id, _theme_resource, func() -> void: _launch_daily_trial_battle(dkey))
		return
	_last_battle_launch = {"kind": "daily_trial", "date_key": dkey, "is_free": is_free}
	_human_duel_formal = not is_free
	var view := WoodenView.new()
	view.name = "ShushanDailyTrialBattle"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	_apply_scenic_stage_to_view(view, scenic_id)
	view.courtyard_hour = str(spec.get("hour", "申时"))
	view.setup(board)
	view.closed.connect(_on_daily_trial_battle_closed.bind(view, board, dkey))
	_formation = view
	if is_instance_valid(_daily_trial_overlay):
		_daily_trial_overlay.hide()
	if is_instance_valid(_ch2_overlay):
		_ch2_overlay.hide()
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	var battle_title := "每日试剑 · " + str(spec.get("stage_name", "试锋"))
	view.set_meta("battle_title_prefix", battle_title)
	view.set_meta("scenic_stage_id", scenic_id)
	view.set_meta("music_suite", str(WuxiaScenicBattleStage.catalog_entry(scenic_id).get("music_suite", "sword_skirmish")))
	if view._title_label != null:
		view._title_label.text = battle_title
	_sync_music_suite()
	call_deferred("_auto_start_puzzle_manual_mode", view)


func _on_daily_trial_battle_closed(view: WoodenView, board: WoodenSession.WoodenFormation, date_key: String) -> void:
	if _formation != view:
		return
	var is_free := (_session == null)
	var has_outcome := not str(board.outcome).is_empty()
	var won := str(board.outcome) in ["胜", "victory"]
	var report_data := {}
	var m_ctrl := view.get_node_or_null("Hd2dManualTacticsController")
	if m_ctrl != null and m_ctrl.has_method("get_battle_report"):
		report_data = (m_ctrl.call("get_battle_report") as Dictionary).duplicate(true)
	var spec := ShushanDailyTrialDirector.daily_spec(date_key)
	var last_share := ""
	var msg_out := ""
	if has_outcome:
		var hero_ratio := 1.0
		if board.units.size() > 0:
			var hu: Dictionary = board.units[0] as Dictionary
			hero_ratio = float(hu.get("hp", 0)) / float(maxi(1, int(hu.get("max_hp", 40))))
		var eval_res := ShushanDailyTrialDirector.grade_and_score(spec, maxi(1, int(board.tick)), hero_ratio, report_data, won)
		last_share = str(eval_res.get("share_text", ""))
		var rec := ShushanDailyTrialDirector.record_attempt(date_key, eval_res)
		var reward := int(spec.get("reward_silver", 110))
		if won:
			if bool(rec.get("first_clear_today", false)):
				_reward_battle_win(is_free, reward)
				msg_out = "★ 今日试剑首胜「%s」· %d 分，获赏 %d 钱文！" % [str(eval_res.get("grade", "甲")), int(eval_res.get("score", 0)), reward]
			else:
				_reward_battle_win(is_free, 30)
				msg_out = "再战今日试剑「%s」· %d 分！" % [str(eval_res.get("grade", "甲")), int(eval_res.get("score", 0))]
			if not is_free and _store != null and _session != null and bool(_session.call("can_save")):
				_store.call("save_session", _session)
		else:
			msg_out = "今日试剑未胜（%d 分），调整招式与地利站位可再试刷新榜单！" % int(eval_res.get("score", 0))
		_set_status(msg_out, false)
	var settlement_seen := bool(view.get_meta("_settlement_seen_by_player", false))
	_close_formation()
	_open_daily_trial_overlay(last_share)
	_render()
	_raise_active_overlays()
	_sync_music_suite()
	if has_outcome and not settlement_seen:
		report_data["battle_title"] = "每日蜀山试剑帖 · " + date_key
		report_data["won"] = won
		report_data["reward_text"] = msg_out
		report_data["share_text"] = last_share
		report_data["rematch_daily_date"] = date_key
		_open_battle_report(report_data)


func _open_sandbox_arena_overlay(initial_cfg: Dictionary = {}) -> void:
	if is_instance_valid(_formation):
		return
	if not is_instance_valid(_sandbox_arena_overlay):
		var ov := ShushanSandboxArenaOverlay.new()
		if _theme_resource != null:
			ov.theme = _theme_resource
		add_child(ov)
		_sandbox_arena_overlay = ov
		ov.launch_sandbox_requested.connect(_launch_sandbox_arena_battle)
		ov.closed.connect(_close_sandbox_arena_overlay)
	var cfg := initial_cfg if not initial_cfg.is_empty() else ShushanSandboxArenaDirector.default_config()
	_sandbox_arena_overlay.show()
	_sandbox_arena_overlay.call("present", cfg, _theme_resource)
	_raise_active_overlays()
	_sync_music_suite()


func _close_sandbox_arena_overlay() -> void:
	if is_instance_valid(_sandbox_arena_overlay):
		_sandbox_arena_overlay.queue_free()
		_sandbox_arena_overlay = null
	if is_instance_valid(_century_park_stage) and not _century_park_stage.visible:
		_century_park_stage.show()
	if is_instance_valid(_screen) and not is_instance_valid(_ch2_overlay) and not is_instance_valid(_active_city_host) and not is_instance_valid(_century_park_stage):
		_screen.show()
	_raise_active_overlays()
	_sync_music_suite()


func _open_century_park() -> void:
	if _input_busy or _is_performing() or is_instance_valid(_formation):
		return
	if OS.has_feature("web") and not CityPackStreamer.is_sword_arts_ready():
		CityPackStreamer.ensure_sword_arts_pack_overlay(self, _theme_resource, func() -> void: _open_century_park())
		return
	if not is_instance_valid(_century_park_stage):
		var park := CenturyParkStage.new()
		park.name = "CenturyParkStage"
		if _theme_resource != null:
			park.theme = _theme_resource
		add_child(park)
		park.closed.connect(_close_century_park)
		park.battle_requested.connect(_launch_century_park_battle)
		park.open_sandbox_requested.connect(func() -> void: _open_sandbox_arena_overlay())
		park.open_dossier_requested.connect(func() -> void: _open_cast_dossier_overlay())
		park.heroine_story_requested.connect(func(hid: String, sid: String, eid: String) -> void:
			var is_free := (_view_mode != "game") or (_session == null)
			var st := {} if is_free else _snapshot()
			var use_sid := sid
			var use_eid := eid
			if use_eid.is_empty():
				var hp := StrollEncounters.heroine_progress(hid, st, is_free)
				var nxt := hp.get("next_enc", {}) as Dictionary
				use_sid = str(nxt.get("scene_id", use_sid))
				use_eid = str(nxt.get("id", use_eid))
			_open_stroll_encounter(hid, is_free, use_sid, use_eid)
		)
		park.villain_story_requested.connect(func(vid: String, sid: String, eid: String) -> void:
			var is_free := (_view_mode != "game") or (_session == null)
			var st := {} if is_free else _snapshot()
			var use_sid := sid
			var use_eid := eid
			if use_eid.is_empty():
				var vp := StrollEncounters.villain_progress(vid, st, is_free)
				var nxt_v := vp.get("next_enc", {}) as Dictionary
				use_sid = str(nxt_v.get("scene_id", use_sid))
				use_eid = str(nxt_v.get("id", use_eid))
			_open_stroll_encounter(vid, is_free, use_sid, use_eid)
		)
		park.ensemble_story_requested.connect(func(ens_sid: String) -> void:
			if not ens_sid.is_empty():
				_open_story_theatre(ens_sid)
		)
		_century_park_stage = park
	if not _century_park_state.is_empty():
		_century_park_stage.restore_view_state(_century_park_state)
	_century_park_stage.show()
	if is_instance_valid(_screen):
		_screen.hide()
	_raise_active_overlays()
	_sync_music_suite()


func _close_century_park() -> void:
	if is_instance_valid(_century_park_stage):
		_century_park_state = _century_park_stage.export_view_state()
		_century_park_stage.queue_free()
		_century_park_stage = null
	if is_instance_valid(_screen):
		_screen.show()
	_raise_active_overlays()
	_sync_music_suite()
	if not _song_map_return_landmark.is_empty():
		var ret_park := _song_map_return_landmark
		_song_map_return_landmark = ""
		call_deferred("_open_song_grand_map_overlay", ret_park)


func _launch_century_park_battle(duel_cfg: Dictionary) -> void:
	if is_instance_valid(_formation):
		return
	var pack := _current_pack() if _session != null else _featured_pack()
	if pack.is_empty():
		return
	if is_instance_valid(_century_park_stage):
		_century_park_state = _century_park_stage.export_view_state()
	var is_free := (_session == null) or bool(duel_cfg.get("all_arts_practice", false))
	var st := _snapshot() if not is_free else {}
	var board := ShushanSandboxArenaDirector.make_custom_duel_board(pack, duel_cfg, st, is_free)
	if board == null:
		_set_status("无法开启世纪公园切磋战局。", true)
		return
	var scenic_id := str(duel_cfg.get("stage_id", "stage_pine_cliff"))
	if not CityPackStreamer.is_stage_plate_ready(scenic_id):
		var cfg_copy := duel_cfg.duplicate(true)
		CityPackStreamer.ensure_stage_plate_loaded(self, scenic_id, _theme_resource, func() -> void: _launch_century_park_battle(cfg_copy))
		return
	_last_battle_launch = {"kind": "century_park", "cfg": duel_cfg.duplicate(true), "is_free": is_free}
	_human_duel_formal = not is_free
	var view := WoodenView.new()
	view.name = "CenturyParkDuelBattle"
	view.set_meta("century_park_cd_mode", true)
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	_apply_scenic_stage_to_view(view, scenic_id)
	view.courtyard_hour = str(duel_cfg.get("hour", "申时"))
	view.setup(board)
	view.closed.connect(_on_century_park_battle_closed.bind(view, board, duel_cfg))
	_formation = view
	if is_instance_valid(_century_park_stage):
		_century_park_stage.hide()
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	if view.get("_field") != null and view._field.has_method("set_century_park_cd_mode"):
		view._field.call("set_century_park_cd_mode", true)
		var park_mood := str(duel_cfg.get("park_weather_mood", _century_park_state.get("weather_mood", "sunny")))
		if view._field.has_method("set_century_park_weather_mood"):
			view._field.call("set_century_park_weather_mood", park_mood)
	var battle_title := str(duel_cfg.get("title", "世纪公园切磋"))
	view.set_meta("battle_title_prefix", battle_title)
	view.set_meta("scenic_stage_id", scenic_id)
	view.set_meta("music_suite", str(WuxiaScenicBattleStage.catalog_entry(scenic_id).get("music_suite", "sword_skirmish")))
	if view._title_label != null:
		view._title_label.text = battle_title
	_sync_music_suite()
	call_deferred("_auto_start_puzzle_manual_mode", view)


func _on_century_park_battle_closed(view: WoodenView, board: WoodenSession.WoodenFormation, duel_cfg: Dictionary) -> void:
	if _formation != view:
		return
	var has_outcome := not str(board.outcome).is_empty()
	var won := str(board.outcome) in ["胜", "victory"]
	var target_name := str(duel_cfg.get("target_name", "对手"))
	_close_formation()
	_open_century_park()
	if has_outcome and is_instance_valid(_century_park_stage):
		var msg := "★ 世纪公园切磋「%s」胜出！" % target_name if won else "切磋「%s」未分全胜，可换搭档或战场再战！" % target_name
		_century_park_stage.set_status_toast(msg)
	_sync_music_suite()


func _launch_sandbox_arena_battle(cfg: Dictionary) -> void:
	if is_instance_valid(_formation):
		return
	var clean_cfg := ShushanSandboxArenaDirector.sanitize_config(cfg)
	var pack := _current_pack() if _session != null else _featured_pack()
	if pack.is_empty():
		return
	var is_free := (_session == null)
	var st := _snapshot() if not is_free else {}
	var board := ShushanSandboxArenaDirector.make_sandbox_board(pack, clean_cfg, st, is_free)
	if board == null:
		_set_status("无法开启「自由演武沙盘」战局。", true)
		return
	var spec := ShushanSandboxArenaDirector.resolve_spec(clean_cfg)
	var scenic_id := str(spec.get("stage_id", "stage_pine_cliff"))
	if not CityPackStreamer.is_stage_plate_ready(scenic_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, scenic_id, _theme_resource, func() -> void: _launch_sandbox_arena_battle(clean_cfg))
		return
	_last_battle_launch = {"kind": "sandbox_arena", "cfg": clean_cfg.duplicate(true), "is_free": is_free}
	_human_duel_formal = not is_free
	var view := WoodenView.new()
	view.name = "ShushanSandboxArenaBattle"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	_apply_scenic_stage_to_view(view, scenic_id)
	view.courtyard_hour = str(spec.get("hour", "申时"))
	view.setup(board)
	view.closed.connect(_on_sandbox_arena_battle_closed.bind(view, board, clean_cfg))
	_formation = view
	if is_instance_valid(_century_park_stage) and _century_park_stage.visible:
		view.set_meta("_restore_century_park", true)
		_century_park_stage.hide()
	if is_instance_valid(_sandbox_arena_overlay):
		_sandbox_arena_overlay.hide()
	if is_instance_valid(_ch2_overlay):
		_ch2_overlay.hide()
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	var battle_title := "自由演武 · " + str(spec.get("stage_name", "试锋"))
	view.set_meta("battle_title_prefix", battle_title)
	view.set_meta("scenic_stage_id", scenic_id)
	view.set_meta("music_suite", str(WuxiaScenicBattleStage.catalog_entry(scenic_id).get("music_suite", "sword_skirmish")))
	if view._title_label != null:
		view._title_label.text = battle_title
	_sync_music_suite()
	call_deferred("_auto_start_puzzle_manual_mode", view)


func _on_sandbox_arena_battle_closed(view: WoodenView, board: WoodenSession.WoodenFormation, cfg: Dictionary) -> void:
	if _formation != view:
		return
	var has_outcome := not str(board.outcome).is_empty()
	var won := str(board.outcome) in ["胜", "victory"]
	var report_data := {}
	var m_ctrl := view.get_node_or_null("Hd2dManualTacticsController")
	if m_ctrl != null and m_ctrl.has_method("get_battle_report"):
		report_data = (m_ctrl.call("get_battle_report") as Dictionary).duplicate(true)
	var spec := ShushanSandboxArenaDirector.resolve_spec(cfg)
	var msg_out := ""
	if has_outcome:
		if won:
			var newly_sb := ShushanAchievementsDirector.record_sandbox_squad_win(str(cfg.get("squad_id", "")))
			var sb_extra := "" if newly_sb.is_empty() else (" · 解锁功业【%s】" % "、".join(newly_sb))
			msg_out = "★ 自由演武沙盘「%s」胜出！%s" % [str(spec.get("stage_name", "演武")), sb_extra]
		else:
			msg_out = "自由演武沙盘未胜，可换阵型或词条再战。"
		_set_status(msg_out, false)
	var settlement_seen := bool(view.get_meta("_settlement_seen_by_player", false))
	var restore_park := bool(view.get_meta("_restore_century_park", false))
	_close_formation()
	if restore_park and is_instance_valid(_century_park_stage):
		_century_park_stage.show()
	_open_sandbox_arena_overlay(cfg)
	_render()
	_raise_active_overlays()
	_sync_music_suite()
	if has_outcome and not settlement_seen:
		report_data["battle_title"] = "自由演武 · %s · %s" % [str(spec.get("stage_name", "")), str(spec.get("squad_title", ""))]
		report_data["won"] = won
		report_data["reward_text"] = msg_out
		report_data["rematch_sandbox_cfg"] = cfg.duplicate(true)
		_open_battle_report(report_data)


func _open_settings_overlay() -> void:
	if is_instance_valid(_settings_overlay):
		_close_settings_overlay()
		return
	_close_system_menu_if_open()
	var ov := WuxiaSettingsOverlay.new()
	if _theme_resource != null:
		ov.theme = _theme_resource
	add_child(ov)
	_settings_overlay = ov
	ov.open_settings(_theme_resource)
	ov.settings_changed.connect(_on_settings_changed)
	ov.closed.connect(_close_settings_overlay)
	_raise_active_overlays()


func _close_settings_overlay() -> void:
	if is_instance_valid(_settings_overlay):
		_settings_overlay.queue_free()
		_settings_overlay = null
	_raise_active_overlays()


func _ensure_fps_hud_badge() -> void:
	if is_instance_valid(_fps_hud_badge):
		return
	var badge := PanelContainer.new()
	badge.name = "LiveFpsHudBadge"
	badge.visible = false
	badge.z_index = 96
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.anchor_left = 0.0
	badge.anchor_right = 0.0
	badge.anchor_top = 1.0
	badge.anchor_bottom = 1.0
	badge.grow_horizontal = Control.GROW_DIRECTION_END
	badge.grow_vertical = Control.GROW_DIRECTION_BEGIN
	badge.offset_left = 12
	badge.offset_right = 0
	badge.offset_top = 0
	badge.offset_bottom = -8
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.13, 0.12, 0.78)
	style.border_color = Color(0.77, 0.59, 0.27, 0.62)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	badge.add_theme_stylebox_override("panel", style)
	var lbl := Label.new()
	lbl.name = "LiveFpsHudLabel"
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", Color("#e8f0ea"))
	lbl.text = "60 FPS · 16.7ms · 全效高配(12采样)"
	badge.add_child(lbl)
	add_child(badge)
	_fps_hud_badge = badge
	_fps_hud_label = lbl
	var tmr := Timer.new()
	tmr.name = "FpsHudRefreshTimer"
	tmr.wait_time = 0.25
	tmr.autostart = true
	tmr.timeout.connect(_refresh_fps_hud_badge)
	add_child(tmr)


func _sync_fps_hud_badge_layout() -> void:
	if not is_instance_valid(_fps_hud_badge):
		return
	var hz_map_open := is_instance_valid(_active_city_host) and _active_city_host.visible and _active_city_id == "hangzhou" and not is_instance_valid(_formation)
	var left_x := 12
	if hz_map_open:
		var out_btn := _active_city_host.find_child("HangzhouMapOutskirts", true, false) as Control
		if out_btn != null and out_btn.is_visible_in_tree() and out_btn.size.x > 0.0:
			left_x = maxi(348, int(ceil(out_btn.get_global_rect().end.x)) + 14)
		else:
			left_x = 372
	_fps_hud_badge.offset_left = left_x


func _refresh_fps_hud_badge() -> void:
	_sync_fps_hud_badge_layout()
	if not is_instance_valid(_fps_hud_badge) or not _fps_hud_badge.visible or not is_instance_valid(_fps_hud_label):
		return
	var fps_i := maxi(1, roundi(Engine.get_frames_per_second()))
	var ms_f := 1000.0 / float(fps_i)
	var gfx := WuxiaSettingsStore.graphics_profile()
	_fps_hud_label.text = "%d FPS · %.1fms · %s(%d采样)" % [fps_i, ms_f, str(gfx.get("label", "全效高配")), int(gfx.get("shadow_taps", 12))]


func _sync_graphics_settings(st: Dictionary) -> void:
	var gfx := WuxiaSettingsStore.graphics_profile(str(st.get("graphics_quality", "high")))
	var taps := clampi(int(gfx.get("shadow_taps", 12)), 4, 12)
	Hd2dStandeeFighter.global_shadow_taps = taps
	RoamSilhouetteShadow.global_shadow_taps = taps
	ChengduActor.global_shadow_taps = taps
	if is_instance_valid(_fps_hud_badge):
		_fps_hud_badge.visible = bool(st.get("show_fps", false))
		_refresh_fps_hud_badge()
		_raise_active_overlays()
	_apply_compact_landscape_scale()
	if is_instance_valid(_formation):
		var field_ctl := _formation.get("_field") as Control
		if field_ctl != null and field_ctl.has_method("_fit"):
			field_ctl.call("_fit")
		var gfx_btn := _formation.find_child("BattleGfxTierButton", true, false) as Button
		if gfx_btn != null:
			gfx_btn.text = "画质：%s（%d采样）" % [str(gfx.get("label", "全效高配")), taps]
		var fps_btn := _formation.find_child("BattleFpsToggleButton", true, false) as Button
		if fps_btn != null:
			fps_btn.text = "帧率浮标：%s [F3]" % ("开" if bool(st.get("show_fps", false)) else "关")


func _on_settings_changed(st: Dictionary) -> void:
	if _music_director != null and _music_director.has_method("apply_volume_linear"):
		_music_director.apply_volume_linear(float(st.get("music_volume", 0.85)))
	if _ambient_soundscape != null and _ambient_soundscape.has_method("apply_volume_linear"):
		_ambient_soundscape.apply_volume_linear(float(st.get("ambient_volume", 0.75)))
	WuxiaVoiceStreamer.refresh_volume_on(self)
	if is_instance_valid(_story_theatre_overlay):
		WuxiaVoiceStreamer.refresh_volume_on(_story_theatre_overlay)
	if is_instance_valid(_stroll_overlay) and _stroll_overlay.has_method("_refresh_current_ui"):
		_stroll_overlay.call("_refresh_current_ui")
	if is_instance_valid(_xiake_stage):
		var wl := _xiake_stage.get("_weather_layer") as Node
		if wl != null and wl.has_method("configure"):
			var gfx := WuxiaSettingsStore.graphics_profile(str(st.get("graphics_quality", "high")))
			wl.call("configure", str(wl.get("season_mode")), float(gfx.get("particle_scale", 1.0)), true)
	if is_instance_valid(_formation):
		var field_ctl := _formation.get("_field") as Control
		if field_ctl != null:
			var hud := field_ctl.get_node_or_null("WuxiaBattleHud")
			if hud != null and hud.has_method("_apply_responsive_hud"):
				hud.call("_apply_responsive_hud")
		var m_ctrl := _formation.find_child("Hd2dManualTacticsController", true, false)
		if m_ctrl != null and m_ctrl.has_method("set_battle_speed"):
			m_ctrl.call("set_battle_speed", float(st.get("default_speed", 0.5)))
	_sync_graphics_settings(st)


func _open_achievements_overlay() -> void:
	if is_instance_valid(_achievements_overlay):
		_close_achievements_overlay()
		return
	_close_system_menu_if_open()
	var cur_st := _snapshot() if _session != null else {}
	Chapter1NgPlus.sync_legacy_from_progress(cur_st, legacy_path)
	var ov := ShushanAchievementsOverlay.new()
	if _theme_resource != null:
		ov.theme = _theme_resource
	add_child(ov)
	_achievements_overlay = ov
	ov.present(cur_st, _session == null, _theme_resource, ShushanAchievementsDirector.SAVE_PATH, legacy_path)
	ov.title_equipped.connect(func(tlbl: String) -> void:
		if tlbl.is_empty():
			_set_status("已卸下功业碑称号。", false)
		else:
			_set_status("★ 已佩戴功业碑称号「%s」，已展示于封面与战棋名片！" % tlbl, false)
		if is_instance_valid(_formation):
			var field_ctl := _formation.get("_field") as Control
			if field_ctl != null:
				var hud := field_ctl.get_node_or_null("WuxiaBattleHud")
				if hud != null and hud.has_method("refresh"):
					hud.call("refresh")
		_render()
	)
	ov.ngplus_start_requested.connect(_start_ng_plus_journey)
	ov.secret_trial_requested.connect(_start_ng_plus_secret_trial)
	ov.closed.connect(_close_achievements_overlay)
	_raise_active_overlays()


func _start_ng_plus_secret_trial() -> void:
	_close_achievements_overlay()
	_open_story_theatre("story_ngplus_secret_epilogue", func() -> void:
		_open_shushan_spar_battle("spar_ngplus_sword_saint", _session == null)
	)


func _start_ng_plus_journey() -> void:
	var cur_st := _snapshot() if _session != null else {}
	Chapter1NgPlus.sync_legacy_from_progress(cur_st, legacy_path)
	_close_achievements_overlay()
	_pending_ngplus_journey = true
	_perform_launch(0, "prologue_slice")


func _close_achievements_overlay() -> void:
	if is_instance_valid(_achievements_overlay):
		_achievements_overlay.queue_free()
		_achievements_overlay = null
	_raise_active_overlays()


func _open_chapter3_overlay() -> void:
	if is_instance_valid(_ch3_overlay):
		_close_chapter3_overlay()
		return
	var ov := Chapter3AssemblyOverlay.new()
	if _theme_resource != null:
		ov.theme = _theme_resource
	add_child(ov)
	_ch3_overlay = ov
	ov.present(Chapter3AssemblyDirector.load_progress(), _session == null, _theme_resource, _snapshot() if _session != null else {})
	ov.launch_round_requested.connect(_launch_ch3_battle)
	ov.open_drama_requested.connect(func(scene_id: String, auto_stop: String) -> void:
		_open_story_theatre(scene_id, func() -> void:
			if not auto_stop.is_empty():
				_launch_ch3_battle(auto_stop, true)
		)
	)
	ov.open_build_requested.connect(func() -> void: _open_build_overlay(_session == null))
	ov.open_ending_gallery_requested.connect(func() -> void:
		_close_chapter3_overlay()
		_open_ending_gallery(_session == null, "endings")
	)
	ov.open_cast_dossier_requested.connect(func() -> void:
		_close_chapter3_overlay()
		_open_cast_dossier_overlay("")
	)
	ov.closed.connect(_close_chapter3_overlay)
	_raise_active_overlays()
	_sync_music_suite()


func _close_chapter3_overlay() -> void:
	if is_instance_valid(_ch3_overlay):
		_ch3_overlay.queue_free()
		_ch3_overlay = null
	if is_instance_valid(_ch2_overlay) and _ch2_overlay.visible:
		var free_p := not (_ch2_from_campaign and _session != null)
		var st := _snapshot() if not free_p else {}
		var flgs: Dictionary = st.get("flags", {}) if not free_p else Chapter1BuildSystem.get_sandbox_flags()
		var prof := Chapter1BuildSystem.compute_combat_profile(st, free_p)
		_ch2_overlay.present(Chapter2Director.load_progress(), prof, free_p, _theme_resource, flgs, "", st)
	elif is_instance_valid(_screen) and not is_instance_valid(_active_city_host):
		_screen.show()
	_raise_active_overlays()
	_sync_music_suite()


func _launch_ch3_battle(stop_id: String, use_rec_comp := true) -> void:
	if is_instance_valid(_formation):
		return
	var pack := _current_pack() if _session != null else _featured_pack()
	if pack.is_empty():
		return
	var is_free := (_session == null)
	var st := _snapshot() if not is_free else {}
	var board := Chapter3AssemblyDirector.make_ch3_board(pack, stop_id, st, is_free, use_rec_comp)
	if board == null:
		_set_status("无法开启第三章「中原武林大会」战局。", true)
		return
	var spec := Chapter3AssemblyDirector.find_stop(stop_id)
	var scenic_id := str(spec.get("stage_id", WuxiaScenicBattleStage.stage_id_for_battle(stop_id)))
	if not CityPackStreamer.is_stage_plate_ready(scenic_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, scenic_id, _theme_resource, func() -> void: _launch_ch3_battle(stop_id, use_rec_comp))
		return
	_last_battle_launch = {"kind": "ch3", "stop_id": stop_id, "use_rec_comp": use_rec_comp, "is_free": is_free}
	_human_duel_formal = not is_free
	var view := WoodenView.new()
	view.name = "Chapter3AssemblyBattle"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	_apply_scenic_stage_to_view(view, scenic_id)
	view.courtyard_hour = str(spec.get("hour", WuxiaScenicBattleStage.catalog_entry(scenic_id).get("hour", "申时")))
	if stop_id == "ch3_north_pass_finale":
		view.set_meta("wentian_trial", true)
		view.set_meta("sanctum_trial_kind", "north_pass")
	view.setup(board)
	view.closed.connect(_on_ch3_battle_closed.bind(view, board, stop_id))
	_formation = view
	if is_instance_valid(_ch3_overlay):
		_ch3_overlay.hide()
	if is_instance_valid(_ch2_overlay):
		_ch2_overlay.hide()
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	var battle_title := "中原大会 · " + str(spec.get("title", "论剑"))
	if stop_id == "ch3_north_pass_finale" and board.has_meta("north_pass_route"):
		var np_r := str(board.get_meta("north_pass_route"))
		if np_r == "iron":
			battle_title = "雁门北关 · 孤锋独剑镇关（岔路甲）"
		elif np_r == "opera":
			battle_title = "雁门北关 · 双面奇袭敌营（岔路乙）"
	view.set_meta("battle_title_prefix", battle_title)
	var ch3_suite := "north_pass_anthem" if stop_id == "ch3_north_pass_finale" else str(WuxiaScenicBattleStage.catalog_entry(scenic_id).get("music_suite", "cangyuan_altar_duel"))
	view.set_meta("music_suite", ch3_suite)
	if view._title_label != null:
		view._title_label.text = battle_title
	_sync_music_suite()


func _on_ch3_battle_closed(view: WoodenView, board: WoodenSession.WoodenFormation, stop_id: String) -> void:
	if _formation != view:
		return
	var is_free := (_session == null)
	var won := str(board.outcome) in ["胜", "victory"]
	if won:
		var rec := Chapter3AssemblyDirector.record_round_win(stop_id)
		var spec := Chapter3AssemblyDirector.find_stop(stop_id)
		var mult := float(WuxiaSettingsStore.difficulty_meta().get("silver_mult", 1.0))
		var base_rew := int(spec.get("reward_silver", 160)) if bool(rec.get("first_win", false)) else 50
		var reward := maxi(10, int(round(float(base_rew) * mult)))
		_reward_battle_win(is_free, reward)
		var cnt := Chapter3AssemblyDirector.cleared_count(rec.get("progress", {}) as Dictionary)
		if bool(rec.get("first_win", false)):
			_set_status("★ 大破「%s」，获赏 %d 钱文并得称号「%s」（大会进度 %d / 3）！" % [
				str(spec.get("title", "")), reward, str(spec.get("title_award", "剑侠")), cnt,
			], false)
		else:
			_set_status("再胜「%s」，获赏 %d 钱文！" % [str(spec.get("title", "")), reward], false)
		if not is_free and _session is Chapter1Session:
			var f_ch3: Dictionary = (_session as Chapter1Session).state.get("flags", {}) as Dictionary
			if stop_id == "ch3_north_pass_finale":
				f_ch3["ch3_north_pass_won"] = true
				f_ch3["ch8_north_pass_witnessed"] = true
				f_ch3["ngplus_villain_allies_unlocked"] = true
				(_session as Chapter1Session).record_north_pass_fact(view.wentian_review_fact())
		if stop_id == "ch3_north_pass_finale":
			var sb_ch3 := Chapter1BuildSystem.get_sandbox_flags() as Dictionary
			sb_ch3["ch3_north_pass_won"] = true
			sb_ch3["ngplus_villain_allies_unlocked"] = true
			Chapter1NgPlus.sync_legacy_from_progress(_snapshot() if _session != null else {}, legacy_path)
		if not is_free and _store != null and _session != null and bool(_session.call("can_save")):
			_store.call("save_session", _session)
	_close_formation()
	var is_journey_np := (not is_free) and (_session is Chapter1Session) and (_session as Chapter1Session).is_journey_mode() and stop_id == "ch3_north_pass_finale"
	if is_journey_np:
		if is_instance_valid(_screen):
			_screen.show()
	elif not is_instance_valid(_ch3_overlay):
		_open_chapter3_overlay()
	else:
		_ch3_overlay.show()
		_ch3_overlay.present(Chapter3AssemblyDirector.load_progress(), is_free, _theme_resource, _snapshot() if _session != null else {})
	_render()
	_raise_active_overlays()
	_sync_music_suite()
	if won and stop_id == "ch3_north_pass_finale":
		var ch0_done := _session != null and (_session.state.get("flags", {}) is Dictionary) and bool((_session.state["flags"] as Dictionary).get("ch0_completed", false))
		if is_journey_np and _session is Chapter1Session:
			var ch1_np := _session as Chapter1Session
			Chapter1NgPlus.record_clear(ch1_np.three_day_summary(), ch1_np.state.get("flags", {}) as Dictionary, legacy_path)
		_open_story_theatre("story_ch3_north_pass_post", func() -> void: _open_ending_gallery(is_free, "verdict" if ch0_done else "banter"))


func _on_battle_rematch_requested(open_build: bool) -> void:
	var spec_snap := _last_battle_launch.duplicate(true)
	# Unsettled formal attempts must leave their session battle before opening
	# the loadout or redrawing. A retry creates a fresh board with the same save.
	var ch1 := _session as Chapter1Session
	if ch1 != null and not bool(spec_snap.get("is_free", true)):
		match str(spec_snap.get("kind", "")):
			"courtyard":
				ch1.cancel_courtyard_human()
			"wentian":
				ch1.cancel_wentian_boss()
	_close_formation()
	if spec_snap.is_empty():
		return
	if open_build:
		if is_instance_valid(_build_overlay):
			_close_build_overlay()
		_open_build_overlay(_session == null or bool(spec_snap.get("is_free", true)))
		if is_instance_valid(_build_overlay):
			_build_overlay.closed.connect(func() -> void:
				call_deferred("_relaunch_battle_from_spec", spec_snap)
			, CONNECT_ONE_SHOT)
	else:
		call_deferred("_relaunch_battle_from_spec", spec_snap)


func _relaunch_battle_from_spec(spec: Dictionary) -> void:
	var kind := str(spec.get("kind", ""))
	if kind in ["courtyard", "wentian"] and not bool(spec.get("is_free", true)):
		_run_action("begin_courtyard_human_duel" if kind == "courtyard" else "begin_wentian_boss_trial")
		return
	match kind:
		"ch3":
			_launch_ch3_battle(str(spec.get("stop_id", "ch3_round1_blade_sect")), bool(spec.get("use_rec_comp", true)))
		"ch2":
			_launch_ch2_battle(str(spec.get("stop_id", "")), str(spec.get("boon_id", "")))
		"tower":
			_launch_tower_floor(int(spec.get("floor_num", 1)))
		"puzzle":
			_launch_puzzle_battle(str(spec.get("puzzle_id", "")))
		"daily_trial":
			_launch_daily_trial_battle(str(spec.get("date_key", "")))
		"sandbox_arena":
			_launch_sandbox_arena_battle(spec.get("cfg", {}) as Dictionary)
		"century_park":
			_launch_century_park_battle(spec.get("cfg", {}) as Dictionary)
		"spar":
			_open_shushan_spar_battle(str(spec.get("spar_id", "spar_pine_cliff")), bool(spec.get("is_free", true)))
		"city":
			_open_city_battle_trial(str(spec.get("city_id", "chengdu")))
		"scenic":
			open_scenic_battle_stage(str(spec.get("stage_id", "")))
		"wentian":
			var pack_w := _featured_pack()
			if not pack_w.is_empty():
				var h_w := Chapter1Session.new()
				var b_w := h_w.make_wentian_boss_practice(pack_w)
				if b_w != null:
					_open_wentian_boss_view(b_w, false)
		"courtyard":
			var pack_c := _featured_pack()
			if not pack_c.is_empty():
				var h_c := Chapter1Session.new()
				var b_c := h_c.make_courtyard_human_practice(pack_c)
				if b_c != null:
					_open_courtyard_human_view(b_c, false, false)


func _sync_responsive_sizes() -> void:
	super._sync_responsive_sizes()
	var vp := get_viewport_rect().size
	if is_instance_valid(_screen):
		var vitals := _screen.find_child("HeaderVitalsBox", true, false) as Control
		if vitals != null:
			vitals.visible = vp.x >= 1120.0
		var lib_sub := _screen.find_child("LibraryHeaderSubtitle", true, false) as Control
		if lib_sub != null:
			lib_sub.visible = vp.x >= 980.0
		var info_sc := _screen.find_child("InformationScroll", true, false) as Control
		if info_sc != null:
			info_sc.custom_minimum_size.x = 278.0 if vp.x >= 1260.0 else (228.0 if vp.x >= 1024.0 else 182.0)


func _restart_from_summary() -> void:
	_close_three_day_summary()
	_summary_auto_shown_run = ""
	if _session != null:
		_session.call("start_new")
		_saved_revision = 0
		_set_status("已重开蜀山三日首章。", false)
		_render()


func _start_ng_plus_from_summary() -> void:
	var ch1 := _session as Chapter1Session
	if ch1 != null:
		Chapter1NgPlus.record_clear(ch1.three_day_summary(), _snapshot().get("flags", {}) as Dictionary, legacy_path)
	_close_three_day_summary()
	_summary_auto_shown_run = ""
	if _session != null:
		_session.call("start_new")
		var res := Chapter1NgPlus.apply_to_new_run(_session, legacy_path)
		_saved_revision = 0
		var st_arr: Array = res.get("styles", []) as Array
		var extra := ("、跨派武学「%s」" % " / ".join(st_arr)) if not st_arr.is_empty() else ""
		_set_status("已传承开启第 %d 周目！继承钱文 +%d 文%s。" % [maxi(2, int(res.get("clears", 1)) + 1), int(res.get("silver", 0)), extra], false)
		_render()


func _request_full_journey_start() -> void:
	if _input_busy or _is_performing():
		return
	if _session != null and _session_has_progress():
		_confirmation = {
			"index": 0,
			"mode": "journey",
			"message": "开启《蜀道侠客行 · 七章速通》（蜀山拜师→成都→杭州七章全流程），会替换当前运行中的进度。是否确认？"
		}
		_selected_index = 0
		_set_status("请先确认如何处理当前进度。")
		_render()
		return
	_perform_launch(0, "journey")


func _request_prologue_slice_start() -> void:
	if _input_busy or _is_performing():
		return
	if _session != null and _session_has_progress():
		_confirmation = {
			"index": 0,
			"mode": "prologue_slice",
			"message": "开启《蜀道侠客行 · 十章主线》（第零章溪畔夜雨起程），会替换当前运行中的进度。是否确认？"
		}
		_selected_index = 0
		_set_status("请先确认如何处理当前进度。")
		_render()
		return
	_perform_launch(0, "prologue_slice")


func _request_playable_slice_start() -> void:
	if _input_busy or _is_performing():
		return
	if _session != null and _session_has_progress():
		_confirmation = {
			"index": 0,
			"mode": "slice",
			"message": "开启《蜀道侠客行》四幕完整可玩切片，会替换当前运行中的进度。是否确认？"
		}
		_selected_index = 0
		_set_status("请先确认如何处理当前进度。")
		_render()
		return
	_perform_launch(0, "slice")


func _enter_shushan_world(initial_popover: String) -> void:
	if _input_busy or _is_performing():
		return
	if _session == null or not _session_has_progress():
		super._perform_launch(0, "new")
		var ch1 := _session as Chapter1Session
		if ch1 != null:
			ch1.enable_slice_mode()
	if _session is Chapter1Session:
		var st_sw: Dictionary = (_session as Chapter1Session).state
		if st_sw.get("flags") is Dictionary:
			(st_sw["flags"] as Dictionary)["slow_roam_mode"] = true
	_view_mode = "game"
	_xiake_open_popover = initial_popover
	_xiake_show_stats_scroll = false
	_set_status("已直达蜀山自由慢养世界：八大支线、江湖传书与双城已就绪！", false)
	_render()


func _open_tea_walk_direct() -> void:
	if _input_busy or _is_performing():
		return
	super._perform_launch(0, "new")
	if _session == null:
		return
	var ch1 := _session as Chapter1Session
	if ch1 != null:
		ch1.enable_slice_mode()
	_session.call("select_action", "open_tea_commission")
	_session.call("choose", "accept_tea")
	if str(_snapshot().get("phase", "")) == "event":
		_session.call("continue_event")
	if str(_snapshot().get("phase", "")) == "result":
		_session.call("acknowledge_result")
	_selected_object_id = ""
	_tea_walk_positions.clear()
	_tea_walk_cams.clear()
	_tea_walk_journal_open = false
	_view_mode = "game"
	_set_status("已直达《两盏茶》漫游重制：点击地面行走，靠近或点击名牌查看。", false)
	_render()


func _request_year_cultivation_start() -> void:
	if _input_busy or _is_performing():
		return
	if _session != null and _session_has_progress():
		_confirmation = {
			"index": 0,
			"mode": "year",
			"message": "开启《蜀山一年养成》（四季十二月完整剧情），会替换当前运行中的进度。是否确认？"
		}
		_selected_index = 0
		_set_status("请先确认如何处理当前进度。")
		_render()
		return
	_perform_launch(0, "year")


func _request_month_cultivation_start() -> void:
	if _input_busy or _is_performing():
		return
	if _session != null and _session_has_progress():
		_confirmation = {
			"index": 0,
			"mode": "month",
			"message": "开启《蜀山一月养成》（上·中·下旬九旬回），会替换当前运行中的进度。是否确认？"
		}
		_selected_index = 0
		_set_status("请先确认如何处理当前进度。")
		_render()
		return
	_perform_launch(0, "month")


func _perform_launch(index: int, mode: String) -> void:
	if not _restoring_save_snapshot and mode in ["new", "year", "month", "journey", "slice", "prologue_slice"]:
		Chapter1SaveOverlay.reset_dual_city_progress()
	if mode == "prologue_slice":
		var force_ngp_p := _pending_ngplus_journey
		_pending_ngplus_journey = false
		if force_ngp_p:
			Chapter1NgPlus.sync_legacy_from_progress(_snapshot() if _session != null else {}, legacy_path)
		super._perform_launch(index, "new")
		var ch1_p := _session as Chapter1Session
		if ch1_p != null:
			ch1_p.enable_journey_mode()
			if ch1_p.state.get("flags") is Dictionary:
				(ch1_p.state["flags"] as Dictionary)["campaign_ten_chapter"] = true
			ch1_p.reset_narrative_ledgers()
			if force_ngp_p:
				Chapter1NgPlus.apply_to_new_run(ch1_p, legacy_path, true)
			if _store != null and bool(ch1_p.call("can_save")):
				_store.call("save_session", ch1_p)
			_set_status("已开启《蜀道侠客行 · 十章完整主线》（第零章溪畔夜雨起程）！", false)
			_render()
			_play_ink_transition("秋雨茶寮 · 初入江湖")
			_open_story_theatre("story_ch0_teahouse_open")
		return
	if mode == "journey":
		var force_ngp := _pending_ngplus_journey
		_pending_ngplus_journey = false
		if force_ngp:
			Chapter1NgPlus.sync_legacy_from_progress(_snapshot() if _session != null else {}, legacy_path)
		super._perform_launch(index, "new")
		var ch1_j := _session as Chapter1Session
		if ch1_j != null:
			ch1_j.enable_journey_mode()
			var leg_j := Chapter1NgPlus.apply_to_new_run(ch1_j, legacy_path, force_ngp)
			if _store != null and bool(ch1_j.call("can_save")):
				_store.call("save_session", ch1_j)
			if bool(leg_j.get("applied", false)):
				var parts_j: Array[String] = []
				var sil_j := int(leg_j.get("silver", 0))
				if sil_j > 0:
					parts_j.append("钱文 +%d 文" % sil_j)
				var insc_j: Array = leg_j.get("inscriptions", []) as Array
				if not insc_j.is_empty():
					parts_j.append("剑印 %s" % "、".join(insc_j))
				var oath_j: Array = leg_j.get("oaths", []) as Array
				if not oath_j.is_empty():
					parts_j.append("同门觉醒 %s" % "、".join(oath_j))
				var st_j: Array = leg_j.get("styles", []) as Array
				if not st_j.is_empty():
					parts_j.append("绝学 %s" % "、".join(st_j))
				if bool(leg_j.get("wentian", false)):
					parts_j.append("问天旧剑")
				_set_status("★ 剑心传承开启二周目江湖！（%s）" % (" · ".join(parts_j) if not parts_j.is_empty() else "传承已就绪"), false)
			else:
				_set_status("已开启《蜀道侠客行 · 七章速通》！先完成蜀山山门拜师立志。", false)
			_render()
			_play_ink_transition("初入蜀山 · 新启江湖")
			_open_story_theatre("story_shushan_initiation")
		return
	if mode == "slice":
		super._perform_launch(index, "new")
		var ch1 := _session as Chapter1Session
		if ch1 != null:
			ch1.enable_slice_mode()
			_set_status("已开启《蜀道侠客行》完整可玩切片！请按左侧四幕指引体验山居习剑与立体战棋。", false)
			_render()
		return
	if mode == "month" or mode == "year":
		var is_year := (mode == "year")
		super._perform_launch(index, "new")
		var ch1_m := _session as Chapter1Session
		if ch1_m != null:
			if is_year:
				ch1_m.enable_year_mode()
			else:
				ch1_m.enable_month_mode()
			var master_pref := bool(Chapter1NgPlus.load_legacy(legacy_path).get("master_mode_pref", false))
			var leg_res := Chapter1NgPlus.apply_month_legacy(ch1_m, master_pref, legacy_path)
			if _store != null and bool(ch1_m.call("can_save")):
				_store.call("save_session", ch1_m)
			var msg_m := ("已开启《蜀山一年养成 · 四季十二月》！正月立春开山，历春夏秋冬十二月终赴问天古坛。" if is_year else "已开启《蜀山一月养成》！霜秋上旬初：可习武练功、游历五景与赴约小比。")
			if bool(leg_res.get("applied", false)):
				var st_names: Array = leg_res.get("styles", []) as Array
				var st_note := (" · 继承剑路「%s」" % "、".join(st_names)) if not st_names.is_empty() else ""
				msg_m = "★ 剑心传承开启第 %d 局%s！起步钱文 +%d 文 · 感悟 +1%s%s。" % [
					int(leg_res.get("month_clears", 1)) + 1,
					("一年养成" if is_year else "一月养成"),
					int(leg_res.get("silver", 0)),
					st_note,
					(" · 【宗师试剑已开启】" if bool(leg_res.get("master_mode", false)) else ""),
				]
			elif bool(leg_res.get("master_mode", false)):
				msg_m = "★ 已开启《%s · 宗师试剑》！强敌攻防提升，胜出赏银 +50%%。" % ("蜀山一年养成" if is_year else "蜀山一月养成")
			_set_status(msg_m, false)
			_reset_martial_snapshot()
			_render()
			var pend := XiakeMonthDirector.pending_milestone_event(ch1_m.state)
			if not pend.is_empty():
				_open_month_event(str(pend["id"]))
		return
	var previous_session := _session
	super._perform_launch(index, mode)
	_reset_martial_snapshot()
	if mode == "continue" and _session != previous_session:
		_resume_wentian_journey()


## The mountain remains the cultivation session's scene. Only the campaign flag
## restores the city host, so an explicit trip back to the mountain stays there.
func _resume_wentian_journey(enter_city := false) -> void:
	var ch1 := _session as Chapter1Session
	if ch1 == null or not ch1.is_journey_mode() or _view_mode != "game" or ch1.state.get("phase") != "ready":
		return
	if is_instance_valid(_story_theatre_overlay) or is_instance_valid(_formation) or is_instance_valid(_active_city_host):
		return
	var flags: Dictionary = ch1.state.flags
	var pending := Chapter1FullJourneyDirector.pending_departure_scene(flags)
	if not pending.is_empty():
		var status := Chapter1FullJourneyDirector.compute_status(ch1.state)
		if status.next_action_id in ["_story_depart_shushan", "_journey_enter_chengdu"]:
			_open_story_theatre(pending, _resume_wentian_journey)
	elif bool(flags.get("journey_chengdu_arrived", false)) and (enter_city or bool(flags.get("journey_in_chengdu", false))):
		_open_city_host("chengdu", true)


func _open_story_theatre(scene_id: String, on_done_cb: Callable = Callable()) -> void:
	_close_story_theatre()
	_close_system_menu_if_open()
	_xiake_open_popover = ""
	var st_flags: Dictionary = {}
	if _view_mode == "game" and _session != null:
		var snap := _snapshot()
		st_flags = (snap.get("flags", {}) as Dictionary).duplicate()
	if not _pending_westlake_backdrop.is_empty():
		st_flags["_westlake_backdrop_override"] = _pending_westlake_backdrop
	if not _pending_bashu_backdrop.is_empty():
		st_flags["_bashu_backdrop_override"] = _pending_bashu_backdrop
	if scene_id == "story_ch2_mentor_review" and _session is Chapter1Session:
		st_flags["_mentor_fact"] = (_session as Chapter1Session).courtyard_review_fact()
	if scene_id in ["story_depart_shushan", "story_ch3_m3_flashback"] and _session is Chapter1Session:
		st_flags["_wentian_fact"] = (_session as Chapter1Session).wentian_review_fact()
	if scene_id in ["story_ch2_chengdu_post", "story_ch4_m4_post_trial"] and _session is Chapter1Session:
		st_flags["_chengdu_arena_fact"] = (_session as Chapter1Session).chengdu_arena_review_fact()
	if scene_id in ["story_ch2_hangzhou_post", "story_ch5_m5_post_duel"] and _session is Chapter1Session:
		st_flags["_hangzhou_pavilion_fact"] = (_session as Chapter1Session).hangzhou_pavilion_review_fact()
	if scene_id in ["story_ch2_altar_post", "story_ch6_c5_l5_confession", "story_ch6_l5_rain_firepit", "story_journey_epilogue"] and _session is Chapter1Session:
		st_flags["_cangxuan_altar_fact"] = (_session as Chapter1Session).cangxuan_altar_review_fact()
	if scene_id in ["story_tianheng_summit_post"] and _session is Chapter1Session:
		st_flags["_tianheng_summit_fact"] = (_session as Chapter1Session).tianheng_summit_review_fact()
	if scene_id in ["story_ch3_north_pass_post", "story_ch8_m8_north_pass_post", "story_ch8_m10_dark_iron_post", "story_ch8_m10_dark_opera_post"] and _session is Chapter1Session:
		st_flags["_north_pass_fact"] = (_session as Chapter1Session).north_pass_review_fact()
	var peek_sc := Chapter1FullJourneyDirector.get_story_scene(scene_id, st_flags)
	var peek_plate_sid := CityPackStreamer.stage_id_for_plate_path(str(peek_sc.get("backdrop", "")))
	if not peek_plate_sid.is_empty() and not CityPackStreamer.is_stage_plate_ready(peek_plate_sid):
		CityPackStreamer.ensure_stage_plate_loaded(self, peek_plate_sid, _theme_resource, func() -> void: _open_story_theatre(scene_id, on_done_cb))
		return
	_pending_westlake_backdrop = ""
	_pending_bashu_backdrop = ""
	var ov := Chapter1StoryTheatreOverlay.new()
	if _theme_resource != null:
		ov.theme = _theme_resource
	add_child(ov)
	_story_theatre_overlay = ov
	ov.scene_completed.connect(func(sid: String, cidx: int) -> void:
		# An old button may still emit in the frame before queue_free().
		if _story_theatre_overlay == ov:
			_on_story_theatre_completed(sid, cidx, on_done_cb)
	, CONNECT_ONE_SHOT)
	ov.early_ending_reached.connect(func(eid: String, flag_name: String, title_txt: String) -> void:
		Chapter1NgPlus.record_early_ending(eid, title_txt, legacy_path)
		var ch1_ee := _session as Chapter1Session
		if ch1_ee != null and ch1_ee.state.get("flags") is Dictionary and not flag_name.is_empty():
			var fl_ee: Dictionary = ch1_ee.state["flags"] as Dictionary
			if fl_ee.has(flag_name):
				fl_ee[flag_name] = true
			if ch1_ee.chronicle_ledger != null:
				ch1_ee.chronicle_ledger.call("record", "ev_" + eid, 0, "分岔", "曾在抉择中触及「%s」后回溯本心。" % title_txt, {"ending_id": eid})
			ch1_ee.save_narrative_sidecar()
	)
	ov.closed.connect(func() -> void:
		if _story_theatre_overlay == ov:
			_close_story_theatre()
	)
	var ch1_ctx := _session as Chapter1Session
	if ch1_ctx != null and ch1_ctx.persona_state != null:
		var p_ev_st: Dictionary = ch1_ctx.persona_state.call("evaluate") as Dictionary
		st_flags["_persona_axes"] = (p_ev_st.get("axes", {}) as Dictionary).duplicate(true)
	ov.open_scene(scene_id, _theme_resource, st_flags)
	_raise_active_overlays()
	_sync_music_suite()
	_play_ink_transition(str(peek_sc.get("title", "演剧入卷")))


func _close_story_theatre() -> void:
	if is_instance_valid(_story_theatre_overlay):
		_story_theatre_overlay.queue_free()
		_story_theatre_overlay = null
	_sync_music_suite()


func _open_home_guide(tab_idx: int = 0) -> void:
	_close_home_guide()
	_close_system_menu_if_open()
	var ov := Chapter1HomeGuideOverlay.new()
	if _theme_resource != null:
		ov.theme = _theme_resource
	add_child(ov)
	_home_guide_overlay = ov
	ov.closed.connect(_close_home_guide)
	ov.launch_requested.connect(func(mode_id: String) -> void:
		_close_home_guide()
		if mode_id == "journey":
			_request_full_journey_start()
		elif mode_id == "prologue_slice":
			_request_prologue_slice_start()
		elif mode_id == "month":
			_request_month_cultivation_start()
		elif mode_id == "chengdu":
			_open_city_host("chengdu", false)
		elif mode_id == "hangzhou":
			_open_city_host("hangzhou", false)
	)
	ov.open_guide(tab_idx, _theme_resource)
	_raise_active_overlays()


func _close_home_guide() -> void:
	if is_instance_valid(_home_guide_overlay):
		if _home_guide_overlay.get_parent() != null:
			_home_guide_overlay.get_parent().remove_child(_home_guide_overlay)
		_home_guide_overlay.queue_free()
		_home_guide_overlay = null


func _on_story_theatre_completed(scene_id: String, choice_idx: int, on_done_cb: Callable) -> void:
	_close_story_theatre()
	_viewed_theatre_ids[scene_id] = true
	for act_hz: Dictionary in WestLakeTenViewsDirector.HANGZHOU_MAIN_ACTS:
		if str(act_hz.get("story_scene_id", "")) == scene_id or str(act_hz.get("post_story_id", "")) == scene_id:
			WestLakeTenViewsDirector.record_main_act_story(str(act_hz.get("id", "")))
	for sq_hz: Dictionary in WestLakeTenViewsDirector.HANGZHOU_SIDE_QUESTS:
		if str(sq_hz.get("story_id", "")) == scene_id:
			WestLakeTenViewsDirector.record_side_done(str(sq_hz.get("id", "")))
	for act_cd: Dictionary in ChengduBashuViewsDirector.CHENGDU_MAIN_ACTS:
		if str(act_cd.get("story_scene_id", "")) == scene_id or str(act_cd.get("post_story_id", "")) == scene_id:
			ChengduBashuViewsDirector.record_main_act_story(str(act_cd.get("id", "")))
	for sq_cd: Dictionary in ChengduBashuViewsDirector.CHENGDU_SIDE_QUESTS:
		if str(sq_cd.get("story_id", "")) == scene_id:
			ChengduBashuViewsDirector.record_side_done(str(sq_cd.get("id", "")))
	var ch1 := _session as Chapter1Session
	var next_action := ""
	if ch1 != null and _view_mode == "game":
		var res := Chapter1FullJourneyDirector.apply_story_choice(scene_id, choice_idx, ch1.state, ch1.persona_state, ch1.chronicle_ledger)
		if not bool(res.get("ok", false)):
			_set_status(str(res.get("message", "")), true)
			_render()
			return
		ch1.save_narrative_sidecar()
		next_action = str(res.get("next_action", ""))
		if _store != null and bool(ch1.call("can_save")):
			_store.call("save_session", ch1)
		_set_status(str(res.get("message", "")), not bool(res.get("ok", false)))
	_render()
	_sync_city_journey_banner()
	_sync_hangzhou_quest_ui()
	_sync_chengdu_quest_ui()
	if next_action == "ch0_teahouse_skirmish":
		_launch_ch0_teahouse_skirmish()
	elif next_action == "ch2_workshop_skirmish":
		_launch_ch2_workshop_skirmish(on_done_cb)
	elif next_action.begins_with("story_"):
		_open_story_theatre(next_action, on_done_cb)
	elif on_done_cb.is_valid():
		on_done_cb.call()


func _launch_ch0_teahouse_skirmish() -> void:
	if is_instance_valid(_formation):
		_close_formation()
	var pack := _current_pack() if _session != null else _featured_pack()
	if pack.is_empty():
		return
	var st := _snapshot() if _session != null else {}
	var board := Ch0TeahouseSkirmishDirector.make_ch0_board(pack, st)
	_last_battle_launch = {"kind": "ch0_skirmish", "is_free": false}
	_human_duel_formal = true
	var view := WoodenView.new()
	view.name = "Ch0TeahouseSkirmish"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	_apply_scenic_stage_to_view(view, "stage_tingyu_rain")
	view.courtyard_hour = "戌时"
	view.setup(board)
	view.closed.connect(_on_ch0_teahouse_skirmish_closed.bind(view, board))
	_formation = view
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	view.set_meta("battle_title_prefix", "第零章 · 溪畔夜雨茶寮")
	view.set_meta("music_suite", "sword_skirmish")
	if view._title_label != null:
		view._title_label.text = "第零章 · 溪畔夜雨茶寮（初试护身）"
	_sync_music_suite()
	call_deferred("_auto_start_puzzle_manual_mode", view)


func _on_ch0_teahouse_skirmish_closed(view: WoodenView, _board: WoodenSession.WoodenFormation) -> void:
	if _formation != view:
		return
	_close_formation()
	var ch1 := _session as Chapter1Session
	if ch1 != null:
		if ch1.state.get("flags") is Dictionary:
			(ch1.state["flags"] as Dictionary)["ch0_skirmish_done"] = true
		if ch1.chronicle_ledger != null:
			ch1.chronicle_ledger.call("record", "ev_ch0_skirmish_won", 0, "战阵", "夜雨茶寮牵制差役三息，迎得沈听岚乌木剑鞘横格解围。", {})
		ch1.save_narrative_sidecar()
		if _store != null and bool(ch1.call("can_save")):
			_store.call("save_session", ch1)
	_render()
	_open_story_theatre("story_ch0_oath_and_dawn")


func _launch_ch2_workshop_skirmish(on_done_cb: Callable = Callable()) -> void:
	if is_instance_valid(_formation):
		_close_formation()
	var pack := _current_pack() if _session != null else _featured_pack()
	if pack.is_empty():
		return
	var st := _snapshot() if _session != null else {}
	var board := Ch0TeahouseSkirmishDirector.make_ch2_workshop_board(pack, st)
	_last_battle_launch = {"kind": "ch2_workshop_skirmish", "is_free": false}
	_human_duel_formal = true
	var view := WoodenView.new()
	view.name = "Ch2WorkshopSkirmish"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	_apply_scenic_stage_to_view(view, "stage_market_street")
	view.courtyard_hour = "戌时"
	view.setup(board)
	view.closed.connect(_on_ch2_workshop_skirmish_closed.bind(view, board, on_done_cb))
	_formation = view
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	view.set_meta("battle_title_prefix", "第二章 · 青石封坊护匣")
	view.set_meta("music_suite", "sword_skirmish")
	if view._title_label != null:
		view._title_label.text = "第二章 · 青石封坊护匣（亮剑退敌）"
	_sync_music_suite()
	call_deferred("_auto_start_puzzle_manual_mode", view)


func _on_ch2_workshop_skirmish_closed(view: WoodenView, board: WoodenSession.WoodenFormation, on_done_cb: Callable) -> void:
	if _formation != view:
		return
	_close_formation()
	var ch1 := _session as Chapter1Session
	var won := str(board.outcome) in ["胜", "victory"]
	if ch1 != null:
		ch1.state.flags["courtyard_workshop_duel_pending"] = false
		if won:
			if ch1.state.get("flags") is Dictionary:
				(ch1.state["flags"] as Dictionary)["ch2_workshop_duel_won"] = true
			if ch1.state.get("stats") is Dictionary:
				var sts: Dictionary = ch1.state["stats"] as Dictionary
				sts["silver"] = int(sts.get("silver", 0)) + 35
				sts["mood"] = clampi(int(sts.get("mood", 50)) + 6, 0, 100)
			if ch1.chronicle_ledger != null:
				ch1.chronicle_ledger.call("record", "ev_ch2_workshop_duel_won", 2, "封坊退敌", "夜探青石封坊当街拔剑击退青城外院暗探，护回周师傅半筐老梨木凿。", {})
			_set_status("护住周师傅半筐老梨木凿！钱文 +35 · 心境 +6", false)
		else:
			_set_status("暗探纠缠后撤离，你妥善安顿老梨木凿迎着月色上山。", true)
		ch1.save_narrative_sidecar()
		if _store != null and bool(ch1.call("can_save")):
			_store.call("save_session", ch1)
	_render()
	_open_story_theatre("story_ch2_l2_slow_half_inch", on_done_cb)


## Phones held sideways (~390 CSS px tall): shrink the design frame from 1440x900 to 720 tall and
## widen it to the screen aspect, so text and hit areas render ~25% larger with no black side bars.
const COMPACT_LANDSCAPE_SIZE := Vector2i(1280, 720)
const DESKTOP_DESIGN_SIZE := Vector2i(1440, 900)
var compact_landscape_active := false


func _install_compact_landscape_scale() -> void:
	var win := get_window()
	if win == null:
		return
	if not win.size_changed.is_connected(_apply_compact_landscape_scale):
		win.size_changed.connect(_apply_compact_landscape_scale)
	_apply_compact_landscape_scale()


static func wants_compact_landscape(css_size: Vector2) -> bool:
	return css_size.y > 1.0 and css_size.y < 560.0 and css_size.x > css_size.y * 1.25


func _apply_compact_landscape_scale() -> void:
	var win := get_window()
	if win == null or win.content_scale_mode == Window.CONTENT_SCALE_MODE_DISABLED:
		return
	var pr := maxf(1.0, DisplayServer.screen_get_scale()) if OS.has_feature("web") else 1.0
	var css := Vector2(win.size) / pr
	var compact := wants_compact_landscape(css)
	# Size the 720-tall frame to the screen's own aspect (KEEP never letterboxes then);
	# runtime EXPAND switches were observed to keep the old 16:9 attach rect on Web.
	var fs_prof := WuxiaSettingsStore.font_scale_profile()
	var desk_h := clampi(int(fs_prof.get("desktop_design_h", 900)), 760, 1080)
	var desk_w := int(round(float(desk_h) * 1.6))
	var desk_size := Vector2i(desk_w, desk_h)
	var want_size := desk_size
	if compact:
		var aspect_w := int(round(float(COMPACT_LANDSCAPE_SIZE.y) * css.x / maxf(css.y, 1.0)))
		want_size = Vector2i(maxi(COMPACT_LANDSCAPE_SIZE.x, aspect_w), COMPACT_LANDSCAPE_SIZE.y)
	elif css.y >= 560.0 and css.x > css.y * 1.62:
		var wide_w := clampi(int(round(float(desk_h) * css.x / maxf(css.y, 1.0))), desk_w, int(round(float(desk_h) * 1.96)))
		want_size = Vector2i(wide_w, desk_h)
	var want_aspect := Window.CONTENT_SCALE_ASPECT_KEEP
	if win.content_scale_size != want_size:
		win.content_scale_size = want_size
	if win.content_scale_aspect != want_aspect:
		win.content_scale_aspect = want_aspect
	compact_landscape_active = compact


func _sync_city_journey_banner() -> void:
	if not is_instance_valid(_active_city_host) or not _city_from_campaign:
		return
	var ch1 := _session as Chapter1Session
	if ch1 == null or not ch1.is_journey_mode():
		return
	if not _active_city_host.has_method("set_journey_banner"):
		return
	var jst := Chapter1FullJourneyDirector.compute_status(_snapshot())
	var key := "chengdu_banner" if _active_city_id == "chengdu" else "hangzhou_banner"
	_active_city_host.call("set_journey_banner", jst.get(key, {}))


func _on_journey_advance(action_id: String) -> void:
	if _input_busy or _is_performing():
		return
	var ch1 := _session as Chapter1Session
	if ch1 == null:
		return
	if action_id.begins_with("_journey_scenic_story:"):
		var target_stg := action_id.trim_prefix("_journey_scenic_story:")
		open_scenic_stage_story_and_battle(target_stg)
		return
	var cur_fl: Dictionary = ch1.state.get("flags", {}) as Dictionary
	var is_ten_ch := bool(cur_fl.get("ch0_completed", false)) or bool(cur_fl.get("campaign_ten_chapter", false))
	match action_id:
		"_story_ch0_resume":
			_open_story_theatre("story_ch0_teahouse_open")
		"_story_shushan_initiation":
			_open_story_theatre("story_shushan_initiation")
		"_journey_courtyard_battle":
			if str(ch1.state.get("phase", "")) == "result":
				ch1.call("acknowledge_result")
			ch1.state["scene"] = "back_mountain"
			if ch1.state.get("stats") is Dictionary:
				(ch1.state["stats"] as Dictionary)["energy"] = maxi(20, int((ch1.state["stats"] as Dictionary).get("energy", 0)))
			_run_action("begin_courtyard_human_duel")
		"_story_mentor_review":
			_open_story_theatre("story_ch2_mentor_review")
		"_story_workshop":
			_open_story_theatre("story_ch2_q_ferry_workshop")
		"_story_workshop_duel":
			_launch_ch2_workshop_skirmish()
		"_story_slow_half_inch":
			_open_story_theatre("story_ch2_l2_slow_half_inch")
		"_story_ch2_after_courtyard":
			_open_story_theatre("story_shushan_after_courtyard")
		"_journey_wentian_battle":
			if str(ch1.state.get("phase", "")) == "result":
				ch1.call("acknowledge_result")
			ch1.state["scene"] = "back_mountain"
			if ch1.state.get("stats") is Dictionary:
				(ch1.state["stats"] as Dictionary)["energy"] = maxi(20, int((ch1.state["stats"] as Dictionary).get("energy", 0)))
			_run_action("begin_wentian_boss_trial")
		"_story_depart_shushan", "_journey_enter_chengdu":
			if is_instance_valid(_active_city_host) and _active_city_id != "chengdu":
				_close_city_host(_active_city_id, _active_city_host.call("exploration_summary"))
			_resume_wentian_journey(true)
		"_journey_enter_hangzhou":
			if is_instance_valid(_active_city_host) and _active_city_id != "hangzhou":
				_close_city_host(_active_city_id, _active_city_host.call("exploration_summary"))
			var hz_arrived := bool((ch1.state.get("flags", {}) as Dictionary).get("journey_hangzhou_arrived", false))
			if not hz_arrived:
				_open_story_theatre("story_arrive_hangzhou", func() -> void: _open_city_host("hangzhou", true))
			else:
				_open_city_host("hangzhou", true)
		"_journey_city_battle_chengdu":
			_city_from_campaign = true
			_open_city_battle_trial("chengdu")
		"_journey_city_battle_hangzhou":
			_city_from_campaign = true
			_open_city_battle_trial("hangzhou")
		"_journey_ch2_chengdu":
			var pending_cd := Chapter1FullJourneyDirector.pending_chengdu_pre_duel_scene(cur_fl)
			var start_cd_duel := func() -> void:
				var fl_now: Dictionary = ch1.state.get("flags", {}) as Dictionary
				var post_pending := Chapter1FullJourneyDirector.pending_chengdu_pre_duel_scene(fl_now)
				if is_ten_ch and post_pending == "story_ch4_q_xiaotang_clinic":
					_sync_city_journey_banner()
					_render()
					return
				_ch2_from_campaign = true
				var boon_cd := Chapter1FullJourneyDirector.active_chengdu_boon_from_flags(fl_now)
				_launch_ch2_battle("ch2_chengdu_arena", boon_cd)
			if not pending_cd.is_empty():
				_open_story_theatre(pending_cd, start_cd_duel)
			else:
				start_cd_duel.call()
		"_story_ch4_post_trial":
			_open_story_theatre("story_ch2_chengdu_post", func() -> void: _sync_city_journey_banner())
		"_journey_ch2_hangzhou":
			var pending_hz := Chapter1FullJourneyDirector.pending_hangzhou_pre_duel_scene(cur_fl)
			var start_hz_duel := func() -> void:
				var fl_hz: Dictionary = ch1.state.get("flags", {}) as Dictionary
				var post_pending_hz := Chapter1FullJourneyDirector.pending_hangzhou_pre_duel_scene(fl_hz)
				if is_ten_ch and post_pending_hz == "story_ch5_m5_fire_and_c4":
					_sync_city_journey_banner()
					_render()
					return
				_ch2_from_campaign = true
				var boon_hz := Chapter1FullJourneyDirector.active_hangzhou_boon_from_flags(fl_hz)
				_launch_ch2_battle("ch2_hangzhou_pavilion", boon_hz)
			if not pending_hz.is_empty():
				_open_story_theatre(pending_hz, start_hz_duel)
			else:
				start_hz_duel.call()
		"_story_ch5_post_duel":
			_open_story_theatre("story_ch2_hangzhou_post", func() -> void: _sync_city_journey_banner())
		"_journey_finale_battle":
			if is_instance_valid(_active_city_host):
				_close_city_host(_active_city_id, _active_city_host.call("exploration_summary"))
			var pre_altar_sid := "story_ch2_altar_pre" if is_ten_ch else "story_before_finale"
			_open_story_theatre(pre_altar_sid, func() -> void:
				_ch2_from_campaign = true
				_launch_ch2_battle("ch2_ancient_altar", "")
			)
		"_story_ch6_post_altar":
			_open_story_theatre("story_ch2_altar_post")
		"_journey_ch7_summit":
			if is_instance_valid(_active_city_host):
				_close_city_host(_active_city_id, _active_city_host.call("exploration_summary"))
			var start_ch7_summit := func() -> void:
				_open_story_theatre("story_tianheng_summit_pre", func() -> void:
					_ch2_from_campaign = true
					_launch_ch2_battle("ch2_tianheng_summit", "balance")
				)
			if not bool(cur_fl.get("rm_three_eve_done", false)) and not bool(_viewed_theatre_ids.get("story_ch7_three_heroines_eve", false)):
				_open_story_theatre("story_ch7_three_heroines_eve", start_ch7_summit)
			else:
				start_ch7_summit.call()
		"_journey_ch7_resolution":
			_on_ch7_tianheng_summit_resolved(false)
		"_journey_ch8_north_pass":
			if is_instance_valid(_active_city_host):
				_close_city_host(_active_city_id, _active_city_host.call("exploration_summary"))
			_open_story_theatre("story_ch3_north_pass_pre", func() -> void:
				_launch_ch3_battle("ch3_north_pass_finale", true)
			)
		"_story_ch8_post_pass":
			_open_story_theatre("story_ch3_north_pass_post", func() -> void:
				_open_ending_gallery(false, "verdict")
			)
		"_story_ch9_epilogue":
			var ch9_sid := "story_ch9_m9_spring_trial_and_bell"
			if bool(cur_fl.get("rm_dark_iron", false)):
				ch9_sid = "story_ch9_m10_dark_iron_epilogue"
			elif bool(cur_fl.get("rm_dark_opera", false)):
				ch9_sid = "story_ch9_m10_dark_opera_epilogue"
			_open_story_theatre(ch9_sid, func() -> void:
				_open_ending_gallery(false, "verdict")
			)
		"_journey_open_verdict":
			_open_ending_gallery(false, "verdict")
		"_journey_open_ending":
			_open_ending_gallery(false, "banter")
		"_open_build":
			_open_build_overlay(false)
		_:
			var state := _snapshot()
			if str(state.get("phase", "")) == "ready":
				_run_action(action_id)


func _on_slice_quick_advance(action_id: String) -> void:
	if _input_busy or _is_performing() or _session == null:
		return
	if action_id == "_open_slice_finale":
		_open_slice_finale()
		return
	var state := _snapshot()
	if str(state.get("phase", "")) != "ready":
		return
	_run_action(action_id)


func _open_slice_finale() -> void:
	var ch1 := _session as Chapter1Session
	if ch1 == null or is_instance_valid(_slice_finale_overlay):
		return
	var prof := Chapter1BuildSystem.compute_combat_profile(_snapshot(), false)
	_slice_finale_overlay = Chapter1SliceDirector.build_finale_overlay(
		ch1.three_day_summary(),
		prof,
		_close_slice_finale,
		func() -> void:
			_close_slice_finale()
			_show_library()
	)
	if _theme_resource != null:
		_slice_finale_overlay.theme = _theme_resource
	add_child(_slice_finale_overlay)


func _close_slice_finale() -> void:
	if is_instance_valid(_slice_finale_overlay):
		_slice_finale_overlay.queue_free()
		_slice_finale_overlay = null


func _input(event: InputEvent) -> void:
	if _system_menu_open and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		var vp := get_viewport() if is_inside_tree() else null
		if vp != null and vp.is_inside_tree():
			vp.set_input_as_handled()
		_toggle_system_menu()
		return
	if is_instance_valid(_formation) and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		if _formation.get_node_or_null("Hd2dManualTacticsController") != null:
			return
	super._input(event)


func _build_stats_panel() -> PanelContainer:
	if _session == null or not _is_chapter_pack(_current_pack()):
		return super._build_stats_panel()
	var panel := _titled_panel("人物状态", "StatsPanel")
	var rows := VBoxContainer.new()
	rows.name = "HeluoStatsRows"
	rows.add_theme_constant_override("separation", 3)
	_panel_body(panel).add_child(rows)
	var st: Dictionary = _snapshot().get("stats", {})
	var vitals_pair := HBoxContainer.new()
	vitals_pair.add_theme_constant_override("separation", 8)
	for pair: Array in [["精力", "energy", Color("#5B9B91")], ["心情", "mood", Color("#D08A5A")]]:
		var vbox := _stat_bar_row(str(pair[0]), int(st.get(str(pair[1]), 0)), 100, pair[2], "%d" % int(st.get(str(pair[1]), 0)), "StatProgress_" + str(pair[1]), false)
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vitals_pair.add_child(vbox)
	rows.add_child(vitals_pair)
	for pair2: Array in [["修为", "cultivation", Color("#C98254")], ["理解", "understanding", Color("#8B79A2")], ["剑术", "sword", Color("#B5653F")]]:
		var v := int(st.get(str(pair2[1]), 0))
		rows.add_child(_stat_bar_row(str(pair2[0]), v, 100, pair2[2], "%d · %s" % [v, Chapter1BuildSystem.realm_label(v)], "StatProgress_" + str(pair2[1]), true))
	var silver_lbl := _make_label("钱文  %d 文" % int(st.get("silver", 0)), 16, Color("#8a6a24"), false, "SilverLabel")
	rows.add_child(silver_lbl)
	var aff_row := HBoxContainer.new()
	aff_row.name = "AffinityRow"
	aff_row.add_theme_constant_override("separation", 8)
	for ap: Array in [["听岚", "affinity_tinglan"], ["小棠", "affinity_xiaotang"], ["云舟", "affinity_yunzhou"]]:
		var av := int(st.get(str(ap[1]), 0))
		var hearts := "★" if av >= 60 else "·"
		var al := _make_label("%s%s%d" % [str(ap[0]), hearts, av], 14, Color("#a0423a") if av >= 60 else MUTED_INK, false, "Affinity_" + str(ap[1]))
		al.tooltip_text = "同门情义 · 达 60 可解锁双人合击" 
		aff_row.add_child(al)
	rows.add_child(aff_row)
	return panel


func _stat_bar_row(title: String, value: int, maximum: int, color: Color, value_text: String, bar_name: String, tiered: bool) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	var tr := HBoxContainer.new()
	box.add_child(tr)
	tr.add_child(_make_label(title, 16, INK, false))
	var vl := _make_label(value_text, 14, MUTED_INK, false)
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tr.add_child(vl)
	var bar := ProgressBar.new()
	bar.name = bar_name
	bar.custom_minimum_size.y = 8
	bar.max_value = maximum
	bar.value = clampi(value, 0, maximum)
	bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = PAPER_DEEP
	bg.set_corner_radius_all(5)
	var fg := StyleBoxFlat.new()
	fg.bg_color = color
	fg.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	box.add_child(bar)
	if tiered:
		var ticks := _TierTicks.new()
		ticks.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ticks.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_child(ticks)
	return box


class _TierTicks extends Control:
	func _draw() -> void:
		for t: float in [0.2, 0.5, 0.8]:
			var x := size.x * t
			draw_line(Vector2(x, 0), Vector2(x, size.y), Color(0.35, 0.28, 0.2, 0.55), 1.5)


## Post-render hooks for the 2D mountain cultivation screen (河洛化).
func _is_xiake_cultivation_active() -> bool:
	if _view_mode != "game" or _session == null or not _is_chapter_pack(_current_pack()):
		return false
	if _is_quest_active() or _town_scene():
		return false
	return str(_snapshot().get("scene", "")) in ["tingyu_corridor", "mountain_gate", "back_mountain"]


func _is_tea_walk_active() -> bool:
	if _view_mode != "game" or _session == null or not _is_chapter_pack(_current_pack()):
		return false
	if not _is_quest_active():
		return false
	return str(_snapshot().get("scene", "")) in ["tea.sword_terrace", "tea.old_courtyard"]


func _is_shanxia_town_active() -> bool:
	if _view_mode != "game" or _session == null or not _is_chapter_pack(_current_pack()):
		return false
	if _is_quest_active() or not _town_scene():
		return false
	return str(_snapshot().get("scene", "")) == "shanxia_town"


func _sync_xiake_walk_pos(scene_id: String, norm_pos: Vector2) -> void:
	_xiake_walk_positions[scene_id] = norm_pos


func _build_shanxia_town_view() -> Control:
	_left_column = null
	_right_column = null
	var state := _snapshot()
	var scene_info := _current_scene()
	var phase := str(state.get("phase", "ready"))
	var flags: Dictionary = state.get("flags", {}) as Dictionary
	var ch1 := _session as Chapter1Session

	var root := Control.new()
	root.name = "ShanxiaTownWalkStage"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.mouse_filter = Control.MOUSE_FILTER_PASS

	_scene_surface = Control.new()
	_scene_surface.name = "SceneSurface"
	_register_control(_scene_surface)
	_scene_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scene_surface.mouse_filter = Control.MOUSE_FILTER_PASS
	_scene_surface.clip_contents = true
	root.add_child(_scene_surface)
	_build_scene_surface(scene_info)

	var hud := Control.new()
	hud.name = "ShanxiaTownHUD"
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.z_as_relative = false
	hud.z_index = 1200
	hud.mouse_filter = Control.MOUSE_FILTER_PASS
	root.add_child(hud)

	# Top-left Song-paper Plaque with Ferry Old Case status
	var plaque := PanelContainer.new()
	plaque.name = "ShanxiaPlacePlaque"
	plaque.position = Vector2(20.0, 16.0)
	plaque.add_theme_stylebox_override("panel", _panel_style(Color(0.957, 0.925, 0.859, 0.95), Color("#8c6d46"), 8, 2, 10))
	hud.add_child(plaque)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 3)
	plaque.add_child(pv)
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 8)
	pv.add_child(prow)
	var ptag := PanelContainer.new()
	ptag.add_theme_stylebox_override("panel", _panel_style(Color("#255849"), Color("#c8933d"), 4, 1, 5))
	ptag.add_child(_make_label("山下行旅 · 漫游", 13, Color(0.97, 0.94, 0.88, 1.0), false))
	prow.add_child(ptag)
	prow.add_child(_make_label("山下镇 · 渡口旧案", 20, INK, false))

	var case_txt := "街口商铺与乡邻走动 · 可寻何守船打听渡口旧单"
	if bool(flags.get("ferry_case_resolved", false)):
		case_txt = "渡口旧单已查清结案 · 可继续闲步或沿石阶返山"
	elif bool(flags.get("ferry_case_missed", false)):
		case_txt = "已过午时封单 · 可逛铺子后沿石阶返山"
	elif bool(flags.get("ferry_case_opened", false)) and ch1 != null:
		var clues: Array[String] = []
		if not bool(flags.get("ferry_clue_receipt", false)): clues.append("看回执")
		if not bool(flags.get("ferry_clue_book", false)): clues.append("核笔迹")
		if not bool(flags.get("ferry_clue_herbs", false)): clues.append("验药材")
		case_txt = "渡口线索 %d/3 · 待查：%s" % [ch1.ferry_clues_count(), " / ".join(clues) if not clues.is_empty() else "回找何守船对证"]
	pv.add_child(_make_label(case_txt, 15, Color("#8a3529"), false))
	pv.add_child(_make_label("点石路漫步 · 走近商铺、乡邻或返山石阶互动", 13, MUTED_INK, false))

	# Top-right Utility Pills & Slide-over Journal Drawer
	var ubar := HBoxContainer.new()
	ubar.name = "ShanxiaTopRightBar"
	ubar.anchor_left = 1.0
	ubar.anchor_right = 1.0
	ubar.offset_left = -310.0
	ubar.offset_right = -20.0
	ubar.offset_top = 16.0
	ubar.offset_bottom = 54.0
	ubar.alignment = BoxContainer.ALIGNMENT_END
	ubar.add_theme_constant_override("separation", 8)
	hud.add_child(ubar)

	var drawer := PanelContainer.new()
	drawer.name = "ShanxiaJournalDrawer"
	drawer.anchor_left = 1.0
	drawer.anchor_right = 1.0
	drawer.offset_left = -368.0
	drawer.offset_right = -20.0
	drawer.offset_top = 62.0
	drawer.offset_bottom = 540.0
	drawer.visible = _shanxia_journal_open
	drawer.add_theme_stylebox_override("panel", _panel_style(Color(0.957, 0.925, 0.859, 0.96), Color("#8c6d46"), 8, 2, 10))
	hud.add_child(drawer)
	var d_scroll := ScrollContainer.new()
	d_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	drawer.add_child(d_scroll)
	var d_v := VBoxContainer.new()
	d_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d_v.add_theme_constant_override("separation", 8)
	d_scroll.add_child(d_v)
	d_v.add_child(_build_stats_panel())
	d_v.add_child(_build_town_help_panel())
	d_v.add_child(_build_journal_panel())

	var j_btn := _make_button("收起札记" if _shanxia_journal_open else "行止札记", "ShanxiaJournalToggleBtn", func() -> void:
		_shanxia_journal_open = not _shanxia_journal_open
		drawer.visible = _shanxia_journal_open
	, false)
	ubar.add_child(j_btn)
	var music_lbl := _music_director.music_button_label() if _music_director != null else "清音：开"
	ubar.add_child(_make_button(music_lbl, "ShanxiaMusicToggleBtn", _on_toggle_music, false))
	ubar.add_child(_make_button("系统", "ShanxiaSystemMenuBtn", _toggle_system_menu, false))

	# Event / Result Bottom Song Scroll when talking with town folk
	if phase == "event" or phase == "result":
		var dlg_card := PanelContainer.new()
		dlg_card.name = "ShanxiaDialogueScroll"
		dlg_card.anchor_left = 0.0
		dlg_card.anchor_right = 1.0
		dlg_card.anchor_top = 1.0
		dlg_card.anchor_bottom = 1.0
		dlg_card.offset_left = 40.0
		dlg_card.offset_right = -40.0
		dlg_card.offset_top = -256.0
		dlg_card.offset_bottom = -16.0
		dlg_card.add_theme_stylebox_override("panel", _panel_style(Color(0.957, 0.925, 0.859, 0.97), Color("#8c6d46"), 10, 2, 14))
		hud.add_child(dlg_card)
		var dlg_sc := ScrollContainer.new()
		dlg_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		dlg_card.add_child(dlg_sc)
		var dlg_v := VBoxContainer.new()
		dlg_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dlg_v.add_theme_constant_override("separation", 6)
		dlg_sc.add_child(dlg_v)
		if phase == "event":
			_build_event_content(dlg_v, state)
		else:
			_build_result_content(dlg_v, state)

	if not _confirmation.is_empty():
		var conf := _build_confirmation_panel("InlineConfirmation")
		conf.anchor_left = 0.5
		conf.anchor_right = 0.5
		conf.anchor_top = 0.5
		conf.anchor_bottom = 0.5
		conf.offset_left = -220.0
		conf.offset_right = 220.0
		conf.offset_top = -90.0
		conf.offset_bottom = 90.0
		hud.add_child(conf)
	return root


func _sync_tea_walk_actor(scene_id: String, world_pos: Vector2, cam_x: float) -> void:
	_tea_walk_positions[scene_id] = world_pos
	_tea_walk_cams[scene_id] = cam_x


func _on_tea_walk_inspect_closed() -> void:
	_selected_object_id = ""
	_status_text = ""


func _build_tea_walk_view() -> Control:
	if is_instance_valid(_tea_walk_stage):
		_tea_walk_journal_open = _tea_walk_stage.is_journal_open()
		var prev_scene := str(_tea_walk_stage.get("_scene_id"))
		if not prev_scene.is_empty():
			_tea_walk_positions[prev_scene] = _tea_walk_stage.get_actor_pos()
			_tea_walk_cams[prev_scene] = _tea_walk_stage.get_cam_x()
	_left_column = null
	_right_column = null
	_scene_surface = null
	var state := _snapshot()
	var scene_id := str(state.get("scene", "tea.sword_terrace"))
	var run_id := str(state.get("run_id", ""))
	var rev := int(state.get("revision", -1))
	var quest := _quest_view()
	var objects_arr := _available_objects()
	var sel_obj := _find_available_object(_selected_object_id)
	if not sel_obj.is_empty() and not _selected_object_description.is_empty():
		sel_obj["description"] = _selected_object_description

	var actions_arr: Array[Dictionary] = []
	var avail_raw: Variant = _session.call("available_actions")
	if avail_raw is Array:
		for raw_a: Variant in avail_raw as Array:
			if raw_a is Dictionary:
				actions_arr.append((raw_a as Dictionary).duplicate(true))

	var j_lines: Array[String] = []
	var journal_arr: Array = state.get("journal", []) as Array
	var j_start := maxi(0, journal_arr.size() - 8)
	for ji: int in range(journal_arr.size() - 1, j_start - 1, -1):
		j_lines.append(_journal_text(journal_arr[ji]))

	var music_on := true
	if _music_director != null:
		music_on = "开" in _music_director.music_button_label()

	_tea_walk_stage = TeaWalkStage.new()
	var payload: Dictionary = {
		"scene_id": scene_id,
		"quest": quest,
		"objects": objects_arr,
		"actions": actions_arr,
		"flags": state.get("flags", {}),
		"journal_lines": j_lines,
		"selected_object": sel_obj,
		"status_message": _status_text,
		"input_locked": _input_busy or _is_performing() or (_tea_ctrl != null and _tea_ctrl.is_reader_open()),
		"music_enabled": music_on,
		"journal_open": _tea_walk_journal_open,
	}
	if _tea_walk_positions.has(scene_id):
		payload["actor_pos"] = _tea_walk_positions[scene_id]
	if _tea_walk_cams.has(scene_id):
		payload["cam_x"] = _tea_walk_cams[scene_id]
	_tea_walk_stage.setup(payload)
	_tea_walk_stage.object_interacted.connect(func(oid: String) -> void: _inspect_quest_object(oid, run_id, rev))
	_tea_walk_stage.object_action_requested.connect(func(oid: String, aid: String) -> void: _execute_quest_object_action(oid, aid, run_id, rev))
	_tea_walk_stage.scene_action_requested.connect(func(aid: String) -> void: _run_quest_action(aid, run_id, rev))
	_tea_walk_stage.inspect_panel_closed.connect(_on_tea_walk_inspect_closed)
	_tea_walk_stage.toggle_system_menu_requested.connect(_toggle_system_menu)
	_tea_walk_stage.toggle_music_requested.connect(_on_toggle_music)
	_tea_walk_stage.actor_moved.connect(_sync_tea_walk_actor)
	return _tea_walk_stage


func _sync_xiake_ui_state(pop_id: String, stats_on: bool, slice_col: bool) -> void:
	_xiake_open_popover = pop_id
	_xiake_show_stats_scroll = stats_on
	_xiake_slice_collapsed = slice_col


func _build_game_view() -> Control:
	if _is_tea_walk_active():
		_xiake_stage = null
		return _build_tea_walk_view()
	if _is_shanxia_town_active():
		_xiake_stage = null
		_tea_walk_stage = null
		return _build_shanxia_town_view()
	if not _is_xiake_cultivation_active():
		_xiake_stage = null
		_tea_walk_stage = null
		return super._build_game_view()
	_tea_walk_stage = null

	_left_column = null
	_right_column = null
	var state := _snapshot()
	var scene_info := _current_scene()

	_scene_surface = Control.new()
	_scene_surface.name = "SceneSurface"
	_register_control(_scene_surface)
	_scene_surface.mouse_filter = Control.MOUSE_FILTER_PASS
	_scene_surface.clip_contents = true
	_scene_surface.resized.connect(_layout_scene_actors)
	_build_scene_surface(scene_info)

	var current_day := int(state.get("day", 1))
	var ready := str(state.get("phase", "")) == "ready"
	var avail_raw: Array = _session.call("available_actions", true)
	var avail_fmt: Array = []
	for raw_a: Variant in avail_raw:
		if not (raw_a is Dictionary):
			continue
		var ad := (raw_a as Dictionary).duplicate(true)
		if ready:
			ad["preview"] = _action_forecast_text(ad, current_day) if ad.has("forecast") else _action_preview_text(ad)
		avail_fmt.append(ad)

	var j_lines: Array[String] = []
	var journal_arr: Array = state.get("journal", []) as Array
	var j_start := maxi(0, journal_arr.size() - 6)
	for ji: int in range(journal_arr.size() - 1, j_start - 1, -1):
		j_lines.append(_journal_text(journal_arr[ji]))

	var ev_view: Dictionary = {}
	if str(state.get("phase", "")) == "event":
		var ev_raw: Variant = _session.call("event_view")
		if ev_raw is Dictionary:
			ev_view = ev_raw as Dictionary

	var ch1 := _session as Chapter1Session
	var journey_on := ch1 != null and ch1.is_journey_mode()
	var slice_on := ch1 != null and ch1.is_slice_mode() and not journey_on
	var confirm_ctrl: Control = _build_confirmation_panel("InlineConfirmation") if not _confirmation.is_empty() else null

	_xiake_stage = XiakeCultivationStage.new()
	_xiake_stage.setup({
		"scene_surface": _scene_surface,
		"state": state,
		"pack": _current_pack(),
		"actions": avail_fmt,
		"profile": Chapter1BuildSystem.compute_combat_profile(state, false),
		"encounter_preview": _encounter_preview(state),
		"prev_stats": _xiake_prev_stats,
		"event_view": ev_view,
		"journal_lines": j_lines,
		"journey_mode": journey_on,
		"slice_mode": slice_on,
		"confirmation": _confirmation,
		"confirmation_panel": confirm_ctrl,
		"input_locked": _input_busy or _is_performing() or not _confirmation.is_empty(),
		"open_popover": _xiake_open_popover,
		"force_stats_scroll": _xiake_show_stats_scroll,
		"slice_collapsed": _xiake_slice_collapsed,
		"show_locked": _show_locked_actions,
		"pending_serendipity": _pending_serendipity_enc,
		"walk_pos": _xiake_walk_positions.get(str(state.get("scene", "tingyu_corridor")), null),
		"callbacks": {
			"on_walk_moved": Callable(self, "_sync_xiake_walk_pos"),
			"run_action": Callable(self, "_run_action"),
			"open_minigame": func(kind: String) -> void: _open_minigame(kind, false),
			"open_stroll_encounter": func(comp_id: String = "") -> void: _open_stroll_encounter(comp_id, false, "", ""),
			"open_stroll_scene": func(scene_id: String = "") -> void: _open_stroll_encounter("", false, scene_id, ""),
			"open_stroll_quest": func(scene_id: String = "", enc_id: String = "") -> void: _open_stroll_encounter("", false, scene_id, enc_id),
			"open_serendipity_seek": func() -> void: _open_serendipity_story("", true),
			"open_serendipity_callout": func() -> void:
				var p_enc := _pending_serendipity_enc.duplicate(true)
				_pending_serendipity_enc = {}
				if not p_enc.is_empty():
					_open_stroll_encounter("", false, str(p_enc.get("scene_id", "")), str(p_enc.get("id", "")))
				else:
					_open_serendipity_story("", true),
			"open_shushan_shop": func() -> void: _open_shop_overlay("shushan_market"),
			"open_fair_shop": func() -> void: _open_shop_overlay("shushan_fair"),
			"open_city": func(city_id: String) -> void: _open_city_host(city_id, true),
			"open_city_chronicle": func(city_id: String, tab: String = "main") -> void: _open_city_with_chronicle(city_id, true, tab),
			"toggle_slow_roam": func() -> void:
				if _session != null:
					var st_sr: Dictionary = _session.get("state") as Dictionary
					var fl_sr: Dictionary = st_sr.get("flags", {}) as Dictionary
					var nv := not bool(fl_sr.get("slow_roam_mode", false))
					fl_sr["slow_roam_mode"] = nv
					if _store != null and bool(_session.call("can_save")):
						_store.call("save_session", _session)
					_set_status("已开启自由慢养（不催三日结案）！" if nv else "已关闭自由慢养，按三日章程结算。", false)
					_render(),
			"slow_roam_rest": func() -> void:
				if _session != null:
					var st_r: Dictionary = _session.get("state") as Dictionary
					if st_r.get("stats") is Dictionary:
						(st_r["stats"] as Dictionary)["energy"] = 100
					Chapter1BuildSystem.add_stat(st_r, "mood", 8, false)
					if _store != null and bool(_session.call("can_save")):
						_store.call("save_session", _session)
					_set_status("静养半刻，精力已回满 100、心情 +8（未耗游戏天数）！", false)
					_render(),
			"cycle_tod": func() -> void:
				if _session != null:
					var st_cur: Dictionary = _session.get("state") as Dictionary
					var nxt_t := StrollEncounters.cycle_tod(st_cur, false)
					var meta_t := StrollEncounters.tod_meta_for(nxt_t)
					if _store != null and bool(_session.call("can_save")):
						_store.call("save_session", _session)
					_set_status("候时切换为「%s」：同门作息、天象机缘与茶市好物已刷新！" % str(meta_t["tag"]), false)
					_render(),
			"open_build": _on_open_campaign_build_pressed,
			"open_codex": _open_codex_overlay,
			"open_cast_dossier": func() -> void: _open_cast_dossier_overlay(),
			"open_save": _open_save_overlay,
			"toggle_menu": _toggle_system_menu,
			"open_ch2": func() -> void: _open_chapter2_overlay(true),
			"open_tourney": func(tid: String) -> void: _open_shushan_spar_battle(tid, false),
			"open_ending_gallery": func() -> void: _open_ending_gallery(false, "banter"),
			"select_style": Callable(self, "_on_select_sword_style"),
			"month_drill": Callable(self, "_on_month_drill"),
			"month_advance": Callable(self, "_on_month_advance"),
			"open_month_almanac": Callable(self, "_open_month_almanac"),
			"open_year_bond": func(bid: String) -> void: _open_month_event(bid),
			"continue_event": Callable(self, "_continue_event"),
			"cancel_event": Callable(self, "_cancel_event"),
			"choose_option": Callable(self, "_choose_option"),
			"acknowledge_result": Callable(self, "_acknowledge_result"),
			"slice_advance": Callable(self, "_on_slice_quick_advance"),
			"journey_advance": Callable(self, "_on_journey_advance"),
			"sync_ui_state": Callable(self, "_sync_xiake_ui_state"),
			"rerender": Callable(self, "_render"),
		},
	})
	return _xiake_stage


func _post_render_cultivation(state: Dictionary) -> void:
	if not is_instance_valid(_screen) or not _is_chapter_pack(_current_pack()):
		return
	if is_instance_valid(_left_column) and _left_column.get_parent() != null and not (_left_column.get_parent() is ScrollContainer) and not _is_quest_active():
		var col_parent := _left_column.get_parent()
		var idx := _left_column.get_index()
		var info_scroll := ScrollContainer.new()
		info_scroll.name = "InformationScroll"
		info_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		info_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		var vp_x := get_viewport_rect().size.x
		info_scroll.custom_minimum_size.x = 278.0 if vp_x >= 1260.0 else (228.0 if vp_x >= 1024.0 else 182.0)
		col_parent.add_child(info_scroll)
		col_parent.move_child(info_scroll, idx)
		_left_column.reparent(info_scroll, false)
		_left_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var prof := Chapter1BuildSystem.compute_combat_profile(state, false)
	var qbox := _screen.find_child("BuildQuickSummaryBox", true, false) as VBoxContainer
	if qbox != null and qbox.get_node_or_null("GongtiQuickLabel") == null:
		var gl := _make_label("功体：%s" % str(prof.get("gongti_name", "")), 14, Color("#8a392c"), true, "GongtiQuickLabel")
		qbox.add_child(gl)
		qbox.move_child(gl, 1)
	if str(state.get("phase", "")) == "ready" and not _is_quest_active():
		_inject_idle_encounter_box(state)
	_regroup_action_list(state)


func _encounter_preview(state: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var flags: Dictionary = state.get("flags", {})
	var ch1 := _session as Chapter1Session
	if ch1 != null and ch1.uncle_guantao_present():
		out.append({"who": "余观涛", "where": "山门庭院 · 闲逛必遇", "tex": "res://assets/art/chapter1_cast/uncle_guantao.webp"})
	if not bool(flags.get("herb_lore_learned", false)):
		out.append({"who": "唐小棠", "where": "山门 · 辨草识药", "tex": "res://assets/art/chapter1_cast/disciple_xiaotang.webp"})
	elif not bool(flags.get("event_xiaotang_bond_done", false)):
		out.append({"who": "唐小棠", "where": "山门 · 药房夜煎", "tex": "res://assets/art/chapter1_cast/disciple_xiaotang.webp"})
	if not bool(flags.get("archive_sense_learned", false)):
		out.append({"who": "顾云舟", "where": "山门 · 对册论世", "tex": "res://assets/art/chapter1_cast/disciple_yunzhou.webp"})
	elif not bool(flags.get("event_yunzhou_bond_done", false)):
		out.append({"who": "顾云舟", "where": "山门 · 松下对棋", "tex": "res://assets/art/chapter1_cast/disciple_yunzhou.webp"})
	if out.size() < 3 and not bool(flags.get("event_tinglan_bond_done", false)):
		out.append({"who": "沈听岚", "where": "山门 · 霜灯试剑", "tex": "res://assets/art/tinglan/back-mountain.webp"})
	if out.size() < 3:
		out.append({"who": "集镇", "where": "苏阿禾药铺 · 远行舟渡（成都/杭州）", "tex": ""})
	return out.slice(0, 3)


func _inject_idle_encounter_box(state: Dictionary) -> void:
	var title_lbl: Label = null
	for n: Node in _screen.find_children("*", "Label", true, false):
		if (n as Label).text == "继续行动":
			title_lbl = n as Label
			break
	if title_lbl == null or title_lbl.get_parent() == null or title_lbl.get_parent().get_node_or_null("IdleEncounterBox") != null:
		return
	var content := title_lbl.get_parent()
	var box := VBoxContainer.new()
	box.name = "IdleEncounterBox"
	box.add_theme_constant_override("separation", 2)
	content.add_child(box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(_make_label("今日闲逛可遇", 15, TEAL, false))
	box.add_child(row)
	for e: Dictionary in _encounter_preview(state):
		var chip := HBoxContainer.new()
		chip.add_theme_constant_override("separation", 3)
		var tp := str(e.get("tex", ""))
		if not tp.is_empty() and ResourceLoader.exists(tp):
			var tr := TextureRect.new()
			tr.texture = load(tp) as Texture2D
			tr.custom_minimum_size = Vector2(22, 22)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			chip.add_child(tr)
		var cl := _make_label("%s（%s）" % [str(e.get("who", "")), str(e.get("where", ""))], 14, INK, false)
		chip.add_child(cl)
		row.add_child(chip)
	var flags: Dictionary = state.get("flags", {})
	var arts := HBoxContainer.new()
	arts.name = "ArtsMinigameRow"
	arts.add_theme_constant_override("separation", 6)
	box.add_child(arts)
	arts.add_child(_make_label("技艺 ·", 15, TEAL, false))
	for a: Array in [["herb", "辨药"], ["tea", "点茶"], ["sword", "拆招"], ["forge", "炼剑"], ["calligraphy", "书画"], ["fishing", "捕鲤"]]:
		var done := bool(flags.get("art_%s_done" % str(a[0]), false))
		var won := bool(flags.get("art_%s_won" % str(a[0]), false))
		var master := bool(flags.get("art_%s_master" % str(a[0]), false))
		var txt := str(a[1]) + ("·精通" if master else ("·精进" if won else ("·已试" if done else " · 精力15")))
		var locked_art := master or (done and not won)
		var ab := _make_button(txt, "ArtMinigame_" + str(a[0]), _open_minigame.bind(str(a[0]), false), locked_art or _input_busy or _is_performing())
		ab.custom_minimum_size = Vector2(92, 28)
		ab.add_theme_font_size_override("font_size", 14)
		arts.add_child(ab)


var _action_tab := "all"
var _show_locked_actions := false
const ACTION_TABS := [["all", "全部"], ["martial", "习武"], ["dao", "问道"], ["travel", "下山"], ["daily", "起居"]]


static func action_category(aid: String) -> String:
	if aid in ["pine_wind", "listening_rain", "returning_tide", "rising_peak", "swift_swallow", "open_companion_drills", "open_partner_opening", "open_morning_lesson"] or aid.begins_with("begin_") and not aid.begins_with("begin_escort") or "duel" in aid or "formation" in aid or "sparring" in aid:
		return "martial"
	if aid.begins_with("talk_") or aid in ["report_practice", "meet_uncle_guantao", "open_tea_commission", "open_companion_handoff"] or aid.begins_with("open_journey_home") or "report" in aid or "debrief" in aid:
		return "dao"
	if aid in ["go_to_town", "go_chengdu_city", "go_hangzhou_city"] or "escort" in aid:
		return "travel"
	return "daily"


func _regroup_action_list(state: Dictionary) -> void:
	var actions_panel := _screen.find_child("ActionsPanel", true, false) as PanelContainer
	var list := _screen.find_child("ActionList", true, false) as VBoxContainer
	if actions_panel == null or list == null:
		return
	var body := _panel_body(actions_panel)
	var scroll := body.get_node_or_null("ActionScroll")
	if body.get_node_or_null("ActionCategoryTabs") == null and scroll != null:
		var tabs := HFlowContainer.new()
		tabs.name = "ActionCategoryTabs"
		tabs.add_theme_constant_override("h_separation", 4)
		for t: Array in ACTION_TABS:
			var tb := _make_button(str(t[1]), "ActionTab_" + str(t[0]), func() -> void:
				_action_tab = str(t[0])
				_apply_action_filter()
			)
			tb.custom_minimum_size = Vector2(52, 30)
			tb.add_theme_font_size_override("font_size", 15)
			tabs.add_child(tb)
		body.add_child(tabs)
		body.move_child(tabs, scroll.get_index())
	var ch1 := _session as Chapter1Session
	var guantao := ch1 != null and ch1.uncle_guantao_present()
	for n: Node in list.get_children():
		if n is Button and str(n.name).begins_with("ActionButton_"):
			var aid := str(n.name).trim_prefix("ActionButton_")
			n.set_meta("category", action_category(aid))
			if guantao and aid in ["stroll_mountain_gate", "go_to_mountain_gate"] and (n as Node).get_node_or_null("EncounterBadge") == null:
				var badge := TextureRect.new()
				badge.name = "EncounterBadge"
				badge.texture = load("res://assets/art/chapter1_cast/uncle_guantao.webp") as Texture2D
				badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
				badge.tooltip_text = "可遇：余观涛师叔"
				badge.anchor_left = 1.0
				badge.anchor_right = 1.0
				badge.offset_left = -34
				badge.offset_right = -4
				badge.offset_top = 4
				badge.offset_bottom = 34
				(n as Button).add_child(badge)
	if list.get_node_or_null("ShowLockedActionsToggle") == null:
		var tg := _make_button("", "ShowLockedActionsToggle", func() -> void:
			_show_locked_actions = not _show_locked_actions
			_apply_action_filter()
		)
		tg.custom_minimum_size.y = 30
		tg.add_theme_font_size_override("font_size", 15)
		list.add_child(tg)
	_apply_action_filter()


func _apply_action_filter() -> void:
	if not is_instance_valid(_screen):
		return
	var list := _screen.find_child("ActionList", true, false) as VBoxContainer
	if list == null:
		return
	var locked_n := 0
	for n: Node in list.get_children():
		if n is Button and str(n.name).begins_with("ActionButton_"):
			var b := n as Button
			var cat := str(b.get_meta("category", "daily"))
			var in_tab := _action_tab == "all" or cat == _action_tab
			if b.disabled and in_tab:
				locked_n += 1
			b.visible = in_tab and (not b.disabled or _show_locked_actions)
	var tg := list.get_node_or_null("ShowLockedActionsToggle") as Button
	if tg != null:
		tg.visible = locked_n > 0
		tg.text = ("尚未满足（%d）■ 收起" % locked_n) if _show_locked_actions else ("尚未满足（%d）▶" % locked_n)
		list.move_child(tg, list.get_child_count() - 1)
	var tabs := _screen.find_child("ActionCategoryTabs", true, false)
	if tabs != null:
		for tb: Node in tabs.get_children():
			if tb is Button:
				var on := str(tb.name) == "ActionTab_" + _action_tab
				(tb as Button).add_theme_color_override("font_color", Color("#8a392c") if on else INK)


var _minigame_overlay: Control
var _stroll_overlay: Control
var _shop_overlay: Control
var _ending_gallery_overlay: Control


func _open_ending_gallery(free_p := false, start_tab: String = "banter") -> void:
	if is_instance_valid(_ending_gallery_overlay):
		_ending_gallery_overlay.queue_free()
		_ending_gallery_overlay = null
	_close_system_menu_if_open()
	var ov := XiakeEndingGallery.new()
	add_child(ov)
	_ending_gallery_overlay = ov
	ov.open_gallery(_session, free_p or (_session == null), _theme_resource, start_tab)
	ov.closed.connect(_close_ending_gallery)
	ov.ensemble_replay_requested.connect(func(scene_id: String) -> void:
		_close_ending_gallery()
		_open_story_theatre(scene_id)
	)
	ov.promise_camp_preview_requested.connect(func() -> void:
		_close_ending_gallery()
		_open_tianheng_promise_camp(true)
	)
	CityPackStreamer.ensure_sword_arts_loaded(ov, func() -> void:
		if is_instance_valid(ov):
			ov.call("_refresh_endings_panel")
			ov.call("_refresh_cg_gallery")
	)
	_raise_active_overlays()


func _close_ending_gallery() -> void:
	if is_instance_valid(_ending_gallery_overlay):
		_ending_gallery_overlay.queue_free()
		_ending_gallery_overlay = null
	if _store != null and _session != null and bool(_session.call("can_save")):
		_store.call("save_session", _session)


func _on_ch7_tianheng_summit_resolved(sandbox_mode: bool = false) -> void:
	var ch1 := _session as Chapter1Session
	var cur_flags: Dictionary = (ch1.state.get("flags", {}) as Dictionary) if ch1 != null else {}
	var rs: RefCounted = ShuRomanceStateCls.from_flags(cur_flags)
	var ev: Dictionary = rs.call("evaluate") as Dictionary
	var hpre: Dictionary = ev.get("harm_pre", {}) as Dictionary
	var c_cause := str(ev.get("c_harm_cause", "none"))
	var has_fixable := (
		str(hpre.get("L", "none")) == "unhealed"
		or str(hpre.get("H", "none")) == "unhealed"
		or (str(hpre.get("C", "none")) == "unhealed" and c_cause != "both")
	)
	if bool(ev.get("dark_unlocked", false)) or has_fixable:
		_open_story_theatre("story_ch7_post_resolution", func() -> void:
			var f2: Dictionary = (ch1.state.get("flags", {}) as Dictionary) if ch1 != null else {}
			var ev2: Dictionary = (ShuRomanceStateCls.from_flags(f2) as RefCounted).call("evaluate") as Dictionary
			if str(ev2.get("effective_route", "righteous")) != "righteous":
				if not f2.is_empty():
					f2["ch7_resolution_done"] = true
				if ch1 != null and _store != null and bool(ch1.call("can_save")):
					_store.call("save_session", ch1)
				var end_t := str((ev2.get("ending", {}) as Dictionary).get("short_title", "暗线单卷"))
				_set_status("天衡既决 · 已走入「%s」（暗线不可进【承诺场】，可由左侧推进第八章雁门北关）" % end_t, false)
				_render()
				return
			_open_tianheng_promise_camp(sandbox_mode)
		)
	else:
		_open_tianheng_promise_camp(sandbox_mode)


func _open_tianheng_promise_camp(sandbox_mode: bool = false) -> void:
	if is_instance_valid(_promise_camp_stage):
		_promise_camp_stage.queue_free()
		_promise_camp_stage = null
	var stage: Control = TianhengPromiseCampStage.new()
	if _theme_resource != null:
		stage.theme = _theme_resource
	add_child(stage)
	_promise_camp_stage = stage
	var ch1 := _session as Chapter1Session
	var src_flags: Dictionary = (ch1.state.get("flags", {}) as Dictionary) if (ch1 != null and not sandbox_mode) else {}
	stage.call("present", src_flags, sandbox_mode, _theme_resource)
	stage.connect("preview_closed", func() -> void:
		if is_instance_valid(_promise_camp_stage):
			_promise_camp_stage.queue_free()
			_promise_camp_stage = null
	)
	stage.connect("promise_completed", func(result: Dictionary) -> void:
		if is_instance_valid(_promise_camp_stage):
			_promise_camp_stage.queue_free()
			_promise_camp_stage = null
		var ch1_now := _session as Chapter1Session
		if ch1_now != null and not sandbox_mode:
			if ch1_now.state.get("flags") is Dictionary:
				(ch1_now.state["flags"] as Dictionary)["ch7_resolution_done"] = true
			var ev_done: Dictionary = ch1_now.apply_romance_choices(result, true)
			if _store != null and bool(ch1_now.call("can_save")):
				_store.call("save_session", ch1_now)
			var end_s := str((ev_done.get("ending", {}) as Dictionary).get("short_title", "独行北上"))
			_set_status("第七章【承诺场·绝顶雪阶下】已定约：%s，整军北赴雁门！" % end_s, false)
			_render()
		elif sandbox_mode:
			var end_s2 := str(((result.get("romance_eval", {}) as Dictionary).get("ending", {}) as Dictionary).get("short_title", ""))
			_set_status("【承诺场】演练完成：%s" % end_s2, false)
			_open_ending_gallery(true, "endings")
	)
	_raise_active_overlays()
	_render()


func _city_free_mode() -> bool:
	return not (_city_from_campaign and _session != null)


func _open_shop_overlay(city_id: String) -> void:
	if is_instance_valid(_shop_overlay):
		return
	var free := (_session == null) or (city_id != "shushan_market" and _city_free_mode())
	_shop_overlay = ShopOverlay.new()
	_shop_overlay.z_index = 60
	add_child(_shop_overlay)
	_shop_overlay.call("open", city_id, null if free else _session, free, _theme_resource)
	_shop_overlay.connect("purchased", func(_iid: String, _msg: String) -> void:
		if not free and _store != null and _session != null and bool(_session.call("can_save")):
			_store.call("save_session", _session)
		if is_instance_valid(_stroll_overlay) and _stroll_overlay.has_method("_refresh_current_ui"):
			_stroll_overlay.call("_refresh_current_ui")
		if _view_mode == "game" and not is_instance_valid(_formation) and not is_instance_valid(_active_city_host) and not is_instance_valid(_stroll_overlay):
			_render()
	)
	_shop_overlay.connect("street_duel_requested", func(spar_id: String) -> void:
		if is_instance_valid(_shop_overlay):
			_shop_overlay.queue_free()
		_shop_overlay = null
		_open_shushan_spar_battle(spar_id, free)
	)
	_shop_overlay.connect("city_curio_event_requested", func(cid: String) -> void:
		if is_instance_valid(_shop_overlay):
			_shop_overlay.queue_free()
		_shop_overlay = null
		var curio_scene := "story_city_chengdu_forge" if cid == "chengdu" else "story_city_hangzhou_tea"
		_open_story_theatre(curio_scene, func() -> void:
			var st_c: Dictionary = {} if (free or _session == null) else (_session.get("state") as Dictionary)
			var sb_c: Dictionary = Chapter1BuildSystem.get_sandbox_flags()
			var fl_c: Dictionary = {} if (free or st_c.is_empty()) else (st_c.get("flags", {}) as Dictionary)
			var fkey := "city_curio_%s_done" % cid
			if not bool(sb_c.get(fkey, fl_c.get(fkey, false))):
				sb_c[fkey] = true
				if fl_c.has(fkey):
					fl_c[fkey] = true
				Chapter1BuildSystem.add_stat(st_c, "silver", 50, free or st_c.is_empty())
				_set_status("探访城中见闻获赠 50 钱文！", false)
			if not free and _store != null and _session != null and bool(_session.call("can_save")):
				_store.call("save_session", _session)
		)
	)
	_shop_overlay.connect("city_storyteller_requested", func(cid: String) -> void:
		if is_instance_valid(_shop_overlay):
			_shop_overlay.queue_free()
		_shop_overlay = null
		var s_scene := "story_city_chengdu_storyteller" if cid == "chengdu" else "story_city_hangzhou_storyteller"
		_open_story_theatre(s_scene, func() -> void:
			var st_s: Dictionary = {} if (free or _session == null) else (_session.get("state") as Dictionary)
			var sb_s: Dictionary = Chapter1BuildSystem.get_sandbox_flags()
			var fkey_s := "city_storyteller_%s_done" % cid
			if not bool(sb_s.get(fkey_s, false)):
				sb_s[fkey_s] = true
				Chapter1BuildSystem.add_stat(st_s, "silver", 30, free or st_s.is_empty())
				Chapter1BuildSystem.add_stat(st_s, "understanding", 2, free or st_s.is_empty())
				_set_status("听完市井说书，钱文 +30、悟性 +2！", false)
			if not free and _store != null and _session != null and bool(_session.call("can_save")):
				_store.call("save_session", _session)
		)
	)
	_shop_overlay.connect("city_bounty_requested", func(cid: String) -> void:
		if is_instance_valid(_shop_overlay):
			_shop_overlay.queue_free()
		_shop_overlay = null
		var b_spar := "spar_chengdu_bounty" if cid == "chengdu" else "spar_hangzhou_bounty"
		_open_shushan_spar_battle(b_spar, free)
	)
	_shop_overlay.connect("closed", func() -> void:
		if is_instance_valid(_shop_overlay):
			_shop_overlay.queue_free()
		_shop_overlay = null
		if is_instance_valid(_stroll_overlay) and _stroll_overlay.has_method("_refresh_current_ui"):
			_stroll_overlay.call("_refresh_current_ui")
	)


func _poll_city_treasure_layer() -> void:
	if not is_instance_valid(_active_city_host) or not _active_city_host.visible:
		return
	var w: Variant = _active_city_host.call("ui_control", "TownWalker") if _active_city_host.has_method("ui_control") else null
	if w == null or not is_instance_valid(w) or not (w is Control):
		return
	var walker := w as Control
	if walker.get_node_or_null("CityTreasureLayer") != null:
		return
	if walker.get("player_position") == null or not walker.has_method("logical_to_local"):
		return
	var layer := CityTreasureLayer.new()
	walker.add_child(layer)
	var free := _city_free_mode()
	layer.call("setup", walker, _active_city_id, null if free else _session, free)


## Rewards for winning a battle in campaign or sandbox: affinity with the fielded companion.
func _reward_battle_win(is_free: bool, silver := 0) -> void:
	var st: Dictionary = {} if is_free or _session == null else (_session.get("state") as Dictionary)
	var flags: Dictionary = Chapter1BuildSystem.get_sandbox_flags() if is_free or st.is_empty() else st.get("flags", {})
	var comp := Chapter1BuildSystem.active_companion_id(flags)
	Chapter1BuildSystem.add_stat(st, Chapter1BuildSystem.companion_affinity_key(comp), 10, is_free or st.is_empty())
	if silver != 0:
		Chapter1BuildSystem.add_stat(st, "silver", silver, is_free or st.is_empty())


func _open_minigame(kind: String, force_free := false) -> void:
	if is_instance_valid(_minigame_overlay):
		return
	var is_free := force_free or _view_mode != "game" or _session == null
	_minigame_overlay = MinigameOverlay.new()
	add_child(_minigame_overlay)
	_minigame_overlay.call("open", kind, null if is_free else _session, is_free, _theme_resource)
	_minigame_overlay.connect("finished", func(_k: String, _won: bool, msg: String) -> void:
		_set_status(msg, false)
		if not is_free and _store != null and _session != null and bool(_session.call("can_save")):
			_store.call("save_session", _session)
	)
	_minigame_overlay.connect("closed", _close_minigame)


func _close_minigame() -> void:
	if is_instance_valid(_minigame_overlay):
		_minigame_overlay.queue_free()
	_minigame_overlay = null


func _on_select_sword_style(style_id: String) -> void:
	if _session == null:
		return
	var st := _session.get("state") as Dictionary
	var fl := st.get("flags", {}) as Dictionary
	var res := Chapter1BuildSystem.select_style(fl, st, style_id, false)
	_set_status(str(res.get("message", "")), not bool(res.get("ok", false)))
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "style_awaken", -5.0)
		if _store != null and bool(_session.call("can_save")):
			_store.call("save_session", _session)
	_render()


func _open_month_graduation() -> void:
	_close_month_graduation()
	if _session == null:
		return
	WuxiaUiSfx.play(self, "grad_gong", -5.5)
	var st_snap := _snapshot()
	var grad_now := XiakeMonthDirector.compute_month_graduation(st_snap)
	var leg_after := Chapter1NgPlus.record_month_graduation(st_snap, grad_now, legacy_path)
	_month_graduation_overlay = XiakeMonthEventOverlay.build_graduation_overlay(
		st_snap,
		_theme_resource,
		func() -> void:
			_close_month_graduation()
			_open_ending_gallery(false, "banter"),
		Callable(self, "_restart_month_cultivation"),
		Callable(self, "_close_month_graduation"),
		func() -> void:
			_close_month_graduation()
			_open_legacy_hall(),
		leg_after,
		func() -> void:
			_close_month_graduation()
			_open_chapter2_overlay(true)
	)
	add_child(_month_graduation_overlay)
	_raise_active_overlays()


func _open_legacy_hall() -> void:
	_close_legacy_hall()
	WuxiaUiSfx.play(self, "scroll_unroll", -5.5)
	var leg := Chapter1NgPlus.load_legacy(legacy_path)
	_legacy_hall_overlay = XiakeMonthEventOverlay.build_legacy_hall_overlay(
		leg,
		_theme_resource,
		Callable(self, "_close_legacy_hall"),
		func() -> void:
			_close_legacy_hall()
			_perform_launch(0, "month"),
		func() -> void:
			var next_m := not bool(leg.get("master_mode_pref", false))
			Chapter1NgPlus.set_master_mode_pref(next_m, legacy_path)
			_open_legacy_hall()
	)
	add_child(_legacy_hall_overlay)
	_raise_active_overlays()


func _close_legacy_hall() -> void:
	if is_instance_valid(_legacy_hall_overlay):
		_legacy_hall_overlay.queue_free()
	_legacy_hall_overlay = null


func _close_month_graduation() -> void:
	if is_instance_valid(_month_graduation_overlay):
		_month_graduation_overlay.queue_free()
	_month_graduation_overlay = null


func _open_battle_report(report: Dictionary) -> void:
	_close_battle_report()
	WuxiaUiSfx.play(self, "scroll_unroll", -5.5)
	var on_build := func() -> void:
		_close_battle_report()
		_open_build_overlay(false)
	var rematch_id := str(report.get("rematch_spar_id", ""))
	var rematch_daily := str(report.get("rematch_daily_date", ""))
	var rematch_sandbox: Dictionary = report.get("rematch_sandbox_cfg", {}) as Dictionary
	var on_rematch := Callable()
	if not rematch_id.is_empty():
		on_rematch = func() -> void:
			_close_battle_report()
			_open_shushan_spar_battle(rematch_id, false)
	elif not rematch_daily.is_empty():
		on_rematch = func() -> void:
			_close_battle_report()
			_launch_daily_trial_battle(rematch_daily)
	elif not rematch_sandbox.is_empty():
		on_rematch = func() -> void:
			_close_battle_report()
			_launch_sandbox_arena_battle(rematch_sandbox)
	_battle_report_overlay = XiakeMonthEventOverlay.build_battle_report_overlay(
		report,
		_theme_resource,
		Callable(self, "_close_battle_report"),
		on_build,
		on_rematch
	)
	add_child(_battle_report_overlay)
	_raise_active_overlays()


func _close_battle_report() -> void:
	if is_instance_valid(_battle_report_overlay):
		_battle_report_overlay.queue_free()
	_battle_report_overlay = null


func _restart_month_cultivation() -> void:
	var was_year := _session != null and XiakeMonthDirector.is_year_mode(_snapshot())
	_close_month_graduation()
	_close_legacy_hall()
	_close_month_almanac()
	_close_month_drill_overlay()
	_close_month_event()
	_close_ending_gallery()
	_perform_launch(0, "year" if was_year else "month")


func _on_month_drill(drill_id: String) -> void:
	if _session == null:
		return
	_xiake_prev_stats = (_snapshot().get("stats", {}) as Dictionary).duplicate(true)
	var res := XiakeMonthDirector.execute_drill(_session, drill_id)
	_set_status(str(res.get("message", "")), not bool(res.get("ok", false)))
	if not bool(res.get("ok", false)):
		_render()
		return
	if _store != null and bool(_session.call("can_save")):
		_store.call("save_session", _session)
	if not str(res.get("unlocked_style", "")).is_empty() or not (res.get("unlocked_skills", []) as Array).is_empty():
		WuxiaUiSfx.play(self, "style_awaken", -5.0)
	elif drill_id == "month_drill_qi":
		WuxiaUiSfx.play(self, "emote_qi", -6.0)
	else:
		WuxiaUiSfx.play(self, "wood_sword_clack", -5.5)
	_reset_martial_snapshot()
	var ser_d: Dictionary = res.get("serendipity_encounter", {}) as Dictionary
	if not ser_d.is_empty():
		_pending_serendipity_enc = ser_d.duplicate(true)
	_render()
	_close_month_drill_overlay()
	_month_drill_overlay = XiakeMonthEventOverlay.build_drill_result_overlay(res, _theme_resource, _close_month_drill_overlay)
	add_child(_month_drill_overlay)
	_raise_active_overlays()


func _close_month_drill_overlay() -> void:
	if is_instance_valid(_month_drill_overlay):
		_month_drill_overlay.queue_free()
	_month_drill_overlay = null


func _on_month_advance() -> void:
	if _session == null:
		return
	_close_month_almanac()
	_close_month_drill_overlay()
	_xiake_prev_stats = (_snapshot().get("stats", {}) as Dictionary).duplicate(true)
	var res := XiakeMonthDirector.advance_turn(_session)
	if not bool(res.get("ok", false)):
		return
	if _store != null and bool(_session.call("can_save")):
		_store.call("save_session", _session)
	var new_t := int(res.get("new_turn", 1))
	var completed := bool(res.get("completed_month", false))
	var st_now := _snapshot()
	var is_yr_adv := XiakeMonthDirector.is_year_mode(st_now)
	var max_t_adv := XiakeMonthDirector.max_turns(st_now)
	var unit_adv := "月" if is_yr_adv else "旬回"
	WuxiaUiSfx.play(self, "lantern_chime", -5.5)
	var ser_t: Dictionary = res.get("serendipity_encounter", {}) as Dictionary
	if not ser_t.is_empty():
		_pending_serendipity_enc = ser_t.duplicate(true)
		_set_status("进入「%s」（第 %d/%d %s）：★ 偶感灵机《%s》，可点上方金色横幅前往探查！" % [str(res.get("label", "")), mini(max_t_adv, new_t), max_t_adv, unit_adv, str(ser_t.get("speaker", ""))], false)
	else:
		_set_status("进入「%s」（第 %d/%d %s）：精力已回满 100，心情 +10！" % [str(res.get("label", "")), mini(max_t_adv, new_t), max_t_adv, unit_adv], false)
	_render()
	if completed:
		_open_month_graduation()
		return
	var pend: Dictionary = res.get("pending_event", {}) as Dictionary
	if not pend.is_empty():
		_open_month_event(str(pend["id"]))


func _open_month_almanac() -> void:
	if is_instance_valid(_month_almanac_overlay) or _session == null:
		_close_month_almanac()
		return
	WuxiaUiSfx.play(self, "scroll_unroll", -5.5)
	_month_almanac_overlay = XiakeMonthEventOverlay.build_almanac_overlay(
		_snapshot(),
		_theme_resource,
		_close_month_almanac,
		_on_month_advance,
		func() -> void:
			_close_month_almanac()
			_open_month_graduation()
	)
	add_child(_month_almanac_overlay)
	_raise_active_overlays()


func _close_month_almanac() -> void:
	if is_instance_valid(_month_almanac_overlay):
		_month_almanac_overlay.queue_free()
	_month_almanac_overlay = null


func _open_month_event(event_id: String) -> void:
	if is_instance_valid(_month_event_overlay):
		_close_month_event()
	if _session == null or event_id.is_empty():
		return
	_month_event_overlay = XiakeMonthEventOverlay.new()
	add_child(_month_event_overlay)
	_month_event_overlay.open_event(_session, event_id, _theme_resource)
	_month_event_overlay.event_resolved.connect(_on_month_event_resolved)
	_month_event_overlay.closed.connect(_close_month_event)
	_raise_active_overlays()
	_sync_music_suite()


func _close_month_event() -> void:
	if is_instance_valid(_month_event_overlay):
		_month_event_overlay.queue_free()
	_month_event_overlay = null
	_sync_music_suite()
	if _view_mode == "game" and not is_instance_valid(_formation) and not is_instance_valid(_active_city_host):
		_render()


func _on_month_event_resolved(res: Dictionary) -> void:
	if _store != null and _session != null and bool(_session.call("can_save")):
		_store.call("save_session", _session)
	_set_status(str(res.get("reply", "")), false)
	_sync_and_announce_martial_unlocks()
	var fu := str(res.get("follow_up", ""))
	var farg := str(res.get("follow_arg", ""))
	match fu:
		"open_build":
			_open_build_overlay(false)
		"open_tourney":
			_open_shushan_spar_battle(farg if not farg.is_empty() else "tourney_round_1", false)
		"open_shop":
			_open_shop_overlay(farg if not farg.is_empty() else "shushan_market")
		"open_city":
			_open_city_host(farg if not farg.is_empty() else "chengdu", true)
		"open_city_chronicle":
			_open_city_with_chronicle(farg if not farg.is_empty() else "chengdu", true, "main")
		"open_wentian":
			var ch1_w := _session as Chapter1Session
			if ch1_w != null:
				var wb := ch1_w.make_wentian_boss_practice(_current_pack())
				if wb != null:
					Chapter1BuildSystem.apply_profile_to_board(wb, Chapter1BuildSystem.compute_combat_profile(_snapshot(), false))
					_open_wentian_boss_view(wb, false)
		"open_ending_gallery":
			if _session != null and XiakeMonthDirector.is_month_mode(_snapshot()):
				_open_month_graduation()
			else:
				_open_ending_gallery(false, "banter")


func _open_city_story_encounter(city_id: String) -> void:
	if is_instance_valid(_stroll_overlay):
		return
	var is_free := (not _city_from_campaign) or (_session == null)
	var st := {} if is_free else _snapshot()
	var enc := StrollEncounters.pick_next_city_encounter(city_id, st, is_free)
	_open_stroll_encounter("", is_free, str(enc.get("scene_id", "")), str(enc.get("id", "")))


func _open_serendipity_story(preferred_scene := "", force_free_or_auto := true) -> void:
	var is_free := (_session == null)
	var st := {} if is_free else _snapshot()
	var s_enc := StrollEncounters.roll_serendipity_encounter(st, preferred_scene, is_free, force_free_or_auto)
	if s_enc.is_empty():
		_set_status("山中六处旧闻机缘皆已悉数收入行囊！", false)
		return
	_pending_serendipity_enc = {}
	_open_stroll_encounter("", is_free, str(s_enc.get("scene_id", "")), str(s_enc.get("id", "")))


func _open_stroll_encounter(preferred_comp := "", force_free := false, scene_id := "", force_enc_id := "") -> void:
	if is_instance_valid(_stroll_overlay):
		return
	var is_free := force_free or _session == null
	_stroll_overlay = StrollEncounters.new()
	add_child(_stroll_overlay)
	_stroll_overlay.call("open", null if is_free else _session, is_free, _theme_resource, preferred_comp, scene_id, force_enc_id)
	_sync_music_suite()
	_stroll_overlay.connect("open_shop_requested", func(sid_shop: String) -> void:
		_open_shop_overlay(sid_shop)
	)
	_stroll_overlay.connect("spar_requested", func(spar_id: String) -> void:
		_open_shushan_spar_battle(spar_id, is_free)
	)
	_stroll_overlay.connect("living_drama_requested", func(drama_kind: String) -> void:
		var scene_map := {
			"festival_autumn_lantern": "story_festival_autumn_lantern",
			"festival_frost_tea": "story_festival_frost_tea",
			"duo_tinglan_xiaotang": "story_duo_stroll_tinglan_xiaotang",
			"duo_yunzhou_tinglan": "story_duo_stroll_yunzhou_tinglan",
			"ensemble_three_blades": "story_ensemble_three_blades_night",
			"ensemble_secret_keepers": "story_ensemble_secret_keepers",
			"ensemble_wanli_scabbard": "story_ensemble_wanli_scabbard",
			"ensemble_umbrella_and_wine": "story_ensemble_umbrella_and_wine",
			"ensemble_qingcheng_embers": "story_ensemble_qingcheng_embers",
		}
		var target_scene := str(scene_map.get(drama_kind, "story_festival_autumn_lantern"))
		_open_story_theatre(target_scene, func() -> void:
			var st_l: Dictionary = {} if (is_free or _session == null) else (_session.get("state") as Dictionary)
			var sb_l: Dictionary = Chapter1BuildSystem.get_sandbox_flags()
			var fkey_l := "living_%s_done" % drama_kind
			if not bool(sb_l.get(fkey_l, false)):
				sb_l[fkey_l] = true
				if drama_kind.begins_with("festival_"):
					Chapter1BuildSystem.add_stat(st_l, "mood", 10, is_free or st_l.is_empty())
					for cid_f: String in ["tinglan", "xiaotang", "yunzhou"]:
						Chapter1BuildSystem.add_stat(st_l, Chapter1BuildSystem.companion_affinity_key(cid_f), 8, is_free or st_l.is_empty())
					_set_status("同门秋节共聚，心境 +10、全员情义 +8！", false)
				elif drama_kind == "duo_tinglan_xiaotang":
					for cid_tx: String in ["tinglan", "xiaotang"]:
						Chapter1BuildSystem.add_stat(st_l, Chapter1BuildSystem.companion_affinity_key(cid_tx), 12, is_free or st_l.is_empty())
					Chapter1BuildSystem.add_stat(st_l, "understanding", 2, is_free or st_l.is_empty())
					_set_status("与听岚、小棠同游试茶，二人情义 +12、悟性 +2！", false)
				elif drama_kind.begins_with("ensemble_"):
					Chapter1BuildSystem.add_stat(st_l, "mood", 8, is_free or st_l.is_empty())
					Chapter1BuildSystem.add_stat(st_l, "understanding", 2, is_free or st_l.is_empty())
					_set_status("阅历人物群像合演，心境 +8、悟性 +2！", false)
				else:
					for cid_yt: String in ["yunzhou", "tinglan"]:
						Chapter1BuildSystem.add_stat(st_l, Chapter1BuildSystem.companion_affinity_key(cid_yt), 12, is_free or st_l.is_empty())
					Chapter1BuildSystem.add_stat(st_l, "understanding", 2, is_free or st_l.is_empty())
					_set_status("与云舟、听岚苏堤手谈，二人情义 +12、悟性 +2！", false)
			if is_instance_valid(_stroll_overlay) and _stroll_overlay.has_method("_refresh_current_ui"):
				_stroll_overlay.call("_refresh_current_ui")
			if not is_free and _store != null and _session != null and bool(_session.call("can_save")):
				_store.call("save_session", _session)
		)
	)
	_stroll_overlay.connect("tod_changed", func(tod_id: String) -> void:
		if not is_free and _store != null and _session != null and bool(_session.call("can_save")):
			_store.call("save_session", _session)
		_sync_music_suite()
		_set_status("候时切换为「%s」，可遇相应天象机缘与限时好物！" % str(StrollEncounters.tod_meta_for(tod_id).get("tag", "")), false)
	)
	_stroll_overlay.connect("encounter_finished", func(eid: String, res: Dictionary) -> void:
		if not is_free and _session != null and not eid.begins_with("serendipity_") and not eid.begins_with("quick_equip_") and not eid.begins_with("city_"):
			var rolled := StrollEncounters.roll_serendipity_encounter(_snapshot(), "", false, false)
			if not rolled.is_empty():
				_pending_serendipity_enc = rolled.duplicate(true)
		if not is_free and _store != null and _session != null and bool(_session.call("can_save")):
			_store.call("save_session", _session)
		_set_status(str(res.get("message", "")), not bool(res.get("ok", false)))
		var sum_check := _hangzhou_quest_summary()
		for sq_hz: Dictionary in WestLakeTenViewsDirector.HANGZHOU_SIDE_QUESTS:
			if str(sq_hz.get("enc_id", "")) == eid:
				var sq_id := str(sq_hz.get("id", ""))
				var sq_st: Dictionary = (sum_check.get("side_quests", {}) as Dictionary).get(sq_id, {})
				if bool(sq_st.get("done", false)) or (bool(res.get("ok", false)) and str(sq_hz.get("flag", "")) == ""):
					WestLakeTenViewsDirector.record_side_done(sq_id)
		_sync_hangzhou_quest_ui()
		var sum_cd := _chengdu_quest_summary()
		for sq_cd: Dictionary in ChengduBashuViewsDirector.CHENGDU_SIDE_QUESTS:
			if str(sq_cd.get("enc_id", "")) == eid:
				var sq_id_cd := str(sq_cd.get("id", ""))
				var sq_st_cd: Dictionary = (sum_cd.get("side_quests", {}) as Dictionary).get(sq_id_cd, {})
				if bool(sq_st_cd.get("done", false)) or (bool(res.get("ok", false)) and str(sq_cd.get("flag", "")) == ""):
					ChengduBashuViewsDirector.record_side_done(sq_id_cd)
		_sync_chengdu_quest_ui()
		if not is_free:
			_sync_and_announce_martial_unlocks()
		if not is_instance_valid(_active_city_host):
			_render()
		else:
			_sync_city_journey_banner()
		_raise_active_overlays()
	)
	_stroll_overlay.connect("closed", _close_stroll_encounter)
	_raise_active_overlays()


func _close_stroll_encounter() -> void:
	if is_instance_valid(_stroll_overlay):
		_stroll_overlay.queue_free()
	_stroll_overlay = null
	if _view_mode == "game" and not is_instance_valid(_formation) and not is_instance_valid(_active_city_host):
		_render()


func _inject_left_build_summary_card(state: Dictionary) -> void:
	if not is_instance_valid(_screen):
		return
	var stats_panel := _screen.find_child("StatsPanel", true, false) as PanelContainer
	if stats_panel == null or stats_panel.get_node_or_null("BuildQuickSummaryBox") != null:
		return
	var body := _panel_body(stats_panel)
	if body == null:
		return

	var prof := Chapter1BuildSystem.compute_combat_profile(state, false)
	var lit_arr: Array = prof.get("lit_meridians", [])
	var avail_pts := int(prof.get("insight_available", 0))

	var box := VBoxContainer.new()
	box.name = "BuildQuickSummaryBox"
	box.add_theme_constant_override("separation", 4)
	body.add_child(box)

	var sep := HSeparator.new()
	box.add_child(sep)

	var line1 := Label.new()
	var s_tmp := int(prof.get("sword_temper", 0))
	var a_tmp := int(prof.get("armor_temper", 0))
	var set_t := str(prof.get("set_summary_text", "未成套"))
	line1.text = "剑：%s%s · 甲：%s%s · 佩：%s%s" % [
		str(prof.get("sword_name", "青松木剑")), ("+%d" % s_tmp) if s_tmp > 0 else "",
		str(prof.get("armor_name", "听雨青衫")), ("+%d" % a_tmp) if a_tmp > 0 else "",
		str(prof.get("charm_name", "听雨竹牌")),
		(" 【%s】" % set_t) if set_t != "未成套" else "",
	]
	line1.add_theme_font_size_override("font_size", 15)
	line1.add_theme_color_override("font_color", Color("#2f5c4f"))
	line1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(line1)

	var line2 := Label.new()
	line2.text = "经脉：%d/6 穴 · 血+%d 攻+%d 减伤%d 步%d格 药%d份" % [
		lit_arr.size(), int(prof.get("bonus_hp", 0)), int(prof.get("bonus_power", 0)),
		int(prof.get("damage_reduction", 0)), int(prof.get("move_range", 2)), int(prof.get("total_elixirs", 1))
	]
	line2.add_theme_font_size_override("font_size", 14)
	line2.add_theme_color_override("font_color", Color("#655b4e"))
	line2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(line2)

	var open_btn := _make_button(
		("剑心行囊 [K]（可点 %d 穴）" % avail_pts) if avail_pts > 0 else "打开剑心行囊 [K]",
		"LeftQuickBuildButton",
		_on_open_campaign_build_pressed,
		_input_busy or _is_performing()
	)
	open_btn.custom_minimum_size.y = 32
	open_btn.add_theme_font_size_override("font_size", 15)
	box.add_child(open_btn)


func _on_open_campaign_build_pressed() -> void:
	_open_build_overlay(false)


func _open_build_overlay(force_free_practice := false) -> void:
	if is_instance_valid(_build_overlay):
		_close_build_overlay()
		return
	_close_system_menu_if_open()
	var is_free := force_free_practice or (_view_mode != "game" or _session == null)
	_build_overlay = Chapter1BuildOverlay.new()
	add_child(_build_overlay)
	_build_overlay.open_with_context(_session if not is_free else null, is_free, _theme_resource)
	_build_overlay.build_changed.connect(_on_build_changed_live.bind(is_free))
	_build_overlay.bond_drama_requested.connect(func(comp_id: String, scene_id: String) -> void:
		_close_build_overlay()
		_open_story_theatre(scene_id, func() -> void:
			var st_b: Dictionary = {} if (is_free or _session == null) else (_session.get("state") as Dictionary)
			var fl_b: Dictionary = Chapter1BuildSystem.get_sandbox_flags() if (is_free or st_b.is_empty()) else (st_b.get("flags", {}) as Dictionary)
			fl_b["bond_oath_%s_done" % comp_id] = true
			fl_b["combo_%s_unlocked" % comp_id] = true
			var oath_m := Chapter1BuildSystem.BOND_OATH_SCENES.get(comp_id, {}) as Dictionary
			_set_status("同门情义立约完成！二阶合击「%s」已觉醒！" % str(oath_m.get("awaken_label", "双侠合击")).replace("★", ""), false)
			if not is_free and _store != null and _session != null and bool(_session.call("can_save")):
				_store.call("save_session", _session)
			_open_build_overlay(is_free)
		)
	)
	_build_overlay.closed.connect(_close_build_overlay)


func _close_build_overlay() -> void:
	if is_instance_valid(_build_overlay):
		_build_overlay.queue_free()
		_build_overlay = null
	if is_instance_valid(_tower_overlay) and _tower_overlay.visible:
		_refresh_tower_overlay()
	if is_instance_valid(_ch3_overlay) and _ch3_overlay.visible:
		_ch3_overlay.present(Chapter3AssemblyDirector.load_progress(), _session == null, _theme_resource)
	if is_instance_valid(_ch2_overlay) and _ch2_overlay.visible:
		var free_p := not _ch2_from_campaign
		var st := _snapshot() if (_ch2_from_campaign and _session != null) else {}
		var flgs: Dictionary = st.get("flags", {}) if not free_p else Chapter1BuildSystem.get_sandbox_flags()
		var prof := Chapter1BuildSystem.compute_combat_profile(st, free_p)
		_ch2_overlay.present(Chapter2Director.load_progress(), prof, free_p, _theme_resource, flgs, "", st)
	if _view_mode == "game" and not is_instance_valid(_formation) and not is_instance_valid(_active_city_host):
		_render()
	_raise_active_overlays()


func _on_build_changed_live(msg: String, is_free: bool) -> void:
	if is_instance_valid(_formation) and not bool(_formation.get("_running")):
		var b_board := _formation.get("_battle") as RefCounted
		if b_board != null:
			var prof := Chapter1BuildSystem.compute_combat_profile(_snapshot() if not is_free else {}, is_free)
			Chapter1BuildSystem.apply_profile_to_board(b_board, prof)
			var stg_n := _formation.get("_field") as Node
			if stg_n != null and stg_n.has_method("refresh_companion_standee"):
				stg_n.call("refresh_companion_standee")
			if _formation.has_method("_refresh_lineup"):
				_formation.call("_refresh_lineup")
			var m_ctrl := _formation.get_node_or_null("Hd2dManualTacticsController")
			if m_ctrl != null and m_ctrl.has_method("refresh_build_profile"):
				m_ctrl.call("refresh_build_profile")
			_sync_companion_court_line(_formation)
	elif _view_mode == "game":
		_set_status(msg, false)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode == KEY_F3 and not ke.ctrl_pressed and not ke.alt_pressed:
			var cur_fps := bool(WuxiaSettingsStore.get_val("show_fps", false))
			var new_st := WuxiaSettingsStore.set_val("show_fps", not cur_fps)
			_on_settings_changed(new_st)
			if is_instance_valid(_settings_overlay) and _settings_overlay.visible:
				_settings_overlay.open_settings(_theme_resource)
			get_viewport().set_input_as_handled()
			return
		if _is_story_modal_blocking():
			return
		if ke.keycode == KEY_H and not ke.ctrl_pressed and not ke.alt_pressed and _view_mode == "library":
			if is_instance_valid(_home_guide_overlay):
				_close_home_guide()
			elif not is_instance_valid(_formation) and not is_instance_valid(_active_city_host) and not is_instance_valid(_build_overlay) and not is_instance_valid(_codex_overlay) and not is_instance_valid(_save_overlay):
				_open_home_guide(0)
			get_viewport().set_input_as_handled()
			return
		if ke.keycode == KEY_F5 and not ke.ctrl_pressed and not ke.alt_pressed:
			if is_instance_valid(_save_overlay):
				_close_save_overlay()
			elif not is_instance_valid(_formation) and not is_instance_valid(_active_city_host):
				_open_save_overlay()
			get_viewport().set_input_as_handled()
			return
		if ke.keycode == KEY_J and not ke.ctrl_pressed and not ke.alt_pressed:
			if is_instance_valid(_codex_overlay):
				_close_codex_overlay()
			elif not is_instance_valid(_formation) and not is_instance_valid(_active_city_host):
				_open_codex_overlay()
			get_viewport().set_input_as_handled()
			return
		if ke.keycode == KEY_P and not ke.ctrl_pressed and not ke.alt_pressed:
			if is_instance_valid(_cast_dossier_overlay):
				_close_cast_dossier_overlay()
			elif not is_instance_valid(_formation) and not is_instance_valid(_active_city_host):
				_open_cast_dossier_overlay()
			get_viewport().set_input_as_handled()
			return
		if ke.keycode == KEY_K and not ke.ctrl_pressed and not ke.alt_pressed:
			if is_instance_valid(_build_overlay):
				_close_build_overlay()
				get_viewport().set_input_as_handled()
				return
			if is_instance_valid(_formation):
				if not bool(_formation.get("_running")):
					var is_free_b := (_view_mode != "game" or _session == null)
					if _formation.name == "CourtyardHumanSkirmish":
						is_free_b = not _human_duel_formal
					elif _formation.name == "WentianBossSkirmish":
						is_free_b = not _wentian_formal
					_open_build_overlay(is_free_b)
					get_viewport().set_input_as_handled()
				return
			if is_instance_valid(_active_city_host):
				_open_build_overlay(not _city_from_campaign)
				get_viewport().set_input_as_handled()
				return
			if is_instance_valid(_tower_overlay):
				_open_build_overlay(not _tower_from_campaign)
				get_viewport().set_input_as_handled()
				return
			if is_instance_valid(_ch2_overlay):
				_open_build_overlay(not _ch2_from_campaign)
				get_viewport().set_input_as_handled()
				return
			if not _input_busy and not _is_performing() and _confirmation.is_empty():
				_open_build_overlay(_view_mode != "game")
				get_viewport().set_input_as_handled()


func _run_action(action_id: String) -> void:
	if _session != null:
		_xiake_prev_stats = (_snapshot().get("stats", {}) as Dictionary).duplicate(true)
	_xiake_open_popover = ""
	super._run_action(action_id)
	_sync_and_announce_martial_unlocks()
	if action_id in ["go_chengdu_city", "go_hangzhou_city"] and _session != null:
		var flags_now: Dictionary = _snapshot().get("flags", {})
		var target_city := "chengdu" if action_id == "go_chengdu_city" else "hangzhou"
		var ok_flag := "chengdu_visited" if target_city == "chengdu" else "hangzhou_visited"
		if bool(flags_now.get(ok_flag, false)):
			if str(_snapshot().get("phase", "")) == "result":
				_session.call("acknowledge_result")
			_open_city_host(target_city, true)


func _choose_option(option_id: String, captured_operation_id: String) -> void:
	if _session != null and _xiake_prev_stats.is_empty():
		_xiake_prev_stats = (_snapshot().get("stats", {}) as Dictionary).duplicate(true)
	if option_id == "opt_chengdu":
		_pending_post_city = "chengdu"
	elif option_id == "opt_hangzhou":
		_pending_post_city = "hangzhou"
	super._choose_option(option_id, captured_operation_id)


func _acknowledge_result() -> void:
	_xiake_prev_stats.clear()
	super._acknowledge_result()
	var ch1 := _session as Chapter1Session
	if ch1 != null and ch1.is_journey_mode() and _store != null and ch1.can_save() and str(ch1.state.phase) == "ready":
		if bool(ch1.state.flags.get("journey_initiated", false)) and not bool(ch1.state.flags.get("courtyard_human_won", false)):
			_store.call("save_session", ch1)


func _open_save_overlay() -> void:
	if is_instance_valid(_save_overlay):
		_close_save_overlay()
		return
	_close_system_menu_if_open()
	var active_sess: RefCounted = _session if (_view_mode == "game" and _session != null) else null
	var pack := _current_pack() if not _current_pack().is_empty() else _featured_pack()
	_save_overlay = Chapter1SaveOverlay.new()
	add_child(_save_overlay)
	_save_overlay.open_with_context(active_sess, pack, save_slots_dir, _theme_resource)
	_save_overlay.snapshot_restored.connect(_on_save_snapshot_restored)
	_save_overlay.closed.connect(_close_save_overlay)


func _close_save_overlay() -> void:
	if is_instance_valid(_save_overlay):
		_save_overlay.queue_free()
		_save_overlay = null


func _on_save_snapshot_restored(snapshot: Dictionary, label: String) -> void:
	var chron_bundle: Dictionary = {}
	var has_chron := false
	if is_instance_valid(_save_overlay):
		has_chron = _save_overlay.has_restored_chronicles
		chron_bundle = _save_overlay.last_restored_chronicles.duplicate(true)
	_close_save_overlay()
	_restoring_save_snapshot = true
	if _session == null or _view_mode != "game":
		var feat_idx := 0
		for idx in _catalog.size():
			if str((_catalog[idx].get("pack", {}) as Dictionary).get("id", "")) == "shu_chapter1":
				feat_idx = idx
				break
		_perform_launch(feat_idx, "new")
	if _session == null:
		_restoring_save_snapshot = false
		_set_status("无法初始化主线会话以恢复存档。", true)
		return
	var r_res: Dictionary = _session.call("restore", snapshot)
	_restoring_save_snapshot = false
	if not bool(r_res.get("ok", false)):
		_set_status("读取存档失败：" + str(r_res.get("reason", "状态不匹配")), true)
		return
	# Discard the old view only after restore succeeds. Loading another roll
	# is not a city return and must not pay out its exploration rewards.
	_close_story_theatre()
	if is_instance_valid(_active_city_host):
		_song_map_return_landmark = ""
		_close_city_host()
	if has_chron:
		Chapter1SaveOverlay.apply_dual_city_bundle(chron_bundle)
		if _session != null and _session.has_method("import_narrative_bundle") and chron_bundle.get("narrative") is Dictionary:
			_session.call("import_narrative_bundle", chron_bundle["narrative"] as Dictionary)
			if _session.has_method("save_narrative_sidecar"):
				_session.call("save_narrative_sidecar")
	_view_mode = "game"
	_confirmation.clear()
	_saved_revision = int(_snapshot().get("revision", 0))
	_reset_martial_snapshot()
	if _store != null and bool(_session.call("can_save")):
		_store.call("save_session", _session)
	_set_status("已从「%s」恢复行旅进度！" % label, false)
	_sync_music_suite()
	_render()
	_resume_wentian_journey()


func _open_codex_overlay() -> void:
	if is_instance_valid(_codex_overlay):
		_close_codex_overlay()
		return
	_close_system_menu_if_open()
	var st := _snapshot() if (_view_mode == "game" and _session != null) else {}
	_codex_overlay = Chapter1CodexOverlay.new()
	add_child(_codex_overlay)
	_codex_overlay.open_with_state(st, st.is_empty(), _theme_resource)
	_codex_overlay.open_cast_dossier_requested.connect(func(cid: String) -> void:
		_close_codex_overlay()
		_open_cast_dossier_overlay(cid)
	)
	_codex_overlay.closed.connect(_close_codex_overlay)


func _close_codex_overlay() -> void:
	if is_instance_valid(_codex_overlay):
		_codex_overlay.queue_free()
		_codex_overlay = null


func _open_cast_dossier_overlay(initial_char_id := "") -> void:
	_close_system_menu_if_open()
	if is_instance_valid(_cast_dossier_overlay):
		if initial_char_id.is_empty():
			_close_cast_dossier_overlay()
			return
		_cast_dossier_overlay.open_dossier(_snapshot() if (_view_mode == "game" and _session != null) else {}, _session == null or _view_mode != "game", _theme_resource, initial_char_id)
		_raise_active_overlays()
		return
	var st := _snapshot() if (_view_mode == "game" and _session != null) else {}
	_cast_dossier_overlay = XiakeCastDossierOverlay.new()
	add_child(_cast_dossier_overlay)
	_cast_dossier_overlay.open_dossier(st, st.is_empty(), _theme_resource, initial_char_id)
	_cast_dossier_overlay.closed.connect(_close_cast_dossier_overlay)
	_cast_dossier_overlay.heroine_encounter_requested.connect(func(hid: String, sid: String, eid: String) -> void:
		_close_cast_dossier_overlay()
		var is_free := (_view_mode != "game") or (_session == null)
		_open_stroll_encounter(hid, is_free, sid, eid)
	)
	_cast_dossier_overlay.villain_encounter_requested.connect(func(vid: String, sid: String, eid: String) -> void:
		_close_cast_dossier_overlay()
		var is_free := (_view_mode != "game") or (_session == null)
		_open_stroll_encounter(vid, is_free, sid, eid)
	)
	_cast_dossier_overlay.ensemble_scene_requested.connect(func(scene_id: String) -> void:
		_close_cast_dossier_overlay()
		_open_story_theatre(scene_id)
	)
	_raise_active_overlays()


func _close_cast_dossier_overlay() -> void:
	if is_instance_valid(_cast_dossier_overlay):
		_cast_dossier_overlay.queue_free()
		_cast_dossier_overlay = null


func _open_song_grand_map_overlay(initial_landmark := "chengdu") -> void:
	if is_instance_valid(_formation):
		return
	if is_instance_valid(_song_grand_map_overlay):
		_close_song_grand_map_overlay()
		return
	if OS.has_feature("web") and not CityPackStreamer.is_sword_arts_ready():
		CityPackStreamer.ensure_sword_arts_pack_overlay(self, _theme_resource, func() -> void: _open_song_grand_map_overlay(initial_landmark))
		return
	_close_system_menu_if_open()
	_song_grand_map_overlay = XiakeSongGrandMapOverlay.new()
	add_child(_song_grand_map_overlay)
	var m_flags: Dictionary = _snapshot().get("flags", {}) if _session != null else Chapter1BuildSystem.get_sandbox_flags()
	_song_grand_map_overlay.present(_theme_resource, initial_landmark, m_flags, Chapter2Director.load_progress(), Chapter3AssemblyDirector.load_progress())
	_song_grand_map_overlay.closed.connect(_close_song_grand_map_overlay)
	_song_grand_map_overlay.open_cast_character_requested.connect(func(cid: String) -> void:
		_open_cast_dossier_overlay(cid)
	)
	_song_grand_map_overlay.travel_requested.connect(_on_song_map_travel_requested)
	_raise_active_overlays()


func _close_song_grand_map_overlay() -> void:
	if is_instance_valid(_song_grand_map_overlay):
		_song_grand_map_overlay.queue_free()
		_song_grand_map_overlay = null


func _prepare_for_song_map_travel(keep_city_id: String = "") -> void:
	_song_map_return_landmark = ""
	_close_cast_dossier_overlay()
	_close_codex_overlay()
	_close_chapter2_overlay()
	_close_tower_overlay()
	_close_puzzle_overlay()
	_close_daily_trial_overlay()
	_close_sandbox_arena_overlay()
	if is_instance_valid(_century_park_stage) and keep_city_id != "__park__":
		_close_century_park()
	if is_instance_valid(_active_city_host) and _active_city_id != keep_city_id:
		_close_city_host(_active_city_id, {})


func _launch_song_map_scenic_battle(landmark_id: String, battle_title: String, cfg: Dictionary) -> void:
	if is_instance_valid(_formation):
		return
	var clean_cfg := ShushanSandboxArenaDirector.sanitize_config(cfg)
	var pack := _current_pack() if _session != null else _featured_pack()
	if pack.is_empty():
		return
	var is_free := (_session == null)
	var st := _snapshot() if not is_free else {}
	var board := ShushanSandboxArenaDirector.make_sandbox_board(pack, clean_cfg, st, is_free)
	if board == null:
		_set_status("无法开启所选江湖地点战局。", true)
		return
	var spec := ShushanSandboxArenaDirector.resolve_spec(clean_cfg)
	var scenic_id := str(spec.get("stage_id", "stage_pine_cliff"))
	if not CityPackStreamer.is_stage_plate_ready(scenic_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, scenic_id, _theme_resource, func() -> void: _launch_song_map_scenic_battle(landmark_id, battle_title, clean_cfg))
		return
	_last_battle_launch = {"kind": "sandbox_arena", "cfg": clean_cfg.duplicate(true), "is_free": is_free}
	_human_duel_formal = not is_free
	var view := WoodenView.new()
	view.name = "SongMapScenicBattle_" + landmark_id
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	_apply_scenic_stage_to_view(view, scenic_id)
	view.courtyard_hour = str(spec.get("hour", "申时"))
	view.setup(board)
	view.closed.connect(_on_song_map_scenic_battle_closed.bind(view, board, landmark_id, battle_title, clean_cfg))
	_formation = view
	if is_instance_valid(_active_city_host):
		_active_city_host.hide()
	if is_instance_valid(_century_park_stage):
		_century_park_stage.hide()
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	view.set_meta("battle_title_prefix", battle_title)
	view.set_meta("scenic_stage_id", scenic_id)
	view.set_meta("music_suite", str(WuxiaScenicBattleStage.catalog_entry(scenic_id).get("music_suite", "sword_skirmish")))
	if view._title_label != null:
		view._title_label.text = battle_title
	_sync_music_suite()
	_fade_in_control(view, 0.22)
	call_deferred("_auto_start_puzzle_manual_mode", view)


func _on_song_map_scenic_battle_closed(view: WoodenView, board: WoodenSession.WoodenFormation, landmark_id: String, battle_title: String, clean_cfg: Dictionary) -> void:
	if _formation != view:
		return
	var has_outcome := not str(board.outcome).is_empty()
	var won := str(board.outcome) in ["胜", "victory"]
	var report_data := {}
	var m_ctrl := view.get_node_or_null("Hd2dManualTacticsController")
	if m_ctrl != null and m_ctrl.has_method("get_battle_report"):
		report_data = (m_ctrl.call("get_battle_report") as Dictionary).duplicate(true)
	var msg_out := ""
	if has_outcome:
		msg_out = "★ 「%s」胜出！" % battle_title if won else "「%s」战毕收剑，可调阵再战或转赴他处。" % battle_title
		_set_status(msg_out, false)
	var settlement_seen := bool(view.get_meta("_settlement_seen_by_player", false))
	_close_formation()
	if is_instance_valid(_screen) and not is_instance_valid(_active_city_host) and not is_instance_valid(_century_park_stage):
		_screen.show()
	_open_song_grand_map_overlay(landmark_id)
	_render()
	_raise_active_overlays()
	_sync_music_suite()
	if has_outcome and not settlement_seen:
		report_data["battle_title"] = battle_title
		report_data["won"] = won
		report_data["reward_text"] = msg_out
		report_data["rematch_sandbox_cfg"] = clean_cfg.duplicate(true)
		_open_battle_report(report_data)


func _on_song_map_travel_requested(action_id: String) -> void:
	_close_song_grand_map_overlay()
	_open_westlake_overlay_after_city_load = (action_id == "open_westlake_ten_views")
	_open_chengdu_overlay_after_city_load = (action_id == "open_chengdu_chronicle")
	_open_city_overlay_tab_after_load = "views"
	var in_campaign := (_session != null and _view_mode == "game")
	match action_id:
		"enter_shushan", "start_year":
			_prepare_for_song_map_travel("")
			if in_campaign:
				if is_instance_valid(_screen):
					_screen.show()
				_render()
				_sync_music_suite()
				_play_ink_transition("蜀山问天 · 归返山门")
			else:
				_request_year_cultivation_start()
		"start_journey":
			_prepare_for_song_map_travel("")
			_request_full_journey_start()
		"city_chengdu":
			_prepare_for_song_map_travel("chengdu")
			_song_map_return_landmark = "chengdu"
			if not is_instance_valid(_active_city_host):
				_open_city_host("chengdu", in_campaign)
		"city_hangzhou":
			_prepare_for_song_map_travel("hangzhou")
			_song_map_return_landmark = "hangzhou"
			if not is_instance_valid(_active_city_host):
				_open_city_host("hangzhou", in_campaign)
		"open_westlake_ten_views":
			_prepare_for_song_map_travel("hangzhou")
			_song_map_return_landmark = "hangzhou"
			if is_instance_valid(_active_city_host) and _active_city_id == "hangzhou":
				_open_westlake_ten_views_overlay()
			else:
				_open_westlake_overlay_after_city_load = true
				_open_city_host("hangzhou", in_campaign)
		"open_chengdu_chronicle":
			_prepare_for_song_map_travel("chengdu")
			_song_map_return_landmark = "chengdu"
			if is_instance_valid(_active_city_host) and _active_city_id == "chengdu":
				_open_chengdu_chronicle_overlay()
			else:
				_open_chengdu_overlay_after_city_load = true
				_open_city_host("chengdu", in_campaign)
		"battle_chengdu":
			_prepare_for_song_map_travel("")
			_song_map_return_landmark = "chengdu"
			_open_city_battle_trial("chengdu")
		"battle_hangzhou":
			_prepare_for_song_map_travel("")
			_song_map_return_landmark = "hangzhou"
			_open_city_battle_trial("hangzhou")
		"battle_shushan":
			_prepare_for_song_map_travel("")
			_launch_song_map_scenic_battle("shushan", "蜀山问天坛 · 宗师试剑", {
				"stage_id": "stage_wentian_altar",
				"companion_id": "tinglan",
				"squad_id": "squad_duo_masters",
				"modifier_id": "mod_none",
			})
		"battle_qingcheng":
			_prepare_for_song_map_travel("")
			_launch_song_map_scenic_battle("qingcheng", "青城山门 · 残戏试锋", {
				"stage_id": "stage_qingcheng_gate",
				"companion_id": "hongying",
				"squad_id": "squad_moxiaosheng",
				"modifier_id": "mod_none",
			})
		"battle_three_gorges":
			_prepare_for_song_map_travel("")
			_launch_song_map_scenic_battle("three_gorges", "三峡栈道 · 出蜀试锋", {
				"stage_id": "stage_pine_cliff",
				"companion_id": "yunzhou",
				"squad_id": "squad_xichuan_blade",
				"modifier_id": "mod_none",
			})
		"battle_kaifeng":
			_prepare_for_song_map_travel("")
			_launch_song_map_scenic_battle("kaifeng", "东京州桥 · 夜市试锋", {
				"stage_id": "stage_market_street",
				"companion_id": "xiaotang",
				"squad_id": "squad_xiaozhige",
				"modifier_id": "mod_none",
			})
		"battle_dongting":
			_prepare_for_song_map_travel("")
			_launch_song_map_scenic_battle("dongting", "洞庭烟雨 · 水阁试剑", {
				"stage_id": "stage_tingyu_rain",
				"companion_id": "chuxi",
				"squad_id": "squad_xihu_duelist",
				"modifier_id": "mod_none",
			})
		"battle_cangxuan":
			_prepare_for_song_map_travel("")
			_launch_song_map_scenic_battle("cangxuan_altar", "苍玄古坛 · 云海决战", {
				"stage_id": "stage_cangxuan_altar",
				"companion_id": "tinglan",
				"squad_id": "squad_altar_shield",
				"modifier_id": "mod_none",
			})
		"open_tower":
			_prepare_for_song_map_travel("")
			_open_tower_overlay(in_campaign)
		"open_park":
			_prepare_for_song_map_travel("__park__")
			_song_map_return_landmark = "kaifeng"
			_open_century_park()
		"open_ch2":
			_prepare_for_song_map_travel("")
			_open_chapter2_overlay(in_campaign)
		"open_cast":
			_prepare_for_song_map_travel("")
			_open_cast_dossier_overlay()
		"open_codex":
			_prepare_for_song_map_travel("")
			_open_codex_overlay()
		"open_daily_trial":
			_prepare_for_song_map_travel("")
			_open_daily_trial_overlay()
		"open_puzzles":
			_prepare_for_song_map_travel("")
			_open_puzzle_overlay()
		"open_sandbox_altar":
			_prepare_for_song_map_travel("")
			_open_sandbox_arena_overlay({
				"stage_id": "stage_cangxuan_altar",
				"companion_id": "tinglan",
				"squad_id": "squad_altar_shield",
				"modifier_id": "mod_none",
			})
		"launch_tianheng_summit":
			_prepare_for_song_map_travel("")
			_ch2_from_campaign = in_campaign
			_launch_ch2_battle("ch2_tianheng_summit", "balance")
		"drama_tianheng_summit":
			_prepare_for_song_map_travel("")
			var cur_fl: Dictionary = (_session.state.get("flags", {}) as Dictionary) if _session != null else {}
			var start_ch7_camp := func() -> void:
				_open_story_theatre("story_tianheng_summit_pre", func() -> void:
					_ch2_from_campaign = in_campaign
					_launch_ch2_battle("ch2_tianheng_summit", "balance")
				)
			if not bool(cur_fl.get("rm_three_eve_done", false)) and not bool(_viewed_theatre_ids.get("story_ch7_three_heroines_eve", false)):
				_open_story_theatre("story_ch7_three_heroines_eve", start_ch7_camp)
			else:
				start_ch7_camp.call()
		"ch7_promise_camp_preview":
			_open_tianheng_promise_camp(true)
		"launch_north_pass":
			_prepare_for_song_map_travel("")
			_launch_ch3_battle("ch3_north_pass_finale", true)
		"drama_north_pass":
			_prepare_for_song_map_travel("")
			_open_story_theatre("story_ch3_north_pass_pre", func() -> void:
				_launch_ch3_battle("ch3_north_pass_finale", true)
			)
		"villain_arc_chengdu", "villain_arc_hangzhou":
			var cid_v := "chengdu" if action_id == "villain_arc_chengdu" else "hangzhou"
			_prepare_for_song_map_travel("")
			var st_vmap := _snapshot() if in_campaign else {}
			var pv := StrollEncounters.pending_villain_in_city(cid_v, st_vmap, not in_campaign)
			if not pv.is_empty():
				_open_stroll_encounter(str(pv.get("companion", "moxiaosheng")), not in_campaign, str(pv.get("scene_id", "")), str(pv.get("id", "")))
			else:
				_open_city_host(cid_v, in_campaign)


func _open_city_host(city_id: String, from_campaign: bool) -> void:
	if is_instance_valid(_active_city_host) or is_instance_valid(_formation):
		return
	var ch1 := _session as Chapter1Session
	if city_id == "chengdu" and from_campaign and ch1 != null and ch1.is_journey_mode():
		if not Chapter1FullJourneyDirector.pending_departure_scene(ch1.state.flags).is_empty():
			_resume_wentian_journey()
			return
	CityPackStreamer.ensure_city_loaded(self, city_id, _theme_resource, func() -> void:
		if not from_campaign or (_session == ch1 and _view_mode == "game"):
			_mount_loaded_city_host(city_id, from_campaign)
	)


func _mount_loaded_city_host(city_id: String, from_campaign: bool) -> void:
	if is_instance_valid(_active_city_host) or is_instance_valid(_formation):
		return
	if is_instance_valid(_build_overlay):
		_close_build_overlay()
	_close_three_day_summary()
	_close_slice_finale()
	_active_city_id = city_id
	_city_from_campaign = from_campaign
	if city_id == "chengdu" and from_campaign:
		_ensure_chengdu_journey_companion()
	var host: Control = CityPackStreamer.instantiate_city_host(city_id)
	if host == null:
		_active_city_id = ""
		_city_from_campaign = false
		_set_status("未能实例化城市长卷模块。", true)
		return
	host.name = "ChengduCityHost" if city_id == "chengdu" else "HangzhouCityHost"
	host.set("save_base_dir", "%s_%s_city" % [city_save_prefix, city_id])
	host.set("entered_from_campaign", from_campaign)
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.connect("exit_requested", _on_city_host_exit_requested.bind(city_id))
	host.connect("city_battle_requested", _open_city_battle_trial)
	host.connect("open_build_requested", func() -> void: _open_build_overlay(not _city_from_campaign))
	if host.has_signal("open_shop_requested"):
		host.connect("open_shop_requested", _open_shop_overlay)
	if host.has_signal("city_story_requested"):
		host.connect("city_story_requested", _open_city_story_encounter)
	if host.has_signal("open_daily_trial_requested"):
		host.connect("open_daily_trial_requested", _open_daily_trial_overlay)
	if host.has_signal("open_world_map_requested"):
		host.connect("open_world_map_requested", func() -> void: _open_song_grand_map_overlay(city_id))
	if host.has_signal("journey_action_requested"):
		host.connect("journey_action_requested", _on_journey_advance)
	if host.has_signal("ensemble_story_requested"):
		host.connect("ensemble_story_requested", func(ens_sid: String) -> void:
			_open_story_theatre(ens_sid, func() -> void:
				if is_instance_valid(host) and host.has_method("_refresh_night_ensemble_prompt"):
					host.call("_refresh_night_ensemble_prompt")
			)
		)
	if host.has_signal("open_westlake_ten_views_requested"):
		host.connect("open_westlake_ten_views_requested", _open_westlake_ten_views_overlay)
	if host.has_signal("open_hangzhou_quests_requested"):
		host.connect("open_hangzhou_quests_requested", _open_westlake_ten_views_overlay)
	if host.has_signal("hangzhou_main_act_requested"):
		host.connect("hangzhou_main_act_requested", func(aid: String) -> void:
			_run_hangzhou_main_act(aid, false)
		)
	if host.has_signal("westlake_story_requested"):
		host.connect("westlake_story_requested", _open_westlake_view_story)
	if host.has_signal("westlake_battle_requested"):
		host.connect("westlake_battle_requested", _launch_westlake_view_battle)
	if host.has_signal("open_chengdu_quests_requested"):
		host.connect("open_chengdu_quests_requested", _open_chengdu_chronicle_overlay)
	if host.has_signal("chengdu_main_act_requested"):
		host.connect("chengdu_main_act_requested", func(aid: String) -> void:
			_run_chengdu_main_act(aid, false)
		)
	if host.has_signal("bashu_story_requested"):
		host.connect("bashu_story_requested", _open_bashu_view_story)
	if host.has_signal("bashu_battle_requested"):
		host.connect("bashu_battle_requested", _launch_bashu_view_battle)
	_active_city_host = host
	if is_instance_valid(_screen):
		_screen.hide()
	if _atmosphere != null:
		_atmosphere.park_stages()
	add_child(host)
	if from_campaign and city_id == "chengdu":
		_save_chengdu_location(true)
	_install_city_companion_follower(host, city_id, from_campaign)
	_mount_city_companion_banner(host, city_id, from_campaign)
	_sync_city_journey_banner()
	_sync_hangzhou_quest_ui()
	_sync_chengdu_quest_ui()
	_sync_music_suite()
	_raise_active_overlays()
	_play_ink_transition("锦官行旅 · 成都城" if city_id == "chengdu" else "临安行旅 · 杭州城")
	if city_id == "hangzhou" and _open_westlake_overlay_after_city_load:
		_open_westlake_overlay_after_city_load = false
		var open_tab_hz := _open_city_overlay_tab_after_load
		_open_city_overlay_tab_after_load = "views"
		call_deferred("_open_westlake_ten_views_overlay", open_tab_hz)
	elif city_id == "chengdu" and _open_chengdu_overlay_after_city_load:
		_open_chengdu_overlay_after_city_load = false
		var open_tab_cd := _open_city_overlay_tab_after_load
		_open_city_overlay_tab_after_load = "views"
		call_deferred("_open_chengdu_chronicle_overlay", open_tab_cd)


## Hangzhou → Lin Chuxi, Chengdu → Zhu Hongying stroll beside Jiang with the shared 6-frame sheet
## once met (heroine act 1 / companion flag); free-mode and debug visits always show them.
## Also honors explicit Xiao Zhige / Mo Xiaosheng NG+ privilege companion selection.
static func city_companion_follower_id(city_id: String, flags: Dictionary, from_campaign: bool) -> String:
	var equipped_comp := Chapter1BuildSystem.active_companion_id(flags)
	if equipped_comp in ["ally_xiaozhige", "ally_moxiaosheng"]:
		return equipped_comp
	var cid := "chuxi" if city_id == "hangzhou" else ("hongying" if city_id == "chengdu" else "")
	if cid.is_empty():
		return ""
	if not from_campaign:
		return cid
	if bool(flags.get("companion_" + cid, false)) or bool(flags.get("heroine_%s_1_done" % cid, false)):
		return cid
	return ""


func _install_city_companion_follower(host: Control, city_id: String, from_campaign: bool) -> void:
	var flags: Dictionary = _snapshot().get("flags", {}) as Dictionary
	var cid := city_companion_follower_id(city_id, flags, from_campaign)
	host.set_meta("city_companion_follower", cid)
	var tm := Timer.new()
	tm.name = "CityCompanionFollowerSync"
	tm.wait_time = 0.6
	tm.autostart = true
	host.add_child(tm)
	tm.timeout.connect(func() -> void:
		if not is_instance_valid(host) or not host.is_inside_tree():
			return
		var phase := str(host.call("_infer_city_time_phase")) if host.has_method("_infer_city_time_phase") else "day"
		for n: Node in host.get_tree().get_nodes_in_group("shu_city_player_actor"):
			if host.is_ancestor_of(n):
				if n.has_method("apply_city_lighting_profile"):
					n.call("apply_city_lighting_profile", city_id, phase)
				if not cid.is_empty() and n.has_method("set_companion_follower"):
					n.call("set_companion_follower", cid)
	)


func _mount_city_companion_banner(host: Control, city_id: String, from_campaign: bool) -> void:
	if not is_instance_valid(host):
		return
	var st_city := _snapshot() if (from_campaign and _session != null) else {}
	var cnote := CityExplorationMilestones.companion_city_note(city_id, st_city, not from_campaign)
	if not bool(cnote.get("active", false)):
		return
	var pill := PanelContainer.new()
	pill.name = "CityCompanionBanterPill"
	pill.theme = _theme_resource
	if from_campaign:
		pill.anchor_left = 0.0
		pill.anchor_right = 0.0
		pill.anchor_top = 1.0
		pill.anchor_bottom = 1.0
		pill.offset_left = 482
		pill.offset_right = 916
		pill.offset_bottom = -52 if city_id == "hangzhou" else -16
		pill.offset_top = pill.offset_bottom - 82
		pill.z_index = 39
		pill.size = Vector2(434, 82)
	else:
		pill.anchor_left = 0.02
		pill.anchor_top = 0.77 if city_id == "hangzhou" else 0.84
		pill.anchor_right = 0.62
		pill.anchor_bottom = 0.89 if city_id == "hangzhou" else 0.96
		pill.z_index = 45
	var st_b := StyleBoxFlat.new()
	st_b.bg_color = Color(0.96, 0.93, 0.86, 0.94)
	st_b.border_color = Color("#c69a47")
	st_b.set_border_width_all(2)
	st_b.set_corner_radius_all(8)
	st_b.set_content_margin_all(10)
	pill.add_theme_stylebox_override("panel", st_b)
	host.add_child(pill)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	pill.add_child(hbox)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 2)
	hbox.add_child(vb)

	var hl := Label.new()
	hl.text = "%s  ｜  %s" % [str(cnote.get("headline", "")), str(cnote.get("bonus_desc", ""))]
	hl.add_theme_font_size_override("font_size", 14)
	hl.add_theme_color_override("font_color", Color("#2d6355"))
	hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if from_campaign:
		hl.clip_text = true
		hl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		hl.autowrap_mode = TextServer.AUTOWRAP_OFF
	vb.add_child(hl)

	var bl := Label.new()
	bl.text = str(cnote.get("banter", ""))
	bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bl.add_theme_font_size_override("font_size", 15)
	bl.add_theme_color_override("font_color", Color("#2c241c"))
	vb.add_child(bl)

	var cls := Button.new()
	cls.name = "CityBanterCloseBtn"
	cls.text = "收起"
	cls.custom_minimum_size = Vector2(56, 28)
	cls.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var cls_n := _panel_style(Color("#ebe1cc"), Color("#958366"), 5, 1, 6)
	var cls_h := _panel_style(Color("#f4ebd7"), Color("#b88e42"), 5, 1, 6)
	cls.add_theme_stylebox_override("normal", cls_n)
	cls.add_theme_stylebox_override("hover", cls_h)
	cls.add_theme_stylebox_override("pressed", cls_h)
	cls.add_theme_color_override("font_color", Color("#2c241c"))
	cls.add_theme_color_override("font_hover_color", Color("#1e1812"))
	cls.pressed.connect(func() -> void:
		if is_instance_valid(pill):
			pill.queue_free()
	)
	hbox.add_child(cls)


func _save_chengdu_location(in_city: bool) -> void:
	var ch1 := _session as Chapter1Session
	if ch1 == null or not ch1.is_journey_mode() or not bool(ch1.state.flags.get("journey_chengdu_arrived", false)):
		return
	if bool(ch1.state.flags.get("journey_in_chengdu", false)) == in_city:
		return
	ch1.state.flags["journey_in_chengdu"] = in_city
	if _store != null and ch1.can_save():
		var result: Dictionary = _store.call("save_session", ch1)
		if not bool(result.get("ok", false)):
			_set_status(str(result.get("reason", "未能保存行旅位置。")), true)


func _on_city_host_exit_requested(summary: Dictionary, city_id: String) -> void:
	_close_city_host(city_id, summary)


func _close_city_host(city_id: String = "", summary: Dictionary = {}) -> void:
	_close_westlake_ten_views_overlay()
	if is_instance_valid(_active_city_host):
		_active_city_host.hide()
		_active_city_host.queue_free()
	_active_city_host = null
	_active_city_id = ""
	var was_campaign := _city_from_campaign
	_city_from_campaign = false
	if is_instance_valid(_screen):
		_screen.show()
	_raise_active_overlays()
	var msg_parts: Array[String] = []
	if was_campaign and _session is Chapter1Session and not city_id.is_empty():
		var msg := (_session as Chapter1Session).record_city_return(city_id, summary)
		if not msg.is_empty():
			msg_parts.append(msg)
	if not city_id.is_empty():
		var st_m: Dictionary = _snapshot() if (was_campaign and _session != null) else {}
		var ms_res := CityExplorationMilestones.evaluate_and_claim(city_id, summary, st_m, not was_campaign)
		var ms_titles: Array = ms_res.get("titles", []) as Array
		if not ms_titles.is_empty():
			var cnote_ret := CityExplorationMilestones.companion_city_note(city_id, st_m, not was_campaign)
			if int(cnote_ret.get("silver_boost_pct", 0)) > 0:
				Chapter1BuildSystem.add_stat(st_m, "silver", 25, not was_campaign)
				msg_parts.append("★ 双城游历新立里程碑：%s（同门伴游赏银 +25 文）！" % "、".join(ms_titles))
			else:
				msg_parts.append("★ 双城游历新立里程碑：%s！" % "、".join(ms_titles))
	if not msg_parts.is_empty():
		_set_status(" ｜ ".join(msg_parts), false)
	if was_campaign and city_id == "chengdu":
		_save_chengdu_location(false)
	_sync_music_suite()
	_render()
	if not _song_map_return_landmark.is_empty():
		var ret_city_lm := _song_map_return_landmark
		_song_map_return_landmark = ""
		call_deferred("_open_song_grand_map_overlay", ret_city_lm)


func _open_shushan_spar_battle(spar_id: String, force_free := false) -> void:
	if is_instance_valid(_formation):
		return
	var is_free := force_free or (_session == null)
	_close_stroll_encounter()
	var pack := _current_pack() if (not is_free and _session != null) else _featured_pack()
	if pack.is_empty():
		return
	var board: WoodenSession.WoodenFormation = null
	if not is_free and _session is Chapter1Session:
		board = (_session as Chapter1Session).make_shushan_spar_board(pack, spar_id, false)
	else:
		var helper := Chapter1Session.new()
		board = helper.make_shushan_spar_board(pack, spar_id, true)
	if board == null:
		_set_status("无法开启蜀山切磋。", true)
		return
	board.set_meta("spar_id", spar_id)
	var spec: Dictionary = Chapter1Session.SHUSHAN_SPAR_SPECS.get(spar_id, Chapter1Session.SHUSHAN_SPAR_SPECS["spar_pine_cliff"])
	var scenic_id := WuxiaScenicBattleStage.stage_id_for_battle(spar_id)
	if not CityPackStreamer.is_stage_plate_ready(scenic_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, scenic_id, _theme_resource, func() -> void: _open_shushan_spar_battle(spar_id, force_free))
		return
	_last_battle_launch = {"kind": "spar", "spar_id": spar_id, "is_free": is_free}
	_human_duel_formal = not is_free
	var view := WoodenView.new()
	view.name = "ShushanSparSkirmish"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	_apply_scenic_stage_to_view(view, scenic_id)
	view.courtyard_hour = str(spec.get("hour", WuxiaScenicBattleStage.catalog_entry(scenic_id).get("hour", "辰时")))
	view.setup(board)
	view.closed.connect(_on_shushan_spar_closed.bind(view, board, spar_id, is_free))
	_formation = view
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	var scenic_meta := WuxiaScenicBattleStage.catalog_entry(scenic_id)
	var spar_title := "%s · %s" % [str(spec.get("title", "蜀山切磋")), str(scenic_meta.get("region", ""))]
	view.set_meta("battle_title_prefix", spar_title)
	view.set_meta("music_suite", "ch3_grandmaster_showdown" if spar_id == "spar_ngplus_sword_saint" else str(scenic_meta.get("music_suite", "sword_skirmish")))
	if view._title_label != null:
		view._title_label.text = spar_title
	_sync_music_suite()
	_fade_in_control(view, 0.22)


func _on_shushan_spar_closed(view: WoodenView, board: WoodenSession.WoodenFormation, spar_id: String, is_free: bool) -> void:
	if _formation != view:
		return
	var spec: Dictionary = Chapter1Session.SHUSHAN_SPAR_SPECS.get(spar_id, Chapter1Session.SHUSHAN_SPAR_SPECS["spar_pine_cliff"])
	var flag_name := str(spec.get("flag", "spar_pine_cliff_won"))
	var report_data := {}
	var m_ctrl := view.get_node_or_null("Hd2dManualTacticsController")
	if m_ctrl != null and m_ctrl.has_method("get_battle_report"):
		report_data = (m_ctrl.call("get_battle_report") as Dictionary).duplicate(true)
	var won_s := str(board.outcome) in ["胜", "victory"]
	var msg_s := ""
	if won_s:
		var st: Dictionary = {} if (is_free or _session == null) else (_session.get("state") as Dictionary)
		var sb_flags: Dictionary = Chapter1BuildSystem.get_sandbox_flags()
		var sess_flags: Dictionary = {} if (is_free or st.is_empty()) else (st.get("flags", {}) as Dictionary)
		var first_win := not bool(sess_flags.get(flag_name, sb_flags.get(flag_name, false)))
		sb_flags[flag_name] = true
		if sess_flags.has(flag_name):
			sess_flags[flag_name] = true
		var spar_ally_map := {
			"spar_cangjing_pavilion_won": "companion_ally_situ_qingmo",
			"spar_waterfall_pool_won": "companion_ally_canglan_ke",
			"spar_jianzhong_cliff_won": "companion_ally_li_cangya",
		}
		if spar_ally_map.has(flag_name):
			var af_k := str(spar_ally_map[flag_name])
			sb_flags[af_k] = true
			if sess_flags.has(af_k):
				sess_flags[af_k] = true
		var flags: Dictionary = sb_flags if sess_flags.is_empty() else sess_flags
		var silver_gain := int(spec.get("silver_first", 50)) if first_win else int(spec.get("silver_repeat", 25))
		var is_master_run := bool(flags.get("month_master_mode", false))
		if is_master_run:
			silver_gain = roundi(float(silver_gain) * 1.5)
		var master_note := "【宗师试剑赏银+50%】" if is_master_run else ""
		var aff_tgt := str(spec.get("affinity_target", ""))
		var aff_gain := int(spec.get("affinity_first" if first_win else "affinity_repeat", 15 if first_win else 8))
		var aff_desc := ""
		if aff_tgt == "all":
			for cid_all: String in ["tinglan", "xiaotang", "yunzhou"]:
				Chapter1BuildSystem.add_stat(st, Chapter1BuildSystem.companion_affinity_key(cid_all), aff_gain, is_free or st.is_empty())
			aff_desc = "全同门情义 +%d" % aff_gain
		elif aff_tgt in ["tinglan", "xiaotang", "yunzhou"]:
			Chapter1BuildSystem.add_stat(st, Chapter1BuildSystem.companion_affinity_key(aff_tgt), aff_gain, is_free or st.is_empty())
			var cname := "唐小棠" if aff_tgt == "xiaotang" else ("顾云舟" if aff_tgt == "yunzhou" else "沈听岚")
			aff_desc = "%s情义 +%d" % [cname, aff_gain]
		else:
			var comp := str(spec.get("companion_id", ""))
			if comp.is_empty():
				comp = Chapter1BuildSystem.active_companion_id(flags)
			Chapter1BuildSystem.add_stat(st, Chapter1BuildSystem.companion_affinity_key(comp), aff_gain, is_free or st.is_empty())
			aff_desc = "同行情义 +%d" % aff_gain
		if first_win and not is_free and _session is Chapter1Session and (_session as Chapter1Session).chronicle_ledger != null:
			if spar_id in ["spar_cangjing_pavilion", "spar_jianzhong_cliff", "spar_waterfall_pool", "spar_snow_stargaze", "spar_alchemy_court"]:
				var ch_num := 1 if spar_id in ["spar_cangjing_pavilion", "spar_alchemy_court"] else (2 if spar_id in ["spar_jianzhong_cliff", "spar_waterfall_pool"] else 3)
				(_session as Chapter1Session).chronicle_ledger.call("record", "ev_scenic_" + spar_id, ch_num, "蜀山秘境", "胜出「%s」。" % str(spec.get("title", spar_id)), {"spar_id": spar_id})
				(_session as Chapter1Session).save_narrative_sidecar()
		Chapter1BuildSystem.add_stat(st, "silver", silver_gain, is_free or st.is_empty())
		if first_win:
			var stat_k := str(spec.get("stat", "sword"))
			var stat_g := int(spec.get("stat_gain", 3))
			Chapter1BuildSystem.add_stat(st, stat_k, stat_g, is_free or st.is_empty())
			var t_award := str(spec.get("title_award", ""))
			var t_suffix := ("「称号进阶：%s」" % t_award) if not t_award.is_empty() else ""
			msg_s = "「%s」首胜！钱文 +%d、%s！%s%s" % [str(spec.get("title", "切磋")), silver_gain, aff_desc, t_suffix, master_note]
		else:
			msg_s = "再次胜出「%s」：钱文 +%d、%s！%s" % [str(spec.get("title", "切磋")), silver_gain, aff_desc, master_note]
		_set_status(msg_s, false)
	else:
		var st_loss: Dictionary = {} if (is_free or _session == null) else (_session.get("state") as Dictionary)
		Chapter1BuildSystem.add_stat(st_loss, "sword", 1, is_free or st_loss.is_empty())
		var aff_tgt_l := str(spec.get("affinity_target", ""))
		if aff_tgt_l in ["tinglan", "xiaotang", "yunzhou"]:
			Chapter1BuildSystem.add_stat(st_loss, Chapter1BuildSystem.companion_affinity_key(aff_tgt_l), 5, is_free or st_loss.is_empty())
			var cname_l := "唐小棠" if aff_tgt_l == "xiaotang" else ("顾云舟" if aff_tgt_l == "yunzhou" else "沈听岚")
			msg_s = "「%s」切磋点到为止，剑术 +1、%s情义 +5，调整经脉配招后可随时再约！" % [str(spec.get("title", "切磋")), cname_l]
		else:
			msg_s = "「%s」切磋点到为止，剑术 +1，调整经脉配招后可随时再来！" % str(spec.get("title", "切磋"))
		_set_status(msg_s, false)
	if not is_free and _store != null and _session != null and bool(_session.call("can_save")):
		_store.call("save_session", _session)
	var show_month_rep := (not is_free) and _session != null and XiakeMonthDirector.is_month_mode(_snapshot()) and not str(board.outcome).is_empty()
	var settlement_seen := bool(view.get_meta("_settlement_seen_by_player", false))
	_close_formation()
	if is_instance_valid(_ch2_overlay) and not is_instance_valid(_active_city_host):
		_ch2_overlay.show()
		var st_sh2 := _snapshot() if (not is_free and _session != null) else {}
		var fl_sh2: Dictionary = st_sh2.get("flags", {}) if (not is_free and _session != null) else Chapter1BuildSystem.get_sandbox_flags()
		_ch2_overlay.present(Chapter2Director.load_progress(), Chapter1BuildSystem.compute_combat_profile(st_sh2, is_free), is_free, _theme_resource, fl_sh2, "", st_sh2)
		_raise_active_overlays()
	if show_month_rep and not settlement_seen and not report_data.is_empty():
		report_data["battle_title"] = str(spec.get("title", "蜀山演武"))
		report_data["won"] = won_s
		report_data["reward_text"] = msg_s
		report_data["rematch_spar_id"] = spar_id
		_open_battle_report(report_data)


func _open_city_battle_trial(city_id: String) -> void:
	if is_instance_valid(_formation):
		return
	var pack := _current_pack() if (_city_from_campaign and _session != null) else _featured_pack()
	if pack.is_empty():
		return
	var board: WoodenSession.WoodenFormation = null
	if _city_from_campaign and _session is Chapter1Session:
		board = (_session as Chapter1Session).make_city_battle_board(pack, city_id, false)
	else:
		var helper := Chapter1Session.new()
		board = helper.make_city_battle_board(pack, city_id, true)
	if board == null:
		_set_status("无法开启双城试剑切磋。", true)
		return
	_last_battle_launch = {"kind": "city", "city_id": city_id, "is_free": not _city_from_campaign}
	_human_duel_formal = _city_from_campaign
	var view := WoodenView.new()
	view.name = "CityBattleTrial"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	view.stage_script = ChengduWanliHd2dStage if city_id == "chengdu" else HangzhouWestLakeHd2dStage
	view.courtyard_hour = "申时" if city_id == "chengdu" else "酉时"
	view.setup(board)
	view.closed.connect(_on_city_battle_closed.bind(view, board, city_id))
	_formation = view
	if is_instance_valid(_active_city_host):
		_active_city_host.hide()
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	var city_title := "万里桥头 · 夜雨护船" if city_id == "chengdu" else "断桥烟柳 · 西湖试剑"
	view.set_meta("battle_title_prefix", city_title)
	view.set_meta("music_suite", "chengdu_jinjiang_breeze" if city_id == "chengdu" else "hangzhou_westlake_rain")
	if view._title_label != null:
		view._title_label.text = city_title
	var stg := view._field as CourtyardHumanStage
	if stg != null and stg.has_method("set_courtyard_weather"):
		stg.call("set_courtyard_weather", "night_rain" if city_id == "chengdu" else "sunset_glow")
	_sync_music_suite()
	_fade_in_control(view, 0.22)


func _on_city_battle_closed(view: WoodenView, board: WoodenSession.WoodenFormation, city_id: String) -> void:
	if _formation != view:
		return
	if str(board.outcome) in ["胜", "victory"]:
		if _city_from_campaign and _session is Chapter1Session:
			(_session as Chapter1Session).mark_city_battle_won(city_id)
			_reward_battle_win(false, 60)
			if _store != null and bool(_session.call("can_save")):
				_store.call("save_session", _session)
			_set_status("胜出成都「万里桥头」护船之战，解锁名剑「锦江断流剑」、+1 点周天感悟与 60 钱文！" if city_id == "chengdu" else "胜出杭州「断桥烟柳」西湖试剑，解锁信物「龙井茶佩」、+1 点周天感悟与 60 钱文！", false)
		else:
			var sb := Chapter1BuildSystem.get_sandbox_flags()
			if city_id == "chengdu":
				sb["chengdu_escort_won"] = true
			else:
				sb["hangzhou_trial_won"] = true
			_reward_battle_win(true, 60)
		if city_id == "hangzhou":
			WestLakeTenViewsDirector.record_main_act_battle("hz_main_1")
		elif city_id == "chengdu":
			ChengduBashuViewsDirector.record_main_act_battle("cd_main_1")
	_close_formation()
	_sync_city_journey_banner()
	_sync_hangzhou_quest_ui()
	_sync_chengdu_quest_ui()
	if not _song_map_return_landmark.is_empty() and not is_instance_valid(_active_city_host):
		var ret_duel_lm := _song_map_return_landmark
		_song_map_return_landmark = ""
		call_deferred("_open_song_grand_map_overlay", ret_duel_lm)


func _hangzhou_quest_summary() -> Dictionary:
	var is_free := (not _city_from_campaign) or (_session == null)
	var flags: Dictionary = Chapter1BuildSystem.get_sandbox_flags().duplicate()
	if not is_free and _session is Chapter1Session:
		var st_c: Dictionary = (_session as Chapter1Session).state
		var sf: Dictionary = st_c.get("flags", {}) if st_c.get("flags") is Dictionary else {}
		for k: Variant in sf.keys():
			if bool(sf[k]):
				flags[str(k)] = true
	return WestLakeTenViewsDirector.hangzhou_quest_summary(flags, Chapter2Director.load_progress(), _viewed_theatre_ids, {})


func _sync_hangzhou_quest_ui() -> void:
	if is_instance_valid(_active_city_host) and _active_city_id == "hangzhou" and _active_city_host.has_method("set_hangzhou_quest_summary"):
		_active_city_host.call("set_hangzhou_quest_summary", _hangzhou_quest_summary())


func _open_westlake_ten_views_overlay(initial_tab: String = "views") -> void:
	if is_instance_valid(_formation):
		return
	if is_instance_valid(_westlake_ten_views_overlay):
		_close_westlake_ten_views_overlay()
		return
	_westlake_ten_views_overlay = WestLakeTenViewsOverlay.new()
	add_child(_westlake_ten_views_overlay)
	var can_visit := is_instance_valid(_active_city_host) and _active_city_id == "hangzhou"
	_westlake_ten_views_overlay.present(_hangzhou_quest_summary(), _theme_resource, can_visit, initial_tab)
	_westlake_ten_views_overlay.closed.connect(_close_westlake_ten_views_overlay)
	_westlake_ten_views_overlay.visit_requested.connect(func(vid: String) -> void:
		_close_westlake_ten_views_overlay()
		if is_instance_valid(_active_city_host) and _active_city_host.has_method("visit_westlake_view"):
			_active_city_host.call("visit_westlake_view", vid)
	)
	_westlake_ten_views_overlay.story_requested.connect(func(vid: String) -> void:
		_open_westlake_view_story(vid, "")
	)
	_westlake_ten_views_overlay.battle_requested.connect(func(vid: String) -> void:
		_launch_westlake_view_battle(vid)
	)
	_westlake_ten_views_overlay.main_act_story_requested.connect(func(aid: String) -> void:
		_run_hangzhou_main_act(aid, false)
	)
	_westlake_ten_views_overlay.main_act_battle_requested.connect(func(aid: String) -> void:
		_run_hangzhou_main_act(aid, true)
	)
	_westlake_ten_views_overlay.side_encounter_requested.connect(func(sq_id: String, enc_id: String, scene_id: String, comp_id: String) -> void:
		_run_hangzhou_side_encounter(sq_id, enc_id, scene_id, comp_id)
	)
	_westlake_ten_views_overlay.side_story_requested.connect(func(sq_id: String, story_id: String) -> void:
		_run_hangzhou_side_story(sq_id, story_id)
	)
	_raise_active_overlays()


func _run_hangzhou_main_act(act_id: String, battle_only := false) -> void:
	var act := WestLakeTenViewsDirector.main_act_by_id(act_id)
	if act.is_empty():
		return
	_close_westlake_ten_views_overlay()
	var b_kind := str(act.get("battle_kind", "story_only"))
	var launch_battle := func() -> void:
		_ch2_from_campaign = _city_from_campaign and (_session != null)
		if b_kind == "city_hangzhou":
			_open_city_battle_trial("hangzhou")
		elif b_kind == "ch2_stop":
			_pending_hangzhou_post_story_id = str(act.get("post_story_id", ""))
			var hz_stop := str(act.get("ch2_stop_id", ""))
			var hz_boon := ""
			if hz_stop == "ch2_hangzhou_pavilion" and _session != null and _session.state.get("flags") is Dictionary:
				hz_boon = Chapter1FullJourneyDirector.active_hangzhou_boon_from_flags(_session.state["flags"] as Dictionary)
			_launch_ch2_battle(hz_stop, hz_boon)
		elif b_kind == "westlake_view":
			_launch_westlake_view_battle(str(act.get("view_id", "")))
	if battle_only and b_kind != "story_only":
		launch_battle.call()
		return
	var story_id := str(act.get("story_scene_id", ""))
	if story_id.is_empty():
		launch_battle.call()
		return
	if b_kind == "westlake_view":
		_open_westlake_view_story(str(act.get("view_id", "")), "")
		return
	_open_story_theatre(story_id, func() -> void:
		WestLakeTenViewsDirector.record_main_act_story(act_id)
		if b_kind == "story_only":
			WestLakeTenViewsDirector.record_main_act_battle(act_id)
			var is_free := (not _city_from_campaign) or (_session == null)
			var st_m: Dictionary = {} if is_free or _session == null else (_session.get("state") as Dictionary)
			Chapter1BuildSystem.add_stat(st_m, "silver", 120, is_free or st_m.is_empty())
			Chapter1BuildSystem.add_stat(st_m, "reputation", 30, is_free or st_m.is_empty())
			_set_status("★ 杭州城五幕主线终章「%s」圆满！获赏 120 钱文、声望 +30！" % str(act.get("title", "")), false)
			_sync_hangzhou_quest_ui()
		else:
			launch_battle.call()
	)


func _run_hangzhou_side_encounter(sq_id: String, enc_id: String, scene_id: String, comp_id: String) -> void:
	_close_westlake_ten_views_overlay()
	var is_free := (not _city_from_campaign) or (_session == null)
	_open_stroll_encounter(comp_id, is_free, scene_id, enc_id)
	var _unused := sq_id


func _run_hangzhou_side_story(sq_id: String, story_id: String) -> void:
	_close_westlake_ten_views_overlay()
	_open_story_theatre(story_id, func() -> void:
		WestLakeTenViewsDirector.record_side_done(sq_id)
		var is_free := (not _city_from_campaign) or (_session == null)
		var st_s: Dictionary = {} if is_free or _session == null else (_session.get("state") as Dictionary)
		Chapter1BuildSystem.add_stat(st_s, "mood", 8, is_free or st_s.is_empty())
		Chapter1BuildSystem.add_stat(st_s, "silver", 30, is_free or st_s.is_empty())
		_set_status("★ 完成杭州支线「%s」：心境 +8、赏银 +30！" % str(WestLakeTenViewsDirector.side_quest_by_id(sq_id).get("title", "")), false)
		_sync_hangzhou_quest_ui()
	)


func _close_westlake_ten_views_overlay() -> void:
	if is_instance_valid(_westlake_ten_views_overlay):
		_westlake_ten_views_overlay.queue_free()
		_westlake_ten_views_overlay = null


func _open_westlake_view_story(view_id: String, backdrop_path: String = "") -> void:
	var item := WestLakeTenViewsDirector.view_by_id(view_id)
	if item.is_empty():
		return
	var scenic_id := str(item.get("stage_id", "stage_hangzhou_westlake"))
	if not CityPackStreamer.is_stage_plate_ready(scenic_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, scenic_id, _theme_resource, func() -> void: _open_westlake_view_story(view_id, backdrop_path))
		return
	_close_westlake_ten_views_overlay()
	var bd := backdrop_path.strip_edges()
	if bd.is_empty() and is_instance_valid(_active_city_host) and _active_city_host.has_method("resolve_scene_backdrop"):
		bd = str(_active_city_host.call("resolve_scene_backdrop", str(item.get("scene_id", ""))))
	_pending_westlake_backdrop = bd
	var story_sid := str(item.get("story_scene_id", ""))
	_open_story_theatre(story_sid, func() -> void:
		var rec := WestLakeTenViewsDirector.record_story_done(view_id)
		var is_free := (not _city_from_campaign) or (_session == null)
		var st_reward: Dictionary = {} if is_free or _session == null else (_session.get("state") as Dictionary)
		var flags_r: Dictionary = Chapter1BuildSystem.get_sandbox_flags() if is_free or st_reward.is_empty() else (st_reward.get("flags", {}) as Dictionary)
		if bool(rec.get("first_time", false)):
			var comp := str(item.get("companion_id", "chuxi"))
			Chapter1BuildSystem.add_stat(st_reward, Chapter1BuildSystem.companion_affinity_key(comp), 5, is_free or st_reward.is_empty())
			Chapter1BuildSystem.add_stat(st_reward, "silver", 25, is_free or st_reward.is_empty())
			var msg := "★ 阅览西湖十景「%s」剧情，获赏 25 钱文、%s情义 +5！" % [str(item.get("name", "")), str(item.get("companion_name", "林楚汐"))]
			if bool(rec.get("grand_unlocked", false)):
				Chapter1BuildSystem.add_stat(st_reward, "silver", 300, is_free or st_reward.is_empty())
				msg = "★ 遍游西湖十景、阅战皆全！解锁称号「十景听雨客」与 300 钱文赏银！"
			elif not is_free and _store != null and _session != null and bool(_session.call("can_save")):
				_store.call("save_session", _session)
			_set_status(msg, false)
		if is_instance_valid(_active_city_host) and _active_city_host.has_method("_render"):
			_active_city_host.call("_render")
		var _unused := flags_r
		_launch_westlake_view_battle(view_id)
	)


func _launch_westlake_view_battle(view_id: String) -> void:
	if is_instance_valid(_formation):
		return
	var item := WestLakeTenViewsDirector.view_by_id(view_id)
	if item.is_empty():
		return
	_close_westlake_ten_views_overlay()
	var pack := _current_pack() if (_city_from_campaign and _session != null) else _featured_pack()
	if pack.is_empty():
		return
	var is_free := (not _city_from_campaign) or (_session == null)
	var st := _snapshot() if (not is_free and _session != null) else {}
	var board := WestLakeTenViewsDirector.make_battle_board(pack, view_id, st, is_free)
	if board == null:
		_set_status("无法开启西湖十景试剑战局。", true)
		return
	board.set_meta("spar_id", "westlake_view_" + view_id)
	var scenic_id := str(item.get("stage_id", "stage_hangzhou_westlake"))
	if not CityPackStreamer.is_stage_plate_ready(scenic_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, scenic_id, _theme_resource, func() -> void: _launch_westlake_view_battle(view_id))
		return
	var battle_title := str(item.get("battle_title", str(item.get("name", "")) + " · 西湖试剑"))
	_last_battle_launch = {"kind": "westlake_view", "view_id": view_id, "is_free": is_free}
	_human_duel_formal = not is_free
	var view := WoodenView.new()
	view.name = "WestLakeTenViewsBattle_" + view_id
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	_apply_scenic_stage_to_view(view, scenic_id)
	view.courtyard_hour = str(item.get("hour", "辰时"))
	view.setup(board)
	view.closed.connect(_on_westlake_view_battle_closed.bind(view, board, view_id))
	_formation = view
	if is_instance_valid(_active_city_host):
		_active_city_host.hide()
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	view.set_meta("battle_title_prefix", battle_title)
	view.set_meta("scenic_stage_id", scenic_id)
	view.set_meta("music_suite", str(item.get("music_suite", "hangzhou_westlake_rain")))
	if view._title_label != null:
		view._title_label.text = battle_title
	var stg := view._field as CourtyardHumanStage
	if stg != null and stg.has_method("set_courtyard_weather"):
		stg.call("set_courtyard_weather", str(item.get("weather", "sunset_glow")))
	_decorate_courtyard_human_view(view, board, false)
	_sync_music_suite()
	_fade_in_control(view, 0.22)
	call_deferred("_auto_start_puzzle_manual_mode", view)


func _on_westlake_view_battle_closed(view: WoodenView, board: WoodenSession.WoodenFormation, view_id: String) -> void:
	if _formation != view:
		return
	var is_free := (not _city_from_campaign) or (_session == null)
	if str(board.outcome) in ["胜", "victory"]:
		var item := WestLakeTenViewsDirector.view_by_id(view_id)
		var rec := WestLakeTenViewsDirector.record_battle_win(view_id)
		var st_win: Dictionary = {} if is_free or _session == null else (_session.get("state") as Dictionary)
		var sum_w := rec.get("summary", {}) as Dictionary
		if bool(rec.get("first_time", false)):
			_reward_battle_win(is_free, 60)
			Chapter1BuildSystem.add_stat(st_win, "sword", 2, is_free or st_win.is_empty())
			var msg := "★ 首破西湖十景「%s」试剑（%d/10），获赏 60 钱文、剑术 +2！" % [str(item.get("name", "")), int(sum_w.get("battles_done", 0))]
			if bool(rec.get("grand_unlocked", false)):
				Chapter1BuildSystem.add_stat(st_win, "silver", 300, is_free or st_win.is_empty())
				msg = "★ 遍游西湖十景、阅战皆全！解锁称号「十景听雨客」与 300 钱文赏银！"
			_set_status(msg, false)
		else:
			_reward_battle_win(is_free, 20)
			_set_status("再胜西湖十景「%s」试剑（20 钱文）！" % str(item.get("name", "")), false)
		if not is_free and _session is Chapter1Session:
			var hz_fl: Dictionary = (_session as Chapter1Session).state.get("flags", {}) as Dictionary
			var hz_fk := "westlake_view_" + view_id + "_won"
			if hz_fl.has(hz_fk):
				hz_fl[hz_fk] = true
			if view_id == "huagang":
				if hz_fl.has("companion_ally_shen_qiushui"):
					hz_fl["companion_ally_shen_qiushui"] = true
				Chapter1BuildSystem.get_sandbox_flags()["companion_ally_shen_qiushui"] = true
			if bool(rec.get("first_time", false)) and (_session as Chapter1Session).chronicle_ledger != null:
				(_session as Chapter1Session).chronicle_ledger.call("record", "ev_scenic_hz_" + view_id, 5, "西湖十景", "胜出「%s」。" % str(item.get("name", view_id)), {"view_id": view_id})
				(_session as Chapter1Session).save_narrative_sidecar()
		if not is_free and _store != null and _session != null and bool(_session.call("can_save")):
			_store.call("save_session", _session)
		if view_id == "three_pools":
			WestLakeTenViewsDirector.record_main_act_battle("hz_main_3")
	_close_formation()
	if is_instance_valid(_active_city_host):
		_active_city_host.show()
		if _active_city_host.has_method("_render"):
			_active_city_host.call("_render")
		_sync_city_journey_banner()
	elif is_instance_valid(_ch2_overlay):
		_ch2_overlay.show()
		var st_hz2 := _snapshot() if (not is_free and _session != null) else {}
		var fl_hz2: Dictionary = st_hz2.get("flags", {}) if (not is_free and _session != null) else Chapter1BuildSystem.get_sandbox_flags()
		_ch2_overlay.present(Chapter2Director.load_progress(), Chapter1BuildSystem.compute_combat_profile(st_hz2, is_free), is_free, _theme_resource, fl_hz2, "", st_hz2)
		_raise_active_overlays()
	_render()
	_sync_hangzhou_quest_ui()


func _chengdu_quest_summary() -> Dictionary:
	var is_free := (not _city_from_campaign) or (_session == null)
	var flags: Dictionary = Chapter1BuildSystem.get_sandbox_flags().duplicate()
	if not is_free and _session is Chapter1Session:
		var st_c: Dictionary = (_session as Chapter1Session).state
		var sf: Dictionary = st_c.get("flags", {}) if st_c.get("flags") is Dictionary else {}
		for k: Variant in sf.keys():
			if bool(sf[k]):
				flags[str(k)] = true
	return ChengduBashuViewsDirector.chengdu_quest_summary(flags, Chapter2Director.load_progress(), _viewed_theatre_ids, {})


func _sync_chengdu_quest_ui() -> void:
	if is_instance_valid(_active_city_host) and _active_city_id == "chengdu" and _active_city_host.has_method("set_chengdu_quest_summary"):
		_active_city_host.call("set_chengdu_quest_summary", _chengdu_quest_summary())


func _open_city_with_chronicle(city_id: String, from_campaign: bool, initial_tab: String = "main") -> void:
	var target := "hangzhou" if city_id == "hangzhou" else "chengdu"
	if target == "hangzhou":
		if is_instance_valid(_active_city_host) and _active_city_id == "hangzhou":
			_open_westlake_ten_views_overlay(initial_tab)
		else:
			_open_westlake_overlay_after_city_load = true
			_open_city_overlay_tab_after_load = initial_tab
			_open_city_host("hangzhou", from_campaign)
	else:
		if is_instance_valid(_active_city_host) and _active_city_id == "chengdu":
			_open_chengdu_chronicle_overlay(initial_tab)
		else:
			_open_chengdu_overlay_after_city_load = true
			_open_city_overlay_tab_after_load = initial_tab
			_open_city_host("chengdu", from_campaign)


func _open_chengdu_chronicle_overlay(initial_tab: String = "views") -> void:
	if is_instance_valid(_formation):
		return
	if is_instance_valid(_chengdu_chronicle_overlay):
		_close_chengdu_chronicle_overlay()
		return
	_chengdu_chronicle_overlay = ChengduChronicleOverlay.new()
	add_child(_chengdu_chronicle_overlay)
	var can_visit := is_instance_valid(_active_city_host) and _active_city_id == "chengdu"
	_chengdu_chronicle_overlay.present(_chengdu_quest_summary(), _theme_resource, can_visit, initial_tab)
	_chengdu_chronicle_overlay.closed.connect(_close_chengdu_chronicle_overlay)
	_chengdu_chronicle_overlay.visit_requested.connect(func(vid: String) -> void:
		_close_chengdu_chronicle_overlay()
		if is_instance_valid(_active_city_host) and _active_city_host.has_method("visit_bashu_view"):
			_active_city_host.call("visit_bashu_view", vid)
	)
	_chengdu_chronicle_overlay.story_requested.connect(func(vid: String) -> void:
		_open_bashu_view_story(vid, "")
	)
	_chengdu_chronicle_overlay.battle_requested.connect(func(vid: String) -> void:
		_launch_bashu_view_battle(vid)
	)
	_chengdu_chronicle_overlay.main_act_story_requested.connect(func(aid: String) -> void:
		_run_chengdu_main_act(aid, false)
	)
	_chengdu_chronicle_overlay.main_act_battle_requested.connect(func(aid: String) -> void:
		_run_chengdu_main_act(aid, true)
	)
	_chengdu_chronicle_overlay.side_encounter_requested.connect(func(sq_id: String, enc_id: String, scene_id: String, comp_id: String) -> void:
		_run_chengdu_side_encounter(sq_id, enc_id, scene_id, comp_id)
	)
	_chengdu_chronicle_overlay.side_story_requested.connect(func(sq_id: String, story_id: String) -> void:
		_run_chengdu_side_story(sq_id, story_id)
	)
	_raise_active_overlays()


func _close_chengdu_chronicle_overlay() -> void:
	if is_instance_valid(_chengdu_chronicle_overlay):
		_chengdu_chronicle_overlay.queue_free()
		_chengdu_chronicle_overlay = null


func _run_chengdu_main_act(act_id: String, battle_only := false) -> void:
	var act := ChengduBashuViewsDirector.main_act_by_id(act_id)
	if act.is_empty():
		return
	_close_chengdu_chronicle_overlay()
	var b_kind := str(act.get("battle_kind", "story_only"))
	var launch_battle := func() -> void:
		_ch2_from_campaign = _city_from_campaign and (_session != null)
		if b_kind == "city_chengdu":
			_open_city_battle_trial("chengdu")
		elif b_kind == "ch2_stop":
			_pending_chengdu_post_story_id = str(act.get("post_story_id", ""))
			_launch_ch2_battle(str(act.get("ch2_stop_id", "")), "")
		elif b_kind == "bashu_view":
			_launch_bashu_view_battle(str(act.get("view_id", "")))
	# The journey arrival and 成都志第一幕 share one scene. After arrival,
	# both entry points lead to the escort, never a second arrival settlement.
	if act_id == "cd_main_1" and _city_from_campaign and _session is Chapter1Session and (_session as Chapter1Session).is_journey_mode():
		if bool(_session.state.flags.get("journey_chengdu_arrived", false)):
			launch_battle.call()
		else:
			_set_status("先在问天剑坛试锋、辞别师门，再来万里桥护船。", false)
		return
	if battle_only and b_kind != "story_only":
		launch_battle.call()
		return
	var story_id := str(act.get("story_scene_id", ""))
	if story_id.is_empty():
		launch_battle.call()
		return
	if b_kind == "bashu_view":
		_open_bashu_view_story(str(act.get("view_id", "")), "")
		return
	_open_story_theatre(story_id, func() -> void:
		ChengduBashuViewsDirector.record_main_act_story(act_id)
		if b_kind == "story_only":
			ChengduBashuViewsDirector.record_main_act_battle(act_id)
			var is_free := (not _city_from_campaign) or (_session == null)
			var st_m: Dictionary = {} if is_free or _session == null else (_session.get("state") as Dictionary)
			Chapter1BuildSystem.add_stat(st_m, "silver", 120, is_free or st_m.is_empty())
			Chapter1BuildSystem.add_stat(st_m, "reputation", 30, is_free or st_m.is_empty())
			_set_status("★ 成都五幕主线终章「%s」圆满！获赏 120 钱文、声望 +30！" % str(act.get("title", "")), false)
			_sync_chengdu_quest_ui()
		else:
			launch_battle.call()
	)


func _run_chengdu_side_encounter(sq_id: String, enc_id: String, scene_id: String, comp_id: String) -> void:
	_close_chengdu_chronicle_overlay()
	var is_free := (not _city_from_campaign) or (_session == null)
	_open_stroll_encounter(comp_id, is_free, scene_id, enc_id)
	var _unused := sq_id


func _run_chengdu_side_story(sq_id: String, story_id: String) -> void:
	_close_chengdu_chronicle_overlay()
	_open_story_theatre(story_id, func() -> void:
		ChengduBashuViewsDirector.record_side_done(sq_id)
		var is_free := (not _city_from_campaign) or (_session == null)
		var st_s: Dictionary = {} if is_free or _session == null else (_session.get("state") as Dictionary)
		Chapter1BuildSystem.add_stat(st_s, "mood", 8, is_free or st_s.is_empty())
		Chapter1BuildSystem.add_stat(st_s, "silver", 30, is_free or st_s.is_empty())
		_set_status("★ 完成成都支线「%s」：心境 +8、赏银 +30！" % str(ChengduBashuViewsDirector.side_quest_by_id(sq_id).get("title", "")), false)
		_sync_chengdu_quest_ui()
	)


func _open_bashu_view_story(view_id: String, backdrop_path: String = "") -> void:
	var item := ChengduBashuViewsDirector.view_by_id(view_id)
	if item.is_empty():
		return
	var scenic_id := str(item.get("stage_id", "stage_chengdu_wanli"))
	if not CityPackStreamer.is_stage_plate_ready(scenic_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, scenic_id, _theme_resource, func() -> void: _open_bashu_view_story(view_id, backdrop_path))
		return
	_close_chengdu_chronicle_overlay()
	var bd := backdrop_path.strip_edges()
	if bd.is_empty() and is_instance_valid(_active_city_host) and _active_city_host.has_method("resolve_scene_backdrop"):
		bd = str(_active_city_host.call("resolve_scene_backdrop", str(item.get("scene_id", ""))))
	_pending_bashu_backdrop = bd
	var story_sid := str(item.get("story_scene_id", ""))
	_open_story_theatre(story_sid, func() -> void:
		var rec := ChengduBashuViewsDirector.record_story_done(view_id)
		var is_free := (not _city_from_campaign) or (_session == null)
		var st_reward: Dictionary = {} if is_free or _session == null else (_session.get("state") as Dictionary)
		if bool(rec.get("first_time", false)):
			var comp := str(item.get("companion_id", "hongying"))
			Chapter1BuildSystem.add_stat(st_reward, Chapter1BuildSystem.companion_affinity_key(comp), 5, is_free or st_reward.is_empty())
			Chapter1BuildSystem.add_stat(st_reward, "silver", 25, is_free or st_reward.is_empty())
			var msg := "★ 阅览巴蜀十景「%s」剧情，获赏 25 钱文、%s情义 +5！" % [str(item.get("name", "")), str(item.get("companion_name", "祝红缨"))]
			if bool(rec.get("grand_unlocked", false)):
				Chapter1BuildSystem.add_stat(st_reward, "silver", 300, is_free or st_reward.is_empty())
				msg = "★ 遍游巴蜀十景、阅战皆全！解锁称号「锦官寻芳客」与 300 钱文赏银！"
			elif not is_free and _store != null and _session != null and bool(_session.call("can_save")):
				_store.call("save_session", _session)
			_set_status(msg, false)
		_sync_chengdu_quest_ui()
		_launch_bashu_view_battle(view_id)
	)


func _launch_bashu_view_battle(view_id: String) -> void:
	if is_instance_valid(_formation):
		return
	var item := ChengduBashuViewsDirector.view_by_id(view_id)
	if item.is_empty():
		return
	_close_chengdu_chronicle_overlay()
	var pack := _current_pack() if (_city_from_campaign and _session != null) else _featured_pack()
	if pack.is_empty():
		return
	var is_free := (not _city_from_campaign) or (_session == null)
	var st: Dictionary = {} if is_free else _snapshot()
	var board := ChengduBashuViewsDirector.make_battle_board(pack, view_id, st, is_free)
	if board == null:
		return
	board.set_meta("spar_id", "bashu_view_" + view_id)
	_last_battle_launch = {"kind": "bashu_view", "view_id": view_id, "is_free": is_free}
	_human_duel_formal = not is_free
	var view := WoodenView.new()
	view.name = "BashuViewBattle"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	var scenic_id := str(item.get("stage_id", "stage_chengdu_wanli"))
	if not CityPackStreamer.is_stage_plate_ready(scenic_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, scenic_id, _theme_resource, func() -> void: _launch_bashu_view_battle(view_id))
		return
	_apply_scenic_stage_to_view(view, scenic_id)
	view.courtyard_hour = str(item.get("hour", "申时"))
	view.setup(board)
	view.closed.connect(_on_bashu_view_battle_closed.bind(view, board, view_id))
	_formation = view
	if is_instance_valid(_active_city_host):
		_active_city_host.hide()
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	var b_title := str(item.get("battle_title", str(item.get("name", "")) + " · 巴蜀试剑"))
	view.set_meta("battle_title_prefix", b_title)
	view.set_meta("music_suite", str(item.get("music_suite", "chengdu_jinjiang_breeze")))
	if view._title_label != null:
		view._title_label.text = b_title
	var stg := view._field as CourtyardHumanStage
	if stg != null and stg.has_method("set_courtyard_weather"):
		stg.call("set_courtyard_weather", str(item.get("weather", "clear")))
	_sync_music_suite()
	_fade_in_control(view, 0.22)
	call_deferred("_auto_start_puzzle_manual_mode", view)


func _on_bashu_view_battle_closed(view: WoodenView, board: WoodenSession.WoodenFormation, view_id: String) -> void:
	if _formation != view:
		return
	var is_free := (not _city_from_campaign) or (_session == null)
	if str(board.outcome) in ["胜", "victory"]:
		var item := ChengduBashuViewsDirector.view_by_id(view_id)
		var rec := ChengduBashuViewsDirector.record_battle_win(view_id)
		var st_win: Dictionary = {} if is_free or _session == null else (_session.get("state") as Dictionary)
		var sum_w := rec.get("summary", {}) as Dictionary
		if bool(rec.get("first_time", false)):
			_reward_battle_win(is_free, 60)
			Chapter1BuildSystem.add_stat(st_win, "sword", 2, is_free or st_win.is_empty())
			var msg := "★ 首破巴蜀十景「%s」试剑（%d/10），获赏 60 钱文、剑术 +2！" % [str(item.get("name", "")), int(sum_w.get("battles_done", 0))]
			if bool(rec.get("grand_unlocked", false)):
				Chapter1BuildSystem.add_stat(st_win, "silver", 300, is_free or st_win.is_empty())
				msg = "★ 遍游巴蜀十景、阅战皆全！解锁称号「锦官寻芳客」与 300 钱文赏银！"
			_set_status(msg, false)
		else:
			_reward_battle_win(is_free, 20)
			_set_status("再胜巴蜀十景「%s」试剑（20 钱文）！" % str(item.get("name", "")), false)
		if not is_free and _session is Chapter1Session:
			var cd_fl: Dictionary = (_session as Chapter1Session).state.get("flags", {}) as Dictionary
			var cd_fk := "bashu_view_" + view_id + "_won"
			if cd_fl.has(cd_fk):
				cd_fl[cd_fk] = true
			if view_id == "brocade_guild":
				if cd_fl.has("companion_ally_hua_qianluo"):
					cd_fl["companion_ally_hua_qianluo"] = true
				Chapter1BuildSystem.get_sandbox_flags()["companion_ally_hua_qianluo"] = true
			if bool(rec.get("first_time", false)) and (_session as Chapter1Session).chronicle_ledger != null:
				(_session as Chapter1Session).chronicle_ledger.call("record", "ev_scenic_cd_" + view_id, 4, "巴蜀十景", "胜出「%s」。" % str(item.get("name", view_id)), {"view_id": view_id})
				(_session as Chapter1Session).save_narrative_sidecar()
		if not is_free and _store != null and _session != null and bool(_session.call("can_save")):
			_store.call("save_session", _session)
		if view_id == "wuhou_shrine":
			ChengduBashuViewsDirector.record_main_act_battle("cd_main_3")
	_close_formation()
	if is_instance_valid(_active_city_host):
		_active_city_host.show()
		if _active_city_host.has_method("_render"):
			_active_city_host.call("_render")
		_sync_city_journey_banner()
	elif is_instance_valid(_ch2_overlay):
		_ch2_overlay.show()
		var st_cd2 := _snapshot() if (not is_free and _session != null) else {}
		var fl_cd2: Dictionary = st_cd2.get("flags", {}) if (not is_free and _session != null) else Chapter1BuildSystem.get_sandbox_flags()
		_ch2_overlay.present(Chapter2Director.load_progress(), Chapter1BuildSystem.compute_combat_profile(st_cd2, is_free), is_free, _theme_resource, fl_cd2, "", st_cd2)
		_raise_active_overlays()
	_render()
	_sync_chengdu_quest_ui()


func _apply_scenic_stage_to_view(view: WoodenView, scenic_id: String) -> void:
	view.set_meta("scenic_stage_id", scenic_id)
	match scenic_id:
		"stage_chengdu_wanli":
			view.stage_script = ChengduWanliHd2dStage
		"stage_hangzhou_westlake":
			view.stage_script = HangzhouWestLakeHd2dStage
		"stage_wentian_altar", "stage_cangxuan_altar":
			view.stage_script = WentianBossHd2dStage
		_:
			view.stage_script = WuxiaScenicBattleStage


const SCENIC_STAGE_STORY_MAP: Dictionary = {
	"stage_shushan_cangjing": {"kind": "shushan_spar", "story_id": "story_shushan_cangjing", "target_id": "spar_cangjing_pavilion", "matchup_label": "对手：司徒清墨 × 叶知闲"},
	"stage_shushan_jianzhong": {"kind": "shushan_spar", "story_id": "story_shushan_jianzhong", "target_id": "spar_jianzhong_cliff", "matchup_label": "对手：厉苍崖 × 残剑灵"},
	"stage_shushan_waterfall": {"kind": "shushan_spar", "story_id": "story_shushan_waterfall", "target_id": "spar_waterfall_pool", "matchup_label": "对手：苍澜客 × 分水剑"},
	"stage_shushan_snow_peak": {"kind": "shushan_spar", "story_id": "story_shushan_snow_peak", "target_id": "spar_snow_stargaze", "matchup_label": "对手：玄霄 × 余观涛"},
	"stage_shushan_alchemy": {"kind": "shushan_spar", "story_id": "story_shushan_alchemy", "target_id": "spar_alchemy_court", "matchup_label": "对手：赤松子 × 司火师"},
	"stage_chengdu_brocade": {"kind": "bashu_view", "story_id": "story_bashu_brocade_guild", "target_id": "brocade_guild", "matchup_label": "对手：花千络 × 快刀手"},
	"stage_chengdu_wuhou": {"kind": "bashu_view", "story_id": "story_bashu_wuhou_shrine", "target_id": "wuhou_shrine", "matchup_label": "对手：陆沉舟 × 刀卫"},
	"stage_chengdu_caotang": {"kind": "bashu_view", "story_id": "story_bashu_dufu_caotang", "target_id": "dufu_caotang", "matchup_label": "对手：裴清辞 × 问诗生"},
	"stage_chengdu_qingyang": {"kind": "bashu_view", "story_id": "story_bashu_qingyang_palace", "target_id": "qingyang_palace", "matchup_label": "对手：玄霄 × 护坛道人"},
	"stage_chengdu_xuetao": {"kind": "bashu_view", "story_id": "story_bashu_xue_tao_river", "target_id": "xue_tao_river", "matchup_label": "对手：莫笑生 × 弦音卫"},
	"stage_hangzhou_lotus_yard": {"kind": "westlake_view", "story_id": "story_westlake_lotus_yard", "target_id": "lotus_yard", "matchup_label": "对手：柳千盏 × 暗弓客"},
	"stage_hangzhou_autumn_moon": {"kind": "westlake_view", "story_id": "story_westlake_autumn_moon", "target_id": "autumn_moon", "matchup_label": "对手：谢清秋 × 玉箫客"},
	"stage_hangzhou_huagang": {"kind": "westlake_view", "story_id": "story_westlake_huagang", "target_id": "huagang", "matchup_label": "对手：沈秋水 × 追枫徒"},
	"stage_hangzhou_leifeng": {"kind": "westlake_view", "story_id": "story_westlake_leifeng", "target_id": "leifeng", "matchup_label": "对手：萧止戈 × 铁盾卫"},
	"stage_hangzhou_three_pools": {"kind": "westlake_view", "story_id": "story_westlake_three_pools", "target_id": "three_pools", "matchup_label": "对手：莫笑生 × 镜月使"},
}


func open_scenic_stage_story_and_battle(stage_id: String) -> void:
	if is_instance_valid(_formation):
		return
	if not SCENIC_STAGE_STORY_MAP.has(stage_id):
		open_scenic_battle_stage(stage_id)
		return
	if not CityPackStreamer.is_stage_plate_ready(stage_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, stage_id, _theme_resource, func() -> void: open_scenic_stage_story_and_battle(stage_id))
		return
	if is_instance_valid(_ten_stages_overlay):
		_ten_stages_overlay.hide()
	var info: Dictionary = SCENIC_STAGE_STORY_MAP[stage_id] as Dictionary
	var kind := str(info.get("kind", ""))
	var story_id := str(info.get("story_id", ""))
	var target_id := str(info.get("target_id", ""))
	var plate_cfg: Dictionary = WuxiaScenicBattleStage.PAINTED_STAGE_PLATES.get(stage_id, {}) as Dictionary
	var plate_path := str(plate_cfg.get("plate", ""))
	match kind:
		"shushan_spar":
			_open_story_theatre(story_id, func() -> void: _open_shushan_spar_battle(target_id, _session == null))
		"bashu_view":
			_open_bashu_view_story(target_id, plate_path)
		"westlake_view":
			_open_westlake_view_story(target_id, plate_path)
		_:
			open_scenic_battle_stage(stage_id)


func _open_ten_stages_gallery() -> void:
	if is_instance_valid(_formation) or _input_busy or not _confirmation.is_empty():
		return
	if not is_instance_valid(_ten_stages_overlay):
		var ov := PanelContainer.new()
		ov.name = "TenStagesSelectorOverlay"
		ov.z_index = 60
		ov.theme = _theme_resource
		ov.anchor_left = 0.5
		ov.anchor_top = 0.5
		ov.anchor_right = 0.5
		ov.anchor_bottom = 0.5
		ov.offset_left = -540.0
		ov.offset_top = -310.0
		ov.offset_right = 540.0
		ov.offset_bottom = 310.0
		ov.add_theme_stylebox_override("panel", _panel_style(Color("#19211d"), Color("#d6b264"), 10, 2, 18))
		add_child(ov)

		var root := VBoxContainer.new()
		root.add_theme_constant_override("separation", 12)
		ov.add_child(root)

		var hdr := HBoxContainer.new()
		hdr.add_theme_constant_override("separation", 12)
		root.add_child(hdr)
		var ttl := _make_label("名景演武台 · 29座匠心 3D 战境", 22, Color("#f7dc88"), false)
		ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hdr.add_child(ttl)
		hdr.add_child(_make_label("全系 3D 琉璃屋檐 / 青石法线 / 水云着色器实景演武", 15, Color("#9ec8b6"), false))
		var close_b := Button.new()
		close_b.name = "CloseTenStagesGalleryBtn"
		close_b.text = "返回封面"
		close_b.custom_minimum_size = Vector2(96, 36)
		close_b.pressed.connect(func() -> void: ov.hide())
		hdr.add_child(close_b)

		var g_scroll := ScrollContainer.new()
		g_scroll.name = "TenStagesScroll"
		g_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		g_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		root.add_child(g_scroll)

		var grid := GridContainer.new()
		grid.name = "TenStagesGrid"
		grid.columns = 2
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 10)
		g_scroll.add_child(grid)

		for idx in WuxiaScenicBattleStage.STAGE_CATALOG.size():
			var item: Dictionary = WuxiaScenicBattleStage.STAGE_CATALOG[idx]
			var sid := str(item.get("id", "stage_pine_cliff"))
			var sname := str(item.get("name", ""))
			var sub := str(item.get("subtitle", ""))
			var reg := str(item.get("region", ""))
			var wtag := str(item.get("weather_tag", ""))
			var acc := Color(str(item.get("accent", "#9edbb8")))

			var row := HBoxContainer.new()
			row.name = "TenStageRow_%s" % sid
			row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.size_flags_vertical = Control.SIZE_EXPAND_FILL
			row.add_theme_constant_override("separation", 6)
			grid.add_child(row)

			var btn := Button.new()
			btn.name = "TenStageBtn_%s" % sid
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
			btn.custom_minimum_size = Vector2(360 if SCENIC_STAGE_STORY_MAP.has(sid) else 460, 88)
			btn.text = ""
			btn.add_theme_stylebox_override("normal", _panel_style(Color("#222d28"), acc.darkened(0.25), 7, 1, 10))
			btn.add_theme_stylebox_override("hover", _panel_style(Color("#2d3e36"), acc, 7, 2, 10))
			var bound_id := sid
			btn.pressed.connect(func() -> void: open_scenic_battle_stage(bound_id))
			row.add_child(btn)

			var vb := VBoxContainer.new()
			vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
			vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			vb.add_theme_constant_override("separation", 4)
			btn.add_child(vb)

			var top_row := HBoxContainer.new()
			top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			vb.add_child(top_row)
			var n_lbl := _make_label("%02d. %s" % [idx + 1, sname], 18, acc.lightened(0.18), false)
			n_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			top_row.add_child(n_lbl)
			top_row.add_child(_make_label("[%s · %s]" % [reg, wtag], 14, Color("#dfd6ba"), false))

			var sub_line := sub + "    ▶ 直接演武"
			if SCENIC_STAGE_STORY_MAP.has(sid):
				sub_line = str((SCENIC_STAGE_STORY_MAP[sid] as Dictionary).get("matchup_label", sub)) + "    ▶ 直接演武"
			var s_lbl := _make_label(sub_line, 14, Color("#c9d5cd"), false)
			s_lbl.clip_text = true
			vb.add_child(s_lbl)

			if SCENIC_STAGE_STORY_MAP.has(sid):
				var sb := Button.new()
				sb.name = "TenStageStoryBtn_%s" % sid
				sb.custom_minimum_size = Vector2(92, 88)
				sb.size_flags_vertical = Control.SIZE_EXPAND_FILL
				sb.text = "📜 剧情\n试剑"
				sb.add_theme_font_size_override("font_size", 14)
				sb.add_theme_color_override("font_color", Color("#ffe9a8"))
				sb.add_theme_stylebox_override("normal", _panel_style(Color("#3a2f1f"), Color("#d6b264"), 7, 1, 8))
				sb.add_theme_stylebox_override("hover", _panel_style(Color("#4f3e26"), Color("#ffe29a"), 7, 2, 8))
				sb.pressed.connect(func() -> void: open_scenic_stage_story_and_battle(bound_id))
				row.add_child(sb)

		_ten_stages_overlay = ov
	_ten_stages_overlay.show()
	_ten_stages_overlay.move_to_front()


func open_scenic_battle_stage(stage_id: String) -> void:
	if is_instance_valid(_formation):
		return
	if not CityPackStreamer.is_stage_plate_ready(stage_id):
		CityPackStreamer.ensure_stage_plate_loaded(self, stage_id, _theme_resource, func() -> void: open_scenic_battle_stage(stage_id))
		return
	if is_instance_valid(_ten_stages_overlay):
		_ten_stages_overlay.hide()
	var pack := _featured_pack()
	if pack.is_empty():
		return
	var meta := WuxiaScenicBattleStage.catalog_entry(stage_id)
	var helper := Chapter1Session.new()
	var board: WoodenSession.WoodenFormation = null
	match stage_id:
		"stage_wentian_altar":
			board = helper.make_wentian_boss_practice(pack)
		"stage_chengdu_wanli":
			board = helper.make_city_battle_board(pack, "chengdu", true)
		"stage_hangzhou_westlake":
			board = helper.make_city_battle_board(pack, "hangzhou", true)
		"stage_market_street":
			board = helper.make_shushan_spar_board(pack, "spar_market_brawl", true)
		"stage_bamboo_pavilion":
			board = helper.make_shushan_spar_board(pack, "spar_bamboo_duel", true)
		"stage_tingyu_rain":
			board = helper.make_shushan_spar_board(pack, "tourney_round_1", true)
		"stage_autumn_arena":
			board = helper.make_shushan_spar_board(pack, "tourney_round_2", true)
		"stage_qingcheng_gate":
			board = helper.make_shushan_spar_board(pack, "spar_rival_duel", true)
		"stage_century_music_square":
			board = ShushanSandboxArenaDirector.make_music_square_practice_board(pack, "tinglan", {})
		"stage_tianheng_summit":
			board = Chapter2Director.make_ch2_board("ch2_tianheng_summit", {}, true)
		"stage_north_pass_snow":
			board = Chapter3AssemblyDirector.make_ch3_board(pack, "ch3_north_pass_finale", {}, true, true)
		"stage_shushan_cangjing":
			board = helper.make_shushan_spar_board(pack, "spar_cangjing_pavilion", true)
		"stage_shushan_jianzhong":
			board = helper.make_shushan_spar_board(pack, "spar_jianzhong_cliff", true)
		"stage_shushan_waterfall":
			board = helper.make_shushan_spar_board(pack, "spar_waterfall_pool", true)
		"stage_shushan_snow_peak":
			board = helper.make_shushan_spar_board(pack, "spar_snow_stargaze", true)
		"stage_shushan_alchemy":
			board = helper.make_shushan_spar_board(pack, "spar_alchemy_court", true)
		"stage_chengdu_brocade":
			board = ChengduBashuViewsDirector.make_battle_board(pack, "brocade_guild", {}, true)
		"stage_chengdu_wuhou":
			board = ChengduBashuViewsDirector.make_battle_board(pack, "wuhou_shrine", {}, true)
		"stage_chengdu_caotang":
			board = ChengduBashuViewsDirector.make_battle_board(pack, "dufu_caotang", {}, true)
		"stage_chengdu_qingyang":
			board = ChengduBashuViewsDirector.make_battle_board(pack, "qingyang_palace", {}, true)
		"stage_chengdu_xuetao":
			board = ChengduBashuViewsDirector.make_battle_board(pack, "xue_tao_river", {}, true)
		"stage_hangzhou_lotus_yard":
			board = WestLakeTenViewsDirector.make_battle_board(pack, "lotus_yard", {}, true)
		"stage_hangzhou_autumn_moon":
			board = WestLakeTenViewsDirector.make_battle_board(pack, "autumn_moon", {}, true)
		"stage_hangzhou_huagang":
			board = WestLakeTenViewsDirector.make_battle_board(pack, "huagang", {}, true)
		"stage_hangzhou_leifeng":
			board = WestLakeTenViewsDirector.make_battle_board(pack, "leifeng", {}, true)
		"stage_hangzhou_three_pools":
			board = WestLakeTenViewsDirector.make_battle_board(pack, "three_pools", {}, true)
		_:
			board = helper.make_shushan_spar_board(pack, "spar_pine_cliff", true)
	if board == null:
		return

	_last_battle_launch = {"kind": "scenic", "stage_id": stage_id, "is_free": true}
	_human_duel_formal = false
	var view := WoodenView.new()
	view.name = "ScenicBattleStageView"
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	_apply_scenic_stage_to_view(view, stage_id)
	view.courtyard_hour = str(meta.get("hour", "辰时"))
	view.setup(board)
	view.closed.connect(_close_formation)
	_formation = view
	if is_instance_valid(_screen):
		_screen.hide()
	add_child(view)
	_decorate_courtyard_human_view(view, board, false)
	var title_txt := "%s · 3D演武" % str(meta.get("name", "十景演武"))
	view.set_meta("battle_title_prefix", title_txt)
	view.set_meta("music_suite", str(meta.get("music_suite", "sword_skirmish")))
	if view._title_label != null:
		view._title_label.text = title_txt
	_sync_music_suite()


func _mount_scenic_terrain_and_tour_ui(view: WoodenView, scenic: WuxiaScenicBattleStage, show_tour_switcher: bool) -> void:
	if not is_instance_valid(view) or not is_instance_valid(scenic):
		return
	var dep_panel := PanelContainer.new()
	dep_panel.name = "DeploymentTerrainPanel"
	dep_panel.theme = _theme_resource
	dep_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dep_panel.anchor_left = 0.0
	dep_panel.anchor_right = 0.0
	dep_panel.offset_left = 14.0
	dep_panel.offset_top = 46.0
	view.add_child(dep_panel)
	var dep_lbl := _make_label("", 15, Color("#aef8e2"), false)
	dep_lbl.name = "DeploymentTerrainLabel"
	dep_panel.add_child(dep_lbl)

	var mc := view.get_node_or_null("Hd2dManualTacticsController")
	if mc != null:
		dep_panel.visible = not bool(mc.get("manual_mode"))
		if mc.has_signal("manual_mode_changed"):
			mc.connect("manual_mode_changed", func(on: bool) -> void:
				if is_instance_valid(dep_panel):
					dep_panel.visible = not on
			)

	var tour_lbl: Label = null
	if show_tour_switcher:
		var tour_bar := PanelContainer.new()
		tour_bar.name = "ScenicTourBar"
		tour_bar.theme = _theme_resource
		tour_bar.anchor_left = 0.0
		tour_bar.anchor_right = 0.0
		tour_bar.offset_left = 14.0
		tour_bar.offset_top = 120.0
		tour_bar.add_theme_stylebox_override("panel", _panel_style(Color(0.97, 0.95, 0.91, 0.84), Color(0.58, 0.66, 0.62, 0.62), 10, 1, 6))
		view.add_child(tour_bar)

		var sync_tour_vis := func() -> void:
			if not is_instance_valid(tour_bar) or not is_instance_valid(view):
				return
			var running_now := bool(view.get("_running"))
			var is_manual := mc == null or bool(mc.get("manual_mode"))
			tour_bar.visible = not (running_now and not is_manual)
		if mc != null and mc.has_signal("manual_mode_changed"):
			mc.connect("manual_mode_changed", func(_on: bool) -> void: sync_tour_vis.call())
		if view._start != null:
			view._start.pressed.connect(func() -> void: sync_tour_vis.call_deferred())
		if view._field != null and view._field.has_signal("beat_finished"):
			view._field.beat_finished.connect(func() -> void: sync_tour_vis.call_deferred())
		sync_tour_vis.call()

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		tour_bar.add_child(row)

		var prev_btn := Button.new()
		prev_btn.name = "ScenicPrevStageBtn"
		prev_btn.text = "← 上一景"
		prev_btn.focus_mode = Control.FOCUS_NONE
		prev_btn.add_theme_font_size_override("font_size", 15)
		prev_btn.add_theme_color_override("font_color", Color("#1c4738"))
		prev_btn.add_theme_color_override("font_hover_color", Color("#102f25"))
		prev_btn.add_theme_stylebox_override("normal", _panel_style(Color(0.97, 0.95, 0.91, 0.78), Color(0.58, 0.66, 0.62, 0.62), 10, 1, 4))
		prev_btn.add_theme_stylebox_override("hover", _panel_style(Color(0.87, 0.94, 0.90, 0.88), Color(0.40, 0.60, 0.52, 0.74), 10, 1, 4))
		row.add_child(prev_btn)

		tour_lbl = _make_label("", 15, Color("#6e4f1d"), false)
		tour_lbl.name = "ScenicStageTitleLbl"
		row.add_child(tour_lbl)

		var next_btn := Button.new()
		next_btn.name = "ScenicNextStageBtn"
		next_btn.text = "下一景 ▶"
		next_btn.focus_mode = Control.FOCUS_NONE
		next_btn.add_theme_font_size_override("font_size", 15)
		next_btn.add_theme_color_override("font_color", Color("#1c4738"))
		next_btn.add_theme_color_override("font_hover_color", Color("#102f25"))
		next_btn.add_theme_stylebox_override("normal", _panel_style(Color(0.97, 0.95, 0.91, 0.78), Color(0.58, 0.66, 0.62, 0.62), 10, 1, 4))
		next_btn.add_theme_stylebox_override("hover", _panel_style(Color(0.87, 0.94, 0.90, 0.88), Color(0.40, 0.60, 0.52, 0.74), 10, 1, 4))
		row.add_child(next_btn)

		var weather_q := Button.new()
		weather_q.name = "ScenicWeatherQuickBtn"
		weather_q.text = "换时辰"
		weather_q.focus_mode = Control.FOCUS_NONE
		weather_q.add_theme_font_size_override("font_size", 15)
		weather_q.add_theme_color_override("font_color", Color("#1c4738"))
		weather_q.add_theme_color_override("font_hover_color", Color("#102f25"))
		weather_q.add_theme_stylebox_override("normal", _panel_style(Color(0.88, 0.95, 0.91, 0.82), Color(0.46, 0.65, 0.57, 0.70), 10, 1, 4))
		weather_q.add_theme_stylebox_override("hover", _panel_style(Color(0.83, 0.93, 0.88, 0.92), Color(0.36, 0.56, 0.48, 0.80), 10, 1, 4))
		weather_q.pressed.connect(func() -> void:
			if is_instance_valid(scenic):
				scenic.cycle_courtyard_weather()
		)
		row.add_child(weather_q)

		var step_fn := func(delta_idx: int) -> void:
			if not is_instance_valid(scenic):
				return
			var cur_id := str(scenic.get("scenic_stage_id"))
			var cur_idx := 0
			for ci in WuxiaScenicBattleStage.STAGE_CATALOG.size():
				if str((WuxiaScenicBattleStage.STAGE_CATALOG[ci] as Dictionary).get("id", "")) == cur_id:
					cur_idx = ci
					break
			var next_idx := posmod(cur_idx + delta_idx, WuxiaScenicBattleStage.STAGE_CATALOG.size())
			var next_meta: Dictionary = WuxiaScenicBattleStage.STAGE_CATALOG[next_idx]
			var next_id := str(next_meta.get("id", "stage_pine_cliff"))
			var apply_switch := func() -> void:
				if not is_instance_valid(scenic) or not is_instance_valid(view):
					return
				scenic.switch_scenic_stage(next_id)
				view.set_meta("scenic_stage_id", next_id)
				_sync_companion_court_line(view)
				var prefix := "%s · 3D演武" % str(next_meta.get("name", "名景演武"))
				view.set_meta("battle_title_prefix", prefix)
				view.set_meta("music_suite", str(next_meta.get("music_suite", "sword_skirmish")))
				if view._title_label != null:
					view._title_label.text = prefix
				_sync_music_suite()
				if mc != null and mc.has_signal("hud_changed"):
					mc.emit_signal("hud_changed")
			if not CityPackStreamer.is_stage_plate_ready(next_id):
				CityPackStreamer.ensure_stage_plate_loaded(self, next_id, _theme_resource, apply_switch)
			else:
				apply_switch.call()
		prev_btn.pressed.connect(func() -> void: step_fn.call(-1))
		next_btn.pressed.connect(func() -> void: step_fn.call(1))

	var sync_terrain_ui := func(_sid: String = "", _meta: Dictionary = {}) -> void:
		if not is_instance_valid(scenic):
			return
		var sid_now := str(scenic.get("scenic_stage_id"))
		var tspec := scenic.get_terrain_spec()
		var tc := Color(str(tspec.get("color", "#7ef2d4")))
		if is_instance_valid(dep_panel) and is_instance_valid(dep_lbl):
			var d_st := _panel_style(Color(0.93, 0.96, 0.94, 0.78), Color(0.50, 0.68, 0.61, 0.68), 10, 1, 6)
			d_st.content_margin_left = 14
			d_st.content_margin_right = 14
			dep_panel.add_theme_stylebox_override("panel", d_st)
			dep_lbl.add_theme_color_override("font_color", Color("#1c4738"))
			dep_lbl.text = "◆ %s：%s" % [str(tspec.get("title", "")), str(tspec.get("short_rule", ""))]
		if is_instance_valid(tour_lbl):
			var idx_found := 0
			for si in WuxiaScenicBattleStage.STAGE_CATALOG.size():
				if str((WuxiaScenicBattleStage.STAGE_CATALOG[si] as Dictionary).get("id", "")) == sid_now:
					idx_found = si
					break
			var cat_item := WuxiaScenicBattleStage.catalog_entry(sid_now)
			tour_lbl.text = "名景巡览 %02d/%02d · %s" % [idx_found + 1, WuxiaScenicBattleStage.STAGE_CATALOG.size(), str(cat_item.get("region", ""))]
	scenic.scenic_stage_changed.connect(sync_terrain_ui)
	sync_terrain_ui.call()


class _MoveHotkeyListener extends Node:
	var hotkey_actions: Dictionary = {}

	func _unhandled_key_input(event: InputEvent) -> void:
		if not (event is InputEventKey):
			return
		var ke := event as InputEventKey
		if not ke.pressed or ke.echo or ke.ctrl_pressed or ke.alt_pressed or ke.meta_pressed:
			return
		var p := get_parent()
		if p != null and bool(p.get("_running")):
			var mc := p.get_node_or_null("Hd2dManualTacticsController")
			if mc != null and bool(mc.get("manual_mode")) and ke.keycode not in [KEY_M, KEY_N]:
				return
		if hotkey_actions.has(ke.keycode):
			var fn: Callable = hotkey_actions[ke.keycode]
			if fn.is_valid():
				var vp := get_viewport() if is_inside_tree() else null
				if vp != null and vp.is_inside_tree():
					vp.set_input_as_handled()
				fn.call()

