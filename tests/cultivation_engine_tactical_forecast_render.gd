extends "res://tests/cultivation_engine_bridge_escort_render.gd"

const TacticalScene := preload("res://scenes/demos/cultivation_engine_v11_tactical_forecast.tscn")


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-tactical-forecast"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "a native display renders the forecast overlay")
	test_store_dir = _allocate_store_dir()
	app = TacticalScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		await _play_forecast()
	_finish()


func _play_forecast() -> bool:
	if not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_return_to_practice",
		"DialogContinueButton", "DialogContinueButton", "DialogContinueButton", "ResultContinueButton",
		"ActionButton_go_to_town", "ResultContinueButton"]):
		return false
	if not await _visit("su_ahe") or not await _click_sequence(["ChoiceButton_review_baskets", "DialogContinueButton", "ResultContinueButton"]):
		return false
	if not await _visit("bridge_post") or not await _click("BridgeEscortButton"):
		return false
	await _check_layout("bridge forecast", ["2,2", "6,4", "BattleEstimate", "Threat_ram", "Threat_sweep", "SparringEnd", "SparringLeave"])
	var start: Dictionary = _audit().sparring
	var forecast := app.call("ui_control", "BattleEstimate") as Label
	var routes: Control = app.call("ui_control", "BattleRoutes")
	check("药篓 12 → 6" in forecast.text and routes.get("plans") == start.plans, "the idle preview displays the opponent's true paths and objective risk")
	if not await _click("Threat_ram"):
		return false
	check(routes.get("spotlight") == "ram" and _audit().sparring == start, "selecting a threat highlights its direction without acting")
	await _capture("01-bridge-threat.png", "the selected enemy has a traced incoming route")

	if not await _hover("3,2"):
		return false
	check("若走到这里" in forecast.text and "药篓 12 → 12" in forecast.text and _audit().sparring == start,
		"hovering the reachable tile previews how standing on it protects the basket")
	check(routes.get("action_events").size() == 1 and routes.get("action_events")[0].to == [3, 2],
		"the exact movement is drawn by the route layer")
	await _capture("02-preview-move.png", "the move protects the basket before the player commits")
	if not await _click("3,2") or not await _hover("4,2"):
		return false
	check("若在这里出招" in forecast.text and "预计打出 6 点伤害" in forecast.text, "a skill's actual damage appears before clicking")
	await _capture("03-preview-strike.png", "a legal strike has a gold aim marker and damage forecast")
	if not await _click_sequence(["4,2", "SparringEnd", "SparringEnd"]):
		return false
	check(_audit().sparring.phase == "won", "using the forecast to intercept wins the fight")
	await _capture("04-bridge-secured.png", "the result is visible before returning to town")
	if not await _click_sequence(["SparringLeave", "SaveButton"]):
		return false
	var settled := _state()
	check(settled.flags.escort_delivered and settled.counts.escort_pass == 1, "the result settles once in the existing session")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(settled, 90), "loading restores the same completed crossing")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().run_id != settled.run_id and not _state().flags.escort_delivered and _state().slot == 0, "a new run resets the scene and outcome")
	return true


func _hover(id: String) -> bool:
	var button := await _fresh_button(id)
	if button == null:
		return false
	var event := InputEventMouseMotion.new()
	event.position = root.get_final_transform() * (button.get_global_transform_with_canvas() * (button.size * 0.5))
	event.global_position = event.position
	root.push_input(event)
	await process_frame
	await process_frame
	return true
