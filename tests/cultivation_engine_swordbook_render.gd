extends "res://tests/cultivation_engine_battle_playback_render.gd"

const SwordbookScene := preload("res://scenes/demos/cultivation_engine_v20_swordbook.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-swordbook"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the five styles are played on a native display")
	test_store_dir = _allocate_store_dir()
	app = SwordbookScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		await _play_swordbook(qa_size.x >= 1000)
	_finish()


func _play_swordbook(duel_win: bool) -> bool:
	if not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "DialogContinueButton",
		"ChoiceButton_return_to_practice", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "ResultContinueButton", "ActionButton_go_to_mountain", "ResultContinueButton"]):
		return false
	if duel_win:
		var practice: Button = await _fresh_button("ActionButton_pine_wind")
		check(practice != null and "近身出招后守势" in practice.text, "the training action describes its board effect")
		if not await _practice_at_mountain("pine_wind") or not await _practice_at_mountain("rising_peak"):
			return false
	elif not await _practice_at_mountain("swift_swallow"):
		return false
	var before := _state()
	if not await _click("ActionButton_begin_mountain_duel"):
		return false
	await _check_layout("five styles", ["pine_wind_strike", "rising_peak_interrupt", "swift_swallow_sweep", "push",
		"pierce", "Threat_tinglan", "BattleEstimate", "SparringEnd", "SparringLeave"])
	check(_button_disabled("pierce") and _button_disabled("push"), "only the techniques actually practised are available")
	var display := app.call("ui_control", "BattlePlayback") as Control
	if duel_win:
		if not await _guarded_attack(display):
			return false
		if not await _click("rising_peak_interrupt") or not await _click("4,2") or not await _wait_for_playback_end(display):
			return false
		var threat := app.call("ui_control", "Threat_tinglan") as Button
		check(threat != null and "已被截势" in threat.text, "the interruption clears the opponent's displayed intent")
		await _capture("02-interruption.png", "the opponent's pending attack is cancelled")
		if not await _click("SparringEnd") or not await _wait_for_playback_end(display):
			return false
		check(_audit().sparring.units[0].hp == 13 and _audit().sparring.units[1].hp == 4, "the interrupted counter deals no damage")
		if not await _click_sequence(["strike", "4,2"]) or not await _wait_for_playback_end(display):
			return false
		check(_audit().sparring.phase == "won", "the new forms help finish the original duel")
	elif not await _flank_sweep(display):
		return false
	if not await _click_sequence(["SparringLeave", "SaveButton"]):
		return false
	var settled := _state()
	check(settled.slot == before.slot + 1 and settled.flags.mountain_duel_won == duel_win and settled.scene == "back_mountain",
		"the three skills preserve the training and ordinary match settlement")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(settled, 90), "the practiced skills and settled result share the same restored checkpoint")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().stats.sword == 0 and not _state().counts.has("pine_wind"), "restart clears the training")
	return true


func _practice_at_mountain(action: String) -> bool:
	return await _click("ActionButton_" + action) and await _wait_for_phase("result", 240) and await _click("ResultContinueButton")


func _guarded_attack(display: Control) -> bool:
	check(not _button_disabled("pine_wind_strike") and not _button_disabled("rising_peak_interrupt")
		and _button_disabled("swift_swallow_sweep"), "only the two trained new styles are unlocked")
	if not await _click("3,2") or not await _wait_for_playback_end(display):
		return false
	if not await _click_sequence(["pine_wind_strike", "4,2"]) or not await _wait_for_cue(display, "guard", "jiang"):
		return false
	await _capture("01-guard.png", "the visible guard follows the actual hit")
	if not await _wait_for_playback_end(display) or not await _click("SparringEnd") or not await _wait_for_playback_end(display):
		return false
	check(_audit().sparring.units[0].hp == 13 and _audit().sparring.units[1].hp == 6, "the first exchange applies four damage and the guard absorbs three")
	return true


func _flank_sweep(display: Control) -> bool:
	check(not _button_disabled("swift_swallow_sweep") and _button_disabled("pine_wind_strike"), "practising the sweep does not unlock the guarding form")
	if not await _click("3,1") or not await _wait_for_playback_end(display):
		return false
	if not await _click_sequence(["swift_swallow_sweep", "4,1"]) or not await _wait_for_cue(display, "attack", "jiang"):
		return false
	var cue: Dictionary = display.get("current_event")
	check(cue.cells.has([4, 2]) and cue.targets == ["tinglan"], "choosing a direction can reach the opponent on the diagonal")
	await _capture("01-sweep.png", "the sweep shows its three-cell front coverage")
	if not await _wait_for_playback_end(display):
		return false
	check(_audit().sparring.units[1].hp == 6, "the actual sweep deals the previewed damage")
	return true
