extends Node2D
## Water and small props are drawn in the same coordinates as the painting.

var _walker: Control
var _points: Dictionary
var _channel := false
var _bowl := false
var _clock := -1.0


func install(walker: Control, points: Dictionary, flags: Dictionary) -> void:
	_walker = walker
	_points = points
	_channel = bool(flags.get("hupao_channel", false))
	_bowl = bool(flags.get("hupao_bowl", false))
	walker.add_child(self)
	walker.move_child(self, walker._actors.get_index())
	_process(0.0)


func _process(_delta: float) -> void:
	position = _walker.logical_to_local(Vector2.ZERO)
	scale = Vector2.ONE * _walker._map_scale()
	var elapsed := float(_walker.visual_state.elapsed)
	if elapsed != _clock:
		_clock = elapsed
		queue_redraw()


func _at(key: String) -> Vector2:
	var point: Array = _points[key]
	return Vector2(point[0], point[1])


func _draw() -> void:
	var spout := _at("spout")
	var landing := _at("stream_end")
	var pool := _at("pool")
	var leaf := _at("leaf_shelf") if _channel else spout + Vector2(-6, -3)
	var cup := landing + Vector2(4, 4) if _bowl else _at("bowl_rest")
	draw_colored_polygon(PackedVector2Array([
		leaf + Vector2(-6, -3), leaf + Vector2(0, -7), leaf + Vector2(1, -4),
		leaf + Vector2(6, -4), leaf + Vector2(4, 2), leaf + Vector2(-2, 1),
	]), Color("#a05a33"))
	draw_line(leaf + Vector2(-4, -2), leaf + Vector2(4, 2), Color("#d0a36e"), 1.0, true)

	var bowl_outline := PackedVector2Array([
		cup + Vector2(-11, -3), cup + Vector2(-8, 4), cup + Vector2(6, 5), cup + Vector2(11, -3),
	])
	draw_colored_polygon(bowl_outline, Color("#6b7065"))
	draw_set_transform(cup, 0.0, Vector2(1.0, 0.33))
	draw_circle(Vector2.ZERO, 11.0, Color("#bab6a3"), true, -1.0, true)
	draw_circle(Vector2.ZERO, 8.0, Color("#8eacb0") if _bowl else Color("#474b43"), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)

	if _channel:
		var middle := spout.lerp(landing, 0.44) + Vector2(4, -2)
		draw_polyline(PackedVector2Array([spout, middle, landing]),
			Color(0.80, 0.91, 0.91, 0.87), 2.3, true)
	else:
		var interval := 0.85 if _bowl else 1.45
		var drop := spout.lerp(landing, fposmod(_clock / interval, 1.0))
		draw_line(drop, drop + Vector2(1, 3), Color(0.92, 0.94, 0.86, 0.85), 1.8, true)
	_ripples(pool, 0.22 if _channel else 0.10, 32.0)
	if _bowl:
		_ripples(cup, 0.47, 7.0)


func _ripples(at: Vector2, opacity: float, extent: float) -> void:
	draw_set_transform(at, 0.0, Vector2(1.0, 0.35))
	for index in range(2):
		var phase := fposmod(_clock * 0.55 + index * 0.5, 1.0)
		draw_arc(Vector2.ZERO, 2.0 + phase * extent, 0.0, TAU, 38,
			Color(0.79, 0.87, 0.80, opacity * (1.0 - phase)), 1.4, true)
	draw_set_transform(Vector2.ZERO)
