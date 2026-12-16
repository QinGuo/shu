extends Node

## Presentation controller for complete 《两盏茶》 (stages A-I + silent two-cup ending)
## inside the unified EngineSession Chapter 1 runtime.
## - Multi-page document reader + fullscreen TeaMemoryScene for past-scene objects
## - Procedural amber tea-fill polygons on tea.sword_terrace ending stage
## - First-cup pause (2000ms) & filled-cups hold (1500ms) before returning to Tingyu Corridor

signal inspect_finished(object_id: String)
signal reader_closed

const TeaMemoryScript := preload("res://scripts/tea_memory_scene.gd")
const TEA_MEMORY_LAYOUT_PATH := "res://assets/data/tea-memory-layout.json"
const TEA_PACING_PATH := "res://assets/data/tea-pacing.json"

var _host: Control
var _memory_view: Control
var _memory_layout: Dictionary = {}
var _pacing: Dictionary = {}

var _active_object_id: String = ""
var _active_memory_id: String = ""
var _active_pages: Array = []
var _page_index: int = 0
var _read_token: int = 0
var _read_session: int = 0

var _first_fill_msec: int = 0
var _second_fill_msec: int = 0


func setup(host: Control) -> void:
	_host = host
	var ml: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEA_MEMORY_LAYOUT_PATH))
	if ml is Dictionary:
		_memory_layout = ml
	var pc: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEA_PACING_PATH))
	if pc is Dictionary:
		_pacing = pc

	_memory_view = TeaMemoryScript.new() as Control
	_memory_view.name = "Chapter1TeaMemoryView"
	_memory_view.z_index = 40
	_memory_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_host.add_child(_memory_view)
	_memory_view.connect("action_requested", _on_memory_action)
	_memory_view.connect("close_requested", _on_memory_close)


func is_reader_open() -> bool:
	return is_instance_valid(_memory_view) and _memory_view.visible


func should_use_memory_reader(obj: Dictionary) -> bool:
	var mem_id := str(obj.get("memory_object_id", ""))
	var pages: Array = obj.get("pages", [])
	return not mem_id.is_empty() and pages.size() > 0


func open_memory_object(obj: Dictionary) -> void:
	var mem_id := str(obj.get("memory_object_id", ""))
	var pages: Array = obj.get("pages", [])
	if mem_id.is_empty() or pages.is_empty():
		return
	_active_object_id = str(obj.get("id", ""))
	_active_memory_id = mem_id
	_active_pages = pages.duplicate(true)
	_page_index = 0
	_read_session += 1
	_read_token += 1
	_present_current_page()


func close_reader() -> void:
	_read_session += 1
	_active_object_id = ""
	_active_memory_id = ""
	_active_pages.clear()
	_page_index = 0
	if is_instance_valid(_memory_view) and _memory_view.visible:
		_memory_view.call("close_view")


func note_cup_filled(step: int) -> void:
	var now := Time.get_ticks_msec()
	if step == 1:
		_first_fill_msec = now
	elif step == 2:
		_second_fill_msec = now


func can_fill_second_cup() -> bool:
	if _first_fill_msec == 0:
		return true
	var pause_ms := int(_pacing.get("first_cup_pause_ms", 2000))
	return Time.get_ticks_msec() - _first_fill_msec >= pause_ms


func can_return_after_ending() -> bool:
	if _second_fill_msec == 0:
		return true
	var hold_ms := int(_pacing.get("filled_cups_hold_ms", 1500))
	return Time.get_ticks_msec() - _second_fill_msec >= hold_ms


func attach_cup_tea_fills(surface: Control, flags: Dictionary) -> void:
	if not is_instance_valid(surface):
		return
	var first_filled := bool(flags.get("tea_cup_first_filled", false))
	var second_filled := bool(flags.get("tea_cup_second_filled", false))
	if not first_filled and not second_filled:
		return
	var overlay := Control.new()
	overlay.name = "TeaCupFillsOverlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = 5
	surface.add_child(overlay)

	var draw_fills := func() -> void:
		for child: Node in overlay.get_children():
			child.queue_free()
		var sz := surface.size
		if sz.x <= 1.0 or sz.y <= 1.0:
			return
		# Cup 1 and Cup 2 rim ellipses in normalized 1416x638 coordinates
		if first_filled:
			overlay.add_child(_make_tea_ellipse(Vector2(sz.x * 0.618, sz.y * 0.562), Vector2(sz.x * 0.036, sz.y * 0.022)))
		if second_filled:
			overlay.add_child(_make_tea_ellipse(Vector2(sz.x * 0.791, sz.y * 0.568), Vector2(sz.x * 0.036, sz.y * 0.022)))
	draw_fills.call()
	surface.resized.connect(draw_fills)


func _make_tea_ellipse(center: Vector2, radius: Vector2) -> Polygon2D:
	var poly := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 20:
		var ang := TAU * float(i) / 20.0
		pts.append(center + Vector2(cos(ang) * radius.x, sin(ang) * radius.y))
	poly.polygon = pts
	poly.color = Color(0.68, 0.49, 0.22, 0.88)
	return poly


func _present_current_page() -> void:
	if not is_instance_valid(_memory_view):
		return
	var source := {"pages": _active_pages}
	_memory_view.call("present", _active_memory_id, source, _page_index, _read_token, _read_session)


func _on_memory_action(object_id: String, action_id: String, session_id: int) -> void:
	if session_id != _read_session or object_id != _active_memory_id:
		return
	if action_id == "memory_close":
		var finished_id := _active_object_id
		close_reader()
		if not finished_id.is_empty():
			inspect_finished.emit(finished_id)
		return
	if action_id == "page:%d" % _read_token:
		if _page_index < _active_pages.size() - 1:
			_page_index += 1
			_read_token += 1
			_present_current_page()


func _on_memory_close() -> void:
	close_reader()
	reader_closed.emit()
