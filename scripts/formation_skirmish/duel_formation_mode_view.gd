extends "res://scripts/formation_skirmish/relay_formation_mode_view.gd"

const DuelSession := preload("res://scripts/formation_skirmish/duel_formation_session.gd")
const DuelView := preload("res://scripts/formation_skirmish/duel_formation_view.gd")
const RehearsalView := preload("res://scripts/formation_skirmish/duel_rehearsal_view.gd")
const DuelArchive := preload("res://scripts/formation_skirmish/duel_archive_view.gd")
const COURT_EXCHANGE := "res://trunk/sword-court-exchange.json"
const REHEARSAL_BUTTON := "FirstDuelRehearsal"

@export var mountain_court_for_duels := false
@export var compact_duel_ui := false
@export var staged_duels := false
@export var duel_opening_forecast := false
@export var use_tinglan_duel_model := false
@export var duel_dialogue := false
@export var duel_exchange_comparison := false
@export var duel_contact_staging := false
@export var title_duel_practice := false
@export var connected_duel_court := false
@export var duel_court_surroundings := false
@export var duel_jiang_guard := false
@export var tinglan_duel_recoil := false
@export var formation_blade_trails := false
@export var duel_practice_pierce := false
@export var duel_landing_forecast := false
@export var duel_opening_orders := false
@export var duel_defeat_coaching := false
@export var duel_receipt_retry := false
@export var duel_defeat_journey := false
@export var duel_closing_courtesy := false
@export var duel_live_exchange_card := false
@export var duel_arrival_choice := false
@export var duel_terrain_readout := false
@export var duel_ground_readout := false
@export var duel_clay_roofs := false
@export var compact_duel_receipt_banner := false
@export var first_duel_receipt_actions := false
@export var first_duel_receipt_rehearsal := false
@export var first_duel_win_archive := false


func _build_chapter_actions(pack: Dictionary) -> PanelContainer:
	var panel := super._build_chapter_actions(pack)
	if title_duel_practice and pack.get("id") == CHAPTER_PACK:
		var wooden := panel.find_child("OpenFormationSkirmish", true, false) as Button
		var entry := _make_button("剑坪试招 · 免费", "OpenDuelPractice",
			_open_duel_practice, not _confirmation.is_empty())
		entry.focus_mode = Control.FOCUS_ALL
		entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wooden.get_parent().add_child(entry)
		wooden.get_parent().move_child(entry, wooden.get_index())
	return panel


func _open_duel_practice() -> void:
	if (_view_mode != "library" or _show_all_chapters or is_instance_valid(_formation)
			or _input_busy or _is_performing() or not _confirmation.is_empty()):
		return
	_show_duel_practice(false, DuelView.Stage.NO_CELL, "", false)


func _show_duel_practice(upper_lane: bool, cell: Vector2i, form: String, hold: bool) -> void:
	var source := DuelSession.new()
	source.swordbook_training = _swordbook
	var previous := _formation as DuelView
	var first_arrival := duel_arrival_choice and previous == null and not upper_lane
	var board := source.make_duel_practice(_featured_pack(), upper_lane, duel_practice_pierce, first_arrival)
	if board == null:
		if is_instance_valid(_formation):
			_formation.show_settlement_error("无法打开剑坪试招。")
		else:
			_set_status("无法打开剑坪试招。", true)
		return
	if cell != DuelView.Stage.NO_CELL:
		board.deploy(0, cell)
		board.choose_form(form)
		board.set_opening_hold(hold)
	if previous != null:
		remove_child(previous)
		previous.queue_free()
	var view := DuelView.new()
	view.name = "DuelPractice"
	view.practice_mode = true
	view.practice_upper_lane = upper_lane
	_configure_paired_duel(view, "rematch" if upper_lane else "duel")
	view.offer_duel_arrival = view.offer_duel_arrival and first_arrival
	_configure_formation_presentation(view)
	view.setup(board)
	view.closed.connect(_close_formation)
	view.practice_requested.connect(_replace_duel_practice.bind(view))
	_formation = view
	_screen.hide()
	add_child(view)


func _replace_duel_practice(upper_lane: bool, cell: Vector2i, form: String, hold: bool, view: DuelView) -> void:
	if _formation == view:
		_show_duel_practice(upper_lane, cell, form, hold)


