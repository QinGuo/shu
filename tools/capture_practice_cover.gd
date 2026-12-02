extends SceneTree

const Source := preload("res://scenes/demos/cultivation_engine_v185_wooden_sweep_retry.tscn")
const FIELDS := {
	"OpenDuelPractice": "sword-court.webp",
	"OpenFormationSkirmish": "pine-courtyard.webp",
	"OpenBridgePractice": "stone-bridge.webp",
	"OpenTrialPractice": "bamboo-path.webp",
}
const THUMB_WIDTH := 480


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not DirAccess.dir_exists_absolute(args[0]) or DisplayServer.get_name() == "headless":
		push_error("Provide one existing output directory and use a native graphics display.")
		quit(1)
		return
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1152, 720)
	var app := Source.instantiate()
	app.set("save_base_dir", "user://practice_cover_capture")
	root.add_child(app)
	await process_frame
	for id: String in FIELDS:
		var entry := app.call("ui_control", id) as Button
		entry.pressed.emit()
		await process_frame
		var battle: Control = app.get("_formation")
		var field: Control = battle.get("_field")
		var dialogue := battle.get("_court_line") as Control
		if dialogue != null:
			dialogue.hide()
		(field.get("_strike_layer") as Control).hide()
		for tag: Control in field.get("_tags"):
			tag.hide()
		field.call("set_playback_paused", true)
		await RenderingServer.frame_post_draw
		var rect: Rect2 = root.get_final_transform() * field.get_global_rect()
		var image := root.get_texture().get_image().get_region(Rect2i(rect))
		if image == null or image.is_empty():
			push_error("The battlefield viewport was empty: " + id)
			quit(1)
			return
		var height := roundi(float(image.get_height()) / image.get_width() * THUMB_WIDTH)
		image.resize(THUMB_WIDTH, height, Image.INTERPOLATE_LANCZOS)
		var destination := args[0].path_join(FIELDS[id])
		if image.save_webp(destination, true, 0.88) != OK:
			push_error("Cannot write preview: " + destination)
			quit(1)
			return
		var close := app.call("ui_control", "CloseSkirmish") as Button
		close.pressed.emit()
		await process_frame
	quit()
