extends "res://tests/cultivation_engine_town_route_render.gd"

const TrayScene := preload("res://scenes/demos/cultivation_engine_v24_evening_tray.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-evening-tray"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the branch uses a real town window")
	test_store_dir = _allocate_store_dir()
	app = TrayScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		check(await _play_tray(qa_size.x >= 1000), "the real choice plays from the corridor to the late market and back")
	_finish()


func _play_tray(study: bool) -> bool:
	if not await _click_sequence(["ActorButton_mentor_zhixian", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton"]):
		return false
	for _slot in 3:
		if not await _click_sequence(["ActionButton_rest_practice", "ResultContinueButton"]):
			return false
	if not await _click_sequence(["ActionButton_go_to_town", "ResultContinueButton"]):
		return false
	var arrival := _state()
	check(arrival.slot == 4 and "苏阿禾还留着一只空竹匾" in _route_status()
		and _has_control("TownRoute_liu_zhiheng") and _has_control("TownRoute_mountain_exit"),
		"late arrival points to a practical favor and keeps ordinary town destinations")
	await _check_layout("late arrival", ["TownWalker", "TownRouteStatus", "TownRoute_su_ahe",
		"TownRoute_liu_zhiheng", "TownRoute_mountain_exit"])
	await _capture("01-arrival.png", "a late arrival points to the live alternative")
	if not await _follow("su_ahe") or not await _click_sequence(["ChoiceButton_take_empty_tray",
		"DialogContinueButton", "ResultContinueButton", "SaveButton"]):
		return false
	var pending := _state()
	check(pending.slot == arrival.slot and pending.flags.empty_tray_carried and not pending.flags.empty_tray_returned
		and _has_control("EveningTrayProgress") and _has_control("TownRoute_luo_songnian"),
		"the free acceptance points back across the street and records the pending task")
	if not await _follow("luo_songnian"):
		return false
	var hand := await _fresh_button("ChoiceButton_hand_over_tray")
	var lesson := await _fresh_button("ChoiceButton_learn_tray_knot")
	check(hand != null and hand.text == "交还空匾" and lesson != null and lesson.text.contains("1时辰")
		and _visible_label_contains("下次练剑额外得修为+5"), "the live choice describes the cost and delayed reward")
	await _check_layout("return choice", ["TownWalker", "ChoiceButton_hand_over_tray", "ChoiceButton_learn_tray_knot",
		"ChoiceButton_return_later", "TrayKnotPreview"])
	await _capture("02-choice.png", "the merchant shows direct return and an optional lesson")
	if not await _click("ChoiceButton_learn_tray_knot" if study else "ChoiceButton_hand_over_tray"):
		return false
	if study and not await _click("DialogContinueButton"):
		return false
	if not await _click_sequence(["DialogContinueButton", "ResultContinueButton"]):
		return false
	check(_state().flags.empty_tray_returned and _state().flags.tray_knot_hint == study and not _state().flags.herb_delivery_done
		and int(_state().slot) == int(arrival.slot) + (1 if study else 0), "each branch closes exactly its own task and time")
	check(not _has_control("TownRoute_luo_songnian") and "空匾已交还" in _route_status(), "completed handoff leaves the normal destination list")
	if not await _follow("mountain_exit") or not await _click_sequence(["ResultContinueButton",
		"ActionButton_go_to_mountain", "ResultContinueButton"]):
		return false
	var pine := await _fresh_button("ActionButton_pine_wind")
	check(pine != null and pine.text.contains("修为+5") == study and pine.text.contains("本次练剑生效") == study,
		"the mountain practice previews the bonus only on the lesson route")
	if not await _click("ActionButton_pine_wind") or not await _wait_for_phase("result", 240):
		return false
	var settled := _state()
	check(not settled.flags.tray_knot_hint and settled.stats.cultivation == (5 if study else 0)
		and settled.last_result.action_id == "pine_wind", "the original sword action settles the actual delayed growth")
	await _capture("03-practice-result.png", "the mountain receipt shows the consequence of the town choice")
	if not await _click_sequence(["SaveButton", "ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(settled, 90), "the practice and completed favor are restored from storage")
	if not await _click_sequence(["ResultContinueButton", "NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().run_id != settled.run_id and not _state().flags.empty_tray_returned and not _state().flags.tray_knot_hint,
		"reset clears the original task and the delayed lesson")
	return true
