extends "res://tests/cultivation_engine_partner_opening_render.gd"

const CombatStatusScene := preload("res://scenes/demos/cultivation_engine_v53_combat_status.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-combat-status"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the illustrated combat status gets a native window")
	test_store_dir = _allocate_store_dir()
	app = CombatStatusScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		if qa_size.x >= 1000:
			check(await _prepare_pair(false) and await _practice_pair(false) and await _play_opening(),
				"the opening lesson agrees with the actual board, forecast and review")
		else:
			check(await _prepare_bridge() and await _play_bridge_guard(),
				"the same display tracks ordinary guard and the bridge's basket shield")
	else:
		check(false, "start with the original fixed-scene mentor")
	_finish()


func _play_opening() -> bool:
	if not await _click("ActionButton_begin_sparring"):
		return false
	check(_status_tags() == {"jiang": "活步", "tinglan": "定桩"}
		and _button_text_has("jiang", "可移4格") and _button_text_has("tinglan", "可移3格"),
		"valid move ranges and first-round statuses are immediately visible for each ally")
	await _check_layout("opening cards", ["jiang", "tinglan", "BattleEstimate", "SparringEnd"])
	await _capture("00-opening.png", "opening statuses are legible on both sides of the board")
	var display := app.call("ui_control", "BattlePlayback") as Control
	if not await _click("0,1") or not await _wait_for_journey_playback(display):
		return false
	check(_status_tags() == {"tinglan": "定桩"} and _button_text_has("jiang", "已移步 · 可出招"),
		"the blue move badge expires immediately and playing a move preserves the attack")
	if not await _click_sequence(["tinglan", "BattleReviewToggle", "3,2"]):
		return false
	check(_intent_text("BattleEstimate", "沈听岚 −3（守势挡3）") and _status_tags().get("tinglan") == "定桩",
		"the existing preview uses the real guard and shows the damage without moving")
	await _capture("01-preview.png", "the left status and right damage markers have distinct positions")
	if not await _click("BattleCancel") or not await _battle_action(["3,2"], display) or not await _battle_action(["SparringEnd"], display):
		return false
	var settled: Dictionary = _audit().sparring
	check(settled.units[1].hp == 11 and settled.round == 2 and _status_tags().is_empty()
		and _button_text_has("tinglan", "可移3格 · 可出招"), "the hit is real and the expired stance is no longer shown")
	if not await _click("BridgeReviewButton"):
		return false
	check(_intent_text("BridgeReviewTotals", "沈听岚 14 → 11") and _intent_text("BridgeReviewEvents", "沈听岚守势挡下 3 点"),
		"the official round record identifies the guard and settled damage")
	await _capture("02-review.png", "the saved outcome and precise guard reduction agree")
	if not await _click("BridgeReviewReplay") or not await _wait_for_journey_playback(display):
		return false
	check(_audit().sparring == settled and _status_tags().is_empty(), "replay returns the same live turn and new statuses")
	return await _click_sequence(["SparringLeave", DONE, "NewRunButton", "ConfirmAcceptButton"])


func _prepare_bridge() -> bool:
	if not await _click_sequence(["ActionButton_go_to_mountain", DONE, PARTNER_ACTOR, "ChoiceButton_drill_cover",
			"DialogContinueButton", DONE, "ActionButton_return_to_corridor", DONE, "ActionButton_go_to_town", DONE]):
		return false
	if not await _follow("su_ahe") or not await _click_sequence(["ChoiceButton_review_baskets", "DialogContinueButton", DONE]):
		return false
	return await _follow("bridge_post") and await _click("BridgeEscortButton")


func _play_bridge_guard() -> bool:
	var display := app.call("ui_control", "BattlePlayback") as Control
	if not await _click("1,3") or not await _wait_for_journey_playback(display):
		return false
	if not await _click("guard") or not await _wait_for_journey_playback(display):
		return false
	check(_status_tags().get("jiang") == "守势" and _button_text_has("jiang", "已移步 · 已出招"),
		"ordinary guard is visible immediately with both actions used")
	if not await _click_sequence(["tinglan", "2,3"]) or not await _wait_for_journey_playback(display):
		return false
	if not await _click_sequence(["cover", "2,2"]) or not await _wait_for_journey_playback(display):
		return false
	var figures := app.call("ui_control", "BridgeFigures") as Control
	check(_status_tags() == {"jiang": "守势", "objective": "护篓3"} and _intent_text("BattleEstimate", "12 → 9")
		and figures.get("_incoming").get("objective", {}).get("amount") == 3,
		"the basket tag distinguishes one used cover charge from the ally's lasting guard")
	await _check_layout("bridge cards", ["jiang", "tinglan", "BattleEstimate", "SparringEnd"])
	await _capture("00-bridge.png", "the ally and basket tags share the illustrated bridge")
	if not await _click("SparringEnd") or not await _wait_for_journey_playback(display):
		return false
	check(_status_tags().is_empty() and _audit().sparring.objective.hp == 9, "guard expires and the shield is consumed exactly once")
	if not await _click("BridgeReviewButton"):
		return false
	check(_intent_text("BridgeReviewTotals", "药篓耐久 12 → 9") and _intent_text("BridgeReviewEvents", "护篓挡下 3 点"),
		"the replay retains the original shield receipt")
	await _capture("01-cover-review.png", "the bridge receipt still distinguishes cover from guard")
	return await _click_sequence(["BridgeReviewClose", "SparringLeave", DONE, "NewRunButton", "ConfirmAcceptButton"])


func _status_tags() -> Dictionary:
	return (app.call("ui_control", "BridgeFigures") as Control).get("_statuses")


func _button_text_has(id: String, fragment: String) -> bool:
	var button := app.call("ui_control", id) as Button
	return button != null and fragment in button.text
