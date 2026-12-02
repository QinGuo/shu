extends "res://addons/cultivation_mode/mountain_battle_mode_view.gd"

const JOURNAL_BUTTON := "JourneyJournalOpen"
const JOURNAL_RECEIPTS := {
	RiverSession.RETURN_TAG: "河畔遗签 · 亲还小满",
	RiverSession.LEAVE_TAG: "河畔遗签 · 留在行栈",
	MarkSession.EXPLAIN_MARK: "匾脚旧印 · 送回药铺",
	MarkSession.HOLD_MARK: "匾脚旧印 · 暂存街西",
}

var _journal_sheet: ColorRect
var _journal_paused_walker: Control
var _journal_prior_focus := Control.FOCUS_BEHAVIOR_INHERITED


func _build_header() -> PanelContainer:
	var header := super._build_header()
	if _view_mode != "game" or not _session is MarkSession:
		return header
	var button := _make_button("江湖志", JOURNAL_BUTTON, _open_journey_journal, not _journal_available())
	button.custom_minimum_size.x = 77
	button.focus_mode = Control.FOCUS_ALL
	var row := _panel_body(header).get_node("HeaderTopRow")
	row.add_child(button)
	row.move_child(button, row.get_node("SwitchPackButton").get_index())
	return header


func _journal_available() -> bool:
	return _snapshot().phase in ["ready", "result"] and _confirmation.is_empty() and not _input_busy


func _open_journey_journal() -> void:
	if is_instance_valid(_journal_sheet) or not _journal_available():
		return
	if is_instance_valid(_town_walker) and _town_walker.is_processing():
		_journal_paused_walker = _town_walker
		_journal_paused_walker.set_process(false)
	_journal_prior_focus = _body_margin.focus_behavior_recursive
	_body_margin.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	_journal_sheet = ColorRect.new()
	_journal_sheet.color = Color("#263b32c9")
	_journal_sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	_journal_sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.add_child(_journal_sheet)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_journal_sheet.add_child(center)
	var paper := PanelContainer.new()
	paper.name = "JourneyJournalSheet"
	paper.custom_minimum_size = Vector2(1060, 510)
	paper.add_theme_stylebox_override("panel", _panel_style(PAPER_LIGHT, TEAL, 9, 2, 24))
	center.add_child(paper)
	_register_control(paper)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 18)
	paper.add_child(page)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 16)
	page.add_child(heading)
	var title := _make_label("江湖志", 32, INK, false)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	heading.add_child(_make_label(_clock_and_location_text(), 17, TEAL, false))
	var close := _make_button("合上", "JourneyJournalClose", _close_journey_journal)
	close.custom_minimum_size = Vector2(92, 48)
	close.focus_mode = Control.FOCUS_ALL
	heading.add_child(close)
	var spread := HBoxContainer.new()
	spread.add_theme_constant_override("separation", 16)
	spread.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(spread)
	var state := _snapshot()
	_fill_journal_leads(_journal_page(spread, "待续"), state)
	_fill_journal_records(_journal_page(spread, "已记"), state)
	close.grab_focus()


func _journal_page(spread: HBoxContainer, title: String) -> VBoxContainer:
	var panel := _titled_panel(title, "JourneyJournal" + str(spread.get_child_count()))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spread.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel_body(panel).add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)
	return content


