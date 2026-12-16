extends Node2D
## One distant boat follows the painted lake without using the gameplay clock.

const SAMPAN := preload("res://assets/art/hangzhou_sudi/sampan.webp")

var _walker: Control
var _path := Curve2D.new()
var _profile: Dictionary
var _elapsed := -1.0


func install(walker: Control, profile: Dictionary) -> void:
	_walker = walker
	_profile = profile
	for point: Array in profile.path:
		_path.add_point(Vector2(point[0], point[1]))
	walker.add_child(self)
	walker.move_child(self, walker._shadows.get_index())
	_process(0.0)


func _process(_delta: float) -> void:
	position = _walker.logical_to_local(Vector2.ZERO)
	scale = Vector2.ONE * _walker._map_scale()
	var elapsed := float(_walker.visual_state.elapsed)
	if not is_equal_approx(elapsed, _elapsed):
		_elapsed = elapsed
		queue_redraw()


func _draw() -> void:
	var age := _elapsed - float(_profile.first_after)
	if age < 0.0:
		return
	var duration := float(_profile.duration)
	var cycle := duration + float(_profile.interval)
	var progress := fposmod(age, cycle) / duration
	if progress >= 1.0:
		return
	var facing := 1.0 if int(age / cycle) % 2 == 0 else -1.0
	var along := progress if facing > 0.0 else 1.0 - progress
	var waterline := _path.sample_baked(along * _path.get_baked_length())
	var opacity := smoothstep(0.0, 0.08, progress) * (1.0 - smoothstep(0.90, 1.0, progress))
	var width := float(_profile.width)
	var height := width * SAMPAN.get_height() / SAMPAN.get_width()
	var hull := Rect2(-width * 0.5, -height + 1.5, width, height)
	var swell := sin(_elapsed * 2.45)

	draw_set_transform(waterline + Vector2(0, 2.0), 0.0, Vector2(facing, -0.34))
	draw_texture_rect(SAMPAN, hull, false, Color(0.69, 0.79, 0.79, opacity * 0.15))
	draw_set_transform(waterline, 0.0, Vector2(facing, 1.0))
	var left := -width * 0.43
	draw_polyline(PackedVector2Array([Vector2(left, 1), Vector2(left - 18, 3), Vector2(left - 42, 5 + swell)]),
		Color(0.85, 0.89, 0.85, opacity * 0.32), 1.0, true)
	draw_polyline(PackedVector2Array([Vector2(left, -1), Vector2(left - 15, -3), Vector2(left - 32, -4)]),
		Color(0.85, 0.89, 0.85, opacity * 0.21), 1.0, true)
	draw_set_transform(waterline + Vector2(0, swell * 0.55), swell * 0.012, Vector2(facing, 1.0))
	draw_texture_rect(SAMPAN, hull, false, Color(0.91, 0.94, 0.93, opacity * 0.89))
	draw_set_transform(Vector2.ZERO)
