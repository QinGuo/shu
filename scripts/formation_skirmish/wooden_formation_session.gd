extends "res://scripts/formation_skirmish/duel_formation_session.gd"

const WoodenFormation := preload("res://scripts/formation_skirmish/wooden_formation_rules.gd")
const REHEARSAL_FORMS := ["pierce", "push", "swift_swallow_sweep"]
const SWEEP_REMEDY_NOTE := "斜影试阵 · "
const SWEEP_PRACTICE := "swift_swallow"
const PINE_PRACTICE := "pine_wind"
const SWEEP_OPENING := "wooden_sweep_opening"
const WINNING_REVIEW := "wooden_winning_review"
const CHARGE_NOTE := "冲阵 · "
const REHEARSAL_LAYOUTS := {
	"staggered": "res://games/shu_formation_trial/rehearsal_staggered.json",
	"mobile": "res://games/shu_formation_trial/rehearsal_mobile.json",
}

var wooden_mentor_lines: Dictionary
var sweep_remedy_line := ""
var enable_formation_cover := false
var windup_mobile_charge := false
var enable_mobile_challenge := false
var resume_sweep_formation := false
var archive_winning_review := false
var enable_winning_pine_study := false
var enable_duel_pine_followup := false
var _opening_mobile_challenge := false
var formation_entry_receipt := ""
var opened_formation_from_duel: bool:
	get:
		return formation_entry_receipt == DUEL_PASS


func make_wooden_rehearsal(chapter: Dictionary, layout := "standard", borrowed_form := "") -> WoodenFormation:
	var encounter := _load_encounter(chapter, "formation_trial", FORMATION_PATH, FORMATION_START, FORMATION_PASS, FORMATION_CLOSE)
	if not encounter.ok:
		return null
	var definition: Dictionary = encounter.profile.definition
	if layout != "standard" and not _apply_rehearsal_layout(definition, layout):
		return null
	if layout == "mobile" and windup_mobile_charge:
		definition["windup_mobile_charge"] = true
	var repertoire: Array = definition.units[0].skills
	for skill: Dictionary in definition.skills:
		if (skill.id in REHEARSAL_FORMS or skill.id == borrowed_form) and skill.id not in repertoire:
			repertoire.append(skill.id)
	var trial := WoodenFormation.new()
	trial.rehearsal_layout = layout
	trial.cover_available = enable_formation_cover
	return trial if trial.configure(definition).ok else null


func _apply_rehearsal_layout(definition: Dictionary, layout: String) -> bool:
	if not REHEARSAL_LAYOUTS.has(layout):
		return false
	var loaded: Variant = JSON.parse_string(FileAccess.get_file_as_string(REHEARSAL_LAYOUTS[layout]))
	if not loaded is Dictionary or loaded.is_empty():
		return false
	var profiles: Dictionary = loaded
	for unit: Dictionary in definition.units:
		if unit.team != "enemy" or not profiles.has(unit.id):
			continue
		var profile: Variant = profiles[unit.id]
		if not profile is Dictionary or not profile.get("advances", false) is bool:
			return false
		for key: String in profile:
			if key not in ["pos", "name", "hp", "max_hp", "advances", "attack"]:
				return false
		unit.merge(profile, true)
		profiles.erase(unit.id)
	return profiles.is_empty() and Rules.new().configure(definition).ok


func available_actions(include_forecast: bool = false) -> Array[Dictionary]:
	var actions := super.available_actions(include_forecast)
	for action: Dictionary in actions:
		if action.id != FORMATION_START:
			continue
		var definition: Dictionary = _encounters[FORMATION_START].definition
		var beats := int(definition.round_limit) * WoodenFormation.BEATS_PER_ROUND
		action.description = "%d 拍内让三具木人停下。收场共一时辰，初胜得八点修为。" % beats
		break
	return actions


func formation_offer_from_duel() -> Dictionary:
	if state.phase != PHASE_RESULT or state.last_result.get("action_id") != DUEL_PASS or not _encounters.has(FORMATION_START):
		return {}
	if not _can_prepare_formation_from_receipt():
		return {}
	var win: Dictionary = pack.actions[FORMATION_PASS]
	return {"duration": int(win.duration), "growth": int(win.gains.get("cultivation", 0))}


