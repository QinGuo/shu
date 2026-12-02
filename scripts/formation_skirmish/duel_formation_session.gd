extends "res://scripts/formation_skirmish/relay_formation_session.gd"

const DuelFormation := preload("res://scripts/formation_skirmish/duel_formation_rules.gd")
const OPENING_NOTE := "起手 · "
const DUEL_RETRY := "duel_retry"
const DUEL_FIRST_WIN := "duel_first_win"
const FIRST_DUEL_TRAVEL := "go_to_mountain"
const FIRST_DUEL_PRACTICE := "pine_wind"
const FIRST_DUEL_MENTOR := "mentor_tip"

var duel_formation: DuelFormation
var enable_duel_receipt_retry := false
var record_duel_first_wound := false
var archive_first_duel_win := false
var opened_duel_retry := false
var opened_rehearsed_first_duel := false


func make_duel_practice(chapter: Dictionary, upper_lane: bool, borrow_pierce := false,
		use_encounter_opening := false) -> DuelFormation:
	if not configure(chapter).ok or not _encounters.has(DUEL_START):
		return null
	var definition: Dictionary = _encounters[DUEL_START].definition.duplicate(true)
	if upper_lane:
		_apply_rematch_layout(definition, _rematch_layout)
	var repertoire: Array = definition.units[0].skills
	var borrowed := ["pine_wind_strike", "push"]
	if borrow_pierce:
		borrowed.append("pierce")
	for skill: String in borrowed:
		if not definition.training_requirements.has(skill):
			return null
		repertoire.append(skill)
	var board := DuelFormation.new()
	if not board.configure(definition).ok:
		return null
	if not use_encounter_opening:
		board.deploy(0, Vector2i(board.units[1].cell) + Vector2i.LEFT)
	board.choose_form("push" if upper_lane else "pine_wind_strike")
	return board


func _prepare_battle(action_id: String, definition: Dictionary) -> Dictionary:
	var candidate := _make_sword_battle(action_id)
	if candidate == null:
		return super._prepare_battle(action_id, definition)
	var result := candidate.configure(definition)
	if result.ok:
		duel_formation = candidate
	return result


func _make_sword_battle(action_id: String) -> DuelFormation:
	if action_id != DUEL_START:
		return null
	var board := DuelFormation.new()
	board.record_duel_review = archive_first_duel_win and not _rematch(action_id)
	return board


func _battle_active() -> bool:
	return duel_formation != null or super._battle_active()


func _battle_snapshot() -> Dictionary:
	return duel_formation.settlement() if duel_formation != null else super._battle_snapshot()


func _abandon_battle() -> void:
	if duel_formation == null:
		super._abandon_battle()
	else:
		duel_formation.abandon()


func _clear_battle() -> void:
	duel_formation = null
	opened_duel_retry = false
	opened_rehearsed_first_duel = false
	super._clear_battle()


func first_duel_followups() -> Array[String]:
	if (state.phase != PHASE_RESULT or _battle_active() or not state.flags.get("mentor_lesson_heard", false)
			or state.flags.get("mountain_duel_won", false) or state.counts.has(DUEL_CLOSE)):
		return []
	var receipt: Dictionary = state.last_result
	var candidates: Array[String] = []
	if state.scene == "tingyu_corridor" and receipt.get("event_id") == FIRST_DUEL_MENTOR:
		candidates.append(FIRST_DUEL_TRAVEL)
	elif state.scene == "back_mountain":
		var previous: Array = state.journal
		if (receipt.get("action_id") == FIRST_DUEL_TRAVEL and previous.size() >= 2
				and previous[-2].get("event_id") == FIRST_DUEL_MENTOR):
			candidates.append(DUEL_START)
			if not state.counts.has(FIRST_DUEL_PRACTICE):
				candidates.append(FIRST_DUEL_PRACTICE)
		elif receipt.get("action_id") == FIRST_DUEL_PRACTICE and state.counts.get(FIRST_DUEL_PRACTICE) == 1:
			candidates.append(DUEL_START)
	var available: Array[String] = []
	state.phase = PHASE_READY
	for id: String in candidates:
		var action: Dictionary = pack.actions.get(id, {})
		if not action.is_empty() and _check_action(id, action, true, PHASE_READY).ok:
			available.append(id)
	state.phase = PHASE_RESULT
	return available


