extends BoxContainer
## City geography and route suggestions. Walking stays with Chengdu's registered gateways.

const DATA := "res://assets/data/chengdu-city-atlas.json"
const PAINTING := preload("res://assets/art/chengdu_districts/city-atlas.webp")
const PaintedChart := preload("res://addons/cultivation_mode/shu_hangzhou_chart.gd")
const Districts := preload("res://addons/cultivation_mode/shu_chengdu_districts.gd")

var _chart: PaintedChart
var _places: Dictionary
var _data: Dictionary
var _current := ""
var _selected := ""
var _make_button: Callable
var _walk: Callable
var _name: Label
var _status: Label
var _detail: Label
var _route: Label
var _depart: Button
var _directory: VBoxContainer
var _filters: OptionButton


func setup(current: String, chosen: String, font: Font, make_button: Callable, walk: Callable) -> void:
	_current = current
	_make_button = make_button
	_walk = walk
	_data = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	for place: Dictionary in _data.places:
		_places[place.id] = place
	_data.current = current
	_data.mark_current = true
	_data.overview_limit = 20
	_data.geography = _data.geometry.banks
	_data.routes = []
	for edge: Dictionary in Districts.layout().connections:
		var from: String = edge.from
		var to: String = edge.to
		var bends: Array = _data.route_bends.get(from + "|" + to, [])
		if bends.is_empty():
			bends = _data.route_bends.get(to + "|" + from, []).duplicate()
			bends.reverse()
		_data.routes.append({"ends": [from, to], "type": "city_walk",
			"points": [_places[from].point] + bends + [_places[to].point]})
	add_theme_constant_override("separation", 14)
	var map_column := VBoxContainer.new()
	map_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(map_column)
	_chart = PaintedChart.new()
	_chart.name = "ChengduGeographicChart"
	_chart.custom_minimum_size.y = 420
	map_column.add_child(_chart)
	_chart.setup(_data, PAINTING, font, _make_atlas_marker)
	var zoom := HFlowContainer.new()
	map_column.add_child(zoom)
	zoom.add_child(_make_button.call("全图", "ChengduAtlasReset", _chart.reset_view))
	zoom.add_child(_make_button.call("缩小", "ChengduAtlasZoomOut", _chart.zoom_step.bind(-1.0)))
	zoom.add_child(_make_button.call("放大", "ChengduAtlasZoomIn", _chart.zoom_step.bind(1.0)))
	map_column.add_child(_label("青圈是当前位置 · 实线是可走街路", 15, Color("#62634c")))
	var sidebar := VBoxContainer.new()
	sidebar.custom_minimum_size.x = 241
	add_child(sidebar)
	_name = _label("", 22, Color("#3c5650"))
	_status = _label("", 15, Color("#7c573b"))
	_detail = _label("", 16, Color("#514a3c"))
	_route = _label("", 15, Color("#486b59"))
	for label: Label in [_name, _status, _detail, _route]:
		sidebar.add_child(label)
	_depart = _make_button.call("", "ChengduAtlasDepart", _walk_selected)
	sidebar.add_child(_depart)
	sidebar.add_child(HSeparator.new())
	_filters = OptionButton.new()
	_filters.name = "ChengduAtlasFilter"
	_filters.accessibility_name = "筛选成都地点"
	_filters.custom_minimum_size.y = 34
	for caption: String in ["全部去处", "可游览", "街市与学舍", "水岸与桥埠", "历史地标"]:
		_filters.add_item(caption)
	sidebar.add_child(_filters)
	_filters.item_selected.connect(_filter)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 126
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	sidebar.add_child(scroll)
	_directory = VBoxContainer.new()
	_directory.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_directory)
	_filter(0)
	_select_place(chosen if _places.has(chosen) else current, false)


func _label(value: String, size_px: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", color)
	return label


func _make_atlas_marker(place: Dictionary) -> Button:
	var button: Button = _make_button.call(place.name, "ChengduAtlasPin_" + place.id, _select_place.bind(place.id))
	button.custom_minimum_size.y = 28
	button.add_theme_font_size_override("font_size", 14)
	button.tooltip_text = place.status
	return button


func _filter(index: int) -> void:
	for child: Node in _directory.get_children():
		_directory.remove_child(child)
		child.queue_free()
	var ids := {}
	for place: Dictionary in _data.places:
		var included: bool = index == 0 or (index == 1 and place.has("action"))
		if index >= 2:
			included = place.group == ["street", "water", "history"][index - 2]
		if included:
			ids[place.id] = true
			var control: Button = _make_button.call(place.name, "ChengduAtlasList_" + place.id, _select_place.bind(place.id))
			control.custom_minimum_size.y = 32
			_directory.add_child(control)
	ids[_current] = true
	_chart.show_places(ids)


func _select_place(id: String, follow := true) -> void:
	_selected = id
	var place: Dictionary = _places[id]
	var path := Districts.path_between(_current, place.get("scene", ""))
	var marker := place.duplicate()
	if path.size() > 2:
		marker.via = path.slice(1, -1)
	_chart.select_place(marker, follow)
	_name.text = place.name
	_status.text = ("可游览" if place.has("action") else "地标") + " · " + str(place.status)
	_detail.text = place.description
	var names := PackedStringArray()
	for step: String in path:
		names.append(_places[step].name)
	_route.text = "你在这里。" if path.size() == 1 else " → ".join(names)
	_route.visible = not _route.text.is_empty()
	_depart.visible = path.size() > 1
	if _depart.visible:
		_depart.text = "走到 · " + names[1]


func _walk_selected() -> void:
	var path := Districts.path_between(_current, _places[_selected].get("scene", ""))
	if path.size() < 2:
		return
	for gate: Dictionary in Districts.gates_for(_current):
		if gate.target == path[1]:
			_walk.call(gate.id, _selected)
			return
