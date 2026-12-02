extends "res://tests/cultivation_engine_painted_town_render.gd"

const StreetScene := preload("res://scenes/demos/cultivation_engine_v29_street_hours.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-street-hours"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "street colors are captured in a native window")
	test_store_dir = _allocate_store_dir()
	app = StreetScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		if qa_size.x >= 1000:
			check(await _play_opening_to_dusk(), "real actions move the street from morning to closing")
		else:
			check(await _play_tray_at_dusk(), "the late street shows each real handoff")
	_finish()


func _play_opening_to_dusk() -> bool:
	if not await _enter_town():
		return false
	await _look_at_street("chen", 1, "收货中", "00-morning.png")
	var morning := _state()
	if not await _click_caption("street_sign") or not await _close_reading():
		return false
	check(_state().day == morning.day and _state().slot == morning.slot and _state().stats == morning.stats,
		"reading a sign leaves the actual clock and growth alone")
	check(_town().painted.profile == "chen", "free reading recreates the same scene color")
	if not await _click_caption("liu_zhiheng") or not await _click_sequence(["ChoiceButton_copy_bookstall",
		"DialogContinueButton", "ResultContinueButton"]):
		return false
	check(_state().flags.bookstall_studied, "copying the actual ledgers settles in the original pack")
	await _look_at_street("wu", 3, "收货中", "01-midday.png")
	if not await _click_caption("mountain_exit") or not await _click("ResultContinueButton") or not await _enter_town():
		return false
	await _look_at_street("you", 5, "已收簿", "02-dusk.png")
	var late := _state()
	if not await _click_sequence(["SaveButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(late, 90) and _town().painted.profile == "you",
		"ordinary load restores the precise evening town and clock")
	if not await _click_caption("su_ahe"):
		return false
	check(_has_control("ChoiceButton_take_empty_tray") and not _has_control("ChoiceButton_review_baskets"),
		"the closing nameplate still opens the correct late event")
	return true


func _play_tray_at_dusk() -> bool:
	for _slot: int in 3:
		if not await _click_sequence(["ActionButton_rest_practice", "ResultContinueButton"]):
			return false
	if not await _enter_town():
		return false
	await _look_at_street("shen", 4, "已收簿", "00-closing.png")
	if not await _click_caption("su_ahe") or not await _click_sequence(["ChoiceButton_take_empty_tray",
		"DialogContinueButton", "ResultContinueButton"]):
		return false
	check(_state().flags.empty_tray_carried and not _state().flags.empty_tray_returned
		and _town().painted.captions.luo_songnian == "罗松年 · 收匾", "the handoff name appears when the tray is in hand")
	await _look_at_street("shen", 4, "等还匾", "01-carrying.png")
	if not await _click_caption("luo_songnian") or not await _click_sequence(["ChoiceButton_learn_tray_knot",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton"]):
		return false
	check(_state().flags.empty_tray_returned and _state().flags.tray_knot_hint
		and _town().painted.captions.luo_songnian == "罗松年", "the completed handoff removes Luo's pending marker and awards the original hint")
	await _look_at_street("you", 5, "空匾已还", "02-returned.png")
	if not await _click_caption("mountain_exit") or not await _click("ResultContinueButton"):
		return false
	check(_state().day == 2 and _state().scene == "tingyu_corridor" and _town().is_empty(),
		"the street grade is absent back in the corridor after a real cross-day trip")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]) or not await _enter_town():
		return false
	check(not _state().flags.empty_tray_carried, "reset clears the old handoff")
	await _look_at_street("chen", 1, "收货中", "03-reset.png")
	return true


func _enter_town() -> bool:
	return await _click_sequence(["ActionButton_go_to_town", "ResultContinueButton"])


func _look_at_street(profile: String, slot: int, status: String, screenshot: String) -> void:
	var painted: Dictionary = _town().get("painted", {})
	check(painted.get("profile") == profile and _state().slot == slot, "the street follows the actual time of day: " + profile)
	if painted.is_empty():
		return
	check(painted.get("captions", {}).get("su_ahe") == "苏阿禾 · " + status,
		"the pharmacy sign shows the current condition: " + status)
	await _check_layout("street at " + profile, ["TownWalker", "ScenePanel", "TownRouteStatus", "TownRoute_mountain_exit"])
	var rect: Rect2 = painted.background_rect
	check(rect.has_area() and absf(rect.size.aspect() - 16.0 / 9.0) < 0.01, "the graded painting uses the registered camera frame")
	var labels: Dictionary = painted.labels
	var ids := labels.keys()
	var separate := ids.size() == 9
	for a: int in range(ids.size()):
		var bounds: Rect2 = labels[ids[a]]
		separate = separate and rect.encloses(bounds)
		for b: int in range(a):
			separate = separate and not bounds.intersects(labels[ids[b]])
	check(separate, "expanded signs fit the picture and leave all neighbor labels readable")
	await _capture(screenshot, profile + " and the real pharmacy condition are visible together")


func _click_caption(id: String) -> bool:
	var count := int(_town().interaction_count)
	var bounds: Rect2 = _town().painted.labels[id]
	await _click_map(bounds.get_center())
	check(_town().pending_target == id, "the visible nameplate queues the original street target: " + id)
	return await _wait_for_interaction(count)
