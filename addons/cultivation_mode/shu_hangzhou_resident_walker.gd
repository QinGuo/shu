extends "res://addons/cultivation_mode/shu_chengdu_district_walker.gd"
## Shared roaming, depth sorting and conversations for the connected Hangzhou paintings.

signal resident_spoke(id: String)

const TALK_DISTANCE := 76.0
const HangzhouResidents := preload("res://addons/cultivation_mode/shu_qiantang_residents.gd")
const HangzhouResidentSprite := preload("res://addons/cultivation_mode/shu_qiantang_resident_sprite.gd")

var resident_layout: Dictionary = {}
var hidden_interactions: Array[String] = []
var _hangzhou_residents: HangzhouResidents
var _resident_sprites: Array[HangzhouResidentSprite] = []
var _behind: Node2D
var _in_front: Node2D
var _approaching: Dictionary = {}
var _conversation := ""
var _talk_distance := TALK_DISTANCE


func setup(host: RefCounted, map_id: String, map: Dictionary, font: Font, enabled: bool) -> void:
	super.setup(host, map_id, map, font, enabled)
	if resident_layout.is_empty() and map_id != "hangzhou_qiantang_gate":
		return
	_hangzhou_residents = visual_state.get("residents")
	if _hangzhou_residents == null:
		_hangzhou_residents = HangzhouResidents.new()
		_hangzhou_residents.setup(float(visual_state.elapsed), resident_layout, map)
		visual_state.residents = _hangzhou_residents
	_behind = Node2D.new()
	_in_front = Node2D.new()
	for layer: Node2D in [_behind, _in_front]:
		layer.y_sort_enabled = true
		add_child(layer)
	move_child(_behind, _actors.get_index())
	move_child(_in_front, _actors.get_index() + 1)
	var art := HangzhouResidentSprite.catalogs()
	var shadow := HangzhouResidentSprite.shadow_texture()
	for resident: Dictionary in _hangzhou_residents.people:
		var figure := HangzhouResidentSprite.new()
		_behind.add_child(figure)
		figure.install(resident.profile, art, shadow, resident_layout.is_empty())
		_resident_sprites.append(figure)
	_present_hangzhou_residents()

func _apply_district_player_perspective() -> void:
	pass


func _present() -> void:
	super._present()
	for interaction: String in hidden_interactions:
		if _markers.has(interaction):
			_markers[interaction].hide()
	if is_instance_valid(_behind):
		_present_hangzhou_residents()


func _present_hangzhou_residents() -> void:
	var speaking_id := _conversation if _approaching.is_empty() else str(_approaching.profile.id)
	_hangzhou_residents.advance(float(visual_state.elapsed), player_position, speaking_id)
	for layer: Node2D in [_behind, _in_front]:
		layer.position = logical_to_local(_painting_origin())
		layer.scale = Vector2.ONE * _map_scale()
	for index in _resident_sprites.size():
		var citizen: Dictionary = _hangzhou_residents.people[index]
		var figure := _resident_sprites[index]
		var layer := _in_front if float(citizen.foot.y) > player_position.y else _behind
		if figure.get_parent() != layer:
			figure.reparent(layer, false)
		figure.present(citizen, _hangzhou_residents.height_at(citizen.foot) * float(citizen.profile.height))


func _gui_input(event: InputEvent) -> void:
	if _hangzhou_residents != null and _current():
		if event is InputEventMouseMotion:
			var hit := _resident_at(local_to_logical(event.position))
			mouse_default_cursor_shape = Control.CURSOR_ARROW if hit.is_empty() else Control.CURSOR_POINTING_HAND
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var hit := _resident_at(local_to_logical(event.position))
			if not hit.is_empty():
				_approach_resident(hit)
				accept_event()
				return
	super._gui_input(event)


func cancel_walk() -> void:
	_approaching = {}
	super.cancel_walk()


func end_resident_conversation() -> void:
	_conversation = ""


func _resident_at(point: Vector2) -> Dictionary:
	var front: Dictionary = {}
	var front_y := -INF
	for citizen: Dictionary in _hangzhou_residents.people:
		var foot: Vector2 = citizen.foot
		var height := _hangzhou_residents.height_at(foot) * float(citizen.profile.height)
		var body := Rect2(foot - Vector2(height * 0.24, height), Vector2(height * 0.48, height))
		if foot.y > front_y and body.has_point(point):
			front = citizen
			front_y = foot.y
	return front


func _approach_resident(citizen: Dictionary) -> void:
	_clear_keyboard()
	cancel_walk()
	_conversation = ""
	_talk_distance = TALK_DISTANCE
	var foot: Vector2 = citizen.foot
	if player_position.distance_to(foot) > TALK_DISTANCE:
		route.assign(navigation.route(player_position, foot, TALK_DISTANCE - 8.0))
		if route.is_empty():
			route.assign(_route_to_street_edge(foot))
		if route.is_empty():
			feedback.emit("这里暂时走不过去。")
			return
		_talk_distance = maxf(TALK_DISTANCE, foot.distance_to(route[-1]) + 2.0)
	_approaching = citizen
	_advance_resident_conversation()


func _route_to_street_edge(foot: Vector2) -> Array[Vector2]:
	# Residents can use the narrow frontage where the player's wider footprint cannot fit.
	var first_angle := (player_position - foot).angle()
	for distance: float in [64.0, 88.0, 112.0, 136.0]:
		for step in range(12):
			var point := (foot + Vector2.from_angle(first_angle + step * TAU / 12.0) * distance).round()
			if navigation.blocked(point) or not _hangzhou_residents.navigation.clear_segment(foot, point):
				continue
			var approach: Array[Vector2] = navigation.route(player_position, point)
			if not approach.is_empty():
				return approach
	return []


func _process(delta: float) -> void:
	super._process(delta)
	_advance_resident_conversation()


func _advance_resident_conversation() -> void:
	if _approaching.is_empty() or not route.is_empty():
		return
	if _current() and player_position.distance_to(_approaching.foot) <= _talk_distance:
		_conversation = str(_approaching.profile.id)
		resident_spoke.emit(_conversation)
	_approaching = {}
