extends "res://tests/cultivation_engine_bridge_tokens_render.gd"

const FirstTrialScene := preload("res://scenes/demos/cultivation_engine_v40_first_trial.tscn")
const DONE := "ResultContinueButton"
const START_TRIAL := "FirstPracticeTrial"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-first-trial"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "check the opening in a native window")
	test_store_dir = _allocate_store_dir()
	app = FirstTrialScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		check(_label_contains("OpeningGoal_mentor_lesson_heard", "待做"), "the first duty is still open")
		check(await _opening(qa_size.x >= 1000), "both choices continue through the actual game")
	else:
		check(false, "start from the actual chapter cover")
	_finish()


func _opening(fight: bool) -> bool:
	if not await _hear_mentor():
		return false
	check(_label_contains("OpeningGoal_mentor_lesson_heard", "已成") and _label_contains("OpeningGoal_mentor_reported", "待做"),
		"hearing the mentor completes only the actual first duty")
	if not await _click_sequence(["ActionButton_rest_practice", DONE, "ActionButton_go_to_mountain", DONE]):
		return false
	var first := await _fresh_button("ActionButton_pine_wind")
	var returning := await _fresh_button("ActionButton_returning_tide")
	if first == null or returning == null:
		return false
	check(first.get_index() == 0 and returning.get_index() < 5, "all five lessons appear above the advanced options")
	await _capture("00-first-training.png", "first choices fit the actual training menu")
	if not await _click("ActionButton_returning_tide") or not await _wait_for_phase("result", 360):
		return false
	check(_label_contains("OpeningGoal_mentor_practice_finished", "已成") and _label_contains("OpeningGoal_mentor_reported", "待做"),
		"practice advances its own stage before the report")
	check(_label_contains("FirstTrialTravel", "现在下山 午时 · 仍可验货")
		and _label_contains("FirstTrialTravel", "先试剑再下山 申时 · 已经收簿"), "both arrivals reflect the actual closing time")
	await _check_layout("first sword receipt", ["FirstTrialTravel", START_TRIAL, DONE, "SwordTrialFromResult"])
	await _capture("01-first-choice.png", "the optional battle cost and both arrivals are readable")
	if fight:
		if not await _fight_with_learned_sword():
			return false
	else:
		if not await _click(DONE):
			return false
		check(not _state().counts.has("sparring_pass") and _state().slot == 2, "normal acknowledgement keeps the timely option")
	if not await _click_sequence(["ActionButton_return_to_corridor", DONE, "ActionButton_report_practice",
		"ChoiceButton_self_practice", "DialogContinueButton", "DialogContinueButton", "DialogContinueButton", DONE]):
		return false
	check(_label_contains("OpeningGoal_mentor_reported", "已成"), "the actual conversation completes the third duty")
	if not await _enter_town() or not await _walk_hint("su_ahe"):
		return false
	check(_state().slot == (4 if fight else 3), "the actual arrival agrees with the earlier comparison")
	return _has_control("ChoiceButton_take_empty_tray" if fight else "ChoiceButton_review_baskets")


func _fight_with_learned_sword() -> bool:
	if not await _click(START_TRIAL):
		return false
	check(_state().phase == "sparring" and _state().slot == 2 and not _button_disabled("push"),
		"the new button brings the same learned sword to the full battle")
	var playback := app.call("ui_control", "BattlePlayback") as Control
	if not await _click("3,2") or not await _wait_for_journey_playback(playback):
		return false
	if not await _click_sequence(["push", "4,2"]) or not await _wait_for_journey_playback(playback):
		return false
	if not await _strike_or_wait("SparringEnd") or not await _strike_or_wait("SparringEnd") or not await _click("SparringLeave"):
		return false
	check(_state().flags.sparring_passed and _state().slot == 3 and str(_state().last_result.message).contains("回澜剑 1 次"),
		"the result records the actual technique and one time spent")
	await _capture("02-trial-receipt.png", "the practice name reappears in the actual fight result")
	return await _click(DONE)
