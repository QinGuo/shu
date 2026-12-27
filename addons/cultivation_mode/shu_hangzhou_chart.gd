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
	for place: Dictionary in _atlas.places:
		var marker: Button = make_marker.call(place)
		add_child(marker)
		_markers[place.id] = marker
		_visible_places[place.id] = true
	resized.connect(_resize_chart)
	_layout_markers()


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
	draw_texture_rect(_chart, rect, false)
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
