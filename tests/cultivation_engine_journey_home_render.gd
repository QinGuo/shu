extends "res://tests/cultivation_engine_town_route_render.gd"

const HomeScene := preload("res://scenes/demos/cultivation_engine_v26_journey_home.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-journey-home"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the journey ends in a real corridor window")
	test_store_dir = _allocate_store_dir()
	app = HomeScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		var bridge := qa_size.x >= 1000
		check(not _has_control("JourneyHomeRecord"), "no record is visible in a new run")
		if await _hear_mentor():
			var finished: bool
			if bridge:
				finished = await _take_bridge()
			else:
				finished = await _return_tray()
			check(finished, "the chosen city route returns to the corridor")
			if finished:
				check(await _record_arrival(bridge), "the real record agrees with the played route and persists")
	_finish()


func _hear_mentor() -> bool:
	return await _click_sequence(["ActorButton_mentor_zhixian", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton"])


func _take_bridge() -> bool:
	if not await _click_sequence(["ActionButton_go_to_mountain", "ResultContinueButton", "ActionButton_listening_rain"]):
		return false
	if not await _wait_for_phase("result", 240):
		return false
	if not await _click_sequence(["ResultContinueButton", "ActionButton_return_to_corridor", "ResultContinueButton",
		"ActionButton_go_to_town", "ResultContinueButton"]):
		return false
	if not await _follow("su_ahe") or not await _click_sequence(["ChoiceButton_review_baskets", "DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _follow("bridge_post") or not await _click("BridgeEscortButton"):
		return false
	var playback := app.call("ui_control", "BattlePlayback") as Control
	for id: String in ["3,2", "SparringEnd", "SparringEnd"]:
		if not await _click(id) or not await _wait_for_journey_playback(playback):
			return false
	check(_audit().sparring.phase == "won", "the original two-round defense really wins")
	if not await _click_sequence(["SparringLeave", "ResultContinueButton"]) or not await _follow("mountain_exit"):
		return false
	if not await _click("ResultContinueButton"):
		return false
	check(not _has_control("ActionButton_open_journey_home_bridge"), "the bridge record waits for the original report")
	return await _click_sequence(["ActionButton_escort_report_pass", "ResultContinueButton"])


func _return_tray() -> bool:
	for _slot in 3:
		if not await _click_sequence(["ActionButton_rest_practice", "ResultContinueButton"]):
			return false
	if not await _click_sequence(["ActionButton_go_to_town", "ResultContinueButton"]) or not await _follow("su_ahe"):
		return false
	if not await _click_sequence(["ChoiceButton_take_empty_tray", "DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _follow("luo_songnian") or not await _click_sequence(["ChoiceButton_learn_tray_knot",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton"]):
		return false
	check("记下这一程" in _route_status(), "the completed tray route points back to the mentor")
	return await _follow("mountain_exit") and await _click("ResultContinueButton")


func _record_arrival(bridge: bool) -> bool:
	var route := "石桥交割" if bridge else "街西还匾"
	var phrase := "桥头那枚木签我已收好" if bridge else "午时没赶上，空匾却送到了"
	var takeaway := "练过穿云剑" if bridge else "向罗松年学过扣绳"
	var before := _state()
	check(_visible_label_contains("循石阶下山要一时辰。"), "the corridor drops the old shopping hours after resolution or closing")
	if not await _click("ActorButton_mentor_zhixian"):
		return false
	check(_visible_label_contains(phrase) and not _has_control("JourneyHomeRecord"),
		"the actor opens the corresponding response before committing history")
	await _check_layout("departure reflection", ["ChoiceButton_journey_later", "ChoiceButton_write_journey_entry", "ScenePanel"])
	await _capture("01-mentor.png", "the mentor remembers what actually happened")
	if not await _click_sequence(["ChoiceButton_journey_later", "DialogContinueButton", "ResultContinueButton"]):
		return false
	check(_state().slot == before.slot and not _state().flags.journey_home_recorded, "writing can be postponed without time or chapter progress")
	if not await _click_sequence(["ActorButton_mentor_zhixian", "ChoiceButton_write_journey_entry", "DialogContinueButton"]):
		return false
	var recorded := _state()
	check(recorded.flags.journey_home_recorded and recorded.stats == before.stats and recorded.slot == before.slot
		and recorded.counts.inscribe_journey == 1, "recording changes one story milestone and no resources")
	await _check_layout("journey result", ["JourneyHomeRecord", "JourneyHomeTitle", "JourneyHomeResultTitle",
		"JourneyHomeResultRoute", "JourneyHomeResultDetail", "ResultContinueButton"])
	var route_label := app.call("ui_control", "JourneyHomeResultRoute") as Label
	var detail_label := app.call("ui_control", "JourneyHomeResultDetail") as Label
	check(route_label != null and detail_label != null and route in route_label.text and takeaway in detail_label.text,
		"the end card shows the real outcome and what was learned")
	await _capture("02-record.png", "the complete entry and return control are readable together")
	if not await _click_sequence(["SaveButton", "ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(recorded, 90) and _has_control("JourneyHomeRecord"), "the exact recorded result reloads")
	if not await _click_sequence(["ResultContinueButton", "ActionButton_rest_practice", "ResultContinueButton"]):
		return false
	check(_has_control("JourneyHomeRecord") and not _has_control("ActionButton_open_journey_home_bridge")
		and not _has_control("ActionButton_open_journey_home_tray"), "ordinary rest continues beside the permanent one-time entry")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().run_id != recorded.run_id and not _has_control("JourneyHomeRecord"), "a fresh run resets the recorded chapter")
	return true


func _wait_for_journey_playback(playback: Control) -> bool:
	var deadline := Time.get_ticks_msec() + 8000
	while Time.get_ticks_msec() < deadline:
		if not playback.visible:
			return true
		await process_frame
	check(false, "the real battle animation releases the next move")
	return false
