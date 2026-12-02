extends "res://addons/cultivation_mode/tactical_mode_view.gd"

const RelayStore = preload("res://addons/cultivation_mode/bridge_relay_save_store.gd")
const RELAY_UI_PATH := "res://games/shu_bridge_relay/relay_ui.json"

var _relay_copy: Dictionary = {}


func _ready() -> void:
	var content: Variant = JSON.parse_string(FileAccess.get_file_as_string(RELAY_UI_PATH))
	if content is Dictionary:
		_relay_copy = content
	super._ready()


func _create_save_store() -> RefCounted:
	return RelayStore.new()


func _bridge_offer(state: Dictionary) -> Dictionary:
	var session := _session as SparringSession
	var status := session.relay_status(int(state.day))
	if status.is_empty():
		return super._bridge_offer(state)
	var hint := str(_relay_copy.get(status, ""))
	if status == "ready":
		return {"action": SparringSession.RELAY_START, "label": "补运上桥 · 1时辰", "hint": hint}
	if status == "wait_day":
		hint = hint % session.relay_day()
	return {"hint": hint}


func _bridge_status(flags: Dictionary) -> String:
	var summary := super._bridge_status(flags)
	if summary.is_empty():
		return summary
	var session := _session as SparringSession
	var status := session.relay_status(int(_snapshot().day))
	match status:
		"before_report":
			summary += "\n补运 · 等待返山复命"
		"wait_day", "ready":
			summary += "\n补运 · 第 %d 日起可出发" % session.relay_day()
		"delivered", "closed":
			summary += "\n补运 · " + ("已交清" if status == "delivered" else "转交行栈")
			if flags.escort_relay_reported:
				summary += " · 已补记"
	return summary


func _action_forecast_text(action: Dictionary, current_day: int) -> String:
	var preview := super._action_forecast_text(action, current_day)
	if action.id != "go_to_town" or not action.has("forecast"):
		return preview
	var session := _session as SparringSession
	var arrival: Dictionary = action.forecast.time
	match session.relay_status(int(arrival.day)):
		"ready":
			return preview + "\n抵达时可补运"
		"wait_day":
			return preview + "\n第 %d 日起补运" % session.relay_day()
	return preview
