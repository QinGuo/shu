extends "res://addons/cultivation_mode/lesson_schedule_mode_view.gd"

var _rehearsal_encounter := ""
var _formation_results := {}


func _build_phase_panel() -> PanelContainer:
	var panel := super._build_phase_panel()
	var launcher := panel.find_child(OPEN, true, false) as Button
	if launcher != null and (_session as ReflectionSession).bridge_rehearsal_options().size() > 1:
		launcher.text = "试走补运 · 免费"
	return panel


func _make_rehearsal(session: ReflectionSession) -> SparringSession.Rules:
	var options := _rehearsal_options(session)
	if options.is_empty():
		return null
	if _rehearsal_encounter not in options:
		_rehearsal_encounter = session.bridge_rehearsal_options().back()
	return _rehearsal_board_for(session, _rehearsal_encounter)


func _rehearsal_options(session: ReflectionSession) -> Array[String]:
	return session.bridge_rehearsal_options()


func _rehearsal_board_for(session: ReflectionSession, encounter: String) -> SparringSession.Rules:
	return session.make_bridge_rehearsal(encounter)


func _make_rehearsal_view() -> RehearsalBoard:
	var board := super._make_rehearsal_view()
	board.detailed_status = true
	board.encounter_id = _rehearsal_encounter
	if (_session as ReflectionSession).bridge_rehearsal_options().size() > 1:
		board.formations = _rehearsal_tabs()
		board.encounter_requested.connect(_switch_rehearsal)
	return board


func _rehearsal_tabs() -> Dictionary:
	return {SparringSession.ESCORT_START: "首趟布阵", SparringSession.RELAY_START: "补运布阵"}


func _switch_rehearsal(id: String) -> void:
	if not is_instance_valid(_rehearsal) or id not in _rehearsal_options(_session as ReflectionSession):
		return
	var result := _rehearsal.rehearsal_result()
	_formation_results[_rehearsal_encounter] = _rehearsal.previous_result if result.is_empty() else result
	var review := _rehearsal.ui_control("BattleReviewToggle") as Button
	_rehearsal_encounter = id
	_show_bridge_rehearsal(_formation_results.get(id, {}), review.button_pressed)


func _close_bridge_rehearsal() -> void:
	_rehearsal_encounter = ""
	_formation_results.clear()
	super._close_bridge_rehearsal()
