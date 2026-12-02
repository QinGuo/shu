extends "res://scripts/formation_skirmish/bridge_formation_mode_view.gd"

const RelaySession := preload("res://scripts/formation_skirmish/relay_formation_session.gd")
const BridgeTrial := preload("res://scripts/formation_skirmish/bridge_formation_trial_view.gd")

@export var shared_bridge_rehearsal := false
@export var title_bridge_rehearsal := false
@export var bridge_dispatch_rehearsal := false
@export var bridge_dispatch_packing_comparison := false
@export var bridge_persistent_relay_lineup := false

var _trial_positions: Dictionary = {}
var _trial_encounter := ""
var _relay_lineup: Array[Vector2i] = []
var _relay_lineup_run := ""
var _dispatch_board: EscortSession.BridgeFormation


func _build_chapter_actions(pack: Dictionary) -> PanelContainer:
	var panel := super._build_chapter_actions(pack)
	if not title_bridge_rehearsal or pack.get("id") != CHAPTER_PACK:
		return panel
	var controls := panel.get_child(0) as VBoxContainer
	var wooden := controls.get_node("OpenFormationSkirmish") as Button
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	controls.add_child(row)
	wooden.reparent(row, false)
	wooden.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bridge := _make_button("石桥演练 · 免费", "OpenBridgePractice", _open_title_bridge, not _confirmation.is_empty())
	bridge.focus_mode = Control.FOCUS_ALL
	bridge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(bridge)
	return panel


func _create_session(pack: Dictionary) -> RefCounted:
	if pack.get("id") != CHAPTER_PACK:
		return super._create_session(pack)
	var session := RelaySession.new()
	session.swordbook_training = _swordbook
	return session


func _render() -> void:
	if not _formation is BridgeTrial:
		super._render()


func _bridge_offer(state: Dictionary) -> Dictionary:
	var offer := super._bridge_offer(state)
	if offer.get("action") == SparringSession.RELAY_START:
		offer.label = "补运布阵 · 1 时辰"
	return offer


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	if not bridge_dispatch_rehearsal:
		return
	var depart := parent.find_child("BridgeEscortButton", true, false) as Button
	if depart == null:
		return
	var encounter := str(_bridge_offer(state).action)
	var preview := _make_button("先行试阵 · 免费", "BridgeDispatchPreview",
		_open_dispatch_preview.bind(encounter, str(state.run_id), int(state.revision)), depart.disabled)
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview.focus_mode = Control.FOCUS_ALL
	depart.get_parent().add_child(preview)
	depart.get_parent().move_child(preview, depart.get_index())
	if bridge_persistent_relay_lineup and encounter == SparringSession.RELAY_START and not depart.disabled:
		var session := _session as RelaySession
		var placement := session.relay_lineup()
		if not placement.is_empty():
			var board := session.make_dispatch_rehearsal(encounter)
			if board == null:
				return
			var usable := board.deploy_lineup(placement)
			var message := "廊下阵形可用 · 先行试阵可查看落点" if usable else "廊下阵形有落点被占 · 可先行试阵调整"
			var note := _make_label(message, 15, TEAL, true, "BridgeDispatchLineupNote")
			parent.add_child(note)


func _open_dispatch_preview(encounter: String, run_id: String, revision: int) -> void:
	if is_instance_valid(_formation) or _input_busy or _is_performing() or not _confirmation.is_empty():
		return
	var state := _snapshot()
	if state.get("run_id") != run_id or state.get("revision") != revision:
		return
	_show_formation_trial(encounter, false, true)


func _depart_with_plan(cells: Array[Vector2i], guard: bool, tide: bool, encounter: String,
		session: RelaySession, view: BridgeTrial) -> void:
	if _formation != view or _session != session or _input_busy:
		return
	_input_busy = true
	var result := session.begin_bridge_with_plan(encounter, cells, guard, tide)
	_input_busy = false
	if not result.ok:
		view.show_settlement_error(str(result.reason))
		return
	if bridge_arrival_orders:
		_dispatch_board = session.bridge_formation
	_close_formation_trial()
	_render()


func _open_bridge_rehearsal() -> void:
	var session := _session as RelaySession
	if session == null:
		super._open_bridge_rehearsal()
		return
	if is_instance_valid(_formation) or _input_busy or not _confirmation.is_empty():
		return
	var options := session.bridge_rehearsal_options()
	if not options.is_empty():
		_show_formation_trial(str(options.back()))


