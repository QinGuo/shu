extends "res://scripts/formation_skirmish/trial_formation_mode_view.gd"

const REPORT_ADVICE := "res://trunk/bridge-mentor-report.json"
const CORRIDOR := "tingyu_corridor"
const MOUNTAIN_ACTION := "go_to_mountain"
const REPORT_CROSSINGS := EscortSession.REPORT_CROSSINGS

@export var bridge_report_rehearsal := false
@export var bridge_report_redeployment := false


func _create_session(pack: Dictionary) -> RefCounted:
	var session := super._create_session(pack)
	if session is EscortSession:
		session.record_bridge_opening = bridge_report_rehearsal
		session.record_bridge_retreats = bridge_aftermath
	return session


func _build_phase_panel() -> PanelContainer:
	var panel := super._build_phase_panel()
	var state := _snapshot()
	if state.get("scene") != CORRIDOR or state.get("phase") not in ["ready", "result"]:
		return panel
	var reported := str(state.last_result.get("action_id", ""))
	if not REPORT_CROSSINGS.has(reported):
		return panel
	var launcher := panel.find_child(OPEN, true, false) as Button
	if launcher == null:
		return panel
	var facts := _reported_crossing(state.journal, REPORT_CROSSINGS[reported])
	var advice := _advice_for(facts)
	var source := _read_formation_lines(REPORT_ADVICE)
	var lines: Dictionary = source.get("lines", {})
	var line := str(lines.get(advice, ""))
	if line.is_empty():
		return panel
	if advice == "carried":
		line = line % int(facts.absorbed)
	if bridge_aftermath:
		var names := PackedStringArray()
		for member: String in facts.get(EscortSession.BRIDGE_RETREATS, []):
			names.append(EscortView.Escort.SHORT_NAMES[member])
		if not names.is_empty():
			var together := "和".join(names)
			if advice == "intact":
				line = str(lines.intact_with_retreat) % together
			else:
				line = (str(lines.retreat_lead) % together) + line
	var speaker := str(_current_pack().characters.get(source.get("speaker", ""), {}).get("name", ""))
	var content := panel.get_node("PhaseContent") as VBoxContainer
	var note := _make_label("%s · %s" % [speaker, line], 16, INK, true, "BridgeMentorAdvice")
	var buttons := launcher.get_parent()
	content.add_child(note)
	content.move_child(note, launcher.get_index() if buttons == content else buttons.get_index())
	if advice == "learn_cover":
		_add_bridge_lesson(content, buttons, note.get_index(), state)
	if bridge_report_rehearsal:
		_add_report_study(content, launcher, state)
	return panel


func _add_report_study(content: VBoxContainer, launcher: Button, state: Dictionary) -> void:
	var session := _session as RelaySession
	var study := session.bridge_report_study(bridge_report_redeployment)
	if study.is_empty():
		return
	var original := "守篓" if study.board.basket_guard else "迎敌"
	var other := "迎敌" if study.board.basket_guard else "守篓"
	var line := "本趟%s %d/%d · 同阵%s预计 %d/%d" % [original, study.hp, study.max_hp, other, study.other_hp, study.max_hp]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	content.add_child(row)
	var position := launcher.get_index() if launcher.get_parent() == content else launcher.get_parent().get_index()
	content.move_child(row, position)
	var summary := _make_label(line, 15, TEAL, true, "BridgeReportStudySummary")
	summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(summary)
	var open := _make_button("按原阵复演 · 免费", "BridgeReportStudy",
		_open_report_study.bind(str(state.run_id), int(state.revision), false), not _confirmation.is_empty())
	open.focus_mode = Control.FOCUS_ALL
	row.add_child(open)
	if session.bridge_rehearsal_options().size() == 1:
		launcher.text = "按当前所学试阵"
	var suggestion: Dictionary = study.get("suggestion", {})
	if suggestion.is_empty():
		return
	var advice := HBoxContainer.new()
	advice.add_theme_constant_override("separation", 8)
	content.add_child(advice)
	content.move_child(advice, row.get_index() + 1)
	var names := PackedStringArray()
	for member: String in suggestion.retreats:
		names.append(EscortView.Escort.SHORT_NAMES[member])
	var survivors := "两人留阵" if names.is_empty() else "、".join(names) + "退阵"
	var copy := "师父建议 · %s换位 · 预计药篓 %d/%d · %s" % [study.board.units[suggestion.index].short_name,
		suggestion.hp, study.max_hp, survivors]
	var details := _make_label(copy, 15, TEAL, true, "BridgeReportRedeploymentSummary")
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	advice.add_child(details)
	var look := _make_button("看换位 · 免费", "BridgeReportRedeployment",
		_open_report_study.bind(str(state.run_id), int(state.revision), true), not _confirmation.is_empty())
	look.focus_mode = Control.FOCUS_ALL
	advice.add_child(look)


