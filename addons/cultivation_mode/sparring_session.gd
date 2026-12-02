extends "res://addons/cultivation_mode/session.gd"

const Rules = preload("res://addons/cultivation_mode/sparring_rules.gd")
const ENCOUNTER_PATH := "res://games/shu_sparring/encounter.json"
const ESCORT_PATH := "res://games/shu_bridge_escort/bridge_encounter.json"
const RELAY_PATH := "res://games/shu_bridge_relay/relay_encounter.json"
const DUEL_PATH := "res://games/shu_mountain_duel/duel_encounter.json"
const FORMATION_PATH := "res://games/shu_formation_trial/formation_encounter.json"
const START := "begin_sparring"
const PASS := "sparring_pass"
const CLOSE := "sparring_close"
const ESCORT_START := "begin_escort"
const ESCORT_PASS := "escort_pass"
const ESCORT_CLOSE := "escort_close"
const REPORT_PASS := "escort_report_pass"
const REPORT_CLOSE := "escort_report_close"
const RELAY_START := "begin_escort_relay"
const RELAY_PASS := "escort_relay_pass"
const RELAY_CLOSE := "escort_relay_close"
const RELAY_REPORT_PASS := "escort_relay_report_pass"
const RELAY_REPORT_CLOSE := "escort_relay_report_close"
const DUEL_START := "begin_mountain_duel"
const DUEL_PASS := "mountain_duel_pass"
const DUEL_CLOSE := "mountain_duel_close"
const FORMATION_START := "begin_formation_trial"
const FORMATION_PASS := "formation_trial_pass"
const FORMATION_CLOSE := "formation_trial_close"
const COMPANION_LESSONS := ["companion_training", "escort_cover_training"]
const SETTLEMENTS := [PASS, CLOSE, ESCORT_PASS, ESCORT_CLOSE, RELAY_PASS, RELAY_CLOSE,
	DUEL_PASS, DUEL_CLOSE, FORMATION_PASS, FORMATION_CLOSE]
const PHASE := "sparring"

var _encounters: Dictionary = {}
var _active_encounter := ""
var battle: Rules
var battle_operation := ""
var swordbook_training: Variant = null


func configure(data: Dictionary) -> Dictionary:
	var exercise := _load_encounter(data, "sparring", ENCOUNTER_PATH, START, PASS, CLOSE)
	if not exercise.ok:
		return exercise
	var encounters := {START: exercise.profile}
	if data.has("bridge_escort"):
		var escort := _load_encounter(data, "bridge_escort", ESCORT_PATH, ESCORT_START, ESCORT_PASS, ESCORT_CLOSE)
		if not escort.ok:
			return escort
		encounters[ESCORT_START] = escort.profile
	if data.has("bridge_relay"):
		var relay := _load_encounter(data, "bridge_relay", RELAY_PATH, RELAY_START, RELAY_PASS, RELAY_CLOSE)
		if not relay.ok:
			return relay
		encounters[RELAY_START] = relay.profile
	if data.has("mountain_duel"):
		var duel := _load_encounter(data, "mountain_duel", DUEL_PATH, DUEL_START, DUEL_PASS, DUEL_CLOSE)
		if not duel.ok:
			return duel
		encounters[DUEL_START] = duel.profile
	if data.has("formation_trial"):
		var formation := _load_encounter(data, "formation_trial", FORMATION_PATH, FORMATION_START, FORMATION_PASS, FORMATION_CLOSE)
		if not formation.ok:
			return formation
		encounters[FORMATION_START] = formation.profile
	_encounters = encounters
	return super.configure(data)


