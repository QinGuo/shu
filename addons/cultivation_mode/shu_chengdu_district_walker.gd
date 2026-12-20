extends "res://addons/cultivation_mode/chengdu_southgate_walker.gd"
## Reuse the same camera, input, actor rig and host interactions on a district painting.

signal resident_greeted(id: String)

const Districts := preload("res://addons/cultivation_mode/shu_chengdu_districts.gd")
const Residents := preload("res://addons/cultivation_mode/shu_qiantang_residents.gd")
const ResidentSprite := preload("res://addons/cultivation_mode/shu_qiantang_resident_sprite.gd")
const TALK_RADIUS := 69.0
const BASE_PROJECTED_PLAYER_PX := 57.0
const HERO_TOPKNOT_HEIGHT_RATIO := 1.12

var painting: Texture2D
var _contact_shadow: Polygon2D
var _residents: Residents
var _figures: Array[ResidentSprite] = []
var _residents_behind: Node2D
var _residents_ahead: Node2D
var _resident_actions: Dictionary
var _resident_stops: Dictionary = {}
var _greet_target: Dictionary
var _resident_story_target := ""


func install_residents(profile: Dictionary, actions: Dictionary) -> void:
	var layout := profile.duplicate(true)
	for person: Dictionary in layout.people:
		person.home = [person.home[0] * 2, person.home[1] * 2]
	for area: String in layout.destinations:
		var points: Array = layout.destinations[area]
		for index in points.size():
			points[index] = [points[index][0] * 2, points[index][1] * 2]
	var remembered: Dictionary = visual_state.get("district_residents", {})
	_residents = remembered.get(scene_id)
	if _residents == null:
		_residents = Residents.new()
		_residents.setup(float(visual_state.elapsed), layout, definition)
		remembered[scene_id] = _residents
		visual_state.district_residents = remembered
	_resident_actions = actions
	_residents_behind = Node2D.new()
	_residents_ahead = Node2D.new()
	for layer: Node2D in [_residents_behind, _residents_ahead]:
		layer.y_sort_enabled = true
		add_child(layer)
	move_child(_residents_behind, _actors.get_index())
	move_child(_residents_ahead, _actors.get_index() + 1)
	var catalog := ResidentSprite.catalogs()
	var shadow := ResidentSprite.shadow_texture()
	for person: Dictionary in _residents.people:
		var action: String = _resident_actions.get(person.profile.id, "")
		if not action.is_empty():
			_resident_stops[action] = person
		var figure := ResidentSprite.new()
		_residents_behind.add_child(figure)
		figure.install(person.profile, catalog, shadow, false)
		_figures.append(figure)
	_present_residents()


func has_resident(id: String) -> bool:
	return _residents != null and _residents.people.any(func(person: Dictionary): return person.profile.id == id)


func _apply_district_player_perspective() -> void:
	if _stage == null or not _stage.actors.has("player"):
		return
	var ref_h := _residents.height_at(player_position) if _residents != null else lerpf(56.0, 106.0, clampf(inverse_lerp(500.0, 940.0, player_position.y), 0.0, 1.0))
	var factor := clampf((ref_h * HERO_TOPKNOT_HEIGHT_RATIO) / BASE_PROJECTED_PLAYER_PX, 0.98, 2.25)
	(_stage.actors.player as Node3D).scale = Vector3.ONE * factor
	if is_instance_valid(_contact_shadow):
		_contact_shadow.scale = Vector2.ONE * factor


func _present() -> void:
	_apply_district_player_perspective()
	super._present()
	if _residents != null:
		_present_residents()


func _present_residents() -> void:
	var speaking: String = _greet_target.get("profile", {}).get("id", "")
	_residents.advance(float(visual_state.elapsed), player_position, speaking)
	for layer: Node2D in [_residents_behind, _residents_ahead]:
		layer.position = logical_to_local(Vector2.ZERO)
		layer.scale = Vector2.ONE * _map_scale()
	var sun_dir := _resident_sun_screen_dir()
	var t_now := float(visual_state.elapsed)
	for index in _figures.size():
		var person := _residents.people[index]
		var figure := _figures[index]
		var layer := _residents_ahead if person.foot.y > player_position.y else _residents_behind
		if figure.get_parent() != layer:
			figure.reparent(layer, false)
		var h := _residents.height_at(person.foot) * float(person.profile.height)
		figure.shadow_params = {
			"cast_vec": (sun_dir * h * 0.55).limit_length(h * 0.45),
			"cast_op": 0.52,
			"cont_op": 0.70,
			"mul_rgb": Color(0.56, 0.60, 0.68),
			"softness": 1.1,
			"time": t_now,
		}
		figure.present(person, h)


