extends Node2D
## Water accents and a fallen leaf in the painting's coordinates.

const LEAF_COLOR := Color("#a03826")
const LEAF_OUTLINE := Color("#692c28")
const WATER_LIGHT := Color(0.83, 0.91, 0.83, 0.26)

var _walker: Control
var _landing: Vector2
var _eddy: Vector2
var _drift: Curve2D
var _choice := ""
var _chosen_at := 0.0
var _clock := -1.0


func install(walker: Control, water: Dictionary, state: Dictionary) -> void:
	_walker = walker
	_landing = _point(water.stream_end)
	_eddy = _point(water.eddy)
	_drift = Curve2D.new()
	for point: Array in water.drift:
		_drift.add_point(_point(point))
	for action in ["jiuxi_stone", "jiuxi_current"]:
		if state.flags.get(action, false):
			_choice = action
	var attempt := int(state.counts.get("jiuxi_stone", 0)) + int(state.counts.get("jiuxi_current", 0))
	var visual: Dictionary = _walker.visual_state
	var elapsed := float(visual.elapsed)
	if attempt != int(visual.get("leaf_attempt", attempt)):
		visual.leaf_chosen_at = elapsed
	_chosen_at = float(visual.get("leaf_chosen_at", elapsed - 12.0))
	visual.leaf_attempt = attempt
	walker.add_child(self)
	walker.move_child(self, walker._actors.get_index())
	_process(0.0)


func _point(coords: Array) -> Vector2:
	return Vector2(coords[0], coords[1])


func _process(_delta: float) -> void:
	position = _walker.logical_to_local(Vector2.ZERO)
	scale = Vector2.ONE * _walker._map_scale()
	var elapsed := float(_walker.visual_state.elapsed)
	if elapsed != _clock:
		_clock = elapsed
		queue_redraw()


func _draw() -> void:
	for ring in range(3):
		var phase := fposmod(_clock * 0.42 + ring / 3.0, 1.0)
		var alpha := sin(phase * PI) * (1.0 - phase)
		_ripple(_landing, 7.0 + phase * 59.0, Color(0.79, 0.88, 0.84, alpha * 0.56))

	var age := maxf(0.0, _clock - _chosen_at) if _walker.dynamic else 12.0
	if _choice == "jiuxi_stone":
		var angle := age * 1.72
		var at := _eddy + Vector2(cos(angle) * 19.0, sin(angle) * 6.0)
		_leaf(at, angle)
		_ripple(_eddy, 23.0, WATER_LIGHT)
	elif _choice == "jiuxi_current":
		var progress := clampf(age / 6.0, 0.0, 1.0)
		var at := _drift.sample_baked(_drift.get_baked_length() * progress)
		_leaf(at, 0.2 + sin(age * 2.2) * 0.5)
		if progress < 1.0:
			_ripple(at, 9.0, WATER_LIGHT)


func _ripple(at: Vector2, extent: float, ink: Color) -> void:
	draw_set_transform(at, 0.0, Vector2(1.0, 0.31))
	draw_arc(Vector2.ZERO, extent, 0.0, TAU, 28, ink, 1.6, true)
	draw_set_transform(Vector2.ZERO)


func _leaf(at: Vector2, angle: float) -> void:
	draw_set_transform(at, angle, Vector2(1.0, 0.76))
	var tips := PackedVector2Array([
		Vector2(-8, 1), Vector2(-9, -4), Vector2(-3, -3), Vector2(0, -10),
		Vector2(3, -4), Vector2(8, -7), Vector2(7, -1), Vector2(12, 1),
		Vector2(4, 5), Vector2(0, 8), Vector2(-4, 4), Vector2(-8, 1),
	])
	draw_colored_polygon(tips, LEAF_COLOR)
	draw_polyline(tips, LEAF_OUTLINE, 1.1, true)
	draw_line(Vector2(-6, 7), Vector2(2, 0), Color("#d89255"), 1.0, true)
	draw_set_transform(Vector2.ZERO)
