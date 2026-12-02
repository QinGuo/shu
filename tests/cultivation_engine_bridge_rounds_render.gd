extends "res://tests/cultivation_engine_counter_evidence_render.gd"

const ReviewScene := preload("res://scenes/demos/cultivation_engine_v31_bridge_rounds.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-bridge-rounds"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the bridge review uses a native battle window")
	test_store_dir = _allocate_store_dir()
	app = ReviewScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		check(await _play_round_review(qa_size.x >= 1000), "the battle, review and street receipt tell the same outcome")
	_finish()


func _play_round_review(defend: bool) -> bool:
	if not await _enter_town() or not await _walk_hint("su_ahe"):
		return false
	if not await _click_sequence([REVIEW, "DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _walk_hint("bridge_post") or not await _click("BridgeEscortButton"):
		return false
	var before := _state()
	check(_audit().sparring.objective.hp == 12 and not _has_control("BridgeReviewButton"),
		"the real bridge starts with a fresh basket and no recorded rounds")
	if defend:
		if not await _strike_or_wait("3,2") or not await _strike_or_wait("guard"):
			return false
		check(not _has_control("BridgeReviewButton"), "player actions alone do not publish an unfinished round")
	if not await _strike_or_wait("SparringEnd"):
		return false
	var first: Dictionary = _audit().sparring
	var first_hp := 12 if defend else 6
	check(first.round == 2 and first.objective.hp == first_hp, "the actual first turn produces the intended objective change")
	if not await _click("BridgeReviewButton"):
		return false
	check(_label_contains("BridgeReviewTotals", "药篓耐久 12 → %d" % first_hp), "the review shows the true before and after basket strength")
	check(_label_contains("BridgeReviewEvents", "江砚秋进入守势" if defend else "拦桥客击中药篓 · −6"),
		"the review attributes the consequence to the real move or enemy")
	if defend:
		check(_label_contains("BridgeReviewEvents", "江砚秋移至第 4 列第 3 行"), "the defending step is recorded in the correct round")
	await _check_layout("round ledger", ["BridgeReviewPanel", "BridgeReviewRound1", "BridgeReviewTotals",
		"BridgeReviewEvents", "BridgeReviewReplay", "BridgeReviewClose"])
	await _capture("01-first-round.png", "the first review names the real sources of damage and the remaining basket")
	if not await _click("BridgeReviewReplay"):
		return false
	check(_audit().sparring == first and _state() == before and _button_disabled("BridgeReviewButton"),
		"replay locks its controls and leaves the settled board and host unchanged")
	var display := app.call("ui_control", "BattlePlayback") as Control
	if defend:
		if not await _wait_for_journey_playback(display):
			return false
	else:
		if not await _click("BattleSkip"):
			return false
	check(_audit().sparring == first and _state() == before and not display.visible,
		"completion or skip returns to the exact live second turn")
	if not await _strike_or_wait("SparringEnd") or not await _click("BridgeReviewButton"):
		return false
	var terminal: Dictionary = _audit().sparring
	check(terminal.phase == ("won" if defend else "lost"), "the first defense choice leads to actual success or loss")
	check(_label_contains("BridgeReviewTotals", "药篓耐久 %d → %d" % [first_hp, int(terminal.objective.hp)])
		and _has_control("BridgeReviewRound2"), "the settled board also has a separate second-round report")
	await _capture("02-last-round.png", "the last round remains readable before leaving the bridge")
	if not await _click("BridgeReviewRound1") or not await _click("BridgeReviewClose"):
		return false
	check(_audit().sparring == terminal, "changing the round page and closing never rewinds a finished fight")
	if not await _click("SparringLeave"):
		return false
	var settled := _state()
	var basket_text := "药篓耐久 %d/%d" % [int(terminal.objective.hp), int(terminal.objective.max_hp)]
	check(settled.phase == "result" and settled.flags.escort_delivered == defend
		and int(settled.slot) == int(before.slot) + 1 and settled.exploration == before.exploration,
		"the live host settles one crossing at the same street position")
	check(basket_text in settled.last_result.message
		and ("交割时" if defend else "药篓损尽") in settled.last_result.message,
		"the ordinary street receipt retains the actual finish reason and basket condition")
	await _capture("03-return.png", "the street receipt retains the observed outcome")
	if not await _click_sequence(["SaveButton", "ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(settled, 90),
		"the precise receipt survives save and load without creating another battle")
	if defend:
		return await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]) and not _state().flags.escort_resolved
	return await _check_next_day_relay()


func _check_next_day_relay() -> bool:
	if not await _click("ResultContinueButton") or not await _walk_hint("mountain_exit"):
		return false
	if not await _click_sequence(["ResultContinueButton", "ActionButton_escort_report_close", "ResultContinueButton",
		"ActionButton_rest_practice", "ResultContinueButton"]) or not await _enter_town():
		return false
	check(_state().day == 2 and "补运已开" in _route_status(), "loss leads through the real report into next-day relay")
	if not await _walk_hint("bridge_post") or not await _click("BridgeEscortButton"):
		return false
	check(not _has_control("BridgeReviewButton") and _audit().sparring.objective.hp == 8, "the relay has its own fresh ledger and lighter basket")
	if not await _click("SparringLeave"):
		return false
	check("主动撤回" in _state().last_result.message and "药篓耐久 8/8" in _state().last_result.message,
		"choosing to turn back records a healthy basket rather than a lost load")
	return true


func _strike_or_wait(control: String) -> bool:
	var display := app.call("ui_control", "BattlePlayback") as Control
	return await _click(control) and await _wait_for_journey_playback(display)