func _open_report_study(run_id: String, revision: int, show_redeployment: bool) -> void:
	if is_instance_valid(_formation) or _input_busy or _is_performing() or not _confirmation.is_empty():
		return
	var state := _snapshot()
	if state.get("run_id") != run_id or state.get("revision") != revision:
		return
	var session := _session as RelaySession
	var study := session.bridge_report_study(show_redeployment)
	var suggestion: Dictionary = study.get("suggestion", {})
	if study.is_empty() or (show_redeployment and suggestion.is_empty()):
		return
	var board := study.board as EscortView.Escort
	var cells: Array[Vector2i] = [board.units[0].cell, board.units[1].cell]
	var view := BridgeTrial.new()
	view.name = "BridgeReportRehearsal"
	view.report_rehearsal = true
	view.allow_relay_lineup = bridge_persistent_relay_lineup and session.relay_status(int(state.day)) in ["wait_day", "ready"]
	if view.allow_relay_lineup:
		view.remembered_lineup = session.relay_lineup()
		view.relay_lineup_remembered.connect(_remember_relay_lineup)
	if show_redeployment:
		view.report_launcher = "BridgeReportRedeployment"
		view.enable_placement_trial = true
	_configure_bridge_view(view)
	if bridge_site_lighting:
		view.bridge_hour = _clock_position_text(study.time, false)
	view.enable_guard_rehearsal = false
	_configure_formation_presentation(view)
	view.setup_trial(board, null, cells, "", "", "")
	if bridge_dialogue:
		view.show_bridge_approach = bridge_opening_scene and not study.relay
		_set_bridge_dialogue(view, "relay" if study.relay else ("near_bank" if study.near_bank else "center"))
	view.closed.connect(_close_formation_trial)
	_formation = view
	_screen.hide()
	add_child(view)
	if show_redeployment:
		view.preview_report_redeployment(suggestion.index, suggestion.cell)


func _reported_crossing(journal: Array, crossing: String) -> Dictionary:
	for index in range(journal.size() - 1, -1, -1):
		var entry: Dictionary = journal[index]
		if entry.action_id == crossing:
			return entry.get(ReflectionSession.FACTS, {})
	return {}


func _advice_for(facts: Dictionary) -> String:
	if facts.is_empty():
		return "review_path"
	if facts.outcome == "abandoned":
		return "withdrawn"
	if facts.absorbed > 0:
		return "carried"
	if facts.basket_hp < facts.basket_max_hp:
		return "place_cover" if facts.cover_known else "learn_cover"
	return "intact" if facts.outcome == "victory" else "review_path"


func _add_bridge_lesson(content: VBoxContainer, buttons: Node, after_note: int, state: Dictionary) -> void:
	var session := _session as RelaySession
	var encounter := session.bridge_rehearsal_encounter()
	var plan := _planner.rehearsal_after_plan(session, COVER_ROUTE, encounter, _make_projected_trial)
	if plan.is_empty():
		return
	var lesson: Dictionary = plan.rows[1].receipt.delta
	var cost := "练护篓 · %d%s、%d精力" % [int(lesson.slots), _clock_unit(), -int(lesson.stats.energy)]
	var fee := _make_label(cost, 14, TEAL, true, "BridgeMentorLessonCost")
	content.add_child(fee)
	content.move_child(fee, after_note + 1)
	if state.phase != "result":
		return
	var go := _make_button("去后山找听岚", "BridgeMentorGoToMountain",
		_follow_bridge_lesson.bind(str(state.run_id), int(state.revision)), not _confirmation.is_empty())
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(go)


func _follow_bridge_lesson(run_id: String, revision: int) -> void:
	if _input_busy or _is_performing() or not _confirmation.is_empty():
		return
	var state := _snapshot()
	if state.get("run_id") != run_id or state.get("revision") != revision or state.get("phase") != "result":
		return
	if _session.acknowledge_result().ok:
		_run_action(MOUNTAIN_ACTION)