func can_debrief_after_court_return() -> bool:
	if (state.phase != PHASE_RESULT or state.scene != "tingyu_corridor"
			or state.last_result.get("action_id") != "return_to_corridor"
			or state.journal.size() < 2 or state.journal[-2].action_id != FORMATION_PASS):
		return false
	var action: Dictionary = pack.actions.get(OPEN_DEBRIEF, {})
	state.phase = PHASE_READY
	var available: bool = _check_action(OPEN_DEBRIEF, action, true, PHASE_READY).ok
	state.phase = PHASE_RESULT
	return available


func open_debrief_after_court_return(run_id: String, revision: int) -> Dictionary:
	if state.run_id != run_id or state.revision != revision or not can_debrief_after_court_return():
		return _failure("请从当前返廊回报向师父问剑。", "stale_operation")
	var receipt_state := state
	var closed := acknowledge_result()
	if not closed.ok:
		return closed
	var opened := select_action(OPEN_DEBRIEF, "court-debrief:%s:%d" % [run_id, revision])
	if not opened.ok:
		state = receipt_state
	return opened


func open_formation_from_duel(run_id: String, revision: int) -> Dictionary:
	if state.run_id != run_id or state.revision != revision or formation_offer_from_duel().is_empty():
		return _failure("请从当前切磋首胜回报进入松院。", "stale_operation")
	return _open_formation_from_receipt("duel-to-courtyard")


func duel_pine_practice_offer() -> Dictionary:
	if (not enable_duel_pine_followup or formation_offer_from_duel().is_empty()
			or int(state.counts.get(PINE_PRACTICE, 0)) > 0):
		return {}
	var action: Dictionary = pack.actions.get(PINE_PRACTICE, {})
	if action.is_empty():
		return {}
	state.phase = PHASE_READY
	var availability := _check_action(PINE_PRACTICE, action, true, PHASE_READY)
	state.phase = PHASE_RESULT
	return {"duration": int(action.duration), "energy": int(action.costs.get("energy", 0))} if availability.ok else {}


func train_pine_from_duel(run_id: String, revision: int) -> Dictionary:
	if state.run_id != run_id or int(state.revision) != revision or duel_pine_practice_offer().is_empty():
		return _failure("请从当前切磋首胜回报选择练剑。", "stale_operation")
	var receipt_state := state
	var closed := acknowledge_result()
	if not closed.ok:
		return closed
	var trained := select_action(PINE_PRACTICE, "duel-pine-training:%s:%d" % [run_id, revision])
	if not trained.ok:
		state = receipt_state
	return trained


func duel_pine_formation_offer() -> Dictionary:
	if (not enable_duel_pine_followup or state.phase != PHASE_RESULT or state.scene != "back_mountain"
			or state.last_result.get("action_id") != PINE_PRACTICE or int(state.counts.get(PINE_PRACTICE, 0)) != 1
			or state.journal.size() < 2 or state.journal[-2].get("action_id") != DUEL_PASS
			or not _encounters.has(FORMATION_START) or not _can_prepare_formation_from_receipt()):
		return {}
	return {"duration": int(pack.actions[FORMATION_PASS].duration)}


func open_formation_from_duel_pine(run_id: String, revision: int) -> Dictionary:
	if state.run_id != run_id or int(state.revision) != revision or duel_pine_formation_offer().is_empty():
		return _failure("请从当前松风剑回报进入松院。", "stale_operation")
	return _open_formation_from_receipt("duel-pine-to-courtyard", {}, WoodenFormation.PINE_FORM)


func sweep_retry_plan() -> Dictionary:
	if (not resume_sweep_formation or state.phase != PHASE_RESULT or state.last_result.get("action_id") != SWEEP_PRACTICE
			or state.flags.get("formation_cleared", false) or not _encounters.has(FORMATION_START)):
		return {}
	for index in range(state.journal.size() - 2, -1, -1):
		var receipt: Dictionary = state.journal[index]
		if receipt.action_id != FORMATION_CLOSE:
			continue
		var plan := _decode_wooden_opening(receipt.get(SWEEP_OPENING))
		if plan.is_empty() or (plan.layout == "mobile" and not enable_mobile_challenge):
			return {}
		return plan if _can_prepare_formation_from_receipt() else {}
	return {}