func first_duel_rehearsal() -> DuelFormation:
	if state.last_result.get("action_id") != FIRST_DUEL_PRACTICE or DUEL_START not in first_duel_followups():
		return null
	var board := DuelFormation.new()
	if not board.configure(_battle_party_definition(DUEL_START)).ok or not board.choose_form(DuelFormation.PINE_FORM):
		return null
	return board


func take_first_duel_followup(id: String, run_id: String, revision: int, setup: Dictionary = {}) -> Dictionary:
	if state.run_id != run_id or state.revision != revision or id not in first_duel_followups():
		return _failure("请从当前回报选择仍可执行的行动。", "stale_operation")
	if not setup.is_empty():
		var rehearsal := first_duel_rehearsal() if id == DUEL_START else null
		if rehearsal == null or not rehearsal.apply_duel_setup(setup):
			return _failure("当前无法采用这套切磋布阵。", "stale_operation")
	var report := state
	var acknowledged := acknowledge_result()
	if not acknowledged.ok:
		return acknowledged
	var opened := select_action(id)
	if not opened.ok:
		state = report
		return opened
	if id == DUEL_START and report.last_result.get("action_id") == FIRST_DUEL_PRACTICE:
		var applied := (duel_formation.choose_form(DuelFormation.PINE_FORM) if setup.is_empty()
			else duel_formation.apply_duel_setup(setup))
		if not applied:
			_clear_battle()
			state = report
			return _failure("这次切磋尚不能使用松风剑。", "unlearned_form")
		opened_rehearsed_first_duel = not setup.is_empty()
	return opened


func duel_retry_offer() -> Dictionary:
	if not enable_duel_receipt_retry or state.phase != PHASE_RESULT or state.last_result.get("action_id") != DUEL_CLOSE:
		return {}
	var retry := _decode_duel_retry(state.last_result.get(DUEL_RETRY))
	if retry.is_empty() or retry.upper != _rematch(DUEL_START):
		return {}
	state.phase = PHASE_READY
	var gate := _battle_start_availability(DUEL_START)
	state.phase = PHASE_RESULT
	if not gate.ok:
		return {}
	var trial := DuelFormation.new()
	if not trial.configure(_battle_party_definition(DUEL_START)).ok or not trial.apply_duel_setup(retry.plan):
		return {}
	while trial.outcome.is_empty():
		trial.advance()
	if trial.outcome != "胜":
		return {}
	return {"plan": retry.plan, "summary": trial.retry_summary(retry.plan), "duration": int(pack.actions[DUEL_CLOSE].duration)}


func open_duel_retry(run_id: String, revision: int) -> Dictionary:
	if state.run_id != run_id or state.revision != revision:
		return _failure("请从当前败局回报再切磋。", "stale_operation")
	var offer := duel_retry_offer()
	if offer.is_empty():
		return _failure("当前回报没有可用的切磋建议。", "duel_retry_unavailable")
	var receipt_state := state
	var closed := acknowledge_result()
	if not closed.ok:
		return closed
	var opened := select_action(DUEL_START, "duel-retry:%s:%d" % [run_id, revision])
	if not opened.ok:
		state = receipt_state
		return opened
	if duel_formation == null or not duel_formation.apply_duel_setup(offer.plan):
		_clear_battle()
		state = receipt_state
		return _failure("无法按建议布阵。", "duel_retry_unavailable")
	opened_duel_retry = true
	return opened


func return_to_duel_retry_result(run_id: String, operation: String) -> Dictionary:
	if (not opened_duel_retry or state.run_id != run_id or state.phase != PHASE or battle_operation != operation
			or duel_formation == null or duel_formation.tick != 0 or not duel_formation.outcome.is_empty()):
		return _failure("此时无法回到败局回报。", "stale_operation")
	_clear_battle()
	state.phase = PHASE_RESULT
	state.revision += 1
	last_error = ""
	return {"ok": true}


