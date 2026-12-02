extends "res://tests/cultivation_engine_battle_playback_render.gd"

const FormationScene := preload("res://scenes/demos/cultivation_engine_v22_formation_trial.tscn")
const ENTRY := "ActionButton_begin_formation_trial"
const SWEEP := "swift_swallow_sweep"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-formation-trial"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the formation opens on a native display")
	test_store_dir = _allocate_store_dir()
	app = FormationScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		check(await _play_formation(qa_size.x < 1000), "the formation route runs from mentor dialogue to a saved victory")
	_finish()


func _play_formation(trained: bool) -> bool:
	if not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice",
		"DialogContinueButton", "DialogContinueButton", "DialogContinueButton", "ResultContinueButton",
		"ActionButton_go_to_mountain", "ResultContinueButton"]):
		return false
	var entry := app.call("ui_control", ENTRY) as Button
	check(entry != null and entry.disabled and entry.text.contains("剑坪切磋取胜后开放"),
		"the real action card describes its prerequisite")
	if not await _click("ActionButton_begin_mountain_duel"):
		return false
	var display := app.call("ui_control", "BattlePlayback") as Control
	if not await _battle_inputs(["4,1", "4,2", "SparringEnd", "3,2", "4,2"], display):
		return false
	if not await _click_sequence(["SparringLeave", "ResultContinueButton"]):
		return false
	if trained:
		if not await _click("ActionButton_swift_swallow") or not await _wait_for_phase("result", 240):
			return false
		if not await _click("ResultContinueButton"):
			return false
	entry = app.call("ui_control", ENTRY) as Button
	check(entry != null and not entry.disabled and entry.text.contains("修为+8"),
		"winning the duel opens the activity and exposes the first-win reward")
	var before := _state()
	if not await _click(ENTRY):
		return false
	display = app.call("ui_control", "BattlePlayback") as Control
	var gate := app.call("ui_control", "3,2") as Button
	check(gate.text.contains("松木栅") and gate.text.contains("6 / 6")
		and _button_disabled(SWEEP) != trained and _visible_label_contains("四回合内让三具木人停下"),
		"the board exposes the living gate, objective and exact training gate")
	await _check_layout("formation opening", ["SparringGoal", "Threat_center_dummy", "Threat_north_dummy",
		"Threat_south_dummy", "SparringEnd", "SparringLeave", "3,2"])
	await _capture("01-opening.png", "the mountain trial shows both approaches and the three enemy intents")
	if not await _battle_inputs(["2,2", "BattleReviewToggle", "3,2"], display):
		return false
	check(_visible_label_contains("松木栅 6 → 0 · 通路打开") and _audit().sparring.barricades[0].hp == 6,
		"the gate forecast explains the opening without applying it")
	await _check_layout("formation forecast", ["BattleEstimate", "BattleCancel", "BattleConfirm", "SparringEnd", "3,2"])
	await _capture("02-gate-preview.png", "the gate preview fits above the confirmation controls")
	if not await _click("BattleConfirm") or not await _wait_for_cue(display, "barricade_damage", "jiang"):
		return false
	var impact: Dictionary = display.get("current_event")
	check(impact.target_id == "pine_gate" and impact.amount == 6 and _visible_label_contains("松木栅 · 受击 6"),
		"the gate preview matches the actual playback frame")
	if not await _wait_for_playback_end(display) or not await _click("BattleReviewToggle"):
		return false
	check(_audit().sparring.barricades[0].hp == 0 and not gate.text.contains("松木栅"),
		"the broken gate vacates its cell")
	var won: bool
	if trained:
		won = await _sweep_route(display)
	else:
		won = await _battle_inputs(["tinglan", "5,4", "5,3", "SparringEnd", "jiang", "4,2",
			"5,2", "tinglan", "5,3", "5,2", "SparringEnd", "jiang", "4,1", "5,1"], display)
	if not won:
		return false
	var awaiting_receipt := _state()
	check(_audit().sparring.phase == "won" and _audit().sparring.round == 3
		and awaiting_receipt.slot == before.slot and awaiting_receipt.day == before.day
		and awaiting_receipt.stats == before.stats and not awaiting_receipt.flags.formation_cleared,
		"the third-round victory awaits settlement without charging time")
	if not await _click_sequence(["SparringLeave", "SaveButton"]):
		return false
	var receipt := _state()
	check(receipt.flags.formation_cleared and receipt.last_result.delta.slots == 1
		and receipt.stats.cultivation == before.stats.cultivation + 8 and receipt.counts.formation_trial_pass == 1,
		"one normal receipt gives eight cultivation and spends one hour")
	await _capture("04-receipt.png", "the mountain scene shows the victory receipt and its correct growth")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(receipt, 90), "loading returns to the exact victory receipt")
	if not await _click_sequence(["ResultContinueButton", "NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().run_id != receipt.run_id and not _state().flags.formation_cleared,
		"a new run has neither the prior victory nor its reward")
	return true


func _sweep_route(display: Control) -> bool:
	if not await _battle_inputs(["SparringEnd", "move", "4,2", SWEEP, "BattleReviewToggle", "5,2"], display):
		return false
	check(_visible_label_contains("预计打出 12 点伤害") and _audit().sparring.units[2].hp == 10,
		"the real sweep preview gives the total across the formation before damage")
	await _check_layout("sweep forecast", ["BattleEstimate", "BattleCancel", "BattleConfirm", "SparringEnd", "5,4"])
	var legend := _find_label(app, "点格子可先看走位和伤害")
	check(legend != null and Rect2(Vector2.ZERO, Vector2(LOGICAL_SIZE)).encloses(legend.get_global_rect()),
		"the sweep forecast keeps the board legend inside the window")
	await _capture("03-sweep-preview.png", "the sweep selects all three enemy cells")
	if not await _battle_inputs(["BattleConfirm", "BattleReviewToggle"], display):
		return false
	var units: Array = _audit().sparring.units
	check(units[2].hp == 6 and units[3].hp == 2 and units[4].hp == 2, "the sweep applies four to each displayed dummy")
	return await _battle_inputs(["tinglan", "5,4", "5,3", "SparringEnd", "jiang", SWEEP,
		"5,2", "tinglan", "5,3", "5,2"], display)


func _battle_inputs(ids: Array[String], display: Control) -> bool:
	for id: String in ids:
		if not await _click(id) or not await _wait_for_playback_end(display):
			return false
	return true