func open_formation_from_sweep(run_id: String, revision: int) -> Dictionary:
	if state.run_id != run_id or state.revision != revision:
		return _failure("请从当前斜影剑回报复战。", "stale_operation")
	var plan := sweep_retry_plan()
	if plan.is_empty():
		return _failure("这次练剑回报没有可用的败阵阵形。", "formation_layout_unavailable")
	return _open_formation_from_receipt("sweep-to-courtyard", plan, WoodenFormation.SWEEP_FORM)


func pine_formation_offer(plan: Dictionary) -> Dictionary:
	if not enable_mobile_challenge or state.phase != PHASE_RESULT or state.last_result.get("action_id") != PINE_PRACTICE \
			or state.flags.get("formation_cleared", false) or not _encounters.has(FORMATION_START) \
			or plan.get("layout") != "mobile" or plan.get("form") != WoodenFormation.PINE_FORM \
			or not _can_prepare_formation_from_receipt():
		return {}
	return {"duration": int(pack.actions[FORMATION_PASS].duration)}


func open_formation_from_pine(run_id: String, revision: int, plan: Dictionary) -> Dictionary:
	if state.run_id != run_id or state.revision != revision or pine_formation_offer(plan).is_empty():
		return _failure("请从当前松风剑回报按阵谱入阵。", "stale_operation")
	return _open_formation_from_receipt("pine-to-courtyard", plan, WoodenFormation.PINE_FORM)


func _can_prepare_formation_from_receipt() -> bool:
	state.phase = PHASE_READY
	var gate := _battle_start_availability(FORMATION_START)
	state.phase = PHASE_RESULT
	return gate.ok


func _open_formation_from_receipt(source: String, plan: Dictionary = {}, required_form := "") -> Dictionary:
	var receipt_state := state
	var closed := acknowledge_result()
	if not closed.ok:
		return closed
	var operation := "%s:%s:%d" % [source, receipt_state.run_id, receipt_state.revision]
	var opened := select_mobile_formation(operation) if plan.get("layout") == "mobile" else select_action(FORMATION_START, operation)
	if not opened.ok:
		state = receipt_state
		return opened
	if not plan.is_empty() or not required_form.is_empty():
		var arena := duel_formation as WoodenFormation
		if ((not plan.is_empty() and not arena.apply_opening_plan(plan))
				or (not required_form.is_empty() and not arena.choose_form(required_form))):
			_clear_battle()
			state = receipt_state
			var reason := "无法按败阵阵形使用斜影剑。" if required_form == WoodenFormation.SWEEP_FORM else "无法按阵谱使用松风剑。"
			return _failure(reason, "formation_layout_unavailable")
	formation_entry_receipt = str(receipt_state.last_result.action_id)
	return opened


func return_to_duel_result(run_id: String, operation: String) -> Dictionary:
	if not opened_formation_from_duel:
		return _failure("此时无法回到切磋回报。", "stale_operation")
	return return_to_formation_result(run_id, operation)


func return_to_formation_result(run_id: String, operation: String) -> Dictionary:
	if (formation_entry_receipt.is_empty() or state.run_id != run_id or state.phase != PHASE
			or battle_operation != operation or duel_formation == null or duel_formation.tick != 0
			or not duel_formation.outcome.is_empty()):
		return _failure("此时无法回到布阵前的回报。", "stale_operation")
	_clear_battle()
	state.phase = PHASE_RESULT
	state.revision += 1
	last_error = ""
	return {"ok": true}


func _clear_battle() -> void:
	formation_entry_receipt = ""
	super._clear_battle()


func select_mobile_formation(operation_id := "") -> Dictionary:
	if not enable_mobile_challenge:
		return _failure("此处只开放原阵。", "formation_layout_unavailable")
	_opening_mobile_challenge = true
	var result := select_action(FORMATION_START, operation_id)
	_opening_mobile_challenge = false
	return result


