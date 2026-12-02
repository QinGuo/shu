extends "res://tests/cultivation_engine_town_residents_render.gd"

const BridgeScene := preload("res://scenes/demos/cultivation_engine_v10_bridge_escort.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-bridge-escort"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the escort is played on an actual native display")
	test_store_dir = _allocate_store_dir()
	app = BridgeScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		await _play_bridge(qa_size.x > 1000)
	_finish()


func _play_bridge(sheltered: bool) -> bool:
	if sheltered and not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_take_lesson", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _click_sequence(["ActionButton_go_to_town", "ResultContinueButton"]):
		return false
	await _capture("01-town.png", "the dispatch plaque is visible on the south lane")
	if not await _visit("bridge_post"):
		return false
	check(_state().last_result.action_id == "read_bridge_post" and not _has_control("BridgeEscortButton"),
		"the plaque explains the prerequisite before inspection")
	if not await _click("ResultContinueButton"):
		return false
	if sheltered:
		if not await _visit("street_sign") or not await _click("ResultContinueButton"):
			return false
		if not await _visit("luo_songnian") or not await _click("ResultContinueButton"):
			return false
	if not await _visit("su_ahe"):
		return false
	var choice := "ChoiceButton_sort_baskets" if sheltered else "ChoiceButton_review_baskets"
	if not await _click_sequence([choice, "DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _visit("bridge_post"):
		return false
	await _check_layout("dispatch", ["PhasePanel", "BridgeEscortButton", "ResultContinueButton"])
	await _capture("02-dispatch.png", "the plaque offers a one-hour departure or postponement")
	if not await _click("ResultContinueButton") or not await _visit("bridge_post"):
		return false
	var before := _state()
	if not await _click("BridgeEscortButton"):
		return false
	var board: Dictionary = _audit().get("sparring", {})
	check(not board.is_empty() and board.objective.pos == ([1, 2] if sheltered else [2, 2]), "the visible board reflects the inspection outcome")
	await _check_layout("bridge", ["jiang", "1,2", "6,4", "SparringEnd", "SparringLeave"])
	await _capture("03-bridge.png", "the basket and enemy plans are visible on the bridge")
	if sheltered and not await _click_sequence(["SparringEnd", "SparringEnd"]):
		return false
	if sheltered:
		check(_audit().sparring.phase == "won", "the sheltered basket holds long enough for the receiving party")
	if not await _click("SparringLeave"):
		return false
	var settled := _state()
	check(settled.flags.escort_delivered == sheltered and settled.flags.escort_resolved and settled.slot == before.slot + 1,
		"the return settles the chosen route exactly once")
	check(settled.scene == "shanxia_town" and settled.exploration == before.exploration, "the same walked-to street position is restored")
	await _capture("04-return.png", "the street receipt names the crossing outcome")
	if not await _click_sequence(["SaveButton", "ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(settled, 90), "the checkpoint restores the exact street receipt and position")
	if not await _click("ResultContinueButton") or not await _visit("bridge_post"):
		return false
	check(not _has_control("BridgeEscortButton"), "the resolved post no longer offers departure")
	if not await _click("ResultContinueButton") or not await _visit("mountain_exit"):
		return false
	if not await _click("ResultContinueButton"):
		return false
	var report := "ActionButton_escort_report_pass" if sheltered else "ActionButton_escort_report_close"
	if not await _click(report):
		return false
	check(_state().scene == "tingyu_corridor" and _state().flags.escort_reported, "the original corridor offers the actual outcome to report")
	await _capture("05-report.png", "the corridor records the branch-specific report")
	return true


func _visit(id: String) -> bool:
	var count := int(_town().interaction_count)
	var point: Array = _town().definition.interactions[id].position
	await _click_resident(id, Vector2(float(point[0]), float(point[1])), false)
	return await _wait_for_interaction(count)