func _close_formation() -> void:
	var practice := _formation.name == &"DuelPractice"
	var rehearsal := _formation is RehearsalView
	var archive_button: String = _formation.return_button_id if _formation is DuelArchive else ""
	super._close_formation()
	if practice or rehearsal or not archive_button.is_empty():
		var button_id := REHEARSAL_BUTTON if rehearsal else "OpenDuelPractice" if practice else archive_button
		var entry := ui_control(button_id)
		if entry != null:
			entry.grab_focus()


func _create_session(pack: Dictionary) -> RefCounted:
	if pack.get("id") != CHAPTER_PACK:
		return super._create_session(pack)
	var session := DuelSession.new()
	_configure_duel_session(session)
	return session


func _configure_duel_session(session: DuelSession) -> void:
	session.swordbook_training = _swordbook
	session.enable_duel_receipt_retry = duel_receipt_retry and duel_opening_orders
	session.record_duel_first_wound = duel_defeat_journey
	session.archive_first_duel_win = first_duel_win_archive


func _set_status(message: String, is_error: bool = false) -> void:
	if compact_duel_receipt_banner and not is_error and _session is DuelSession:
		var state := _snapshot()
		var receipt: Dictionary = state.last_result
		if (state.phase == "result" and receipt.get("action_id") in [DuelSession.DUEL_PASS, DuelSession.DUEL_CLOSE]
				and message == receipt.get("message")):
			message = ""
	super._set_status(message, is_error)


func _build_phase_panel() -> PanelContainer:
	var panel := super._build_phase_panel()
	var session := _session as DuelSession
	if not first_duel_receipt_actions or session == null or _route.total != 0:
		return panel
	var options := session.first_duel_followups()
	var finish := panel.find_child("ResultContinueButton", true, false) as Button
	if options.is_empty() or finish == null:
		return panel
	var state := _snapshot()
	var finish_parent := finish.get_parent()
	var controls := finish_parent as HBoxContainer
	if controls == null:
		controls = HBoxContainer.new()
		controls.add_theme_constant_override("separation", 8)
		finish_parent.add_child(controls)
		controls.get_parent().move_child(controls, finish.get_index())
		finish.reparent(controls, false)
	for index in options.size():
		var id := options[index]
		var action: Dictionary = _current_pack().actions[id]
		var label: String = action.label
		match id:
			DuelSession.FIRST_DUEL_PRACTICE:
				label = "练松风剑 · %d%s · %d精力" % [action.duration, _clock_unit(), action.costs.energy]
			DuelSession.DUEL_START:
				if state.last_result.get("action_id") == DuelSession.FIRST_DUEL_PRACTICE:
					label = "带松风剑切磋"
				label += " · %d%s" % [action.duration, _clock_unit()]
		var button := _make_button(label, "FirstDuelAction_" + id,
			_take_first_duel_action.bind(id, str(state.run_id), int(state.revision)), not _confirmation.is_empty())
		button.focus_mode = Control.FOCUS_ALL
		button.tooltip_text = str(action.description)
		controls.add_child(button)
		controls.move_child(button, index)
	if first_duel_receipt_rehearsal and DuelSession.DUEL_START in options \
			and state.last_result.get("action_id") == DuelSession.FIRST_DUEL_PRACTICE:
		var rehearsal := _make_button("先到剑坪试招 · 免费", REHEARSAL_BUTTON,
			_open_rehearsal_from_receipt.bind(str(state.run_id), int(state.revision)), not _confirmation.is_empty())
		rehearsal.focus_mode = Control.FOCUS_ALL
		controls.add_child(rehearsal)
		controls.move_child(rehearsal, 0)
	return panel


func _open_rehearsal_from_receipt(run_id: String, revision: int) -> void:
	if is_instance_valid(_formation):
		return
	_show_receipt_rehearsal(run_id, revision, {})


func _show_receipt_rehearsal(run_id: String, revision: int, plan: Dictionary) -> void:
	var session := _session as DuelSession
	var state := _snapshot()
	if (session == null or _route.total != 0 or _input_busy or _is_performing() or not _confirmation.is_empty()
			or state.run_id != run_id or state.revision != revision):
		return
	var board := session.first_duel_rehearsal()
	if board == null or (not plan.is_empty() and not board.apply_duel_setup(plan)):
		return
	if is_instance_valid(_formation):
		remove_child(_formation)
		_formation.queue_free()
	var view := RehearsalView.new()
	view.name = "FirstDuelRehearsalView"
	_configure_paired_duel(view, "duel")
	_configure_formation_presentation(view)
	view.offer_duel_arrival = false
	var duration: int = _current_pack().actions[DuelSession.DUEL_START].duration
	view.formal_caption = "按此阵切磋 · %d%s" % [duration, _clock_unit()]
	view.setup(board)
	view.closed.connect(_close_formation)
	view.practice_requested.connect(_restart_receipt_rehearsal.bind(view, run_id, revision))
	view.formal_requested.connect(_adopt_rehearsal_plan.bind(view, run_id, revision))
	_formation = view
	_screen.hide()
	add_child(view)


