extends "res://addons/cultivation_mode/street_hours_mode_view.gd"

const COUNTER_EVENT := "herb_delivery"
const SORT_ACTION := "herb_delivery_sort"
const REVIEW_ACTION := "herb_delivery_review"
const CLUE_LEADS := {
	"street_sign": {"empty": "到街口看木牌上的小字。", "route": "去看街口木牌"},
	"luo_songnian": {"empty": "到街西看看罗松年手里的匾。", "route": "去问罗松年"},
}


func _at_counter(event: Dictionary) -> bool:
	return _current_pack().has("journey_home") and event.get("event_id") == COUNTER_EVENT


func _show_choice_cancel(event_view: Dictionary) -> bool:
	return not _at_counter(event_view) and super._show_choice_cancel(event_view)


func _sync_responsive_sizes() -> void:
	super._sync_responsive_sizes()
	if not _town_scene() or not is_instance_valid(_scene_panel):
		return
	var event: Dictionary = _session.call("event_view")
	if event.get("type") == "choice" and (_at_counter(event) or ui_control("CounterStudyDeadline") != null):
		# Reserve room for the paired papers and all three actions in the short window.
		_scene_panel.custom_minimum_size.y = minf(_scene_panel.custom_minimum_size.y, 310.0)


func _build_choice_prompt(parent: VBoxContainer, event_view: Dictionary) -> void:
	if not _at_counter(event_view):
		super._build_choice_prompt(parent, event_view)
		if _current_pack().has("journey_home") and event_view.get("event_id") == "bookstall_notes":
			_build_book_deadline(parent)
		return
	var state := _snapshot()
	parent.add_child(_make_label(str(event_view.text).get_slice("\n", 0), 16, INK, true))
	var sheets := HBoxContainer.new()
	sheets.add_theme_constant_override("separation", 8)
	parent.add_child(sheets)
	var receipts := _case_receipts(state)
	var complete := true
	for clue: Dictionary in _journal_content.clues:
		var id: String = clue.marker
		var marker := _route_walks.interaction(_current_pack(), id)
		var reading := _read_clue(marker, clue, receipts)
		complete = complete and not reading.is_empty()
		sheets.add_child(_clue_sheet(id, str(marker.label), reading))
	if complete:
		parent.add_child(_make_label(_journal_content.labels.inference_text, 15, TEAL, true, "CounterInference"))
	var needed := _required_understanding()
	if int(state.stats.understanding) < needed:
		var text := "按记号分装需理解 %d。当前 %d，可向师父请教或在书铺校记。" % [needed, int(state.stats.understanding)]
		if not _book_fits(state, _encounter().event_window, needed):
			text = "当前理解 %d，还差 %d。书铺校记已赶不上今日收簿，可先逐匾复核。" % [
				int(state.stats.understanding), needed - int(state.stats.understanding)]
		parent.add_child(_make_label(text, 14, MUTED_INK, true, "CounterUnderstanding"))


func _clue_sheet(id: String, title: String, reading: String) -> Control:
	var sheet := PanelContainer.new()
	sheet.name = "CounterSheet_" + id
	sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sheet.add_theme_stylebox_override("panel", _panel_style(Color("#efe5cf"), Color("#b9a685"), 4, 1, 8))
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 3)
	sheet.add_child(content)
	content.add_child(_make_label(title, 15, TEAL, false))
	var text := reading if not reading.is_empty() else str(CLUE_LEADS.get(id, {}).get("empty", "待查看。"))
	content.add_child(_make_label(text, 15, INK if not reading.is_empty() else MUTED_INK, true, "CounterText_" + id))
	return sheet


func _read_clue(marker: Dictionary, clue: Dictionary, receipts: Dictionary) -> String:
	var reading: Dictionary = receipts.get(marker.action, {})
	return str(reading.get("message", "")).get_slice("\n", int(clue.line))


