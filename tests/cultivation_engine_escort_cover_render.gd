extends "res://tests/cultivation_engine_bridge_tokens_render.gd"

const CoverScene := preload("res://scenes/demos/cultivation_engine_v33_escort_cover.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-escort-cover"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "companion training and crossing use a real native window")
	test_store_dir = _allocate_store_dir()
	app = CoverScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		if await _learn_cover():
			check(await _cover_the_crossing(qa_size.x < 1000), "the played lesson carries through to the result")
		else:
			check(false, "the companion lesson settles through the real scene")
	_finish()


func _learn_cover() -> bool:
	if not await _click_sequence(["ActionButton_go_to_mountain", "ResultContinueButton"]):
		return false
	var start := _state()
	if not await _click("ActorButton_disciple_tinglan"):
		return false
	var swap := await _fresh_button("ChoiceButton_drill_swap")
	var cover := await _fresh_button("ChoiceButton_drill_cover")
	check(swap != null and cover != null and "相邻互换" in swap.text and "首击减 3" in cover.text
		and "1时辰" in cover.text and "8" in cover.text,
		"both permanent lessons show their distinct uses, price and finishing time")
	await _check_layout("companion choices", ["ChoiceButton_drill_swap", "ChoiceButton_drill_cover", "ChoiceButton_drill_later"])
	await _capture("00-choices.png", "two distinct lesson offers appear beside the original mountain scene")
	if not await _click_sequence(["ChoiceButton_drill_later", "DialogContinueButton", "ResultContinueButton"]):
		return false
	check(_state().stats == start.stats and _state().slot == start.slot, "leaving the choice changes neither time nor energy")
	if not await _click_sequence(["ActionButton_open_companion_drills", "ChoiceButton_drill_cover", "DialogContinueButton"]):
		return false
	var trained := _state()
	check(trained.flags.companion_cover_learned and not trained.flags.companion_swap_learned
		and trained.slot == start.slot + 1 and trained.stats.energy == start.stats.energy - 8,
		"the lesson settles once through the normal result")
	await _capture("01-lesson-result.png", "the result shows the practice and resources actually spent")
	if not await _click_sequence(["SaveButton", "ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(trained, 90), "the exact lesson result reloads")
	if qa_size.x < 1000 and not await _check_training_cutoff(trained):
		return false
	return await _click_sequence(["ResultContinueButton", "ActionButton_return_to_corridor", "ResultContinueButton"])


func _check_training_cutoff(trained: Dictionary) -> bool:
	if not await _click_sequence(["ResultContinueButton", "ActionButton_rest_practice",
			"ResultContinueButton", "ActorButton_disciple_tinglan"]):
		return false
	check(_label_contains("CompanionTravelForecast", "已经收簿"),
		"the remaining lesson warns when it would put arrival after the inspection cutoff")
	await _check_layout("late lesson", ["CompanionTravelForecast", "ChoiceButton_drill_swap", "ChoiceButton_drill_later"])
	await _capture("06-late-lesson.png", "the choice warns about the actual lost inspection window")
	if not await _click_sequence(["ChoiceButton_drill_later", "DialogContinueButton", "ResultContinueButton",
			"LoadButton", "ConfirmAcceptButton"]):
		return false
	return await _wait_for_snapshot(trained, 90)


func _cover_the_crossing(review: bool) -> bool:
	if not await _enter_town() or not await _walk_hint("su_ahe"):
		return false
	if not await _click_sequence([REVIEW, "DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _walk_hint("bridge_post") or not await _click("BridgeEscortButton"):
		return false
	check(_button_disabled("cover"), "Jiang cannot wield Tinglan's lesson")
	if not await _strike_or_wait("1,3") or not await _click("tinglan") or not await _strike_or_wait("2,3"):
		return false
	check(not _button_disabled("cover") and _button_disabled("swap")
		and _label_contains("BattleEstimate", "12 → 6"), "the adjacent companion can select the one trained lesson")
	if review and not await _click("BattleReviewToggle"):
		return false
	if not await _click("cover"):
		return false
	var before: Dictionary = _audit().sparring
	if review:
		if not await _click("2,2"):
			return false
	else:
		var tile := await _fresh_button("2,2")
		if tile == null:
			return false
		var hover := InputEventMouseMotion.new()
		hover.position = root.get_final_transform() * (tile.get_global_transform_with_canvas() * (tile.size * 0.5))
		hover.global_position = hover.position
		root.push_input(hover)
		await process_frame
		await process_frame
	check(_label_contains("BattleEstimate", "12 → 9") and _audit().sparring == before,
		"aiming at the basket changes the forecast by three and leaves the live board alone")
	var controls: Array[String] = ["cover", "2,2", "BattleEstimate", "SparringEnd"]
	if review:
		controls.append("BattleConfirm")
	await _check_layout("cover forecast", controls)
	await _capture("02-cover-forecast.png", "the real preview includes the durability and the cost of the incoming strike")
	if not await _strike_or_wait("BattleConfirm" if review else "2,2"):
		return false
	check(_audit().sparring.objective.cover == 3 and _figure_state().objective.hp == 12
		and _button_disabled("cover"), "the stance is active, the basket is still full and Tinglan has acted")
	await _capture("03-cover-active.png", "the illustrated basket has a visible jade guard ring")
	if not await _end_cover_round(review):
		return false
	var settled: Dictionary = _audit().sparring
	var display := app.call("ui_control", "BattlePlayback") as Control
	check(settled.objective.hp == 9 and not settled.objective.has("cover"), "the first actual blow matches the earlier forecast")
	if not await _click("BridgeReviewButton"):
		return false
	check(_label_contains("BridgeReviewTotals", "药篓耐久 12 → 9")
		and _label_contains("BridgeReviewEvents", "护篓挡下 3 点"), "the review reports the actual damage absorbed")
	await _check_layout("cover round review", ["BridgeReviewTotals", "BridgeReviewEvents", "BridgeReviewReplay", "BridgeReviewClose"])
	await _capture("04-round-review.png", "the review explains the difference between the incoming blow and the damage")
	if not await _click("BridgeReviewReplay") or not await _wait_for_journey_playback(display):
		return false
	check(_audit().sparring == settled, "replaying the defense leaves the settled battle unchanged")
	if not await _end_cover_round(review) or not await _click("SparringLeave"):
		return false
	check(_state().flags.escort_delivered and "药篓耐久 3/12" in _state().last_result.message,
		"the original receipt records the victory and the exact remaining basket")
	await _capture("05-receipt.png", "the normal receipt records delivery with the actual basket durability")
	return await _after_cover_crossing()


func _after_cover_crossing() -> bool:
	if not await _click_sequence(["ResultContinueButton", "NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().scene == "tingyu_corridor" and not _state().flags.companion_cover_learned,
		"a new run clears the learned skill")
	return true


func _end_cover_round(review: bool) -> bool:
	if review:
		return await _click("SparringEnd") and await _strike_or_wait("BattleConfirm")
	return await _strike_or_wait("SparringEnd")
