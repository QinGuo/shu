extends Node2D
## Reads the host's calendar and opera weather. Elapsed is the walker's visual clock.
const PAINT_SHADER = preload("res://addons/cultivation_mode/chengdu_first_street_seam.gdshader")
const SOUTH_MASK = preload("res://assets/masks/chengdu_first_street_atmosphere/south.png")
const NORTH_MASK = preload("res://assets/masks/chengdu_first_street_atmosphere/north.png")
const MASK_SOURCE = "res://assets/masks/chengdu_first_street_atmosphere/source.json"
const PALETTE := {
	"卯时": Color(0.94, 0.96, 0.97),
	"辰时": Color(1.00, 0.99, 0.97),
	"巳时": Color(1.00, 1.00, 0.99),
	"午时": Color.WHITE,
	"申时": Color(0.93, 0.87, 0.78),
	"酉时": Color(0.63, 0.71, 0.84),
}
const PETALS := [
	[Vector2(225, 169), 7.1, 0.9], [Vector2(305, 217), 9.3, 4.0],
	[Vector2(976, 654), 8.1, 5.0], [Vector2(1044, 623), 11.2, 8.6],
	[Vector2(639, 929), 9.4, 1.0], [Vector2(531, 964), 7.6, 5.1],
	[Vector2(365, 1372), 10.5, 5.3], [Vector2(138, 1618), 8.5, 6.2],
	[Vector2(1265, 1734), 9.0, 2.1],
]
var _state: Dictionary
var _target_grade := Color.WHITE
var _target_light := 0.0
var _target_rain := 0.0
var _event_light := 0.0
var _south: ShaderMaterial
var _north: ShaderMaterial
var _join: ShaderMaterial
var _grade := Color.WHITE
var _light := 0.0
var _rain := 0.0
var _elapsed := -1.0
var _view := Rect2()
var _painted_tint := Color.TRANSPARENT
var _painted_rain := -1.0
var _painted_light := -1.0


func _material(mask: Texture2D, north_plate: bool) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = PAINT_SHADER
	material.set_shader_parameter("detail_mask", mask)
	material.set_shader_parameter("north_plate", north_plate)
	return material


func setup(walker: Control, north_material: ShaderMaterial, join_material: ShaderMaterial) -> void:
	_state = walker.visual_state
	_south = _material(SOUTH_MASK, false)
	_north = north_material
	_north.set_shader_parameter("detail_mask", NORTH_MASK)
	_north.set_shader_parameter("north_plate", true)
	_join = join_material
	walker._paint.material = _south
	for piece: Polygon2D in walker._foreground.get_children():
		piece.material = _south
	var snapshot: Dictionary = walker.session.snapshot()
	var slots: Array = walker.session.pack.rules.clock.slots
	set_host_environment(str(slots[int(snapshot.slot)]), snapshot.flags)
	_grade = _state.get("street_grade", _target_grade)
	_light = _state.get("street_light", _target_light)
	_rain = _state.get("street_rain", _target_rain)


func set_host_environment(slot: String, flags: Dictionary) -> void:
	_target_grade = PALETTE.get(slot, Color.WHITE)
	_target_light = 1.0 if slot == "酉时" else (0.14 if slot == "申时" else 0.0)
	# 0.9.17's outdoor rain follows the opera preparation and clearing beats.
	_target_rain = float(flags.get("opera_prepared", false) and not flags.get("opera_returned", false))
	_event_light = float(not flags.get("opera_returned", false)
		and (flags.get("opera_bridge", false) or flags.get("opera_split", false)))


func advance(delta: float) -> void:
	var blend := 1.0 - exp(-3.8 * maxf(delta, 0.0))
	_grade = _target_grade if _grade.is_equal_approx(_target_grade) else _grade.lerp(_target_grade, blend)
	_light = _target_light if absf(_light - _target_light) < 0.001 else lerpf(_light, _target_light, blend)
	_rain = _target_rain if absf(_rain - _target_rain) < 0.001 else lerpf(_rain, _target_rain, blend)
	_state.street_grade = _grade
	_state.street_light = _light
	_state.street_rain = _rain


func paper_tint() -> Color:
	return _grade * Color.WHITE.lerp(Color(0.82, 0.88, 0.94), _rain)


func actor_tint() -> Color:
	return paper_tint().lerp(Color.WHITE, 0.34)


func present(walker: Control) -> void:
	var world_tint := paper_tint()
	var elapsed := float(_state.elapsed)
	var view := Rect2(walker.camera_top_left, walker.view_size)
	position = walker._map_offset()
	scale = Vector2.ONE * walker._map_scale()
	var weather_changed := _painted_tint != world_tint or _painted_rain != _rain
	if weather_changed:
		_painted_tint = world_tint
		_painted_rain = _rain
		for material: ShaderMaterial in [_south, _north]:
			material.set_shader_parameter("world_tint", world_tint)
			material.set_shader_parameter("rain", _rain)
		_join.set_shader_parameter("world_tint", world_tint)
	if _elapsed != elapsed:
		# The original walker already updates the south plate's elapsed value.
		_north.set_shader_parameter("elapsed", elapsed)
	if _painted_light != _light or (_light > 0.0 and _elapsed != elapsed):
		_painted_light = _light
		var flame := 0.97 + 0.03 * sin(elapsed * 3.1 + sin(elapsed * 1.4))
		_south.set_shader_parameter("lamps", Vector2(_light * 0.90, _light * (1.0 + 0.12 * _event_light) * flame))
		_north.set_shader_parameter("lamps", Vector2(_light * 0.90, _light * flame))
	if _elapsed != elapsed or _view != view or weather_changed:
		_elapsed = elapsed
		_view = view
		queue_redraw()



func _draw() -> void:
	var ink := paper_tint()
	for entry: Array in PETALS:
		var phase := fposmod(_elapsed + float(entry[2]), float(entry[1]))
		if phase >= 3.1:
			continue
		var origin: Vector2 = entry[0]
		var p := origin + Vector2(phase * 13.0 + sin(phase * 3.8) * 5.0, phase * 14.0)
		if not _view.grow(5.0).has_point(p):
			continue
		var opacity := smoothstep(0.05, 0.45, phase) * (1.0 - smoothstep(2.25, 3.1, phase))
		var petal := Color(0.98, 0.69, 0.64) * ink
		petal.a = opacity * (0.79 - 0.46 * _rain)
		var riffle := Transform2D(phase * 1.4, Vector2(1.0, 0.56 + 0.40 * absf(sin(phase * 3.3))), 0.0, p)
		draw_set_transform_matrix(riffle)
		draw_colored_polygon(PackedVector2Array([Vector2(-3.0, 0), Vector2(-0.8, -1.9),
			Vector2(2.0, -1.1), Vector2(3.0, 0.5), Vector2(1.15, 1.6)]), petal)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if _rain < 0.02:
		return
	var drops := PackedVector2Array()
	var cell := Vector2(91, 96)
	var first := Vector2i((_view.position / cell).floor()) - Vector2i.ONE
	var last := Vector2i((_view.end / cell).ceil())
	for x: int in range(first.x, last.x):
		for y: int in range(first.y, last.y):
			var seed := x * 39.1 + y * 24.3
			var phase := fposmod(_elapsed * 126.0 + seed * 7.13, cell.y)
			var p := Vector2(x, y) * cell + Vector2(fposmod(seed * 29.4, cell.x) - phase * 0.16, phase)
			drops.append(p)
			drops.append(p + Vector2(-3.0, 12.0))
	draw_multiline(drops, Color(0.78, 0.86, 0.89, 0.25 * _rain), 1.15, true)
