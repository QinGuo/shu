extends "res://addons/cultivation_mode/bridge_reflection_mode_view.gd"

const RehearsalBoard := preload("res://addons/cultivation_mode/bridge_rehearsal_board.gd")
const OPEN := "BridgeRehearsalOpen"
const REPORT_RESULTS := [SparringSession.REPORT_PASS, SparringSession.REPORT_CLOSE,
	SparringSession.RELAY_REPORT_PASS, SparringSession.RELAY_REPORT_CLOSE, JourneySession.INSCRIBE]

var _rehearsal: RehearsalBoard


func _build_phase_panel() -> PanelContainer:
	var panel := super._build_phase_panel()
	var session := _session as ReflectionSession
	if session == null or session.bridge_rehearsal_encounter().is_empty():
		return panel
	var state := _snapshot()
	if state.phase == "result" and state.last_result.get("action_id") not in REPORT_RESULTS:
		return panel
	var content := panel.get_node("PhaseContent")
	var button := _make_button("桥口演练 · 免费", OPEN, _open_bridge_rehearsal,
		not _confirmation.is_empty())
	button.focus_mode = Control.FOCUS_ALL
	var done := content.get_node_or_null("ResultContinueButton") as Button
	if done == null:
		content.add_child(button)
	else:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		content.remove_child(done)
		content.add_child(row)
		for control: Button in [done, button]:
			control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(control)
	return panel


func _open_bridge_rehearsal() -> void:
	if is_instance_valid(_rehearsal) or _input_busy or not _confirmation.is_empty():
		return
	_show_bridge_rehearsal()


func _show_bridge_rehearsal(previous: Dictionary = {}, review: Variant = null) -> void:
	var session := _session as ReflectionSession
	if session == null:
		return
	var battle := _make_rehearsal(session)
	if battle == null:
		return
	if is_instance_valid(_rehearsal):
		_rehearsal.hide()
		_rehearsal.queue_free()
	_screen.hide()
	_rehearsal = _make_rehearsal_view()
	_rehearsal.previous_result = previous
	_rehearsal.theme = _theme_resource
	_rehearsal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rehearsal.return_requested.connect(_close_bridge_rehearsal)
	_rehearsal.reset_requested.connect(_reset_bridge_rehearsal)
	add_child(_rehearsal)
	_rehearsal.setup(battle)
	if review is bool:
		var toggle := _rehearsal.ui_control("BattleReviewToggle") as Button
		toggle.button_pressed = review
		_rehearsal.ui_control("BridgeRehearsalReset").grab_focus()
	else:
		_rehearsal.ui_control("SparringLeave").grab_focus()


func _make_rehearsal(session: ReflectionSession) -> SparringSession.Rules:
	return session.make_bridge_rehearsal()


func _make_rehearsal_view() -> RehearsalBoard:
	return RehearsalBoard.new()


func _reset_bridge_rehearsal() -> void:
	var last := _rehearsal.rehearsal_result()
	var toggle := _rehearsal.ui_control("BattleReviewToggle") as Button
	_show_bridge_rehearsal(_rehearsal.previous_result if last.is_empty() else last, toggle.button_pressed)


func _close_bridge_rehearsal() -> void:
	_rehearsal.hide()
	_rehearsal.queue_free()
	_rehearsal = null
	_screen.show()
	var launcher := ui_control(OPEN)
	if launcher != null:
		launcher.grab_focus()


func _render() -> void:
	if not is_instance_valid(_rehearsal):
		super._render()


func _input(event: InputEvent) -> void:
	if not is_instance_valid(_rehearsal):
		super._input(event)


func ui_control(control_name: String) -> Control:
	if is_instance_valid(_rehearsal):
		return _rehearsal.ui_control(control_name)
	return super.ui_control(control_name)


func audit_snapshot() -> Dictionary:
	var state := super.audit_snapshot()
	if is_instance_valid(_rehearsal):
		state["rehearsal"] = _rehearsal._battle.snapshot()
	return state
