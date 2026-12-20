extends "res://addons/cultivation_mode/town_walker.gd"
## Renders the existing walking plane against the calibrated river-street painting.

const Painting := preload("res://assets/art/town_painted_street/painted-street.png")
const PlayerSheet := preload("res://assets/art/shanxia_hd2d/player-walk.svg")
const SellerSheet := preload("res://assets/art/shanxia_hd2d/tea-seller-walk.svg")
const JIANG_LOCO_TEX := preload("res://assets/art/chapter1_cast/jiang_locomotion.webp")
const JIANG_IDLE_TEX := preload("res://assets/art/chapter1_cast/jiang_idle_unified.webp")
const JIANG_DORSAL_LOCO_TEX := preload("res://assets/art/chapter1_cast/jiang_dorsal_locomotion.webp")
const JIANG_DORSAL_IDLE_TEX := preload("res://assets/art/chapter1_cast/jiang_dorsal_idle.webp")
const SOURCE := "res://assets/art/town_painted_street/source.json"
const FRAME := Vector2(1280, 720)
const ORIGIN := Vector2(640, 400)
const WORLD_SCALE := 80.0
const DIRECTIONS := ["down", "up", "left", "right"]
const LABEL_SIZE := 24
const PARCHMENT := Color("#f9edcf")
const BRASS := Color("#f3ce88")

# Source camera at 40 degrees and 17.1 units, shifted 2.2 units horizontally.
# The painting was authored against this view with a vertical FOV of 39 degrees.
var _eye := Vector3(2.2, sin(deg_to_rad(40.0)) * 17.1, cos(deg_to_rad(40.0)) * 17.1)
var _forward := (Vector3(0, 0.25, 0.25) - _eye).normalized()
var _right := _forward.cross(Vector3.UP).normalized()
var _up := _right.cross(_forward)
var _focal := FRAME.y * 0.5 / tan(deg_to_rad(39.0) * 0.5)
var _actors: Dictionary[String, Dictionary] = {}
var _targets: Array[Dictionary] = []
var _label_style := StyleBoxFlat.new()
var _active_label_style := StyleBoxFlat.new()
var _actor_tint := Color.WHITE
var _loco_face_left := false


func setup(host: RefCounted, map_id: String, map: Dictionary, font: Font, enabled: bool) -> void:
	super.setup(host, map_id, map, font, enabled)
	for style: StyleBoxFlat in [_label_style, _active_label_style]:
		style.set_corner_radius_all(5)
		style.set_border_width_all(1)
	_label_style.bg_color = Color(0.15, 0.20, 0.18, 0.93)
	_label_style.border_color = Color("#b29969")
	_active_label_style.bg_color = Color("#425b50")
	_active_label_style.border_color = BRASS
	mouse_exited.connect(_clear_hover)
	resized.connect(queue_redraw)


func add_residents(pack: Dictionary, heights: Dictionary) -> void:
	for id: String in definition.interactions:
		var item: Dictionary = definition.interactions[id]
		var at := Vector2(float(item.position[0]), float(item.position[1]))
		var label := str(item.label)
		if id == "tea_seller":
			_actors[id] = {"texture": SellerSheet, "height": 1.48}
		else:
			var character_id := str(pack.actions[item.action].get("character", ""))
			if heights.has(character_id):
				var character: Dictionary = pack.characters[character_id]
				var texture := load(str(character.portrait)) as Texture2D
				if texture != null:
					_actors[id] = {"texture": texture, "height": float(heights[character_id])}
					label = str(character.name)
		var ground := _project(at)
		var body := Rect2()
		var label_center := ground + Vector2(0, 23)
		if _actors.has(id):
			var actor: Dictionary = _actors[id]
			body = _person_rect(at, actor.height, actor.texture, id == "tea_seller")
			label_center = Vector2(body.get_center().x, body.position.y - 13)
		# Keep the two neighbors in front of the shop visibly distinct.
		if id == "zhou_xiaoman":
			label_center.y -= 30
		elif id == "mountain_exit":
			label = "返山石阶"
			label_center = ground + Vector2(-46, -14)
		label = _target_label(id, label)
		var width := _font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_SIZE).x + 18
		var nameplate := Rect2(label_center - Vector2(width * 0.5, 15), Vector2(width, 30))
		_targets.append({"id": id, "at": at, "label": label, "ground": ground,
			"body": body, "nameplate": nameplate})
	_targets.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.y < b.at.y)
	queue_redraw()


