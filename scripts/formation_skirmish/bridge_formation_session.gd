extends "res://addons/cultivation_mode/duel_rematch_session.gd"

const BridgeFormation := preload("res://scripts/formation_skirmish/bridge_formation_rules.gd")
const BRIDGE_OPENING := "bridge_opening"
const BRIDGE_RETREATS := "retreated"
const REPORT_CROSSINGS := {
	REPORT_PASS: ESCORT_PASS, REPORT_CLOSE: ESCORT_CLOSE,
	RELAY_REPORT_PASS: RELAY_PASS, RELAY_REPORT_CLOSE: RELAY_CLOSE,
}

var bridge_formation: BridgeFormation
var record_bridge_opening := false
var record_bridge_retreats := false
var _dispatch_opening: Dictionary


func make_dispatch_rehearsal(encounter: String) -> BridgeFormation:
	if encounter not in [ESCORT_START, RELAY_START] or not _encounters.has(encounter) \
			or not _uses_formation(encounter) or not _battle_start_availability(encounter).ok:
		return null
	var rehearsal := BridgeFormation.new()
	return rehearsal if rehearsal.configure(_battle_party_definition(encounter)).ok else null


func make_dispatch_packing_comparison() -> BridgeFormation:
	var profile: Dictionary = _encounters.get(ESCORT_START, {})
	if not profile.has("sheltered") or not _uses_formation(ESCORT_START) or not _battle_start_availability(ESCORT_START).ok:
		return null
	var near_bank := bool(state.flags.get(profile.shelter_flag, false))
	var alternative: Dictionary = profile.definition if near_bank else profile.sheltered
	var definition := _battle_party_definition(ESCORT_START)
	definition.objective = alternative.objective.duplicate(true)
	definition.obstacles = alternative.obstacles.duplicate(true)
	definition.presentation.open_log = alternative.presentation.open_log
	var comparison := BridgeFormation.new()
	return comparison if comparison.configure(definition).ok else null


func begin_bridge_with_plan(encounter: String, cells: Array[Vector2i], guard: bool, tide: bool) -> Dictionary:
	if encounter not in [ESCORT_START, RELAY_START] or not _encounters.has(encounter) or not _uses_formation(encounter):
		return _failure("当前没有可出发的护运。", "invalid_dispatch")
	_dispatch_opening = {"cells": cells, "guard": guard, "tide": tide}
	var result := select_action(encounter)
	_dispatch_opening = {}
	return result


func _prepare_battle(action_id: String, definition: Dictionary) -> Dictionary:
	if not _uses_formation(action_id):
		return super._prepare_battle(action_id, definition)
	var candidate := BridgeFormation.new()
	var result := candidate.configure(definition)
	if result.ok:
		if not _dispatch_opening.is_empty():
			if not candidate.choose_returning_tide(_dispatch_opening.tide) or not candidate.deploy_lineup(_dispatch_opening.cells):
				return {"ok": false, "reason": "此阵无法用于本次护运，请调整站位或起手。"}
			candidate.set_basket_guard(_dispatch_opening.guard)
		bridge_formation = candidate
	return result


func _uses_formation(action_id: String) -> bool:
	return action_id == ESCORT_START


func _battle_active() -> bool:
	return bridge_formation != null or super._battle_active()


func _battle_snapshot() -> Dictionary:
	return bridge_formation.settlement() if bridge_formation != null else super._battle_snapshot()


func _abandon_battle() -> void:
	if bridge_formation == null:
		super._abandon_battle()
	else:
		bridge_formation.abandon()


func _clear_battle() -> void:
	bridge_formation = null
	super._clear_battle()


func bridge_report_after_return() -> String:
	if state.phase != PHASE_RESULT or state.scene != "tingyu_corridor" or state.last_result.get("action_id") != "return_from_town":
		return ""
	var action := pending_escort_report()
	return action if pack.actions.has(action) else ""


func report_bridge_after_return(run_id: String, revision: int) -> Dictionary:
	var action := bridge_report_after_return()
	if state.run_id != run_id or state.revision != revision or action.is_empty():
		return _failure("请从当前返廊回报复命。", "stale_operation")
	var receipt_state := state
	var closed := acknowledge_result()
	if not closed.ok:
		return closed
	var reported := select_action(action, "bridge-return-report:%s:%d" % [run_id, revision])
	if not reported.ok:
		state = receipt_state
	return reported


func bridge_report_study(include_redeployment := false) -> Dictionary:
	if not record_bridge_opening or state.scene != "tingyu_corridor" or state.phase not in [PHASE_RESULT, PHASE_READY]:
		return {}
	var crossing := str(REPORT_CROSSINGS.get(state.last_result.get("action_id"), ""))
	if crossing.is_empty():
		return {}
	for index in range(state.journal.size() - 1, -1, -1):
		var entry: Dictionary = state.journal[index]
		if entry.action_id != crossing:
			continue
		var opening: Dictionary = entry.get(BRIDGE_OPENING, {})
		var board := _recorded_bridge_board(crossing, opening)
		if board == null:
			return {}
		var facts: Dictionary = entry.get(FACTS, {})
		var orders := board.compare_guard_orders()
		var original: Dictionary = orders[int(board.basket_guard)]
		if (original.won != (facts.get("outcome") == "victory")
				or original.durability[-1] != int(facts.get("basket_hp", -1))):
			return {}
		var study := {"board": board, "hp": facts.basket_hp, "max_hp": facts.basket_max_hp,
			"other_hp": orders[int(not board.basket_guard)].durability[-1],
			"relay": crossing in [RELAY_PASS, RELAY_CLOSE],
			"near_bank": opening.party.flags.get("herb_delivery_sorted", false), "time": entry.before}
		if include_redeployment:
			var retreated: Array[String] = []
			for member in board.deploy_count:
				if original.retreats.has(member):
					retreated.append(board.units[member].id)
			if retreated == facts.get(BRIDGE_RETREATS, retreated):
				study.suggestion = board.suggest_redeployment(study.hp, retreated, original.won)
		return study
	return {}