func _restart_receipt_rehearsal(_upper: bool, cell: Vector2i, form: String, hold: bool,
		view: RehearsalView, run_id: String, revision: int) -> void:
	if _formation == view:
		_show_receipt_rehearsal(run_id, revision, {"cell": cell, "form": form, "hold": hold})


func _adopt_rehearsal_plan(plan: Dictionary, view: RehearsalView, run_id: String, revision: int) -> void:
	var session := _session as DuelSession
	if session == null or _formation != view or _input_busy or _is_performing() or not _confirmation.is_empty():
		return
	_input_busy = true
	var result := session.take_first_duel_followup(DuelSession.DUEL_START, run_id, revision, plan)
	_input_busy = false
	if not result.ok:
		view.show_settlement_error(str(result.reason))
		return
	_close_formation()
	_set_status("")
	_render()


func _take_first_duel_action(id: String, run_id: String, revision: int) -> void:
	var session := _session as DuelSession
	if (session == null or _route.total != 0 or _input_busy or _is_performing()
			or not _confirmation.is_empty() or is_instance_valid(_formation) or is_instance_valid(_manual)):
		return
	_input_busy = true
	var result := session.take_first_duel_followup(id, run_id, revision)
	_input_busy = false
	_set_status("" if result.ok else str(result.reason), not result.ok)
	_render()


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	var session := _session as DuelSession
	if first_duel_win_archive and state.last_result.has(DuelSession.DUEL_FIRST_WIN):
		var finish := parent.get_node_or_null("ResultContinueButton") as Button
		var entry := _duel_archive_button("回看剑坪首胜 · 免费", "FirstDuelArchiveFromResult", state)
		parent.add_child(entry)
		if finish != null:
			parent.move_child(entry, finish.get_index())
	if session == null or not duel_receipt_retry:
		return
	var offer := session.duel_retry_offer()
	if offer.is_empty():
		return
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var summary := _make_label("%s\n再切磋收场花 %d %s。" % [offer.summary, offer.duration, _clock_unit()],
		15, TEAL, true, "DuelReceiptRetryOffer")
	summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(summary)
	var entry := _make_button("按建议再切磋", "DuelReceiptRetry",
		_open_duel_retry.bind(str(state.run_id), int(state.revision)), not _confirmation.is_empty())
	entry.focus_mode = Control.FOCUS_ALL
	row.add_child(entry)
	parent.add_child(row)
	var finish := parent.get_node_or_null("ResultContinueButton")
	if finish != null:
		parent.move_child(row, finish.get_index())


func _build_action_column() -> Control:
	var column := super._build_action_column()
	var state := _snapshot()
	var session := _session as DuelSession
	if first_duel_win_archive and session != null and state.scene == "tingyu_corridor" \
			and not session.first_duel_win_receipt().is_empty():
		var list := column.find_child("ActionList", true, false)
		var entry := _duel_archive_button("回看剑坪首胜\n逐拍复盘 · 免费", "FirstDuelArchiveFromCorridor", state)
		entry.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		entry.custom_minimum_size.y = 72
		list.add_child(entry)
		list.move_child(entry, 0)
	return column


func _duel_archive_button(caption: String, id: String, state: Dictionary) -> Button:
	var entry := _make_button(caption, id,
		_open_first_duel_archive.bind(str(state.run_id), int(state.revision), id),
		_is_performing() or not _confirmation.is_empty())
	entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
	entry.focus_mode = Control.FOCUS_ALL
	return entry


