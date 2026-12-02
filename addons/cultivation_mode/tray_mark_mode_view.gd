extends "res://addons/cultivation_mode/companion_handoff_mode_view.gd"

const MarkLoader := preload("res://addons/cultivation_mode/tray_mark_pack_loader.gd")
const MarkSession := preload("res://addons/cultivation_mode/tray_mark_session.gd")
const MarkWalker := preload("res://addons/cultivation_mode/tray_mark_walker.gd")
const MARK_ROUTE := {"offer": ["luo_songnian", "问罗松年旧匾"], "board": ["street_sign", "看街口借匾记"],
	"ask_ahe": ["su_ahe", "问苏阿禾匾脚印"], "decision": ["luo_songnian", "同罗松年商量旧匾"],
	"held": ["luo_songnian", "回街西看留匾纸条"], "explained": ["su_ahe", "回药铺看新记法"]}


func _chapter_loader() -> RefCounted:
	return MarkLoader.new()


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("tray_mark"):
		return super._create_session(pack)
	var session := MarkSession.new()
	session.swordbook_training = _swordbook
	return session


func _create_town_walker() -> Control:
	return MarkWalker.new() if _session is MarkSession else super._create_town_walker()


func _build_town_help_panel() -> PanelContainer:
	var panel := super._build_town_help_panel()
	var state := _snapshot()
	var next := _tray_mark_route(state)
	if not next.is_empty():
		var locked: bool = state.phase != "ready" or not _confirmation.is_empty() or _input_busy
		var button := _town_route_button(next[0], next[1], locked)
		var content := _panel_body(panel)
		content.add_child(button)
		content.move_child(button, _town_feedback.get_index())
	return panel


func _tray_mark_route(state: Dictionary) -> Array:
	var session := _session as MarkSession
	if session == null or state.flags.tray_mark_revisited:
		return []
	return MARK_ROUTE.get(session.mark_progress(), [])


func _show_choice_cancel(event_view: Dictionary) -> bool:
	return event_view.get("event_id") != MarkSession.MARK_EVENT and super._show_choice_cancel(event_view)


func _build_case_notes() -> ScrollContainer:
	var notes := super._build_case_notes()
	var text := _tray_mark_note(_snapshot().flags)
	if not text.is_empty():
		var content := notes.get_node("CaseNotesContent")
		var clue := _make_label(text, 14, TEAL, true, "TrayMarkJournal")
		content.add_child(clue)
		content.move_child(clue, 2)
	return notes


func _build_journal_panel() -> PanelContainer:
	var panel := super._build_journal_panel()
	var text := _tray_mark_note(_snapshot().flags)
	if _town_scene() and not text.is_empty():
		var body := _panel_body(panel)
		var clue := _make_label(text, 14, TEAL, true, "TrayMarkJournal")
		body.add_child(clue)
		body.move_child(clue, body.get_node("JournalScroll").get_index())
	return panel


func _tray_mark_note(flags: Dictionary) -> String:
	if not flags.get("tray_mark_open", false):
		return ""
	var lines := PackedStringArray(["匾脚旧印 · 去处待议"])
	if flags.tray_mark_resolved:
		lines[0] = "匾脚旧印 · 送回药铺" if flags.tray_mark_explained else "匾脚旧印 · 暂存街西"
	if flags.tray_mark_board:
		lines.append("木牌 · 茶棚借印是两道等长刻纹")
	if flags.tray_mark_ahe:
		lines.append("苏阿禾 · 补竹处另有一道短横")
	return "\n".join(lines)
