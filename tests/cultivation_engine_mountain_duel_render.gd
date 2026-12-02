extends "res://tests/cultivation_engine_battle_playback_render.gd"

const DuelScene := preload("res://scenes/demos/cultivation_engine_v18_mountain_duel.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-mountain-duel"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the duel uses native displayed input")
	test_store_dir = _allocate_store_dir()
	app = DuelScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		await _play_duel(qa_size.x >= 1000)
	_finish()


func _play_duel(win: bool) -> bool:
	if not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice",
		"DialogContinueButton", "DialogContinueButton", "DialogContinueButton", "ResultContinueButton",
		"ActionButton_go_to_mountain", "ResultContinueButton"]):
		return false
	var before := _state()
	if not await _click("ActionButton_begin_mountain_duel"):
		return false
	check(_state().slot == before.slot and not _has_control("SaveButton") and _button_disabled("pierce"),
		"the board opens before charging and keeps the untrained technique gated")
	await _check_layout("duel", ["SparringGoal", "Threat_tinglan", "BattleEstimate", "4,1", "SparringEnd", "SparringLeave"])
	check(_visible_label_contains("四回合内让沈听岚收剑") and _visible_label_contains("江砚秋 −6") and not _visible_label_contains("药篓耐久"),
		"the win condition and predicted personal damage are shown on the board")
	await _capture("01-opening.png", "the score, enemy intent, and four-round limit are visible")
	var display := app.call("ui_control", "BattlePlayback") as Control
	if win:
		if not await _click("4,1") or not await _wait_for_playback_end(display):
			return false
		check(_audit().sparring.units[0].pos == [4, 1] and _visible_label_contains("这一轮可避开来势"),
			"the flank updates the prediction before facing the enemy")
		if not await _click("4,2") or not await _wait_for_playback_end(display):
			return false
		if not await _click("SparringEnd") or not await _wait_for_playback_end(display):
			return false
		check(_audit().sparring.units[0].hp == 16 and _audit().sparring.units[1].hp == 4,
			"the first basic strike lands and the telegraphed counter misses")
		if not await _click("3,2") or not await _wait_for_playback_end(display):
			return false
		if not await _click("4,2") or not await _wait_for_playback_end(display):
			return false
	else:
		for index in 3:
			if not await _click("SparringEnd") or not await _wait_for_playback_end(display):
				return false
			check(_audit().sparring.units[0].hp == maxi(0, 16 - (index + 1) * 6),
				"standing in the displayed line deals the predicted damage")
	check(_audit().sparring.phase == ("won" if win else "lost") and _state().slot == before.slot,
		"the actual outcome is visible before the time charge")
	if not await _click_sequence(["SparringLeave", "SaveButton"]):
		return false
	var settled := _state()
	check(settled.slot == before.slot + 1 and settled.stats.sword == before.stats.sword + (6 if win else 0)
		and settled.flags.mountain_duel_won == win and settled.scene == "back_mountain", "one receipt settles the result back at the mountain")
	await _capture("02-result.png", "the real result and its cost are on the same page")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(settled, 90), "loading restores the exact settled receipt")
	if not await _click("ResultContinueButton"):
		return false
	check(_button_disabled("ActionButton_begin_mountain_duel") == win, "a loss can be retried and the one-time win locks the action")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().run_id != settled.run_id and _state().stats.sword == 0 and not _state().flags.mountain_duel_won,
		"start a new run with its original sword rank")
	return true
