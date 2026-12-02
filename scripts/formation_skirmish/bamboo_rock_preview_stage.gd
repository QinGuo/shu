extends "res://scripts/formation_skirmish/bamboo_footpath_stage.gd"

var _rock_passes: Array[Dictionary] = []
var _rock_preview_available := false


func _ready() -> void:
	super._ready()
	# This edition switches previews through the deployment view.
	tile_pressed.disconnect(_inspect_rock)


func select_rock(cell: Vector2i) -> bool:
	if not _deploying or _arrival_active or cell not in _blocking_rocks:
		return false
	_inspected_rock = NO_CELL if _inspected_rock == cell else cell
	return true


func refresh_rock_preview(available: bool) -> void:
	_rock_preview_available = available
	if not available:
		_inspected_rock = NO_CELL
	_rock_passes.clear()
	if _inspected_rock != NO_CELL:
		_rock_passes = (_battle as Trial).forecast_rock_passes(_inspected_rock)
	_strike_layer.queue_redraw()


func present(battle: Rules, deploying: bool, selected: int, events: Array[Dictionary] = []) -> void:
	var rock := _inspected_rock if deploying else NO_CELL
	super.present(battle, deploying, selected, events)
	_inspected_rock = rock
	if not deploying:
		refresh_rock_preview(false)


func show_basket_approach(rows: Array[Dictionary]) -> void:
	if _inspected_rock == NO_CELL:
		super.show_basket_approach(rows)
	else:
		_basket_approach.clear()
		_strike_layer.queue_redraw()


func _draw_strikes(canvas: Control) -> void:
	super._draw_strikes(canvas)
	if not _deploying or _arrival_active or not _rock_preview_available or _drag_index >= 0:
		return
	if _inspected_rock == NO_CELL:
		_draw_rock_line(canvas, "点山石看绕行", 34.0, OBSTACLE_INK)
		return
	if _rock_passes.is_empty():
		_draw_rock_line(canvas, "预演 · 本阵无人绕此石", 34.0, OBSTACLE_INK)
	for index in _rock_passes.size():
		var crossing := _rock_passes[index]
		var step: Dictionary = crossing.action
		var unit: Dictionary = _battle.units[step.index]
		var ally: bool = unit.team == 0
		var ink := FORM_LIGHT if ally else RAM_APPROACH_INK
		_draw_forecast_arrow(canvas, step.from, step.to, ink, true, 4.0)
		_draw_deployment_cell(canvas, step.to, ink, 0.12)
		var caption := "预演 · 第 %d 拍 · %s绕石" % [crossing.beat, unit.short_name]
		_draw_rock_line(canvas, caption, 34.0 + index * 32.0, ink)


func _draw_rock_line(canvas: Control, caption: String, baseline: float, ink: Color) -> void:
	var width := get_theme_default_font().get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	_draw_field_caption(canvas, Vector2(canvas.size.x - width - 24.0, baseline), caption, ink)
