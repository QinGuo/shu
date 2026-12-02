extends "res://tests/cultivation_engine_relay_rehearsal_render.gd"

const LessonScene := preload("res://scenes/demos/cultivation_engine_v57_bridge_lesson.tscn")
const PREVIEW := "BridgeRehearsalFormation_relay_cover_trial"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-bridge-lesson"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the lesson is visible in a native window")
	test_store_dir = _allocate_store_dir()
	app = LessonScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor() and await _report_retreat():
		check(await _preview_lesson() and await _learn_and_repeat(), "the loan informs a real teaching choice and relay")
	else:
		check(false, "reach the real withdrawal report")
	_finish()


func _preview_lesson() -> bool:
	var report := _state()
	if not await _click(REHEARSAL_OPEN):
		return false
	check(_button_disabled("cover") and _button_disabled(RELAY_LAYOUT), "open on the currently learned relay loadout")
	if not await _position_party() or not await _strike_or_wait("SparringEnd") or not await _click(PREVIEW):
		return false
	check(_label_contains("SparringGoal", "花 1时辰、8 点精力")
		and _label_contains("SparringGoal", "按所学时药篓 8 → 2"), "display the real tuition and previous same-board result")
	await _check_layout("rehearsal and its comparisons", [RELAY_LAYOUT, FIRST_LAYOUT, PREVIEW, REHEARSAL_RESET, "SparringGoal", "SparringEnd"])
	await _capture("00-borrowed-start.png", "clear separation between the borrowed move, tuition and prior result")
	if not await _position_party() or not await _cover_and_end():
		return false
	check(_label_contains("SparringGoal", "本轮药篓 8 → 5")
		and _label_contains("SparringGoal", "按所学时药篓 8 → 2"), "same moves let the real protection show")
	await _capture("01-borrowed-result.png", "the protected round and baseline appear together")
	if not await _click(RELAY_LAYOUT):
		return false
	check(_button_disabled("cover") and _label_contains("SparringGoal", "借招时药篓 8 → 5"), "switching back removes the hypothetical skill")
	if not await _click(PREVIEW) or not await _click(REHEARSAL_RESET):
		return false
	check(_audit().rehearsal.objective.hp == 8 and _label_contains("SparringGoal", "上次药篓 8 → 5"),
		"reset restores the starting positions and keeps the right previous result")
	if not await _click("SparringLeave"):
		return false
	check(_state() == report and not _state().flags.companion_cover_learned, "the rehearsal does not spend time or teach a skill")
	return (await _click_sequence(["SaveButton", DONE, "LoadButton", "ConfirmAcceptButton"])
		and await _wait_for_snapshot(report, 90))


func _learn_and_repeat() -> bool:
	var before := _state()
	if not await _click_sequence([DONE, "ActionButton_go_to_mountain", DONE, "ActorButton_disciple_tinglan",
			"ChoiceButton_drill_cover", "DialogContinueButton", DONE, "ActionButton_return_to_corridor", DONE, REHEARSAL_OPEN]):
		return false
	check(_state().stats.energy == before.stats.energy - 8 and _state().flags.companion_cover_learned
		and not _has_control(PREVIEW), "actual training charges once, and the borrowed tab disappears")
	if not await _position_party() or not await _cover_and_end():
		return false
	check(_label_contains("SparringGoal", "本轮药篓 8 → 5"), "the learned move produces the same rehearsal result")
	if not await _click("SparringLeave"):
		return false
	if _state().day == 1 and not await _click_sequence(["RestToDawn", "ConfirmAcceptButton", DONE]):
		return false
	if not await _click_sequence(["ActionButton_go_to_town", DONE]) or not await _walk_hint("bridge_post"):
		return false
	if not await _click("BridgeEscortButton") or not await _position_party() or not await _cover_and_end():
		return false
	check(_audit().sparring.objective.hp == 5 and _audit().sparring.teamwork.absorbed == 3,
		"the actual relay reproduces the same move and damage")
	await _capture("02-formal-relay.png", "the learned move holds five points in the formal crossing")
	return await _click_sequence(["SparringLeave", DONE, "NewRunButton", "ConfirmAcceptButton"])


func _position_party() -> bool:
	return await _strike_or_wait("1,3") and await _click("tinglan") and await _strike_or_wait("2,3")


func _cover_and_end() -> bool:
	return await _click("cover") and await _strike_or_wait("2,2") and await _strike_or_wait("SparringEnd")
