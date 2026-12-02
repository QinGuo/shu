extends "res://tests/cultivation_engine_combat_status_render.gd"

const BridgeBreathingScene := preload("res://scenes/demos/cultivation_engine_v56_bridge_breathing.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-bridge-breathing"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the bridge and dialogue open in a native window")
	test_store_dir = _allocate_store_dir()
	app = BridgeBreathingScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	var paid := qa_size.x >= 1000
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _choose_mentor(paid):
		check(await _start_dispatch(paid) and await _play_first_round(paid) and await _return_to_mentor(paid),
			"the teaching choice carries through the normal crossing and report")
	else:
		check(false, "open the original teaching choice")
	_finish()


func _choose_mentor(paid: bool) -> bool:
	if not await _click_sequence(["ActorButton_mentor_zhixian", "DialogContinueButton",
			"DialogContinueButton", "DialogContinueButton", "DialogContinueButton"]):
		return false
	check(_button_text_has("ChoiceButton_take_lesson", "石桥首轮")
		and _button_text_has("ChoiceButton_take_lesson", "1时辰"),
		"the paid option discloses the actual benefit before any settlement")
	await _check_layout("mentor choice", ["ChoiceButton_take_lesson", "ChoiceButton_return_to_practice"])
	await _capture("00-mentor-choice.png", "players compare bridge preparation with leaving immediately")
	var choice := "ChoiceButton_take_lesson" if paid else "ChoiceButton_return_to_practice"
	if not await _click_sequence([choice, "DialogContinueButton", "DialogContinueButton", "DialogContinueButton", DONE]):
		return false
	return _state().stats.energy == (92 if paid else 100) and _state().slot == (1 if paid else 0)


func _start_dispatch(paid: bool) -> bool:
	if not await _click_sequence(["ActionButton_go_to_town", DONE]) or not await _follow("su_ahe"):
		return false
	if not await _click_sequence(["ChoiceButton_review_baskets", "DialogContinueButton", DONE]) or not await _follow("bridge_post"):
		return false
	check(_intent_text("BridgeEscortHint", "砚秋带守势入场") == paid, "the real dispatch offers the learned tactic only after studying")
	await _capture("01-dispatch.png", "the dispatch repeats the effect at the point of use")
	return await _click("BridgeEscortButton")


func _play_first_round(paid: bool) -> bool:
	check(_status_tags() == ({"jiang": "调息"} if paid else {}), "the board shows Jiang's actual starting guard")
	await _check_layout("first crossing", ["jiang", "tinglan", "BattleEstimate", "SparringEnd"])
	if not await _click_sequence(["BattleReviewToggle", "4,3"]):
		return false
	var hit := "江砚秋 −1（守势挡3）" if paid else "江砚秋 −4"
	check(_intent_text("BattleEstimate", hit), "the same bridge position previews the real damage in each teaching branch")
	await _capture("02-first-round-preview.png", "the marked attack distinguishes the two teaching choices")
	var display := app.call("ui_control", "BattlePlayback") as Control
	if not await _battle_action([], display) or not await _battle_action(["SparringEnd"], display):
		return false
	var settled: Dictionary = _audit().sparring
	check(settled.units[0].hp == (15 if paid else 12) and settled.round == 2 and _status_tags().is_empty(),
		"the actual hit matches the forecast, and the first-round label expires")
	if not await _click("BridgeReviewButton"):
		return false
	check(_intent_text("BridgeReviewTotals", "江砚秋 16 → %d" % int(settled.units[0].hp))
		and _intent_text("BridgeReviewEvents", "江砚秋守势挡下 3 点") == paid,
		"the real round review accounts for the reduction")
	await _capture("03-round-review.png", "first-round damage appears in the standard recap")
	return await _click_sequence(["BridgeReviewClose", "SparringLeave", DONE])


func _return_to_mentor(paid: bool) -> bool:
	if not await _follow("mountain_exit") or not await _click_sequence([DONE, "ActionButton_escort_report_close"]):
		return false
	var report := _state()
	if not await _click("BridgeRehearsalOpen"):
		return false
	check(_audit().rehearsal.units[0].guarded == paid, "the upcoming rehearsal uses the same preparation")
	if not await _click_sequence(["SparringLeave", "SaveButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(report, 90), "the report and original mentor choice survive save and continue")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	return not _state().flags.mentor_lesson_accepted
