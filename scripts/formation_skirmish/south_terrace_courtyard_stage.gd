extends "res://scripts/formation_skirmish/courtyard_exchange_stage.gd"

var _south_moves: Dictionary[int, Dictionary] = {}
var _presented_south_moves: Dictionary[int, Dictionary] = {}
var show_live_south_arrow := true


func _place_paving(palettes: Array[Array], colors: Array, shade := 0.64) -> void:
	var first := _world.get_child_count()
	super._place_paving(palettes, colors, shade)
	var arena := _battle as WoodenFormationRules
	var passage := _world_position(Vector2i(arena.gate.cell.x, arena.board_size.y - 1))
	for index in range(first, _world.get_child_count()):
		var tile := _world.get_child(index) as MultiMeshInstance3D
		var material := tile.material_override as ShaderMaterial
		material.set_shader_parameter("weathered_paving", true)
		material.set_shader_parameter("south_apron", Vector2(passage.x, passage.z))


func set_live_battle(active: bool, deployment_pose: Dictionary = {}) -> void:
	_south_moves.clear()
	_presented_south_moves.clear()
	super.set_live_battle(active, deployment_pose)


func play_beat(events: Array[Dictionary]) -> bool:
	_south_moves.clear()
	_presented_south_moves.clear()
	if _live_battle:
		for event: Dictionary in events:
			if _is_south_move(event):
				_south_moves[int(event.index)] = event
	_strike_layer.queue_redraw()
	return super.play_beat(events)


func _play_step(index: int, cell: Vector2i, duration: float) -> void:
	var move := _south_moves.get(index, {}) as Dictionary
	if _live_battle and move.get("to", NO_CELL) == cell:
		_presented_south_moves[index] = move
		_strike_layer.queue_redraw()
	super._play_step(index, cell, duration)


func can_replay_step(event: Dictionary) -> bool:
	return _is_south_move(event) or super.can_replay_step(event)


func _is_south_move(action: Dictionary) -> bool:
	if action.get("type") != "move" or action.get("cover_step", false):
		return false
	var arena := _battle as WoodenFormationRules
	var index: int = action.index
	return index < arena.deploy_count and arena.is_south_route(index) and action.from.x <= arena.gate.cell.x


func _draw_strikes(canvas: Control) -> void:
	super._draw_strikes(canvas)
	var row := 0
	if _live_battle:
		for index: int in _presented_south_moves:
			var move := _presented_south_moves[index]
			if show_live_south_arrow:
				_draw_forecast_arrow(canvas, move.from, move.to, ENTRY_INK[index], true, 4.0)
			_draw_south_step(canvas, move, row)
			row += 1
	elif not _review_frame.is_empty():
		var action: Dictionary = _review_frame.action
		if _is_south_move(action):
			_draw_south_step(canvas, action, row)


func _draw_south_step(canvas: Control, action: Dictionary, row: int) -> void:
	var gate: Dictionary = (_battle as WoodenFormationRules).gate
	var cue := "从南路入阵" if action.to.x > gate.cell.x else "绕南路"
	var copy := "%s · %s" % [_battle.units[action.index].short_name, cue]
	_draw_field_caption(canvas, Vector2(26, 34 + _caption_top_inset() + row * 29), copy, ENTRY_INK[action.index])
