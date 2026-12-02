extends "res://tests/cultivation_engine_battle_playback_render.gd"

const TouchScene := preload("res://scenes/demos/cultivation_engine_v21_touch_combat.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-touch-combat"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the turn controls run with a native window")
	test_store_dir = _allocate_store_dir()
	app = TouchScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		await _play_review(qa_size.x < 1000)
	_finish()


func _play_review(touch: bool) -> bool:
	if not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton", "ActionButton_go_to_mountain",
		"ResultContinueButton", "ActionButton_begin_mountain_duel"]):
		return false
	var playback := app.call("ui_control", "BattlePlayback") as Control
	if not touch:
		if not await _click("3,2") or not await _wait_for_playback_end(playback):
			return false
		check(_audit().sparring.units[0].pos == [3, 2] and not _has_control("BattleConfirm"),
			"mouse input still moves directly in the default mode")
		if not await _click_sequence(["SparringLeave", "ResultContinueButton", "ActionButton_begin_mountain_duel", "BattleReviewToggle"]):
			return false
		playback = app.call("ui_control", "BattlePlayback") as Control
	var opening: Dictionary = _audit().sparring
	var host := _state()
	if not await _tap("3,2", touch):
		return false
	var toggle := app.call("ui_control", "BattleReviewToggle") as Button
	check(toggle.button_pressed and _has_control("BattleConfirm") and _audit().sparring == opening,
		"first input opens the preview and leaves movement and time unspent")
	if not await _tap("3,2", touch):
		return false
	check(_audit().sparring == opening, "a double tap on the board still leaves a pending preview")
	if not await _tap("4,1", touch):
		return false
	check(_visible_label_contains("这一轮可避开来势") and _audit().sparring == opening,
		"the pending selection can safely compare the flank")
	await _check_layout("tactical preview", ["BattleConfirm", "BattleCancel", "BattleEstimate", "SparringEnd",
		"4,1", "BattleReviewToggle", "SparringLeave"])
	await _capture("01-preview.png", "the selected flank and preview buttons are visible before moving")
	if not await _tap("BattleCancel", touch):
		return false
	check(not _has_control("BattleConfirm") and _audit().sparring == opening
		and _visible_label_contains("直接结束回合"), "cancel clears both the selection and its projected outcome")
	if not await _tap("4,1", touch) or not await _tap("BattleConfirm", touch) or not await _wait_for_playback_end(playback):
		return false
	check(_audit().sparring.units[0].pos == [4, 1] and _audit().sparring.units[0].moved
		and not _has_control("BattleConfirm"), "confirmation commits the exact previewed move and consumes the selection")
	var moved: Dictionary = _audit().sparring
	if not await _tap("guard", touch):
		return false
	check(_audit().sparring == moved and _has_control("BattleConfirm"), "guard is also a preview until confirmed")
	if not await _tap("BattleConfirm", touch) or not await _wait_for_playback_end(playback):
		return false
	check(_audit().sparring.units[0].guarded and _audit().sparring.units[0].acted, "confirmation applies the real guard")
	if not await _end_reviewed_round(touch, playback):
		return false
	if not await _tap("strike", touch) or not await _tap("4,2", touch):
		return false
	var unhit: Dictionary = _audit().sparring
	check(unhit.units[1].hp == 10 and _visible_label_contains("预计打出 6 点伤害"), "the strike preview shows damage before affecting the opponent")
	if not await _tap("BattleConfirm", touch) or not await _wait_for_playback_end(playback):
		return false
	check(_audit().sparring.units[1].hp == 4 and not _has_control("BattleConfirm"), "the confirmed strike lands once")
	if not await _end_reviewed_round(touch, playback):
		return false
	if (not await _tap("strike", touch) or not await _tap("4,2", touch)
			or not await _tap("BattleConfirm", touch) or not await _wait_for_playback_end(playback)):
		return false
	check(_audit().sparring.phase == "won" and _state() == host, "the final result stays on the board until the ordinary settlement")
	if not await _tap("SparringLeave", touch) or not await _click("SaveButton"):
		return false
	var saved := _state()
	check(saved.flags.mountain_duel_won and saved.slot == host.slot + 1 and saved.counts.mountain_duel_pass == 1,
		"normal return writes one one-hour victory")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(saved, 90), "the selected outcomes restore through the existing checkpoints")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().run_id != saved.run_id and not _state().flags.mountain_duel_won, "reset clears the previous duel")
	return true


func _end_reviewed_round(touch: bool, playback: Control) -> bool:
	var before: Dictionary = _audit().sparring
	if not await _tap("SparringEnd", touch):
		return false
	check(_audit().sparring == before and _has_control("BattleConfirm"), "ending the round first presents its pending consequences")
	if not await _tap("BattleConfirm", touch) or not await _wait_for_playback_end(playback):
		return false
	check(int(_audit().sparring.round) == int(before.round) + 1, "the round advances exactly once after confirmation")
	return true


func _tap(id: String, touch: bool) -> bool:
	if not touch:
		return await _click(id)
	var control := await _fresh_control(id) as Button
	if control == null or control.disabled or not control.is_visible_in_tree():
		check(false, "touch target %s is visible and enabled" % id)
		return false
	await process_frame
	var point := root.get_final_transform() * (control.get_global_transform_with_canvas() * (control.size * 0.5))
	var fired := [false]
	var observer := func() -> void: fired[0] = true
	control.pressed.connect(observer, CONNECT_ONE_SHOT)
	# The Web input driver supplies the pair. Push the same native event types here.
	for pressed: bool in [true, false]:
		var finger := InputEventScreenTouch.new()
		finger.position = point
		finger.pressed = pressed
		root.push_input(finger)
		var translated := InputEventMouseButton.new()
		translated.position = point
		translated.global_position = point
		translated.device = InputEvent.DEVICE_ID_EMULATION
		translated.button_index = MOUSE_BUTTON_LEFT
		translated.pressed = pressed
		root.push_input(translated)
		await process_frame
	if is_instance_valid(control) and control.pressed.is_connected(observer):
		control.pressed.disconnect(observer)
	check(fired[0], "touch-derived release finds %s once" % id)
	return fired[0]
