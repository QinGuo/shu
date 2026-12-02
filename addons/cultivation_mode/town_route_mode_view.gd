extends "res://addons/cultivation_mode/animated_tactical_mode_view.gd"

const TownRoutesWalks := preload("res://addons/cultivation_mode/walks_contract.gd")
var _route_walks := TownRoutesWalks.new()


func _build_town_help_panel() -> PanelContainer:
	if not _current_pack().has("bookstall_notes"):
		return super._build_town_help_panel()
	var state := _snapshot()
	var plan := _town_route_plan(state)
	var panel := _titled_panel("街巷指路", "TownHelpPanel")
	var content := _panel_body(panel)
	content.add_theme_constant_override("separation", 5)
	content.add_child(_make_label(plan.hint, 15, TEAL, true, "TownRouteStatus"))
	var disabled := str(state.phase) != "ready" or not _confirmation.is_empty() or _input_busy
	if plan.has("target"):
		var primary := _town_route_button(plan.target, plan.label, disabled)
		primary.add_theme_stylebox_override("normal", _panel_style(Color("#e4eadc"), TEAL, 5, 1, 6))
		content.add_child(primary)
	var nearby := HBoxContainer.new()
	nearby.add_theme_constant_override("separation", 6)
	content.add_child(nearby)
	if not state.flags.bookstall_studied and plan.get("target") != "liu_zhiheng":
		nearby.add_child(_town_route_button("liu_zhiheng", "书铺校记", disabled))
	var exit := _route_walks.interaction(_current_pack(), "mountain_exit")
	nearby.add_child(_town_route_button("mountain_exit", exit.label, disabled))
	var feedback := "请先处理眼前的事。" if disabled else "点选去处，沿石路走近。"
	_town_feedback = _make_label(feedback, 14, MUTED_INK, true, "TownFeedback")
	content.add_child(_town_feedback)
	return panel


func _town_route_plan(state: Dictionary) -> Dictionary:
	var flags: Dictionary = state.flags
	var session := _session as SparringSession
	var offer := _bridge_offer(state)
	if offer.get("action") == SparringSession.RELAY_START:
		return {"hint": "补运已开，可到交运木牌问路。", "target": "bridge_post", "label": "去木牌补运"}
	if offer.get("action") == SparringSession.ESCORT_START:
		return {"hint": "药篓已验，可到交运木牌商量出发。", "target": "bridge_post", "label": "去交运木牌"}
	var relay := session.relay_status(int(state.day))
	if relay == "before_report" or (flags.escort_resolved and not flags.escort_reported):
		return {"hint": "沿石阶返山，向师傅复命。"}
	if relay == "wait_day":
		return {"hint": "第 %d 日起可到交运木牌补运。" % session.relay_day()}
	if relay in ["delivered", "closed"] and not flags.escort_relay_reported:
		return {"hint": "补运已有结果，可返山复命。"}
	if flags.herb_delivery_done:
		return {"hint": "药篓这桩事已有交代。"}
	var item := _route_walks.interaction(_current_pack(), "su_ahe")
	var window: Dictionary = item.event_window
	var clock := _route_walks.window_position(state, window)
	if clock == TownRoutesWalks.WindowPosition.AFTER:
		return {"hint": "药铺已经收簿。"}
	if clock == TownRoutesWalks.WindowPosition.BEFORE:
		var opening := _clock_position_text({"day": int(window.day), "slot": window.first_slot}, true)
		return {"hint": "%s起可去药铺验货。" % opening}
	var closing := _clock_position_text({"day": int(window.day), "slot": window.last_slot}, true)
	return {"hint": "最迟可在%s验货。" % closing, "target": "su_ahe", "label": "去药铺验货"}


func _town_route_button(id: String, label: String, disabled: bool) -> Button:
	var button := _make_button(label, "TownRoute_" + id, _walk_town_route.bind(id), disabled)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 36
	button.add_theme_font_size_override("font_size", 15)
	button.focus_mode = Control.FOCUS_ALL
	return button


func _walk_town_route(id: String) -> void:
	if _input_busy or not _confirmation.is_empty() or not is_instance_valid(_town_walker):
		return
	if _town_walker.call("walk_to_interaction", id):
		var target := _route_walks.interaction(_current_pack(), id)
		var message := "沿石路行走，抵达后返山。" if id == "mountain_exit" else "沿石路走向%s。" % target.label
		_on_town_feedback(message)
