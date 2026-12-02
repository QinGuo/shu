extends "res://addons/cultivation_mode/duel_rematch_mode_view.gd"

const FormationView := preload("res://scripts/formation_skirmish/formation_skirmish_view.gd")

var _formation: FormationView


func _add_formation_entry(panel: PanelContainer) -> void:
	var controls := panel.get_child(0) as VBoxContainer
	var entry := _make_button(_formation_entry_label(), "OpenFormationSkirmish", _open_formation, not _confirmation.is_empty())
	entry.focus_mode = Control.FOCUS_ALL
	controls.add_child(entry)


func _formation_entry_label() -> String:
	return "后山演阵"


func _build_chapter_actions(pack: Dictionary) -> PanelContainer:
	var panel := super._build_chapter_actions(pack)
	_add_formation_entry(panel)
	return panel


func _build_phase_panel() -> PanelContainer:
	var panel := super._build_phase_panel()
	var state := _snapshot()
	if state.get("scene") == "back_mountain" and state.get("phase") == "ready" and _confirmation.is_empty():
		_add_formation_entry(panel)
	return panel


func ui_control(id: String) -> Control:
	if is_instance_valid(_formation):
		return _formation.find_child(id, true, false) as Control
	return super.ui_control(id)


func _open_formation() -> void:
	if is_instance_valid(_formation) or _input_busy or _is_performing() or not _confirmation.is_empty():
		return
	_formation = FormationView.new()
	_formation.name = "FormationSkirmish"
	_formation.theme = _theme_resource
	_formation.closed.connect(_close_formation)
	_screen.hide()
	add_child(_formation)


func _close_formation() -> void:
	remove_child(_formation)
	_formation.queue_free()
	_formation = null
	_screen.show()
	var entry := _screen.find_child("OpenFormationSkirmish", true, false) as Button
	if entry != null:
		entry.grab_focus()


func _input(event: InputEvent) -> void:
	if is_instance_valid(_formation):
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			if _formation.has_deployment_drag():
				_formation.cancel_deployment_drag()
			else:
				_close_formation()
			get_viewport().set_input_as_handled()
		return
	super._input(event)
