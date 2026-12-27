extends "res://addons/cultivation_mode/town_walker.gd"
## One continuous painted world. Both clicks and the actor camera use its pixels.
const Stage = preload("res://addons/cultivation_mode/chengdu_southgate_stage.gd")
const PAINT = preload("res://assets/art/chengdu_southgate_walk_20261114/background.png")
const LAYOUT = "res://assets/data/chengdu-southgate-layout.json"
const ENVIRONMENT = preload("res://addons/cultivation_mode/chengdu_southgate_environment.gdshader")
const Shadows = preload("res://addons/cultivation_mode/chengdu_southgate_shadows.gd")
const SmoothNavigation = preload("res://addons/cultivation_mode/chengdu_southgate_navigation.gd")
signal place_discovered(id: String)
const RUN_MULTIPLIER := 1.55
const HOLD_TO_RUN := 0.23
const WALK_KEYS = {KEY_W:Vector2.UP,KEY_UP:Vector2.UP,KEY_S:Vector2.DOWN,KEY_DOWN:Vector2.DOWN,KEY_A:Vector2.LEFT,KEY_LEFT:Vector2.LEFT,KEY_D:Vector2.RIGHT,KEY_RIGHT:Vector2.RIGHT}
var _stage: Node
var _paint: TextureRect
var _actors: TextureRect
var _foreground: Node2D
var _shadows: Node2D
var life: RefCounted
var _markers: Dictionary = {}
var _layout_data: Dictionary
var camera_top_left := Vector2.ZERO
var view_lift := 0.0
var view_zoom := 1.0
var view_size := Vector2(960, 600)
var visual_state: Dictionary = {"elapsed":0.0}
var dynamic := true
var _held_keys: Dictionary = {}
var _keyboard_walking := false
var release_exploration := false
var _pointer_held := false
var _pointer_seconds := 0.0
var _double_run := false
var _shift_held := false

func _ready() -> void:
	get_window().focus_exited.connect(_clear_input)

func _new_navigation() -> RefCounted:
	return SmoothNavigation.new()

func _painting_origin() -> Vector2:
	return Vector2.ZERO

const PAINTING_LOGICAL_SIZE := Vector2(1536.0, 1024.0)

func _painting_logical_size() -> Vector2:
	if _layout_data.has("image_size"):
		var sz: Array = _layout_data.image_size
		return Vector2(float(sz[0]), float(sz[1]))
	return PAINTING_LOGICAL_SIZE

func _world_size() -> Vector2:
	return _painting_logical_size()

func _painting_texture() -> Texture2D:
	return PAINT

func _painting_layout() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(LAYOUT))

func _painting_shader() -> Shader:
	return ENVIRONMENT

func _create_stage() -> Node:
	return Stage.new()

func _create_shadows() -> Node2D:
	return Shadows.new()

func _present_shadows() -> void:
	_shadows.present(_stage)

func _marker_offset(id: String) -> Vector2:
	var offset: Array = _layout_data.marker_offsets.get(id,[-45,-90])
	return Vector2(offset[0],offset[1])

func observer_position() -> Vector2:
	return player_position-_painting_origin()

