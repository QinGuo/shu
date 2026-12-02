extends "res://tests/cultivation_engine_tactical_forecast_render.gd"

const CompanionScene := preload("res://scenes/demos/cultivation_engine_v13_companion_drill.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-companion-drill"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the companion drill uses an actual native display")
	test_store_dir = _allocate_store_dir()
	app = CompanionScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		await _play_companion()
	_finish()


func _play_companion() -> bool:
	if not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton", "ActionButton_go_to_mountain", "ResultContinueButton"]):
		return false
	await _check_layout("back mountain drill", ["HeaderPanel", "ScenePanel", "ActionButton_drill_with_tinglan"])
	var drill := await _fresh_button("ActionButton_drill_with_tinglan")
	check(drill != null and "听岚习得换位" in drill.text, "the activity previews the permanent unlock")
	await _capture("01-training-grounds.png", "Tinglan is visible at the sword grounds and the action shows its price")
	if not await _click_sequence(["ActionButton_begin_sparring", "tinglan"]):
		return false
	check(_button_disabled("swap"), "Tinglan's swap is visibly locked before practice")
	if not await _click_sequence(["SparringLeave", "ResultContinueButton", "ActionButton_drill_with_tinglan", "SaveButton"]):
		return false
	var trained := _state()
	check(trained.flags.companion_swap_learned and trained.last_result.delta.stats.energy == -8, "the visible drill settles one cost and one unlock")
	await _capture("02-drill-result.png", "the result shows the observed cost and new capability")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(trained, 90), "the checkpoint retains the permanent skill")
	if not await _click_sequence(["ResultContinueButton", "ActionButton_begin_sparring", "3,2", "tinglan", "3,3"]):
		return false
	check(not _button_disabled("swap"), "only the companion can now select swap")
	if not await _click("swap"):
		return false
	var before: Dictionary = _audit().sparring
	if not await _hover("3,2"):
		return false
	var estimate := app.call("ui_control", "BattleEstimate") as Label
	var future := app.call("ui_control", "3,2") as Button
	check("换位并守势" in estimate.text and "沈听岚 −3" in estimate.text and "沈听岚" in future.text and _audit().sparring == before,
		"the hover shows the future occupants and reduced damage without changing the real board")
	await _check_layout("companion forecast", ["swap", "BattleEstimate", "SparringEnd"])
	await _capture("03-swap-forecast.png", "the exact future swaps and guarded damage are legible")
	if not await _click("3,2"):
		return false
	check(_audit().sparring.units[1].pos == [3, 2] and _audit().sparring.units[0].pos == [3, 3],
		"clicking the ally casts the skill")
	if not await _click("SparringEnd"):
		return false
	check(_audit().sparring.units[1].hp == 11, "the previewed damage is applied to Tinglan")
	await _capture("04-guarded-hit.png", "the reduced damage is applied to the expected unit")
	if not await _click_sequence(["SparringLeave", "ResultContinueButton", "NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().scene == "tingyu_corridor" and not _state().flags.companion_swap_learned, "a new run resets the collaboration")
	return true
