extends SceneTree

## Run with an isolated XDG_DATA_HOME. Only synthetic journey states are exercised.
const Main := preload("res://scenes/chapter1.tscn")
const Host := preload("res://scripts/chapter1/chapter1_chengdu_host_view.gd")
const Book := preload("res://scripts/chapter1/chapter1_save_overlay.gd")
const Director := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const Journal := preload("res://scripts/chapter1/chengdu_chronicle_overlay.gd")
var checks := 0
var failures := 0
var viewport: SubViewport


func _init() -> void:
	call_deferred("_run")


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func _settle() -> void:
	for i in 6:
		await process_frame


func _click(button: Button) -> void:
	var point := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	viewport.push_input(motion, true)
	await process_frame
	var target := viewport.gui_get_hovered_control()
	_check(target == button, "Expected %s at %s but hovered %s" % [button.name, point, target])
	for held: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = point
		click.global_position = point
		click.pressed = held
		viewport.push_input(click, true)
		await process_frame
	await _settle()


func _snapshot(ten: bool) -> Dictionary:
	return {
		"scene": "shanxia_town", "stats": {"silver": 208},
		"flags": {
			"journey_mode": true, "campaign_ten_chapter": ten, "ch0_completed": ten,
			"journey_initiated": true, "courtyard_human_won": true, "ch2_workshop_resolved": ten,
			"wentian_boss_won": true, "journey_departed_shushan": true,
			"wentian_clue_found": ten, "ch3_fengliu_knife_found": ten,
			"journey_chengdu_arrived": true, "journey_in_chengdu": true,
		},
	}


func _check_layout(host: Control, size: Vector2i) -> void:
	viewport.size = size
	await _settle()
	var vp := viewport.get_visible_rect()
	var banner := host.get_node("CampaignCityBanner") as Control
	var pill := host.get_node("CityCompanionBanterPill") as Control
	var tools := host.find_child("CityTools", true, false) as Control
	for panel in [banner, pill, tools]:
		_check(panel.is_visible_in_tree() and vp.encloses(panel.get_global_rect()), "%s outside %s: %s" % [panel.name, size, panel.get_global_rect()])
	_check(not banner.get_global_rect().intersects(pill.get_global_rect()), "banner and companion overlap at %s: %s %s" % [size, banner.get_global_rect(), pill.get_global_rect()])
	_check(not tools.get_global_rect().intersects(pill.get_global_rect()), "companion blocks tools at %s" % size)
	for button: Button in banner.find_children("*", "Button", true, false):
		_check(banner.get_global_rect().encloses(button.get_global_rect()), "%s outside banner at %s" % [button.name, size])
	if size.x >= 1152:
		_check(pill.get_global_rect().position.x >= size.x - 448, "companion leaves center aisle at %s" % size)
	var next := banner.find_child("BannerNextBattleBtn", true, false) as Button
	_check(next.size.y >= 44 and "万里桥护船战" in next.text, "escort hit area at %s" % size)
	await _click(next)
	if size == Vector2i(390, 844):
		await _click(host.ui_control("ChengduMoreToolsButton"))
		var more := host.get_node("ChengduMoreToolsPopover") as Control
		var journal := host.ui_control("CityJournalButton") as Button
		_check(more.is_visible_in_tree() and vp.encloses(more.get_global_rect()), "narrow More fits")
		_check(more.is_ancestor_of(journal) and journal.is_visible_in_tree(), "journal tucked under More")
		_check(more.is_ancestor_of(host.ui_control("ChengduExitHostButton")), "return route remains available")
		await _click(journal)
		_check(not more.visible and not banner.visible, "journal closes More and covers main action")
		await _click(host.ui_control("CitySheetCloseButton"))


