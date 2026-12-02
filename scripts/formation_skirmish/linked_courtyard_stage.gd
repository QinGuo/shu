extends "res://scripts/formation_skirmish/courtyard_approach_stage.gd"

const PATH_STONES := ["#948b75", "#998b74", "#898a76", "#aa977b"]

var courtyard_approach_framing := false
var _arrival_active := false
var _arrival_preview_choice := -1
var _arrival_preview_routes: Array[Dictionary] = []
var _arrival_tracks: ImmediateMesh
var _arrival_track_material: StandardMaterial3D


func show_arrival(active: bool) -> void:
	_arrival_active = active
	if not active:
		_arrival_preview_choice = -1
		_arrival_preview_routes.clear()
		if _arrival_tracks != null:
			_arrival_tracks.clear_surfaces()
	_grid.visible = not active
	if active and _entry_paths != null:
		_entry_paths.hide()
	mouse_filter = Control.MOUSE_FILTER_IGNORE if active else Control.MOUSE_FILTER_STOP
	for actor in _actors:
		var footing := actor.get_node_or_null("BattleFooting") as Node3D
		if footing != null:
			footing.visible = not active
	_fit_camera()
	_update_tags()
	_strike_layer.queue_redraw()


func preview_arrival_routes(choice: int, routes: Array[Dictionary]) -> void:
	if not _arrival_active or choice == _arrival_preview_choice:
		return
	_arrival_preview_choice = choice
	_arrival_preview_routes.assign(routes)
	_show_arrival_tracks()
	_strike_layer.queue_redraw()


func _fit_camera() -> void:
	super._fit_camera()
	if not _arrival_active or _actors.is_empty():
		return
	var bounds := Rect2(_camera_plane(_actors[0].position), Vector2.ZERO)
	for index in _actors.size():
		if _battle.units[index].get("cargo", false):
			continue
		var feet := _actors[index].position
		bounds = bounds.expand(_camera_plane(feet))
		bounds = bounds.expand(_camera_plane(feet + Vector3.UP * 1.58))
	var aspect := float(_viewport.size.x) / _viewport.size.y
	var cast_size := maxf(bounds.size.x / (aspect * 0.66), bounds.size.y / 0.52)
	_camera.size = maxf(_camera.size * 0.82, cast_size)
	_center_camera(bounds.get_center() - Vector2(0.0, _camera.size * 0.085))


func _update_tags() -> void:
	if not _arrival_active:
		super._update_tags()
		return
	for tag in _tags:
		tag.hide()
	for bar in _health_bars:
		bar.hide()


func _draw_strikes(canvas: Control) -> void:
	if not _arrival_active:
		super._draw_strikes(canvas)
	elif _arrival_preview_choice >= 0:
		_draw_arrival_landmarks(canvas)


func _show_arrival_tracks() -> void:
	if _arrival_tracks != null:
		_arrival_tracks.clear_surfaces()
	if not _arrival_preview_routes.any(func(route: Dictionary) -> bool: return not route.steps.is_empty()):
		return
	if _arrival_tracks == null:
		_arrival_tracks = ImmediateMesh.new()
		_arrival_track_material = _grid_material()
		_arrival_track_material.render_priority = 1
		var tracks := MeshInstance3D.new()
		tracks.name = "ArrivalRouteTracks"
		tracks.mesh = _arrival_tracks
		tracks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_world.add_child(tracks)
	_arrival_tracks.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _arrival_track_material)
	for index in _arrival_preview_routes.size():
		for action: Dictionary in _arrival_preview_routes[index].steps:
			_add_arrival_track(action, index)
	_arrival_tracks.surface_end()


func _add_arrival_track(action: Dictionary, index: int) -> void:
	var origin := _world_position(action.from) + Vector3.UP * 0.045
	var destination := _world_position(action.to) + Vector3.UP * 0.045
	var direction := (destination - origin).normalized()
	var across := direction.cross(Vector3.UP)
	var shift := across * (-0.055 if index == 0 else 0.055)
	var tail := origin.lerp(destination, 0.16) + shift
	var tip := origin.lerp(destination, 0.86) + shift
	var bend := tip - direction * 0.14
	var ink: Color = ENTRY_INK[index]
	var outline := Color("#332c25")
	_ground_arrow_stroke(_arrival_tracks, tail, tip, 0.047, outline)
	var above := Vector3.UP * 0.005
	if action.type == "move":
		for begin: float in [0.0, 0.23, 0.46, 0.69]:
			_ground_arrow_stroke(_arrival_tracks, tail.lerp(tip, begin) + above,
				tail.lerp(tip, begin + 0.14) + above, 0.025, ink)
	else:
		_ground_arrow_stroke(_arrival_tracks, tail + above, tip + above, 0.025, ink)
	for side: float in [-1.0, 1.0]:
		var wing := bend + across * (side * 0.12)
		_ground_arrow_stroke(_arrival_tracks, wing, tip, 0.047, outline)
		_ground_arrow_stroke(_arrival_tracks, wing + above, tip + above, 0.025, ink)


func _draw_arrival_landmarks(canvas: Control) -> void:
	var arena := _battle as WoodenFormationRules
	var gate_cell: Vector2i = arena.gate.cell
	var south_cell := Vector2i(gate_cell.x, arena.board_size.y - 1)
	var jiang_south := _arrival_preview_choice == 1
	var breaker := 1 if jiang_south else 0
	var flanker := 1 - breaker
	_draw_tile_caption(canvas, gate_cell, "%s · 破松木栅" % arena.units[breaker].short_name, ENTRY_INK[breaker])
	_draw_tile_caption(canvas, south_cell, "%s · 绕南路" % arena.units[flanker].short_name, ENTRY_INK[flanker])


