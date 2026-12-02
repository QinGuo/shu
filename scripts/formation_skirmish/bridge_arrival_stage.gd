extends "res://scripts/formation_skirmish/bridge_route_stage.gd"

const ClayRoof := preload("res://scripts/formation_skirmish/clay_roof.gd")

var _arrival_order := -1
var _arrival_step: Dictionary
var _arrival_target := -1
var _arrival_action := ""
var _arrival_cargo := ""


func _build_bank_shelter_roof(origin: Vector3, tiles: Color) -> void:
	ClayRoof.build(_world, origin + Vector3.UP * 1.87, 2.48, 0.78, 0.36, tiles)


func _fit_camera() -> void:
	super._fit_camera()
	if _arrival_active:
		_camera.size *= 1.13
		_camera.position += _camera.basis.y * 0.30


func _rebuild_grid() -> void:
	super._rebuild_grid()
	_grid.visible = not _arrival_active and not _live_battle


func set_live_battle(active: bool, deployment_pose: Dictionary = {}) -> void:
	super.set_live_battle(active, deployment_pose)
	_grid.visible = not _arrival_active and not active


func show_arrival(active: bool) -> void:
	if not active:
		_arrival_order = -1
		_arrival_step.clear()
		_arrival_target = -1
		_arrival_action = ""
		_arrival_cargo = ""
	super.show_arrival(active)


func preview_arrival_order(order: int) -> void:
	if not _arrival_active or order == _arrival_order:
		return
	_arrival_order = order
	var board := _battle as BridgeRules
	var positions: Array[Vector2i] = [board.units[BridgeRules.JIANG].cell, board.units[BridgeRules.TINGLAN].cell]
	var trial: BridgeRules = board.trial_copy(positions)
	trial.set_basket_guard(order == 1)
	var events := trial.advance()
	_arrival_step = {}
	_arrival_target = -1
	_arrival_action = "听岚首拍留在原地"
	for event in events:
		if event.index != BridgeRules.TINGLAN:
			continue
		if event.type == "move":
			_arrival_step = event
			_arrival_target = event.target
			_arrival_action = "听岚首拍向%s移步" % board.units[event.target].short_name
		elif event.type == "hit":
			_arrival_target = event.target
			_arrival_action = "听岚首拍攻向%s" % board.units[event.target].short_name
	_arrival_cargo = _first_cargo_contact(trial, events)
	_strike_layer.queue_redraw()


func _first_cargo_contact(trial: BridgeRules, first_beat: Array[Dictionary]) -> String:
	var events := first_beat
	var before: int = _battle.units[BridgeRules.BASKET].hp
	while true:
		for event in events:
			if event.type != "hit" or event.target != BridgeRules.BASKET:
				continue
			var cover: Dictionary = event.get("cover", {})
			var blocked := " · %s挡%d" % [cover.name, cover.amount] if not cover.is_empty() else ""
			return "药篓第%d拍受击 %d→%d%s" % [trial.tick, before, before - int(event.damage), blocked]
		if not trial.outcome.is_empty():
			break
		events = trial.advance()
	return "药篓未受击"


func _draw_strikes(canvas: Control) -> void:
	super._draw_strikes(canvas)
	if not _arrival_active or _arrival_order < 0:
		return
	var ink: Color = GUARD_ORDER_INKS[_arrival_order]
	var basket: Vector2i = _battle.units[BridgeRules.BASKET].cell
	var original: Vector2i = _battle.units[BridgeRules.TINGLAN].cell
	var landing: Vector2i = _arrival_step.get("to", original)
	_draw_deployment_cell(canvas, basket, ROUTE_INK, 0.10)
	_draw_tile_caption(canvas, basket, "药篓", ROUTE_INK, true)
	_draw_deployment_cell(canvas, landing, ink, 0.13)
	if landing != original:
		_draw_forecast_arrow(canvas, original, landing, ink, true)
	if _arrival_target >= 0 and _arrival_target != BridgeRules.BASKET:
		var target: Vector2i = _battle.units[_arrival_target].cell
		_draw_deployment_cell(canvas, target, ink, 0.10)
	var order := "迎敌" if _arrival_order == 0 else "守篓"
	var line := "预演 · %s · %s" % [order, _arrival_action]
	_draw_field_caption(canvas, Vector2(25, 36), line, ink)
	_draw_field_caption(canvas, Vector2(25, 64), _arrival_cargo, ROUTE_INK)
