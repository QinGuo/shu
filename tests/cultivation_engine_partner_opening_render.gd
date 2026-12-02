extends "res://tests/cultivation_engine_first_journey_review_render.gd"

const PartnerScene := preload("res://scenes/demos/cultivation_engine_v52_partner_opening.tscn")
const PARTNER_BUTTON := "ActionButton_open_partner_opening"
const PARTNER_ACTOR := "ActorButton_disciple_tinglan"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-partner-opening"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the apprentice and board run in a native window")
	test_store_dir = _allocate_store_dir()
	app = PartnerScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	var rooted := qa_size.x >= 1000
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		check(await _prepare_pair(rooted) and await _practice_pair(rooted) and await _test_pair_in_battle(rooted),
			"the two actual pupils bring distinct choices from the fixed scenes into the board")
	else:
		check(false, "open the game and hear the real mentor")
	_finish()


func _prepare_pair(rooted: bool) -> bool:
	if not await _return_tray():
		return false
	var morning := "ChoiceButton_choose_root" if rooted else "ChoiceButton_choose_stride"
	if not await _click_sequence(["ActorButton_mentor_zhixian", "ChoiceButton_write_journey_entry", "DialogContinueButton", DONE,
			DAWN, "ConfirmAcceptButton", DONE, LEARN, morning, "DialogContinueButton", DONE, "ActionButton_go_to_mountain", DONE]):
		return false
	check(not _has_control(PARTNER_BUTTON), "the same actor has no paired opening before the original drill")
	var drill := "ChoiceButton_drill_swap" if rooted else "ChoiceButton_drill_cover"
	return await _click_sequence([PARTNER_ACTOR, drill, "DialogContinueButton", DONE])


func _practice_pair(rooted: bool) -> bool:
	var before := _state()
	if not await _click(PARTNER_ACTOR):
		return false
	var local := "定桩" if rooted else "活步"
	var companion := "活步" if rooted else "定桩"
	var accept := "ChoiceButton_practice_partner_opening"
	var button := await _fresh_button(accept)
	if button == null:
		return false
	check("精力−8" in button.text and "1时辰" in button.text and _intent_text("PartnerOpeningForecast", "砚秋 · " + local)
		and _intent_text("PartnerOpeningForecast", "听岚 · " + companion), "the live conversation shows distinct paired stances and the price")
	await _check_layout("partner response", ["PartnerOpeningForecast", accept, "ChoiceButton_partner_opening_later"])
	await _capture("00-choice.png", "Tinglan responds to the real morning stance")
	if not await _click_sequence(["ChoiceButton_partner_opening_later", "DialogContinueButton", DONE]):
		return false
	check(_state().slot == before.slot and _state().stats == before.stats and _has_control(PARTNER_BUTTON),
		"deferring allows other activity without charging")
	if not await _click_sequence([PARTNER_ACTOR, accept, "DialogContinueButton"]):
		return false
	var trained := _state()
	check(trained.flags.partner_opening_done and trained.stats.energy == before.stats.energy - 8
		and trained.slot == before.slot + 1 and _intent_text("PartnerOpeningResult", companion), "one actual settlement records the acquired stance")
	await _capture("01-result.png", "the result identifies what Tinglan learned")
	if not await _click_sequence(["SaveButton", DONE, "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(trained, 90), "the save retains the exact paid session")
	return await _click(DONE) and not _has_control(PARTNER_BUTTON)


func _test_pair_in_battle(rooted: bool) -> bool:
	if not await _click("ActionButton_begin_sparring"):
		return false
	var battle: Dictionary = _audit().sparring
	check(battle.units[0].guarded == rooted and battle.units[1].guarded != rooted
		and int(battle.units[1].get("opening_steps", 0)) == int(rooted), "both actual figures enter with the expected roles")
	var playback := app.call("ui_control", "BattlePlayback") as Control
	if not rooted:
		if not await _click("0,1") or not await _wait_for_journey_playback(playback):
			return false
	if not await _click_sequence(["tinglan", "BattleReviewToggle", "1,2" if rooted else "3,2"]):
		return false
	if rooted:
		check(not _button_disabled("BattleConfirm"), "the new extra step reaches the fourth cell")
	else:
		check(_intent_text("BattleEstimate", "沈听岚 −3"), "the actual incoming estimate uses the new guard")
	await _capture("02-opening.png", "the first round shows the new formation of the pair")
	if not await _click("BattleConfirm") or not await _wait_for_journey_playback(playback):
		return false
	if not await _battle_action(["SparringEnd"], playback):
		return false
	battle = _audit().sparring
	check(battle.round == 2 and not battle.units[0].guarded and not battle.units[1].guarded
		and (battle.units[1].pos == [1, 2] if rooted else battle.units[1].hp == 11),
		"the extra move or reduced hit really settles and the temporary guard expires")
	await _capture("03-settled.png", "settlement can be compared to the paid lesson")
	if not await _click_sequence(["SparringLeave", DONE, "NewRunButton", "ConfirmAcceptButton"]):
		return false
	return not _state().flags.partner_opening_done