func _target_label(_id: String, label: String) -> String:
	return label


func audit() -> Dictionary:
	var result := super.audit()
	var labels: Dictionary = {}
	for target: Dictionary in _targets:
		var plate: Rect2 = target.nameplate
		labels[target.id] = Rect2(_map_offset() + plate.position * _map_scale(), plate.size * _map_scale())
	result["painted"] = {"source": SOURCE, "labels": labels, "resident_count": _actors.size()}
	return result


func _project(point: Vector2, height: float = 0.0) -> Vector2:
	var flat := (point - ORIGIN) / WORLD_SCALE
	var delta := Vector3(flat.x, height, flat.y) - _eye
	return FRAME * 0.5 + Vector2(delta.dot(_right), -delta.dot(_up)) * _focal / delta.dot(_forward)


func logical_to_local(point: Vector2) -> Vector2:
	return _map_offset() + _project(point) * _map_scale()


func local_to_logical(point: Vector2) -> Vector2:
	var screen := super.local_to_logical(point) - FRAME * 0.5
	var ray := _forward + (screen.x * _right - screen.y * _up) / _focal
	var ground := _eye - ray * _eye.y / ray.y
	return Vector2(ground.x, ground.z) * WORLD_SCALE + ORIGIN


func _person_rect(at: Vector2, stature: float, texture: Texture2D, sheet: bool) -> Rect2:
	var feet := _project(at)
	var height := feet.y - _project(at, stature).y
	var aspect := 80.0 / 104.0 if sheet else float(texture.get_width()) / texture.get_height()
	var dimensions := Vector2(height * aspect, height)
	return Rect2(feet - Vector2(dimensions.x * 0.5, dimensions.y), dimensions)


func _pick(point: Vector2) -> String:
	for target: Dictionary in _targets:
		if target.nameplate.has_point(point):
			return target.id
	for index: int in range(_targets.size() - 1, -1, -1):
		var target: Dictionary = _targets[index]
		if target.body.has_point(point) or point.distance_to(target.ground) <= 13.0:
			return target.id
	return ""


func _clear_hover() -> void:
	_hover = ""
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var hovered := _pick(super.local_to_logical(event.position))
		if hovered != _hover:
			_hover = hovered
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var point := super.local_to_logical(event.position)
		if not Rect2(Vector2.ZERO, FRAME).has_point(point) or not _current():
			return
		var target_id := _pick(point)
		if target_id.is_empty():
			_start_walk(local_to_logical(event.position).round(), 0.0)
		else:
			walk_to_interaction(target_id)
		accept_event()


func _draw() -> void:
	if _font == null:
		return
	_draw_backdrop()
	draw_set_transform(_map_offset(), 0, Vector2.ONE * _map_scale())
	if not route.is_empty():
		var points := PackedVector2Array([_project(player_position)])
		for point: Vector2 in route:
			points.append(_project(point))
		draw_polyline(points, Color(0.22, 0.34, 0.27, 0.65), 2.5, true)
		draw_arc(points[-1], 8.0, 0, TAU, 24, TEAL, 2.5, true)
	var player_drawn := false
	for target: Dictionary in _targets:
		if not player_drawn and player_position.y <= target.at.y:
			_draw_player()
			player_drawn = true
		if _actors.has(target.id):
			var actor: Dictionary = _actors[target.id]
			_draw_person(actor.texture, target.body, target.ground, target.id == "tea_seller")
	if not player_drawn:
		_draw_player()
	for target: Dictionary in _targets:
		var selected: bool = target.id == _hover or target.id == pending_target
		if selected or not _actors.has(target.id):
			draw_arc(target.ground, 11.0 if selected else 7.0, 0, TAU, 24, INK, 3.0, true)
			draw_arc(target.ground, 10.0 if selected else 6.0, 0, TAU, 24, BRASS, 2.0, true)
		draw_style_box(_active_label_style if selected else _label_style, target.nameplate)
		_label(target.nameplate.get_center() + Vector2(0, 7), target.label, PARCHMENT, LABEL_SIZE)


