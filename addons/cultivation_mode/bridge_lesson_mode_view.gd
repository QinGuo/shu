extends "res://addons/cultivation_mode/bridge_breathing_mode_view.gd"

const COVER_TRIAL := "relay_cover_trial"
const COVER_ROUTE: Array[String] = ["go_to_mountain", "drill_basket_cover", "return_to_corridor"]

var _cover_plan: Dictionary = {}


func _open_bridge_rehearsal() -> void:
	if is_instance_valid(_rehearsal) or _input_busy or not _confirmation.is_empty():
		return
	var session := _session as ReflectionSession
	if session != null and session.bridge_rehearsal_options().size() > 1 and not _snapshot().flags.companion_cover_learned:
		_cover_plan = _planner.rehearsal_after_plan(session, COVER_ROUTE, SparringSession.RELAY_START)
	super._open_bridge_rehearsal()


func _rehearsal_options(session: ReflectionSession) -> Array[String]:
	var options := super._rehearsal_options(session)
	if not _cover_plan.is_empty():
		options.append(COVER_TRIAL)
	return options


func _rehearsal_tabs() -> Dictionary:
	var tabs := super._rehearsal_tabs()
	if not _cover_plan.is_empty():
		tabs[COVER_TRIAL] = "预试护篓"
	return tabs


func _rehearsal_board_for(session: ReflectionSession, encounter: String) -> SparringSession.Rules:
	if encounter != COVER_TRIAL:
		return super._rehearsal_board_for(session, encounter)
	var trial: SparringSession.Rules = _cover_plan.battle
	var fee: Dictionary = _cover_plan.rows[1].receipt.delta
	var definition := trial.definition.duplicate(true)
	definition.presentation.title = "补运 · 预试护篓"
	definition.presentation.goal = "只借招演练。学护篓需到后山找听岚，花 %d%s、%d 点精力。" % [
		int(fee.slots), _clock_unit(), -int(fee.stats.energy)]
	definition.presentation.open_log = "先让听岚贴住药篓，再点「护篓」和药篓。"
	var board := SparringSession.Rules.new()
	return board if board.configure(definition).ok else null


func _make_rehearsal_view() -> RehearsalBoard:
	var board := super._make_rehearsal_view()
	match _rehearsal_encounter:
		COVER_TRIAL:
			board.comparison_label = "按所学时"
			board.comparison_result = _formation_results.get(SparringSession.RELAY_START, {})
		SparringSession.RELAY_START:
			board.comparison_label = "借招时"
			board.comparison_result = _formation_results.get(COVER_TRIAL, {})
	return board


func _close_bridge_rehearsal() -> void:
	_cover_plan.clear()
	super._close_bridge_rehearsal()
