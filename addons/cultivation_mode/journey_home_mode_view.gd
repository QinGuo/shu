extends "res://addons/cultivation_mode/sword_manual_mode_view.gd"

const JourneySession := preload("res://addons/cultivation_mode/journey_home_session.gd")


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("journey_home"):
		return super._create_session(pack)
	var session := JourneySession.new()
	session.swordbook_training = _swordbook
	return session


func _build_scene_column() -> Control:
	var scene_column := super._build_scene_column()
	var state := _snapshot()
	if state.scene == "tingyu_corridor" and _has_case():
		var window: Dictionary = _encounter().event_window
		if state.flags.herb_delivery_done or _route_walks.window_position(state, window) == WalksContract.WindowPosition.AFTER:
			_scene_description.text = "叶知闲在廊下歇坐。循石阶下山要一时辰。"
	return scene_column


func _town_route_plan(state: Dictionary) -> Dictionary:
	var plan := super._town_route_plan(state)
	if state.flags.get("empty_tray_returned", false) and not state.flags.get("journey_home_recorded", true):
		plan.hint += "返山后可向师父记下这一程。"
	return plan


func _show_choice_cancel(event_view: Dictionary) -> bool:
	return event_view.get("event_id") not in JourneySession.EVENTS and super._show_choice_cancel(event_view)


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	if state.last_result.get("action_id") != JourneySession.INSCRIBE:
		super._build_result_content(parent, state)
		return
	var record := _journey_record()
	parent.add_child(_make_label("这一程已记入江湖志", 20, CINNABAR, true, "JourneyHomeResultTitle"))
	var time := _clock_position_text(record.time, true)
	parent.add_child(_make_label(str(record.title) + " · " + time, 16, TEAL, true, "JourneyHomeResultRoute"))
	parent.add_child(_make_label(record.summary, 16, INK, true))
	var detail := _journey_detail(record)
	if not detail.is_empty():
		parent.add_child(_make_label(detail, 14, TEAL, true, "JourneyHomeResultDetail"))
	var done := _make_button("合上江湖志，继续修行", "ResultContinueButton", _acknowledge_result)
	done.custom_minimum_size.x = 200
	parent.add_child(done)


func _build_case_notes() -> ScrollContainer:
	var notes := super._build_case_notes()
	var record := _journey_record()
	if record.is_empty():
		return notes
	var body := notes.get_node("CaseNotesContent")
	var entry := VBoxContainer.new()
	entry.name = "JourneyHomeRecord"
	entry.add_theme_constant_override("separation", 4)
	entry.add_child(_make_label("归廊记行 · " + str(record.title), 15, TEAL, true, "JourneyHomeTitle"))
	entry.add_child(_make_label(_clock_position_text(record.time, true), 14, MUTED_INK, true))
	entry.add_child(_make_label(record.summary, 14, INK, true))
	var detail := _journey_detail(record)
	if not detail.is_empty():
		entry.add_child(_make_label(detail, 14, TEAL, true))
	body.add_child(entry)
	body.move_child(entry, 2)
	_register_control(entry)
	return notes


func _journey_record() -> Dictionary:
	var session := _session as JourneySession
	return session.journey_record() if session != null else {}


func _journey_detail(record: Dictionary) -> String:
	var facts := PackedStringArray()
	if not str(record.handling).is_empty():
		facts.append(str(record.handling))
	if bool(record.brought_knot):
		facts.append("向罗松年学过扣绳")
	if not record.learned.is_empty():
		facts.append("练过" + "、".join(record.learned))
	return " · ".join(facts)