func _battle_receipt_details(receipt: Dictionary, result: Dictionary) -> Dictionary:
	var details := super._battle_receipt_details(receipt, result)
	if duel_formation != null and receipt.action_id == DUEL_PASS and not duel_formation.recorded_duel_review.is_empty():
		var start := duel_formation.first_cell
		details[DUEL_FIRST_WIN] = {
			"opening": {"cell": [start.x, start.y], "form": duel_formation.chosen, "hold": duel_formation.opening_hold},
			"party": {"counts": state.counts.duplicate(), "flags": state.flags.duplicate(), "stats": state.stats.duplicate()},
			"digest": duel_formation.duel_review_digest(),
		}
	if (not enable_duel_receipt_retry or _active_encounter != DUEL_START
			or result.outcome != "defeat" or duel_formation == null):
		return details
	var start := duel_formation.first_cell
	var suggestion := duel_formation.retry_suggestion(start, true)
	if not suggestion.is_empty():
		var target: Vector2i = suggestion.cell
		details[DUEL_RETRY] = {"upper": _rematch(DUEL_START),
			"original": {"cell": [start.x, start.y], "form": duel_formation.chosen, "hold": duel_formation.opening_hold},
			"plan": {"cell": [target.x, target.y], "form": suggestion.form, "hold": suggestion.hold}}
	return details


func _validate_result(value: Dictionary, operation_id: String, kind: String, action_id: String, wrapper: Dictionary) -> bool:
	if not value.has(DUEL_RETRY) and not value.has(DUEL_FIRST_WIN):
		return super._validate_result(value, operation_id, kind, action_id, wrapper)
	var copy := value.duplicate()
	if copy.has(DUEL_RETRY):
		if kind != "action" or action_id != DUEL_CLOSE or _decode_duel_retry(copy[DUEL_RETRY]).is_empty():
			return false
		copy.erase(DUEL_RETRY)
	if copy.has(DUEL_FIRST_WIN):
		if kind != "action" or action_id != DUEL_PASS or _first_win_opening_board(copy[DUEL_FIRST_WIN]) == null:
			return false
		copy.erase(DUEL_FIRST_WIN)
	return super._validate_result(copy, operation_id, kind, action_id, wrapper)


func _snapshot_error(candidate: Dictionary) -> String:
	var reason := super._snapshot_error(candidate)
	if not reason.is_empty():
		return reason
	var counts := {}
	for receipt: Dictionary in candidate.journal:
		if receipt.has(DUEL_FIRST_WIN) and receipt[DUEL_FIRST_WIN].party.counts != counts:
			return "剑坪战报与当时的修习记录不一致。"
		var action: String = receipt.action_id
		if not action.is_empty():
			counts[action] = int(counts.get(action, 0)) + 1
	return ""


func first_duel_win_receipt() -> Dictionary:
	if not archive_first_duel_win or state.phase not in [PHASE_RESULT, PHASE_READY]:
		return {}
	if state.phase == PHASE_RESULT and state.last_result.has(DUEL_FIRST_WIN):
		return state.last_result.duplicate(true)
	if state.scene == "tingyu_corridor":
		for entry: Dictionary in state.journal:
			if entry.has(DUEL_FIRST_WIN):
				return entry.duplicate(true)
	return {}


func restore_first_duel_win(receipt: Dictionary) -> DuelFormation:
	if receipt.get("action_id") != DUEL_PASS:
		return null
	var record: Variant = receipt.get(DUEL_FIRST_WIN)
	var board := _first_win_opening_board(record)
	if board == null:
		return null
	board.record_duel_review = true
	while board.outcome.is_empty():
		board.advance()
	return board if board.outcome == "胜" and board.duel_review_digest() == record.digest else null


