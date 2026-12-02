extends "res://tests/cultivation_engine_town_walk_render.gd"

const ResidentsScene := preload("res://scenes/demos/cultivation_engine_v06_town_residents.tscn")
const RESIDENT_NAMES := {
	"he_shouchuan": "何守川",
	"luo_songnian": "罗松年",
	"zhou_xiaoman": "周小满",
	"liu_zhiheng": "柳知衡",
	"su_ahe": "苏阿禾",
}


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-town-residents"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "resident verification uses a native display")
	if DisplayServer.get_name() == "headless":
		_finish()
		return
	test_store_dir = _allocate_store_dir()
	app = ResidentsScene.instantiate() as Control
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]):
		await _run_residents()
	_finish()


func _run_residents() -> bool:
	check(_pack_id() == "shu_town_residents", "the preview starts its isolated cast pack")
	if not await _click_sequence(["ActionButton_talk_mentor", "DialogContinueButton", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ChoiceButton_take_lesson", "DialogContinueButton",
		"DialogContinueButton", "DialogContinueButton", "ResultContinueButton", "ActionButton_go_to_town",
		"ResultContinueButton"]):
		return false
	var before: Dictionary = _state()
	check(before.scene == "shanxia_town" and before.slot == 2 and before.stats.energy == 92,
		"the lesson and trip each spend one slot, and only the lesson spends energy")
	check(int(_audit().get("hd2d", {}).get("actor_count", 0)) == 7, "five residents join the player and seller")
	await _check_layout("town residents", ["HeaderPanel", "ScenePanel", "PhasePanel", "TownWalker"])
	await _capture("01_residents.png", "all five names and character sprites in the town")
	for id: String in RESIDENT_NAMES:
		var item: Dictionary = _town().definition.interactions[id]
		var point := Vector2(float(item.position[0]), float(item.position[1]))
		check(item.label == RESIDENT_NAMES[id], "resident marker shows " + str(RESIDENT_NAMES[id]))
		var previous := int(_town().interaction_count)
		await _click_resident(id, point, id == "he_shouchuan")
		if not await _wait_for_interaction(previous):
			return false
		var state := _state()
		check(state.last_result.action_id == "meet_" + id and str(RESIDENT_NAMES[id]) in state.last_result.message,
			"the chosen sprite or name opens its own town response")
		check(_position().distance_to(point) <= float(item.radius) + 1 and int(_town().interaction_count) == previous + 1,
			"the response plays once after arriving in range")
		check(state.stats == before.stats and state.day == before.day and state.slot == before.slot,
			"resident interactions spend no time or energy")
		if id == "su_ahe":
			await _capture("02_resident_response.png", "a resident's name, role and encounter appear in the game")
		if not await _close_reading():
			return false
	if not await _click("SaveButton"):
		return false
	var checkpoint := _state()
	var return_count := int(_town().interaction_count)
	if not await _ground_click(Vector2(160, 260)) or not await _wait_for_interaction(return_count):
		return false
	check(_state().scene == "tingyu_corridor" and _state().slot == 3 and _state().stats == before.stats,
		"returning to the corridor spends one slot and preserves cultivation")
	if not await _click_sequence(["ResultContinueButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(checkpoint, 90), "loading restores the saved resident visit and street position")
	if not await _click_sequence(["NewRunButton", "ConfirmAcceptButton"]):
		return false
	check(_state().scene == "tingyu_corridor" and _state().slot == 0 and _state().stats.energy == 100,
		"the game resets to the original corridor and initial attributes")
	return true


func _click_resident(id: String, point: Vector2, on_label: bool) -> void:
	var walker := _walker()
	var stage: Node = walker.get("_stage")
	var screen: Vector2 = stage.call("target_screen_position", id)
	if on_label:
		screen = stage.call("logical_to_screen", point, app.get("resident_heights")[id])
		screen.y -= 16
	var local: Vector2 = walker.call("_map_offset") + screen * float(walker.call("_map_scale"))
	var actual := root.get_final_transform() * (walker.get_global_transform_with_canvas() * local)
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = actual
		event.global_position = actual
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event)
		await process_frame
