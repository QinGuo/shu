extends "res://tests/cultivation_engine_journey_home_render.gd"

const RiversideScene := preload("res://scenes/demos/cultivation_engine_v27_painted_town.tscn")
var inspected := false


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-painted-town"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the painted street is rendered on a native display")
	test_store_dir = _allocate_store_dir()
	app = RiversideScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	if await _click_sequence(["PackSelectButton_0", "PackStartButton_0"]) and await _hear_mentor():
		var bridge := qa_size.x >= 1000
		var returned := await _take_bridge() if bridge else await _return_tray()
		check(returned, "the painted street takes the existing route back to the corridor")
		if returned:
			check(await _record_arrival(bridge), "the route still gets its own mentor response, record, save and reset")
	_finish()


func _follow(id: String) -> bool:
	if not inspected and not await _inspect_street():
		return false
	if id == "bridge_post":
		return await super._follow(id)
	var count := int(_town().interaction_count)
	var labels: Dictionary = _town().painted.labels
	var state := _state()
	await _click_map((labels[id] as Rect2).get_center())
	check(_town().pending_target == id and _state().phase == "ready",
		"clicking the painted nameplate queues its original interaction: " + id)
	check(await _wait_for_interaction(count), "clicking the map reaches the target: " + id)
	check(_state().scene != "shanxia_town" or state.slot == _state().slot,
		"walking to a street interaction keeps the original clock")
	return failures == 0


func _inspect_street() -> bool:
	inspected = true
	var walker := _walker()
	var painted: Dictionary = _town().get("painted", {})
	check(not painted.is_empty(), "v27 selects the fixed painted street")
	if painted.is_empty():
		return false
	var labels: Dictionary = painted.labels
	check(labels.size() == 9 and painted.resident_count == 6, "five residents, the tea seller and three places are visible")
	await _check_layout("painted town", ["TownWalker", "TownRouteStatus", "TownRoute_liu_zhiheng", "TownRoute_mountain_exit"])
	var ids := labels.keys()
	for index: int in range(ids.size()):
		var id: String = ids[index]
		var plate: Rect2 = labels[id]
		var overlaps := false
		for other: int in range(index):
			overlaps = overlaps or plate.intersects(labels[ids[other]])
		check(not overlaps, "the nameplate is clear of neighboring labels: " + id)
		var local := plate.get_center()
		var screen := (local - (walker.call("_map_offset") as Vector2)) / float(walker.call("_map_scale"))
		check(Rect2(Vector2.ZERO, walker.size).encloses(plate) and walker.call("_pick", screen) == id,
			"the painted landmark has its own on-screen input: " + id)
		var coordinates: Array = _town().definition.interactions[id].position
		var logical := Vector2(coordinates[0], coordinates[1])
		var projected: Vector2 = walker.call("logical_to_local", logical)
		var recovered: Vector2 = walker.call("local_to_logical", projected)
		check(logical.distance_to(recovered) < 0.01, "the street preserves the saved world position: " + id)
	await _capture("00-riverside.png", "arriving at the original painted river street")
	var before := _state()
	var destination := Vector2(930, 300)
	if not await _ground_click(destination):
		return false
	check((_town().get("route") as Array).size() > 1, "clicking the far paving detours around the tea table")
	await _capture("01-around-the-table.png", "the walking line bends around the original obstacle")
	if not await _wait_for_arrival(destination):
		return false
	check(_state().day == before.day and _state().slot == before.slot and _state().stats == before.stats,
		"ordinary walking leaves the clock alone")
	var walked := _state()
	if not await _click_sequence(["SaveButton", "LoadButton", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(walked, 90) and _position().distance_to(destination) <= 12.0,
		"the exact walk position survives native save and load")
	return failures == 0


func _click_map(local: Vector2) -> void:
	var actual: Vector2 = root.get_final_transform() * (_walker().get_global_transform_with_canvas() * local)
	var motion := InputEventMouseMotion.new()
	motion.position = actual
	motion.global_position = actual
	root.push_input(motion)
	await process_frame
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = actual
		event.global_position = actual
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event)
		await process_frame
