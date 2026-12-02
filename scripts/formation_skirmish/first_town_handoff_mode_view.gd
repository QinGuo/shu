extends "res://scripts/formation_skirmish/bridge_mentor_mode_view.gd"

const APOTHECARY := "su_ahe"
const TOWN_STEP: Array[String] = ["go_to_town"]
const CORRIDOR_STEP: Array[String] = ["return_to_corridor"]
const TRIAL_RETURN_NOTES := "res://trunk/bamboo-mentor-notes.json"
const MOUNTAIN_EXIT := "mountain_exit"
const TEA_SHELTER := "tea_seller"
const TAG_HANDOFFS := [RiverSession.RETURN_TAG, RiverSession.LEAVE_TAG]
const ZHOU_RECALL := "recall_river_tag_zhou"
const CROSSING_RECEIPTS := [SparringSession.ESCORT_PASS, SparringSession.ESCORT_CLOSE,
	SparringSession.RELAY_PASS, SparringSession.RELAY_CLOSE]
const PHARMACY_CROSSINGS := {"open_bridge_handoff": SparringSession.ESCORT_PASS,
	"open_relay_handoff": SparringSession.RELAY_PASS, "open_road_handoff": SparringSession.RELAY_CLOSE}

@export var bridge_receipt_routes := false
@export var bridge_delivery_handoff := false
@export var river_tag_receipt_routes := false
@export var first_duel_town_route := false
@export var first_duel_court_arrivals := false
@export var wooden_debrief_handoff := false
@export var journey_morning_handoff := false
@export var trial_return_debrief := false


func _build_phase_panel() -> PanelContainer:
	var panel := super._build_phase_panel()
	var state := _snapshot()
	var journey := _report_departure(state)
	if not journey.is_empty():
		var arrived := state.merged(journey.position, true)
		var plan := _pharmacy_work(arrived)
		var label := "下山 · %d%s" % [int(journey.rows[0].receipt.delta.slots), _clock_unit()]
		var arrival := "%s到集镇" % _clock_position_text(journey.position, int(journey.position.day) != int(state.day))
		if not plan.is_empty():
			arrival += " · " + str(plan.summary)
		_add_handoff(panel, label, "FirstReportDeparture", arrival,
			_depart_after_report.bind(str(state.run_id), int(state.revision)))
	elif _first_town_arrival(state):
		var plan := _pharmacy_work(state)
		if not plan.is_empty():
			_add_handoff(panel, plan.label, "FirstArrivalPharmacy", plan.summary,
				_walk_after_arrival.bind(str(state.run_id), int(state.revision)))
	elif _knot_receipt_pending(state):
		_add_handoff(panel, "沿石阶返山", "KnotReceiptReturn", "",
			_walk_after_knot.bind(str(state.run_id), int(state.revision)))
	elif bridge_receipt_routes and _bridge_receipt_pending(state):
		_add_bridge_receipt_routes(panel, state)
	elif river_tag_receipt_routes and _tag_receipt_pending(state):
		_add_tag_receipt_routes(panel, state)
	if first_duel_town_route and state.get("phase") == "result" and state.get("scene") == "back_mountain":
		_add_duel_town_route(panel, state)
	if wooden_debrief_handoff and state.get("phase") == "result":
		_add_court_debrief_handoff(panel, state)
	if bridge_delivery_handoff:
		_add_bridge_report_after_return(panel, state)
	if journey_morning_handoff and state.get("phase") == "result":
		_add_journey_morning_handoff(panel, state)
	if trial_return_debrief and state.get("phase") == "result":
		_add_trial_return_handoff(panel, state)
	return panel


