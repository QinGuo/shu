extends "res://scripts/formation_skirmish/wooden_formation_session.gd"

const TrialFormation := preload("res://scripts/formation_skirmish/trial_formation_rules.gd")
const STUDY := "trial_study"
const STUDY_REPORT := "report_practice"
const STUDY_EVENT := "mentor_practice_report"
const PRACTICE_STARTS := {
	"upper": {"cell": Vector2i(2, 1), "form": "strike", "guard": true},
	"lower": {"cell": Vector2i(1, 3), "form": "push", "guard": false},
}
const MORNING_STANDS := {
	"near": [Vector2i(2, 3), Vector2i(3, 4)],
	"far": [Vector2i(1, 3), Vector2i(3, 4)],
}

var enable_trial_study := false
var archive_trial_review := false
var report_trial_knot := false
var enable_practice_preparation := false
var preparing_practice_trial := false


func trial_from_practice(run_id: String, revision: int, operation := "") -> Dictionary:
	if enable_practice_preparation:
		operation = "trial-preparation:%s:%d" % [run_id, revision]
	var opened := super.trial_from_practice(run_id, revision, operation)
	if opened.ok:
		preparing_practice_trial = enable_practice_preparation
	return opened


func commit_practice_trial(run_id: String, operation: String) -> void:
	if _practice_trial_pending(run_id, operation):
		preparing_practice_trial = false


func return_to_practice_receipt(run_id: String, operation: String) -> Dictionary:
	if not _practice_trial_pending(run_id, operation):
		return _failure("布阵已结束，无法返回练剑回报。", "stale_operation")
	_clear_battle()
	state.phase = PHASE_RESULT
	state.revision += 1
	last_error = ""
	return {"ok": true}


func _practice_trial_pending(run_id: String, operation: String) -> bool:
	var trial := duel_formation as TrialFormation
	return (preparing_practice_trial and _active_encounter == START and state.phase == PHASE
		and state.run_id == run_id and battle_operation == operation and trial != null
		and trial.tick == 0 and trial.outcome.is_empty())


func _clear_battle() -> void:
	preparing_practice_trial = false
	super._clear_battle()


func make_morning_trial(lesson: String, stand: String) -> TrialFormation:
	if lesson not in [ROOTED, STRIDE] or not MORNING_STANDS.has(stand) or not _encounters.has(START):
		return null
	var definition := _battle_party_definition(START)
	var member: Dictionary = definition.units[0]
	member.erase("opening_guard")
	member.erase("opening_steps")
	_set_morning_opening(member, lesson)
	var board := TrialFormation.new()
	if not board.configure(definition).ok or not _apply_morning_stand(board, stand):
		return null
	return board


func morning_trial_arrival() -> String:
	if state.phase != PHASE_RESULT or state.scene != "back_mountain" \
			or state.last_result.get("action_id") != "go_to_mountain" or state.journal.size() < 2:
		return ""
	var lesson: String = state.journal[-2].action_id
	return lesson if lesson in [ROOTED, STRIDE] else ""


func trial_from_morning_arrival(run_id: String, revision: int) -> Dictionary:
	var lesson := morning_trial_arrival()
	if state.run_id != run_id or int(state.revision) != revision or lesson.is_empty():
		return _failure("已离开晨课后的这次抵达。", "stale_operation")
	var stand := "near" if lesson == ROOTED else "far"
	if make_morning_trial(lesson, stand) == null:
		return _failure("当前无法布下晨课示例。", "invalid_trial_opening")
	var report := state
	var closed := acknowledge_result()
	if not closed.ok:
		return closed
	var opened := select_action(START)
	if not opened.ok:
		state = report
		return opened
	_apply_morning_stand(duel_formation as TrialFormation, stand)
	return opened


func _apply_morning_stand(board: TrialFormation, stand: String) -> bool:
	return board.deploy(0, MORNING_STANDS[stand][0]) and board.deploy(1, MORNING_STANDS[stand][1]) \
		and board.choose_form(TrialFormation.BASIC)


func make_trial_practice(chapter: Dictionary, preset: String, plan: Dictionary = {}) -> TrialFormation:
	if not PRACTICE_STARTS.has(preset) or not configure(chapter).ok:
		return null
	var definition: Dictionary = _encounters[START].definition.duplicate(true)
	if not definition.training_requirements.has("push"):
		return null
	definition.units[0].skills.append("push")
	var board := TrialFormation.new()
	if not board.configure(definition).ok:
		return null
	board.enable_basket_orders = true
	var opening: Dictionary = PRACTICE_STARTS[preset]
	if plan.is_empty():
		plan = {"cells": [board.units[0].cell, opening.cell], "form": opening.form, "guard": opening.guard}
	return board if _apply_trial_plan(board, plan) else null