func setup(host: RefCounted, map_id: String, map: Dictionary, font: Font, enabled: bool) -> void:
	super.setup(host, map_id, map, font, enabled)
	var previous: Vector2 = visual_state.get("point",player_position)
	if previous.distance_to(player_position)>16.0:
		visual_state.erase("camera") # Load/teleport presents the restored place immediately.
	clip_contents = true
	_layout_data = _painting_layout()
	_paint = TextureRect.new()
	_paint.texture = _painting_texture()
	_paint.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_paint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := _painting_shader()
	if shader != null:
		var material := ShaderMaterial.new()
		material.shader = shader
		_paint.material = material
	add_child(_paint)
	_shadows = _create_shadows()
	add_child(_shadows)
	_stage = _create_stage()
	add_child(_stage)
	var at: Array = _layout_data.keeper
	_stage.setup(observer_position(), Vector2(at[0], at[1]))
	_actors = TextureRect.new()
	_actors.texture = _stage.viewport.get_texture()
	_actors.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_actors.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_actors.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_actors)
	_foreground = Node2D.new()
	add_child(_foreground)
	var logical_plate := _painting_logical_size()
	var tex_size := _paint.texture.get_size() if _paint.texture != null else logical_plate
	var uv_scale := Vector2(tex_size.x / maxf(logical_plate.x, 1.0), tex_size.y / maxf(logical_plate.y, 1.0))
	for outline: Array in _layout_data.occluders:
		var piece := Polygon2D.new()
		var points := PackedVector2Array()
		var uvs := PackedVector2Array()
		for p: Array in outline:
			var pt := Vector2(p[0], p[1])
			points.append(pt)
			uvs.append(pt * uv_scale)
		piece.texture = _paint.texture
		piece.polygon = points
		piece.uv = uvs
		_foreground.add_child(piece)
	for id: String in definition.interactions:
		var button := Button.new()
		button.name = "SouthgateObject_"+id
		button.text = str(definition.interactions[id].label)
		button.add_theme_font_override("font",font)
		button.add_theme_font_size_override("font_size",16)
		var paper := StyleBoxFlat.new()
		paper.bg_color = Color(0.97,0.94,0.86,0.94)
		paper.border_color = Color("#a79b7f")
		paper.set_border_width_all(1)
		paper.set_corner_radius_all(4)
		paper.content_margin_left = 8
		paper.content_margin_right = 8
		paper.content_margin_top = 4
		paper.content_margin_bottom = 4
		button.add_theme_stylebox_override("normal",paper)
		button.add_theme_color_override("font_color",Color("#514c3e"))
		button.modulate = Color(1,1,1,0.90)
		button.pressed.connect(_request_interaction.bind(id))
		add_child(button)
		_markers[id] = button
	resized.connect(_resize_view)
	_resize_view()
	camera_top_left = visual_state.get("camera",_target_camera())
	_present()

func _map_scale() -> float:
	var scale_for_width := maxf(size.x * view_zoom / 960.0, 0.001)
	return maxf(scale_for_width, size.y / 900.0) if release_exploration else scale_for_width

func _map_offset() -> Vector2:
	return -camera_top_left * _map_scale()

func _resize_view() -> void:
	if _paint == null:
		return
	if release_exploration:
		view_size = (size / _map_scale()).max(Vector2.ONE)
	else:
		view_size = Vector2(960, clampf(size.y / _map_scale(), 240, 900))
	camera_top_left = visual_state.get("camera",_target_camera())
	camera_top_left = camera_top_left.clamp(Vector2.ZERO,_world_size()-view_size)
	_present()

func _target_camera() -> Vector2:
	var vertical_lead := minf(30.0 + view_lift, maxf(0.0, view_size.y * 0.5 - 55.0))
	var desired := player_position - view_size * 0.5 - Vector2(0, vertical_lead)
	return desired.clamp(Vector2.ZERO,_world_size()-view_size)

func _process(delta: float) -> void:
	_keyboard_walking = false
	var focus := get_viewport().gui_get_focus_owner()
	if not _current() or focus is LineEdit or focus is TextEdit:
		_clear_input()
	if _pointer_held:
		_pointer_seconds += delta
	var direction := _keyboard_direction()
	if direction!=Vector2.ZERO:
		_advance_keyboard(direction,delta)
	else:
		_advance_walk(delta)
	if _stage == null:
		return
	if _current() and dynamic:
		visual_state.elapsed = float(visual_state.elapsed)+minf(delta,0.05)
	var target := _target_camera()
	if not _current():
		pass # Menus/dialogue hold the current camera as well as the host foot point.
	elif (not dynamic and route.is_empty() and not _keyboard_walking) or camera_top_left.distance_to(target)<0.05:
		camera_top_left = target
	else:
		camera_top_left = camera_top_left.lerp(target,1.0-exp(-10.0*delta))
	_present()
	if _stage.greeting != null:
		_stage.greeting.present(_stage, delta if dynamic else 1.1)
		var merchant: Node3D = _stage.actors.keeper
		pivot_offset = logical_to_local(_painting_origin() + merchant.ground - Vector2(0.0, 28.0))
		scale = Vector2.ONE * (1.0 + 0.85 * smoothstep(0.0, 0.42, float(visual_state.greeting)))

func _clear_keyboard() -> void:
	_held_keys.clear()
	_keyboard_walking = false
	_shift_held = false

func _clear_input() -> void:
	_clear_keyboard()
	_pointer_held = false
	_pointer_seconds = 0.0


