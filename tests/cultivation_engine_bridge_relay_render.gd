extends "res://tests/cultivation_engine_bridge_escort_render.gd"

const RelayScene := preload("res://scenes/demos/cultivation_engine_v12_bridge_relay.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-bridge-relay"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the relay uses an actual native display")
	test_store_dir = _allocate_store_dir()
	app = RelayScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		await _play_relay(qa_size.x > 1000)
	_finish()


func _play_relay(win: bool) -> bool:
	if win and not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice",
		"DialogContinueButton", "DialogContinueButton", "DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _click_sequence(["ActionButton_go_to_town", "ResultContinueButton"]) or not await _visit("su_ahe"):
		return false
	if not await _click_sequence(["ChoiceButton_review_baskets", "DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _visit("bridge_post") or not await _click_sequence(["BridgeEscortButton", "SparringLeave", "ResultContinueButton"]):
		return false
	if not await _visit("bridge_post"):
		return false
	var hint := app.call("ui_control", "BridgeEscortHint") as Label
	check(hint != null and "先返山" in hint.text and not _has_control("BridgeEscortButton"), "the plaque explains why the next trip is gated")
	await _capture("01-report-required.png", "the retreat opens a next step on the plaque and in the journal")
	if not await _click("ResultContinueButton") or not await _visit("mountain_exit"):
		return false
	if not await _click_sequence(["ResultContinueButton", "ActionButton_escort_report_close", "ResultContinueButton"]):
		return false
	var travel := await _fresh_button("ActionButton_go_to_town")
	check(travel != null and "第 2 日起补运" in travel.text, "the travel card previews a later opening day")
	if not await _click_sequence(["ActionButton_rest_practice", "ResultContinueButton"]):
		return false
	travel = await _fresh_button("ActionButton_go_to_town")
	check(travel != null and "抵达时可补运" in travel.text, "the forecast accounts for travel crossing midnight")
	await _capture("02-travel-forecast.png", "expected arrival and the retry opening agree")
	if not await _click_sequence(["ActionButton_go_to_town", "ResultContinueButton"]) or not await _visit("bridge_post"):
		return false
	await _check_layout("relay offer", ["PhasePanel", "BridgeEscortHint", "BridgeEscortButton", "ResultContinueButton"])
	if not await _click("BridgeEscortButton"):
		return false
	var board: Dictionary = _audit().sparring
	check(board.objective.hp == 8 and board.units[1].pos == [3, 3], "the new layout is actually visible on the second day")
	await _capture("03-relay-board.png", "Tinglan starts closer and the basket is lighter")
	if win:
		if not await _click_sequence(["tinglan", "4,3", "interrupt", "4,2", "SparringEnd", "SparringEnd"]):
			return false
		check(_audit().sparring.phase == "won", "the displayed interrupt tactic secures the retry")
	if not await _click_sequence(["SparringLeave", "SaveButton"]):
		return false
	var settled := _state()
	check(settled.flags.escort_relay_resolved and settled.flags.escort_relay_delivered == win and not settled.flags.escort_delivered,
		"the first and the second records are visible together")
	await _capture("04-relay-outcome.png", "the outcome and its earlier retreat remain in the journal")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(settled, 90), "load restores the same relay outcome and position")
	if not await _click("ResultContinueButton") or not await _visit("mountain_exit"):
		return false
	var report := "ActionButton_escort_relay_report_pass" if win else "ActionButton_escort_relay_report_close"
	if not await _click_sequence(["ResultContinueButton", report, "ResultContinueButton"]):
		return false
	check(_state().flags.escort_relay_reported, "the second report follows the actual outcome")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().run_id != settled.run_id and not _state().flags.escort_relay_resolved, "the normal restart clears both attempts")
	return true