func _add_trial_return_handoff(panel: PanelContainer, state: Dictionary) -> void:
	var session := _session as TrialSession
	if session == null:
		return
	var run_id := str(state.run_id)
	var revision := int(state.revision)
	var journey := _trial_return_route(session, state)
	if not journey.is_empty():
		var duration: int = journey.rows[0].receipt.delta.slots
		var travel_cost := "免费" if duration == 0 else "%d%s" % [duration, _clock_unit()]
		_add_handoff(panel, "回听雨廊 · %s" % travel_cost, "TrialReportReturn", "",
			_return_from_trial.bind(run_id, revision))
		return
	var study := session.study_after_trial_return()
	if study.is_empty():
		return
	var original: TrialSession.TrialFormation = study.original
	var alternate: TrialSession.TrialFormation = study.alternate
	while alternate.outcome.is_empty():
		alternate.advance()
	var note := _trial_mentor_annotation(original)
	var difference := "%s原阵 %d/%d · 换听岚%s预计%s %d/%d" % [
		"守成 · " if original.outcome == "胜" else "败退 · ", original.basket.hp, original.basket.max_hp,
		_trial_order(alternate.basket_guard), "守成" if alternate.outcome == "胜" else "败退",
		alternate.basket.hp, alternate.basket.max_hp]
	_add_handoff(panel, "换%s · 免费试阵" % _trial_order(alternate.basket_guard), "OpenTrialStudy",
		(note + "\n" + difference).strip_edges(), _rehearse_trial_after_return.bind(run_id, revision))


func _trial_mentor_annotation(board: TrialSession.TrialFormation) -> String:
	var notes := _read_formation_lines(TRIAL_RETURN_NOTES)
	var morning := board.first_morning_comparison(board.recorded_review[0])
	var line := str(notes.get("orders", ""))
	if morning.has("blocked"):
		line = str(notes.get("root", "")).replace("{blocked}", str(morning.blocked))
	elif morning.has("actual_steps"):
		line = str(notes.get("stride", "")).replace("{steps}", str(morning.actual_steps))
	elif board.knot_repaired > 0:
		line = str(notes.get("knot", "")).replace("{repair}", str(board.knot_repaired))
	return "叶知闲 · 阵图\n" + line if not line.is_empty() else ""


func _trial_return_route(session: TrialSession, state: Dictionary) -> Dictionary:
	if _route.total != 0 or state.scene != "back_mountain" or state.get("phase") != "result" \
			or session.trial_review_receipt().is_empty():
		return {}
	return _planner.forecast_after_result(session, CORRIDOR_STEP)


func _return_from_trial(run_id: String, revision: int) -> void:
	var session := _session as TrialSession
	var state := _snapshot()
	if session == null or not _current_handoff(state, run_id, revision) or is_instance_valid(_formation):
		return
	var journey := _trial_return_route(session, state)
	if not journey.is_empty() and session.acknowledge_result().ok:
		_run_planned_step(journey.rows[0])


func _rehearse_trial_after_return(run_id: String, revision: int) -> void:
	var session := _session as TrialSession
	if session == null or not _morning_trial_intent(_snapshot(), run_id, revision):
		return
	var study := session.study_after_trial_return()
	if not study.is_empty():
		_present_trial_practice(study.alternate, "return_study")


func _add_journey_morning_handoff(panel: PanelContainer, state: Dictionary) -> void:
	var session := _session as DawnSession
	if session == null:
		return
	var action := session.corridor_action_after_receipt()
	var run_id := str(state.run_id)
	var revision := int(state.revision)
	if not action.is_empty():
		var label := "向叶知闲请教晨课" if action == MorningLessonSession.OPEN_LESSON else "同师父归廊记行"
		_add_handoff(panel, label, "JourneyMorningFollowup", "", _open_journey_morning_followup.bind(action, run_id, revision))
		return
	var preview := session.dawn_rest_preview(true)
	if not preview.is_empty():
		var hint := "余下 %d%s · 精力 %d → %d" % [preview.duration, _clock_unit(), preview.energy_before, preview.energy_after]
		_add_handoff(panel, "歇至明早", "JourneyMorningRest", hint, _rest_after_journey.bind(run_id, revision))


func _open_journey_morning_followup(action: String, run_id: String, revision: int) -> void:
	if not _current_handoff(_snapshot(), run_id, revision) or is_instance_valid(_formation):
		return
	var result: Dictionary = (_session as DawnSession).open_corridor_followup(action, run_id, revision)
	_set_status("" if result.ok else str(result.reason), not result.ok)
	_render()


func _rest_after_journey(run_id: String, revision: int) -> void:
	if _current_handoff(_snapshot(), run_id, revision) and not is_instance_valid(_formation):
		_request_dawn_rest(true)