func _open_title_bridge() -> void:
	if (_view_mode != "library" or _show_all_chapters or is_instance_valid(_formation)
			or _input_busy or _is_performing() or not _confirmation.is_empty()):
		return
	_show_formation_trial(SparringSession.ESCORT_START, true)


func _show_formation_trial(encounter: String, from_title := false, from_dispatch := false) -> void:
	var session := _session as RelaySession
	var current: EscortSession.BridgeFormation
	if from_title:
		var source := RelaySession.new()
		source.swordbook_training = _swordbook
		current = source.make_title_bridge_rehearsal(_featured_pack(), encounter)
	elif from_dispatch:
		current = session.make_dispatch_rehearsal(encounter)
	else:
		current = session.make_formation_rehearsal(encounter)
	if current == null:
		if from_title:
			_set_status("无法打开石桥演练。", true)
		elif from_dispatch:
			_set_status("当前无法试阵，可回交运木牌查看出发条件。", true)
		return
	var loan: EscortSession.BridgeFormation
	var fee := ""
	if not from_title and not from_dispatch and encounter == SparringSession.RELAY_START and not _snapshot().flags.companion_cover_learned:
		var forecast := _planner.rehearsal_after_plan(session, COVER_ROUTE, encounter, _make_projected_trial)
		if not forecast.is_empty():
			loan = forecast.battle
			var cost: Dictionary = forecast.rows[1].receipt.delta
			fee = "%d%s、%d精力" % [int(cost.slots), _clock_unit(), -int(cost.stats.energy)]
	var alternative := ""
	var alternative_label := ""
	var options: Array = [SparringSession.ESCORT_START, SparringSession.RELAY_START] if from_title else session.bridge_rehearsal_options()
	if options.size() > 1:
		alternative = options[1] if encounter == options[0] else options[0]
		alternative_label = "看首趟布阵" if alternative == SparringSession.ESCORT_START else "看补运布阵"

	var previous := _formation as BridgeTrial
	if previous != null:
		_trial_positions[_trial_encounter] = previous.positions()
		remove_child(previous)
		previous.queue_free()
	_trial_encounter = encounter

	var trial := BridgeTrial.new()
	trial.name = "BridgeTitleTrial" if from_title else "BridgeFormationTrial"
	trial.return_to_title = from_title
	trial.dispatch_rehearsal = from_dispatch
	trial.theme = _theme_resource
	if shared_bridge_rehearsal:
		_configure_bridge_view(trial)
		if bridge_push_landings:
			_configure_formation_presentation(trial)
		else:
			if trial.focus_battlefield:
				trial.court_illustration = court_illustration
				trial.enable_battle_review = formal_battle_review and trial.staged_exchanges
			trial.enable_playback_controls = formal_playback_controls and trial.staged_exchanges
			trial.enable_contact_log = formal_contact_log
			trial.use_jiang_motion = jiang_combat_motion and trial.staged_exchanges
		trial.enable_placement_trial = from_title and bridge_placement_trial
		trial.allow_relay_lineup = (not from_title and not from_dispatch and encounter == SparringSession.RELAY_START
			and session.relay_status(int(session.state.day)) in ["wait_day", "ready"])
		if trial.allow_relay_lineup:
			trial.remembered_lineup = _current_relay_lineup(session)
			trial.relay_lineup_remembered.connect(_remember_relay_lineup)
		if bridge_persistent_relay_lineup and from_dispatch and encounter == SparringSession.RELAY_START:
			trial.rehearsal_lineup = session.relay_lineup()
	var placement: Array[Vector2i] = []
	placement.assign(_trial_positions.get(encounter, trial.remembered_lineup))
	trial.setup_trial(current, loan, placement, fee, alternative, alternative_label)
	if bridge_opening_scene and bridge_dialogue and from_title and encounter == SparringSession.ESCORT_START:
		trial.show_bridge_approach = true
		trial.show_bridge_arrival = bridge_arrival_scene and previous == null
		_set_bridge_dialogue(trial, "center")
	trial.closed.connect(_close_formation_trial)
	trial.encounter_requested.connect(_show_formation_trial.bind(from_title))
	if from_dispatch:
		trial.dispatch_requested.connect(_depart_with_plan.bind(encounter, session, trial))
		if bridge_dispatch_packing_comparison and encounter == SparringSession.ESCORT_START:
			trial.packing_other = session.make_dispatch_packing_comparison()
			if trial.packing_other != null:
				var state := _snapshot()
				trial.packing_near_bank = bool(state.flags.herb_delivery_sorted)
				_configure_packing_site(trial)
				trial.packing_comparison_requested.connect(_show_packing_comparison.bind(
					trial, str(state.run_id), int(state.revision)))
	_formation = trial
	_screen.hide()
	add_child(trial)


