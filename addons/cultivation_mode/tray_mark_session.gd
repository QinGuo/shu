extends "res://addons/cultivation_mode/companion_handoff_session.gd"

const MARK_EVENT := "tray_mark_verdict"
const ASK_MARK := "ask_tray_mark"
const BOARD_MARK := "read_tray_mark_board"
const HEAR_MARK := "hear_tray_mark_ahe"
const EXPLAIN_MARK := "explain_tray_mark"
const HOLD_MARK := "hold_tray_mark"
const READ_EXPLAINED := "read_tray_mark_explained"
const READ_HELD := "read_tray_mark_held"
const MARK_UNDERSTANDING := 2


func mark_progress() -> String:
	var flags: Dictionary = state.flags
	if not flags.empty_tray_returned or not flags.journey_home_recorded:
		return ""
	if flags.tray_mark_resolved:
		return "explained" if flags.tray_mark_explained else "held"
	if not flags.tray_mark_open:
		return "offer"
	if not flags.tray_mark_board:
		return "board"
	if not flags.tray_mark_ahe:
		return "ask_ahe"
	return "decision"


func _check_action(action_id: String, action: Dictionary, expected_menu: bool, required_phase: String, walk_event_allowed: bool = false) -> Dictionary:
	var allowed := super._check_action(action_id, action, expected_menu, required_phase, walk_event_allowed)
	if not allowed.ok or action_id != EXPLAIN_MARK:
		return allowed
	if not state.flags.tray_mark_board or not state.flags.tray_mark_ahe:
		return _failure("先核对街口木牌和苏阿禾的话。", "mark_evidence_missing")
	if not knows_knot() and int(state.stats.understanding) < MARK_UNDERSTANDING:
		return _failure("学过扣绳或理解达到二点，才能说清修补印。", "mark_study_missing")
	return allowed


func _forecasts_choice(event_id: String) -> bool:
	return event_id == MARK_EVENT or super._forecasts_choice(event_id)


func _snapshot_error(candidate: Dictionary) -> String:
	var reason := super._snapshot_error(candidate)
	if not reason.is_empty():
		return reason
	var milestones := {"tray_mark_open": [ASK_MARK], "tray_mark_board": [BOARD_MARK],
		"tray_mark_ahe": [HEAR_MARK], "tray_mark_resolved": [EXPLAIN_MARK, HOLD_MARK],
		"tray_mark_explained": [EXPLAIN_MARK], "tray_mark_revisited": [READ_EXPLAINED, READ_HELD]}
	for flag: String in milestones:
		var total := 0
		for action: String in milestones[flag]:
			total += int(candidate.counts.get(action, 0))
		if total > 1 or candidate.flags[flag] != (total == 1):
			return "匾脚旧印的旗标与行旅记录不一致。"
	return _mark_history_error(candidate.journal)


func _mark_history_error(journal: Array) -> String:
	var seen := {}
	var understanding := 0
	for stat: Dictionary in pack.rules.stats:
		if stat.id == "understanding":
			understanding = int(stat.initial)
			break
	for entry: Dictionary in journal:
		var action: String = entry.action_id
		match action:
			ASK_MARK:
				if (not seen.has(RETURN_TRAY) and not seen.has(STUDY_KNOT)) or not seen.has(INSCRIBE):
					return "先送还空匾，归廊记行后再问旧印。"
			BOARD_MARK, HEAR_MARK, EXPLAIN_MARK, HOLD_MARK:
				if not seen.has(ASK_MARK) or seen.has(EXPLAIN_MARK) or seen.has(HOLD_MARK):
					return "匾脚旧印的调查次序无效。"
				if action == EXPLAIN_MARK and (not seen.has_all([BOARD_MARK, HEAR_MARK]) \
						or (not seen.has(STUDY_KNOT) and understanding < MARK_UNDERSTANDING)):
					return "厘清旧印需要已有线索与修习。"
			READ_EXPLAINED, READ_HELD:
				if not seen.has(EXPLAIN_MARK if action == READ_EXPLAINED else HOLD_MARK):
					return "重访问话与旧匾的实际去处不一致。"
		seen[action] = true
		understanding += int(entry.delta.stats.get("understanding", 0))
	return ""
