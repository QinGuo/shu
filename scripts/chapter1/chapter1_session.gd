extends "res://scripts/formation_skirmish/trial_formation_session.gd"

## Unified Chapter 1 ("蜀山三日") EngineSession subclass.
## Adds:
##  - Mountain Gate stroll -> Uncle Yu Guantao encounter on Day >= 2
##  - Ferry Ledger second town case (Day 2 through Day 3 午时 window, 3 resolution routes)
##  - Courtyard Real-Human Skirmish (2v2 human martial test in Pine Courtyard)
##  - Objective 3-day Chapter Summary aggregator (no numeric grade)

const COURTYARD_HUMAN_START := "begin_courtyard_human_duel"
const CourtyardHumanRules := preload("res://scripts/chapter1/courtyard_human_rules.gd")
const WentianBossRules := preload("res://scripts/chapter1/wentian_boss_rules.gd")
const Chapter1BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const Chapter1SliceDirector := preload("res://scripts/chapter1/chapter1_slice_director.gd")
const ShuRomanceStateCls := preload("res://scripts/chapter1/shu_romance_state.gd")
const ShuPersonaStateCls := preload("res://scripts/chapter1/shu_persona_state.gd")
const ShuChronicleLedgerCls := preload("res://scripts/chapter1/shu_chronicle_ledger.gd")
const COURTYARD_HUMAN_PASS := "courtyard_human_pass"
const COURTYARD_HUMAN_CLOSE := "courtyard_human_close"
const WENTIAN_BOSS_START := "begin_wentian_boss_trial"
const WENTIAN_BOSS_PASS := "wentian_boss_pass"
const WENTIAN_BOSS_CLOSE := "wentian_boss_close"
const STROLL_GATE := "stroll_mountain_gate"
const MEET_GUANTAO := "meet_uncle_guantao"
const FERRY_OPEN := "open_ferry_ledger"
const FERRY_RESOLVE := "open_ferry_resolution"
const FERRY_MISSED := "ferry_missed_notice"
const FERRY_ARCHIVE := "resolve_ferry_archive"
const RECORD_CHENGDU := "record_chengdu_chronicle"
const RECORD_HANGZHOU := "record_hangzhou_chronicle"

var courtyard_human_board: WoodenFormation
var _courtyard_human_active := false
var wentian_boss_board: WoodenFormation
var _wentian_boss_active := false
var persona_state: RefCounted = ShuPersonaStateCls.new()
var chronicle_ledger: RefCounted = ShuChronicleLedgerCls.new()


func start_new() -> Dictionary:
	var res := super.start_new()
	if bool(res.get("ok", false)):
		reset_narrative_ledgers()
	return res


func reset_narrative_ledgers() -> void:
	persona_state = ShuPersonaStateCls.new()
	chronicle_ledger = ShuChronicleLedgerCls.new()


func export_narrative_bundle() -> Dictionary:
	var p_dict: Dictionary = persona_state.call("to_dict") as Dictionary if persona_state != null else {}
	var c_dict: Dictionary = chronicle_ledger.call("to_dict") as Dictionary if chronicle_ledger != null else {}
	return {
		"persona": p_dict,
		"chronicle": c_dict,
	}


func import_narrative_bundle(bundle: Dictionary) -> void:
	if bundle.get("persona") is Dictionary:
		persona_state = ShuPersonaStateCls.from_dict(bundle["persona"] as Dictionary)
	else:
		persona_state = ShuPersonaStateCls.new()
	if bundle.get("chronicle") is Dictionary:
		chronicle_ledger = ShuChronicleLedgerCls.from_dict(bundle["chronicle"] as Dictionary)
	else:
		chronicle_ledger = ShuChronicleLedgerCls.new()


func save_narrative_sidecar(base_dir := "user://shu_narrative") -> void:
	var rid := str(state.get("run_id", ""))
	if rid.is_empty():
		return
	if persona_state != null:
		ShuPersonaStateCls.save_for_run(rid, persona_state, base_dir)
	if chronicle_ledger != null:
		ShuChronicleLedgerCls.save_for_run(rid, chronicle_ledger, base_dir)


func load_narrative_sidecar(base_dir := "user://shu_narrative") -> void:
	var rid := str(state.get("run_id", ""))
	if rid.is_empty():
		reset_narrative_ledgers()
		return
	persona_state = ShuPersonaStateCls.load_for_run(rid, base_dir)
	chronicle_ledger = ShuChronicleLedgerCls.load_for_run(rid, base_dir)


func ferry_window_open() -> bool:
	var day := int(state.get("day", 1))
	var slot := int(state.get("slot", 0))
	return day == 2 or (day == 3 and slot <= 3)


func ferry_window_missed() -> bool:
	var day := int(state.get("day", 1))
	var slot := int(state.get("slot", 0))
	return day > 3 or (day == 3 and slot > 3)


func ferry_clues_count() -> int:
	var flags: Dictionary = state.get("flags", {})
	var count := 0
	for k: String in ["ferry_clue_receipt", "ferry_clue_book", "ferry_clue_herbs"]:
		if bool(flags.get(k, false)):
			count += 1
	return count


func ferry_case_status() -> String:
	var flags: Dictionary = state.get("flags", {})
	if bool(flags.get("ferry_resolved_herb", false)):
		return "已结 · 药理辨潮"
	if bool(flags.get("ferry_resolved_archive", false)):
		return "已结 · 核册对笔"
	if bool(flags.get("ferry_resolved_mediate", false)):
		return "已结 · 居中调停"
	if bool(flags.get("ferry_case_missed", false)):
		return "已过第三日午时封单"
	if bool(flags.get("ferry_case_opened", false)):
		if ferry_window_missed():
			return "已过封单时辰 · 回行栈查看"
		return "核查中（线索 %d/3 · 第3日午时前）" % ferry_clues_count()
	if ferry_window_open():
		return "行栈何守川有药单待核（第3日午时前）"
	return ""


func can_resolve_ferry_archive() -> bool:
	var flags: Dictionary = state.get("flags", {})
	var stats: Dictionary = state.get("stats", {})
	return bool(flags.get("archive_sense_learned", false)) or int(stats.get("understanding", 0)) >= 6


func uncle_guantao_present() -> bool:
	var flags: Dictionary = state.get("flags", {})
	return int(state.get("day", 1)) >= 2 and not bool(flags.get("uncle_guantao_met", false))


func enable_slice_mode() -> void:
	if state.get("flags") is Dictionary:
		state["flags"]["slice_mode"] = true


func enable_journey_mode() -> void:
	if state.get("flags") is Dictionary:
		var fl: Dictionary = state["flags"] as Dictionary
		fl["journey_mode"] = true
		fl["slow_roam_mode"] = true


func is_journey_mode() -> bool:
	return bool(state.get("flags", {}).get("journey_mode", false))


func restore(candidate: Dictionary) -> Dictionary:
	if candidate is Dictionary and not pack.is_empty():
		var migrated: Dictionary = candidate.duplicate(true)
		if migrated.get("stats") is Dictionary:
			var st: Dictionary = migrated["stats"] as Dictionary
			var valid_stat_ids := {}
			for raw_rule: Variant in _array_or_empty(_dict_or_empty(pack.get("rules", {})).get("stats", [])):
				if raw_rule is Dictionary:
					var r: Dictionary = raw_rule as Dictionary
					var sid := str(r.get("id", ""))
					if not sid.is_empty():
						valid_stat_ids[sid] = true
						if not st.has(sid):
							st[sid] = int(r.get("initial", 0))
			for extra_sk: Variant in st.keys():
				var extra_sk_s := str(extra_sk)
				if not valid_stat_ids.has(extra_sk_s):
					st.erase(extra_sk)
		if migrated.get("flags") is Dictionary:
			var fl: Dictionary = migrated["flags"] as Dictionary
			if fl.has("sword_heart_stance"):
				var leg_stance := str(fl.get("sword_heart_stance", ""))
				var is_legacy_save := not bool(fl.get("rm_active", false))
				if leg_stance == "break_hypocrisy":
					fl["jianxin_choice_blade"] = true
					if is_legacy_save:
						fl["rm_oath_hypocrisy"] = true
				elif leg_stance == "middle_way":
					fl["jianxin_choice_balance"] = true
					if is_legacy_save:
						fl["rm_oath_middle"] = true
				elif leg_stance == "show_force" and is_legacy_save:
					fl["rm_oath_force"] = true
				elif leg_stance == "protect_folk":
					fl["jianxin_choice_shield"] = true
				fl.erase("sword_heart_stance")
			if migrated.get("romance") is Dictionary:
				var legacy_rm: Variant = ShuRomanceStateCls.from_dict(migrated["romance"] as Dictionary)
				legacy_rm.write_to_flags(fl, true)
				migrated.erase("romance")
			elif migrated.has("romance"):
				migrated.erase("romance")
			# 旧十章档没有城内位置。已办完成都差事的只补抵达，不把人拉回城。
			if not fl.has("journey_in_chengdu") and fl.get("journey_departed_shushan", false):
				if fl.get("chengdu_escort_won", false) or fl.get("ch2_chengdu_won", false) or fl.get("journey_chengdu_cleared", false):
					fl["journey_chengdu_arrived"] = true
			var init_f: Dictionary = _dict_or_empty(pack.get("initial_flags", {}))
			for fk: Variant in init_f.keys():
				if not fl.has(fk):
					fl[fk] = bool(init_f[fk])
		var res_mig := super.restore(migrated)
		if bool(res_mig.get("ok", false)):
			load_narrative_sidecar()
		return res_mig
	var res_raw := super.restore(candidate)
	if bool(res_raw.get("ok", false)):
		load_narrative_sidecar()
	return res_raw


func is_slice_mode() -> bool:
	return bool(state.get("flags", {}).get("slice_mode", false))


func is_month_mode() -> bool:
	return bool(state.get("flags", {}).get("month_mode_active", false))


func is_year_mode() -> bool:
	return bool(state.get("flags", {}).get("year_mode_active", false))


