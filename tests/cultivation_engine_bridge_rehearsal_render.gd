extends "res://tests/cultivation_engine_bridge_reflection_render.gd"

const RehearsalScene := preload("res://scenes/demos/cultivation_engine_v35_bridge_rehearsal.tscn")
const REHEARSAL_OPEN := "BridgeRehearsalOpen"
const REHEARSAL_RESET := "BridgeRehearsalReset"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-bridge-rehearsal"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the rehearsal uses the actual native screen")
	test_store_dir = _allocate_store_dir()
	app = RehearsalScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor() and await _learn_cover():
		check(await _cover_the_crossing(qa_size.x < 1000), "the crossing and return open the rehearsal and new lesson")
	else:
		check(false, "training settles through the original scene")
	_finish()


func _after_cover_crossing() -> bool:
	if not await _click("ResultContinueButton") or not await _walk_hint("mountain_exit"):
		return false
	if not await _click("ResultContinueButton"):
		return false
	check(not _has_control(REHEARSAL_OPEN), "rehearsing waits for the previous report")
	if not await _click("ActionButton_escort_report_pass"):
		return false
	var before := _state()
	await _check_layout("report follow-up", ["ResultContinueButton", REHEARSAL_OPEN])
	await _capture("07-report-entry.png", "the ordinary report offers the free practice next to the return")
	if not await _click(REHEARSAL_OPEN):
		return false
	check(_label_contains("SparringGoal", "免费演练") and not _has_control("SaveButton")
		and _audit().has("rehearsal") and not _audit().has("sparring"), "the overlay is clearly a rehearsal")
	if not await _compare_rounds(qa_size.x < 1000):
		return false
	if not await _click("SparringLeave"):
		return false
	check(_state() == before and _has_control(REHEARSAL_OPEN) and not _audit().has("rehearsal"),
		"closing the rehearsal returns to the intact report")
	if not await _click_sequence(["ResultContinueButton", "ActionButton_go_to_mountain", "ResultContinueButton",
		"ActorButton_disciple_tinglan", "ChoiceButton_drill_swap", "DialogContinueButton"]):
		return false
	check(_state().flags.companion_swap_learned and _state().last_result.delta.stats.energy == -8
		and _state().last_result.delta.slots == 1, "the chosen follow-up lesson spends the real next time slot")
	if not await _click_sequence(["ResultContinueButton", "ActionButton_return_to_corridor", "ResultContinueButton", REHEARSAL_OPEN, "tinglan"]):
		return false
	check(not _button_disabled("swap") and _audit().rehearsal.objective.hp == 12,
		"the newly trained action appears in a fresh rehearsal of the same bridge")
	if not await _click_sequence(["SparringLeave", "NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(not _has_control(REHEARSAL_OPEN), "a new run starts at a corridor without a crossing report")
	return true


func _compare_rounds(review: bool) -> bool:
	var start: Dictionary = _audit().rehearsal
	if not await _strike_or_wait("1,3") or not await _click("tinglan") or not await _strike_or_wait("2,3"):
		return false
	if review and not await _click("BattleReviewToggle"):
		return false
	if not await _click("cover"):
		return false
	if review:
		if not await _click("2,2") or not await _strike_or_wait("BattleConfirm"):
			return false
	elif not await _strike_or_wait("2,2"):
		return false
	if not await _end_cover_round(review):
		return false
	check(_label_contains("SparringGoal", "本轮药篓 12 → 9 · 同门受伤 4"),
		"one settled turn reports the actual basket and ally losses")
	if not await _click(REHEARSAL_RESET):
		return false
	check(_audit().rehearsal == start and _label_contains("SparringGoal", "上次药篓 12 → 9 · 同门受伤 4"),
		"reset restores the board and keeps the last practice for comparison")
	if review:
		if not await _click("3,2") or not await _strike_or_wait("BattleConfirm"):
			return false
	elif not await _strike_or_wait("3,2"):
		return false
	if not await _end_cover_round(review):
		return false
	check(_label_contains("SparringGoal", "本轮药篓 12 → 12 · 同门受伤 6")
		and _label_contains("SparringGoal", "上次药篓 12 → 9 · 同门受伤 4"),
		"the comparison shows that saving the whole basket costs more ally health")
	await _check_layout("rehearsal comparison", ["SparringGoal", REHEARSAL_RESET, "BridgeReviewButton", "SparringLeave"])
	await _capture("08-two-defenses.png", "the two alternative defenses and reset control fit together")
	return true