func _prepare_battle(action_id: String, definition: Dictionary) -> Dictionary:
	if action_id == FORMATION_START and _opening_mobile_challenge:
		if not _apply_rehearsal_layout(definition, "mobile"):
			return {"ok": false, "reason": "冲阵资料无法读取。"}
		definition.windup_mobile_charge = true
		definition.presentation.title = "后山破阵 · 冲阵"
	return super._prepare_battle(action_id, definition)


func _make_sword_battle(action_id: String) -> DuelFormation:
	if action_id == FORMATION_START:
		var arena := WoodenFormation.new()
		if _opening_mobile_challenge:
			arena.rehearsal_layout = "mobile"
		arena.cover_available = enable_formation_cover and state.flags.get("companion_cover_learned", false)
		arena.record_opening = not sweep_remedy_line.is_empty()
		arena.record_review = archive_winning_review
		return arena
	return super._make_sword_battle(action_id)


func _battle_receipt_note(result: Dictionary) -> String:
	var note := super._battle_receipt_note(result)
	var arena := duel_formation as WoodenFormation
	if arena == null:
		return note
	var route := arena.route_summary(not wooden_mentor_lines.is_empty() and result.phase == "won")
	var report := (route + "\n" + note + "\n" + arena.cover_summary()).strip_edges()
	if arena.rehearsal_layout == "mobile" and not arena.first_charge.is_empty():
		report = (report + "\n" + CHARGE_NOTE + _charge_report(arena)).strip_edges()
	return report


func _battle_receipt_details(receipt: Dictionary, result: Dictionary) -> Dictionary:
	var details := super._battle_receipt_details(receipt, result)
	var arena := duel_formation as WoodenFormation
	if arena == null:
		return details
	if arena.record_review and receipt.action_id == FORMATION_PASS and not arena.recorded_review.is_empty():
		details[WINNING_REVIEW] = {
			"opening": _encode_wooden_opening(arena.recorded_opening()),
			"party": {"counts": state.counts.duplicate(), "flags": state.flags.duplicate(), "stats": state.stats.duplicate()},
			"cover_available": arena.cover_available, "south_blocks": arena.record_south_blocks,
			"digest": arena.review_digest(),
		}
	var remedy := arena.sweep_remedy()
	if remedy.is_empty():
		return details
	var advice := sweep_remedy_line.replace("{remaining}", str(remedy.remaining)).replace("{targets}", str(remedy.targets))
	details["message"] = "%s\n%s%s" % [details.get("message", receipt.message), SWEEP_REMEDY_NOTE, advice]
	if resume_sweep_formation:
		details[SWEEP_OPENING] = _encode_wooden_opening(remedy.opening)
	return details


func winning_review_receipt(include_debrief := false) -> Dictionary:
	if not archive_winning_review:
		return {}
	if state.phase == PHASE_RESULT and state.last_result.has(WINNING_REVIEW):
		return state.last_result.duplicate(true)
	if state.scene != "tingyu_corridor":
		return {}
	if state.phase not in [PHASE_READY, PHASE_RESULT] \
			and (not include_debrief or state.phase != PHASE_EVENT or state.get("event", {}).get("id") != DEBRIEF):
		return {}
	for receipt: Dictionary in state.journal:
		if receipt.has(WINNING_REVIEW):
			return receipt.duplicate(true)
	return {}


func restore_winning_review(receipt: Dictionary) -> WoodenFormation:
	if not _valid_winning_review(receipt.get(WINNING_REVIEW)):
		return null
	var record: Dictionary = receipt.get(WINNING_REVIEW, {})
	var plan := _decode_wooden_opening(record.get("opening"))
	var current := state
	state = current.merged(record.party, true)
	var definition := _battle_party_definition(FORMATION_START)
	state = current
	if plan.layout == "mobile":
		if not _apply_rehearsal_layout(definition, plan.layout):
			return null
		definition.windup_mobile_charge = true
	var board := WoodenFormation.new()
	board.rehearsal_layout = plan.layout
	board.cover_available = record.cover_available
	board.record_south_blocks = record.south_blocks
	board.record_review = true
	if not board.configure(definition).ok or not board.apply_opening_plan(plan):
		return null
	while board.outcome.is_empty() and board.tick < board.beat_limit:
		board.advance()
	return board if board.outcome == "胜" and board.review_digest() == record.digest else null