func enable_month_mode() -> void:
	if state.get("flags") is Dictionary:
		var fl: Dictionary = state["flags"] as Dictionary
		fl["month_mode_active"] = true
		fl["year_mode_active"] = false
		fl["slow_roam_mode"] = false
	state["day"] = 1
	state["slot"] = 0
	if state.get("stats") is Dictionary:
		(state["stats"] as Dictionary)["energy"] = 100


func enable_year_mode() -> void:
	enable_month_mode()
	if state.get("flags") is Dictionary:
		(state["flags"] as Dictionary)["year_mode_active"] = true


func courtyard_human_unlocked() -> bool:
	var flags: Dictionary = state.get("flags", {})
	if is_slice_mode() and Chapter1SliceDirector.is_act2_done(state):
		return true
	if is_journey_mode():
		var counts: Dictionary = state.get("counts", {})
		var drills := int(counts.get("pine_wind", 0)) + int(counts.get("listening_rain", 0)) + int(counts.get("returning_tide", 0)) + int(counts.get("rising_peak", 0)) + int(counts.get("swift_swallow", 0))
		if bool(flags.get("mentor_lesson_heard", false)) or drills >= 1 or int((state.get("stats", {}) as Dictionary).get("sword", 0)) >= 2:
			return true
	return bool(flags.get("uncle_guantao_met", false)) or bool(flags.get("formation_cleared", false))


func wentian_boss_unlocked() -> bool:
	var flags: Dictionary = state.get("flags", {})
	if is_journey_mode() and bool(flags.get("courtyard_story_pending", false)):
		return false
	if is_slice_mode() and (Chapter1SliceDirector.is_act3_done(state) or bool(flags.get("courtyard_human_tried", false))):
		return true
	if is_journey_mode() and (bool(flags.get("courtyard_human_won", false)) or bool(flags.get("courtyard_human_tried", false))):
		return true
	return (
		int(state.get("day", 1)) >= 2
		or bool(flags.get("courtyard_human_tried", false))
		or bool(flags.get("tea_quest_complete", false))
		or bool(flags.get("uncle_guantao_met", false))
	)


func is_three_day_milestone_reached() -> bool:
	if is_month_mode() or is_journey_mode():
		return false
	var day := int(state.get("day", 1))
	var slot := int(state.get("slot", 0))
	return day > 3 or (day == 3 and slot >= 5)


func _resolve_walk_action(contract: RefCounted, item: Dictionary) -> String:
	var flags: Dictionary = state.get("flags", {})
	var followups: Array = item.get("followup_actions", [])
	# Dynamically filter Ferry Ledger followups by Day 2-3 time window before falling back.
	if not followups.is_empty():
		var filtered_item := item.duplicate(true)
		var kept: Array = []
		for aid_val: Variant in followups:
			var aid := str(aid_val)
			if aid == FERRY_OPEN and not ferry_window_open():
				continue
			if aid == FERRY_RESOLVE and not ferry_window_open():
				continue
			if aid == FERRY_MISSED and not ferry_window_missed():
				continue
			kept.append(aid)
		if kept.is_empty():
			filtered_item.erase("followup_actions")
		else:
			filtered_item["followup_actions"] = kept
		return contract.action_for(pack, state, filtered_item)
	return super._resolve_walk_action(contract, item)


func available_actions(include_forecast: bool = false) -> Array[Dictionary]:
	var actions := super.available_actions(include_forecast)
	var out: Array[Dictionary] = []
	for action: Dictionary in actions:
		var aid := str(action.get("id", ""))
		if aid == MEET_GUANTAO and not uncle_guantao_present():
			continue
		if aid == COURTYARD_HUMAN_START and not courtyard_human_unlocked():
			continue
		if aid == WENTIAN_BOSS_START and not wentian_boss_unlocked():
			continue
		out.append(action)
	return out


func _allows_action_receipt(action_id: String) -> bool:
	return action_id in [COURTYARD_HUMAN_PASS, COURTYARD_HUMAN_CLOSE, WENTIAN_BOSS_PASS, WENTIAN_BOSS_CLOSE, RECORD_CHENGDU, RECORD_HANGZHOU] or super._allows_action_receipt(action_id)


func _check_action(action_id: String, action: Dictionary, expected_menu: bool, required_phase: String, walk_event_allowed: bool = false) -> Dictionary:
	var menu_check := false if action_id in [COURTYARD_HUMAN_PASS, COURTYARD_HUMAN_CLOSE, WENTIAN_BOSS_PASS, WENTIAN_BOSS_CLOSE, RECORD_CHENGDU, RECORD_HANGZHOU] else expected_menu
	var allowed := super._check_action(action_id, action, menu_check, required_phase, walk_event_allowed)
	if not allowed.ok:
		return allowed
	if action_id == MEET_GUANTAO and not uncle_guantao_present():
		return _failure("余观涛师叔此刻不在山门。", "guantao_absent")
	if action_id == COURTYARD_HUMAN_START and not courtyard_human_unlocked():
		return _failure("在山门见过余观涛师叔或先破木人阵后，松院真人交锋才会开放。", "human_duel_locked")
	if action_id == WENTIAN_BOSS_START and not wentian_boss_unlocked():
		return _failure("第二日起或经历松院试锋与问天峰支线后，问天剑坛试炼方才开启。", "wentian_boss_locked")
	if action_id == FERRY_OPEN and not ferry_window_open():
		return _failure("渡口药单风波在第二日至第三日午时间发生。", "ferry_not_open")
	if action_id == FERRY_RESOLVE and not ferry_window_open():
		return _failure("已过第三日午时封单时辰。", "ferry_closed")
	if action_id == FERRY_MISSED and not ferry_window_missed():
		return _failure("尚未过第三日午时封单时辰。", "ferry_still_open")
	if action_id == FERRY_ARCHIVE and not can_resolve_ferry_archive():
		return _failure("需向顾云舟习得对册查证，或理解达到 6 点。", "archive_sense_needed")
	return allowed


func select_action(action_id: String, operation_id: String = "") -> Dictionary:
	# Strolling mountain gate on Day >= 2 before meeting Uncle Yu Guantao triggers his encounter directly.
	if action_id == STROLL_GATE and uncle_guantao_present() and state.get("scene") == "mountain_gate" and state.get("phase") == PHASE_READY:
		return super.select_action(MEET_GUANTAO, operation_id)
	if action_id == COURTYARD_HUMAN_START:
		return _begin_courtyard_human_battle()
	if action_id == WENTIAN_BOSS_START:
		return _begin_wentian_boss_battle()
	return super.select_action(action_id, operation_id)


func make_courtyard_human_practice(chapter: Dictionary) -> WoodenFormation:
	return _build_courtyard_human_board(chapter, true)


func make_wentian_boss_practice(chapter: Dictionary) -> WoodenFormation:
	return _build_wentian_boss_board(chapter, true)


func _begin_wentian_boss_battle() -> Dictionary:
	var check := _check_action(WENTIAN_BOSS_START, pack.actions.get(WENTIAN_BOSS_START, {}), true, PHASE_READY)
	if not check.ok:
		return check
	var board := _build_wentian_boss_board(pack, false)
	if board == null:
		return _failure("无法载入问天剑坛配置。", "wentian_boss_error")
	wentian_boss_board = board
	_wentian_boss_active = true
	state.phase = PHASE
	state.revision = int(state.revision) + 1
	last_error = ""
	return {"ok": true, "phase": PHASE, "action_id": WENTIAN_BOSS_START}


func is_wentian_boss_active() -> bool:
	return _wentian_boss_active and wentian_boss_board != null and state.get("phase") == PHASE


func cancel_wentian_boss() -> void:
	if not is_wentian_boss_active():
		return
	wentian_boss_board = null
	_wentian_boss_active = false
	state.phase = PHASE_READY
	state.revision = int(state.revision) + 1


func wentian_review_fact() -> Dictionary:
	for entry: Dictionary in chronicle_ledger.call("events_by_chapter", 3):
		if entry.get("event_id") == "ev_wentian_witness":
			return entry.get("args", {})
	return {}


func record_chengdu_arena_fact(review_fact: Dictionary) -> void:
	if chronicle_ledger == null or int(review_fact.get("beat", 0)) <= 0:
		return
	var summary := "万里桥第%d拍 · %s与%s" % [int(review_fact.beat), str(review_fact.get("actor", "")), str(review_fact.get("target", ""))]
	chronicle_ledger.call("record", "ev_chengdu_arena_witness", 4, "川蜀武林会", summary, review_fact)
	save_narrative_sidecar()


func chengdu_arena_review_fact() -> Dictionary:
	if chronicle_ledger == null:
		return {}
	for entry: Dictionary in chronicle_ledger.call("events_by_chapter", 4):
		if entry.get("event_id") == "ev_chengdu_arena_witness":
			return entry.get("args", {})
	return {}


func record_hangzhou_pavilion_fact(review_fact: Dictionary) -> void:
	if chronicle_ledger == null or int(review_fact.get("beat", 0)) <= 0:
		return
	var summary := "听剑楼第%d拍 · %s与%s" % [int(review_fact.beat), str(review_fact.get("actor", "")), str(review_fact.get("target", ""))]
	chronicle_ledger.call("record", "ev_hangzhou_pavilion_witness", 5, "西湖听剑", summary, review_fact)
	save_narrative_sidecar()


func hangzhou_pavilion_review_fact() -> Dictionary:
	if chronicle_ledger == null:
		return {}
	for entry: Dictionary in chronicle_ledger.call("events_by_chapter", 5):
		if entry.get("event_id") == "ev_hangzhou_pavilion_witness":
			return entry.get("args", {})
	return {}


func record_cangxuan_altar_fact(review_fact: Dictionary) -> void:
	if chronicle_ledger == null or int(review_fact.get("beat", 0)) <= 0:
		return
	var summary := "苍玄古坛第%d拍 · %s与%s" % [int(review_fact.beat), str(review_fact.get("actor", "")), str(review_fact.get("target", ""))]
	chronicle_ledger.call("record", "ev_cangxuan_altar_witness", 6, "苍玄古坛", summary, review_fact)
	save_narrative_sidecar()