func _build_choice_prompt(parent: VBoxContainer, event_view: Dictionary) -> void:
	super._build_choice_prompt(parent, event_view)
	if not bridge_delivery_handoff or event_view.get("event_id") not in HANDOFF_EVENTS:
		return
	var state := _snapshot()
	for index in range(state.journal.size() - 1, -1, -1):
		var opening: String = state.journal[index].action_id
		if not PHARMACY_CROSSINGS.has(opening):
			continue
		var crossing: String = PHARMACY_CROSSINGS[opening]
		var facts := _reported_crossing(state.journal.slice(0, index), crossing)
		if not facts.is_empty():
			var note := _crossing_lines([{"action": crossing, "facts": facts}])
			for retreat: String in facts.get(EscortSession.BRIDGE_RETREATS, []):
				note += " · %s退阵" % EscortView.Escort.SHORT_NAMES[retreat]
			var label := _make_label(note, 15, TEAL, true, "BridgeHandoffOutcome")
			parent.add_child(label)
		return


func _add_bridge_report_after_return(panel: PanelContainer, state: Dictionary) -> void:
	var session := _session as EscortSession
	if session == null:
		return
	var action := session.bridge_report_after_return()
	if action.is_empty():
		return
	var report: Dictionary = _current_pack().actions[action]
	var fee := "免费" if report.duration == 0 else "%d%s" % [report.duration, _clock_unit()]
	_add_handoff(panel, "%s · %s" % [report.label, fee], "BridgeReportFromReturn", "",
		_report_bridge_from_return.bind(str(state.run_id), int(state.revision)))


func _report_bridge_from_return(run_id: String, revision: int) -> void:
	var session := _session as EscortSession
	if session == null or not _current_handoff(_snapshot(), run_id, revision) or is_instance_valid(_formation):
		return
	var report := session.report_bridge_after_return(run_id, revision)
	_set_status("" if report.ok else str(report.reason), not report.ok)
	_render()


func _add_court_debrief_handoff(panel: PanelContainer, state: Dictionary) -> void:
	var session := _session as WoodenSession
	if session == null:
		return
	if session.can_debrief_after_court_return():
		_add_debrief_arrivals(panel, state)
		_add_handoff(panel, "向师父问剑", "WoodenDebriefTalk", "",
			_open_court_debrief.bind(str(state.run_id), int(state.revision)))
	elif _court_win_pending(state):
		var existing_return := panel.find_child("FirstDuelReturn", true, false) as Button
		if existing_return != null:
			existing_return.text = "回廊问剑或下山"
		elif not _planner.forecast_after_result(session, CORRIDOR_STEP).is_empty():
			_add_handoff(panel, "回廊向师父问剑", "WoodenDebriefReturn", "",
				_return_for_court_debrief.bind(str(state.run_id), int(state.revision)))


func _court_win_pending(state: Dictionary) -> bool:
	return (_session is WoodenSession and state.phase == "result" and state.scene == "back_mountain"
		and state.last_result.get("action_id") == WoodenSession.FORMATION_PASS
		and not state.flags.get("formation_debrief_done", true))


func _return_for_court_debrief(run_id: String, revision: int) -> void:
	var state := _snapshot()
	if not _current_handoff(state, run_id, revision) or not _court_win_pending(state):
		return
	var journey := _planner.forecast_after_result(_session, CORRIDOR_STEP)
	if not journey.is_empty() and _session.acknowledge_result().ok:
		_run_planned_step(journey.rows[0])


func _open_court_debrief(run_id: String, revision: int) -> void:
	if (not _current_handoff(_snapshot(), run_id, revision) or not _session is WoodenSession
			or is_instance_valid(_formation)):
		return
	var report: Dictionary = _session.open_debrief_after_court_return(run_id, revision)
	_set_status("" if report.ok else str(report.reason), not report.ok)
	_render()


func _add_debrief_arrivals(panel: PanelContainer, state: Dictionary) -> void:
	var arrival := panel.find_child("FirstDepartureArrival", true, false) as Label
	if arrival == null:
		return
	var actions: Dictionary = _current_pack().actions
	var duration := int(actions[DebriefSession.BLADE].duration)
	if int(actions[DebriefSession.TEAM].duration) != duration:
		return
	var direct := _planner.forecast_after_result(_session, TOWN_STEP)
	if direct.is_empty():
		return
	arrival.hide()
	var arrivals := _add_arrival_options(panel)
	_add_court_arrival_label(arrivals, "现在下山", "DebriefTownNow", state, direct.position, 0)
	_add_court_arrival_label(arrivals, "复盘后下山", "DebriefTownAfter", state, direct.position, duration)


