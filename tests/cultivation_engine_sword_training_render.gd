extends "res://tests/cultivation_engine_read_intent_render.gd"

const TrainingScene := preload("res://scenes/demos/cultivation_engine_v45_sword_training.tscn")
const TRAINED := "SwordTrainingLearned"
const PROGRESS := "SwordTrainingProgress"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-sword-training"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the real native view runs")
	test_store_dir = _allocate_store_dir()
	app = TrainingScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor() \
			and await _click_sequence(["ActionButton_go_to_mountain", DONE]):
		var mixture := qa_size.x < 1000
		var ready := await _learn_varied() if mixture else await _learn_familiar()
		check(ready and await _play_trial(mixture), "the actual training route pays off in the normal trial")
	else:
		check(false, "start the real chapter and reach the mountain")
	_finish()


func _finish_practice(id: String) -> bool:
	return await _click("ActionButton_" + id) and await _wait_for_phase("result", 360)


func _learn_familiar() -> bool:
	for _lesson in 2:
		if not await _finish_practice("returning_tide") or not await _click(DONE):
			return false
	if not await _click_sequence(["SwordManualButton", "SwordManual_returning_tide"]):
		return false
	check(_intent_text(PROGRESS, "本式熟招 2/3") and _intent_text(PROGRESS, "五式贯通 1/5"),
		"the manual shows both routes at their real current counts")
	await _check_layout("practice choices", [PROGRESS, "SwordTrainingEffects", "SwordManualPractice", "SwordManualClose"])
	await _capture("00-manual.png", "the next practice and the payoff appear together")
	if not await _click("SwordManualPractice") or not await _wait_for_phase("result", 360):
		return false
	check(_intent_text(TRAINED, "练成熟招") and _state().counts.returning_tide == 3,
		"the normal third practice settles and displays the unlock")
	await _capture("01-unlocked.png", "the practice receipt confirms the new extra step")
	return await _click(DONE)


func _learn_varied() -> bool:
	for id: String in ["pine_wind", "listening_rain", "returning_tide", "rising_peak"]:
		if not await _finish_practice(id) or not await _click(DONE):
			return false
	if not await _click_sequence([DAWN, "ConfirmAcceptButton", DONE]):
		return false
	if not await _finish_practice("swift_swallow"):
		return false
	check(_intent_text(TRAINED, "五式贯通") and _state().counts.swift_swallow == 1,
		"the fifth distinct form shows its actual unlock after a night's rest")
	await _capture("00-unlocked.png", "the fifth practice unlocks the different play style")
	if not await _click_sequence([DONE, "SwordManualButton"]):
		return false
	check(_intent_text(PROGRESS, "本式熟招 1/3") and _intent_text(PROGRESS, "五式贯通"),
		"this route unlocks the mixed forms while each form is at one practice")
	await _check_layout("five forms", [PROGRESS, "SwordTrainingEffects", "SwordManualPractice", "SwordManualClose"])
	await _capture("01-manual.png", "both routes remain legible in the smaller window")
	return await _click("SwordManualClose")


func _play_trial(mixture: bool) -> bool:
	if not await _click_sequence(["ActionButton_begin_sparring", "BattleReviewToggle"]):
		return false
	var playback := app.call("ui_control", "BattlePlayback") as Control
	if not await _battle_action(["3,2"], playback):
		return false
	var spell := "pierce" if mixture else "push"
	if mixture:
		if not await _battle_action(["pine_wind_strike", "4,2"], playback) \
				or not await _battle_action(["SparringEnd"], playback):
			return false
	if not await _click_sequence([spell, "4,2"]):
		return false
	var preview := "贯通 · 换式后接守势" if mixture else "熟招 · 出剑后可再走一格"
	check(_intent_text("BattleEstimate", preview), "the real touch preview states the additional effect")
	await _check_layout("sword benefit preview", [spell, "BattleEstimate", "BattleConfirm", "SparringEnd"])
	await _capture("02-preview.png", "the preview forecasts the additional effect before commitment")
	if not await _battle_action([], playback):
		return false
	if mixture:
		check(_audit().sparring.units[0].guarded, "the diverging second form applies real guard")
	else:
		check(not _button_disabled("move") and not _button_disabled("SparringEnd") and _button_disabled("push"),
			"movement reopens with the cast still spent")
		if not await _battle_action(["move", "3,3"], playback):
			return false
		check(_audit().sparring.units[0].pos == [3, 3] and _button_disabled("move"), "move exactly one extra tile")
		if not await _battle_action(["SparringEnd"], playback):
			return false
	if not await _battle_action(["SparringEnd"], playback):
		return false
	if not await _click("SparringLeave"):
		return false
	var settled := _state()
	var expected := "贯通换式" if mixture else "熟招收剑"
	check(settled.flags.sparring_passed and expected in str(settled.last_result.message), "the settled trial records the real style benefit")
	await _capture("03-result.png", "the trial result names the perk that really fired")
	if not await _click_sequence(["SaveButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(settled, 90), "loading preserves the real practice and trial receipts")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	return not _state().counts.has("returning_tide")


func _battle_action(sequence: Array[String], playback: Control) -> bool:
	return await _click_sequence(sequence) and await _click("BattleConfirm") and await _wait_for_journey_playback(playback)