func _configure_packing_site(trial: BridgeTrial) -> void:
	if bridge_dialogue:
		trial.show_bridge_approach = bridge_opening_scene
		trial.show_deployment_briefing = false
		_set_bridge_dialogue(trial, "near_bank" if trial.packing_near_bank else "center")


func _show_packing_comparison(board: EscortView.Escort, source: BridgeTrial, run_id: String, revision: int) -> void:
	var state := _snapshot()
	if _formation != source or _input_busy or state.get("run_id") != run_id or state.get("revision") != revision:
		return
	var trial := BridgeTrial.new()
	trial.name = "BridgePackingComparison"
	trial.packing_comparison_only = true
	trial.packing_near_bank = not source.packing_near_bank
	_configure_bridge_view(trial)
	trial.enable_guard_rehearsal = false
	_configure_formation_presentation(trial)
	trial.setup_trial(board, null, source.positions(), "", "", "")
	_configure_packing_site(trial)
	trial.closed.connect(_return_from_packing_comparison.bind(trial, source))
	source.hide()
	source.process_mode = Node.PROCESS_MODE_DISABLED
	_formation = trial
	add_child(trial)


func _return_from_packing_comparison(trial: BridgeTrial, source: BridgeTrial) -> void:
	if _formation != trial or not is_instance_valid(source):
		return
	remove_child(trial)
	trial.queue_free()
	_formation = source
	source.process_mode = Node.PROCESS_MODE_INHERIT
	source.show()
	source.restore_packing_launcher(_battle_audio_enabled)


func _remember_relay_lineup(placement: Array[Vector2i]) -> void:
	if bridge_persistent_relay_lineup:
		(_session as RelaySession).remember_relay_lineup(placement)
		return
	_relay_lineup = placement.duplicate()
	_relay_lineup_run = str(_snapshot().run_id)


func _current_relay_lineup(session: RelaySession) -> Array[Vector2i]:
	if bridge_persistent_relay_lineup:
		return session.relay_lineup()
	return _relay_lineup.duplicate() if _relay_lineup_run == str(session.state.run_id) else []


func _open_formal_formation(view: FormationView, encounter: String, session: SparringSession, board: RefCounted) -> void:
	if view is EscortView and board == _dispatch_board:
		_dispatch_board = null
		(view as EscortView).ask_arrival_order = false
		(view as EscortView).use_dispatch_order = true
	if shared_bridge_rehearsal and view is EscortView and session._active_encounter == SparringSession.RELAY_START:
		(view as EscortView).rehearsal_lineup = _current_relay_lineup(session as RelaySession)
	super._open_formal_formation(view, encounter, session, board)


func _make_projected_trial(projected: RelaySession, encounter: String) -> RefCounted:
	return projected.make_formation_rehearsal(encounter)


func _close_formation_trial() -> void:
	if not _formation is BridgeTrial:
		return
	var trial := _formation as BridgeTrial
	var launcher_id := "OpenBridgePractice" if trial.return_to_title else OPEN
	if trial.report_rehearsal:
		launcher_id = trial.report_launcher
	elif trial.dispatch_rehearsal:
		launcher_id = "BridgeDispatchPreview"
	_close_formation()
	_trial_positions.clear()
	_trial_encounter = ""
	var launcher := ui_control(launcher_id)
	if launcher != null:
		launcher.grab_focus()


func _input(event: InputEvent) -> void:
	if _formation is BridgeTrial and event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed and not event.echo:
		if shared_bridge_rehearsal and (_formation as BridgeTrial).has_deployment_drag():
			(_formation as BridgeTrial).cancel_deployment_drag()
		elif (_formation as BridgeTrial).packing_comparison_only:
			(_formation as BridgeTrial).closed.emit()
		else:
			_close_formation_trial()
		get_viewport().set_input_as_handled()
		return
	super._input(event)
