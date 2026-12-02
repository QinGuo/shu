extends "res://addons/cultivation_mode/river_tag_mode_view.gd"

const IntentSession := preload("res://addons/cultivation_mode/read_intent_session.gd")

@export var river_tag_tradeoff := false


func _river_tag_route(state: Dictionary) -> Dictionary:
	var route := super._river_tag_route(state)
	var session := _session as IntentSession
	if not river_tag_tradeoff or session == null or session.tag_stage() != "carried":
		return route
	var work: Dictionary = _current_pack().actions[RiverSession.RETURN_TAG]
	var cost := int(work.costs.get("energy", 0))
	var gain := int(work.gains.get("understanding", 0))
	var details := "亲还 · %d%s、%d精力，理解 +%d" % [work.duration, _clock_unit(), cost, gain]
	if int(state.stats.understanding) < IntentSession.REQUIRED_UNDERSTANDING \
			and int(state.stats.understanding) + gain >= IntentSession.REQUIRED_UNDERSTANDING:
		details += "，可领会识势"
	if int(state.stats.energy) < cost:
		details += "（精力不足）"
	route.hint += "\n" + details + "。托收不花时辰。"
	return route


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("river_tag"):
		return super._create_session(pack)
	var session := IntentSession.new()
	session.swordbook_training = _swordbook
	return session


func _build_stats_panel() -> PanelContainer:
	var panel := super._build_stats_panel()
	var session := _session as IntentSession
	if session != null:
		var status := "已领会识势 · 守篓每场一次" if session.can_read_intent() else "理解达 %d · 可领会识势" % IntentSession.REQUIRED_UNDERSTANDING
		var hint := _make_label(status, 14, TEAL, true, "ReadIntentStatus")
		hint.mouse_filter = Control.MOUSE_FILTER_PASS
		hint.tooltip_text = str(IntentSession.INSIGHT.description)
		_panel_body(panel).add_child(hint)
	return panel


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	var session := _session as IntentSession
	if session == null or not session.can_read_intent():
		return
	var gain := int(state.last_result.get("delta", {}).get("stats", {}).get("understanding", 0))
	if int(state.stats.understanding) - gain >= IntentSession.REQUIRED_UNDERSTANDING:
		return
	var hint := _make_label("领会「识势」· 后山试剑、石桥护药与补运可用。", 15, TEAL, true, "ReadIntentLearned")
	parent.add_child(hint)
	parent.move_child(hint, parent.get_child_count() - 2)