func _fill_journal_leads(content: VBoxContainer, state: Dictionary) -> void:
	var town := _town_scene()
	var river := _river_tag_route(state)
	var tag_stage := (_session as RiverSession).tag_stage()
	if not river.is_empty() and (town or tag_stage != "offer"):
		var card := _journal_entry(content, "河畔遗签", river.hint, "JourneyLeadRiver")
		_add_journal_route(card, river.target, river.label, state)
		if tag_stage == "carried" and river.target == "zhou_xiaoman":
			_add_journal_route(card, "he_shouchuan", "去行栈代收", state)
	var mark := _tray_mark_route(state)
	if not mark.is_empty() and (town or state.flags.tray_mark_open):
		var note := _tray_mark_note(state.flags)
		var hint: String = "罗松年在街西等人来认旧匾。" if note.is_empty() else note.trim_prefix("匾脚旧印 · ")
		if not town or state.phase != "ready":
			hint += "\n下一步 · " + mark[1]
		var card := _journal_entry(content, "匾脚旧印", hint, "JourneyLeadMark")
		_add_journal_route(card, mark[0], mark[1], state)
	if state.flags.empty_tray_carried and not state.flags.empty_tray_returned:
		var card := _journal_entry(content, "空竹匾", "空匾在身上。送到街西罗松年的摊子。", "JourneyLeadTray")
		_add_journal_route(card, "luo_songnian", "去罗松年处还匾", state)
	elif state.flags.empty_tray_returned and not state.flags.journey_home_recorded:
		var card := _journal_entry(content, "归廊记行", "空匾已经送到。回听雨廊找叶知闲记下这一程。", "JourneyLeadHome")
		_add_journal_route(card, "mountain_exit", "沿石阶返山", state)
	if content.get_child_count() == 0:
		if town:
			var route := _town_route_plan(state)
			var card := _journal_entry(content, "街巷指路", route.hint, "JourneyLeadTown")
			if route.has("target"):
				_add_journal_route(card, route.target, route.label, state)
		else:
			content.add_child(_make_label("眼下没有待续的街坊差事。", 18, MUTED_INK))
	elif not town and (content.has_node("JourneyLeadRiver") or content.has_node("JourneyLeadMark")
			or content.has_node("JourneyLeadTray")):
		content.add_child(_make_label("到集镇后，可从这里走到约定的去处。", 16, MUTED_INK))


func _fill_journal_records(content: VBoxContainer, state: Dictionary) -> void:
	for index in range(state.journal.size() - 1, -1, -1):
		var entry: Dictionary = state.journal[index]
		if JOURNAL_RECEIPTS.has(entry.action_id):
			_journal_entry(content, JOURNAL_RECEIPTS[entry.action_id],
				_clock_position_text(entry.before, true) + "\n" + str(entry.message), "JourneyReceipt_" + entry.action_id)
	var record := _journey_record()
	if not record.is_empty():
		var detail := _journey_detail(record)
		var text := _clock_position_text(record.time, true) + "\n" + str(record.summary)
		if not detail.is_empty():
			text += "\n" + detail
		_journal_entry(content, "归廊记行 · " + str(record.title), text, "JourneyReceiptHome")
	if content.get_child_count() == 0:
		content.add_child(_make_label("还没有落笔的行旅。", 18, MUTED_INK))


func _journal_entry(content: VBoxContainer, title: String, description: String, id: String) -> VBoxContainer:
	var card := VBoxContainer.new()
	card.name = id
	card.add_theme_constant_override("separation", 5)
	content.add_child(card)
	card.add_child(_make_label(title, 19, TEAL))
	card.add_child(_make_label(description, 17, INK, true, id + "Text"))
	return card


func _add_journal_route(card: VBoxContainer, id: String, label: String, state: Dictionary) -> void:
	if not _town_scene() or state.phase != "ready":
		return
	var button := _make_button(label, "JourneyRoute_" + id, _follow_journal_route.bind(id))
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size.y = 44
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.add_child(button)


func _follow_journal_route(id: String) -> void:
	_close_journey_journal()
	if _journal_available() and _snapshot().phase == "ready" and _town_scene():
		_walk_town_route(id)


func _close_journey_journal(restore_focus: bool = true) -> void:
	if not is_instance_valid(_journal_sheet):
		return
	_journal_sheet.hide()
	_journal_sheet.queue_free()
	_journal_sheet = null
	_body_margin.focus_behavior_recursive = _journal_prior_focus
	if is_instance_valid(_journal_paused_walker):
		_journal_paused_walker.set_process(true)
	_journal_paused_walker = null
	if restore_focus:
		var button := ui_control(JOURNAL_BUTTON)
		if is_instance_valid(button):
			button.grab_focus()


func _render() -> void:
	_close_journey_journal(false)
	super._render()


func _input(event: InputEvent) -> void:
	if not is_instance_valid(_journal_sheet):
		super._input(event)
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_close_journey_journal()
		get_viewport().set_input_as_handled()
