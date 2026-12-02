extends "res://tests/cultivation_engine_river_tag_render.gd"

const IntentScene := preload("res://scenes/demos/cultivation_engine_v44_read_intent.tscn")
const READ := "read_intent"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-read-intent"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "tactical preview runs in the real native view")
	test_store_dir = _allocate_store_dir()
	app = IntentScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		check(_visible_label_contains("理解达 3"), "the actual growth requirement is visible")
		var bridge := qa_size.x < 1000
		var ready := await _study_and_embark() if bridge else await _earn_and_return()
		check(ready and await _hold_one_approach(bridge), "understanding gained through play changes the actual defense")
	else:
		check(false, "open the actual game")
	_finish()


func _earn_and_return() -> bool:
	if not await _hear_mentor() or not await _take_bridge() or not await _bring_back_tag(true):
		return false
	if not await _click(DONE) or not await _follow("mountain_exit"):
		return false
	if not await _click_sequence([DONE, "ActionButton_go_to_mountain", DONE]):
		return false
	if not await _click_sequence(["SwordManualButton", "SwordManualRoster"]):
		return false
	check(_intent_text("RosterKnown_jiang", "识势"), "the roster knows the actual repertoire")
	return await _click_sequence(["SwordManualClose", "ActionButton_begin_sparring"])


func _study_and_embark() -> bool:
	if not await _click_sequence(["ActorButton_mentor_zhixian", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_take_lesson", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", DONE, "ActionButton_go_to_town", DONE]):
		return false
	if not await _follow("liu_zhiheng") or not await _click_sequence(["ChoiceButton_east_to_west", "DialogContinueButton"]):
		return false
	check(_state().stats.understanding == 3 and _has_control("ReadIntentLearned"),
		"the existing mentor and bookstall learn the same tool without the new side quest")
	await _capture("00-learned.png", "crossing the threshold previews where the new technique is used")
	if not await _click(DONE) or not await _follow("su_ahe"):
		return false
	if not await _click_sequence(["ChoiceButton_review_baskets", "DialogContinueButton", DONE]) or not await _follow("bridge_post"):
		return false
	return await _click("BridgeEscortButton")


func _hold_one_approach(bridge: bool) -> bool:
	var initial: Dictionary = _audit().sparring
	check(_intent_text("BattleEstimate", "12 → 6"), "the original approach would damage the basket")
	if not await _click_sequence(["BattleReviewToggle", READ, "4,2"]):
		return false
	check(_intent_text("BattleEstimate", "12 → 12") and _intent_text("BattleEstimate", "对方停步，仍会出招")
		and _audit().sparring == initial, "preview shows both the spared basket and continuing attack")
	await _check_layout("identified approach", [READ, "BattleEstimate", "BattleConfirm", "SparringEnd"])
	await _capture("01-read-preview.png", "skill, predicted damage, and confirmation fit the battle view")
	var playback := app.call("ui_control", "BattlePlayback") as Control
	if not await _click("BattleConfirm") or not await _wait_for_journey_playback(playback):
		return false
	check(_button_disabled(READ) and "原地出招" in (app.call("ui_control", "Threat_ram") as Button).text,
		"the real threat changes its route and the action is spent")
	if not await _click_sequence(["SparringEnd", "BattleConfirm"]) or not await _wait_for_journey_playback(playback):
		return false
	check(_audit().sparring.objective.hp == 12 and _audit().sparring.round == 2 and _button_disabled(READ),
		"round settlement matches the preview and preserves the once-per-battle use")
	if bridge:
		if not await _click("BridgeReviewButton"):
			return false
		check(_intent_text("BridgeReviewEvents", "识破"), "the actual round record explains what changed")
		await _capture("02-bridge-ledger.png", "the bridge review shows the real identified approach")
		if not await _click("BridgeReviewClose"):
			return false
	if not await _click_sequence(["SparringEnd", "BattleConfirm"]) or not await _wait_for_journey_playback(playback):
		return false
	return await _click("SparringLeave") and "用过识势" in str(_state().last_result.message)


func _intent_text(id: String, text: String) -> bool:
	var control := app.call("ui_control", id) as Label
	return control != null and text in control.text
