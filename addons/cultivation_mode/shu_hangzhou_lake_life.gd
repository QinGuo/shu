extends Node2D
## Fit a quiet waterfowl pass to the authored stretch of open water.

const Presenter := preload("res://scripts/ambient_life_presenter.gd")
const DUCK := preload("res://assets/art/hangzhou_lake_street/lake-duck.webp")

var _walker: Control
var _profile: Dictionary
var _presenter: RefCounted
var _path := Curve2D.new()
var _clock := 0.0
var _active: Dictionary = {}
var _swimmer: Texture2D


func install(walker: Control, profile: Dictionary, swimmer: Texture2D = DUCK) -> void:
	if profile.get("swim_path", []).size() < 2:
		return
	_walker = walker
	_profile = profile
	_swimmer = swimmer
	for point: Array in profile.swim_path:
		_path.add_point(Vector2(point[0], point[1]))
	var visual: Dictionary = _walker.visual_state
	if not visual.has("lake_life"):
		var presenter := Presenter.new()
		presenter.configure(profile.scheduler)
		presenter.observe({"time_profile_id": "shen", "weather_id": "cloudy", "dynamic_enabled": true}, {"birds": true})
		presenter.next_due["birds"] = float(profile.first_after)
		visual["lake_life"] = presenter
	_presenter = visual["lake_life"]
	_clock = float(visual.elapsed)
	_active = _presenter.get_active_events().get("birds", {})
	walker.add_child(self)
	walker.move_child(self, walker._shadows.get_index())
	_process(0.0)


func _process(_delta: float) -> void:
	position = _walker.logical_to_local(Vector2.ZERO)
	scale = Vector2.ONE * _walker._map_scale()
	var elapsed := float(_walker.visual_state.elapsed)
	var delta := maxf(elapsed - _clock, 0.0)
	_clock = elapsed
	if delta <= 0.0:
		return
	_presenter.advance(delta, _walker.player_position.x >= float(_profile.view_from_x))
	var active: Dictionary = _presenter.get_active_events().get("birds", {})
	if not active.is_empty() or not _active.is_empty():
		_active = active
		queue_redraw()


func _draw() -> void:
	if _active.is_empty():
		return
	var age := float(_presenter.elapsed) - float(_active.start)
	var progress := clampf(age / float(_active.duration), 0.0, 1.0)
	var facing := 1.0 if int(_active.serial) % 2 == 1 else -1.0
	var along := progress if facing > 0.0 else 1.0 - progress
	var surface := _path.sample_baked(along * _path.get_baked_length())
	var alpha := smoothstep(0.0, 0.10, progress) * (1.0 - smoothstep(0.87, 1.0, progress))
	var bob := sin(age * 3.35) * 0.55
	var width := float(_profile.swimmer_width)
	var height := width * _swimmer.get_height() / _swimmer.get_width()
	var silhouette := Rect2(-width * 0.5, -height + 0.9, width, height)

	draw_set_transform(surface + Vector2(0.0, 1.0), 0.0, Vector2(facing, -0.46))
	draw_texture_rect(_swimmer, silhouette, false, Color(0.72, 0.80, 0.74, alpha * 0.13))
	draw_set_transform(surface, 0.0, Vector2(facing, 1.0))
	var wake_end := -36.0 + sin(age * 2.2) * 3.0
	draw_polyline(PackedVector2Array([Vector2(2, 1), Vector2(-11, 2), Vector2(-23, 5), Vector2(wake_end, 5.5)]),
		Color(0.80, 0.87, 0.78, alpha * 0.29), 1.1, true)
	draw_polyline(PackedVector2Array([Vector2(-2, 0), Vector2(-13, -1), Vector2(-26, -2.7)]),
		Color(0.86, 0.90, 0.83, alpha * 0.20), 1.0, true)
	draw_set_transform(surface + Vector2(0.0, bob), sin(age * 1.65) * 0.026, Vector2(facing, 1.0))
	draw_texture_rect(_swimmer, silhouette, false, Color(0.93, 0.94, 0.90, alpha * 0.87))
	draw_set_transform(Vector2.ZERO)
