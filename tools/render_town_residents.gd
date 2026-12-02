extends SceneTree
## Run inside the pinned asset-library motion project to bake stationary town sprites.

func _initialize() -> void:
	call_deferred("_render")


func _render() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		printerr("Pass an output directory and run with a graphical Godot driver.")
		quit(1)
		return
	var output := args[0]
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(1)
		return
	var actor_script := load("res://motion_actor.gd") as GDScript
	if actor_script == null:
		quit(1)
		return
	var cast: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://cast.json"))
	var offsets: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://sole_offsets.json"))
	var stage := SubViewport.new()
	stage.own_world_3d = true
	stage.transparent_bg = true
	stage.size = Vector2i(512, 512)
	stage.msaa_3d = Viewport.MSAA_4X
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color("#f2e2c7")
	environment.environment.ambient_light_energy = 0.7
	stage.add_child(environment)
	var light := DirectionalLight3D.new()
	light.light_energy = 0.85
	light.rotation_degrees = Vector3(-42, -32, 0)
	stage.add_child(light)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	stage.add_child(camera)
	camera.current = true
	for row: Dictionary in cast.cast:
		var actor: Node3D = actor_script.new()
		stage.add_child(actor)
		if actor.call("load_character", row, offsets.get(row.slug, {})) != OK:
			printerr("Could not load character ", row.slug)
			quit(1)
			return
		actor.call("pose", 0, actor.call("phase_offset", 0))
		var center := Vector3(0, float(row.height_m) * 0.51, 0)
		camera.size = float(row.height_m) * 1.22
		camera.position = center + Vector3(-0.55, 0.69, 2.6)
		camera.look_at(center)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var image := stage.get_texture().get_image()
		var bounds := image.get_used_rect()
		if bounds.size.y < 250 or image.get_region(bounds).save_png(output.path_join(row.slug + ".png")) != OK:
			printerr("Could not capture character ", row.slug)
			quit(1)
			return
		print(row.slug, " ", bounds.size)
		actor.queue_free()
		await process_frame
	quit()
