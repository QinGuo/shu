extends "res://tests/cultivation_engine_first_outing_render.gd"

const HandoffScene := preload("res://scenes/demos/cultivation_engine_v47_companion_handoff.tscn")
const TINGLAN := "ActorButton_disciple_tinglan"
const CHOOSE_COVER := "ChoiceButton_handoff_cover"
const CHOOSE_SWAP := "ChoiceButton_handoff_swap"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-companion-handoff"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the companion scene runs in a real native window")
	test_store_dir = _allocate_store_dir()
	app = HandoffScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	var withdrawal := qa_size.x < 1000
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		check(await _real_crossing(withdrawal) and await _discuss_handoff(withdrawal) and await _use_new_role(withdrawal),
			"the actual history leads to the role choice and into the next fight")
	else:
		check(false, "start the real chapter")
	_finish()


func _real_crossing(withdrawal: bool) -> bool:
	if not await _click_sequence(["ActionButton_go_to_mountain", DONE, TINGLAN, "ChoiceButton_drill_cover", "DialogContinueButton", DONE,
			TINGLAN, "ChoiceButton_drill_swap", "DialogContinueButton", DONE, "ActionButton_return_to_corridor", DONE,
			"ActionButton_go_to_town", DONE]):
		return false
	if not await _follow("su_ahe") or not await _click_sequence(["ChoiceButton_review_baskets", "DialogContinueButton", DONE]):
		return false
	if not await _follow("bridge_post") or not await _click("BridgeEscortButton"):
		return false
	if not withdrawal:
		var playback := app.call("ui_control", "BattlePlayback") as Control
		if not await _click("1,3") or not await _wait_for_journey_playback(playback):
			return false
		if not await _click_sequence(["tinglan", "2,3"]) or not await _wait_for_journey_playback(playback):
			return false
		if not await _click_sequence(["cover", "2,2"]) or not await _wait_for_journey_playback(playback):
			return false
		for _round in 2:
			if not await _click("SparringEnd") or not await _wait_for_journey_playback(playback):
				return false
	if not await _click_sequence(["SparringLeave", DONE]) or not await _follow("mountain_exit"):
		return false
	var report := "ActionButton_escort_report_close" if withdrawal else "ActionButton_escort_report_pass"
	return await _click_sequence([DONE, report, DONE, "ActionButton_go_to_mountain", DONE])


func _discuss_handoff(withdrawal: bool) -> bool:
	var before := _state()
	if not await _click(TINGLAN):
		return false
	check(_visible_label_contains("撤得及时" if withdrawal else "那一下我接住了"),
		"the real character speaks about the actual crossing")
	var option := await _fresh_button(CHOOSE_SWAP if withdrawal else CHOOSE_COVER)
	if option == null:
		return false
	check("1时辰" in option.text and "精力−8" in option.text, "the real commitment has a visible cost")
	await _check_layout("different bridge recollections", [CHOOSE_COVER, CHOOSE_SWAP, "ChoiceButton_handoff_later"])
	await _capture("00-conversation.png", "Tinglan recalls the actual journey beside the choices")
	if not await _click_sequence(["ChoiceButton_handoff_later", "DialogContinueButton", DONE]):
		return false
	check(_state().slot == before.slot and _state().stats == before.stats, "postponing is free")
	if not await _click_sequence([TINGLAN, CHOOSE_SWAP if withdrawal else CHOOSE_COVER, "DialogContinueButton"]):
		return false
	var settled := _state()
	check(settled.stats.energy == before.stats.energy - 8 and settled.flags.companion_handoff_done,
		"the chosen lesson settles in the normal result")
	await _capture("01-settled.png", "the character's response is reflected in the paid practice receipt")
	if not await _click_sequence(["SaveButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	return await _wait_for_snapshot(settled, 90) and await _click(DONE)


func _use_new_role(withdrawal: bool) -> bool:
	if not await _click_sequence(["ActionButton_begin_sparring", "BattleReviewToggle"]):
		return false
	var playback := app.call("ui_control", "BattlePlayback") as Control
	var target := "3,4" if withdrawal else "2,2"
	var role := "swap" if withdrawal else "cover"
	if withdrawal and not await _battle_action(["3,3"], playback):
		return false
	if not await _click_sequence([role, target]):
		return false
	check(_intent_text("BattleEstimate", "换位并守势" if withdrawal else "12 → 9"),
		"the normal forecast already uses Jiang in the selected role")
	await _check_layout("reassigned battle role", [role, "BattleEstimate", "BattleConfirm", "SparringEnd"])
	await _capture("02-role-preview.png", "the battle shows what the player can do with Jiang")
	if not await _battle_action([], playback):
		return false
	if withdrawal:
		check(_audit().sparring.units[0].pos == [3, 4] and _audit().sparring.units[0].guarded, "Jiang changes place and adopts guard")
	else:
		if not await _click("tinglan"):
			return false
		check(_button_disabled("swap"), "Tinglan cannot spend a second teamwork action this round")
		if not await _battle_action(["SparringEnd"], playback):
			return false
		check(_audit().sparring.objective.hp == 9 and not _button_disabled("swap"), "cover reduces real damage and leaves the next round open")
	if not await _click("SparringLeave"):
		return false
	return "砚秋按约" in str(_state().last_result.message)
