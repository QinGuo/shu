extends Control
## The base painting, routes and place anchors share one north-up projection.

const PAPER_EDGE := Color("#f5eddc")
const PIN_INK := Color("#5b624d")
const OPEN_ROAD := Color("#a84530")
const OPEN_WATER := Color("#266e8a")
const CITY_ROAD := Color("#346653")
const LABEL_GAP := 9.0
const FOCUS_RADIUS := 13.0
const MAX_ZOOM := 3.0
const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")

const CHART_LIVING_SCROLL_SHADER_CODE := """shader_type canvas_item;
uniform float u_time = 0.0;
uniform float fx_strength : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec3 col = base.rgb;
	if (fx_strength > 0.01 && base.a > 0.02) {
		float cw1 = sin((UV.x * 3.4 + UV.y * 1.8) - u_time * 0.072);
		float cw2 = cos((UV.x * 1.9 - UV.y * 2.5) - u_time * 0.048 + 1.3);
		float cloud_m = smoothstep(-0.30, 0.78, cw1 * 0.56 + cw2 * 0.44);
		col *= mix(1.0, mix(0.92, 1.04, cloud_m), fx_strength);
		float water_m = smoothstep(-0.02, 0.10, col.b - col.r * 0.88) * smoothstep(-0.03, 0.09, col.g - col.r * 0.94);
		if (water_m > 0.02) {
			float rip1 = sin(UV.x * 46.0 + u_time * 1.25 + UV.y * 22.0) * cos(UV.y * 290.0 - u_time * 0.95);
			float rip2 = sin(UV.x * 84.0 - u_time * 1.05 - UV.y * 38.0) * sin(UV.y * 420.0 + u_time * 1.15);
			float sh = smoothstep(0.62, 0.96, rip1 * 0.62 + rip2 * 0.38);
			col += vec3(0.96, 0.92, 0.72) * (sh * 0.048 * water_m * fx_strength);
		}
		float lum = dot(col, vec3(0.299, 0.587, 0.114));
		float warm_m = step(col.b * 1.32, col.r) * step(col.g * 1.06, col.r) * smoothstep(0.48, 0.82, lum);
		float flk = (sin(u_time * 4.4 + UV.x * 15.0) * 0.6 + sin(u_time * 9.8 - UV.y * 12.0) * 0.4) * 0.08 * fx_strength;
		col *= (1.0 + warm_m * flk);
	}
	COLOR = vec4(clamp(col, vec3(0.0), vec3(1.10)), base.a);
}
"""

static var _chart_living_shader: Shader = null

var _atlas: Dictionary
var _view_map: Dictionary
var _city_chart: Texture2D
var _regional_chart: Texture2D
var _chart: Texture2D
var _font: Font
var _markers: Dictionary = {}
var _visible_places: Dictionary = {}
var _selected := ""
var _route_ends: Array = []
var _zoom := 1.0
var _pan := Vector2.ZERO
var _drag_start := Vector2.ZERO
var _dragging := false
var _moved := false
var _atmo_t: float = 0.0
var _chart_canvas: _LivingChartCanvas = null
var _chart_mat: ShaderMaterial = null


