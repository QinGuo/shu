extends "res://addons/cultivation_mode/dawn_rest_mode_view.gd"

const RiverLoader := preload("res://addons/cultivation_mode/river_tag_pack_loader.gd")
const RiverSession := preload("res://addons/cultivation_mode/river_tag_session.gd")
const RiverWalker := preload("res://addons/cultivation_mode/river_tag_walker.gd")


func _chapter_loader() -> RefCounted:
	return RiverLoader.new()


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("river_tag"):
		return super._create_session(pack)
	var session := RiverSession.new()
	session.swordbook_training = _swordbook
	return session


func _create_town_walker() -> Control:
	return RiverWalker.new() if _session is RiverSession else super._create_town_walker()


func _town_route_plan(state: Dictionary) -> Dictionary:
	var route := _river_tag_route(state)
	return super._town_route_plan(state) if route.is_empty() else route


func _river_tag_route(state: Dictionary) -> Dictionary:
	var session := _session as RiverSession
	if session != null:
		match session.tag_stage():
			"offer":
				return {"hint": "茶摊掌柜拾到了一枚木签。", "target": "tea_seller", "label": "去茶棚问木签"}
			"carried":
				if session.tag_counter_open(int(state.slot)):
					return {"hint": "北巷午时点完这一批货。可找小满认签，也可托何掌柜代收。",
						"target": "zhou_xiaoman", "label": "去北巷找小满"}
				var before_opening := int(state.slot) < int(_current_pack().river_tag.first_slot)
				var opening := "今日辰时" if before_opening else "明日辰时"
				return {"hint": "北巷未在点货。行栈可代收，也可等%s再来。" % opening,
					"target": "he_shouchuan", "label": "去行栈找何守川"}
			"returned":
				if not state.counts.has("recall_river_tag_zhou"):
					return {"hint": "小满已经收回木签。茶棚有他捎来的话。", "target": "tea_seller", "label": "回茶棚听回话"}
			"inn":
				if not state.counts.has("recall_river_tag_inn"):
					return {"hint": "木签已留在行栈，等小满来取。", "target": "tea_seller", "label": "回茶棚捎句话"}
	return {}


func _build_town_help_panel() -> PanelContainer:
	var panel := super._build_town_help_panel()
	var session := _session as RiverSession
	var state := _snapshot()
	if session == null or session.tag_stage() != "carried" or not session.tag_counter_open(int(state.slot)):
		return panel
	var content := _panel_body(panel)
	var locked: bool = state.phase != "ready" or not _confirmation.is_empty() or _input_busy
	var alternate := _town_route_button("he_shouchuan", "去行栈代收", locked)
	content.add_child(alternate)
	content.move_child(alternate, _town_feedback.get_index())
	return panel


func _show_choice_cancel(event_view: Dictionary) -> bool:
	return event_view.get("event_id") not in RiverSession.TAG_EVENTS and super._show_choice_cancel(event_view)


func _choice_option_label(option: Dictionary) -> String:
	var label := super._choice_option_label(option)
	if option.get("action") in [RiverSession.TAKE_TAG, RiverSession.LEAVE_TAG] and option.has("forecast"):
		if int(option.forecast.duration) == 0 and option.forecast.stats.is_empty():
			return label + "\n不花时辰"
	return label


func _build_case_notes() -> ScrollContainer:
	var notes := super._build_case_notes()
	var session := _session as RiverSession
	if session == null or session.tag_stage() in ["", "offer"]:
		return notes
	var text := "木签在身上。北巷辰时至午时点货，何守川也能代收。"
	if session.tag_stage() == "returned":
		text = "木签已交还周小满，同他点清了货件。"
	elif session.tag_stage() == "inn":
		text = "木签留在何守川手边，等小满来行栈领。"
	var entry := _make_label("河畔遗签\n" + text, 14, TEAL, true, "RiverTagJournal")
	var content := notes.get_node("CaseNotesContent")
	content.add_child(entry)
	content.move_child(entry, 2)
	return notes
