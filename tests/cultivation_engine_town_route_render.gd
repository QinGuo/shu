extends "res://tests/cultivation_engine_bridge_escort_render.gd"

const StreetsScene := preload("res://scenes/demos/cultivation_engine_v16_town_route.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-town-route"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "routes are played with mouse input on a native display")
	test_store_dir = _allocate_store_dir()
	app = StreetsScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		if qa_size.x >= 1000:
			await _play_escort_route()
		else:
			await _play_late_visit()
	_finish()


func _play_escort_route() -> bool:
	if not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton", "ActionButton_go_to_town"]):
		return false
	check(_button_disabled("TownRoute_su_ahe"), "the travel receipt locks the street routes")
	if not await _click("ResultContinueButton"):
		return false
	check("第 1 日 · 午时" in _route_status(), "the heading displays the authored deadline as a whole day")
	await _check_layout("street directions", ["TownWalker", "TownRouteStatus", "TownRoute_su_ahe",
		"TownRoute_liu_zhiheng", "TownRoute_mountain_exit", "CaseNotesTab", "JournalPanel"])
	await _capture("01-route-picker.png", "first arrival shows the inspection deadline, bookstall and return fare")
	var reached := int(_town().interaction_count)
	var before := _state()
	var starting_position := _position()
	if not await _click("TownRoute_su_ahe"):
		return false
	check(_town().pending_target == "su_ahe" and int(_town().interaction_count) == reached,
		"a distant button selects a real route and does not start the event on click")
	check(_state().slot == before.slot and _state().stats == before.stats and _position() != starting_position,
		"walking changes ground position without spending time or stats")
	var book: Array = _town().definition.interactions.liu_zhiheng.position
	await _click_resident("liu_zhiheng", Vector2(float(book[0]), float(book[1])), false)
	if not await _wait_for_interaction(reached):
		return false
	check(_has_control("ChoiceButton_east_to_west") and int(_town().interaction_count) == reached + 1,
		"a map click retargets the original walk and only opens the bookstall")
	check(_button_disabled("TownRoute_su_ahe"), "directions are locked during a bookstall choice")
	if not await _click_sequence(["ChoiceButton_east_to_west", "DialogContinueButton", "ResultContinueButton"]):
		return false
	check(not _has_control("TownRoute_liu_zhiheng") and _state().flags.bookstall_studied,
		"finished study leaves the shortlist")
	if not await _follow("su_ahe") or not await _click_sequence(["ChoiceButton_review_baskets", "DialogContinueButton", "ResultContinueButton"]):
		return false
	check(not _has_control("TownRoute_su_ahe") and _has_control("TownRoute_bridge_post"),
		"the panel replaces finished inspection with the actual dispatch")
	var dispatched := _state()
	if not await _click("SaveButton") or not await _follow("bridge_post"):
		return false
	check(_state().slot == dispatched.slot and _has_control("BridgeEscortButton"), "the plaque still waits for an explicit departure")
	await _capture("02-dispatch.png", "the walk leads to the existing departure choice")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(dispatched, 90) and _has_control("TownRoute_bridge_post"),
		"load restores the original positions and availability")
	if not await _follow("bridge_post") or not await _click_sequence(["BridgeEscortButton", "SparringLeave", "ResultContinueButton"]):
		return false
	check(_state().flags.escort_resolved and not _state().flags.escort_delivered and not _has_control("TownRoute_bridge_post") and "复命" in _route_status(),
		"a retreat points back to the master before the board will offer a relay")
	await _capture("03-report.png", "the panel points to the stairs after the first escort")
	if not await _follow("mountain_exit") or not await _click_sequence(["ResultContinueButton",
		"ActionButton_escort_report_close", "ResultContinueButton", "ActionButton_go_to_town", "ResultContinueButton"]):
		return false
	check(_state().day == 2 and "补运已开" in _route_status() and _has_control("TownRoute_bridge_post"),
		"on the real opening day the same waypoint becomes a relay destination")
	if not await _follow("bridge_post"):
		return false
	var depart := app.call("ui_control", "BridgeEscortButton") as Button
	check(depart != null and "补运" in depart.text, "relay directions arrive at the real later departure")
	await _capture("04-relay.png", "the invitation on the plaque agrees with the route panel")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().run_id != before.run_id and _state().scene == "tingyu_corridor" and not _state().flags.escort_resolved,
		"the normal restart clears both the stage and visible directions")
	return true


func _play_late_visit() -> bool:
	if not await _click_sequence(["ActionButton_rest_practice", "ResultContinueButton", "ActionButton_rest_practice",
		"ResultContinueButton", "ActionButton_go_to_town", "ResultContinueButton"]):
		return false
	check(_state().slot == 3 and "午时" in _route_status() and _has_control("TownRoute_su_ahe"),
		"the inspection remains an available direction at midday")
	if not await _follow("mountain_exit") or not await _click_sequence(["ResultContinueButton",
		"ActionButton_go_to_town", "ResultContinueButton"]):
		return false
	check(_state().slot == 5 and not _has_control("TownRoute_su_ahe") and "收簿" in _route_status(),
		"an arrival after midday drops the inspection destination")
	await _check_layout("compact late arrival", ["TownWalker", "TownRouteStatus", "TownRoute_liu_zhiheng",
		"TownRoute_mountain_exit", "CaseNotesTab", "JournalPanel"])
	await _capture("01-after-closing.png", "late arrival still keeps the bookstall and return stairs accessible")
	if not await _follow("liu_zhiheng"):
		return false
	check(_state().slot == 5 and _has_control("ChoiceButton_copy_bookstall") and _button_disabled("TownRoute_mountain_exit"),
		"the late bookstall is free to open and locks other routes while the choice is on screen")
	if not await _click_sequence(["ChoiceButton_copy_bookstall", "DialogContinueButton", "ResultContinueButton"]):
		return false
	check(_state().flags.bookstall_studied and _state().day == 2, "the existing study fee crosses days normally")
	if not await _click("NewRunButton"):
		return false
	check(_button_disabled("TownRoute_mountain_exit"), "reset confirmation also locks movement")
	if not await _click("ConfirmAcceptButton"):
		return false
	check(_state().scene == "tingyu_corridor" and not _state().flags.bookstall_studied, "reset clears the late study")
	return true


func _follow(id: String) -> bool:
	var count := int(_town().interaction_count)
	if not await _click("TownRoute_" + id):
		return false
	return await _wait_for_interaction(count)


func _route_status() -> String:
	var status := app.call("ui_control", "TownRouteStatus") as Label
	return status.text if status != null else ""