func cangxuan_altar_review_fact() -> Dictionary:
	if chronicle_ledger == null:
		return {}
	for entry: Dictionary in chronicle_ledger.call("events_by_chapter", 6):
		if entry.get("event_id") == "ev_cangxuan_altar_witness":
			return entry.get("args", {})
	return {}


func record_tianheng_summit_fact(review_fact: Dictionary) -> void:
	if chronicle_ledger == null or int(review_fact.get("beat", 0)) <= 0:
		return
	var summary := "天衡绝顶第%d拍 · %s与%s" % [int(review_fact.beat), str(review_fact.get("actor", "")), str(review_fact.get("target", ""))]
	chronicle_ledger.call("record", "ev_tianheng_summit_witness", 7, "天衡绝顶", summary, review_fact)
	save_narrative_sidecar()


func tianheng_summit_review_fact() -> Dictionary:
	if chronicle_ledger == null:
		return {}
	for entry: Dictionary in chronicle_ledger.call("events_by_chapter", 7):
		if entry.get("event_id") == "ev_tianheng_summit_witness":
			return entry.get("args", {})
	return {}


func record_north_pass_fact(review_fact: Dictionary) -> void:
	if chronicle_ledger == null or int(review_fact.get("beat", 0)) <= 0:
		return
	var summary := "雁门北关第%d拍 · %s与%s" % [int(review_fact.beat), str(review_fact.get("actor", "")), str(review_fact.get("target", ""))]
	chronicle_ledger.call("record", "ev_north_pass_witness", 8, "雁门北关", summary, review_fact)
	save_narrative_sidecar()


func north_pass_review_fact() -> Dictionary:
	if chronicle_ledger == null:
		return {}
	for entry: Dictionary in chronicle_ledger.call("events_by_chapter", 8):
		if entry.get("event_id") == "ev_north_pass_witness":
			return entry.get("args", {})
	return {}


func finish_wentian_boss(operation_id: String = "", review_fact: Dictionary = {}) -> Dictionary:
	if not is_wentian_boss_active():
		return _failure("当前不在问天剑坛试炼中。", "wrong_phase")
	var won := wentian_boss_board.outcome in ["胜", "victory"]
	var first_win := won and is_journey_mode() and not bool(state.flags.get("wentian_boss_won", false))
	var inherited := won or bool(wentian_boss_board.get("wentian_unlocked"))
	var settle_action := WENTIAN_BOSS_PASS if won else WENTIAN_BOSS_CLOSE
	wentian_boss_board = null
	_wentian_boss_active = false
	state.phase = PHASE_READY
	var action: Dictionary = pack.actions[settle_action]
	var op := operation_id if not operation_id.is_empty() else _next_operation_id()
	var prepared := _prepare_action(settle_action, action, op, "action", {})
	if not bool(prepared.get("ok", false)):
		return _failure(str(prepared.get("reason", "结算失败")), str(prepared.get("code", "settle_failed")))
	state = _dict_or_empty(prepared.get("state")).duplicate(true)
	if inherited:
		state.flags["wentian_sword_inherited"] = true
	if first_win and int(review_fact.get("beat", 0)) > 0:
		var summary := "问天第%d拍 · %s与%s" % [int(review_fact.beat), review_fact.actor, review_fact.target]
		chronicle_ledger.call("record", "ev_wentian_witness", 3, "问天剑坛", summary, review_fact)
		save_narrative_sidecar()
	last_error = ""
	return _dict_or_empty(prepared.get("result")).duplicate(true)


func _build_wentian_boss_board(chapter: Dictionary, free_practice: bool) -> WoodenFormation:
	var encounter_path := str(chapter.get("wentian_boss_encounter", "res://games/shu_chapter1/wentian_boss_encounter.json"))
	var raw := FileAccess.get_file_as_string(encounter_path)
	var parsed: Variant = JSON.parse_string(raw)
	if not parsed is Dictionary:
		return null
	var definition: Dictionary = (parsed as Dictionary).duplicate(true)
	var board := WentianBossRules.new()
	board.cover_available = true
	board.record_opening = true
	board.record_south_blocks = true
	board.record_review = true
	if not board.configure(definition).ok:
		return null
	if not free_practice and bool(state.get("flags", {}).get("wentian_sword_inherited", false)):
		board.unlock_wentian_sword_art()
	Chapter1BuildSystem.apply_profile_to_board(board, Chapter1BuildSystem.compute_combat_profile(state, free_practice))
	return board


func _begin_courtyard_human_battle() -> Dictionary:
	var check := _check_action(COURTYARD_HUMAN_START, pack.actions.get(COURTYARD_HUMAN_START, {}), true, PHASE_READY)
	if not check.ok:
		return check
	var board := _build_courtyard_human_board(pack, false)
	if board == null:
		return _failure("无法载入松院真人交锋配置。", "human_encounter_error")
	courtyard_human_board = board
	_courtyard_human_active = true
	state.phase = PHASE
	state.revision = int(state.revision) + 1
	last_error = ""
	return {"ok": true, "phase": PHASE, "action_id": COURTYARD_HUMAN_START}


func is_courtyard_human_active() -> bool:
	return _courtyard_human_active and courtyard_human_board != null and state.get("phase") == PHASE


func cancel_courtyard_human() -> void:
	if not is_courtyard_human_active():
		return
	courtyard_human_board = null
	_courtyard_human_active = false
	state.phase = PHASE_READY
	state.revision = int(state.revision) + 1


func courtyard_review_fact() -> Dictionary:
	for entry: Dictionary in chronicle_ledger.call("events_by_chapter", 2):
		if entry.get("event_id") == "ev_courtyard_mentor":
			return entry.get("args", {})
	return {}


func finish_courtyard_human(operation_id: String = "", review_fact: Dictionary = {}) -> Dictionary:
	if not is_courtyard_human_active():
		return _failure("当前不在松院真人交锋中。", "wrong_phase")
	var won := courtyard_human_board.outcome in ["胜", "victory"]
	var first_trial := won and is_journey_mode() and not bool(state.flags.get("courtyard_human_won", false))
	var settle_action := COURTYARD_HUMAN_PASS if won else COURTYARD_HUMAN_CLOSE
	courtyard_human_board = null
	_courtyard_human_active = false
	state.phase = PHASE_READY
	var action: Dictionary = pack.actions[settle_action]
	var op := operation_id if not operation_id.is_empty() else _next_operation_id()
	var prepared := _prepare_action(settle_action, action, op, "action", {})
	if not bool(prepared.get("ok", false)):
		return _failure(str(prepared.get("reason", "结算失败")), str(prepared.get("code", "settle_failed")))
	state = _dict_or_empty(prepared.get("state")).duplicate(true)
	if first_trial:
		state.flags["courtyard_story_pending"] = true
		state.flags["courtyard_review_pending"] = true
		if int(review_fact.get("beat", 0)) > 0:
			var summary := "松院第%d拍 · %s" % [int(review_fact.beat), str(review_fact.get("actor", ""))]
			if not str(review_fact.get("target", "")).is_empty():
				summary += "与" + str(review_fact.target)
			chronicle_ledger.call("record", "ev_courtyard_mentor", 2, "松院问剑", summary, review_fact)
			save_narrative_sidecar()
	last_error = ""
	return _dict_or_empty(prepared.get("result")).duplicate(true)


func _build_courtyard_human_board(chapter: Dictionary, free_practice: bool) -> WoodenFormation:
	var encounter_path := str(chapter.get("courtyard_human_encounter", "res://games/shu_chapter1/courtyard_human_encounter.json"))
	var raw := FileAccess.get_file_as_string(encounter_path)
	var parsed: Variant = JSON.parse_string(raw)
	if not parsed is Dictionary:
		return null
	var definition: Dictionary = (parsed as Dictionary).duplicate(true)
	if not free_practice and not state.is_empty():
		var counts: Dictionary = state.get("counts", {})
		var flags: Dictionary = state.get("flags", {})
		var learned := ["strike", "pine_wind_strike", "rising_peak_uppercut"]
		var form_map := {
			"pine_wind": "pine_wind_strike",
			"listening_rain": "listening_rain_pierce",
			"returning_tide": "returning_tide_push",
			"rising_peak": "rising_peak_uppercut",
			"swift_swallow": "swift_swallow_sweep",
		}
		var sword_total := 0
		for train_id: String in form_map:
			var c := int(counts.get(train_id, 0))
			sword_total += c
			if c > 0 and form_map[train_id] not in learned:
				learned.append(form_map[train_id])
		if int(counts.get(STRIDE, 0)) > 0 or sword_total >= 1:
			learned.append("startled_swan_lunge")
		if sword_total >= 2 or bool(flags.get("uncle_guantao_met", false)):
			learned.append("azure_lotus_flurry")
			learned.append("nine_heavens_thunder")
		if sword_total >= 3 or bool(flags.get("formation_cleared", false)):
			learned.append("myriad_swords_return")
			learned.append("dual_taiji_array")
		if int(counts.get(ROOTED, 0)) > 0 or int(state.get("stats", {}).get("mind", 0)) >= 3:
			learned.append("returning_origin_heal")
		definition.units[0]["skills"] = learned
		if int(counts.get(ROOTED, 0)) > 0:
			definition.units[0]["opening_guard"] = true
		elif int(counts.get(STRIDE, 0)) > 0:
			definition.units[0]["opening_steps"] = 1
		if bool(flags.get("partner_opening_done", false)):
			if int(counts.get(ROOTED, 0)) > 0:
				definition.units[1]["opening_steps"] = 1
			else:
				definition.units[1]["opening_guard"] = true
	var board := CourtyardHumanRules.new()
	board.cover_available = free_practice or bool(state.get("flags", {}).get("companion_cover_learned", false))
	board.record_opening = true
	board.record_south_blocks = true
	board.record_review = true
	if not board.configure(definition).ok:
		return null
	Chapter1BuildSystem.apply_profile_to_board(board, Chapter1BuildSystem.compute_combat_profile(state, free_practice))
	return board