func _draw_backdrop() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#394f48"))
	draw_set_transform(_map_offset(), 0, Vector2.ONE * _map_scale())
	draw_texture_rect(Painting, Rect2(Vector2.ZERO, FRAME), false)


func _draw_player() -> void:
	if JIANG_LOCO_TEX != null:
		_draw_player_locomotion()
		return
	var row := DIRECTIONS.find(facing)
	var step := int(walk_distance / 16.0) % 4 if not route.is_empty() else 0
	_draw_person(PlayerSheet, _person_rect(player_position, 1.50, PlayerSheet, true),
		_project(player_position), true, row, step)


## Unified ~3.0-head 6-frame Walk billboard (same sheet as Century Park & HD-2D battles).
func _draw_player_locomotion() -> void:
	if facing == "left":
		_loco_face_left = true
	elif facing == "right":
		_loco_face_left = false
	var feet := _project(player_position)
	var body_h := feet.y - _project(player_position, 1.50).y
	var moving := not route.is_empty()
	var is_dorsal := (facing == "up")
	# Dual ground shadow: soft angled sun-cast projection + dark boot-sole contact AO.
	draw_set_transform(_map_offset() + (feet + Vector2(14.0, -4.0)) * _map_scale(), -0.18, Vector2(1.15, 0.24) * _map_scale())
	draw_circle(Vector2.ZERO, body_h * 0.25, Color(0.14, 0.12, 0.09, 0.18), true, -1.0, true)
	draw_set_transform(_map_offset() + feet * _map_scale(), 0, Vector2(1.0, 0.30) * _map_scale())
	draw_circle(Vector2(2, 1), body_h * 0.28, Color(0.18, 0.15, 0.10, 0.40), true, -1.0, true)
	var sx := -1.0 if _loco_face_left else 1.0
	draw_set_transform(_map_offset() + feet * _map_scale(), 0, Vector2(sx, 1.0) * _map_scale())
	var sheet_tex: Texture2D = JIANG_DORSAL_LOCO_TEX if (is_dorsal and JIANG_DORSAL_LOCO_TEX != null) else JIANG_LOCO_TEX
	var idle_tex: Texture2D = JIANG_DORSAL_IDLE_TEX if (is_dorsal and JIANG_DORSAL_IDLE_TEX != null) else JIANG_IDLE_TEX
	if moving or idle_tex == null:
		var s := maxf(0.25, float(sheet_tex.get_width()) / 1536.0) if sheet_tex != null else 1.0
		var px := body_h / 236.0
		var step := int(walk_distance / 14.0) % 6 if moving else 0
		var cell := Rect2(-128.0 * px, -276.0 * px, 256.0 * px, 288.0 * px)
		draw_texture_rect_region(sheet_tex, cell, Rect2(float(step) * 256.0 * s, 0.0, 256.0 * s, 288.0 * s), _actor_tint)
	else:
		var ih := float(idle_tex.get_height())
		var iw := float(idle_tex.get_width())
		var ipx := body_h / maxf(ih, 1.0)
		draw_texture_rect(idle_tex, Rect2(-iw * 0.5 * ipx, -ih * ipx, iw * ipx, ih * ipx), false, _actor_tint)
	draw_set_transform(_map_offset(), 0, Vector2.ONE * _map_scale())


func _draw_person(texture: Texture2D, body: Rect2, feet: Vector2, sheet: bool, row: int = 0, step: int = 0) -> void:
	draw_set_transform(_map_offset() + feet * _map_scale(), 0, Vector2(1.0, 0.30) * _map_scale())
	draw_circle(Vector2(2, 1), body.size.y * 0.28, Color(0.20, 0.16, 0.10, 0.37), true, -1.0, true)
	draw_set_transform(_map_offset(), 0, Vector2.ONE * _map_scale())
	if sheet:
		draw_texture_rect_region(texture, body, Rect2(step * 80, row * 112, 80, 104), _actor_tint)
	else:
		draw_texture_rect(texture, body, false, _actor_tint)
