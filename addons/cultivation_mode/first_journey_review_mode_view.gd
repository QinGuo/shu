extends "res://addons/cultivation_mode/journey_journal_mode_view.gd"


func _first_outing_option_text(title: String, route: Dictionary, state: Dictionary, condition: int) -> String:
	var slots := 0
	for row: Dictionary in route.rows:
		slots += int(row.receipt.delta.slots)
	return "%s\n用 %d%s · 到镇精力 %s" % [
		super._first_outing_option_text(title, route, state, condition),
		slots, _clock_unit(), _format_number(route.energy)]


func _build_journal_panel() -> PanelContainer:
	var panel := super._build_journal_panel()
	var notes := panel.find_child("CaseNotesTab", true, false) as Button
	if notes != null:
		notes.text = "证据"
	return panel


func _build_choice_prompt(parent: VBoxContainer, event_view: Dictionary) -> void:
	super._build_choice_prompt(parent, event_view)
	if event_view.get("event_id") not in JourneySession.EVENTS:
		return
	var text := _first_arrival_lines()
	if not text.is_empty():
		parent.add_child(_make_label(text, 15, TEAL, true, "FirstJourneyReview"))


func _journey_detail(record: Dictionary) -> String:
	var detail := super._journey_detail(record)
	var arrival := _first_arrival_lines()
	if detail.is_empty():
		return arrival
	return detail if arrival.is_empty() else arrival + "\n" + detail


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	if state.last_result.get("action_id") != JourneySession.INSCRIBE or not _session is MorningLessonSession:
		return
	var lesson_day := (_session as MorningLessonSession).lesson_day()
	if lesson_day > 0:
		var next := _make_label("第 %d 日起可回听雨廊，请叶知闲指点定桩或活步。" % lesson_day, 14, MUTED_INK, true, "FirstJourneyLesson")
		parent.add_child(next)
		parent.move_child(next, parent.get_node("ResultContinueButton").get_index())


func _first_arrival_lines() -> String:
	if not _has_case():
		return ""
	var window: Dictionary = _encounter().event_window
	var trial := {}
	for entry: Dictionary in _snapshot().journal:
		var id: String = entry.action_id
		if id == JourneySession.INSCRIBE:
			break
		if id in [SparringSession.PASS, SparringSession.CLOSE]:
			trial = entry
		if id != _journal_content.travel_action:
			continue
		var condition := _route_walks.window_position(entry.after, window)
		var labels := ["未到开簿时辰", "仍可验货", "药铺已收簿"]
		var arrival := "初到集镇 · %s · %s" % [_clock_position_text(entry.after, true), labels[condition]]
		if trial.is_empty():
			return arrival
		return "%s · %s · 用 %d%s\n%s" % [
			"下山前试剑", "守住药篓" if trial.action_id == SparringSession.PASS else "收剑离场",
			int(trial.delta.slots), _clock_unit(), arrival]
	return ""
