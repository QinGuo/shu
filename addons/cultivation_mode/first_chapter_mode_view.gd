extends "res://addons/cultivation_mode/bridge_lesson_mode_view.gd"

const CHAPTER_PACK := "shu_partner_opening"
const CHAPTER_PACKS := ["shu_partner_opening", "shu_chapter1"]
const CHAPTER_TITLE := "初次下山"

var _show_all_chapters := false


func _is_chapter_pack(pack: Dictionary) -> bool:
	return str(pack.get("id", "")) in CHAPTER_PACKS


func _chapter_display_title(pack: Dictionary) -> String:
	return str(pack.get("chapter_title", CHAPTER_TITLE))


func _current_title() -> String:
	return "蜀 · " + _chapter_display_title(_current_pack()) if _is_chapter_pack(_current_pack()) else super._current_title()


func _build_header() -> PanelContainer:
	var header := super._build_header()
	if _view_mode == "game" and _is_chapter_pack(_current_pack()):
		header.find_child("HeaderContext", true, false).hide()
	elif _view_mode == "library" and not _featured_pack().is_empty():
		header.find_child("HeaderContext", true, false).hide()
		(header.find_child("HeaderTitle", true, false) as Label).text = "篇章" if _show_all_chapters else "蜀"
		if _show_all_chapters:
			var back := _make_button("返回" + _chapter_display_title(_featured_pack()), "ReturnToFirstChapter", _open_chapter_catalog.bind(false), not _confirmation.is_empty())
			back.focus_mode = Control.FOCUS_ALL
			_panel_body(header).get_node("HeaderTopRow").add_child(back)
		else:
			header.find_child("StatusLabel", true, false).visible = _status_is_error
			header.custom_minimum_size.y = 0
	return header


func _featured_pack() -> Dictionary:
	if _catalog.is_empty() or not _catalog[0].get("ok", false):
		return {}
	var pack: Dictionary = _catalog[0].pack
	return pack if _is_chapter_pack(pack) else {}


func _build_library_view() -> Control:
	var pack := _featured_pack()
	if _show_all_chapters or pack.is_empty():
		var catalog := super._build_library_view()
		if _show_all_chapters:
			catalog.get_node("LibraryIntro").hide()
		return catalog
	var page := VBoxContainer.new()
	page.name = "LibraryView"
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 14)
	if not _confirmation.is_empty():
		page.add_child(_build_confirmation_panel("LibraryConfirmation"))
	var spread := HBoxContainer.new()
	spread.name = "FirstChapterCover"
	spread.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spread.add_theme_constant_override("separation", 20)
	page.add_child(spread)
	_register_control(spread)

	var art := TextureRect.new()
	var scene: Dictionary = pack.scenes[pack.initial_scene]
	art.texture = load(str(scene.background)) as Texture2D
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spread.add_child(art)
	spread.add_child(_build_chapter_actions(pack))
	return page


func _build_chapter_actions(pack: Dictionary) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "FirstChapterActions"
	panel.custom_minimum_size.x = 424
	panel.add_theme_stylebox_override("panel", _panel_style(PAPER_LIGHT, BORDER, 6, 1, 28))
	_register_control(panel)
	var copy := VBoxContainer.new()
	copy.add_theme_constant_override("separation", 12)
	panel.add_child(copy)
	copy.add_child(_make_label(_chapter_display_title(pack), 44, INK, false, "FirstChapterTitle"))
	copy.add_child(_make_label("叶知闲在听雨廊等江砚秋。\n下山前可去后山练剑。\n赶在药铺收簿前到集镇，可帮忙验货。", 20, INK))
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	copy.add_child(space)

	var save: Dictionary = _store.describe(pack)
	var can_continue: bool = save.available
	var locked := not _confirmation.is_empty()
	var start := _make_button("开始新局", "PackStartButton_0", _request_pack_start.bind(0), locked)
	var buttons: Array[Button] = [start]
	if can_continue:
		buttons.push_front(_make_button("继续首程", "PackContinueButton_0", _request_pack_continue.bind(0), locked))
	for button: Button in buttons:
		button.custom_minimum_size.y = 57
		button.focus_mode = Control.FOCUS_ALL
		copy.add_child(button)
	if not locked:
		var primary: Button = buttons.front()
		_emphasize_chapter_button(primary)
		primary.call_deferred("grab_focus")
	if can_continue or save.message != "尚无本机存档":
		copy.add_child(_make_label(str(save.message), 15, MUTED_INK, true, "FirstChapterSave"))
	if _catalog.size() > 1:
		var other := _make_button("其他篇章", "FirstChapterCatalog", _open_chapter_catalog.bind(true), locked)
		other.focus_mode = Control.FOCUS_ALL
		copy.add_child(other)
	return panel


func _emphasize_chapter_button(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _panel_style(Color("#365c51"), Color("#365c51"), 5, 1, 8))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#294f44"), Color("#294f44"), 5, 1, 8))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#213f37"), Color("#213f37"), 5, 1, 8))
	button.add_theme_stylebox_override("focus", _panel_style(Color.TRANSPARENT, Color("#c7a373"), 5, 2, 8))
	for color: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(color, PAPER_LIGHT)


func _show_library() -> void:
	_show_all_chapters = false
	super._show_library()


func _open_chapter_catalog(show_all: bool) -> void:
	if not _confirmation.is_empty() or _input_busy:
		return
	_show_all_chapters = show_all
	_render()


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	var title := parent.get_node_or_null("JourneyHomeResultTitle") as Label
	if title != null and _is_chapter_pack(_current_pack()):
		title.text = _chapter_display_title(_current_pack()) + " · 已记入江湖志"


func _fill_journal_leads(content: VBoxContainer, state: Dictionary) -> void:
	super._fill_journal_leads(content, state)
	var session := _session as MorningLessonSession
	if session == null or not _is_chapter_pack(_current_pack()) or state.flags.morning_lesson_done:
		return
	var day := session.lesson_day()
	if day == 0:
		return
	var text := "第 %d 日起，回听雨廊向叶知闲请教。定桩或活步可择其一。" % day
	if int(state.day) >= day:
		text = "请叶知闲指点定桩或活步。"
		if state.scene != "tingyu_corridor":
			text = "回听雨廊向叶知闲请教。定桩或活步可择其一。"
	if content.get_child_count() == 1 and content.get_child(0) is Label:
		content.get_child(0).queue_free()
	var card := _journal_entry(content, "次日晨课", text, "FirstChapterMorning")
	content.move_child(card, 0)
	var available: bool = session.available_actions().any(func(action: Dictionary) -> bool:
		return action.id == MorningLessonSession.OPEN_LESSON and action.enabled)
	if available:
		var open := _make_button("向叶知闲请教", "FirstChapterMorningOpen", _start_morning_from_journal.bind(int(state.revision)))
		open.focus_mode = Control.FOCUS_ALL
		card.add_child(open)


func _start_morning_from_journal(revision: int) -> void:
	if not is_instance_valid(_journal_sheet) or not _journal_available() or int(_snapshot().revision) != revision:
		return
	_close_journey_journal(false)
	_run_action(MorningLessonSession.OPEN_LESSON)