func setup(atlas: Dictionary, chart: Texture2D, font: Font, make_marker: Callable) -> void:
	_atlas = atlas
	_view_map = atlas
	_city_chart = chart
	if atlas.has("regional"):
		_regional_chart = load(str(atlas.regional.image)) as Texture2D
	_chart = _city_chart
	_font = font
	clip_contents = true
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	if _chart_canvas == null:
		if _chart_living_shader == null:
			_chart_living_shader = Shader.new()
			_chart_living_shader.code = CHART_LIVING_SCROLL_SHADER_CODE
		_chart_mat = ShaderMaterial.new()
		_chart_mat.shader = _chart_living_shader
		_chart_canvas = _LivingChartCanvas.new()
		_chart_canvas.name = "LivingChartBaseCanvas"
		_chart_canvas.owner_chart = self
		_chart_canvas.material = _chart_mat
		_chart_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_chart_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(_chart_canvas)
		move_child(_chart_canvas, 0)
	for place: Dictionary in _atlas.places:
		var marker: Button = make_marker.call(place)
		add_child(marker)
		_markers[place.id] = marker
		_visible_places[place.id] = true
	resized.connect(_resize_chart)
	_layout_markers()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var lite_q := int(SettingsStore.graphics_profile().get("shadow_taps", 12)) <= 4
	if _chart_mat != null:
		_chart_mat.set_shader_parameter("fx_strength", 0.0 if lite_q else 1.0)
	if lite_q:
		return
	_atmo_t += delta
	if _chart_mat != null:
		_chart_mat.set_shader_parameter("u_time", _atmo_t)
	if is_instance_valid(_chart_canvas):
		_chart_canvas.queue_redraw()
	queue_redraw()


func show_places(ids: Dictionary) -> void:
	_visible_places = ids
	_layout_markers()


func select_place(place: Dictionary, follow: bool) -> void:
	_selected = place.id
	var texture := _regional_chart if place.get("region") == "outskirts" else _city_chart
	if texture != _chart:
		_chart = texture
		_view_map = _atlas.regional if _chart == _regional_chart else _atlas
		_zoom = 1.0
		_pan = Vector2.ZERO
	_route_ends.clear()
	if place.has("action") and _selected != _atlas.current:
		var path := [_atlas.current] + Array(place.get("via", [])) + [_selected]
		for index in range(1, path.size()):
			_route_ends.append([path[index - 1], path[index]])
	if follow and minf(size.x, size.y) > 84.0:
		var point := _point(_art_rect(), _coordinates(place))
		if not Rect2(Vector2.ZERO, size).grow(-42.0).has_point(point):
			_pan += size * 0.5 - point
			_clamp_pan()
	_layout_markers()


func zoom_step(direction: float) -> void:
	_zoom_at(size * 0.5, direction)


func reset_view() -> void:
	_zoom = 1.0
	_pan = Vector2.ZERO
	_layout_markers()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_zoom_at(event.position, 1.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1.0)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_drag_start = event.position
				_dragging = true
				_moved = false
			else:
				if _dragging and not _moved:
					_pick_pin(event.position)
				_dragging = false
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		if _moved or event.position.distance_to(_drag_start) > 4.0:
			_moved = true
			_pan += event.relative
			_clamp_pan()
			_layout_markers()
		accept_event()


func _pick_pin(at: Vector2) -> void:
	var rect := _art_rect()
	var best := FOCUS_RADIUS
	var chosen := ""
	for place: Dictionary in _atlas.places:
		var coords := _coordinates(place)
		if not coords.is_empty():
			var distance := at.distance_to(_point(rect, coords))
			if distance < best:
				best = distance
				chosen = place.id
	if not chosen.is_empty():
		var marker: Button = _markers[chosen]
		marker.pressed.emit()


func _zoom_at(anchor: Vector2, direction: float) -> void:
	var previous := _zoom
	_zoom = clampf(_zoom * pow(1.4, direction), 1.0, MAX_ZOOM)
	var center := size * 0.5
	_pan = anchor - center - (anchor - center - _pan) * _zoom / previous
	_clamp_pan()
	_layout_markers()


func _resize_chart() -> void:
	_clamp_pan()
	_layout_markers()


func _clamp_pan() -> void:
	var room := ((_art_extent() - size) * 0.5).max(Vector2.ZERO)
	_pan = _pan.clamp(-room, room)


func _art_extent() -> Vector2:
	var texture_size := _chart.get_size()
	return texture_size * minf(size.x / texture_size.x, size.y / texture_size.y) * _zoom


func _art_rect() -> Rect2:
	var extent := _art_extent()
	return Rect2((size - extent) * 0.5 + _pan, extent)


