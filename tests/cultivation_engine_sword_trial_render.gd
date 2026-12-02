extends "res://tests/cultivation_engine_sword_manual_render.gd"

const TrialScene := preload("res://scenes/demos/cultivation_engine_v28_sword_trial.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-sword-trial"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the trial is played in a native window")
	test_store_dir = _allocate_store_dir()
	app = TrialScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		if await _try_manual_board():
			check(await _leave_practice_for_a_duel(), "trial, real cultivation and a live duel form one loop")
	_finish()


func _try_manual_board() -> bool:
	var before := _state()
	if not await _click_sequence([OPEN, "SwordManual_listening_rain", "SwordTrialOpen"]):
		return false
	check(_visible_label_contains("命中 2 具木人") and _visible_label_contains("共 8 点伤害"),
		"the default position previews its two real targets")
	await _check_layout("trial board", ["SwordManualPanel", "SwordManualGrid", "SwordTrialMove",
		"SwordTrialCast", "SwordTrialReset", "SwordTrialEffect", CLOSE_BOOK])
	await _capture("00-trial.png", "the default thrust reaches two wooden dummies")
	if not await _click("SwordManualStone"):
		return false
	check(_visible_label_contains("共 4 点伤害"), "a real blocking rock removes the far target")
	if not await _click_sequence(["SwordManualStone", "SwordTrialMove", "SwordTrialCell_2_1", "SwordTrialCell_3_2"]):
		return false
	check(_visible_label_contains("请选择正前方的方向格") and _button_disabled("SwordTrialCast"),
		"the new origin rejects a diagonal aim and leaves the cast disabled")
	if not await _click("SwordTrialCell_2_2"):
		return false
	check(_visible_label_contains("共 4 点伤害") and _button_disabled("SwordTrialMove"),
		"a new direction hits one dummy and the move allowance is spent")
	if not await _click("SwordTrialCast"):
		return false
	check(_visible_label_contains("本轮受伤 0") and _visible_label_contains("砚秋气血 16/16")
		and _visible_label_contains("8/12") and _button_disabled("SwordTrialCast"),
		"the real turn damages the dummy and sidesteps the planned answer")
	await _capture("01-turned.png", "moving clears the reply and the trial shows remaining health")
	if not await _click("SwordTrialReset"):
		return false
	check(_visible_label_contains("共 8 点伤害") and not _button_disabled("SwordTrialMove"),
		"reset restores the original positions, HP, and available move")
	if not await _click_sequence(["SwordManual_returning_tide", "SwordTrialCast"]):
		return false
	check(_visible_label_contains("击退 2 格") and _visible_label_contains("砚秋气血 16/16"),
		"the same trial executes a displacement that prevents the reply")
	return await _click(CLOSE_BOOK) and _state() == before


func _leave_practice_for_a_duel() -> bool:
	if not await _click_sequence(["ActorButton_mentor_zhixian", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton", "ActionButton_go_to_mountain",
		"ResultContinueButton"]):
		return false
	var before := _state()
	if not await _click("ActionButton_listening_rain") or not await _wait_for_phase("result", 240):
		return false
	var trained := _state()
	check(trained.last_result.action_id == "listening_rain" and trained.counts.listening_rain == 1
		and trained.slot == before.slot + 1 and trained.stats.energy == before.stats.energy - 22,
		"the original animation awards one practice at the original cost")
	await _check_layout("practice result", ["SwordTrialFromResult", "ResultContinueButton", "ScenePanel"])
	await _capture("02-practice.png", "the cultivation result links directly to the practiced style")
	if not await _click_sequence(["SwordTrialFromResult", "SwordTrialCast"]):
		return false
	var title := app.call("ui_control", "SwordTrialTitle") as Label
	check(title != null and title.text == "穿云剑" and _visible_label_contains("共 8 点伤害")
		and _visible_label_contains("砚秋气血 10/16"), "standing still hits both dummies and takes their real reply")
	check(_state() == trained, "the contextual trial leaves the practice receipt exact")
	await _capture("03-from-result.png", "the trial opens on the learned style and shows the price of standing still")
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	root.push_input(escape)
	await process_frame
	await process_frame
	check(_has_control("SwordTrialFromResult") and not _has_control("SwordManualPanel")
		and _state() == trained, "Escape returns to the same ready-to-read training receipt")
	if not await _click_sequence(["SaveButton", "ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(trained, 90), "the normal save restores just the training result")
	if not await _click_sequence(["ResultContinueButton", "ActionButton_begin_mountain_duel"]):
		return false
	check(not _button_disabled("pierce") and _button_disabled("swift_swallow_sweep"),
		"the live duel unlocks only the style learned in real practice")
	var playback := app.call("ui_control", "BattlePlayback") as Control
	if not await _click_sequence(["pierce", "4,2"]) or not await _wait_for_playback_end(playback):
		return false
	check(_audit().sparring.units[1].hp == 6, "the same thrust hits Tinglan two tiles away in a live duel")
	return await _click_sequence(["SparringLeave", "ResultContinueButton", "NewRunButton", "ConfirmAcceptButton"]) \
		and _state().run_id != trained.run_id and _state().counts.is_empty()
