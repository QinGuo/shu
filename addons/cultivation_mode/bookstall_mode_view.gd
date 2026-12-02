extends "res://addons/cultivation_mode/companion_mode_view.gd"

const BOOKSTALL_OPEN := "open_bookstall_notes"
const BOOKSTALL_OUTCOMES := ["bookstall_correct", "bookstall_copy", "bookstall_mistake"]


func _build_choice_prompt(parent: VBoxContainer, event_view: Dictionary) -> void:
	var records: Variant = event_view.get("records", [])
	if not records is Array or records.is_empty():
		super._build_choice_prompt(parent, event_view)
		return
	var prompt := str(event_view.text).split("\n", false, 1)
	parent.add_child(_make_label(prompt[0], 16, INK, true))
	var papers := HBoxContainer.new()
	papers.add_theme_constant_override("separation", 8)
	parent.add_child(papers)
	for text: String in records:
		var sheet := PanelContainer.new()
		sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sheet.add_theme_stylebox_override("panel", _panel_style(Color("#f2e8d3"), Color("#c2ae8d"), 4, 1, 7))
		sheet.add_child(_make_label(text, 17, INK, true))
		papers.add_child(sheet)
	if prompt.size() > 1:
		parent.add_child(_make_label(prompt[1], 15, MUTED_INK, true))


func _show_choice_cancel(event_view: Dictionary) -> bool:
	return event_view.get("event_id") != "bookstall_notes" and super._show_choice_cancel(event_view)


func _extra_journal_page() -> Dictionary:
	if not _current_pack().has("bookstall_notes"):
		return super._extra_journal_page()
	var panel := ScrollContainer.new()
	panel.name = "BookstallNotesScroll"
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_register_control(panel)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 7)
	panel.add_child(content)
	content.add_child(_make_label("书铺校记", 17, INK, true))
	var opening := {}
	var outcome := {}
	for receipt: Dictionary in _snapshot().journal:
		if receipt.action_id == BOOKSTALL_OPEN:
			opening = receipt
		elif receipt.action_id in BOOKSTALL_OUTCOMES:
			outcome = receipt
	if opening.is_empty():
		content.add_child(_make_label("走近柳知衡，看看案上的渡口存根。", 15, MUTED_INK, true))
	else:
		content.add_child(_make_label("渡口存根", 15, TEAL, true))
		var records := str(opening.message).split("\n", false)
		for line: String in records.slice(1, 3):
			content.add_child(_make_label(line, 15, INK, true))
		if not outcome.is_empty():
			content.add_child(_make_label(str(outcome.action_label), 15, TEAL, true, "BookstallProgress"))
			content.add_child(_make_label(_receipt_summary(outcome), 14, MUTED_INK, true))
			content.add_child(_make_label(str(outcome.message), 15, INK, true))
	return {"id": "BookstallNotesTab", "label": "书铺", "view": panel}