func _logical_chart_size() -> Vector2:
	var sz: Array = _view_map.get("size", [])
	if sz.size() >= 2:
		return Vector2(float(sz[0]), float(sz[1]))
	return _chart.get_size()


func _point(rect: Rect2, coords: Array) -> Vector2:
	return rect.position + Vector2(coords[0], coords[1]) * rect.size / _logical_chart_size()


func _coordinates(place: Dictionary) -> Array:
	if _chart == _regional_chart:
		return _view_map.points.get(place.id, [])
	return place.get("point", []) if _visible_places.has(place.id) else []


func _layout_markers() -> void:
	if minf(size.x, size.y) < 16.0:
		return
	var rect := _art_rect()
	var safe := rect.intersection(Rect2(Vector2.ZERO, size)).grow(-5.0)
	var occupied: Array[Rect2] = []
	var pin_positions: Dictionary = {}
	var ordered: Array[Dictionary] = []
	for place: Dictionary in _atlas.places:
		var marker: Button = _markers[place.id]
		marker.visible = false
		var coords := _coordinates(place)
		if not coords.is_empty():
			var point := _point(rect, coords)
			if safe.has_point(point):
				pin_positions[place.id] = point
				ordered.append(place)
	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var priority_a := _label_priority(a)
		var priority_b := _label_priority(b)
		return str(a.id) < str(b.id) if priority_a == priority_b else priority_a > priority_b)
	for place: Dictionary in ordered:
		if _zoom < 1.25 and ordered.size() > int(_atlas.get("overview_limit", 22)) and _label_priority(place) == 0:
			continue
		var marker: Button = _markers[place.id]
		marker.reset_size()
		var point: Vector2 = pin_positions[place.id]
		var margin := marker.size * 0.5 + Vector2.ONE * LABEL_GAP
		var preferred := Vector2(0, -1)
		if place.has("label_side"):
			var side: Array = place.label_side
			preferred = Vector2(side[0], side[1])
		var directions := [preferred, Vector2.UP, Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN,
			Vector2(1, -1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]
		for direction: Vector2 in directions:
			var label_rect := Rect2(point + direction * margin - marker.size * 0.5, marker.size)
			if not safe.encloses(label_rect):
				continue
			var padded := label_rect.grow(4.0)
			if occupied.any(func(other: Rect2) -> bool: return padded.intersects(other)):
				continue
			if pin_positions.values().any(func(pin: Vector2) -> bool: return padded.has_point(pin)):
				continue
			marker.position = label_rect.position
			marker.visible = true
			marker.modulate = Color("#efca98") if place.id == _selected else Color.WHITE
			occupied.append(label_rect)
			break
	queue_redraw()


func _label_priority(place: Dictionary) -> int:
	if place.id == _selected:
		return 3
	if place.has("action"):
		return 2
	return 1 if place.get("overview", false) else 0


func _draw() -> void:
	if _chart == null or minf(size.x, size.y) < 16.0:
		return
	var rect := _art_rect()
	if is_instance_valid(_chart_canvas):
		_chart_canvas.queue_redraw()
	else:
		draw_texture_rect(_chart, rect, false)
	if int(SettingsStore.graphics_profile().get("shadow_taps", 12)) > 4:
		var par := _pan * 0.18
		for mi in 3:
			var mx := fposmod(float(mi) * 0.36 + _atmo_t * (0.012 + float(mi) * 0.004), 1.32) - 0.16
			var my := 0.22 + float(mi) * 0.22 + sin(_atmo_t * 0.42 + float(mi) * 1.9) * 0.025
			var mpt := rect.position + Vector2(mx * rect.size.x, my * rect.size.y) + par * 0.85
			draw_set_transform(mpt, 0.0, Vector2(3.6, 0.42))
			draw_circle(Vector2.ZERO, minf(size.x, size.y) * 0.075, Color(0.95, 0.94, 0.90, 0.10))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var b_col := Color(0.18, 0.22, 0.24, 0.44)
		for bi in 3:
			var bx := fposmod(float(bi) * 290.0 + _atmo_t * (22.0 + float(bi) * 6.5) + par.x * 1.2, size.x + 120.0) - 60.0
			var by := size.y * (0.16 + float(bi) * 0.14) + sin(_atmo_t * 0.72 + float(bi) * 2.1) * 9.0 + par.y * 0.6
			var flap := sin(_atmo_t * 4.8 + float(bi) * 1.9) * 3.8
			var c := Vector2(bx, by)
			draw_line(c + Vector2(-5.5, -flap), c, b_col, 1.4, true)
			draw_line(c, c + Vector2(5.5, -flap), b_col, 1.4, true)
	_draw_routes(rect)
	for place: Dictionary in _atlas.places:
		var coords := _coordinates(place)
		if coords.is_empty():
			continue
		var point := _point(rect, coords)
		var active: bool = place.id == _selected
		var radius := 6.0 if active else (4.4 if place.has("action") else 3.0)
		var marker: Button = _markers[place.id]
		if marker.visible:
			draw_line(point, marker.position + marker.size * 0.5, Color("#8d826b"), 1.25, true)
		if _atlas.get("mark_current", false) and place.id == _atlas.current:
			draw_arc(point, radius + 3.4, 0, TAU, 24, CITY_ROAD, 2.0, true)
		draw_circle(point, radius + 1.6, PAPER_EDGE, true, -1.0, true)
		draw_circle(point, radius, OPEN_ROAD if (active or place.has("action")) else PIN_INK, true, -1.0, true)
	for landmark: Dictionary in _view_map.geography:
		var point := _point(rect, landmark.position)
		var font_size := int(landmark.get("font_size", 18))
		var width := _font.get_string_size(landmark.name, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var at := point - Vector2(width * 0.5, 0)
		draw_string_outline(_font, at, landmark.name, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 4, PAPER_EDGE)
		draw_string(_font, at, landmark.name, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, PIN_INK)


func _draw_routes(rect: Rect2) -> void:
	for route: Dictionary in _view_map.routes:
		var emphasized := _route_ends.has(route.ends) or _route_ends.has([route.ends[1], route.ends[0]])
		if not emphasized and not (_visible_places.has(route.ends[0]) and _visible_places.has(route.ends[1])):
			continue
		var points := PackedVector2Array()
		for point: Array in route.points:
			points.append(_point(rect, point))
		if route.type in ["boat_travel", "regional_travel"]:
			var opacity := 1.0 if emphasized else 0.33
			var ink := OPEN_WATER if route.type == "boat_travel" else OPEN_ROAD
			for index in range(1, points.size()):
				draw_dashed_line(points[index - 1], points[index], Color(ink, opacity),
					3.25 if emphasized else 1.75, 7.0, true, true)
		elif route.type in ["landmark", "city_walk"]:
			var road := CITY_ROAD if route.type == "city_walk" else OPEN_ROAD
			var opacity := 1.0 if emphasized else 0.33
			draw_polyline(points, Color(PAPER_EDGE, opacity), 6.5 if emphasized else 3.5, true)
			draw_polyline(points, Color(road, opacity), 3.5 if emphasized else 1.75, true)
		else:
			for index in range(1, points.size()):
				draw_dashed_line(points[index - 1], points[index], Color(PIN_INK, 0.53), 1.5, 5.0, true, true)


class _LivingChartCanvas extends Control:
	var owner_chart: Control = null

	func _draw() -> void:
		if owner_chart == null or not is_instance_valid(owner_chart):
			return
		var tex: Texture2D = owner_chart.get("_chart") as Texture2D
		if tex == null or minf(size.x, size.y) < 16.0:
			return
		var rect: Rect2 = owner_chart.call("_art_rect") as Rect2
		draw_texture_rect(tex, rect, false)
