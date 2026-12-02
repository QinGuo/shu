extends "res://scripts/formation_skirmish/bamboo_trail_terrain_stage.gd"

var _arrival_active := false
var _arrival_guard := false
var _arrival_actions: Array[Dictionary] = []


func show_trial_arrival(active: bool) -> void:
	_arrival_active = active
	_grid.visible = not active
	mouse_filter = Control.MOUSE_FILTER_IGNORE if active else Control.MOUSE_FILTER_STOP
	for actor: Node3D in _actors:
		var footing := actor.get_node_or_null("BattleFooting") as Node3D
		if footing != null:
			footing.visible = not active
	if not active:
		_arrival_actions.clear()
	_update_tags()
	_strike_layer.queue_redraw()


func preview_trial_arrival(guard: bool, actions: Array[Dictionary]) -> void:
	_arrival_guard = guard
	_arrival_actions.assign(actions)
	_strike_layer.queue_redraw()


func _update_tags() -> void:
	if not _arrival_active:
		super._update_tags()
		return
	for tag in _tags:
		tag.hide()
	for bar in _health_bars:
		bar.hide()


func _draw_strikes(canvas: Control) -> void:
	if not _arrival_active:
		super._draw_strikes(canvas)
		return
	var trial := _battle as Trial
	var cargo := trial.units.find(trial.basket)
	var cue := "首拍 · 听岚守篓" if _arrival_guard else "首拍 · 听岚迎敌"
	_draw_cargo_rim(canvas, trial.basket)
	for action: Dictionary in _arrival_actions:
		if action.index == trial.TINGLAN and action.type == "hold":
			var footing := cell_polygon(action.from)
			footing.append(footing[0])
			canvas.draw_polyline(footing, GUARD_INK, 2.6, true)
			cue = "首拍 · 听岚在篓边留守" if action.adjacent else "首拍 · 听岚停步"
		if action.type not in ["move", "hit"] or action.from == action.to:
			continue
		if action.index == trial.TINGLAN:
			_draw_forecast_arrow(canvas, action.from, action.to, GUARD_INK, action.type == "move", 6.0)
			var target: String = trial.units[action.target].short_name
			cue = "首拍 · 听岚迎向%s" % target if action.type == "move" else "首拍 · 听岚攻向%s" % target
			if action.get("approach_basket", false):
				cue = "首拍 · 听岚靠向药篓"
		elif action.target == cargo and trial.units[action.index].team == 1:
			_draw_forecast_arrow(canvas, action.from, action.to, RAM_APPROACH_INK, action.type == "move", -6.0)
	_draw_field_caption(canvas, Vector2(26, 35), cue, GUARD_INK)
	_draw_field_caption(canvas, Vector2(26, 66), "药篓 · 金边", RAM_APPROACH_INK)