func _run() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(1440, 900)
	root.add_child(viewport)
	var host := Host.new()
	host.save_base_dir = "user://test_runs/bridge_hud_%d" % Time.get_ticks_usec()
	host.entered_from_campaign = true
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport.add_child(host)
	await _settle()
	var mode = Main.instantiate()
	mode._mount_city_companion_banner(host, "chengdu", true)
	var actions: Array[String] = []
	var stories: Array[String] = []
	host.journey_action_requested.connect(func(aid: String) -> void: actions.append(aid))
	host.city_story_requested.connect(func(city: String) -> void: stories.append(city))
	var book := Book.new()
	book._pack = {"scenes": {"shanxia_town": {"label": "山下集镇"}}}
	for ten: bool in [true, false]:
		var snap := _snapshot(ten)
		var original := snap.duplicate(true)
		var info: Dictionary = Director.compute_status(snap).chengdu_banner
		var before := info.duplicate(true)
		host.set_journey_banner(info)
		host.set_chengdu_quest_summary({})
		await _settle()
		var summary := book._slot_summary({"snapshot": snap})
		_check("成都 · 万里桥" in summary and "山下集镇" not in summary and "护船" in summary and "208 文" in summary, "arrival summary " + summary)
		_check(info == before and snap == original, "presentation must not change journey state")
		var banner := host.get_node("CampaignCityBanner") as Control
		var text := ""
		for label: Label in banner.find_children("*", "Label", true, false):
			text += label.text
		for term: String in ["船家", "货船", "唐震", "弓手", "松院", "问天", "轰天雷"]:
			_check(term in text, "missing " + term)
		_check(banner.find_children("BannerScenicBtn_*", "Button", true, false).size() == 5, "five scenic actions")
		_check(not host._main_quest_bar.visible and not host.ui_control("ChengduBattleTrialButton").visible, "one primary escort shortcut")
		_check(host.ui_control("ChengduChronicleButton").is_visible_in_tree(), "journal still reachable")
		var dims := [Vector2i(1440, 900), Vector2i(960, 600), Vector2i(844, 390), Vector2i(390, 844), Vector2i(360, 800), Vector2i(320, 720), Vector2i(1152, 720)]
		actions.clear()
		for size: Vector2i in dims:
			await _check_layout(host, size)
		_check(actions.size() == dims.size() and actions.count("_journey_city_battle_chengdu") == dims.size(), "escort dispatch: %s" % [actions])
		stories.clear()
		await _click(banner.find_child("BannerCityStoryBtn", true, false))
		_check(stories == ["chengdu"], "optional story action")
		await _click(host.ui_control("CityMapButton"))
		_check(not banner.visible and not host.get_node("CityCompanionBanterPill").visible, "city sheet covers campaign")
		await _click(host.ui_control("CitySheetCloseButton"))
		_check(banner.visible and host.get_node("CityCompanionBanterPill").visible, "close sheet restores campaign")
		host._city_view._show_toast("发现 · 面摊红绳长凳")
		await _settle()
		_check(not host._city_view._toast.get_global_rect().intersects(banner.get_global_rect()), "walking feedback clears banner")
		snap.flags.chengdu_escort_won = true
		snap.flags.heroine_hongying_1_done = true
		host.set_journey_banner(Director.compute_status(snap).chengdu_banner)
		await _settle()
		var after := host.find_child("BannerNextBattleBtn", true, false) as Button
		_check("陆沉舟" in after.text and host._main_quest_bar.visible and host.ui_control("ChengduBattleTrialButton").visible, "after escort")
		_check("结识" not in host.find_child("BannerCityStoryBtn", true, false).text, "no duplicate first meeting")
		await _click(after)
		_check(actions.back() == "_journey_ch2_chengdu", "route-specific follow-up")
		viewport.size = Vector2i(390, 844)
		host._city_view._render()
		await _settle()
		_check(host.find_children("ChengduExitHostButton", "Button", true, false).size() == 1, "one exit after city refresh")
		_check(host.find_children("ChengduShopButton", "Button", true, false).size() == 1, "one shop after city refresh")
		var pill := host.get_node("CityCompanionBanterPill") as Control
		_check(not pill.get_global_rect().intersects(host._main_quest_bar.get_global_rect()), "post-escort companion vs city progress: %s / %s" % [pill.get_global_rect(), host._main_quest_bar.get_global_rect()])
		_check(viewport.get_visible_rect().encloses(host._journey_banner.get_global_rect()), "post-escort banner fits")
		snap.flags.erase("journey_in_chengdu")
		summary = book._slot_summary({"snapshot": snap})
		_check("山下集镇" in summary and "返回成都" in summary, "legacy or returned city save " + summary)
	await _click(host.find_child("CityBanterCloseBtn", true, false))
	_check(not host.has_node("CityCompanionBanterPill"), "dismiss companion")
	host.set_journey_banner({})
	_check(not host.has_node("CampaignCityBanner") and host._main_quest_bar.visible, "free exploration")
	var journal := Journal.new()
	viewport.add_child(journal)
	journal.present(host._quest_summary(), host.theme, true, "main")
	await _settle()
	_check("城志" in journal.find_child("TabBtn_main", true, false).text and "城志" in journal._progress_lbl.text, "chronicle tab")
	mode.free()
	book.free()
	viewport.queue_free()
	await _settle()
	print("SHU_CHENGDU_BRIDGE_HUD: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
