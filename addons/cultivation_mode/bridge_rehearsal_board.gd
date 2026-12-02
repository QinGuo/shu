extends "res://addons/cultivation_mode/illustrated_bridge_board.gd"

signal reset_requested
signal encounter_requested(id: String)

var previous_result: Dictionary = {}
var comparison_result: Dictionary = {}
var comparison_label := ""
var formations: Dictionary = {}
var encounter_id := ""
var _reset_button: Button
var _formation_buttons: Dictionary[String, Button] = {}


func rehearsal_result() -> Dictionary:
	if _battle.state.phase == "player" or _battle.state.outcome == "abandoned":
		return {}
	return _round_totals(_battle.state)


func _build() -> void:
	super._build()
	_reset_button = _button("复位再试", _request_reset)
	_reset_button.focus_mode = Control.FOCUS_ALL
	_reset_button.custom_minimum_size.x = 118
	_reset_button.add_theme_color_override("font_focus_color", INK)
	var header := _leave.get_parent()
	for id: String in formations:
		var formation := _button(formations[id], _request_formation.bind(id))
		formation.focus_mode = Control.FOCUS_ALL
		formation.custom_minimum_size.x = 98
		formation.add_theme_color_override("font_focus_color", INK)
		header.add_child(formation)
		header.move_child(formation, _review_toggle.get_index())
		_formation_buttons[id] = formation
	header.add_child(_reset_button)
	header.move_child(_reset_button, _leave.get_index())
	_leave.focus_mode = Control.FOCUS_ALL
	_leave.add_theme_color_override("font_focus_color", INK)


func ui_control(id: String) -> Control:
	if id.begins_with("BridgeRehearsalFormation_"):
		return _formation_buttons.get(id.trim_prefix("BridgeRehearsalFormation_"))
	return _reset_button if id == "BridgeRehearsalReset" else super.ui_control(id)


func _request_formation(id: String) -> void:
	if not _playback.is_playing() and not is_instance_valid(_ledger) and id != encounter_id:
		encounter_requested.emit(id)


func _request_reset() -> void:
	if not _playback.is_playing() and not is_instance_valid(_ledger):
		reset_requested.emit()


func _play_events(before: Dictionary, events: Array) -> bool:
	var playing := super._play_events(before, events)
	_reset_button.disabled = playing
	if playing:
		for button: Button in _formation_buttons.values():
			button.disabled = true
	return playing


func _sync() -> void:
	super._sync()
	_reset_button.disabled = false
	for id: String in _formation_buttons:
		var button := _formation_buttons[id]
		button.disabled = id == encounter_id
		if button.disabled:
			_tone(button, Color("#c6d8c8"), JADE, 2)


func _sync_objective(state: Dictionary) -> void:
	super._sync_objective(state)
	if state.phase in ["won", "lost"]:
		_objective.text = _describe_round("本轮", _round_totals(state))
	if not previous_result.is_empty():
		_objective.text += "    " + _describe_round("上次", previous_result)
	if not comparison_result.is_empty():
		_objective.text += "\n" + _describe_round(comparison_label, comparison_result)


func _round_totals(state: Dictionary) -> Dictionary:
	var party_loss := 0
	for index: int in state.units.size():
		var unit: Dictionary = state.units[index]
		if unit.team == "player":
			party_loss += int(_battle.definition.units[index].hp) - int(unit.hp)
	return {"basket_hp": int(state.objective.hp), "party_loss": party_loss}


func _describe_round(label: String, facts: Dictionary) -> String:
	return "%s药篓 %d → %d · 同门受伤 %d" % [
		label, int(_battle.definition.objective.hp), facts.basket_hp, facts.party_loss]


func _input(event: InputEvent) -> void:
	if (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE
			and _pending.is_empty() and not is_instance_valid(_ledger)):
		get_viewport().set_input_as_handled()
		_leave_battle()
		return
	super._input(event)
