extends "res://tests/cultivation_engine_bridge_escort_render.gd"

const ItineraryScene := preload("res://scenes/demos/cultivation_engine_v17_mountain_itinerary.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-mountain-itinerary"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the itinerary uses a rendered native display")
	app = ItineraryScene.instantiate()
	app.set("save_base_dir", _allocate_store_dir())
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		if qa_size.x >= 1000:
			await _late_departure()
		else:
			await _mountain_departure()
	_finish()


func _late_departure() -> bool:
	if not await _click_sequence(["ActionButton_rest_practice", "ResultContinueButton", "ActionButton_rest_practice",
		"ResultContinueButton"]):
		return false
	check(_state().slot == 2 and "午时到 · 仍可验货" in _itinerary_text("ItineraryNow"), "the immediate trip can arrive at the inclusive deadline")
	var before := _state()
	if not await _select_plan("歇息片刻"):
		return false
	check(_state() == before and "申时到 · 已经收簿" in _itinerary_text("ItineraryAfter"),
		"the selected rest projects a later missed window without touching the saveable state")
	await _check_layout("corridor itinerary", ["MountainItinerary", "ItineraryAction", "ItineraryAfter", "CaseNotesTab", "ActionButton_go_to_town"])
	await _capture("01-compare-departures.png", "immediate and delayed departures show opposite outcomes")
	if not await _click("ActionButton_rest_practice"):
		return false
	check(not _has_control("MountainItinerary") and _state().slot == 3, "the normal receipt charges one hour and hides the preview")
	if not await _click("ResultContinueButton"):
		return false
	check("申时到 · 已经收簿" in _itinerary_text("ItineraryNow") and not _has_control("ItineraryAction"),
		"the actual rest makes the missed arrival the new baseline")
	if not await _click_sequence(["ActionButton_go_to_town", "ResultContinueButton"]):
		return false
	check(_state().slot == 4 and not _has_control("TownRoute_su_ahe") and _has_control("TownRoute_liu_zhiheng"),
		"the normal arrival really misses medicine while leaving the bookstall available")
	await _capture("02-late-arrival.png", "town confirms the missed window from the corridor")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().run_id != before.run_id and "辰时到" in _itinerary_text("ItineraryNow"),
		"restart recomputes the opening-day plan")
	return true


func _mountain_departure() -> bool:
	if not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton", "ActionButton_rest_practice",
		"ResultContinueButton", "ActionButton_go_to_mountain", "ResultContinueButton"]):
		return false
	check(_state().slot == 1 and "经听雨廊下山\n巳时到" in _itinerary_text("ItineraryNow"),
		"the mountain plan accounts for returning through the corridor")
	var before := _state()
	if not await _select_plan("与听岚合练"):
		return false
	check(_state() == before and "午时到 · 仍可验货" in _itinerary_text("ItineraryAfter"),
		"the practice forecast keeps the actual midday opportunity open")
	await _check_layout("mountain itinerary", ["MountainItinerary", "ItineraryNow", "ItineraryAction", "ItineraryAfter", "CaseNotesTab",
		"ActionButton_return_to_corridor", "ActionButton_drill_with_tinglan"])
	await _capture("01-mountain-practice.png", "training plus the route through the corridor still reaches the last hour")
	if not await _click("SaveButton"):
		return false
	if not await _click_sequence(["LoadButton", "ConfirmAcceptButton"]):
		return false
	var picker := app.call("ui_control", "ItineraryAction") as OptionButton
	check(await _wait_for_snapshot(before, 90) and picker != null and picker.selected == 0,
		"save and load retain the real state and discard the hypothetical selection")
	if not await _click_sequence(["ActionButton_drill_with_tinglan", "ResultContinueButton",
		"ActionButton_return_to_corridor", "ResultContinueButton", "ActionButton_go_to_town", "ResultContinueButton"]):
		return false
	check(_state().slot == 3 and _state().flags.companion_swap_learned and _state().stats.energy == 92 and _has_control("TownRoute_su_ahe"),
		"actual practice and travel match the preview and keep inspection available")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().slot == 0 and not _state().flags.companion_swap_learned, "restart clears the real gains")
	return true


func _select_plan(label: String) -> bool:
	if not await _click("ItineraryAction"):
		return false
	var picker := app.call("ui_control", "ItineraryAction") as OptionButton
	var popup := picker.get_popup()
	check(popup.visible, "the comparison list opens through real input")
	for index in range(picker.item_count):
		if picker.get_item_text(index) != label:
			continue
		popup.set_focused_item(index)
		for pressed: bool in [true, false]:
			var key := InputEventKey.new()
			key.keycode = KEY_ENTER
			key.pressed = pressed
			root.push_input(key)
			await process_frame
		check(picker.selected == index, "the comparison item can be activated with keyboard input")
		return picker.selected == index
	check(false, "the comparison includes %s" % label)
	return false


func _itinerary_text(id: String) -> String:
	var label := app.call("ui_control", id) as Label
	return label.text if label != null else ""