func _knot_receipt_pending(state: Dictionary) -> bool:
	return (trial_knot_comparison and _town_scene() and state.get("phase") == "result"
		and state.last_result.get("action_id") == TraySession.STUDY_KNOT)


func _walk_after_knot(run_id: String, revision: int) -> void:
	var state := _snapshot()
	if not _current_handoff(state, run_id, revision) or not _knot_receipt_pending(state):
		return
	_acknowledge_result()
	if _snapshot().get("phase") == "ready":
		_walk_town_route(MOUNTAIN_EXIT)


func _add_duel_town_route(panel: PanelContainer, state: Dictionary) -> void:
	if not _has_case() or state.flags.town_visited or _route.total != 0:
		return
	if state.last_result.get("action_id") == DuelSession.FIRST_DUEL_TRAVEL:
		if panel.find_child("FirstDuelAction_" + DuelSession.DUEL_START, true, false) != null:
			_add_duel_town_forecast(panel, state)
		return
	var journey := _duel_town_journey(state)
	if journey.is_empty():
		return
	var position: Dictionary = journey.position
	var arrived := state.merged(position, true)
	var plan := _pharmacy_work(arrived)
	var summary := "%s到集镇" % _clock_position_text(position, int(position.day) != int(state.day))
	if not plan.is_empty():
		summary += " · " + str(plan.summary)
	var compare_court := first_duel_court_arrivals and _add_court_arrivals(panel, state, position)
	if panel.find_child("FirstDepartureReturn", true, false) != null:
		return
	var retry := panel.find_child("DuelReceiptRetry", true, false) as Button
	var compare_retry := (duel_defeat_journey and retry != null
		and _add_duel_loss_arrivals(panel, retry.get_parent(), state, position))
	if compare_retry or compare_court:
		summary = ""
	_add_handoff(panel, "回廊准备下山", "FirstDuelReturn", summary,
		_return_after_first_duel.bind(str(state.run_id), int(state.revision)))
	if compare_retry:
		var finish := panel.find_child("ResultContinueButton", true, false) as Button
		var body := panel.get_node("PhaseContent") as VBoxContainer
		var offer_row := retry.get_parent() as HBoxContainer
		var offer := offer_row.get_node("DuelReceiptRetryOffer") as Label
		offer.reparent(body, false)
		body.move_child(offer, offer_row.get_index())
		retry.reparent(finish.get_parent(), false)
		finish.get_parent().move_child(retry, 0)
		offer_row.queue_free()
	if first_duel_court_arrivals:
		var sweep := panel.find_child("WoodenSweepManual", true, false) as Button
		if sweep != null:
			var finish := panel.find_child("ResultContinueButton", true, false) as Button
			var controls := finish.get_parent()
			sweep.reparent(controls, false)
			controls.move_child(sweep, finish.get_index())


func _add_duel_loss_arrivals(panel: PanelContainer, offer_row: Control, state: Dictionary, direct: Dictionary) -> bool:
	var actions: Dictionary = _current_pack().actions
	var duration := int(actions[DuelSession.DUEL_CLOSE].duration)
	if int(actions[DuelSession.DUEL_PASS].duration) != duration:
		return false
	var options := _add_arrival_options(panel)
	options.get_parent().move_child(options, offer_row.get_index() + 1)
	_add_court_arrival_label(options, "现在下山", "DuelLossTownNow", state, direct, 0)
	_add_court_arrival_label(options, "再切磋后", "DuelLossTownRetry", state, direct, duration)
	return true


func _add_arrival_options(panel: PanelContainer) -> HFlowContainer:
	var body := panel.get_node("PhaseContent") as VBoxContainer
	var finish := body.find_child("ResultContinueButton", true, false) as Button
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 14)
	row.add_theme_constant_override("v_separation", 2)
	body.add_child(row)
	body.move_child(row, finish.get_parent().get_index())
	return row