func record_city_return(city_id: String, summary: Dictionary) -> String:
	var in_month := is_month_mode()
	var relic_flag := ("month_relic_chengdu" if city_id == "chengdu" else ("month_relic_hangzhou" if city_id == "hangzhou" else "")) if in_month else ""
	var new_relic_note := ""
	if state.get("flags") is Dictionary:
		var fl: Dictionary = state["flags"] as Dictionary
		var vflag := "chengdu_visited" if city_id == "chengdu" else "hangzhou_visited"
		if not bool(fl.get(vflag, false)) and state.get("stats") is Dictionary:
			Chapter1BuildSystem.add_stat(state, "silver", 40, false)
		if city_id == "chengdu":
			fl["chengdu_visited"] = true
			var cd_roam_flags: Dictionary = summary.get("flags", {}) as Dictionary if summary.get("flags") is Dictionary else {}
			var cd_bridge := {
				"ferry_light_closed": ["sub_cd_ferry_lantern_done", "side_sub_cd_ferry_lantern"],
				"rain_page_closed": ["sub_cd_rain_page_done", "side_sub_cd_rain_page"],
				"scale_note_closed": ["sub_cd_two_scales_done", "side_sub_cd_two_scales"],
				"brocade_note_closed": ["sub_cd_brocade_sign_done", "side_sub_cd_brocade_sign"],
			}
			var cd_dir_cls: GDScript = null
			for rf_k: String in cd_bridge.keys():
				if bool(cd_roam_flags.get(rf_k, false)) or bool(summary.get(rf_k, false)):
					var pair_cd: Array = cd_bridge[rf_k] as Array
					var target_cd_f := str(pair_cd[0])
					if fl.has(target_cd_f):
						fl[target_cd_f] = true
					if cd_dir_cls == null:
						cd_dir_cls = load("res://scripts/chapter1/chengdu_bashu_views_director.gd") as GDScript
					if cd_dir_cls != null:
						cd_dir_cls.call("record_side_done", str(pair_cd[1]))
			if in_month and fl.has("month_relic_chengdu") and not bool(fl.get("month_relic_chengdu", false)):
				fl["month_relic_chengdu"] = true
				Chapter1BuildSystem.add_stat(state, "sword", 2, false)
				new_relic_note = " 携回「锦官剑谱残页」（剑术 +2 · 战攻 +2 · 下旬解锁专属回馈）！"
		elif city_id == "hangzhou":
			fl["hangzhou_visited"] = true
			var hz_roam_flags: Dictionary = summary.get("flags", {}) as Dictionary if summary.get("flags") is Dictionary else {}
			if bool(hz_roam_flags.get("liangzhu_dream_helped", false)) or bool(summary.get("liangzhu_dream_helped", false)):
				if fl.has("sub_hz_liangzhu_dream_done"):
					fl["sub_hz_liangzhu_dream_done"] = true
				var wl_dir_cls: GDScript = load("res://scripts/chapter1/westlake_ten_views_director.gd") as GDScript
				if wl_dir_cls != null:
					wl_dir_cls.call("record_side_done", "side_sub_liangzhu_dream")
			if in_month and fl.has("month_relic_hangzhou") and not bool(fl.get("month_relic_hangzhou", false)):
				fl["month_relic_hangzhou"] = true
				Chapter1BuildSystem.add_stat(state, "understanding", 2, false)
				Chapter1BuildSystem.add_stat(state, "mood", 8, false)
				new_relic_note = " 携回「西湖龙井青茶」（理解 +2 · 初真气 +15 · 下旬解锁专属回馈）！"
	if int(summary.get("journal_entries", 0)) < 1:
		return ("已从%s返回，此行行旅进度已自动保存。" % ("成都城" if city_id == "chengdu" else "杭州城")) + new_relic_note
	var aid := RECORD_CHENGDU if city_id == "chengdu" else RECORD_HANGZHOU
	var done_flag := "chengdu_chronicled" if city_id == "chengdu" else "hangzhou_chronicled"
	if bool(_dict_or_empty(state.get("flags")).get(done_flag, false)) or str(state.get("phase", "")) != PHASE_READY:
		return ("已从%s返回，此行行旅见闻已保存。" % ("成都城" if city_id == "chengdu" else "杭州城")) + new_relic_note
	var action: Dictionary = pack.get("actions", {}).get(aid, {})
	if action.is_empty():
		return new_relic_note
	var op := _next_operation_id()
	var prepared := _prepare_action(aid, action, op, "action", {})
	if bool(prepared.get("ok", false)):
		state = _dict_or_empty(prepared.get("state")).duplicate(true)
		if not relic_flag.is_empty() and state.get("flags") is Dictionary and (state["flags"] as Dictionary).has(relic_flag):
			state["flags"][relic_flag] = true
		if str(state.get("phase", "")) == PHASE_RESULT:
			acknowledge_result()
		last_error = ""
		return str(action.get("result", "行旅见闻已收录！")) + new_relic_note
	return ("已从%s返回。" % ("成都城" if city_id == "chengdu" else "杭州城")) + new_relic_note


func mark_city_battle_won(city_id: String) -> void:
	if state.get("flags") is Dictionary:
		if city_id == "chengdu":
			state["flags"]["chengdu_escort_won"] = true
		elif city_id == "hangzhou":
			state["flags"]["hangzhou_trial_won"] = true


func make_city_battle_board(chapter: Dictionary, city_id: String, free_practice: bool) -> WoodenFormation:
	var rel := "res://games/shu_chapter1/chengdu_wanli_encounter.json" if city_id == "chengdu" else "res://games/shu_chapter1/hangzhou_westlake_encounter.json"
	if city_id == "chengdu" and chapter.has("chengdu_wanli_encounter"):
		rel = str(chapter.get("chengdu_wanli_encounter"))
	elif city_id == "hangzhou" and chapter.has("hangzhou_westlake_encounter"):
		rel = str(chapter.get("hangzhou_westlake_encounter"))
	var raw := FileAccess.get_file_as_string(rel)
	var parsed: Variant = JSON.parse_string(raw)
	if not parsed is Dictionary:
		return _build_courtyard_human_board(chapter, free_practice)
	var definition: Dictionary = (parsed as Dictionary).duplicate(true)
	var board := CourtyardHumanRules.new()
	board.cover_available = true
	board.record_opening = true
	board.record_south_blocks = true
	board.record_review = true
	if not board.configure(definition).ok:
		return null
	Chapter1BuildSystem.apply_profile_to_board(board, Chapter1BuildSystem.compute_combat_profile(state, free_practice))
	return board


