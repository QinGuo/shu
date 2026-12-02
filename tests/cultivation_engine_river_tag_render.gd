extends "res://tests/cultivation_engine_dawn_rest_render.gd"

const RiverScene := preload("res://scenes/demos/cultivation_engine_v43_river_tag.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-river-tag"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the second town trip uses the real native presentation")
	test_store_dir = _allocate_store_dir()
	app = RiverScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	var direct := qa_size.x >= 1000
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		var home := await _take_bridge() if direct else await _return_tray()
		check(home and await _bring_back_tag(direct), "the second trip leads to the selected different town outcome")
	else:
		check(false, "start a new chapter in the actual opening room")
	_finish()


func _bring_back_tag(direct: bool) -> bool:
	if not await _click_sequence(["ActorButton_mentor_zhixian", "ChoiceButton_write_journey_entry", "DialogContinueButton", DONE]):
		return false
	if direct:
		if not await _click_sequence([DAWN, "ConfirmAcceptButton", DONE]):
			return false
	else:
		for _wait in 3:
			if not await _click_sequence(["ActionButton_rest_practice", DONE]):
				return false
	if not await _click_sequence(["ActionButton_go_to_town", DONE]):
		return false
	var arrival := _state()
	check("拾到木签" in str(_town().painted.captions.tea_seller) and "木签" in _route_status(),
		"the second visit has a new person to see and a readable marker")
	if not await _follow("tea_seller") or not await _click_sequence(["ChoiceButton_take_river_tag", "DialogContinueButton", DONE]):
		return false
	check(_state().slot == arrival.slot and _state().stats == arrival.stats and _has_control("RiverTagJournal"),
		"walking over and receiving the token costs nothing and leaves a visible entry")
	var labels: Dictionary = _town().painted.labels
	check(not (labels.zhou_xiaoman as Rect2).intersects(labels.he_shouchuan),
		"the two adjacent handoff nameplates are readable and independently clickable")
	await _check_layout("carrying the token", ["RiverTagJournal", "TownRoute_he_shouchuan", "TownRouteStatus"])
	await _capture("00-carrying.png", "the journal and map reflect a new playable errand")
	var target := "zhou_xiaoman" if direct else "he_shouchuan"
	if not await _follow(target):
		return false
	var choice := "ChoiceButton_return_tag_to_zhou" if direct else "ChoiceButton_leave_tag_at_inn"
	var button := await _fresh_button(choice)
	if button == null:
		return false
	if direct:
		check("精力−8" in button.text and "理解+3" in button.text and "1时辰" in button.text,
			"the direct choice explains why this one takes time")
	await _capture("01-handoff.png", "the selected resident responds in the actual town scene")
	if not await _click_sequence([choice, "DialogContinueButton", DONE]):
		return false
	var finished := _state()
	check(finished.slot == arrival.slot + (1 if direct else 0)
		and finished.flags.river_tag_returned == direct and finished.flags.river_tag_left_at_inn != direct,
		"the actual destination and slot match the chosen approach")
	if not await _click_sequence(["SaveButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(finished, 90), "the resolved town position and the result survive loading")
	if not await _follow("tea_seller"):
		return false
	return _state().last_result.get("action_id") == ("recall_river_tag_zhou" if direct else "recall_river_tag_inn")