func _choice_option_label(option: Dictionary) -> String:
	var action_id := str(option.get("action", ""))
	if not _current_pack().has("journey_home") or action_id not in [REVIEW_ACTION, SORT_ACTION]:
		return super._choice_option_label(option)
	var action: Dictionary = _current_pack().actions[action_id]
	if int(action.duration) == 0:
		return str(action.label) + "\n当场交还一匾"
	var state := _snapshot()
	var end := _finish_at(state, action)
	return "%s\n%d%s · 至%s" % [action.label, int(action.duration), _clock_unit(),
		_clock_position_text(end, int(end.day) != int(state.day))]


func _town_route_plan(state: Dictionary) -> Dictionary:
	var plan := super._town_route_plan(state)
	if not _current_pack().has("journey_home") or plan.get("target") != "su_ahe":
		return plan
	var window: Dictionary = _encounter().event_window
	if _route_walks.window_position(state, window) != WalksContract.WindowPosition.OPEN or state.flags.get(window.resolved_flag, false):
		return plan
	if not _asked_to_look(state):
		return plan
	var receipts := _case_receipts(state)
	for clue: Dictionary in _journal_content.clues:
		var marker := _route_walks.interaction(_current_pack(), str(clue.marker))
		if _read_clue(marker, clue, receipts).is_empty():
			var lead: Dictionary = CLUE_LEADS[clue.marker]
			return {"hint": lead.empty, "target": clue.marker, "label": lead.route}
	var needed := _required_understanding()
	if int(state.stats.understanding) >= needed:
		plan.hint = "两份线索已齐，可回药铺对照。"
	elif _book_fits(state, window, needed):
		return {"hint": "两份线索已齐。去书铺校记，凑足理解还能赶回验货。",
			"target": "liu_zhiheng", "label": "去书铺校记"}
	else:
		plan.hint = "理解尚欠，校记后赶不上收簿。可回药铺逐匾复核。"
	return plan


func _asked_to_look(state: Dictionary) -> bool:
	return (state.journal as Array).any(func(receipt: Dictionary) -> bool:
		return receipt.get("event_id") == COUNTER_EVENT and receipt.get("option_id") == "visit_street")


func _required_understanding() -> int:
	return int(_current_pack().actions[SORT_ACTION].conditions.stats_gte.understanding)


func _book_fits(state: Dictionary, window: Dictionary, needed: int) -> bool:
	var pack := _current_pack()
	var clerk := _route_walks.interaction(pack, "liu_zhiheng")
	if _route_walks.action_for(pack, state, clerk) != BOOKSTALL_OPEN:
		return false
	for id: String in BOOKSTALL_OUTCOMES:
		var action: Dictionary = pack.actions[id]
		if int(state.stats.understanding) + int(action.gains.get("understanding", 0)) < needed:
			continue
		var time := _finish_at(state, action)
		if _route_walks.window_position(time, window) == WalksContract.WindowPosition.OPEN:
			return true
	return false


func _build_book_deadline(parent: VBoxContainer) -> void:
	var state := _snapshot()
	var window: Dictionary = _encounter().event_window
	if state.flags.get(window.resolved_flag, false) or not _asked_to_look(state):
		return
	if _route_walks.window_position(state, window) != WalksContract.WindowPosition.OPEN:
		return
	var pack := _current_pack()
	var arrivals := PackedStringArray()
	for id: String in [BOOKSTALL_OUTCOMES[0], BOOKSTALL_OUTCOMES[1]]:
		var action: Dictionary = pack.actions[id]
		var end := _finish_at(state, action)
		var status := "仍可验货" if _route_walks.window_position(end, window) == WalksContract.WindowPosition.OPEN else "药铺已收簿"
		arrivals.append("%d%s至%s，%s" % [int(action.duration), _clock_unit(),
			_clock_position_text(end, int(end.day) != int(state.day)), status])
	parent.add_child(_make_label("药铺时辰 · " + "。".join(arrivals) + "。", 14, TEAL, true, "CounterStudyDeadline"))


func _finish_at(state: Dictionary, action: Dictionary) -> Dictionary:
	return _session.forecast_time(int(state.day), int(state.slot), int(action.duration))


func _bridge_offer(state: Dictionary) -> Dictionary:
	var offer := super._bridge_offer(state)
	if _current_pack().has("journey_home") and offer.get("action") == SparringSession.ESCORT_START:
		offer.hint = (_session as SparringSession).escort_briefing()
	return offer
