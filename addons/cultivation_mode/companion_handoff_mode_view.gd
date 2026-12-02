extends "res://addons/cultivation_mode/first_outing_mode_view.gd"

const HandoffLoader := preload("res://addons/cultivation_mode/companion_handoff_pack_loader.gd")
const HandoffSession := preload("res://addons/cultivation_mode/companion_handoff_session.gd")


func _chapter_loader() -> RefCounted:
	return HandoffLoader.new()


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("companion_handoff"):
		return super._create_session(pack)
	var session := HandoffSession.new()
	session.swordbook_training = _swordbook
	return session


func _show_choice_cancel(event_view: Dictionary) -> bool:
	return event_view.get("event_id") != HandoffSession.HANDOFF and super._show_choice_cancel(event_view)


func _choice_option_label(option: Dictionary) -> String:
	var label := super._choice_option_label(option)
	var action: String = option.get("action", "")
	if action not in HandoffSession.LESSONS:
		return label
	var swap := action == HandoffSession.HANDOFF_SWAP
	var gate := "companion_swap_learned" if swap else "companion_cover_learned"
	if not _snapshot().flags[gate]:
		return label + ("\n须先合练换位" if swap else "\n须先合练护篓")
	var effect := "换位后砚秋守势" if swap else "药篓首击减三点"
	return label + "\n" + effect
