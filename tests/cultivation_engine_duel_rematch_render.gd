extends "res://tests/cultivation_engine_mountain_duel_render.gd"

const RematchScene := preload("res://scenes/demos/cultivation_engine_v60_duel_rematch.tscn")
const DUEL := "ActionButton_begin_mountain_duel"
const DONE := "ResultContinueButton"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-duel-rematch"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the authentic duel gets a native window")
	test_store_dir = _allocate_store_dir()
	app = RematchScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click("PackStartButton_0") and await _first_victory():
		check(await _try_new_form(qa_size.x >= 1000), "playing and training fit into the same safe chapter flow")
	else:
		check(false, "reach the original mentor and first duel")
	_finish()


func _first_victory() -> bool:
	if not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton", "DialogContinueButton",
			"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice",
			"DialogContinueButton", "DialogContinueButton", "DialogContinueButton", DONE,
			"ActionButton_go_to_mountain", DONE, DUEL]):
		return false
	check(_audit().sparring.units[1].pos == [4, 2] and _button_disabled("pierce"), "the original setup and training gates remain on the first duel")
	if not await _exchanges(["4,1", "4,2", "SparringEnd", "3,2", "4,2"]):
		return false
	check(_audit().sparring.phase == "won", "the original fight is won by real moves and attacks")
	if not await _click_sequence(["SparringLeave", DONE]):
		return false
	check(_state().stats.sword == 6 and _state().flags.mountain_duel_won, "the first victory records the original reward")
	var available := app.call("ui_control", DUEL) as Button
	return (available != null and not available.disabled and "与听岚再切磋" in available.text
		and "听岚在剑坪上侧" in available.text and "剑术" not in available.text)


func _try_new_form(familiar: bool) -> bool:
	var action := "returning_tide" if familiar else "listening_rain"
	for _lesson in (3 if familiar else 1):
		if not await _click("ActionButton_" + action) or not await _wait_for_phase("result", 480) or not await _click(DONE):
			return false
	var before := _state()
	if not await _click(DUEL):
		return false
	check(_audit().sparring.units[1].pos == [4, 1] and _visible_label_contains("剑坪复试")
		and not _has_control("SaveButton") and _state().slot == before.slot, "the new opening is visible before its one-hour settlement")
	await _check_layout("rematch lanes", ["SparringGoal", "BattleEstimate", "4,1", "SparringEnd", "SparringLeave"])
	await _capture("00-rematch.png", "Tinglan stands on the upper lane after the first victory")
	if familiar:
		if not await _play_familiar():
			return false
	else:
		if not await _exchanges(["2,1", "pierce", "4,1"]):
			return false
		check(_audit().sparring.units[1].hp < 10 and _audit().sparring.units[0].pos == [2, 1],
			"the newly learned thrust lands across two tiles in the upper lane")
		await _capture("01-reaching-thrust.png", "reach makes a different opening possible")
	if not await _click_sequence(["SparringLeave", "SaveButton"]):
		return false
	var settled := _state()
	check(settled.slot == before.slot + 1 and settled.stats == before.stats
		and settled.counts.mountain_duel_pass == 1 and settled.counts.mountain_duel_close == 1,
		"the completed rematch bills one hour and preserves the once-only reward")
	var title := _find_label(app.call("ui_control", "PhasePanel"), "这回复试得胜")
	check((title != null and title.is_visible_in_tree()) == familiar, "the result says whether the real rematch was won")
	await _capture("02-sparring-record.png", "the result follows the real fight and its cost")
	if not await _click_sequence([DONE, "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(settled, 90), "loading restores the full rematch receipt")
	if not await _click(DONE):
		return false
	check(not _button_disabled(DUEL), "an ordinary return leaves rematches available")
	return await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]) and not _state().flags.mountain_duel_won


func _play_familiar() -> bool:
	if not await _exchanges(["4,2"]) or not await _click_sequence(["BattleReviewToggle", "push", "4,1"]):
		return false
	check(_visible_label_contains("熟招 · 出剑后可再走一格"), "the original tactical forecast shows the practiced follow-up")
	await _capture("01-familiar-preview.png", "the displaced enemy and extra step can be forecast")
	if not await _exchanges(["BattleConfirm"]) or not await _click("BattleReviewToggle"):
		return false
	if not await _exchanges(["move", "3,2", "SparringEnd"]):
		return false
	check(_audit().sparring.units[0].familiar_used, "the actual follow-up uses the learned extra step once")
	if not await _exchanges(["4,1", "strike", "4,0", "SparringEnd", "3,1", "strike", "3,0"]):
		return false
	return _audit().sparring.phase == "won"


func _exchanges(controls: Array[String]) -> bool:
	var display := app.call("ui_control", "BattlePlayback") as Control
	for id: String in controls:
		if not await _click(id) or not await _wait_for_playback_end(display):
			return false
	return true