func _apply_trial_plan(board: TrialFormation, plan: Dictionary) -> bool:
	var cells: Variant = plan.get("cells")
	if (not cells is Array or cells.size() != board.deploy_count or cells[0] == cells[1]
			or not cells.all(func(cell: Variant) -> bool: return cell is Vector2i and board.can_deploy(cell))):
		return false
	for index in cells.size():
		board.deploy(index, cells[index])
	return board.choose_form(str(plan.get("form", ""))) and board.set_basket_guard(bool(plan.get("guard", false)))


func trial_study() -> Dictionary:
	if not enable_trial_study or state.get("scene") != "tingyu_corridor":
		return {}
	var receipt: Dictionary = state.get("last_result", {})
	if receipt.get("action_id") != STUDY_REPORT and receipt.get("event_id") != STUDY_EVENT:
		return {}
	for index in range(state.journal.size() - 1, -1, -1):
		var entry: Dictionary = state.journal[index]
		if entry.has(STUDY):
			return entry[STUDY].duplicate(true)
	return {}


func make_study_trial(retry: Dictionary = {}) -> TrialFormation:
	var study := trial_study()
	if study.is_empty() or not state.flags.get("mentor_reported", false) or state.phase not in [PHASE_READY, PHASE_RESULT]:
		return null
	var plan := retry
	if retry.is_empty():
		plan = _decode_study_plan(study.opening)
		if plan.is_empty():
			return null
		plan.guard = not plan.guard
	var board := _study_board(study.party)
	return board if board != null and _apply_trial_plan(board, plan) else null


func trial_review_receipt() -> Dictionary:
	if not archive_trial_review or state.phase not in [PHASE_READY, PHASE_RESULT]:
		return {}
	if state.phase == PHASE_RESULT and state.last_result.has(STUDY):
		return _archived_trial_receipt(state.last_result)
	if state.scene == "tingyu_corridor":
		for index in range(state.journal.size() - 1, -1, -1):
			var receipt := _archived_trial_receipt(state.journal[index])
			if not receipt.is_empty():
				return receipt
	return {}


func _archived_trial_receipt(receipt: Dictionary) -> Dictionary:
	return receipt.duplicate(true) if receipt.get(STUDY, {}).has("review_digest") else {}


func study_after_trial_return(retry: Dictionary = {}) -> Dictionary:
	if not archive_trial_review or state.get("phase") != PHASE_RESULT or state.scene != "tingyu_corridor" \
			or state.last_result.get("action_id") != "return_to_corridor" or state.journal.size() < 2:
		return {}
	var receipt := _archived_trial_receipt(state.journal[-2])
	if receipt.is_empty():
		return {}
	var original := restore_trial_review(receipt)
	if original == null:
		return {}
	var plan := _decode_study_plan(receipt[STUDY].opening)
	var positions: Array[Vector2i] = []
	positions.assign(plan.cells)
	var alternate := original.alternate_basket_order(positions) as TrialFormation
	if alternate == null or (not retry.is_empty() and not _apply_trial_plan(alternate, retry)):
		return {}
	return {"original": original, "alternate": alternate}


func restore_trial_review(receipt: Dictionary) -> TrialFormation:
	var study: Variant = receipt.get(STUDY, {})
	var action: String = receipt.get("action_id", "")
	if action not in [PASS, CLOSE] or not study is Dictionary or not study.has("review_digest") or not _valid_trial_study(study):
		return null
	var board := _study_board(study.party)
	if board == null or not _apply_trial_plan(board, _decode_study_plan(study.opening)):
		return null
	board.record_trial_review = true
	while board.outcome.is_empty() and board.tick < board.beat_limit:
		board.advance()
	if (board.outcome.is_empty() or (board.outcome == "胜") != (action == PASS)
			or board.basket.hp != int(study.hp) or board.review_digest() != study.review_digest):
		return null
	return board


func _study_board(party: Dictionary) -> TrialFormation:
	# Reuse the original training context for the standard party rules.
	var live := state
	state = live.merged(party, true)
	var definition := _battle_party_definition(START)
	state = live
	var board := TrialFormation.new()
	if not board.configure(definition).ok:
		return null
	board.enable_basket_orders = true
	return board


