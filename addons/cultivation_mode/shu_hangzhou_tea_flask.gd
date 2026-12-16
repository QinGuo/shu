extends Node2D
## Keep the kettle on its counter, in the player's hand, or at the recipient's counter.

var _walker: Control
var _counter: Vector2
var _destination: Vector2
var _carrying := false
var _delivered := false
var _last_foot: Vector2
var _side := 1.0
var _steam_clock := -1.0


func install(walker: Control, counter: Array, destination: Array, flags: Dictionary) -> void:
	_walker = walker
	_counter = Vector2(counter[0], counter[1])
	_destination = Vector2(destination[0], destination[1])
	_carrying = flags.linan_tea_carried
	_delivered = flags.linan_tea_delivered
	_last_foot = _walker.player_position
	_side = float(_walker.visual_state.get("flask_side", 1.0))
	walker.add_child(self)
	walker.move_child(self, walker._actors.get_index() + 1)
	_process(0.0)


func _process(_delta: float) -> void:
	var foot: Vector2 = _walker.player_position
	if absf(foot.x - _last_foot.x) > 0.05:
		_side = signf(foot.x - _last_foot.x)
		_walker.visual_state.flask_side = _side
	_last_foot = foot
	var anchor := _destination if _delivered else _counter
	if _carrying:
		var bob := sin(_walker.walk_distance * 0.23) * 1.5
		anchor = foot + _walker.tea_hand_offset(_side) + Vector2(0.0, bob)
	position = _walker.logical_to_local(anchor)
	scale = Vector2.ONE * _walker._map_scale()
	var elapsed := float(_walker.visual_state.elapsed)
	if not _carrying and elapsed != _steam_clock:
		_steam_clock = elapsed
		queue_redraw()


func _draw() -> void:
	if not _carrying:
		_draw_steam()
	draw_set_transform(Vector2(0, 5), 0.0, Vector2(1, 0.27))
	draw_circle(Vector2.ZERO, 9.0, Color(0.12, 0.10, 0.08, 0.52), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	draw_arc(Vector2(-1, -5), 7.0, PI, TAU, 25, Color("#312d26"), 2.0, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, 0), Vector2(-12, -6), Vector2(-9, -7), Vector2(-4, -2),
	]), Color("#634d37"))
	draw_circle(Vector2.ZERO, 7.2, Color("#382d25"), true, -1.0, true)
	draw_circle(Vector2(-0.8, -1.1), 6.0, Color("#71543a"), true, -1.0, true)
	draw_arc(Vector2(-0.8, -1.1), 4.6, PI, 4.46, 12, Color("#a7865a"), 1.3, true)
	draw_line(Vector2(-4, -6), Vector2(4, -6), Color("#705139"), 2.0, true)
	draw_circle(Vector2(0, -7.5), 1.5, Color("#8b6e49"), true, -1.0, true)


func _draw_steam() -> void:
	var light := Color("#e7dfcc")
	for wisp in range(3):
		var drift := fposmod(maxf(0.0, _steam_clock) * 0.51 + float(wisp) / 3.0, 1.0)
		var strength := sin(PI * drift)
		var last := Vector2(-10.0, -6.0)
		for segment in range(1, 9):
			var rise := float(segment) / 8.0
			var curl := sin(rise * 4.1 + drift * TAU) * rise * 4.4
			var to := Vector2(-10.0 + curl + rise * rise * 5.4, -6.0 - rise * lerpf(13.0, 31.0, drift))
			draw_line(last, to, Color(light, strength * sin(PI * rise) * 0.22), 1.95 - rise * 0.86, true)
			last = to