const SHUSHAN_SPAR_SPECS: Dictionary = {
	"spar_cangjing_pavilion": {
		"title": "藏经松阁 · 墨剑论经",
		"win_msg": "松风卷页，叶知闲与司徒清墨含笑收剑：以文印剑，青出于蓝！",
		"open_log": "银杏落满藏经松阁，宿老司徒清墨偕掌门叶知闲联手考校《蜀道残谱》！",
		"weather": "morning_clear",
		"hour": "巳时",
		"flag": "spar_cangjing_pavilion_won",
		"companion_id": "yunzhou",
		"silver_first": 75,
		"silver_repeat": 30,
		"stat": "understanding",
		"stat_gain": 3,
		"barricade_name": "藏经石案",
		"obstacles": [[1, 0], [4, 4]],
		"enemies": [
			{
				"id": "situ_qingmo",
				"name": "司徒清墨",
				"short_name": "司徒清墨",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"is_boss": true,
				"advances": true,
				"pos": [4, 2],
				"hp": 26,
				"max_hp": 26,
				"shield": 1,
				"attack": {"label": "墨韵清剑", "effect": "strike", "range": 1, "damage": 4},
				"arsenal": [
					{"id": "cangjing_lunge", "label": "墨简穿云", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
					{"id": "cangjing_seal", "label": "古谱封穴", "effect": "pierce", "range": 2, "damage": 4, "cooldown": 2},
				],
			},
			{
				"id": "ye_zhixian",
				"name": "叶知闲",
				"short_name": "叶掌门",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"is_boss": true,
				"advances": true,
				"pos": [4, 3],
				"hp": 28,
				"max_hp": 28,
				"shield": 1,
				"attack": {"label": "听雨归真剑", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "ye_pingxin", "label": "平心定桩", "effect": "push", "range": 1, "damage": 4, "push_distance": 1, "cooldown": 2},
				],
			},
		],
	},
	"spar_jianzhong_cliff": {
		"title": "剑陵断崖 · 残剑问心",
		"win_msg": "万剑低鸣渐歇，厉苍崖收阔刃长叹：好一副宁折不弯的蜀山脊梁！",
		"open_log": "暮霞映照残剑石碑，断崖剑狂厉苍崖携古陵剑灵邀你问剑初心！",
		"weather": "sunset_glow",
		"hour": "酉时",
		"flag": "spar_jianzhong_cliff_won",
		"companion_id": "tinglan",
		"silver_first": 85,
		"silver_repeat": 35,
		"stat": "sword",
		"stat_gain": 3,
		"barricade_name": "残剑石碑",
		"obstacles": [[2, 0], [3, 4]],
		"enemies": [
			{
				"id": "li_cangya",
				"name": "厉苍崖",
				"short_name": "厉苍崖",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"is_boss": true,
				"advances": true,
				"pos": [4, 2],
				"hp": 28,
				"max_hp": 28,
				"shield": 1,
				"charging": true,
				"attack": {"label": "断崖裂云斩", "effect": "heavy", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "jianzhong_sweep", "label": "万剑悲鸣", "effect": "sweep", "range": 1, "damage": 5, "cooldown": 2},
					{"id": "jianzhong_cleave", "label": "断崖裂云斩", "effect": "uppercut", "range": 1, "damage": 6, "break_guard": true, "cooldown": 2},
				],
			},
			{
				"id": "wentian_guardian",
				"name": "古陵残剑灵",
				"short_name": "残剑灵",
				"team": "enemy",
				"role": "raider",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 3],
				"hp": 20,
				"max_hp": 20,
				"attack": {"label": "古铁寒鸣", "effect": "strike", "range": 1, "damage": 4},
			},
		],
	},
	"spar_waterfall_pool": {
		"title": "飞瀑洗剑潭 · 三峡试波",
		"win_msg": "潭水激浪收歇，苍澜客击掌大笑：以静制涛，好俊的借水剑法！",
		"open_log": "白练飞瀑震响幽谷，三峡水剑苍澜客立于湿滑石坪邀战听瀑剑意！",
		"weather": "morning_clear",
		"hour": "午时",
		"flag": "spar_waterfall_pool_won",
		"companion_id": "tinglan",
		"silver_first": 80,
		"silver_repeat": 32,
		"stat": "sword",
		"stat_gain": 3,
		"barricade_name": "洗剑竹栏",
		"obstacles": [[1, 0], [4, 4]],
		"enemies": [
			{
				"id": "canglan_ke",
				"name": "苍澜客",
				"short_name": "苍澜客",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"is_boss": true,
				"advances": true,
				"pos": [4, 2],
				"hp": 26,
				"max_hp": 26,
				"shield": 1,
				"attack": {"label": "三峡推浪", "effect": "push", "range": 1, "damage": 4, "push_distance": 1},
				"arsenal": [
					{"id": "canglan_push", "label": "三峡推浪", "effect": "push", "range": 1, "damage": 5, "push_distance": 1, "cooldown": 2},
					{"id": "canglan_arc", "label": "飞流断虹", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
				],
			},
			{
				"id": "jiangnan_duelist",
				"name": "听瀑分水剑",
				"short_name": "分水剑",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 1],
				"hp": 19,
				"max_hp": 19,
				"attack": {"label": "飞水直刺", "effect": "strike", "range": 1, "damage": 4},
			},
		],
	},
	"spar_snow_stargaze": {
		"title": "瑶雪观星台 · 双宗论道",
		"win_msg": "雪落铜仪静无声，玄霄与余观涛并肩点头：寒月之下，后生可畏！",
		"open_log": "子时寒月映照青铜浑天仪，青城玄霄与余观涛师叔联手布下双宗剑阵！",
		"weather": "night_rain",
		"hour": "子时",
		"flag": "spar_snow_stargaze_won",
		"companion_id": "yunzhou",
		"silver_first": 95,
		"silver_repeat": 40,
		"stat": "cultivation",
		"stat_gain": 3,
		"barricade_name": "观星白石栏",
		"obstacles": [[2, 0], [3, 4]],
		"enemies": [
			{
				"id": "boss_xuanxiao",
				"name": "玄霄",
				"short_name": "玄霄",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"is_boss": true,
				"advances": true,
				"pos": [4, 2],
				"hp": 30,
				"max_hp": 30,
				"shield": 2,
				"charging": true,
				"attack": {"label": "星铁凝霜剑", "effect": "heavy", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "snow_frost", "label": "星铁凝霜剑", "effect": "uppercut", "range": 2, "damage": 6, "cooldown": 2},
					{"id": "snow_lunge", "label": "踏雪凌空", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
				],
			},
			{
				"id": "ch2_guantao_master",
				"name": "余观涛",
				"short_name": "余师叔",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"is_boss": true,
				"advances": true,
				"pos": [4, 3],
				"hp": 28,
				"max_hp": 28,
				"shield": 1,
				"attack": {"label": "青松镇山剑", "effect": "pierce", "range": 2, "damage": 4},
				"arsenal": [
					{"id": "guantao_star_push", "label": "松涛震岳", "effect": "push", "range": 1, "damage": 5, "push_distance": 1, "cooldown": 2},
				],
			},
		],
	},
	"spar_alchemy_court": {
		"title": "丹霞炼炉坪 · 护鼎试火",
		"win_msg": "青铜大丹炉紫烟轻升，赤松子朗笑抛出一瓶灵露：小姑娘这师兄够硬气！",
		"open_log": "丹霞悬崖暖光映庭，火工赤松子扛重杖护鼎，邀你与小棠印证炉火剑势！",
		"weather": "sunset_glow",
		"hour": "申时",
		"flag": "spar_alchemy_court_won",
		"companion_id": "xiaotang",
		"silver_first": 80,
		"silver_repeat": 32,
		"stat": "mood",
		"stat_gain": 12,
		"barricade_name": "丹房木匣",
		"obstacles": [[1, 1], [4, 3]],
		"enemies": [
			{
				"id": "chisong_zi",
				"name": "赤松子",
				"short_name": "赤松子",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"is_boss": true,
				"advances": true,
				"pos": [4, 2],
				"hp": 27,
				"max_hp": 27,
				"shield": 1,
				"attack": {"label": "九转丹火劈", "effect": "heavy", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "chisong_sweep", "label": "震鼎横扫", "effect": "sweep", "range": 1, "damage": 5, "cooldown": 2},
					{"id": "chisong_crush", "label": "火杖重崩", "effect": "uppercut", "range": 1, "damage": 6, "break_guard": true, "cooldown": 2},
				],
			},
			{
				"id": "chengdu_artificer",
				"name": "丹房司火师",
				"short_name": "司火师",
				"team": "enemy",
				"role": "marksman",
				"weapon": "staff",
				"advances": true,
				"pos": [5, 2],
				"hp": 19,
				"max_hp": 19,
				"attack": {"label": "丹砂飞火", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
	},
	"spar_pine_cliff": {
		"title": "松崖试剑 · 印证古碑",
		"win_msg": "剑锋收处云海静歇，松崖试剑客抱拳拱手：好俊的蜀山连环剑！",
		"open_log": "后山松崖风劲，青城剑徒与试剑客各守其位。",
		"weather": "morning_mist",
		"hour": "辰时",
		"flag": "spar_pine_cliff_won",
		"silver_first": 50,
		"silver_repeat": 25,
		"stat": "sword",
		"stat_gain": 3,
		"obstacles": [[2, 0], [3, 4]],
		"enemies": [
			{
				"id": "cliff_swordsman",
				"name": "松崖试剑客",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 2],
				"hp": 20,
				"max_hp": 20,
				"attack": {"label": "劈云快剑", "effect": "strike", "range": 1, "damage": 4},
				"arsenal": [
					{"id": "spar_lunge", "label": "松影突刺", "effect": "lunge", "range": 2, "damage": 4, "cooldown": 2},
					{"id": "spar_flurry", "label": "连环试锋", "effect": "flurry", "range": 1, "damage": 3, "followup_damage": 2, "cooldown": 2},
				],
			},
			{
				"id": "cliff_apprentice",
				"name": "青城剑徒",
				"team": "enemy",
				"role": "raider",
				"weapon": "staff",
				"advances": true,
				"pos": [4, 3],
				"hp": 14,
				"max_hp": 14,
				"attack": {"label": "挑步青棍", "effect": "strike", "range": 1, "damage": 3},
			},
		],
	},
	"spar_market_brawl": {
		"title": "茶市逐闹客 · 护铺扬名",
		"win_msg": "两个闹事汉子连连退走，竹溪茶肆掌柜连连拱手道谢！",
		"open_log": "山脚茶市青石街口，两名闹客持棍带刀拦在茶棚前。",
		"weather": "clear_sun",
		"hour": "午时",
		"flag": "spar_market_brawl_won",
		"silver_first": 65,
		"silver_repeat": 30,
		"stat": "mood",
		"stat_gain": 15,
		"obstacles": [[1, 0], [4, 0]],
		"enemies": [
			{
				"id": "market_brawler",
				"name": "闹事混混头",
				"team": "enemy",
				"role": "raider",
				"weapon": "staff",
				"advances": true,
				"pos": [4, 2],
				"hp": 18,
				"max_hp": 18,
				"attack": {"label": "横扫长棍", "effect": "strike", "range": 1, "damage": 4},
				"arsenal": [
					{"id": "brawl_push", "label": "重棍横推", "effect": "push", "range": 1, "damage": 4, "push_distance": 1, "cooldown": 2},
				],
			},
			{
				"id": "market_cutthroat",
				"name": "青衣刀手",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 3],
				"hp": 16,
				"max_hp": 16,
				"attack": {"label": "斜劈短刀", "effect": "strike", "range": 1, "damage": 3},
			},
		],
	},
	"spar_bamboo_duel": {
		"title": "墨竹演阵 · 以武会友",
		"win_msg": "竹叶飘落石桌，对方笑道：步法变招皆有章法，佩服！",
		"open_log": "墨竹棋亭外青苔石坪，两位外门师友摆开阵势邀你切磋。",
		"weather": "sunset_glow",
		"hour": "申时",
		"flag": "spar_bamboo_duel_won",
		"silver_first": 55,
		"silver_repeat": 25,
		"stat": "understanding",
		"stat_gain": 3,
		"obstacles": [[2, 1], [3, 3]],
		"enemies": [
			{
				"id": "bamboo_duelist",
				"name": "竹林剑客",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 1],
				"hp": 19,
				"max_hp": 19,
				"attack": {"label": "竹影快刀", "effect": "strike", "range": 1, "damage": 4},
				"arsenal": [
					{"id": "bamboo_sweep", "label": "拂竹半月", "effect": "sweep", "range": 1, "damage": 4, "cooldown": 1},
				],
			},
			{
				"id": "bamboo_staff",
				"name": "青城棍师",
				"team": "enemy",
				"role": "raider",
				"weapon": "staff",
				"advances": true,
				"pos": [4, 3],
				"hp": 17,
				"max_hp": 17,
				"attack": {"label": "盘竹正棍", "effect": "strike", "range": 1, "damage": 3},
			},
		],
	},
	"tourney_round_1": {
		"title": "蜀山演武小比 · 第一场 · 听雨初阵",
		"title_award": "听雨剑锐",
		"win_msg": "鼓声三通落定，场边同门齐声喝彩！初战获胜，喜获称号「听雨剑锐」！",
		"open_log": "演武台钟鼓齐鸣，内院新锐分持木剑长棍前来领教高招。",
		"weather": "clear_sun",
		"hour": "辰时",
		"flag": "tourney_round_1_won",
		"barricade_name": "演武木桩",
		"silver_first": 80,
		"silver_repeat": 35,
		"stat": "sword",
		"stat_gain": 2,
		"obstacles": [[2, 0], [3, 4]],
		"enemies": [
			{
				"id": "tourney_disciple_sword",
				"name": "外院剑客",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 2],
				"hp": 18,
				"max_hp": 18,
				"attack": {"label": "青松快剑", "effect": "strike", "range": 1, "damage": 3},
				"arsenal": [
					{"id": "tourney1_lunge", "label": "听雨穿步", "effect": "lunge", "range": 2, "damage": 4, "cooldown": 2},
				],
			},
			{
				"id": "tourney_disciple_staff",
				"name": "演武棍童",
				"team": "enemy",
				"role": "raider",
				"weapon": "staff",
				"advances": true,
				"pos": [4, 3],
				"hp": 15,
				"max_hp": 15,
				"attack": {"label": "平沙落棍", "effect": "strike", "range": 1, "damage": 3},
			},
		],
	},
	"tourney_round_2": {
		"title": "蜀山演武小比 · 第二场 · 松崖长老试",
		"title_award": "松崖剑宗",
		"win_msg": "余观涛收势捋须大笑：进退有据、胆气皆壮！即日起授你「松崖剑宗」称号！",
		"open_log": "松崖校场山风劲急，余观涛师叔携守阵弟子亲上木台考校身手。",
		"weather": "morning_mist",
		"hour": "午时",
		"flag": "tourney_round_2_won",
		"barricade_name": "松崖剑架",
		"silver_first": 120,
		"silver_repeat": 50,
		"stat": "cultivation",
		"stat_gain": 3,
		"obstacles": [[2, 1], [3, 3]],
		"enemies": [
			{
				"id": "tourney_elder_guantao",
				"name": "余观涛师叔",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 2],
				"hp": 24,
				"max_hp": 24,
				"attack": {"label": "松崖重劈", "effect": "strike", "range": 1, "damage": 4},
				"arsenal": [
					{"id": "tourney2_lunge", "label": "踏松突进", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
					{"id": "tourney2_sweep", "label": "横松扫云", "effect": "sweep", "range": 1, "damage": 4, "cooldown": 2},
				],
			},
			{
				"id": "tourney_guard_staff",
				"name": "执律棍师",
				"team": "enemy",
				"role": "raider",
				"weapon": "staff",
				"advances": true,
				"pos": [4, 3],
				"hp": 18,
				"max_hp": 18,
				"attack": {"label": "巡山定棍", "effect": "strike", "range": 1, "damage": 3},
				"arsenal": [
					{"id": "tourney2_push", "label": "横棍击退", "effect": "push", "range": 1, "damage": 3, "push_distance": 1, "cooldown": 2},
				],
			},
		],
	},
	"tourney_round_3": {
		"title": "蜀山演武小比 · 第三场 · 问天群侠榜",
		"title_award": "蜀山剑首",
		"win_msg": "满山松涛与喝彩声经久不息！连克青城游侠居榜首，进阶「蜀山剑首」！",
		"open_log": "问天台挂起金红战旗，西川江南双侠联手登台较量蜀山绝艺！",
		"weather": "sunset_glow",
		"hour": "申时",
		"flag": "tourney_round_3_won",
		"barricade_name": "问天木栏",
		"silver_first": 180,
		"silver_repeat": 70,
		"stat": "sword",
		"stat_gain": 3,
		"obstacles": [[1, 1], [4, 4]],
		"enemies": [
			{
				"id": "tourney_master_guest",
				"name": "江南问剑客",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 1],
				"hp": 28,
				"max_hp": 28,
				"attack": {"label": "钱塘断水", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "tourney3_lunge", "label": "惊鸿掠影", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
					{"id": "tourney3_flurry", "label": "双潮连斩", "effect": "flurry", "range": 1, "damage": 4, "followup_damage": 3, "cooldown": 2},
				],
			},
			{
				"id": "tourney_qingcheng_blade",
				"name": "青城少侠",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 3],
				"hp": 22,
				"max_hp": 22,
				"attack": {"label": "松影斜锋", "effect": "strike", "range": 1, "damage": 4},
				"arsenal": [
					{"id": "tourney3_sweep", "label": "青城横扫", "effect": "sweep", "range": 1, "damage": 4, "cooldown": 2},
				],
			},
		],
	},
	"spar_rival_duel": {
		"title": "宿敌决战 · 松崖定锋",
		"title_award": "松崖胜敌",
		"win_msg": "双剑归鞘！陆沉舟拭去额汗收剑拱手：你我这一战尚未完结，来日江湖高台再见！",
		"open_log": "青城少主陆沉舟提剑登临松崖，带着随身青城护卫严阵以待！",
		"weather": "sunset_glow",
		"hour": "酉时",
		"flag": "spar_rival_duel_won",
		"barricade_name": "松崖断碑",
		"silver_first": 150,
		"silver_repeat": 60,
		"stat": "sword",
		"stat_gain": 3,
		"obstacles": [[2, 0], [3, 4]],
		"enemies": [
			{
				"id": "rival_lu_chenzhou",
				"name": "青城陆沉舟",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 2],
				"hp": 26,
				"max_hp": 26,
				"attack": {"label": "青城快剑", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "rival_lunge", "label": "惊鸿直刺", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
					{"id": "rival_flurry", "label": "松风双叠斩", "effect": "flurry", "range": 1, "damage": 4, "followup_damage": 3, "cooldown": 2},
				],
			},
			{
				"id": "rival_acolyte",
				"name": "青城护卫",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 3],
				"hp": 16,
				"max_hp": 16,
				"attack": {"label": "护阵斜剑", "effect": "strike", "range": 1, "damage": 3},
			},
		],
	},
	"spar_duo_masters": {
		"title": "松崖双璧 · 陆沉舟与谢清秋联手试剑",
		"title_award": "双璧破锋",
		"win_msg": "双剑合鸣落定！陆沉舟收刀抱拳、谢清秋含笑颔首：今日一战快意无比，蜀山剑路果真不凡！",
		"open_log": "云海晚风忽起，青城少主陆沉舟与西湖剑客谢清秋联手登台，邀你以真章相试！",
		"weather": "sunset_glow",
		"hour": "酉时",
		"flag": "spar_duo_masters_won",
		"barricade_name": "双璧演武柱",
		"silver_first": 240,
		"silver_repeat": 100,
		"stat": "sword",
		"stat_gain": 4,
		"obstacles": [[2, 1], [3, 3]],
		"enemies": [
			{
				"id": "ch2_lu_chenzhou",
				"name": "青城陆沉舟",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 1],
				"hp": 30,
				"max_hp": 30,
				"attack": {"label": "青城重刀", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "duo_lu_lunge", "label": "惊鸿直刺", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
					{"id": "duo_lu_flurry", "label": "松风双叠斩", "effect": "flurry", "range": 1, "damage": 4, "followup_damage": 3, "cooldown": 2},
				],
			},
			{
				"id": "ch2_xie_qingqiu",
				"name": "西湖谢清秋",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 3],
				"hp": 26,
				"max_hp": 26,
				"attack": {"label": "烟雨快剑", "effect": "strike", "range": 1, "damage": 4},
				"arsenal": [
					{"id": "duo_xie_lunge", "label": "西湖掠影", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
					{"id": "duo_xie_sweep", "label": "听雨半月", "effect": "sweep", "range": 1, "damage": 4, "cooldown": 2},
				],
			},
		],
	},
	"spar_fellow_tinglan": {
		"title": "同门切磋 · 沈听岚",
		"win_msg": "沈听岚收剑入鞘笑道：「好俊的破势连招，师弟剑法又进一层！」",
		"open_log": "蜀山松院晨风微动，大师姐沈听岚拔剑含笑：「江师弟，今日便在松院过几招寒霜听雨剑！」",
		"weather": "morning_clear",
		"hour": "辰时",
		"flag": "spar_fellow_tinglan_won",
		"affinity_target": "tinglan",
		"affinity_first": 18,
		"affinity_repeat": 10,
		"silver_first": 55,
		"silver_repeat": 25,
		"stat": "sword",
		"stat_gain": 3,
		"barricade_name": "松院试剑栅",
		"obstacles": [[2, 0], [3, 4]],
		"enemies": [
			{
				"id": "fellow_tinglan",
				"name": "沈听岚·寒霜剑",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 2],
				"hp": 24,
				"max_hp": 24,
				"attack": {"label": "寒霜点梅", "effect": "strike", "range": 1, "damage": 4},
				"arsenal": [
					{"id": "tinglan_frost_lunge", "label": "听雨霜步", "effect": "lunge", "range": 2, "damage": 4, "cooldown": 2},
					{"id": "tinglan_frost_flurry", "label": "寒霜连斩", "effect": "flurry", "range": 1, "damage": 3, "followup_damage": 2, "cooldown": 2},
				],
			},
			{
				"id": "fellow_tinglan_guard",
				"name": "松院执剑弟子",
				"team": "enemy",
				"role": "raider",
				"weapon": "staff",
				"advances": true,
				"pos": [4, 3],
				"hp": 14,
				"max_hp": 14,
				"attack": {"label": "松风直刺", "effect": "strike", "range": 1, "damage": 3},
			},
		],
	},
	"spar_fellow_xiaotang": {
		"title": "同门切磋 · 唐小棠",
		"win_msg": "唐小棠拍拍青囊笑赞：「师兄身法好稳，这瓶山泉药露赏你了！」",
		"open_log": "百草药圃药香浮动，唐小棠轻摇青囊笑道：「试试我新练的青囊飞针，可别被点住步法啦！」",
		"weather": "clear_sun",
		"hour": "巳时",
		"flag": "spar_fellow_xiaotang_won",
		"affinity_target": "xiaotang",
		"affinity_first": 18,
		"affinity_repeat": 10,
		"silver_first": 55,
		"silver_repeat": 25,
		"stat": "cultivation",
		"stat_gain": 3,
		"barricade_name": "百草药架",
		"obstacles": [[2, 1], [3, 4]],
		"enemies": [
			{
				"id": "fellow_xiaotang",
				"name": "唐小棠·青囊针",
				"team": "enemy",
				"role": "marksman",
				"weapon": "staff",
				"advances": true,
				"pos": [4, 2],
				"hp": 22,
				"max_hp": 22,
				"attack": {"label": "青囊飞针", "effect": "strike", "range": 2, "damage": 4},
				"arsenal": [
					{"id": "xiaotang_herb_push", "label": "百草惊风", "effect": "push", "range": 1, "damage": 4, "push_distance": 1, "cooldown": 2},
				],
			},
			{
				"id": "fellow_herb_guard",
				"name": "药圃护药弟子",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 3],
				"hp": 14,
				"max_hp": 14,
				"attack": {"label": "采药短刃", "effect": "strike", "range": 1, "damage": 3},
			},
		],
	},
	"spar_fellow_yunzhou": {
		"title": "同门切磋 · 顾云舟",
		"win_msg": "顾云舟合扇拱手：「破阵果断而留后手，此番切磋获益良多！」",
		"open_log": "墨竹棋亭清风徐来，顾云舟轻展折扇：「兵法剑理皆通棋局，请师弟破我玄机扇阵。」",
		"weather": "sunset_glow",
		"hour": "申时",
		"flag": "spar_fellow_yunzhou_won",
		"affinity_target": "yunzhou",
		"affinity_first": 18,
		"affinity_repeat": 10,
		"silver_first": 55,
		"silver_repeat": 25,
		"stat": "understanding",
		"stat_gain": 3,
		"barricade_name": "墨竹棋案",
		"obstacles": [[2, 1], [3, 3]],
		"enemies": [
			{
				"id": "fellow_yunzhou",
				"name": "顾云舟·墨竹扇",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 2],
				"hp": 24,
				"max_hp": 24,
				"attack": {"label": "折扇点穴", "effect": "strike", "range": 1, "damage": 4},
				"arsenal": [
					{"id": "yunzhou_chess_push", "label": "棋阵封步", "effect": "push", "range": 1, "damage": 4, "push_distance": 1, "cooldown": 2},
					{"id": "yunzhou_ink_flurry", "label": "墨影分花", "effect": "flurry", "range": 1, "damage": 3, "followup_damage": 2, "cooldown": 2},
				],
			},
			{
				"id": "fellow_bamboo_scholar",
				"name": "棋亭试剑生",
				"team": "enemy",
				"role": "raider",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 3],
				"hp": 14,
				"max_hp": 14,
				"attack": {"label": "竹影轻剑", "effect": "strike", "range": 1, "damage": 3},
			},
		],
	},
	"spar_fellow_guantao": {
		"title": "同门切磋 · 余观涛师叔",
		"win_msg": "余观涛含笑点头：「沉得住气，出剑又准，已有蜀山正剑气象！」",
		"open_log": "暮色洒满问天古石坛，师叔余观涛负剑而立：「既入蜀山门墙，且接我三成松风沉劲试试火候！」",
		"weather": "sunset_glow",
		"hour": "酉时",
		"flag": "spar_fellow_guantao_won",
		"affinity_target": "all",
		"affinity_first": 8,
		"affinity_repeat": 6,
		"silver_first": 80,
		"silver_repeat": 35,
		"stat": "sword",
		"stat_gain": 4,
		"barricade_name": "问天试剑碑",
		"obstacles": [[2, 0], [3, 4]],
		"enemies": [
			{
				"id": "fellow_guantao",
				"name": "余观涛·松风老剑",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 2],
				"hp": 30,
				"max_hp": 30,
				"attack": {"label": "青松沉劲", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "guantao_heavy_push", "label": "老剑压锋", "effect": "push", "range": 1, "damage": 5, "push_distance": 1, "cooldown": 2},
					{"id": "guantao_return_flurry", "label": "归真连斩", "effect": "flurry", "range": 1, "damage": 4, "followup_damage": 2, "cooldown": 2},
				],
			},
			{
				"id": "fellow_guantao_disciple",
				"name": "松门守剑徒",
				"team": "enemy",
				"role": "raider",
				"weapon": "staff",
				"advances": true,
				"pos": [4, 3],
				"hp": 16,
				"max_hp": 16,
				"attack": {"label": "青崖护棍", "effect": "strike", "range": 1, "damage": 3},
			},
		],
	},
	"spar_chengdu_teahouse": {
		"title": "锦官茶坊 · 快刀台",
		"win_msg": "茶坊满座喝彩，老板奉上赏银与炼锋剑帖！",
		"open_log": "锦官茶坊灯笼高悬，成都匠师与锦江神射手设下快刀比武台，邀蜀山少侠试锋！",
		"weather": "dusk_lantern",
		"hour": "申时",
		"flag": "spar_chengdu_teahouse_won",
		"silver_first": 75,
		"silver_repeat": 35,
		"stat": "sword",
		"stat_gain": 2,
		"barricade_name": "茶坊木案",
		"obstacles": [[2, 0], [3, 4]],
		"enemies": [
			{
				"id": "chengdu_artificer",
				"name": "锦官炼锋匠",
				"team": "enemy",
				"role": "raider",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 1],
				"hp": 24,
				"max_hp": 24,
				"attack": {"label": "火炼短刃", "effect": "strike", "range": 1, "damage": 4},
				"arsenal": [
					{"id": "artificer_push", "label": "重锤震退", "effect": "push", "range": 1, "damage": 4, "push_distance": 1, "cooldown": 2},
				],
			},
			{
				"id": "jinjiang_archer",
				"name": "锦江神射手",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 3],
				"hp": 20,
				"max_hp": 20,
				"attack": {"label": "连珠远射", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
	},
	"spar_hangzhou_gushan": {
		"title": "西湖孤山 · 琴剑台",
		"win_msg": "曲终剑止，临安名士齐声赞叹蜀山剑法清正！",
		"open_log": "孤山竹亭暮色四合，西湖琴客与江南剑客摆下十步琴剑比武台！",
		"weather": "bamboo_mist",
		"hour": "酉时",
		"flag": "spar_hangzhou_gushan_won",
		"silver_first": 80,
		"silver_repeat": 40,
		"stat": "understanding",
		"stat_gain": 2,
		"barricade_name": "孤山竹屏",
		"obstacles": [[2, 1], [3, 3]],
		"enemies": [
			{
				"id": "xihu_flute_scholar",
				"name": "西湖琴客",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 1],
				"hp": 22,
				"max_hp": 22,
				"attack": {"label": "碧波断音", "effect": "pierce", "range": 2, "damage": 4},
			},
			{
				"id": "jiangnan_duelist",
				"name": "江南名剑客",
				"team": "enemy",
				"role": "raider",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 3],
				"hp": 24,
				"max_hp": 24,
				"attack": {"label": "烟雨快剑", "effect": "strike", "range": 1, "damage": 4},
				"arsenal": [
					{"id": "jiangnan_flurry", "label": "断桥连刺", "effect": "flurry", "range": 1, "damage": 3, "followup_damage": 2, "cooldown": 2},
				],
			},
		],
	},
	"spar_chengdu_bounty": {
		"title": "成都悬赏 · 万里桥护商试阵",
		"win_msg": "江风阵阵，商队连声欢呼，悬赏重银即刻入囊！",
		"open_log": "万里桥江堤挂出官府与锦官商会的红字悬赏帖——试剑过关者可领优厚路费银两！",
		"weather": "dusk_lantern",
		"hour": "申时",
		"flag": "spar_chengdu_bounty_won",
		"silver_first": 110,
		"silver_repeat": 55,
		"stat": "sword",
		"stat_gain": 3,
		"barricade_name": "锦缎货箱",
		"obstacles": [[1, 1], [3, 3]],
		"enemies": [
			{
				"id": "chengdu_artificer",
				"name": "万里桥重甲护院",
				"team": "enemy",
				"role": "raider",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 1],
				"hp": 28,
				"max_hp": 28,
				"attack": {"label": "重锤镇桥", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "bounty_push", "label": "震甲撞击", "effect": "push", "range": 1, "damage": 4, "push_distance": 1, "cooldown": 2},
				],
			},
			{
				"id": "jinjiang_archer",
				"name": "锦江连箭游侠",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 3],
				"hp": 24,
				"max_hp": 24,
				"attack": {"label": "江堤穿云箭", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
	},
	"spar_hangzhou_bounty": {
		"title": "杭州悬赏 · 白石栏守湖清场",
		"win_msg": "水波不兴，临安巡检奉上纹银悬赏，全队剑心愈加通明！",
		"open_log": "西湖断桥巡检司贴出江湖悬赏榜，专请过境剑侠借战以稳湖岸巡防！",
		"weather": "bamboo_mist",
		"hour": "酉时",
		"flag": "spar_hangzhou_bounty_won",
		"silver_first": 120,
		"silver_repeat": 60,
		"stat": "understanding",
		"stat_gain": 3,
		"barricade_name": "白石雕栏",
		"obstacles": [[2, 1], [3, 2]],
		"enemies": [
			{
				"id": "jiangnan_duelist",
				"name": "灵隐踏浪快剑",
				"team": "enemy",
				"role": "raider",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 1],
				"hp": 28,
				"max_hp": 28,
				"attack": {"label": "惊鸿掠水剑", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "westlake_flurry", "label": "荷风连刺", "effect": "flurry", "range": 1, "damage": 3, "followup_damage": 2, "cooldown": 2},
				],
			},
			{
				"id": "xihu_flute_scholar",
				"name": "孤山冷月琴客",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 3],
				"hp": 24,
				"max_hp": 24,
				"attack": {"label": "寒波弦音刺", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
	},
	"spar_ngplus_sword_saint": {
		"title": "二周目隐境 · 蜀山剑心问鼎",
		"win_msg": "云海震动！问天剑意与师叔全力剑招双双尽破，你已证道绝代剑首！",
		"open_log": "问天峰绝顶风云突变——叶知闲师父留下的问天剑影与余观涛师叔齐立剑台，专为二周目大成弟子设下终试！",
		"weather": "dusk_lantern",
		"hour": "申时",
		"flag": "spar_ngplus_sword_saint_won",
		"silver_first": 200,
		"silver_repeat": 100,
		"stat": "sword",
		"stat_gain": 5,
		"barricade_name": "镇剑古石",
		"obstacles": [[2, 1], [3, 3]],
		"enemies": [
			{
				"id": "shushan_rival",
				"name": "问天剑影 · 叶师剑意",
				"team": "enemy",
				"role": "boss",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 1],
				"hp": 42,
				"max_hp": 42,
				"attack": {"label": "归真断云斩", "effect": "strike", "range": 1, "damage": 6},
				"arsenal": [
					{"id": "saint_cleave", "label": "问天破岳剑", "effect": "heavy", "range": 1, "damage": 8, "cooldown": 2},
				],
			},
			{
				"id": "ch2_guantao_master",
				"name": "余观涛师叔 · 全力试锋",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 3],
				"hp": 36,
				"max_hp": 36,
				"attack": {"label": "青松镇山剑", "effect": "pierce", "range": 2, "damage": 5},
				"arsenal": [
					{"id": "guantao_push", "label": "松涛震步", "effect": "push", "range": 1, "damage": 5, "push_distance": 1, "cooldown": 2},
				],
			},
		],
	},
}