func available_actions(include_forecast: bool = false) -> Array[Dictionary]:
	var actions := super.available_actions(include_forecast)
	for action: Dictionary in actions:
		if action.id == START:
			action.description = "和沈听岚布阵，守住药篓六拍。收场共一时辰。"
			break
	return actions


func _make_sword_battle(action_id: String) -> DuelFormation:
	if action_id != START:
		return super._make_sword_battle(action_id)
	var trial := TrialFormation.new()
	trial.record_study = enable_trial_study
	trial.record_trial_review = archive_trial_review
	return trial


func _prepare_battle(action_id: String, definition: Dictionary) -> Dictionary:
	var prepared := super._prepare_battle(action_id, definition)
	if prepared.ok and action_id == START and not state.journal.is_empty():
		var last_action: String = state.journal.back().action_id
		var lesson: Dictionary = sword_techniques().get(last_action, {})
		if not lesson.is_empty():
			duel_formation.choose_form(lesson.id)
	return prepared


func _battle_receipt_note(result: Dictionary) -> String:
	var note := super._battle_receipt_note(result)
	var trial := duel_formation as TrialFormation
	if trial != null and trial.enable_basket_orders and trial.tick > 0:
		var order := "守篓" if trial.basket_guard else "迎敌"
		note = (note + "\n听岚 · %s。" % order).strip_edges()
	if report_trial_knot and trial != null and trial.knot_repaired > 0:
		note = (note + "\n砚秋紧结修复药篓 %d 点耐久。" % trial.knot_repaired).strip_edges()
	return note


func _battle_receipt_details(receipt: Dictionary, result: Dictionary) -> Dictionary:
	var details := super._battle_receipt_details(receipt, result)
	var trial := duel_formation as TrialFormation
	if trial != null and not trial.study_opening.is_empty() and result.outcome != "abandoned":
		details[STUDY] = {"opening": trial.study_opening, "hp": result.objective.hp,
			"party": {"counts": state.counts, "flags": state.flags, "stats": state.stats}}
		if trial.record_trial_review and trial.enable_basket_orders and not trial.recorded_review.is_empty():
			details[STUDY]["review_digest"] = trial.review_digest()
	return details


func _validate_result(value: Dictionary, operation_id: String, kind: String, action_id: String, wrapper: Dictionary) -> bool:
	if not value.has(STUDY):
		return super._validate_result(value, operation_id, kind, action_id, wrapper)
	var study: Variant = value[STUDY]
	if kind != "action" or action_id not in [PASS, CLOSE] or not study is Dictionary or not _valid_trial_study(study):
		return false
	if action_id == PASS and int(study.hp) == 0:
		return false
	var copy := value.duplicate()
	copy.erase(STUDY)
	return super._validate_result(copy, operation_id, kind, action_id, wrapper)


func _valid_trial_study(study: Dictionary) -> bool:
	var keys := ["opening", "hp", "party"]
	if study.has("review_digest"):
		var digest: Variant = study.review_digest
		if not digest is String or digest.length() != 64 or not digest.is_valid_hex_number():
			return false
		keys.append("review_digest")
	if not _has_only_keys(study, keys) or not _is_integer(study.hp) \
			or not _encounters.has(START) or int(study.hp) < 0 or int(study.hp) > int(_encounters[START].definition.objective.max_hp):
		return false
	var party: Variant = study.party
	if not party is Dictionary or not _has_only_keys(party, ["counts", "flags", "stats"]) \
			or not _validate_counts(party.counts) or not _validate_flags(party.flags) or not _validate_stats(party.stats):
		return false
	var plan := _decode_study_plan(study.opening)
	if plan.is_empty():
		return false
	var board := _study_board(party)
	return board != null and _apply_trial_plan(board, plan)


func _decode_study_plan(plan: Variant) -> Dictionary:
	if not plan is Dictionary or not _has_only_keys(plan, ["cells", "form", "guard"]) \
			or not plan.guard is bool or not plan.form is String or not plan.cells is Array or plan.cells.size() != 2:
		return {}
	var cells: Array[Vector2i] = []
	for point: Variant in plan.cells:
		if not point is Array or point.size() != 2 or not _is_integer(point[0]) or not _is_integer(point[1]):
			return {}
		cells.append(Vector2i(int(point[0]), int(point[1])))
	return {"cells": cells, "form": plan.form, "guard": plan.guard}