func winning_pine_study_offer() -> Dictionary:
	if not enable_winning_pine_study or state.phase != PHASE_RESULT or state.scene != "back_mountain" \
			or state.last_result.get("action_id") != FORMATION_PASS or int(state.counts.get(PINE_PRACTICE, 0)) > 0 \
			or not sword_techniques().has(PINE_PRACTICE):
		return {}
	var original := restore_winning_review(state.last_result)
	if original == null or original._remaining(0) != 1:
		return {}
	var borrowed := original.copy_recorded_opening(WoodenFormation.PINE_FORM) as WoodenFormation
	if borrowed == null:
		return {}
	var comparison := borrowed._copy_opening() as WoodenFormation
	while comparison.outcome.is_empty():
		comparison.advance()
	if comparison.outcome != "胜" or comparison._remaining(0) != 2 or comparison.guard_absorbed <= 0 \
			or comparison.first_form_used != WoodenFormation.PINE_FORM:
		return {}
	return {"original": original, "borrowed": borrowed, "guarded": comparison.guard_absorbed}


func _validate_result(value: Dictionary, operation_id: String, kind: String, action_id: String, wrapper: Dictionary) -> bool:
	if not value.has(SWEEP_OPENING) and not value.has(WINNING_REVIEW):
		return super._validate_result(value, operation_id, kind, action_id, wrapper)
	var copy := value.duplicate()
	if copy.has(SWEEP_OPENING):
		if kind != "action" or action_id != FORMATION_CLOSE or _decode_wooden_opening(copy[SWEEP_OPENING]).is_empty():
			return false
		copy.erase(SWEEP_OPENING)
	if copy.has(WINNING_REVIEW):
		if kind != "action" or action_id != FORMATION_PASS or not _valid_winning_review(copy[WINNING_REVIEW]):
			return false
		copy.erase(WINNING_REVIEW)
	return super._validate_result(copy, operation_id, kind, action_id, wrapper)


func _valid_winning_review(value: Variant) -> bool:
	var keys := ["opening", "party", "cover_available", "south_blocks", "digest"]
	if not value is Dictionary or not value.has_all(keys) or not _has_only_keys(value, keys):
		return false
	if _decode_wooden_opening(value.opening).is_empty() or not value.cover_available is bool or not value.south_blocks is bool:
		return false
	if not value.digest is String or value.digest.length() != 64 or not value.digest.is_valid_hex_number():
		return false
	var party: Variant = value.party
	var party_keys := ["counts", "flags", "stats"]
	return party is Dictionary and party.has_all(party_keys) and _has_only_keys(party, party_keys) \
		and _validate_counts(party.counts) and _validate_flags(party.flags) and _validate_stats(party.stats)


func _snapshot_error(candidate: Dictionary) -> String:
	var reason := super._snapshot_error(candidate)
	if not reason.is_empty():
		return reason
	var counts := {}
	for receipt: Dictionary in candidate.journal:
		if receipt.has(WINNING_REVIEW) and receipt[WINNING_REVIEW].party.counts != counts:
			return "松院战报与当时的修习记录不一致。"
		var action: String = receipt.action_id
		if not action.is_empty():
			counts[action] = int(counts.get(action, 0)) + 1
	return ""


func _encode_wooden_opening(plan: Dictionary) -> Dictionary:
	var cells: Array[Array] = []
	for cell: Vector2i in plan.cells:
		cells.append([cell.x, cell.y])
	return plan.merged({"cells": cells}, true)