func _add_court_arrivals(panel: PanelContainer, state: Dictionary, direct: Dictionary) -> bool:
	var session := _session as WoodenSession
	if session == null:
		return false
	var from_win := panel.find_child("DuelWoodenEntry", true, false) != null
	var learned: bool = (state.last_result.action_id == WoodenSession.PINE_PRACTICE
		and not session.duel_pine_formation_offer().is_empty())
	if not from_win and not learned:
		return false
	var actions: Dictionary = _current_pack().actions
	var duration := int(actions[WoodenSession.FORMATION_PASS].duration)
	if int(actions[WoodenSession.FORMATION_CLOSE].duration) != duration:
		return false
	var body := panel.get_node("PhaseContent") as VBoxContainer
	var finish := body.find_child("ResultContinueButton", true, false) as Button
	var options := _add_arrival_options(panel)
	_add_court_arrival_label(options, "现在下山", "CourtArrivalDirect", state, direct, 0)
	_add_court_arrival_label(options, "闯松院后", "CourtArrivalAfter", state, direct, duration)
	if from_win and panel.find_child("DuelPineTraining", true, false) != null:
		var practice := int(actions[WoodenSession.PINE_PRACTICE].duration)
		_add_court_arrival_label(options, "练松风再闯", "CourtArrivalAfterPine", state, direct, duration + practice)
	if learned:
		var trial := body.get_node_or_null("FirstTrialTravel") as Label
		if trial != null:
			trial.hide()
			var trial_duration := int(actions[SparringSession.START].duration)
			_add_court_arrival_label(options, "先试竹径", "CourtArrivalAfterTrial", state, direct, trial_duration)
		var court_button := body.find_child("WoodenPineChallenge", true, false) as Button
		var court_note := body.find_child("WoodenPineOffer", true, false) as Label
		if court_button != null and court_note != null and court_button.get_parent() != finish.get_parent():
			var court_row := court_button.get_parent() as HBoxContainer
			court_note.reparent(body, false)
			body.move_child(court_note, options.get_index())
			court_button.reparent(finish.get_parent(), false)
			finish.get_parent().move_child(court_button, finish.get_index())
			court_row.hide()
	return true


func _add_court_arrival_label(parent: HFlowContainer, title: String, id: String, state: Dictionary,
		direct: Dictionary, extra: int) -> void:
	var position: Dictionary = _session.forecast_time(int(direct.day), int(direct.slot), extra)
	var window: Dictionary = _encounter().event_window
	var when := _route_walks.window_position(position, window)
	var time := _clock_position_text(position, int(position.day) != int(state.day))
	var labels := ["尚未开簿", "仍可验货", "已经收簿"]
	parent.add_child(_make_label("%s %s · %s" % [title, time, labels[when]], 15,
		CINNABAR if when == WalksContract.WindowPosition.AFTER else TEAL, false, id))


func _add_duel_town_forecast(panel: PanelContainer, state: Dictionary) -> void:
	var actions: Dictionary = _current_pack().actions
	var duration := int(actions[DuelSession.DUEL_PASS].duration)
	if int(actions[DuelSession.DUEL_CLOSE].duration) != duration:
		return
	var direct := _first_trial_arrivals(state, duration)
	if direct.is_empty():
		return
	var body := panel.get_node("PhaseContent") as VBoxContainer
	var finish := body.find_child("ResultContinueButton", true, false) as Button
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	body.add_child(row)
	body.move_child(row, finish.get_parent().get_index())
	row.add_child(_make_label("切磋后下山 %s" % direct.after, 15, CINNABAR if direct.late else TEAL,
		false, "FirstDuelTownDirect"))
	if panel.find_child("FirstDuelAction_" + DuelSession.FIRST_DUEL_PRACTICE, true, false) != null:
		var training := _first_trial_arrivals(state, duration + int(actions[DuelSession.FIRST_DUEL_PRACTICE].duration))
		row.add_child(_make_label("练剑再切磋后下山 %s" % training.after, 15, CINNABAR if training.late else TEAL,
			false, "FirstDuelTownTrained"))


func _duel_town_journey(state: Dictionary) -> Dictionary:
	if not _session is DuelSession or not _has_case() or not first_duel_town_route or _route.total != 0 \
			or state.phase != "result" or state.scene != "back_mountain" or state.flags.town_visited:
		return {}
	if not _duel_departure_receipt(state, 0):
		return {}
	return _planner.forecast_after_result(_session as DuelSession, FIRST_DEPARTURE_STEPS)


