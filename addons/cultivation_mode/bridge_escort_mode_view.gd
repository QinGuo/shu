extends "res://addons/cultivation_mode/sparring_mode_view.gd"

const BRIDGE_UI_PATH := "res://games/shu_bridge_escort/bridge_ui.json"

var _bridge_copy: Dictionary = {}


func _ready() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(BRIDGE_UI_PATH))
	if data is Dictionary:
		_bridge_copy = data
	super._ready()


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	var receipt: Dictionary = state.last_result
	if receipt.get("interaction_id") != "bridge_post":
		return
	var offer := _bridge_offer(state)
	var previous_button := parent.get_child(parent.get_child_count() - 1) as Button
	if offer.has("hint"):
		var hint := _make_label(str(offer.hint), 15, TEAL, true, "BridgeEscortHint")
		parent.add_child(hint)
		parent.move_child(hint, previous_button.get_index())
	if not offer.has("action"):
		return
	var choices := HBoxContainer.new()
	choices.add_theme_constant_override("separation", 8)
	var depart := _make_button(offer.label, "BridgeEscortButton", Callable(self, "_run_action").bind(offer.action))
	choices.add_child(depart)
	previous_button.text = "暂不出发"
	previous_button.custom_minimum_size.x = 0
	parent.add_child(choices)
	previous_button.reparent(choices, false)
	for button: Button in [depart, previous_button]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _bridge_offer(state: Dictionary) -> Dictionary:
	var flags: Dictionary = state.flags
	if flags.escort_resolved or not flags.herb_delivery_done:
		var note := "waiting"
		if flags.escort_resolved:
			note = "closed" if flags.escort_delivered else "postpone"
		return {"hint": str(_bridge_copy.get(note, ""))}
	return {"label": "护药上桥 · 1时辰", "action": SparringSession.ESCORT_START}


func _build_case_notes() -> ScrollContainer:
	var scroll := super._build_case_notes()
	var status := _bridge_status(_snapshot().flags)
	if not status.is_empty():
		var body := scroll.get_node("CaseNotesContent")
		var summary := _make_label(status, 15, TEAL, true, "BridgeEscortStatus")
		body.add_child(summary)
		body.move_child(summary, 2)
	return scroll


func _bridge_status(flags: Dictionary) -> String:
	if flags.get("escort_resolved", false):
		var status := "石桥护药 · 已交割" if flags.escort_delivered else "石桥护药 · 交割暂缓"
		if flags.escort_reported:
			status += " · 已复命"
		return status
	return ""