func _resident_sun_screen_dir() -> Vector2:
	if _stage != null and is_instance_valid(_stage):
		var sun_v: Variant = _stage.get("sun")
		if sun_v is DirectionalLight3D and is_instance_valid(sun_v):
			var ray: Vector3 = -(sun_v as DirectionalLight3D).basis.z
			var g := Vector2(ray.x, ray.z) / maxf(0.25, -ray.y)
			# Ground offset per upright unit -> painting pixels per projected figure pixel (camera pitch 45 deg).
			return Vector2(g.x / sin(PI / 4.0), g.y)
	return Vector2(0.57, -0.57)


func _gui_input(event: InputEvent) -> void:
	if _residents != null and _current() and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var logical := local_to_logical(event.position)
		var selected: Dictionary = {}
		var depth := -INF
		for person: Dictionary in _residents.people:
			var foot: Vector2 = person.foot
			var height := _residents.height_at(foot) * float(person.profile.height)
			if foot.y >= depth and Rect2(foot - Vector2(height * 0.24, height), Vector2(height * 0.48, height)).has_point(logical):
				selected = person
				depth = foot.y
		if not selected.is_empty():
			_greet_resident(selected)
			accept_event()
			return
	super._gui_input(event)


func _greet_resident(person: Dictionary) -> void:
	var action: String = _resident_actions.get(person.profile.id, "")
	if not action.is_empty():
		_request_interaction(action)
		return
	_clear_input()
	cancel_walk()
	_greet_target = person
	if player_position.distance_to(person.foot) > TALK_RADIUS:
		route.assign(navigation.route(player_position, person.foot, TALK_RADIUS - 8.0))
	_announce_resident()


func resident_foot_for_scene(walk_scene: String, id: String) -> Vector2:
	if walk_scene == scene_id and _resident_stops.has(id):
		return _resident_stops[id].foot
	return Vector2.INF


func _interaction_point(id: String) -> Vector2:
	var foot := resident_foot_for_scene(scene_id, id)
	return foot if foot.is_finite() else super._interaction_point(id)


func _request_interaction(id: String) -> void:
	if not _resident_stops.has(id):
		super._request_interaction(id)
		return
	if not _current():
		return
	_clear_input()
	cancel_walk()
	var radius := float(definition.interactions[id].radius)
	route.assign(navigation.route(player_position, _interaction_point(id), radius - 2.0))
	if route.is_empty():
		feedback.emit("那里走不到。")
		return
	_begin_resident_story(id)
	pending_target = id


func click_at(point: Vector2) -> bool:
	var walking := super.click_at(point)
	if _resident_stops.has(pending_target):
		_begin_resident_story(pending_target)
	return walking


func _begin_resident_story(id: String) -> void:
	_resident_story_target = id
	_greet_target = _resident_stops[id]


func cancel_walk() -> void:
	_greet_target = {}
	_resident_story_target = ""
	super.cancel_walk()


func _process(delta: float) -> void:
	super._process(delta)
	_announce_resident()


func _announce_resident() -> void:
	if _greet_target.is_empty() or not route.is_empty():
		return
	if _resident_story_target.is_empty() and _current() and player_position.distance_to(_greet_target.foot) <= TALK_RADIUS:
		resident_greeted.emit(_greet_target.profile.id)
	_resident_story_target = ""
	_greet_target = {}

func _painting_texture() -> Texture2D:
	return painting

func _painting_layout() -> Dictionary:
	var district: Dictionary = Districts.layout().districts.get(scene_id, {})
	return {"keeper": [0, 0], "occluders": district.get("occluders", []), "marker_offsets": {}}

func _painting_shader() -> Shader:
	return null

func _create_stage() -> Node:
	var stage := super._create_stage()
	stage.include_street_cast = false
	return stage

func _create_shadows() -> Node2D:
	var layer := Node2D.new()
	_contact_shadow = Polygon2D.new()
	var outline := PackedVector2Array()
	for step in range(24):
		var angle := TAU * float(step) / 24.0
		outline.append(Vector2(cos(angle) * 15.0, sin(angle) * 4.5))
	_contact_shadow.polygon = outline
	_contact_shadow.color = Color(0.19, 0.16, 0.13, 0.21)
	layer.add_child(_contact_shadow)
	return layer

func _present_shadows() -> void:
	_contact_shadow.position = player_position + Vector2(0.0, 1.0)

func _marker_offset(id: String) -> Vector2:
	var button: Button = _markers[id]
	return Vector2(-button.size.x * 0.5 / _map_scale(), -94.0)

