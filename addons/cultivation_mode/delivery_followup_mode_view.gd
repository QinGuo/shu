extends "res://addons/cultivation_mode/mountain_itinerary_mode_view.gd"

const HANDOFF_EVENTS := ["bridge_handoff_receipt", "road_handoff_receipt"]
const HANDOFF_OPENINGS := ["open_bridge_handoff", "open_relay_handoff", "open_road_handoff"]
const HANDOFF_COPY := "copy_handoff_receipt"


func _town_route_plan(state: Dictionary) -> Dictionary:
	var plan := super._town_route_plan(state)
	if not _current_pack().has("delivery_followup") or state.flags.handoff_copied or plan.has("target"):
		return plan
	var item := _route_walks.interaction(_current_pack(), "su_ahe")
	if _route_walks.action_for(_current_pack(), state, item) not in HANDOFF_OPENINGS:
		return plan
	var flags: Dictionary = state.flags
	var report_due: bool = not flags.escort_reported or (flags.escort_relay_resolved and not flags.escort_relay_reported)
	var hint := "药铺留了回条，返山也可复命。" if report_due else "药铺把交运回条留在柜上。"
	return {"hint": hint, "target": "su_ahe", "label": "去药铺看回条"}


func _show_choice_cancel(event_view: Dictionary) -> bool:
	return event_view.get("event_id") not in HANDOFF_EVENTS and super._show_choice_cancel(event_view)


func _build_choice_prompt(parent: VBoxContainer, event_view: Dictionary) -> void:
	if event_view.get("event_id") in HANDOFF_EVENTS and _snapshot().flags.handoff_copied:
		var reread := event_view.duplicate()
		reread.text = str(event_view.text).get_slice("\n", 0) + "\n两联已经校录，仍可继续翻看。"
		super._build_choice_prompt(parent, reread)
	else:
		super._build_choice_prompt(parent, event_view)


func _build_case_notes() -> ScrollContainer:
	var scroll := super._build_case_notes()
	if not _current_pack().has("delivery_followup"):
		return scroll
	var opening := {}
	var copied := {}
	for entry: Dictionary in _snapshot().journal:
		if entry.action_id in HANDOFF_OPENINGS:
			opening = entry
		elif entry.action_id == HANDOFF_COPY:
			copied = entry
	if opening.is_empty():
		return scroll
	var content := scroll.get_node("CaseNotesContent") as VBoxContainer
	var records := VBoxContainer.new()
	records.add_theme_constant_override("separation", 5)
	content.add_child(records)
	content.move_child(records, mini(3, content.get_child_count() - 1))
	var heading := "药铺回条 · " + str(opening.action_label)
	records.add_child(_make_label(heading, 15, TEAL, true, "HandoffRecordTitle"))
	for line: String in str(opening.message).split("\n", false):
		records.add_child(_make_label(line, 14, INK, true))
	if not copied.is_empty():
		records.add_child(_make_label("已校录 · " + _receipt_summary(copied), 14, TEAL, true, "HandoffCopyProgress"))
	return scroll
