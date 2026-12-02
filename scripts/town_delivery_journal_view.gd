extends "res://addons/cultivation_mode/town_hd2d_mode_view.gd"

const WalksContract = preload("res://addons/cultivation_mode/walks_contract.gd")
const JOURNAL_PATH := "res://games/shu_town_delivery/journal_ui.json"

var _journal_content: Dictionary = {}
var _journal_tab := "CaseNotesTab"


func _ready() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(JOURNAL_PATH))
	if data is Dictionary:
		_journal_content = data
	super._ready()


func _action_forecast_text(action: Dictionary, current_day: int) -> String:
	var preview := super._action_forecast_text(action, current_day)
	if not _has_case() or action.id != _journal_content.travel_action:
		return preview
	var state := _snapshot()
	var window: Dictionary = _encounter().event_window
	if state.flags.get(window.resolved_flag, false):
		return preview
	var labels: Dictionary = _journal_content.labels
	var arrival = WalksContract.new().window_position(action.forecast.time, window)
	var hints: Array = [labels.arrival_before, labels.arrival_open, labels.arrival_after]
	return preview + "\n" + str(hints[arrival])


func _build_journal_panel() -> PanelContainer:
	var panel := super._build_journal_panel()
	if not _has_case():
		return panel
	var body := _panel_body(panel)
	var history := body.get_node("JournalScroll") as ScrollContainer
	_register_control(history)
	body.get_child(0).hide()

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 5)
	body.add_child(tabs)
	body.move_child(tabs, 0)
	var notes := _build_case_notes()
	body.add_child(notes)

	var labels: Dictionary = _journal_content.labels
	var pages := {"CaseNotesTab": {"label": labels.case_tab, "view": notes}}
	var extra := _extra_journal_page()
	if not extra.is_empty():
		pages[extra.id] = extra
		body.add_child(extra.view)
	pages["ActionHistoryTab"] = {"label": labels.history_tab, "view": history}
	if not pages.has(_journal_tab):
		_journal_tab = "CaseNotesTab"
	for id: String in pages:
		var page: Dictionary = pages[id]
		var button := _make_button(page.label, id, _select_journal_page.bind(id, pages))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 36
		button.add_theme_font_size_override("font_size", 15)
		button.add_theme_color_override("font_disabled_color", TEAL)
		button.add_theme_stylebox_override("disabled", _panel_style(PAPER_LIGHT, TEAL, 5, 1, 7))
		tabs.add_child(button)
		page["button"] = button
	_select_journal_page(_journal_tab, pages)
	return panel


func _extra_journal_page() -> Dictionary:
	return {}


func _select_journal_page(id: String, pages: Dictionary) -> void:
	_journal_tab = id
	for page_id: String in pages:
		var page: Dictionary = pages[page_id]
		page.view.visible = page_id == id
		page.button.disabled = page_id == id


func _build_case_notes() -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.name = "CaseNotesScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_register_control(scroll)
	var body := VBoxContainer.new()
	body.name = "CaseNotesContent"
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 7)
	scroll.add_child(body)

	var pack := _current_pack()
	var state := _snapshot()
	var contract := WalksContract.new()
	var window: Dictionary = _encounter().event_window
	var labels: Dictionary = _journal_content.labels
	var resolved := bool(state.flags.get(window.resolved_flag, false))
	var time_position := contract.window_position(state, window)
	var positions: Array = [labels.before, labels.open, labels.after]
	var status := str(labels.resolved if resolved else positions[time_position])
	var event_id: String = pack.actions[window.action].event
	body.add_child(_make_label(pack.events[event_id].title, 17, INK, true))
	var opening := {"day": int(window.day), "slot": int(window.first_slot)}
	var closing := {"day": int(window.day), "slot": int(window.last_slot)}
	var hours: String = labels.time_range % [_clock_position_text(opening, true), _clock_position_text(closing, false)]
	var status_color := CINNABAR if not resolved and time_position == WalksContract.WindowPosition.AFTER else TEAL
	body.add_child(_make_label(hours + " · " + status, 14, status_color, true, "CaseWindowStatus"))

	var receipts := _case_receipts(state)
	for outcome: String in _journal_content.outcomes:
		var receipt: Dictionary = receipts.get(outcome, {})
		if not receipt.is_empty():
			body.add_child(_make_label("%s · %s" % [labels.outcome, receipt.action_label], 15, TEAL, true))
			body.add_child(_make_label(receipt.message, 15, INK, true))
			break

	body.add_child(_make_label(labels.evidence, 15, TEAL, false))
	var all_read := true
	for clue: Dictionary in _journal_content.clues:
		var marker: Dictionary = contract.interaction(pack, clue.marker)
		var reading: Dictionary = receipts.get(marker.action, {})
		if reading.is_empty():
			all_read = false
			body.add_child(_make_label("%s · %s" % [marker.label, labels.unread], 14, MUTED_INK, true))
			continue
		body.add_child(_make_label(marker.label, 15, INK, true))
		var message: String = reading.message
		body.add_child(_make_label(message.get_slice("\n", clue.line), 15, INK, true))
	if all_read:
		body.add_child(_make_label(labels.inference, 15, TEAL, false))
		body.add_child(_make_label(labels.inference_text, 15, INK, true))
	return scroll


func _case_receipts(state: Dictionary) -> Dictionary:
	var receipts := {}
	for entry: Dictionary in state.journal:
		receipts[entry.get("action_id", "")] = entry
	return receipts


func _has_case() -> bool:
	return (_current_pack().get("id", "") in _journal_content.get("pack_ids", [])
		and _encounter().has("event_window"))


func _encounter() -> Dictionary:
	return WalksContract.new().interaction(_current_pack(), _journal_content.encounter)
