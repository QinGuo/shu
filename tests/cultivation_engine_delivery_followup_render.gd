extends "res://tests/cultivation_engine_battle_playback_render.gd"

const FollowupScene := preload("res://scenes/demos/cultivation_engine_v19_delivery_followup.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-delivery-followup"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the return slips are rendered on a native display")
	test_store_dir = _allocate_store_dir()
	app = FollowupScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		await _play_followup(qa_size.x >= 1000)
	_finish()


func _play_followup(delivered: bool) -> bool:
	if delivered and not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "DialogContinueButton",
		"ChoiceButton_return_to_practice", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _click_sequence(["ActionButton_go_to_town", "ResultContinueButton"]) or not await _visit("su_ahe"):
		return false
	if not await _click_sequence(["ChoiceButton_review_baskets", "DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _visit("bridge_post") or not await _click("BridgeEscortButton"):
		return false
	var board := app.call("ui_control", "BattlePlayback") as Control
	if delivered:
		if not await _click("3,2") or not await _wait_for_playback_end(board):
			return false
		for round_index in 2:
			if not await _click("SparringEnd") or not await _wait_for_playback_end(board):
				return false
			check(_audit().sparring.round == 2, "the escort advances through round %d" % (round_index + 1))
	if not await _click_sequence(["SparringLeave", "ResultContinueButton"]):
		return false
	if not delivered and not await _take_the_road():
		return false
	var before := _state()
	var count := int(_town().interaction_count)
	if not await _click("TownRoute_su_ahe") or not await _wait_for_interaction(count):
		return false
	check(_state().slot == before.slot and _state().stats == before.stats and _button_disabled("SaveButton"),
		"the destination walks to a free reading with its normal safety gate")
	var record := "对岸验签" if delivered else "暂空，待收货处签收后补回"
	check(_visible_label_contains(record) and _has_control("ChoiceButton_copy_handoff"), "the displayed slips match the actual delivery outcome")
	await _check_layout("return slips", ["PhasePanel", "ChoiceButton_copy_handoff", "ChoiceButton_leave_handoff", "JournalPanel"])
	await _capture("01-return-slips.png", "the outcome-specific papers are visible beside the existing street")
	if not await _click_sequence(["ChoiceButton_leave_handoff", "DialogContinueButton", "ResultContinueButton"]):
		return false
	check(_state().slot == before.slot and not _state().flags.handoff_copied, "free reading leaves the study open")
	if not await _visit("su_ahe") or not await _click_sequence(["ChoiceButton_copy_handoff", "DialogContinueButton", "SaveButton"]):
		return false
	var copied := _state()
	check(copied.slot == before.slot + 1 and copied.stats.understanding == before.stats.understanding + 2
		and copied.flags.handoff_copied and _has_control("HandoffCopyProgress"), "the selected copy charges one hour and writes two insight to the journal")
	await _capture("02-copy-receipt.png", "the actual growth and journal lookup follow the study")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(copied, 90), "readback restores the same route and receipt")
	if not await _click("ResultContinueButton") or not await _visit("su_ahe"):
		return false
	check(_button_disabled("ChoiceButton_copy_handoff") and _visible_label_contains(record) and _visible_label_contains("两联已经校录"),
		"later visits keep the record and block a second award")
	if not await _click_sequence(["ChoiceButton_leave_handoff", "DialogContinueButton", "ResultContinueButton"]) or not await _visit("mountain_exit"):
		return false
	if not await _click("ResultContinueButton"):
		return false
	check(_state().scene == "tingyu_corridor" and _has_control("HandoffRecordTitle") and _has_control("HandoffCopyProgress"),
		"the actual papers and study entry travel back to the corridor")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().scene == "tingyu_corridor" and not _state().flags.handoff_copied, "reset clears followup progress")
	return true


func _take_the_road() -> bool:
	if not await _visit("su_ahe"):
		return false
	check(_state().last_result.action_id == "read_escort_hold" and not _has_control("ChoiceButton_copy_handoff"),
		"the first retreat shows the outstanding signature before the relay")
	if not await _click("ResultContinueButton") or not await _visit("mountain_exit"):
		return false
	if not await _click_sequence(["ResultContinueButton", "ActionButton_escort_report_close", "ResultContinueButton",
		"ActionButton_rest_practice", "ResultContinueButton", "ActionButton_go_to_town", "ResultContinueButton"]):
		return false
	if not await _visit("bridge_post"):
		return false
	return await _click_sequence(["BridgeEscortButton", "SparringLeave", "ResultContinueButton"])
