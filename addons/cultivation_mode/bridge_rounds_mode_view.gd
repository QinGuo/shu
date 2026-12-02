extends "res://addons/cultivation_mode/counter_evidence_mode_view.gd"

const BridgeRoundsSession := preload("res://addons/cultivation_mode/bridge_rounds_session.gd")
const BridgeRoundsBoard := preload("res://addons/cultivation_mode/bridge_rounds_board.gd")


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("journey_home"):
		return super._create_session(pack)
	var session := BridgeRoundsSession.new()
	session.swordbook_training = _swordbook
	return session


func _create_board() -> SparringBoard:
	if _current_pack().has("journey_home") and (_session as SparringSession).is_escort_battle():
		return BridgeRoundsBoard.new()
	return super._create_board()