func _open_first_duel_archive(run_id: String, revision: int, id: String) -> void:
	var session := _session as DuelSession
	var state := _snapshot()
	if session == null or _input_busy or _is_performing() or is_instance_valid(_formation) \
			or not _confirmation.is_empty() or state.run_id != run_id or int(state.revision) != revision:
		return
	var duel := session.restore_first_duel_win(session.first_duel_win_receipt())
	if duel == null:
		_set_status("这份剑坪战报暂时无法还原。", true)
		_render()
		return
	var review := DuelArchive.new()
	review.name = "FirstDuelArchive"
	review.return_button_id = id
	_configure_paired_duel(review, "duel")
	_configure_formation_presentation(review)
	review.offer_duel_arrival = false
	review.setup(duel)
	review.closed.connect(_close_formation)
	_formation = review
	_screen.hide()
	add_child(review)
	review.start_review()


func _open_duel_retry(run_id: String, revision: int) -> void:
	var session := _session as DuelSession
	if session == null or _input_busy or _is_performing() or is_instance_valid(_formation) or not _confirmation.is_empty():
		return
	_input_busy = true
	var result := session.open_duel_retry(run_id, revision)
	_input_busy = false
	_set_status("" if result.ok else str(result.reason), not result.ok)
	_render()


func _render() -> void:
	var session := _session as DuelSession
	if session == null or session.duel_formation == null:
		super._render()
		return
	if is_instance_valid(_formation):
		return
	var view := DuelView.new()
	_configure_paired_duel(view, "rematch" if session._rematch(session.DUEL_START) else "duel")
	view.return_to_retry_result = session.opened_duel_retry
	view.offer_duel_arrival = view.offer_duel_arrival and not session.opened_rehearsed_first_duel
	view.setup(session.duel_formation)
	_open_formal_formation(view, "DuelFormation", session, session.duel_formation)


func _settle_formation(session: SparringSession, board: RefCounted, run_id: String, operation: String) -> void:
	var view := _formation as DuelView
	if not is_instance_valid(view) or not view.can_return_to_retry_result():
		super._settle_formation(session, board, run_id, operation)
		return
	var duel := session as DuelSession
	if duel == null or _session != duel or duel.duel_formation != board:
		return
	var returned := duel.return_to_duel_retry_result(run_id, operation)
	if not returned.ok:
		view.show_settlement_error(str(returned.reason))
		return
	_close_formation()
	_set_status("")
	_render()
	var entry := ui_control("DuelReceiptRetry")
	if entry != null:
		entry.grab_focus()


func _configure_paired_duel(view: DuelView, dialogue_id: String) -> void:
	_configure_duel_view(view, dialogue_id)
	if connected_duel_court:
		if duel_clay_roofs:
			view.stage_script = preload("res://scripts/formation_skirmish/sword_court_clay_stage.gd")
		elif duel_ground_readout:
			view.stage_script = preload("res://scripts/formation_skirmish/sword_court_ground_stage.gd")
		else:
			view.stage_script = DuelView.TerrainStage if duel_terrain_readout else preload("res://scripts/formation_skirmish/mountain_duel_court_stage.gd")
		view.court_surroundings = duel_court_surroundings
	view.compare_duel_openings = duel_exchange_comparison
	view.focus_battlefield = duel_exchange_comparison
	view.enable_deployment_drag = duel_exchange_comparison
	view.combine_deployment_previews = duel_exchange_comparison and deployment_preview_picker
	view.duel_contact_staging = duel_contact_staging
	view.show_jiang_guard = duel_jiang_guard
	view.tinglan_duel_recoil = tinglan_duel_recoil
	view.show_blade_trails = formation_blade_trails
	view.enable_landing_forecast = duel_landing_forecast
	view.enable_opening_orders = duel_opening_orders
	view.offer_duel_arrival = duel_arrival_choice and duel_opening_orders
	view.enable_defeat_coaching = duel_defeat_coaching
	view.closing_courtesy = duel_closing_courtesy and staged_duels and use_tinglan_duel_model
	view.show_live_exchange_card = duel_live_exchange_card and staged_duels
	view.thin_battle_frame = duel_contact_staging
	view.focus_exchange_nameplates = duel_contact_staging


func _configure_duel_view(view: DuelView, dialogue_id: String) -> void:
	view.use_mountain_court = mountain_court_for_duels
	view.compact_battle_ui = compact_duel_ui
	view.staged_exchanges = staged_duels
	view.show_duel_forecast = duel_opening_forecast
	view.use_tinglan_model = use_tinglan_duel_model
	if duel_dialogue:
		var lines := _read_formation_lines(COURT_EXCHANGE)
		var exchange: Variant = lines.get(dialogue_id)
		if exchange is Dictionary:
			view.court_speaker = str(lines.get("speaker", ""))
			view.court_dialogue = exchange