func _battle_receipt_details(receipt: Dictionary, result: Dictionary) -> Dictionary:
	var details := super._battle_receipt_details(receipt, result)
	if record_bridge_retreats and bridge_formation != null and result.outcome != "abandoned":
		var retreated := bridge_formation.allied_retreats()
		if not retreated.is_empty():
			details[FACTS][BRIDGE_RETREATS] = retreated
	if (not record_bridge_opening or bridge_formation == null or bridge_formation.opening_cells.size() != 2
			or result.outcome == "abandoned"):
		return details
	var cells: Array = []
	for cell: Vector2i in bridge_formation.opening_cells:
		cells.append([cell.x, cell.y])
	details[BRIDGE_OPENING] = {
		"cells": cells, "guard": bridge_formation.basket_guard, "tide": bridge_formation.returning_tide_selected,
		"party": {"counts": state.counts, "flags": state.flags, "stats": state.stats},
	}
	return details


func _validate_result(value: Dictionary, operation_id: String, kind: String, action_id: String, wrapper: Dictionary) -> bool:
	var facts: Variant = value.get(FACTS)
	var has_retreats: bool = facts is Dictionary and facts.has(BRIDGE_RETREATS)
	if not value.has(BRIDGE_OPENING) and not has_retreats:
		return super._validate_result(value, operation_id, kind, action_id, wrapper)
	if kind != "action" or action_id not in CROSSINGS or not facts is Dictionary or facts.get("outcome") == "abandoned":
		return false
	if value.has(BRIDGE_OPENING) and _recorded_bridge_board(action_id, value[BRIDGE_OPENING]) == null:
		return false
	var copy := value.duplicate()
	copy.erase(BRIDGE_OPENING)
	if has_retreats:
		var retreated: Variant = facts[BRIDGE_RETREATS]
		if retreated not in [["jiang"], ["tinglan"], ["jiang", "tinglan"]]:
			return false
		if retreated.size() == 2 and facts.get("outcome") != "defeat":
			return false
		copy[FACTS] = facts.duplicate()
		copy[FACTS].erase(BRIDGE_RETREATS)
	return super._validate_result(copy, operation_id, kind, action_id, wrapper)


func _snapshot_error(candidate: Dictionary) -> String:
	var reason := super._snapshot_error(candidate)
	if not reason.is_empty():
		return reason
	var previous_counts := {}
	for entry: Dictionary in candidate.journal:
		if entry.has(BRIDGE_OPENING):
			var party: Dictionary = entry[BRIDGE_OPENING].party
			if party.counts != previous_counts or party.flags.get("companion_cover_learned") != entry[FACTS].cover_known:
				return "石桥原阵与当时的修习记录不一致。"
		var action: String = entry.action_id
		if not action.is_empty():
			previous_counts[action] = int(previous_counts.get(action, 0)) + 1
	return ""


func _recorded_bridge_board(crossing: String, value: Variant) -> BridgeFormation:
	if not value is Dictionary or not _has_only_keys(value, ["cells", "guard", "tide", "party"]):
		return null
	var entry: Dictionary = value
	if not entry.guard is bool or not entry.tide is bool or not entry.cells is Array or entry.cells.size() != 2:
		return null
	var party: Variant = entry.party
	if (not party is Dictionary or not _has_only_keys(party, ["counts", "flags", "stats"])
			or not _validate_counts(party.counts) or not _validate_flags(party.flags) or not _validate_stats(party.stats)):
		return null
	var encounter := ESCORT_START if crossing in [ESCORT_PASS, ESCORT_CLOSE] else RELAY_START
	if not _encounters.has(encounter):
		return null
	var current := state
	state = current.merged(party, true)
	var definition := _battle_party_definition(encounter)
	state = current
	var board := BridgeFormation.new()
	if not board.configure(definition).ok:
		return null
	var cells: Array[Vector2i] = []
	for point: Variant in entry.cells:
		if not point is Array or point.size() != 2 or not _is_integer(point[0]) or not _is_integer(point[1]):
			return null
		if point[0] < 0 or point[0] >= board.board_size.x or point[1] < 0 or point[1] >= board.board_size.y:
			return null
		cells.append(Vector2i(int(point[0]), int(point[1])))
	return board if board.deploy_lineup(cells) and board.set_basket_guard(entry.guard) and board.choose_returning_tide(entry.tide) else null


func _battle_receipt_note(result: Dictionary) -> String:
	var note := super._battle_receipt_note(result)
	if bridge_formation == null:
		return note
	if result.pierce_uses > 0:
		note += " 砚秋用穿云剑出手 %d 次。" % int(result.pierce_uses)
	if result.guarded_damage > 0:
		note += " 首拍调息挡下 %d 点伤害。" % int(result.guarded_damage)
	if bridge_formation.basket_guard and result.round > 0:
		note += " 听岚按守篓布阵。"
	var opening := bridge_formation.returning_tide_report()
	if not opening.is_empty():
		note += " " + opening
	if record_bridge_retreats and result.outcome != "abandoned":
		for member: String in bridge_formation.allied_retreats():
			note += " %s退阵。" % BridgeFormation.SHORT_NAMES[member]
	return note
