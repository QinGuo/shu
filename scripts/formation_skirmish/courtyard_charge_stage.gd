extends "res://scripts/formation_skirmish/courtyard_terrain_stage.gd"

var _broken_gate_cell := NO_CELL
var _charge_forecast: Dictionary


func show_charge_forecast(forecast: Dictionary) -> void:
	_charge_forecast = forecast
	_refresh_path_layer()


func present(battle: Rules, deploying: bool, selected: int, events: Array[Dictionary] = []) -> void:
	_broken_gate_cell = NO_CELL
	super.present(battle, deploying, selected, events)


func play_beat(events: Array[Dictionary]) -> bool:
	if _broken_gate_cell != NO_CELL:
		_broken_gate_cell = NO_CELL
		_strike_layer.queue_redraw()
	return super.play_beat(events)


func _record_contact(event: Dictionary, previous := 0, remaining := 0, sweep_label := "") -> void:
	super._record_contact(event, previous, remaining, sweep_label)
	if _live_battle and event.type == "hit" and event.target == _gate_index and previous > 0 and remaining == 0:
		_broken_gate_cell = event.to


func _draw_gate_break(canvas: Control) -> void:
	if not _live_battle or _broken_gate_cell == NO_CELL:
		return
	_draw_cell_corners(canvas, _broken_gate_cell, GATE_BREAK_INK)
	_draw_tile_caption(canvas, _broken_gate_cell, "木栅已破", GATE_BREAK_INK, true)


func _draw_entry_paths() -> void:
	if _charge_forecast.is_empty():
		super._draw_entry_paths()


func _draw_strikes(canvas: Control) -> void:
	super._draw_strikes(canvas)
	if not _deploying or _arrival_active or _drag_index >= 0 or _charge_forecast.is_empty():
		return
	var lock: Dictionary = _charge_forecast.lock
	if lock.is_empty():
		return
	_draw_cell_corners(canvas, lock.to, CHARGE_INK)
	_draw_forecast_arrow(canvas, lock.from, lock.to, CHARGE_INK, true)
	_draw_tile_caption(canvas, lock.to, "第 %d 拍锁格" % lock.beat, CHARGE_INK)
	var departure: Dictionary = _charge_forecast.get("departure", {})
	if not departure.is_empty():
		_draw_cell_corners(canvas, departure.cell, GUARD_INK)
		_draw_forecast_arrow(canvas, lock.to, departure.cell, GUARD_INK, true)
		var beat: int = _charge_forecast.resolution.beat
		_draw_tile_caption(canvas, departure.cell, "第 %d 拍 · %s已离格" % [beat, departure.name], GUARD_INK)


func _draw_charge_tile(canvas: Control, cue: Dictionary, occupant: int = -1) -> void:
	if cue.charge == "prepare":
		super._draw_charge_tile(canvas, cue, occupant)
		return
	var ink := OBSTRUCTION_INK
	if cue.charge == "release":
		ink = HIT_INK if int(cue.damage) > 0 else GUARD_INK
	_draw_cell_corners(canvas, cue.to, ink)
	_draw_tile_caption(canvas, cue.to, _charge_tile_caption(cue, occupant), ink)


func _draw_cell_corners(canvas: Control, cell: Vector2i, ink: Color) -> void:
	var rim := cell_polygon(cell)
	for index in rim.size():
		var corner := rim[index]
		var before := corner.lerp(rim[posmod(index - 1, rim.size())], 0.31)
		var after := corner.lerp(rim[(index + 1) % rim.size()], 0.31)
		var lines := PackedVector2Array([before, corner, after])
		canvas.draw_polyline(lines, CHARGE_OUTLINE, 5.0, true)
		canvas.draw_polyline(lines, ink, 2.2, true)
