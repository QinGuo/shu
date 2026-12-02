extends "res://tests/cultivation_engine_first_outing_render.gd"

const ReviewScene := preload("res://scenes/demos/cultivation_engine_v51_first_journey_review.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-first-journey-review"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the full opening runs in the native window")
	test_store_dir = _allocate_store_dir()
	app = ReviewScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	var late := qa_size.x < 1000
	if (await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _first_outing_mentor(late)
			and await _click_sequence(["ActionButton_go_to_mountain", DONE])):
		check(await _compare_outings(late) and await _travel_planned_outing(late) and await _return_from_first_trip(late)
			and await _review_first_trip(late), "the plan, actual trip and next morning link together")
	else:
		check(false, "reach the real fixed-scene mentor and back mountain")
	_finish()


func _compare_outings(late: bool) -> bool:
	var origin := _state()
	if not await _click("FirstOutingPlan"):
		return false
	check(_outing_button_contains(DIRECT, "用 1时辰 · 到镇精力 %d" % int(origin.stats.energy)),
		"the direct route shows free walking after the single travel hour")
	if not await _click("DayPlanAdd_returning_tide"):
		return false
	check(_outing_button_contains(PRACTICE_ROUTE, "用 2时辰") and _outing_button_contains(TRIAL_ROUTE, "用 3时辰"),
		"both choices show the exact cumulative hours")
	check(_outing_button_contains(PRACTICE_ROUTE, "午时到 · 仍可验货" if late else "巳时到 · 仍可验货")
		and _outing_button_contains(TRIAL_ROUTE, "申时到 · 已经收簿" if late else "午时到 · 仍可验货")
		and _state() == origin, "the same practice shows two real timing outcomes without charging")
	var expected_energy: int = int(origin.stats.energy) - int(app.get("_session").pack.actions.returning_tide.costs.energy)
	check(_outing_button_contains(PRACTICE_ROUTE, "到镇精力 %d" % expected_energy)
		and _outing_button_contains(TRIAL_ROUTE, "到镇精力 %d" % expected_energy),
		"the practice cost is reflected and the trial adds no energy charge")
	await _check_layout("first trip choices", [PRACTICE_ROUTE, TRIAL_ROUTE, "DayPlanClose"])
	await _capture("00-budget.png", "the player compares arrival, remaining energy and hours")
	return await _click_sequence([TRIAL_ROUTE, "DayPlanStart"]) and await _wait_for_phase("result", 360) and await _click(DONE)


func _return_from_first_trip(late: bool) -> bool:
	if not await _click(DONE):
		return false
	if late:
		if not await _follow("luo_songnian") or not await _click_sequence(["ChoiceButton_learn_tray_knot",
				"DialogContinueButton", "DialogContinueButton", DONE]):
			return false
	else:
		if not await _follow("bridge_post") or not await _click("BridgeEscortButton"):
			return false
		var playback := app.call("ui_control", "BattlePlayback") as Control
		for id: String in ["3,2", "SparringEnd", "SparringEnd"]:
			if not await _click(id) or not await _wait_for_journey_playback(playback):
				return false
		if not await _click_sequence(["SparringLeave", DONE]):
			return false
	if not await _follow("mountain_exit") or not await _click(DONE):
		return false
	return late or await _click_sequence(["ActionButton_escort_report_pass", DONE])


func _review_first_trip(late: bool) -> bool:
	var before := _state()
	var trial := "收剑离场" if late else "守住药篓"
	var arrival := "申时 · 药铺已收簿" if late else "午时 · 仍可验货"
	if not await _click("ActorButton_mentor_zhixian"):
		return false
	check(_intent_text("FirstJourneyReview", trial) and _intent_text("FirstJourneyReview", arrival),
		"the mentor view pairs the real trial receipt with the actual first arrival")
	await _check_layout("mentor remembers the actual trip", ["FirstJourneyReview", "ChoiceButton_write_journey_entry"])
	await _capture("03-mentor.png", "the mentor choice shows the actual first visit")
	if not await _click_sequence(["ChoiceButton_write_journey_entry", "DialogContinueButton"]):
		return false
	var result := _state()
	check(_intent_text("JourneyHomeResultRoute", "街西还匾" if late else "石桥交割")
		and _intent_text("JourneyHomeResultDetail", arrival)
		and _intent_text("FirstJourneyLesson", "第 %d 日起" % (int(result.day) + 1))
		and result.slot == before.slot and result.stats == before.stats, "inscription connects the actual outcome to the correct lesson day without fees")
	await _capture("04-written.png", "the written outcome and next morning are legible")
	if not await _click_sequence(["SaveButton", DONE, "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(result, 90), "loading restores the same completed arrival receipt")
	if not await _click_sequence([DONE, "JourneyJournalOpen"]):
		return false
	check(_intent_text("JourneyReceiptHomeText", arrival), "the same first arrival survives in the portable journal")
	if not await _click_sequence(["JourneyJournalClose", DAWN, "ConfirmAcceptButton", DONE, "ActionButton_open_morning_lesson"]):
		return false
	check(_has_control("ChoiceButton_choose_root") and _has_control("ChoiceButton_choose_stride")
		and _visible_label_contains("仍走到街西送还竹匾" if late else "石桥交了差"),
		"the promised morning lesson is actually offered by the mentor")
	var choice := "ChoiceButton_choose_stride" if late else "ChoiceButton_choose_root"
	if not await _click_sequence([choice, "DialogContinueButton", DONE]):
		return false
	check(_state().flags.morning_lesson_done and _state().day == int(result.day) + 1
		and _intent_text("MorningLessonStatus", "活步" if late else "定桩"), "the next day settles the chosen training once")
	if not await _click_sequence(["ActionButton_go_to_mountain", DONE, "ActionButton_begin_sparring"]):
		return false
	var board: Dictionary = _audit().sparring
	check(board.units[0].guarded == not late and ("活步" if late else "定桩") in board.log.back(),
		"the next real fight starts with the stance that was just learned")
	if not await _click_sequence(["SparringLeave", DONE, "NewRunButton", "ConfirmAcceptButton", "JourneyJournalOpen"]):
		return false
	return not _has_control("JourneyReceiptHomeText")
