extends "res://tests/cultivation_engine_bridge_escort_render.gd"

const PlaybackScene := preload("res://scenes/demos/cultivation_engine_v15_battle_playback.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-battle-playback"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "playback runs on a native display")
	test_store_dir = _allocate_store_dir()
	app = PlaybackScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		await _play_battle()
	_finish()


func _play_battle() -> bool:
	if not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton",
		"ActionButton_go_to_town", "ResultContinueButton"]):
		return false
	if not await _visit("su_ahe") or not await _click_sequence(["ChoiceButton_review_baskets", "DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _visit("bridge_post") or not await _click("BridgeEscortButton"):
		return false
	var town_state := _state()
	var display: Control = app.call("ui_control", "BattlePlayback")
	if not await _click("1,3") or not await _wait_for_cue(display, "move", "jiang"):
		return false
	var moving: Dictionary = display.get("current_event")
	check(moving.path == [[2, 3], [1, 3]] and _audit().sparring.units[0].pos == [1, 3],
		"player travel displays the actual original and destination cells")
	if not await _wait_for_playback_end(display) or not await _click("guard"):
		return false
	if not await _wait_for_cue(display, "guard", "jiang"):
		return false
	check(_visible_label_contains("江砚秋 · 守势"), "a guard produces its own visible response")
	if not await _wait_for_playback_end(display) or not await _click("SparringEnd"):
		return false
	var first: Dictionary = _audit().sparring
	check(_button_disabled("SparringEnd") and _button_disabled("3,2") and _has_control("BattleSkip"),
		"the playing board accepts skip while the round and tile controls are disabled")
	var blocked := app.call("ui_control", "SparringEnd") as Button
	await _try_click_disabled(blocked)
	check(_audit().sparring == first and _state() == town_state, "a second physical click during playback cannot advance the round or time")
	if not await _wait_for_cue(display, "move", "ram"):
		return false
	await _capture("01-opponent-move.png", "the actual attacker travels toward the basket")
	if not await _wait_for_cue(display, "attack", "ram"):
		return false
	check(_visible_label_contains("拦桥客 · 冲向药篓"), "the name displayed is the current attacker and its intent")
	await _capture("02-opponent-attack.png", "the resolved target cell is accented")
	if not await _wait_for_cue(display, "damage", "ram"):
		return false
	var impact: Dictionary = display.get("current_event")
	var frame: Dictionary = display.get("visual_state")
	check(impact.target_id == "objective" and impact.amount == 6 and frame.objective.hp == 6 and _visible_label_contains("药篓耐久 6 / 12"),
		"the visible basket damage and endurance match the resolved event")
	await _capture("03-basket-damage.png", "the damage stamp appears on the basket's actual cell")
	if not await _wait_for_playback_end(display):
		return false
	check(_audit().sparring.round == 2 and not _button_disabled("SparringEnd"), "the normal player controls return when all cues finish")
	if not await _click("SparringEnd"):
		return false
	var terminal: Dictionary = _audit().sparring
	check(terminal.phase == "lost" and _has_control("BattleSkip"), "a terminal outcome remains on its board while the presentation is active")
	if not await _click("BattleSkip"):
		return false
	check(not _has_control("BattleSkip") and _audit().sparring == terminal and _state() == town_state, "skip displays the same terminal battle and keeps the charge pending")
	await _check_layout("terminal playback", ["SparringLeave", "2,2", "SparringEnd"])
	if not await _click_sequence(["SparringLeave", "SaveButton"]):
		return false
	var settled := _state()
	check(settled.scene == "shanxia_town" and settled.flags.escort_resolved and not settled.flags.escort_delivered
		and settled.counts.escort_close == 1 and settled.slot == town_state.slot + 1, "one explicit return settles the escorted loss once")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(settled, 90), "load returns directly to the settled town result")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().run_id != settled.run_id and not _state().flags.escort_resolved, "new run can clear the chapter after a loss")
	return true


func _wait_for_cue(display: Control, type: String, actor: String) -> bool:
	var deadline := Time.get_ticks_msec() + 2800
	while Time.get_ticks_msec() < deadline:
		var event: Dictionary = display.get("current_event")
		if event.get("type") == type and event.get("unit_id") == actor:
			return true
		await process_frame
	check(false, "the live board displays %s for %s" % [type, actor])
	return false


func _wait_for_playback_end(display: Control) -> bool:
	var deadline := Time.get_ticks_msec() + 2800
	while Time.get_ticks_msec() < deadline:
		if not display.visible:
			return true
		await process_frame
	check(false, "the playback completes and unlocks the board")
	return false


func _try_click_disabled(button: Button) -> void:
	var point := root.get_final_transform() * (button.get_global_transform_with_canvas() * (button.size * 0.5))
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.global_position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event)
	await process_frame