func make_shushan_spar_board(chapter: Dictionary, spar_id: String, free_practice: bool) -> WoodenFormation:
	var spec: Dictionary = SHUSHAN_SPAR_SPECS.get(spar_id, SHUSHAN_SPAR_SPECS["spar_pine_cliff"])
	var rel := str(chapter.get("courtyard_human_encounter", "res://games/shu_chapter1/courtyard_human_encounter.json"))
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(rel))
	if not (parsed is Dictionary):
		return null
	var definition: Dictionary = (parsed as Dictionary).duplicate(true)
	definition["id"] = spar_id
	definition["round_limit"] = 10 if spar_id == "spar_duo_masters" else (8 if spar_id == "tourney_round_3" else 7)
	definition["obstacles"] = (spec.get("obstacles", [[2, 0], [3, 4]]) as Array).duplicate(true)
	var default_b_name := "试剑木栅" if spar_id == "spar_pine_cliff" else ("茶棚木匣" if spar_id == "spar_market_brawl" else "青竹木栏")
	var b_name := str(spec.get("barricade_name", default_b_name))
	definition["barricades"] = [{"id": "wooden_gate", "name": b_name, "pos": [2, 2], "hp": 5, "max_hp": 5}]
	definition["presentation"] = {
		"title": str(spec["title"]),
		"win": str(spec["win_msg"]),
		"loss": "切磋点到为止，记下招式破绽，调整经脉配招后再战！",
		"open_log": str(spec["open_log"]),
	}
	var base_units: Array = definition.get("units", []) as Array
	var new_units: Array = []
	for u: Variant in base_units:
		if u is Dictionary and str((u as Dictionary).get("team", "")) == "player":
			new_units.append((u as Dictionary).duplicate(true))
	for eu: Variant in (spec.get("enemies", []) as Array):
		if eu is Dictionary:
			new_units.append((eu as Dictionary).duplicate(true))
	definition["units"] = new_units
	var board := CourtyardHumanRules.new()
	board.cover_available = true
	board.record_opening = true
	board.record_south_blocks = true
	board.record_review = true
	if not board.configure(definition).ok:
		return null
	var prof := Chapter1BuildSystem.compute_combat_profile(state, free_practice)
	var forced_comp := str(spec.get("companion_id", ""))
	if not forced_comp.is_empty():
		prof = prof.duplicate(true)
		prof["companion_id"] = forced_comp
		prof["companion_unit_name"] = ""
	var aff_tgt := str(spec.get("affinity_target", ""))
	if aff_tgt in ["tinglan", "xiaotang", "yunzhou"]:
		board.set_meta("fellow_spar_target", aff_tgt)
	Chapter1BuildSystem.apply_profile_to_board(board, prof)
	return board


