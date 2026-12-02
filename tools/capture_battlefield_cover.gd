extends SceneTree

const Source := preload("res://scenes/demos/cultivation_engine_v245_sword_court_ground.tscn")
const SHOTS := [
	["OpenDuelPractice", "sword-court.webp", Rect2(0.34, 0.22, 0.60, 0.55)],
	["OpenFormationSkirmish", "pine-courtyard.webp", Rect2(0.18, 0.18, 0.68, 0.63)],
	["OpenBridgePractice", "stone-bridge.webp", Rect2(0.09, 0.21, 0.74, 0.68)],
	["OpenTrialPractice", "bamboo-path.webp", Rect2(0.20, 0.22, 0.63, 0.58)],
]
const THUMB_WIDTH := 480

var _app: Control


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not DirAccess.dir_exists_absolute(args[0]) or DisplayServer.get_name() == "headless":
		push_error("Provide an existing output directory and a native graphics display.")
		quit(1)
		return
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1152, 720)
	Engine.max_fps = 60
	_app = Source.instantiate()
	_app.set("save_base_dir", "user://battlefield_cover_capture")
	root.add_child(_app)
	await process_frame
	for shot: Array in SHOTS:
		if not await _capture_shot(shot[0], args[0].path_join(shot[1]), shot[2]):
			push_error("Cannot capture a valid battle frame: " + str(shot[0]))
			quit(1)
			return
	quit()


func _capture_shot(entry: String, destination: String, crop: Rect2) -> bool:
	if not await _press(entry):
		return false
	match entry:
		"OpenDuelPractice":
			if not await _press("DuelArrivalOrder_0") or not await _press("DuelPracticeSwitch"):
				return false
		"OpenFormationSkirmish":
			if not await _press("WoodenArrivalJiangBreak") or not await _press("WoodenLayoutMobile"):
				return false
		"OpenBridgePractice":
			if not await _press("BridgeArrivalOrder_0") or not await _press("LineupUnit_1"):
				return false
			(_app.get("_formation") as Control).call("_board_click", Vector2i(2, 1))
		"OpenTrialPractice":
			if not await _press("TrialArrivalOrder_1") or not await _press("TrialPracticeLower"):
				return false
	if not await _press("StartSkirmish"):
		return false
	var battle: Control = _app.get("_formation")
	var field: Control = battle.get("_field")
	var deadline := Time.get_ticks_msec() + 45000
	while not _at_shot(entry, field):
		if not battle.get("_running") or Time.get_ticks_msec() > deadline:
			return false
		await process_frame
	field.call("set_playback_paused", true)
	for control: Control in field.get("_tags"):
		control.hide()
	for control: Control in field.get("_health_bars"):
		control.hide()
	await RenderingServer.frame_post_draw
	var rect: Rect2 = root.get_final_transform() * field.get_global_rect()
	var region := Rect2i(Rect2(rect.position + crop.position * rect.size, crop.size * rect.size))
	var frame := root.get_texture().get_image().get_region(region)
	var height := roundi(float(frame.get_height()) / frame.get_width() * THUMB_WIDTH)
	frame.resize(THUMB_WIDTH, height, Image.INTERPOLATE_LANCZOS)
	if frame.save_webp(destination, true, 0.88) != OK:
		return false
	print("CAPTURED ", destination.get_file(), " ", frame.get_size())
	return await _press("CloseSkirmish")


func _at_shot(entry: String, field: Control) -> bool:
	var strikes: Array = field.get("_strike_marks")
	match entry:
		"OpenDuelPractice":
			return (field.get("_push_settled") and not strikes.is_empty()
				and strikes[0].get("push", {}).get("blocker") == "山石挡路")
		"OpenFormationSkirmish":
			return not (field.get("_charge_warning") as Dictionary).is_empty()
		"OpenBridgePractice":
			return bool((field.get("_basket_contact") as Dictionary).get("landed", false))
		"OpenTrialPractice":
			var marker: ImmediateMesh = field.get("_ground_action")
			var steps: Dictionary = field.get("_beat_steps")
			var step: Dictionary = steps.get(2, {})
			if marker.get_surface_count() != 2 or step.is_empty():
				return false
			var rock: Vector2i = field.call("_rock_along_step", step)
			if rock == Vector2i(-1, -1):
				return false
			var target: Vector3 = field.call("_world_position", rock)
			var bounds := marker.get_aabb()
			return (target.x > bounds.position.x and target.x < bounds.end.x
				and target.z > bounds.position.z and target.z < bounds.end.z)
	return false


func _press(id: String) -> bool:
	var button := _app.call("ui_control", id) as Button
	if button == null:
		return false
	button.pressed.emit()
	await process_frame
	return true