func _frame_live_board(padding: Vector2, upper_room := 0.0) -> void:
	super._frame_live_board(padding, upper_room - 46.0)


func _build_courtyard() -> void:
	super._build_courtyard()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1925
	_build_south_walk(rng)
	_build_side_garden(rng)
	if courtyard_approach_framing:
		_build_gallery_approach(rng)


func _build_gallery_approach(rng: RandomNumberGenerator) -> void:
	var wing := Node3D.new()
	wing.name = "WestGalleryApproach"
	wing.position = Vector3(-5.57, 0, 1.58)
	wing.rotation.y = PI * 0.5
	_world.add_child(wing)
	var footing := _terrain_material(Color("#7a7263"), 0.51)
	_box(wing, Vector3(3.39, 0.19, 1.13), Vector3(0, 0.023, 0), STONE).material_override = footing
	_box(wing, Vector3(3.43, 0.09, 1.19), Vector3(0, 0.135, 0), STONE).material_override = footing
	for x: float in [-1.48, 0.02, 1.48]:
		for z: float in [-0.47, 0.47]:
			_box(wing, Vector3(0.28, 0.14, 0.28), Vector3(x, 0.22, z), STONE).material_override = footing
			_box(wing, Vector3(0.16, 1.45, 0.16), Vector3(x, 0.98, z), WOOD)
	for z: float in [-0.47, 0.47]:
		_box(wing, Vector3(3.60, 0.15, 0.15), Vector3(0, 1.72, z), WOOD)
	_tile_roof(wing, Vector3(0, 2.27, 0), 3.58, 0.85, 0.46)
	_bamboo(Vector3(-5.72, -0.25, 5.71), rng)


func _build_south_walk(rng: RandomNumberGenerator) -> void:
	var paving: Array[Array] = [[], [], [], []]
	var trail := Curve3D.new()
	trail.add_point(Vector3(-0.24, -0.26, 5.43), Vector3.ZERO, Vector3(0, 0, 0.52))
	trail.add_point(Vector3(1.30, -0.29, 6.35), Vector3(-0.79, 0.01, -0.24), Vector3(0.85, -0.01, 0.26))
	trail.add_point(Vector3(6.77, -0.34, 7.84), Vector3(-1.35, 0.0, -0.66))
	var length := trail.get_baked_length()
	for row in ceili(length / 0.50):
		var distance := row * 0.50 + 0.24
		var at := trail.sample_baked(distance)
		var forward := trail.sample_baked(distance + 0.24) - trail.sample_baked(distance - 0.24)
		var heading := atan2(forward.x, forward.z)
		var rotation := Basis(Vector3.UP, heading)
		for column in 4:
			var shift := (column - 1.5) * 0.49 + (row % 2 - 0.5) * 0.11
			var center := at + rotation.x * shift
			var size_3d := Vector3(rng.randf_range(0.43, 0.48), 0.17, rng.randf_range(0.45, 0.51))
			var turned := rotation.rotated(Vector3.UP, rng.randf_range(-0.06, 0.06))
			paving[rng.randi_range(0, 3)].append(Transform3D(turned.scaled_local(size_3d), center))
	_place_paving(paving, PATH_STONES, 0.61)


func _build_side_garden(rng: RandomNumberGenerator) -> void:
	var garden := Node3D.new()
	garden.name = "OuterGarden"
	_world.add_child(garden)
	var loam := _terrain_material(Color("#596249"), 0.94)
	var granite := _terrain_material(Color("#777869"), 0.57)
	var wall := _terrain_material(WALL.darkened(0.11), 0.29)
	_box(garden, Vector3(25.0, 0.39, 7.0), Vector3(1, -0.51, 8.2), STONE).material_override = loam
	_box(garden, Vector3(4.72, 0.34, 9.56), Vector3(8.15, -0.23, 0.02), STONE).material_override = loam

	var east := Node3D.new()
	east.name = "EastBoundary"
	east.position = Vector3(8.61, 0, -0.79)
	east.rotation.y = PI * 0.5
	garden.add_child(east)
	_box(east, Vector3(7.56, 0.31, 0.50), Vector3(0, 0.13, 0), STONE).material_override = granite
	_box(east, Vector3(7.52, 1.01, 0.30), Vector3(0, 0.77, 0), WALL).material_override = wall
	_tile_roof(east, Vector3(0, 1.43, 0), 7.66, 0.33, 0.14)

	_pine(Vector3(-6.23, -0.29, 5.58), 1.23, -0.23, rng)
	_pine(Vector3(8.05, -0.06, 2.94), 1.02, 0.58, rng)
	_bamboo(Vector3(-3.78, -0.28, 6.79), rng)
	_bamboo(Vector3(7.51, -0.06, 0.01), rng)
	for at: Vector3 in [Vector3(-4.02, -0.24, 4.86), Vector3(-1.54, -0.23, 6.19),
			Vector3(1.00, -0.24, 5.04), Vector3(2.65, -0.26, 5.13), Vector3(6.83, -0.07, 2.66),
			Vector3(6.57, -0.07, 0.91), Vector3(7.21, -0.07, -1.18), Vector3(-3.47, -0.29, 6.23)]:
		_grass(at, rng)
