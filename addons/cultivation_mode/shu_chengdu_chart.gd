extends Control
## Painted overview. The adjacent destination list provides the interactive controls.

const NORTH := preload("res://assets/art/chengdu_first_street_20261114/north.png")
const SOUTH := preload("res://assets/art/chengdu_southgate_walk_20261114/background.png")
const Travel := preload("res://addons/cultivation_mode/shu_chengdu_travel.gd")
const WORLD := Vector2(1536, 1824)
const PLATE_LOGICAL := Vector2(1536.0, 1024.0)
const FIRST_STREET_ORIGIN := 800.0
var destinations: Dictionary
var player: Vector2
var _highlighted := ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(174, 240)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resized.connect(queue_redraw)


func highlight(id: String) -> void:
	_highlighted = id
	queue_redraw()


func _draw() -> void:
	var factor := minf((size.x - 12.0) / WORLD.x, (size.y - 12.0) / WORLD.y)
	if factor <= 0.0:
		return
	var inset := (size - WORLD * factor) / 2.0
	var field := Rect2(inset, WORLD * factor)
	draw_rect(field, Color("#f2e7d0"))
	var north_src_h := NORTH.get_height() * (FIRST_STREET_ORIGIN / PLATE_LOGICAL.y)
	draw_texture_rect_region(NORTH, Rect2(inset, Vector2(PLATE_LOGICAL.x, FIRST_STREET_ORIGIN) * factor), Rect2(0.0, 0.0, NORTH.get_width(), north_src_h), Color(1, 1, 1, 0.80))
	draw_texture_rect_region(SOUTH, Rect2(inset + Vector2(0, FIRST_STREET_ORIGIN) * factor, PLATE_LOGICAL * factor), Rect2(Vector2.ZERO, SOUTH.get_size()), Color(1, 1, 1, 0.80))
	draw_rect(field, Color("#85775d"), false, 1.0)
	for stop: Dictionary in destinations.values():
		if stop.id in ["bench", "herb"] and not stop.visited:
			continue
		var pin := inset + Travel.point(stop.point) * factor
		if stop.id == _highlighted:
			draw_circle(pin, 9.0, Color("#fff6dc"), true, -1.0, true)
			draw_circle(pin, 8.0, Color("#456957"), false, 2.0, true)
		draw_circle(pin, 5.0, Color("#f5edda"), true, -1.0, true)
		draw_circle(pin, 3.4, Color("#456957") if stop.visited else Color("#94866c"), true, -1.0, true)
	var here := inset + player * factor
	draw_circle(here, 8.0, Color("#fff6dc"), true, -1.0, true)
	draw_circle(here, 5.5, Color("#8c422f"), true, -1.0, true)
