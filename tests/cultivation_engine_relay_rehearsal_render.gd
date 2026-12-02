extends "res://tests/cultivation_engine_bridge_rehearsal_render.gd"

const RelayRehearsalScene := preload("res://scenes/demos/cultivation_engine_v55_relay_rehearsal.tscn")
const FIRST_LAYOUT := "BridgeRehearsalFormation_begin_escort"
const RELAY_LAYOUT := "BridgeRehearsalFormation_begin_escort_relay"
const DONE := "ResultContinueButton"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-relay-rehearsal"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "both layouts use the actual native board")
	test_store_dir = _allocate_store_dir()
	app = RelayRehearsalScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor() and await _report_retreat():
		var learned := await _compare_layouts()
		var followed := await _formal_relay() if qa_size.x >= 1000 and learned else (await _try_cover_lesson() if learned else false)
		check(learned and followed, "practice follows the real report and carries into the next decision")
	else:
		check(false, "start with the real mentor, inspection and first retreat")
	_finish()


func _report_retreat() -> bool:
	if not await _click_sequence(["ActionButton_go_to_town", DONE]) or not await _walk_hint("su_ahe"):
		return false
	if not await _click_sequence(["ChoiceButton_review_baskets", "DialogContinueButton", DONE]) or not await _walk_hint("bridge_post"):
		return false
	if not await _click_sequence(["BridgeEscortButton", "SparringLeave", DONE]) or not await _walk_hint("mountain_exit"):
		return false
	if not await _click(DONE):
		return false
	check(not _has_control(REHEARSAL_OPEN), "the buttons appear only after reporting the first outcome")
	return await _click("ActionButton_escort_report_close")


func _compare_layouts() -> bool:
	var before := _state()
	if not await _click(REHEARSAL_OPEN):
		return false
	var relay: Dictionary = _audit().rehearsal
	check(relay.objective.hp == 8 and relay.units[1].pos == [3, 3] and _button_disabled(RELAY_LAYOUT)
		and not _has_control("SaveButton") and not _audit().has("sparring"),
		"the upcoming board opens independently of the formal departure")
	await _check_layout("compare both crossings", [FIRST_LAYOUT, RELAY_LAYOUT, "SparringGoal", REHEARSAL_RESET, "SparringEnd"])
	await _capture("00-light-basket.png", "the future arrangement is readable before departure")
	if not await _strike_or_wait("SparringEnd") or not await _click(FIRST_LAYOUT):
		return false
	var first: Dictionary = _audit().rehearsal
	check(first.objective.hp == 12 and first.units[1].pos == [3, 4] and _button_disabled(FIRST_LAYOUT)
		and not _label_contains("SparringGoal", "上次"), "the authentic first layout has its own baseline and results")
	if not await _strike_or_wait("SparringEnd") or not await _click(RELAY_LAYOUT):
		return false
	check(_audit().rehearsal == relay and _label_contains("SparringGoal", "上次药篓 8 → 2"),
		"switching back remembers only the last result of that arrangement")
	if not await _stop_the_attack() or not await _strike_or_wait("SparringEnd"):
		return false
	check(_label_contains("SparringGoal", "本轮药篓 8 → 8") and _label_contains("SparringGoal", "上次药篓 8 → 2"),
		"the real simulated interrupt can be compared to waiting")
	await _capture("01-intercepted.png", "active comparison distinguishes waiting and interrupting")
	if not await _click(FIRST_LAYOUT):
		return false
	check(_label_contains("SparringGoal", "上次药篓 12 → 6"), "the first rehearsal's own result still survives switching")
	if not await _click("SparringLeave"):
		return false
	check(_state() == before, "all rehearsal actions and comparisons leave the full report snapshot intact")
	return _state() == before


func _formal_relay() -> bool:
	if not await _click_sequence([DONE, "RestToDawn", "ConfirmAcceptButton", DONE, "ActionButton_go_to_town", DONE]):
		return false
	if not await _walk_hint("bridge_post") or not await _click("BridgeEscortButton"):
		return false
	var board: Dictionary = _audit().sparring
	check(board.objective.hp == 8 and board.units[1].pos == [3, 3], "the real relay uses the rehearsed formation")
	if not await _stop_the_attack() or not await _strike_or_wait("SparringEnd"):
		return false
	check(_audit().sparring.objective.hp == 8, "the same move and skill protect the actual light basket")
	if not await _strike_or_wait("SparringEnd") or not await _click_sequence(["SparringLeave", "SaveButton"]):
		return false
	var saved := _state()
	check(saved.flags.escort_relay_delivered and saved.last_result.delta.slots == 1
		and not saved.flags.escort_delivered, "only actual travel and the now completed relay have a settlement")
	if not await _click_sequence([DONE, "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(saved, 90), "the official outcome is safe to reload")
	if not await _click(DONE) or not await _walk_hint("mountain_exit"):
		return false
	return await _click_sequence([DONE, "ActionButton_escort_relay_report_pass", DONE, "NewRunButton", "ConfirmAcceptButton"])


func _try_cover_lesson() -> bool:
	if not await _click_sequence([DONE, "ActionButton_go_to_mountain", DONE, "ActorButton_disciple_tinglan",
			"ChoiceButton_drill_cover", "DialogContinueButton", DONE, "ActionButton_return_to_corridor", DONE, REHEARSAL_OPEN]):
		return false
	if not await _strike_or_wait("1,3") or not await _click("tinglan") or not await _strike_or_wait("2,3"):
		return false
	if not await _click("cover") or not await _strike_or_wait("2,2") or not await _strike_or_wait("SparringEnd"):
		return false
	check(_label_contains("SparringGoal", "本轮药篓 8 → 5"), "the learned cover changes the same prospective layout")
	await _capture("02-cover.png", "a real training choice can be tested on the light basket")
	return await _click_sequence(["SparringLeave", "NewRunButton", "ConfirmAcceptButton"])


func _stop_the_attack() -> bool:
	return await _click("tinglan") and await _strike_or_wait("4,3") and await _click("interrupt") and await _strike_or_wait("4,2")
