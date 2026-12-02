extends "res://scripts/formation_skirmish/bamboo_ground_light_stage.gd"

const TRAIL_GRID := Color("#49412d24")

var _beat_steps: Dictionary[int, Dictionary] = {}


func _init() -> void:
	show_ground_actions = true


func _grid_readable_edge(mesh: ImmediateMesh, center: Vector3, a: Vector3, b: Vector3, home: bool, current: bool) -> void:
	if _deploying:
		super._grid_readable_edge(mesh, center, a, b, home, current)
		return
	_grid_strip(mesh, a, b, a.lerp(center, 0.022), b.lerp(center, 0.022), TRAIL_GRID)


func play_beat(events: Array[Dictionary]) -> bool:
	_beat_steps.clear()
	for event: Dictionary in events:
		if event.type == "move":
			_beat_steps[event.index] = event
	return super.play_beat(events)


func can_replay_step(event: Dictionary) -> bool:
	return event.get("type") == "move"


func _show_step_ground(index: int, cell: Vector2i) -> void:
	_basket_contact.clear()
	var step: Dictionary = _review_frame.get("action", {}) if is_replaying_review() else _beat_steps.get(index, {})
	var rock := NO_CELL
	if step.get("index", -1) == index and step.get("to", NO_CELL) == cell:
		rock = _rock_along_step(step)
	var ink := FORM_LIGHT if _battle.units[index].team == 0 else RAM_APPROACH_INK
	_show_step_arrow(index, cell, ink, {rock: BLOCK_LIGHT} if rock != NO_CELL else {})


func _draw_review(canvas: Control) -> void:
	super._draw_review(canvas)
	var rock := _rock_along_step(_review_frame.action)
	if rock != NO_CELL:
		var rim := cell_polygon(rock)
		rim.append(rim[0])
		canvas.draw_polyline(rim, BLOCK_LIGHT, 2.5, true)
		_draw_tile_caption(canvas, rock, "绕石", BLOCK_LIGHT, true)


func _rock_along_step(step: Dictionary) -> Vector2i:
	return (_battle as Trial).rock_along_step(step)