func cancel_walk() -> void:
	super.cancel_walk()
	_pointer_held = false
	_pointer_seconds = 0.0
	_double_run = false


func _world_press(mouse: InputEventMouseButton, point: Vector2) -> void:
	if click_at(point) and release_exploration:
		_pointer_held = true
		_double_run = mouse.double_click
	accept_event()


func _gui_input(event: InputEvent) -> void:
	if release_exploration and event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
			_world_press(mouse, local_to_logical(mouse.position))
			return
	super._gui_input(event)


func _is_jogging() -> bool:
	return release_exploration and (_shift_held or _double_run or _pointer_held and _pointer_seconds >= HOLD_TO_RUN)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_pointer_held = false
		_pointer_seconds = 0.0
	if not event is InputEventKey:
		return
	var code: int = event.physical_keycode if event.physical_keycode!=0 else event.keycode
	if release_exploration and code == KEY_SHIFT:
		_shift_held = event.pressed and _current()
		return
	if not WALK_KEYS.has(code):
		return
	var focus := get_viewport().gui_get_focus_owner()
	if not _current() or focus is LineEdit or focus is TextEdit:
		_clear_keyboard()
		return
	get_viewport().set_input_as_handled()
	if event.echo:
		return
	if event.pressed:
		_held_keys[code] = true
		cancel_walk()
	else:
		_held_keys.erase(code)

func _keyboard_direction() -> Vector2:
	var direction := Vector2.ZERO
	# Aliases count once: holding W and Up must not defeat S or increase speed.
	direction.x = float(_held_keys.has(KEY_D) or _held_keys.has(KEY_RIGHT))-float(_held_keys.has(KEY_A) or _held_keys.has(KEY_LEFT))
	direction.y = float(_held_keys.has(KEY_S) or _held_keys.has(KEY_DOWN))-float(_held_keys.has(KEY_W) or _held_keys.has(KEY_UP))
	return direction.normalized()

func _advance_keyboard(direction: Vector2, delta: float) -> void:
	var travel := direction*SPEED*(RUN_MULTIPLIER if _is_jogging() else 1.0)*clampf(delta,0.0,0.05)
	var count := maxi(1,ceili(travel.length()/2.0))
	var step := travel/float(count)
	for i: int in range(count):
		if _move_foot(player_position+step):
			_keyboard_walking = true
		else:
			# A diagonal push can slide along a wall; each short segment, including
			# its rounded host coordinates, still uses the same collision contract.
			var axes := [Vector2(step.x,0),Vector2(0,step.y)]
			for axis: Vector2 in axes:
				if axis.length_squared()>0.000001 and _move_foot(player_position+axis):
					_keyboard_walking = true
					break

func _move_foot(next: Vector2) -> bool:
	if not navigation.clear_segment(player_position,next) or not navigation.clear_segment(player_position.round(),next.round()):
		return false
	var saved := next.round()
	var coordinates: Array = session.snapshot().exploration.positions[scene_id]
	if saved!=Vector2(coordinates[0],coordinates[1]):
		var result: Dictionary = session.commit_walk_position(scene_id,[int(saved.x),int(saved.y)],_run_id,_revision)
		if not bool(result.get("ok",false)):
			cancel_walk()
			feedback.emit(str(result.get("reason","Walk interrupted")))
			return false
		_revision = int(result.revision)
		for id: String in result.get("discovered", []):
			place_discovered.emit(id)
	var direction := next-player_position
	walk_distance += direction.length()
	player_position = next
	facing = ("right" if direction.x>0 else "left") if absf(direction.x)>absf(direction.y) else ("down" if direction.y>0 else "up")
	return true

func _advance_walk(delta: float) -> void:
	if route.is_empty():
		return
	if not _current():
		cancel_walk()
		return
	var budget := SPEED*(RUN_MULTIPLIER if _is_jogging() else 1.0)*clampf(delta,0.0,0.05)
	while budget>0.0001 and not route.is_empty():
		var destination: Vector2 = route[0]
		var distance := player_position.distance_to(destination)
		if distance<0.0001:
			player_position = destination
			route.pop_front()
			continue
		var arrived := budget>=distance
		var next := destination if arrived else player_position.move_toward(destination,budget)
		var travel := player_position.distance_to(next)
		if not _move_foot(next):
			cancel_walk()
			return
		budget -= travel
		if arrived:
			route.pop_front()
	if route.is_empty():
		_double_run = false
		_pointer_held = false
	if route.is_empty() and not pending_target.is_empty():
		var arriving := pending_target
		pending_target = ""
		interaction_count += 1
		interaction_requested.emit(arriving,_run_id,_revision)