func _load_encounter(data: Dictionary, field: String, path: String, start_id: String, pass_id: String, close_id: String) -> Dictionary:
	var raw := FileAccess.get_file_as_string(path)
	var config: Dictionary = _dict_or_empty(data.get(field))
	var value: Variant = JSON.parse_string(raw)
	if not value is Dictionary or raw.sha256_text() != config.get("encounter_sha256", ""):
		return _failure("交手资料缺失或版本不符。", "invalid_sparring")
	var training: Array = [_dict_or_empty(value.get("training"))]
	if swordbook_training != null:
		var swordbook := _add_swordbook_training(value)
		if swordbook.is_empty():
			return _failure("五剑实战资料无效。", "invalid_sparring")
		training.append(swordbook)
	for lesson: String in COMPANION_LESSONS:
		if not data.has(lesson) or field == "mountain_duel":
			continue
		if lesson == "escort_cover_training" and start_id not in [ESCORT_START, RELAY_START]:
			continue
		var companion := _dict_or_empty(data.get(lesson))
		var skill := _dict_or_empty(companion.get("skill"))
		if not value.get("skills") is Array or not skill.get("id") is String or not companion.get("action") is String:
			return _failure("同门合练资料无效。", "invalid_sparring")
		value.skills.append(skill)
		training.append({"actor": companion.get("actor"), "unlocks": {skill.id: companion.action}})
	var candidate := Rules.new()
	var checked := candidate.configure(value)
	if not checked.ok:
		return checked
	var actions: Dictionary = data.get("actions", {})
	var start: Dictionary = actions.get(start_id, {})
	for id: String in [start_id, pass_id, close_id]:
		var action: Dictionary = actions.get(id, {})
		if (not action.get("menu", false) or action.get("duration") != start.get("duration")
				or action.get("scenes") != start.get("scenes") or action.get("event", "") != ""
				or action.get("target_scene", "") != "" or action.has("presentation")):
			return _failure("交手入口与结算规矩不一致。", "invalid_sparring")
	var requirements := {}
	for study: Dictionary in training:
		var trainee: Dictionary = candidate.unit(str(study.get("actor", "")))
		if trainee.get("team") != "player" or not study.get("unlocks") is Dictionary:
			return _failure("缺少场上武学的修习对应。", "invalid_sparring")
		for skill: String in study.unlocks:
			var practice: Dictionary = actions.get(study.unlocks[skill], {})
			if (not practice.get("show_count", false) or skill in trainee.skills
					or not value.skills.any(func(item: Dictionary) -> bool: return item.id == skill)):
				return _failure("场上武学未对应修习。", "invalid_sparring")
			requirements[skill] = {"actor": study.actor, "label": str(practice.label)}
	value["training_requirements"] = requirements
	var profile := {"definition": value, "training": training, "pass_action": pass_id, "close_action": close_id}
	if value.has("shelter"):
		var shelter: Dictionary = _dict_or_empty(value.get("shelter"))
		var initial_flags: Dictionary = _dict_or_empty(data.get("initial_flags"))
		var flag := str(shelter.get("flag", ""))
		if not initial_flags.has(flag) or not shelter.has_all(["objective", "obstacles", "open_log"]):
			return _failure("缺少桥头分装的布阵规则。", "invalid_sparring")
		var sheltered: Dictionary = value.duplicate(true)
		sheltered.objective = shelter.objective
		sheltered.obstacles = shelter.obstacles
		sheltered.presentation["open_log"] = shelter.open_log
		checked = candidate.configure(sheltered)
		if not checked.ok:
			return checked
		profile["shelter_flag"] = flag
		profile["sheltered"] = sheltered
	return {"ok": true, "profile": profile}


func _add_swordbook_training(encounter: Dictionary) -> Dictionary:
	var school := _dict_or_empty(swordbook_training)
	var techniques := _dict_or_empty(school.get("techniques"))
	if techniques.is_empty() or not school.get("actor") is String or not encounter.get("skills") is Array:
		return {}
	var unlocks := {}
	for practice: String in techniques:
		var skill := _dict_or_empty(techniques[practice])
		if not skill.get("id") is String or unlocks.has(skill.id):
			return {}
		encounter.skills.append(skill)
		unlocks[skill.id] = practice
	return {"actor": school.actor, "unlocks": unlocks}


func sword_techniques() -> Dictionary:
	var profile: Dictionary = _encounters.get(FORMATION_START, {})
	if profile.is_empty():
		return {}
	var practice_by_skill := {}
	for study: Dictionary in profile.training:
		if study.actor == "jiang":
			practice_by_skill.merge(study.unlocks)
	var techniques := {}
	for skill: Dictionary in profile.definition.skills:
		if practice_by_skill.has(skill.id):
			techniques[practice_by_skill[skill.id]] = skill.duplicate(true)
	return techniques


func start_new() -> Dictionary:
	var result := super.start_new()
	if result.ok:
		_clear_battle()
	return result


func restore(candidate: Dictionary) -> Dictionary:
	if _battle_active():
		return _failure("交手结束后方可读档。", "busy")
	return super.restore(candidate)


func relay_day() -> int:
	if not _encounters.has(RELAY_START):
		return 0
	for entry: Dictionary in state.journal:
		if entry.action_id == ESCORT_CLOSE:
			return int(entry.before.day) + 1
	return 0


func relay_status(day: int) -> String:
	var flags: Dictionary = state.flags
	if not flags.get("escort_resolved", false) or flags.get("escort_delivered", false):
		return ""
	var opening := relay_day()
	if opening == 0:
		return ""
	if flags.get("escort_relay_resolved", false):
		return "delivered" if flags.escort_relay_delivered else "closed"
	if not flags.get("escort_reported", false):
		return "before_report"
	return "ready" if day >= opening else "wait_day"


