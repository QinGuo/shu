extends "res://addons/cultivation_mode/relay_rehearsal_mode_view.gd"

const BridgeBreathingSession := preload("res://addons/cultivation_mode/bridge_breathing_session.gd")


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("partner_opening"):
		return super._create_session(pack)
	var session := BridgeBreathingSession.new()
	session.swordbook_training = _swordbook
	return session


func _choice_option_label(option: Dictionary) -> String:
	var label := super._choice_option_label(option)
	if option.action == BridgeBreathingSession.LESSON:
		return label + "\n" + BridgeBreathingSession.EFFECT
	return label


func _bridge_offer(state: Dictionary) -> Dictionary:
	var offer := super._bridge_offer(state)
	var session := _session as BridgeBreathingSession
	if session != null and session.bridge_breathing_applies(str(offer.get("action", ""))):
		offer["hint"] = (str(offer.get("hint", "")) + "\n" + BridgeBreathingSession.EFFECT).strip_edges()
	return offer
