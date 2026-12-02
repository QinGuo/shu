extends "res://addons/cultivation_mode/read_intent_mode_view.gd"

const TrainingSession := preload("res://addons/cultivation_mode/sword_training_session.gd")


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("river_tag"):
		return super._create_session(pack)
	var session := TrainingSession.new()
	session.swordbook_training = _swordbook
	return session


func _manual_detail(skill: Dictionary, example: Dictionary, state: Dictionary) -> Control:
	var detail := super._manual_detail(skill, example, state)
	var session := _session as TrainingSession
	if _in_trial or session == null:
		return detail
	var status := detail.find_child("SwordManualStatus", false, false) as Label
	var count := int(state.counts.get(_practice_id, 0))
	var learned := session.learned_form_count()
	var familiar := "本式熟招" if count >= TrainingSession.FAMILIAR_PRACTICES else "本式熟招 %d/%d" % [count, TrainingSession.FAMILIAR_PRACTICES]
	var varied := "五式贯通" if learned == TrainingSession.FORM_COUNT else "五式贯通 %d/%d" % [learned, TrainingSession.FORM_COUNT]
	var progress := _make_label(familiar + " · " + varied, 16, TEAL, true, "SwordTrainingProgress")
	var effect := _make_label("熟招 · 移步后以此式命中，可再走一格。\n贯通 · 换另一式命中且尚无守势，可接守势。\n正式交手每场各一次。", 15, MUTED_INK, true, "SwordTrainingEffects")
	detail.add_child(progress)
	detail.move_child(progress, status.get_index() + 1)
	detail.add_child(effect)
	detail.move_child(effect, progress.get_index() + 1)
	return detail


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	var session := _session as TrainingSession
	var practice: String = state.last_result.get("action_id", "")
	if session == null or practice not in PRACTICES:
		return
	var count := int(state.counts.get(practice, 0))
	var note := ""
	if count == TrainingSession.FAMILIAR_PRACTICES:
		note = "练成熟招 · 正式交手中，移步后以此式命中可再走一格，每场一次。"
	elif count == 1 and session.learned_form_count() == TrainingSession.FORM_COUNT:
		note = "五式贯通 · 正式交手中，换另一式命中且尚无守势，可接守势一次。"
	if not note.is_empty():
		var hint := _make_label(note, 15, TEAL, true, "SwordTrainingLearned")
		parent.add_child(hint)
		parent.move_child(hint, parent.get_child_count() - 2)
