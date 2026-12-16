extends Node2D
## Follow the painted pool using the same presentation clock as its ripples.

const Presenter := preload("res://scripts/ambient_life_presenter.gd")
const CARP := preload("res://assets/art/hangzhou_huagang/carp.webp")

var _walker: Control
var _presenter: RefCounted
var _path := Curve2D.new()
var _clock := 0.0
var _active: Dictionary


func install(walker: Control, profile: Dictionary) -> void:
	_walker = walker
	for knot: Array in profile.path:
		var tangent := Vector2(knot[2], knot[3])
		_path.add_point(Vector2(knot[0], knot[1]), -tangent, tangent)
	var visual: Dictionary = walker.visual_state
	if not visual.has("pond_fish"):
		var presenter := Presenter.new()
		presenter.configure(profile.scheduler)
		presenter.observe({"time_profile_id": "shen", "weather_id": "sunny", "dynamic_enabled": true},
			{"fish": _path.get_baked_length() > 0.0})
		presenter.next_due["fish"] = float(profile.first_after)
		visual["pond_fish"] = presenter
	_presenter = visual["pond_fish"]
	_active = _presenter.get_active_events().get("fish", {})
	_clock = float(visual.elapsed)
	walker.add_child(self)
	walker.move_child(self, walker._shadows.get_index())
	_process(0.0)


func _process(_delta: float) -> void:
	position = _walker.logical_to_local(Vector2.ZERO)
	scale = Vector2.ONE * _walker._map_scale()
	var elapsed := float(_walker.visual_state.elapsed)
	var step := maxf(elapsed - _clock, 0.0)
	_clock = elapsed
	if step <= 0.0:
		return
	_presenter.advance(step)
	var active: Dictionary = _presenter.get_active_events().get("fish", {})
	if not active.is_empty() or not _active.is_empty():
		_active = active
		queue_redraw()


func _draw() -> void:
	if _active.is_empty():
		return
	var age := float(_presenter.elapsed) - float(_active.start)
	var length := _path.get_baked_length()
	var elapsed_fraction := age / float(_active.duration)
	var forward := int(_active.serial) % 2 == 1
	for index in int(_active.count):
		var progress := clampf((elapsed_fraction - 0.035 * index) / 0.88, 0.0, 1.0)
		var visibility := smoothstep(0.0, 0.11, progress) * (1.0 - smoothstep(0.83, 1.0, progress))
		if visibility <= 0.0:
			continue
		var sample := length * (progress if forward else 1.0 - progress)
		var center := _path.sample_baked(sample, true)
		var heading := _path.sample_baked(minf(sample + 4.0, length), true) - _path.sample_baked(maxf(sample - 4.0, 0.0), true)
		var angle := (heading if forward else -heading).angle()
		var pulse := age * 7.0 + 1.9 * index
		center += Vector2(0.0, (index - 1) * 15.0 + sin(pulse * 0.35) * 4.0).rotated(angle)
		var reach := 48.0 - 6.5 * index
		var tint := Color(0.96 - index * 0.10, 0.92 - index * 0.07, 0.79, visibility * (0.79 - 0.08 * index))
		draw_set_transform(center, angle + sin(pulse) * 0.045)
		_draw_carp(reach, pulse, tint)
		draw_set_transform(Vector2.ZERO)
		if index == 0:
			_draw_ripple(center, visibility, age)


func _draw_carp(width: float, pulse: float, tint: Color) -> void:
	var half_height := width * CARP.get_height() / CARP.get_width() * 0.5
	for strip in range(6):
		var left := float(strip) / 6.0
		var right := float(strip + 1) / 6.0
		var a := Vector2((left - 0.50) * width, sin(pulse - left * 4.0) * pow(1.0 - left, 2.8) * 4.0)
		var b := Vector2((right - 0.50) * width, sin(pulse - right * 4.0) * pow(1.0 - right, 2.8) * 4.0)
		var edge := Vector2(0.0, half_height)
		draw_polygon(PackedVector2Array([a - edge, b - edge, b + edge, a + edge]), PackedColorArray([tint]),
			PackedVector2Array([Vector2(left, 0), Vector2(right, 0), Vector2(right, 1), Vector2(left, 1)]), CARP)


func _draw_ripple(center: Vector2, visibility: float, age: float) -> void:
	var expansion := fposmod(age, 2.4) / 2.4
	var points := PackedVector2Array()
	for step in range(21):
		var angle := TAU * step / 20.0
		points.append(center + Vector2(cos(angle), sin(angle) * 0.36) * (14.0 + 29.0 * expansion))
	draw_polyline(points, Color(0.92, 0.94, 0.83, visibility * (1.0 - expansion) * 0.22), 1.2, true)
