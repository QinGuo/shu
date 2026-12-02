extends "res://tests/cultivation_engine_morning_lesson_render.gd"

const DawnScene := preload("res://scenes/demos/cultivation_engine_v42_dawn_rest.tscn")
const DAWN := "RestToDawn"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-dawn-rest"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "check day closing in the actual native window")
	test_store_dir = _allocate_store_dir()
	app = DawnScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		var finished := await _close_training_day() if qa_size.x >= 1000 else await _open_tomorrow_lesson()
		check(finished, "the selected day ends and the next activity is available")
	else:
		check(false, "reach the ordinary game view")
	_finish()


func _close_training_day() -> bool:
	if not await _click_sequence(["ActionButton_go_to_mountain", DONE, "ActionButton_returning_tide"]):
		return false
	if not await _wait_for_phase("result", 360) or not await _click_sequence([DONE, "ActionButton_return_to_corridor", DONE]):
		return false
	var before := _state()
	check(_has_control("CaseWindowStatus"), "the town information remains connected to this chapter")
	if not await _click(DAWN):
		return false
	check(_state() == before and _visible_label_contains("精力 78 → 100") and _visible_label_contains("药铺已收簿"),
		"the warning previews both actual recovery and the forfeited time window")
	await _check_layout("closing confirmation", ["ConfirmAcceptButton", "ConfirmCancelButton"])
	await _capture("00-window-choice.png", "ending the day exposes the old inspection window before settling")
	if not await _click("ConfirmCancelButton"):
		return false
	check(_state() == before and not _has_control("ConfirmAcceptButton"), "continuing today never advances the clock")
	if not await _click_sequence([DAWN, "ConfirmAcceptButton"]):
		return false
	check(_state().day == 2 and _state().slot == 0 and _state().stats.energy == 100
		and _visible_label_contains("剑术+10") and _visible_label_contains("昨日行止 · 回澜剑"),
		"the morning shows measured recovery and yesterday's real attained progress")
	await _check_layout("day recap", ["DawnTitle", "DawnGrowth", "DawnHighlights", DONE])
	await _capture("01-morning-receipt.png", "yesterday's training is summarized after the one real overnight receipt")
	if not await _click_sequence([DONE, "ActionButton_go_to_town", DONE]) or not await _follow("su_ahe"):
		return false
	return not _has_control(DAWN) and _has_control("ChoiceButton_take_empty_tray")


func _open_tomorrow_lesson() -> bool:
	if not await _return_tray() or not await _click_sequence(["ActorButton_mentor_zhixian", "ChoiceButton_write_journey_entry",
		"DialogContinueButton", DONE]):
		return false
	var before := _state()
	if not await _click_sequence([DAWN, "ConfirmAcceptButton"]):
		return false
	var saved := _state()
	check(saved.day == before.day + 1 and saved.slot == 0 and _visible_label_contains("今日可学晨课"),
		"the single rollover shows the genuinely unlocked lesson")
	if not await _click_sequence(["SaveButton", DONE, "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(saved, 90) and _visible_label_contains("今日可学晨课"),
		"the same morning result is restored from disk")
	await _check_layout("lesson morning", ["DawnTitle", "DawnReceipt", "DawnOpportunity", DONE])
	await _capture("00-lesson-morning.png", "the new day's existing opportunity follows the overnight result")
	return await _click_sequence([DONE, "ActorButton_mentor_zhixian"]) and _has_control("ChoiceButton_choose_stride")