func _snapshot_error(candidate: Dictionary) -> String:
	var reason := super._snapshot_error(candidate)
	if not reason.is_empty():
		return reason
	if _encounters.has(DUEL_START):
		var victories := int(candidate.counts.get(DUEL_PASS, 0))
		var flag: String = pack.actions[DUEL_PASS].once_key
		if victories > 1 or bool(candidate.flags.get(flag, false)) != (victories == 1):
			return "剑坪切磋进度与行旅记录不一致。"
	if _encounters.has(FORMATION_START):
		var victories := int(candidate.counts.get(FORMATION_PASS, 0))
		var cleared: bool = candidate.flags.formation_cleared
		if victories > 1 or cleared != (victories == 1) or (cleared and not candidate.flags.mountain_duel_won):
			return "后山破阵进度与行旅记录不一致。"
	if pack.has("delivery_followup"):
		var copied := int(candidate.counts.get("copy_handoff_receipt", 0))
		var fulfilled: bool = candidate.flags.escort_delivered or candidate.flags.escort_relay_resolved
		if copied > 1 or candidate.flags.handoff_copied != (copied == 1) or (copied == 1 and not fulfilled):
			return "药铺回条进度与交运记录不一致。"
	if not _encounters.has(RELAY_START):
		return ""
	var first_close := 0
	var first_report := false
	var outcome := ""
	var report := ""
	for entry: Dictionary in candidate.journal:
		var id: String = entry.action_id
		match id:
			ESCORT_CLOSE:
				first_close = int(entry.before.day)
			REPORT_CLOSE:
				first_report = true
			RELAY_PASS, RELAY_CLOSE:
				if first_close == 0 or not first_report or int(entry.before.day) <= first_close or not outcome.is_empty():
					return "补运回执与首趟日期或复命记录不一致。"
				outcome = id
			RELAY_REPORT_PASS, RELAY_REPORT_CLOSE:
				var expected := RELAY_REPORT_PASS if outcome == RELAY_PASS else RELAY_REPORT_CLOSE
				if outcome.is_empty() or id != expected or not report.is_empty():
					return "补运复命与实际结果不一致。"
				report = id
	var flags: Dictionary = candidate.flags
	for lesson: String in COMPANION_LESSONS:
		if not pack.has(lesson):
			continue
		var action_id: String = pack[lesson].action
		var once_key: String = pack.actions[action_id].get("once_key", "")
		var count := int(candidate.counts.get(action_id, 0))
		if count > 1 or bool(flags.get(once_key, false)) != (count == 1):
			return "同门合练进度与行旅记录不一致。"
	if (flags.escort_relay_resolved != (not outcome.is_empty()) or flags.escort_relay_delivered != (outcome == RELAY_PASS)
			or flags.escort_relay_reported != (not report.is_empty())):
		return "补运进度与交运簿不一致。"
	return ""


func available_actions(include_forecast: bool = false) -> Array[Dictionary]:
	var available: Array[Dictionary] = super.available_actions(include_forecast)
	var report := pending_escort_report()
	return available.filter(func(action: Dictionary) -> bool:
		var id := str(action.id)
		if id in [REPORT_PASS, REPORT_CLOSE, RELAY_REPORT_PASS, RELAY_REPORT_CLOSE]:
			return id == report
		return id not in [ESCORT_START, RELAY_START] and id not in SETTLEMENTS
	)


func pending_escort_report() -> String:
	var flags: Dictionary = state.get("flags", {})
	if flags.get("escort_resolved", false) and not flags.get("escort_reported", false):
		return REPORT_PASS if flags.get("escort_delivered", false) else REPORT_CLOSE
	if flags.get("escort_relay_resolved", false) and not flags.get("escort_relay_reported", false):
		return RELAY_REPORT_PASS if flags.get("escort_relay_delivered", false) else RELAY_REPORT_CLOSE
	return ""


func select_action(action_id: String, operation_id: String = "") -> Dictionary:
	if action_id in SETTLEMENTS:
		return _failure("请由当前交手提交结果。", "reserved_action")
	if not _encounters.has(action_id):
		return super.select_action(action_id, operation_id)
	var availability := _battle_start_availability(action_id)
	if not availability.ok:
		return _failure(availability.reason, availability.code)
	var op := _next_operation_id() if operation_id.is_empty() else operation_id
	if state.receipts.has(op):
		return _failure("这次交手已经结算。", "operation_mismatch")
	var setup := _prepare_battle(action_id, _battle_party_definition(action_id))
	if not setup.ok:
		return _failure(setup.reason, "invalid_sparring")
	battle_operation = op
	_active_encounter = action_id
	state.phase = PHASE
	state.revision += 1
	last_error = ""
	return {"ok": true}


