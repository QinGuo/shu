extends "res://addons/cultivation_mode/morning_lesson_mode_view.gd"

const DawnSession := preload("res://addons/cultivation_mode/dawn_rest_session.gd")
const DAWN_BUTTON := "RestToDawn"
const DAWN_CONFIRM := "rest_to_dawn"


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("morning_lesson"):
		return super._create_session(pack)
	var session := DawnSession.new()
	session.swordbook_training = _swordbook
	return session


func _build_action_column() -> Control:
	var column := super._build_action_column()
	var session := _session as DawnSession
	if session == null:
		return column
	var preview := session.dawn_rest_preview()
	var rest := column.find_child("ActionButton_" + DawnSession.REST, true, false)
	if preview.is_empty() or rest == null:
		return column
	var label := "歇至明早\n余下 %d%s · 精力 %d → %d" % [
		preview.duration, _clock_unit(), preview.energy_before, preview.energy_after]
	var button := _make_button(label, DAWN_BUTTON, _request_dawn_rest, not _confirmation.is_empty() or _input_busy)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.custom_minimum_size.y = 72
	button.focus_mode = Control.FOCUS_ALL
	var list := rest.get_parent()
	list.add_child(button)
	list.move_child(button, rest.get_index() + 1)
	return column


func _request_dawn_rest(from_journey := false) -> void:
	var session := _session as DawnSession
	if session == null or not _confirmation.is_empty() or _input_busy:
		return
	var preview := session.dawn_rest_preview(from_journey)
	if preview.is_empty():
		return
	var state := _snapshot()
	var message := "用完今天余下 %d%s，歇到%s。\n精力 %d → %d。" % [
		preview.duration, _clock_unit(), _clock_position_text(preview.after, true),
		preview.energy_before, preview.energy_after]
	if _dawn_misses_delivery(state, preview.after):
		message += "\n现在下山仍赶得上药铺验货。歇过明早，药铺已收簿。"
	_confirmation = {"mode": DAWN_CONFIRM, "run_id": state.run_id, "revision": int(state.revision),
		"message": message, "from_journey": from_journey}
	_render()


func _build_confirmation_panel(node_name: String) -> PanelContainer:
	var panel := super._build_confirmation_panel(node_name)
	if _confirmation.get("mode") == DAWN_CONFIRM:
		var accept := panel.find_child("ConfirmAcceptButton", true, false) as Button
		accept.text = "歇至明早"
		accept.focus_mode = Control.FOCUS_ALL
		var cancel := panel.find_child("ConfirmCancelButton", true, false) as Button
		cancel.text = "继续今日"
		cancel.focus_mode = Control.FOCUS_ALL
	return panel


func _accept_confirmation() -> void:
	if _confirmation.get("mode") != DAWN_CONFIRM:
		super._accept_confirmation()
		return
	var session := _session as DawnSession
	if session == null or _input_busy:
		return
	var request := _confirmation
	_confirmation = {}
	var result := session.rest_to_dawn(request.run_id, request.revision, request.get("from_journey", false))
	_set_status("晨光已到。" if result.ok else str(result.reason), not result.ok)
	_render()


func _input(event: InputEvent) -> void:
	if _confirmation.get("mode") == DAWN_CONFIRM and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_cancel_confirmation()
		get_viewport().set_input_as_handled()
		return
	super._input(event)


func _dawn_misses_delivery(state: Dictionary, tomorrow: Dictionary) -> bool:
	if not _has_case():
		return false
	var window: Dictionary = _encounter().event_window
	if state.flags.get(window.resolved_flag, false):
		return false
	var actions: Dictionary = _current_pack().actions
	var travel := int(actions[_journal_content.travel_action].duration)
	if state.scene == "back_mountain":
		travel += int(actions.return_to_corridor.duration)
	var now: Dictionary = _session.forecast_time(int(state.day), int(state.slot), travel)
	var then: Dictionary = _session.forecast_time(int(tomorrow.day), int(tomorrow.slot), travel)
	return _route_walks.window_position(now, window) != WalksContract.WindowPosition.AFTER \
		and _route_walks.window_position(then, window) == WalksContract.WindowPosition.AFTER


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	var session := _session as DawnSession
	var receipt := session.last_dawn_receipt() if session != null else {}
	if receipt.is_empty():
		super._build_result_content(parent, state)
		return
	var recap := session.day_recap(int(receipt.before.day))
	parent.add_child(_make_label("第 %d 日 · 晨起" % int(state.day), 18, CINNABAR, false, "DawnTitle"))
	parent.add_child(_make_label(_receipt_summary(receipt), 15, TEAL, true, "DawnReceipt"))
	var growth := _stat_changes_text(recap.growth, true)
	if growth != "无":
		parent.add_child(_make_label("昨日修习 · " + growth, 15, INK, true, "DawnGrowth"))
	var highlights: PackedStringArray = recap.highlights
	if not highlights.is_empty():
		var activities := "、".join(highlights.slice(0, 4))
		parent.add_child(_make_label("昨日行止 · " + activities + ("等" if highlights.size() > 4 else ""),
			14, MUTED_INK, true, "DawnHighlights"))
	var next := _dawn_opportunities(session, state)
	if not next.is_empty():
		parent.add_child(_make_label(next, 15, TEAL, true, "DawnOpportunity"))
	var done := _make_button("开始今日行程", "ResultContinueButton", _acknowledge_result)
	parent.add_child(done)


func _dawn_opportunities(session: DawnSession, state: Dictionary) -> String:
	if session.lesson_day() > 0 and int(state.day) >= session.lesson_day() and not state.flags.morning_lesson_done:
		return "今日可学晨课 · 听雨廊"
	if session.relay_status(int(state.day)) == "ready":
		return "今日可补运 · 集镇交运木牌"
	return ""