func _is_first_duel_result(state: Dictionary, action: String) -> bool:
	var losses := int(state.counts.get(DuelSession.DUEL_CLOSE, 0))
	return action == DuelSession.DUEL_PASS or (
		action == DuelSession.DUEL_CLOSE and not state.flags.mountain_duel_won
		and (losses == 1 or (duel_defeat_journey and losses > 1)))


func _duel_departure_receipt(state: Dictionary, skip: int) -> bool:
	var journal: Array = state.journal
	var index := journal.size() - 1 - skip
	if index < 0:
		return false
	var action := str(journal[index].action_id)
	if skip == 0 and action != state.last_result.action_id:
		return false
	if _is_first_duel_result(state, action):
		return true
	if not first_duel_court_arrivals:
		return false
	if action in [WoodenSession.FORMATION_PASS, WoodenSession.FORMATION_CLOSE]:
		index -= 1
		if index < 0:
			return false
		action = str(journal[index].action_id)
		if action == DuelSession.DUEL_PASS:
			return true
	return (action == WoodenSession.PINE_PRACTICE and int(state.counts.get(WoodenSession.PINE_PRACTICE, 0)) == 1
		and index > 0 and journal[index - 1].action_id == DuelSession.DUEL_PASS)


func _continues_first_departure(state: Dictionary) -> bool:
	if super._continues_first_departure(state):
		return true
	if not first_duel_town_route or not _has_case() or _route.total != 0 \
			or state.scene != CORRIDOR or state.flags.town_visited \
			or state.last_result.get("action_id") != FIRST_DEPARTURE_STEPS[0]:
		return false
	return (_duel_departure_receipt(state, 1)
		or (wooden_debrief_handoff and _session is WoodenSession and _session.can_debrief_after_court_return()))


func _return_after_first_duel(run_id: String, revision: int) -> void:
	var state := _snapshot()
	if not _current_handoff(state, run_id, revision):
		return
	var journey := _duel_town_journey(state)
	if not journey.is_empty() and _session.acknowledge_result().ok:
		_route.begin(_session, FIRST_DEPARTURE_STEPS)
		_run_planned_step(journey.rows[0])


func _report_departure(state: Dictionary) -> Dictionary:
	if not _session is TrialSession or not _has_case() or state.get("phase") != "result" \
			or state.get("scene") != CORRIDOR or state.flags.town_visited:
		return {}
	var event := str(state.last_result.get("event_id", ""))
	var initial: bool = _route.total == 0 and state.flags.mentor_reported and event == TrialSession.STUDY_EVENT
	var after_court := (wooden_debrief_handoff and event == DebriefSession.DEBRIEF
		and (_route.total == 0 or _route.remaining == TOWN_STEP))
	return _planner.forecast_after_result(_session, TOWN_STEP) if initial or after_court else {}


func _first_town_arrival(state: Dictionary) -> bool:
	return (_town_scene() and _has_case() and state.get("phase") == "result"
		and int(state.counts.get(TOWN_STEP[0], 0)) == 1 and state.last_result.get("action_id") == TOWN_STEP[0])


func _pharmacy_work(state: Dictionary) -> Dictionary:
	var person := _route_walks.interaction(_current_pack(), APOTHECARY)
	match _route_walks.action_for(_current_pack(), state, person):
		"open_herb_delivery":
			return {"label": "去药铺验货", "summary": "苏阿禾仍在收货"}
		TraySession.OPEN_TRAY:
			return {"label": "去药铺问空匾", "summary": "药铺已收簿，苏阿禾有空匾待还"}
	return {}


func _add_handoff(panel: PanelContainer, label: String, id: String, summary: String, selected: Callable) -> void:
	var body := panel.get_node("PhaseContent") as VBoxContainer
	var finish := body.find_child("ResultContinueButton", true, false) as Button
	var row := finish.get_parent() as HBoxContainer
	if row == null:
		row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		body.add_child(row)
		finish.reparent(row, false)
	if not summary.is_empty():
		var note := _make_label(summary, 15, TEAL, true, id + "Hint")
		body.add_child(note)
		body.move_child(note, row.get_index())
	var action := _make_button(label, id, selected, not _confirmation.is_empty())
	action.focus_mode = Control.FOCUS_ALL
	action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	finish.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(action)
	row.move_child(action, finish.get_index())


func _bridge_receipt_pending(state: Dictionary) -> bool:
	return (_town_scene() and state.get("phase") == "result"
		and state.last_result.get("action_id") in CROSSING_RECEIPTS)


