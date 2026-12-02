extends MeshInstance3D

const LIFETIME := 0.235
const GUARD_TINT := Color("#a4e4be")
const DUST_TINT := Color("#d6b98c")
const STREAK_EDGE := Color("#51362b")
const STOP_LIFETIME := 0.20

var _ink: StandardMaterial3D
var _strokes := ImmediateMesh.new()
var _camera_axes: Basis
var _contacts: Array[Dictionary] = []
var _age := 0.0
var _stop_age := STOP_LIFETIME
var _stop_edge: Vector3
var _stop_direction: Vector3
var _stop_tint: Color


func setup(camera: Camera3D, ink: StandardMaterial3D) -> void:
	_camera_axes = camera.global_transform.basis
	_ink = ink
	mesh = _strokes
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func play(contacts: Array[Dictionary]) -> void:
	_contacts = contacts
	_age = 0.0
	_draw_contacts()


func play_stop(edge: Vector3, direction: Vector3, occupied: bool) -> void:
	_stop_edge = edge
	_stop_direction = direction
	_stop_tint = Color("#e6ae78") if occupied else DUST_TINT
	_stop_age = 0.0
	_draw_contacts()


func clear() -> void:
	_contacts.clear()
	_stop_age = STOP_LIFETIME
	_strokes.clear_surfaces()


func advance(delta: float) -> void:
	if _contacts.is_empty() and _stop_age >= STOP_LIFETIME:
		return
	_age += delta
	_stop_age += delta
	if _age >= LIFETIME:
		_contacts.clear()
	_draw_contacts()


func _draw_contacts() -> void:
	_strokes.clear_surfaces()
	if _contacts.is_empty() and _stop_age >= STOP_LIFETIME:
		return
	var progress := _age / LIFETIME
	var opacity := 1.0 - smoothstep(0.48, 1.0, progress)
	_strokes.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _ink)
	for contact: Dictionary in _contacts:
		if contact.get("charge_dust", false):
			_draw_charge_dust(contact.origin, contact.direction, progress, opacity)
		if contact.get("charge_miss", false):
			continue
		var center: Vector3 = contact.origin + Vector3.UP * contact.height
		center += _camera_axes.z * 0.35 - contact.direction * 0.18
		if contact.guarded:
			_draw_guard(center, contact.direction, progress, opacity)
		if contact.damage > 0:
			_draw_sparks(center, contact, progress, opacity)
		if contact.landing != contact.origin:
			_draw_slide(contact, progress, opacity)
	if _stop_age < STOP_LIFETIME:
		_draw_stop()
	_strokes.surface_end()


func _draw_charge_dust(origin: Vector3, direction: Vector3, progress: float, opacity: float) -> void:
	var side := Vector3.UP.cross(direction)
	for index in range(7):
		var spread := float(index - 3) * 0.28
		var ray := (direction * 0.67 + side * spread).normalized()
		var start := origin + ray * (0.32 + progress * 0.58)
		start.y += 0.085 + progress * (0.20 - absf(spread) * 0.10)
		var end := start + ray * (0.21 + progress * 0.16) + Vector3.UP * 0.07
		var tint := Color("#f0d6ae" if index % 2 == 0 else "#caa982", opacity * 0.84)
		_edged_streak(start, end, 0.048 * opacity, tint)


func _draw_stop() -> void:
	var progress := _stop_age / STOP_LIFETIME
	var fade := 1.0 - smoothstep(0.30, 1.0, progress)
	var side := Vector3.UP.cross(_stop_direction)
	for index in range(5):
		var spread := float(index - 2) * 0.30
		var ray := (side * spread + Vector3.UP * (0.72 - absf(spread) * 0.50) - _stop_direction * 0.66).normalized()
		var start := _stop_edge + ray * (0.06 + progress * 0.38) + Vector3.UP * 0.12
		var end := start + ray * (0.15 + 0.08 * float(index % 2))
		_edged_streak(start, end, 0.029 * fade, Color(_stop_tint, fade))


func _draw_sparks(center: Vector3, contact: Dictionary, progress: float, opacity: float) -> void:
	var direction: Vector3 = contact.direction
	var side := Vector3.UP.cross(direction)
	var tint: Color = contact.tint
	var size_scale := 1.24 if contact.broken_gate else 1.0
	for index in range(6):
		var spread := -1.15 + index * 0.46
		var fan := (side * sin(spread) + Vector3.UP * cos(spread) + direction * 0.42).normalized()
		var reach := (0.18 + float(index % 3) * 0.052) * size_scale
		var start := center + fan * (0.035 + progress * 0.45)
		if contact.broken_gate:
			start.y -= 0.40 * progress * progress
		var end := start + fan * reach + direction * progress * 0.14
		var width := (0.029 if contact.broken_gate else 0.021) * opacity
		_edged_streak(start, end, width, Color(tint, opacity))
	var core := Color(tint.lerp(Color("#fff5d6"), 0.65), opacity * (1.0 - progress))
	_streak(center - _camera_axes.x * 0.12, center + _camera_axes.x * 0.12, 0.033 * opacity, core)
	_streak(center - _camera_axes.y * 0.08, center + _camera_axes.y * 0.16, 0.028 * opacity, core)


func _draw_guard(center: Vector3, direction: Vector3, progress: float, opacity: float) -> void:
	var radius := 0.25 + progress * 0.28
	var facing := PI if direction.dot(_camera_axes.x) > 0.0 else 0.0
	var previous := _guard_point(center, radius, facing - 1.08)
	for index in range(1, 11):
		var next := _guard_point(center, radius, facing - 1.08 + 0.216 * index)
		_edged_streak(previous, next, 0.026 * opacity, Color(GUARD_TINT, opacity))
		previous = next


func _guard_point(center: Vector3, radius: float, angle: float) -> Vector3:
	return center + radius * (_camera_axes.x * cos(angle) + _camera_axes.y * sin(angle))


func _draw_slide(contact: Dictionary, progress: float, opacity: float) -> void:
	var origin: Vector3 = contact.origin
	var landing: Vector3 = contact.landing
	var direction: Vector3 = contact.direction
	var travel := 1.0 - pow(1.0 - minf(_age / float(contact.travel_time), 1.0), 3.0)
	var heel := origin.lerp(landing, travel)
	var side := Vector3.UP.cross(direction)
	for index in range(4):
		var stagger := float(index) * 0.076
		var start := heel - direction * (0.20 + stagger) + side * (stagger - 0.12)
		start.y += 0.055 + 0.15 * progress
		var end := start - direction * (0.12 + 0.15 * progress) + Vector3.UP * (0.06 + stagger * 0.4)
		_streak(start, end, (0.034 + stagger * 0.10) * opacity, Color(DUST_TINT, 0.67 * opacity))


func _streak(start: Vector3, end: Vector3, width: float, tint: Color) -> void:
	var rim := _camera_axes.z.cross(end - start).normalized() * width
	_strokes.surface_set_color(tint)
	_strokes.surface_add_vertex(start - rim)
	_strokes.surface_add_vertex(start + rim)
	_strokes.surface_set_color(Color(tint, tint.a * 0.40))
	_strokes.surface_add_vertex(end)


func _edged_streak(start: Vector3, end: Vector3, width: float, tint: Color) -> void:
	_streak(start, end, width * 1.58, Color(STREAK_EDGE, tint.a * 0.72))
	_streak(start, end, width, tint)