func _first_win_opening_board(record: Variant) -> DuelFormation:
	var keys := ["opening", "party", "digest"]
	if not _encounters.has(DUEL_START) or not record is Dictionary or not record.has_all(keys) \
			or not _has_only_keys(record, keys):
		return null
	if not record.digest is String or record.digest.length() != 64 or not record.digest.is_valid_hex_number():
		return null
	var party: Variant = record.party
	var party_keys := ["counts", "flags", "stats"]
	if not party is Dictionary or not party.has_all(party_keys) or not _has_only_keys(party, party_keys) \
			or not _validate_counts(party.counts) or not _validate_flags(party.flags) or not _validate_stats(party.stats) \
			or party.flags.get("mountain_duel_won", false):
		return null
	var live := state
	state = live.merged(party, true)
	var definition := _battle_party_definition(DUEL_START)
	state = live
	var board := DuelFormation.new()
	if not board.configure(definition).ok:
		return null
	var opening := _decode_duel_setup(record.opening, board, definition.skills)
	return board if not opening.is_empty() and board.apply_duel_setup(opening) else null


func _decode_duel_retry(value: Variant) -> Dictionary:
	if not value is Dictionary or not _encounters.has(DUEL_START):
		return {}
	var record: Dictionary = value
	var keys := ["upper", "original", "plan"]
	if not record.has_all(keys) or not _has_only_keys(record, keys) or not record.upper is bool:
		return {}
	var definition: Dictionary = _encounters[DUEL_START].definition.duplicate(true)
	if record.upper:
		_apply_rematch_layout(definition, _rematch_layout)
	var board := DuelFormation.new()
	if not board.configure(definition).ok:
		return {}
	var original := _decode_duel_setup(record.original, board, definition.skills)
	var plan := _decode_duel_setup(record.plan, board, definition.skills)
	if original.is_empty() or plan.is_empty():
		return {}
	var changed_cell: bool = original.cell != plan.cell
	var changed_form: bool = original.form != plan.form
	var changed_hold: bool = original.hold != plan.hold
	if int(changed_cell) + int(changed_form) + int(changed_hold) != 1:
		return {}
	if changed_cell and board.distance(original.cell, plan.cell) != 1:
		return {}
	plan.change = "cell" if changed_cell else ("form" if changed_form else "order")
	return {"upper": record.upper, "plan": plan}


func _decode_duel_setup(value: Variant, board: DuelFormation, skills: Array) -> Dictionary:
	if not value is Dictionary:
		return {}
	var setup: Dictionary = value
	var keys := ["cell", "form", "hold"]
	if not setup.has_all(keys) or not _has_only_keys(setup, keys):
		return {}
	var raw: Variant = setup.cell
	if not raw is Array or raw.size() != 2 or not _is_integer(raw[0]) or not _is_integer(raw[1]):
		return {}
	if raw[0] < 0 or raw[0] >= board.board_size.x or raw[1] < 0 or raw[1] >= board.board_size.y:
		return {}
	var cell := Vector2i(int(raw[0]), int(raw[1]))
	if (not setup.hold is bool or not setup.form is String or setup.form == "guard" or not board.can_deploy(cell)
			or not skills.any(func(skill: Dictionary) -> bool: return skill.id == setup.form)):
		return {}
	return {"cell": cell, "hold": setup.hold, "form": setup.form}


func _battle_receipt_note(result: Dictionary) -> String:
	var note := super._battle_receipt_note(result)
	if duel_formation == null:
		return note
	var lines := PackedStringArray()
	if not note.is_empty():
		lines.append(note)
	var wound := duel_formation.first_wound
	if record_duel_first_wound and _active_encounter == DUEL_START and result.outcome == "defeat" and not wound.is_empty():
		lines.append("首伤 · 第 %d 拍 · %s · 气血 %d→%d" % [wound.beat, wound.attack, wound.before, wound.after])
	var opening := duel_formation.performed_form_text()
	if not opening.is_empty():
		lines.append(OPENING_NOTE + opening)
	if duel_formation.guard_absorbed > 0:
		lines.append("守势挡下 %d 点伤害。" % duel_formation.guard_absorbed)
	if duel_formation.stride_used:
		lines.append("活步在首拍多移了一格。")
	if duel_formation.held_opening:
		lines.append("砚秋首拍守位，留在原格。")
	match str(result.outcome):
		"abandoned":
			lines.append("砚秋示意停手，两人收剑。")
		"timeout":
			lines.append("%d 拍已到，收剑回场边。" % duel_formation.beat_limit)
	return "\n".join(lines)