func _tag_receipt_pending(state: Dictionary) -> bool:
	return (_town_scene() and state.get("phase") == "result"
		and (state.last_result.get("action_id") in TAG_HANDOFFS or state.last_result.get("action_id") == ZHOU_RECALL))


func _add_tag_receipt_routes(panel: PanelContainer, state: Dictionary) -> void:
	var run_id := str(state.run_id)
	var revision := int(state.revision)
	if state.last_result.action_id in TAG_HANDOFFS and _river_tag_route(state).get("target") == TEA_SHELTER:
		_add_handoff(panel, "回茶棚听回话", "TagReceiptTea", "",
			_walk_after_tag.bind(TEA_SHELTER, run_id, revision))
	if state.flags.river_tag_returned and (_session as IntentSession).can_read_intent():
		_add_handoff(panel, "沿石阶返山", "TagReceiptReturn", "下次竹径试剑可对照「识势」的停步。",
			_walk_after_tag.bind(MOUNTAIN_EXIT, run_id, revision))


func _walk_after_tag(target: String, run_id: String, revision: int) -> void:
	var state := _snapshot()
	if not _current_handoff(state, run_id, revision) or not _tag_receipt_pending(state):
		return
	_acknowledge_result()
	if _snapshot().get("phase") == "ready":
		_walk_town_route(target)


func _add_bridge_receipt_routes(panel: PanelContainer, state: Dictionary) -> void:
	var run_id := str(state.run_id)
	var revision := int(state.revision)
	var plan := _town_route_plan(state)
	if plan.get("target") == APOTHECARY:
		var label: String = plan.label
		if bridge_delivery_handoff:
			var item := _route_walks.interaction(_current_pack(), APOTHECARY)
			var opening := _route_walks.action_for(_current_pack(), state, item)
			if PHARMACY_CROSSINGS.has(opening):
				label = "去药铺看转递联 · 免费" if opening == "open_road_handoff" else "去药铺看签收联 · 免费"
		_add_handoff(panel, label, "BridgeReceiptPharmacy", "",
			_walk_after_bridge.bind(APOTHECARY, run_id, revision))
	var exit := _route_walks.interaction(_current_pack(), MOUNTAIN_EXIT)
	if not exit.is_empty():
		var hint := ""
		if bridge_delivery_handoff:
			var duration := int(_current_pack().actions[exit.action].duration)
			var arrival: Dictionary = _session.forecast_time(int(state.day), int(state.slot), duration)
			hint = "%s到听雨廊 · 可向师父复命" % _clock_position_text(arrival, int(arrival.day) != int(state.day))
			if state.last_result.action_id == SparringSession.ESCORT_CLOSE:
				var day: int = _session.relay_day()
				if day > 0:
					hint += " · 复命后第 %d 日起可补运" % day
		_add_handoff(panel, exit.label, "BridgeReceiptReturn", hint,
			_walk_after_bridge.bind(MOUNTAIN_EXIT, run_id, revision))


func _walk_after_bridge(target: String, run_id: String, revision: int) -> void:
	var state := _snapshot()
	if not _current_handoff(state, run_id, revision) or not _bridge_receipt_pending(state):
		return
	if target == APOTHECARY and _town_route_plan(state).get("target") != APOTHECARY:
		return
	_acknowledge_result()
	if _snapshot().get("phase") == "ready":
		_walk_town_route(target)


func _depart_after_report(run_id: String, revision: int) -> void:
	var state := _snapshot()
	if not _current_handoff(state, run_id, revision):
		return
	var journey := _report_departure(state)
	if not journey.is_empty() and _session.acknowledge_result().ok:
		_run_planned_step(journey.rows[0])


func _walk_after_arrival(run_id: String, revision: int) -> void:
	var state := _snapshot()
	if not _current_handoff(state, run_id, revision) or not _first_town_arrival(state) or _pharmacy_work(state).is_empty():
		return
	_acknowledge_result()
	if _snapshot().get("phase") == "ready":
		_walk_town_route(APOTHECARY)


func _current_handoff(state: Dictionary, run_id: String, revision: int) -> bool:
	return (not _input_busy and not _is_performing() and not is_instance_valid(_manual)
		and _confirmation.is_empty() and state.get("run_id") == run_id and state.get("revision") == revision)