func _compute_actor_oversample() -> float:
	var dpr := clampf(DisplayServer.screen_get_scale() if OS.has_feature("web") else 1.0, 1.0, 2.0)
	var win := get_window()
	var win_ratio := clampf(float(win.size.x) / maxf(size.x, 1.0), 1.0, 2.0) if (win != null and size.x > 1.0) else 1.0
	var target_os := clampf(_map_scale() * maxf(dpr, win_ratio) * 1.25, 1.5, 2.75)
	var max_dim := maxf(view_size.x, view_size.y)
	if max_dim > 1.0 and max_dim * target_os > 2880.0:
		target_os = maxf(1.0, 2880.0 / max_dim)
	return target_os

func _present() -> void:
	_paint.position = logical_to_local(_painting_origin())
	_paint.size = _painting_logical_size()*_map_scale()
	if _paint.material is ShaderMaterial:
		_paint.material.set_shader_parameter("elapsed",float(visual_state.elapsed))
	_shadows.position = logical_to_local(_painting_origin())
	_shadows.scale = Vector2.ONE*_map_scale()
	_actors.position = Vector2.ZERO
	_actors.size = view_size*_map_scale()
	_foreground.position = logical_to_local(_painting_origin())
	_foreground.scale = Vector2.ONE*_map_scale()
	_stage.viewport_oversample = _compute_actor_oversample()
	_stage.frame(camera_top_left-_painting_origin(),view_size,observer_position(),walk_distance,(not route.is_empty() or _keyboard_walking) and _current(),float(visual_state.elapsed))
	if life!=null:
		_stage.present_life(life)
	_present_shadows()
	visual_state.camera = camera_top_left
	visual_state.point = player_position
	for id: String in _markers:
		var button: Button = _markers[id]
		var at := _interaction_point(id)
		button.size = button.get_combined_minimum_size()
		button.position = logical_to_local(at)+_marker_offset(id)*_map_scale()
		button.visible = Rect2(Vector2.ZERO,size).encloses(Rect2(button.position,button.size))
		if id != "dock_exit":
			var nearby := player_position.distance_to(at) <= 160.0
			button.visible = button.visible and nearby
		button.disabled = not _current()
		if release_exploration:
			button.visible = button.visible and not button.disabled
			button.focus_mode = Control.FOCUS_NONE if button.disabled else Control.FOCUS_ALL
	_resolve_marker_overlaps()
	queue_redraw()


## Keep road-sign slips from stacking on top of each other (e.g. 万里桥 石级/睨货口).
func _resolve_marker_overlaps() -> void:
	var shown: Array[Button] = []
	for id: String in _markers:
		var b: Button = _markers[id]
		if b.visible:
			shown.append(b)
	shown.sort_custom(func(a: Button, b: Button) -> bool: return a.position.y > b.position.y)
	var placed: Array[Rect2] = []
	for b: Button in shown:
		var r := Rect2(b.position, b.size).grow(2.0)
		var guard := 0
		while guard < 8 and placed.any(func(o: Rect2) -> bool: return o.intersects(r)):
			r.position.y -= b.size.y + 4.0
			guard += 1
		b.position = r.position + Vector2(2.0, 2.0)
		placed.append(r)

func _draw() -> void:
	pass

func walk_only(point: Vector2) -> bool:
	if not _current():
		return false
	_clear_keyboard()
	cancel_walk()
	route.assign(navigation.route(player_position,point))
	return not route.is_empty()

func click_at(point: Vector2) -> bool:
	_clear_keyboard()
	return super.click_at(point)

func _request_interaction(id: String) -> void:
	click_at(_interaction_point(id))

func audit() -> Dictionary:
	var result := super.audit()
	result["camera"] = camera_top_left
	result["view_size"] = view_size
	result["painting_size"] = _world_size()
	result["continuous_world"] = true
	result["actors_available"] = bool(_stage.actors.player.available) and (not _stage.actors.has("keeper") or bool(_stage.actors.keeper.available))
	return result
