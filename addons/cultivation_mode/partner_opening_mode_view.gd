extends "res://addons/cultivation_mode/first_journey_review_mode_view.gd"

const PartnerLoader := preload("res://addons/cultivation_mode/partner_opening_pack_loader.gd")
const PartnerSession := preload("res://addons/cultivation_mode/partner_opening_session.gd")


func _chapter_loader() -> RefCounted:
	return PartnerLoader.new()


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("partner_opening"):
		return super._create_session(pack)
	var session := PartnerSession.new()
	session.swordbook_training = _swordbook
	return session


func _sync_responsive_sizes() -> void:
	super._sync_responsive_sizes()
	if is_instance_valid(_scene_panel) and _snapshot().get("event", {}).get("id") == PartnerSession.PARTNER_EVENT:
		_scene_panel.custom_minimum_size.y = minf(_scene_panel.custom_minimum_size.y, 280.0)


func _show_choice_cancel(event_view: Dictionary) -> bool:
	return event_view.get("event_id") != PartnerSession.PARTNER_EVENT and super._show_choice_cancel(event_view)


func _build_choice_prompt(parent: VBoxContainer, event_view: Dictionary) -> void:
	super._build_choice_prompt(parent, event_view)
	if event_view.get("event_id") == PartnerSession.PARTNER_EVENT:
		var session := _session as PartnerSession
		var text := "砚秋 · %s\n听岚 · %s" % [session.opening_stance(), session.partner_stance()]
		parent.add_child(_make_label(text, 15, TEAL, true, "PartnerOpeningForecast"))
		parent.add_child(_make_label("两人同场的后山试剑或破阵中生效。", 14, MUTED_INK, true))


func _build_goals_panel() -> PanelContainer:
	var panel := super._build_goals_panel()
	var session := _session as PartnerSession
	if session != null and _snapshot().scene == "back_mountain" and _snapshot().flags.partner_opening_done:
		var opening := _make_label("听岚 · " + session.partner_stance(), 14, TEAL, true, "PartnerOpeningStatus")
		_panel_body(panel).add_child(opening)
	return panel


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	if state.last_result.get("action_id") == PartnerSession.PARTNER_LEARN:
		var opening := _make_label("听岚习得 " + (_session as PartnerSession).partner_stance(), 15, TEAL, true, "PartnerOpeningResult")
		parent.add_child(opening)
		parent.move_child(opening, parent.get_node("ResultContinueButton").get_index())
