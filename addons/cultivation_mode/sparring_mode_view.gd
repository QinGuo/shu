extends "res://scripts/town_delivery_journal_view.gd"

const SparringSession = preload("res://addons/cultivation_mode/sparring_session.gd")
const SparringBoard = preload("res://addons/cultivation_mode/sparring_board.gd")
var _sparring: SparringBoard


func _create_board() -> SparringBoard:
	return SparringBoard.new()


func _create_session(pack: Dictionary) -> RefCounted:
	if pack.has("sparring"):
		return SparringSession.new()
	return super._create_session(pack)


func _render() -> void:
	var session := _session as SparringSession
	if session != null and session.battle != null:
		if not is_instance_valid(_sparring):
			_screen.hide()
			_sparring = _create_board()
			_sparring.theme = _theme_resource
			_sparring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			add_child(_sparring)
			_sparring.return_requested.connect(_finish_sparring.bind(str(_snapshot().run_id), session.battle_operation))
			_sparring.setup(session.battle)
		return
	var previous_board := _sparring
	_sparring = null
	if is_instance_valid(previous_board):
		previous_board.hide()
		previous_board.queue_free()
	super._render()


func _input(event: InputEvent) -> void:
	if not is_instance_valid(_sparring):
		super._input(event)


func ui_control(control_name: String) -> Control:
	if is_instance_valid(_sparring):
		return _sparring.ui_control(control_name)
	return super.ui_control(control_name)


func audit_snapshot() -> Dictionary:
	var snapshot := super.audit_snapshot()
	var session := _session as SparringSession
	if session != null and session.battle != null:
		snapshot["sparring"] = session.battle.snapshot()
	return snapshot


func _finish_sparring(run_id: String, operation: String) -> void:
	var session := _session as SparringSession
	if session == null or session.battle == null or session.battle_operation != operation:
		return
	var result := session.finish_sparring(run_id, operation)
	if result.ok:
		_set_status(str(result.message))
		_render()
	elif is_instance_valid(_sparring):
		_sparring.show_error(str(result.reason))