func _decode_wooden_opening(value: Variant) -> Dictionary:
	if not value is Dictionary or not _encounters.has(FORMATION_START):
		return {}
	var plan: Dictionary = value
	var keys := ["cells", "routes", "form", "target", "cover", "layout"]
	if not plan.has_all(keys) or not _has_only_keys(plan, keys):
		return {}
	if (not plan.cells is Array or plan.cells.size() != 2 or not plan.routes is Array or plan.routes.size() != 2
			or not plan.cover is bool or not plan.form is String or not plan.target is String
			or plan.layout not in ["standard", "mobile"]):
		return {}
	var definition: Dictionary = _encounters[FORMATION_START].definition
	var cells: Array[Vector2i] = []
	for raw: Variant in plan.cells:
		if not raw is Array or raw.size() != 2 or not _is_integer(raw[0]) or not _is_integer(raw[1]):
			return {}
		if raw[0] < 0 or raw[0] > 2 or raw[1] < 0 or raw[1] >= int(definition.height):
			return {}
		var cell := Vector2i(int(raw[0]), int(raw[1]))
		if cell in cells or raw in definition.obstacles or raw == definition.barricades[0].pos:
			return {}
		cells.append(cell)
	if not plan.routes.all(func(route: Variant) -> bool: return route is bool):
		return {}
	if not definition.skills.any(func(skill: Dictionary) -> bool: return skill.id == plan.form):
		return {}
	if not plan.target.is_empty() and not definition.units.any(func(unit: Dictionary) -> bool:
		return unit.team == "enemy" and unit.id == plan.target):
		return {}
	return plan.merged({"cells": cells}, true)


func _charge_report(arena: WoodenFormation) -> String:
	var charge := arena.first_charge
	var description := str(charge.get("label", ""))
	if charge.charge == "release":
		description = "冲中%s，伤了 %d 点气血" % [arena.units[charge.target].short_name, charge.damage]
	return "第 %d 拍%s。" % [charge.beat, description]


func offers_sweep_review(receipt: Dictionary) -> bool:
	return not sweep_remedy_line.is_empty() and receipt.get("action_id") == FORMATION_CLOSE \
		and str(receipt.get("message", "")).contains("\n" + SWEEP_REMEDY_NOTE)


func event_view() -> Dictionary:
	var view := super.event_view()
	if wooden_mentor_lines.is_empty() or view.get("event_id") != DEBRIEF:
		return view
	var notes := _winning_formation_notes()
	var route: String = notes.route
	var opening: String = notes.opening
	var response := ""
	match str(view.node_id):
		"question":
			response = wooden_mentor_lines.get("question_recorded" if not route.is_empty() else "question_old", "")
		"blade":
			var kind := "gate" if route.contains(WoodenFormation.GATE_PASSAGE) else "south" if not route.is_empty() else "general"
			if not opening.is_empty():
				kind = "sweep" if opening.begins_with(WoodenFormation.SWEEP_REPORT) else "form"
			response = _dict_or_empty(wooden_mentor_lines.get("blade")).get(kind, "")
		"team":
			var topic := "charge" if not str(notes.charge).is_empty() else _team_review(route)
			response = _dict_or_empty(wooden_mentor_lines.get("team")).get(topic, "")
	if not response.is_empty():
		view["text"] = response.replace("{route}", route).replace("{opening}", opening).replace("{charge}", notes.charge)
	return view


func _winning_formation_notes() -> Dictionary:
	var notes := {"route": "", "opening": "", "charge": ""}
	for receipt: Dictionary in state.journal:
		if receipt.action_id != FORMATION_PASS:
			continue
		# These lines are the player's existing journal record. Preserving that receipt
		# format also lets the previous edition load saves with exact route timings.
		for line: String in str(receipt.message).split("\n", false).slice(1):
			if line.begins_with(OPENING_NOTE):
				notes.opening = line.trim_prefix(OPENING_NOTE)
			elif line.begins_with(CHARGE_NOTE):
				notes.charge = line.trim_prefix(CHARGE_NOTE)
			elif line.ends_with(WoodenFormation.GATE_PASSAGE) or line.ends_with(WoodenFormation.SOUTH_PASSAGE):
				notes.route = line
		break
	return notes


func _team_review(route: String) -> String:
	var jiang_south := route.contains("砚秋" + WoodenFormation.SOUTH_PASSAGE)
	var tinglan_south := route.contains("听岚" + WoodenFormation.SOUTH_PASSAGE)
	if jiang_south and tinglan_south:
		return "both_south"
	if jiang_south and route.contains("听岚" + WoodenFormation.GATE_PASSAGE):
		return "tinglan_gate"
	if tinglan_south and route.contains("砚秋" + WoodenFormation.GATE_PASSAGE):
		return "jiang_gate"
	if route.contains(WoodenFormation.GATE_PASSAGE):
		return "gate"
	return "south" if jiang_south or tinglan_south else "general"
