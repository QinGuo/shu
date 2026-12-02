extends "res://addons/cultivation_mode/formation_debrief_mode_view.gd"

const TraySession := preload("res://addons/cultivation_mode/evening_tray_session.gd")


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("evening_tray"):
		return super._create_session(pack)
	var session := TraySession.new()
	session.swordbook_training = _swordbook
	return session


func _town_route_plan(state: Dictionary) -> Dictionary:
	var flags: Dictionary = state.flags
	if flags.get("empty_tray_returned", false):
		return {"hint": "空匾已交还给罗松年。"}
	if flags.get("empty_tray_carried", false):
		return {"hint": "空匾要送到西边罗松年的摊子。", "target": "luo_songnian", "label": "去罗松年处还匾"}
	var ahe := _route_walks.interaction(_current_pack(), "su_ahe")
	if _route_walks.action_for(_current_pack(), state, ahe) == TraySession.OPEN_TRAY:
		return {"hint": "药铺已经收簿。苏阿禾还留着一只空竹匾。", "target": "su_ahe", "label": "去药铺问问"}
	return super._town_route_plan(state)


func _build_case_notes() -> ScrollContainer:
	var notes := super._build_case_notes()
	var flags: Dictionary = _snapshot().flags
	if not flags.get("empty_tray_carried", false):
		return notes
	var body := notes.get_node("CaseNotesContent")
	var line := "空匾待送 · 交给街西的罗松年"
	if flags.empty_tray_returned:
		line = "空匾已还给罗松年"
	var progress := _make_label(line, 15, TEAL, true, "EveningTrayProgress")
	body.add_child(progress)
	body.move_child(progress, 2)
	if flags.tray_knot_hint:
		var training_hint := _make_label("扣绳所得 · 下次练剑生效", 14, TEAL, true)
		body.add_child(training_hint)
		body.move_child(training_hint, 3)
	return notes


func _action_forecast_text(action: Dictionary, current_day: int) -> String:
	var preview := super._action_forecast_text(action, current_day)
	var session := _session as TraySession
	if session != null and session.state.flags.tray_knot_hint and session.has_knot_bonus(action.id):
		return preview + "\n扣绳所得 · 本次练剑生效"
	return preview


func _build_choice_prompt(parent: VBoxContainer, event_view: Dictionary) -> void:
	super._build_choice_prompt(parent, event_view)
	if event_view.get("event_id") == TraySession.HANDOFF_EVENT:
		var training: Dictionary = _current_pack().actions.pine_wind
		for bonus: Dictionary in training.bonuses:
			if bonus.flag == "tray_knot_hint":
				var hint := "学会扣绳后，下次练剑额外得%s。" % _stat_changes_text(bonus.gains, true)
				parent.add_child(_make_label(hint, 14, TEAL, true, "TrayKnotPreview"))
				break


func _show_choice_cancel(event_view: Dictionary) -> bool:
	return event_view.get("event_id") not in [TraySession.OFFER_EVENT, TraySession.HANDOFF_EVENT] and super._show_choice_cancel(event_view)
