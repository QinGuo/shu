extends Node2D
## The book stall's scrap paper and brush sit just off the interaction point.

var _walker: Control
var _point: Vector2

func setup(walker: Control) -> void:
	_walker = walker
	var anchor: Array = walker.definition.interactions.city_ink_stand.position
	_point = Vector2(anchor[0], anchor[1]) + Vector2(-13, -22)
	walker.add_child(self)
	walker.move_child(self, walker._actors.get_index())
	_process(0.0)

func _process(_delta: float) -> void:
	position = _walker.logical_to_local(_point)
	scale = Vector2.ONE * _walker._map_scale()

func _draw() -> void:
	draw_line(Vector2(-22, 6), Vector2(18, 6), Color(0.22, 0.17, 0.11, 0.25), 5.0, true)
	var wood := Color("#6b513a")
	draw_line(Vector2(-18, -15), Vector2(-16, 6), wood, 3.0, true)
	draw_line(Vector2(16, -15), Vector2(15, 5), wood, 3.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(-26, -15), Vector2(-18, -26), Vector2(16, -25), Vector2(24, -15)]), Color("#8c6b4b"))
	draw_colored_polygon(PackedVector2Array([Vector2(-17, -16), Vector2(-12, -24), Vector2(10, -24), Vector2(13, -16)]), Color("#e5d5af"))
	draw_polyline(PackedVector2Array([Vector2(-9, -18), Vector2(-4, -21), Vector2(1, -21), Vector2(7, -23)]), Color("#575848"), 1.4, true)
	draw_line(Vector2(15, -20), Vector2(21, -18), wood, 1.7, true)