func three_day_summary() -> Dictionary:
	var flags: Dictionary = state.get("flags", {})
	var counts: Dictionary = state.get("counts", {})
	var stats: Dictionary = state.get("stats", {})
	var sword_ids := ["pine_wind", "listening_rain", "returning_tide", "rising_peak", "swift_swallow"]
	var sword_names := {
		"pine_wind": "松风剑",
		"listening_rain": "穿云剑",
		"returning_tide": "回澜剑",
		"rising_peak": "挑月剑",
		"swift_swallow": "斜影剑",
	}
	var total_sword := 0
	var learned_swords: Array[String] = []
	for sid: String in sword_ids:
		var c := int(counts.get(sid, 0))
		total_sword += c
		if c > 0:
			learned_swords.append("%s ×%d" % [sword_names[sid], c])
	var town_trips := int(counts.get("go_to_town", 0))
	var gate_strolls := int(counts.get(STROLL_GATE, 0)) + int(counts.get("guantao_choose_rule", 0)) + int(counts.get("guantao_choose_heart", 0))
	var rests := int(counts.get("rest_practice", 0)) + int(counts.get("tea_rest", 0))

	var encounters: Array[String] = []
	if bool(flags.get("uncle_guantao_met", false)):
		var stance := "答以「守规矩」" if bool(flags.get("guantao_rule_reply", false)) else "答以「察人心」"
		encounters.append("山门偶遇余观涛师叔（%s）" % stance)
	else:
		encounters.append("未在山门遇见余观涛师叔")
	if bool(flags.get("herb_lore_learned", false)):
		encounters.append("随唐小棠习得「山草辨潮」药理")
	elif bool(flags.get("xiaotang_met", false)):
		encounters.append("在山门与唐小棠搭过话")
	if bool(flags.get("archive_sense_learned", false)):
		encounters.append("同顾云舟习得「对册辨微」查证")
	elif bool(flags.get("yunzhou_met", false)):
		encounters.append("在山门与顾云舟闲谈过")
	if bool(flags.get("courtyard_human_won", false)):
		encounters.append("松院真人短交锋取胜（青崖棍客与松门刀客）")
	elif bool(flags.get("courtyard_human_tried", false)):
		encounters.append("曾在松院与青崖棍客、松门刀客试招")
	if bool(flags.get("wentian_boss_won", false)):
		encounters.append("问天剑坛破阵战胜守坛剑灵玄霄，承得「问天归真剑」真传")
	elif bool(flags.get("wentian_sword_inherited", false)):
		encounters.append("在问天剑坛临阵领悟「问天归真剑」")
	elif bool(flags.get("wentian_boss_tried", false)):
		encounters.append("曾登问天剑坛迎战守坛剑灵玄霄")
	if bool(flags.get("tea_quest_complete", false)):
		encounters.append("走完《两盏茶》——在问天峰旧剑坪静默添满两杯茶")
	elif bool(flags.get("tea_active", false)):
		encounters.append("正行至问天峰《归剑问天》支线途中")
	var build_prof := Chapter1BuildSystem.compute_combat_profile(state, false)
	var lit_m: Array = build_prof.get("lit_meridians", [])
	encounters.append("剑心行囊：贯通经脉 %d 穴 · 执剑「%s」 · 信物「%s」" % [
		lit_m.size(), str(build_prof.get("sword_name", "青松木剑")), str(build_prof.get("charm_name", "听雨竹牌"))
	])

	var town_outcomes: Array[String] = []
	if bool(flags.get("escort_delivered", false)) or bool(flags.get("escort_relay_delivered", false)):
		town_outcomes.append("石桥护药完成交割")
	elif bool(flags.get("empty_tray_returned", false)):
		town_outcomes.append("错过午时验货，替药铺送还空匾并见罗松年")
	elif bool(flags.get("herb_delivery_done", false)):
		town_outcomes.append("已在药铺帮苏阿禾验货")
	else:
		town_outcomes.append("尚未完成山下药铺首趟差事")
	var ferry_txt := ferry_case_status()
	if not ferry_txt.is_empty():
		town_outcomes.append("渡口旧单：" + ferry_txt)
	if bool(flags.get("river_tag_returned", false)):
		town_outcomes.append("河畔遗签：亲手归还周小满")
	elif bool(flags.get("river_tag_left_at_inn", false)):
		town_outcomes.append("河畔遗签：托付行栈转交")
	if bool(flags.get("chengdu_visited", false)):
		town_outcomes.append("成都锦官城：已入城漫游" + ("（锦江试锋胜）" if bool(flags.get("chengdu_escort_won", false)) else ""))
	if bool(flags.get("hangzhou_visited", false)):
		town_outcomes.append("杭州临安城：已入城漫游" + ("（西湖试剑胜）" if bool(flags.get("hangzhou_trial_won", false)) else ""))

	return {
		"ending": Chapter1BuildSystem.affinity_ending(state, false),
		"day": int(state.get("day", 1)),
		"slot": int(state.get("slot", 0)),
		"stats": stats.duplicate(true),
		"total_sword": total_sword,
		"learned_swords": learned_swords,
		"town_trips": town_trips,
		"gate_strolls": gate_strolls,
		"rests": rests,
		"encounters": encounters,
		"town_outcomes": town_outcomes,
		"morning_lesson": "定桩" if int(counts.get(ROOTED, 0)) > 0 else ("活步" if int(counts.get(STRIDE, 0)) > 0 else "未学"),
	}


func get_romance_state() -> RefCounted:
	## Decode current 10-chapter romance state from validated engine boolean flags.
	return ShuRomanceStateCls.from_flags(_dict_or_empty(state.get("flags", {})))


func evaluate_romance() -> Dictionary:
	return get_romance_state().evaluate()


func apply_romance_choices(patch: Dictionary, mark_committed: bool = false) -> Dictionary:
	## Apply romance/dark-route choices, evaluate invariants, and persist into state flags.
	var flags: Dictionary = state.get("flags", {}) as Dictionary
	var rs: Variant = ShuRomanceStateCls.from_flags(flags)
	rs.apply_choices(patch)
	if mark_committed:
		rs.ch7_committed = true
	rs.write_to_flags(flags, true)
	return rs.evaluate()