func _battle_start_availability(action_id: String) -> Dictionary:
	if _battle_active():
		return {"ok": false, "reason": "交手正在进行。", "code": "busy"}
	var original_phase: String = state.phase
	if action_id in [ESCORT_START, RELAY_START]:
		var receipt: Dictionary = state.last_result
		if original_phase != PHASE_RESULT or receipt.get("interaction_id") != "bridge_post" or receipt.get("action_id") != "read_bridge_post":
			return {"ok": false, "reason": "请走到交运木牌前查看。", "code": "escort_post_required"}
		if action_id == RELAY_START and relay_status(int(state.day)) != "ready":
			return {"ok": false, "reason": "先返山复命，首趟撤回的次日起可补运。", "code": "relay_not_ready"}
		state.phase = PHASE_READY
	var availability := _check_action(action_id, pack.actions[action_id], true, PHASE_READY)
	state.phase = original_phase
	return availability


func _prepare_battle(_action_id: String, definition: Dictionary) -> Dictionary:
	var candidate := Rules.new()
	var setup := candidate.configure(definition)
	if setup.ok:
		battle = candidate
	return setup


func _battle_active() -> bool:
	return battle != null


func _battle_snapshot() -> Dictionary:
	return battle.snapshot()


func _clear_battle() -> void:
	battle = null
	battle_operation = ""
	_active_encounter = ""


func _battle_party_definition(action_id: String) -> Dictionary:
	var profile: Dictionary = _encounters[action_id]
	var definition := _battle_definition(profile).duplicate(true)
	for study: Dictionary in profile.training:
		for member: Dictionary in definition.units:
			if member.id != study.actor:
				continue
			for skill: String in study.unlocks:
				if int(state.counts.get(study.unlocks[skill], 0)) > 0:
					member.skills.append(skill)
			break
	return definition


func escort_briefing() -> String:
	var profile: Dictionary = _encounters.get(ESCORT_START, {})
	if profile.is_empty():
		return ""
	return str(_battle_definition(profile).get("presentation", {}).get("open_log", ""))


func _battle_definition(profile: Dictionary) -> Dictionary:
	if state.flags.get(profile.get("shelter_flag", ""), false):
		return profile.sheltered
	return profile.definition


func is_escort_battle() -> bool:
	return _active_encounter in [ESCORT_START, RELAY_START]


func abandon_sparring(run_id: String, operation_id: String) -> Dictionary:
	if run_id != state.run_id or operation_id != battle_operation or state.phase != PHASE or not _battle_active():
		return _failure("当前没有这场交手。", "stale_operation")
	_abandon_battle()
	return finish_sparring(run_id, operation_id)


func _abandon_battle() -> void:
	battle.abandon()


func finish_sparring(run_id: String, operation_id: String) -> Dictionary:
	if state.run_id != run_id:
		return _failure("这次交手已过期。", "stale_run")
	var prior: Dictionary = state.receipts.get(operation_id, {})
	if prior.get("action_id") in SETTLEMENTS:
		return _duplicate_result(prior)
	if not _battle_active() or battle_operation != operation_id or state.phase != PHASE:
		return _failure("当前没有这场交手。", "stale_operation")
	var result := _battle_snapshot()
	if result.phase not in ["won", "lost"]:
		return _failure("先完成交手或离场。", "not_terminal")
	var profile: Dictionary = _encounters[_active_encounter]
	var action_id := _battle_completion_action(profile, result)
	state.phase = PHASE_READY
	var settled := _prepare_action(action_id, pack.actions[action_id], operation_id, "action", {})
	state.phase = PHASE
	if not settled.ok:
		return _failure(settled.reason, settled.code)
	var receipt: Dictionary = settled.result
	var details := _battle_receipt_details(receipt, result)
	if not details.is_empty():
		receipt.merge(details, true)
		var staged: Dictionary = settled.state
		staged.last_result = receipt.duplicate(true)
		_update_receipt_result(staged, receipt)
		staged.journal = _journal_with_result(staged.journal, receipt)
	state = settled.state
	_clear_battle()
	last_error = ""
	return settled.result.duplicate(true)


func _battle_completion_action(profile: Dictionary, result: Dictionary) -> String:
	return profile.pass_action if result.phase == "won" else profile.close_action


func _battle_receipt_details(receipt: Dictionary, result: Dictionary) -> Dictionary:
	var note := _battle_receipt_note(result)
	return {} if note.is_empty() else {"message": "%s\n%s" % [receipt.message, note]}


func _battle_receipt_note(_battle_result: Dictionary) -> String:
	return ""
