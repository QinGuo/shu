extends "res://scripts/formation_skirmish/duel_formation_mode_view.gd"

const WoodenSession := preload("res://scripts/formation_skirmish/wooden_formation_session.gd")
const WoodenView := preload("res://scripts/formation_skirmish/wooden_formation_view.gd")
const WoodenRehearsal := preload("res://scripts/formation_skirmish/wooden_rehearsal_view.gd")
const WoodenWinningReview := preload("res://scripts/formation_skirmish/wooden_winning_review_view.gd")
const WOODEN_MENTOR_REVIEW := "res://trunk/wooden-mentor-review.json"
const WOODEN_LEARNING_NOTE := "res://trunk/wooden-learning-note.json"

@export var solid_wooden_figures := false
@export var use_training_courtyard := false
@export var preview_wooden_routes := false
@export var use_wooden_rehearsal := false
@export var wooden_deployment_drag := false
@export var wooden_ground_actions := false
@export var use_veranda_courtyard := false
@export var use_wooden_mentor_review := false
@export var show_pine_gate_collapse := false
@export var compare_wooden_rehearsals := false
@export var wooden_opening_target := false
@export var wooden_opening_trace := false
@export var wooden_formation_cover := false
@export var staggered_wooden_rehearsal := false
@export var remember_wooden_opening := false
@export var inspect_wooden_reach := false
@export var mobile_wooden_rehearsal := false
@export var preview_mobile_routes := false
@export var windup_mobile_charge := false
@export var wooden_learning_review := false
@export var wooden_sweep_retry := false
@export var wooden_combat_focus := false
@export var wooden_paved_courtyard := false
@export var wooden_entry_from_duel := false
@export var wooden_duel_pine_followup := false
@export var wooden_courtyard_time := false
@export var wooden_compare_jiang_routes := false
@export var wooden_focus_nameplates := false
@export var wooden_live_courtyard_camera := false
@export var wooden_edge_hud := false
@export var wooden_simple_deployment := false
@export var wooden_quiet_courtyard := false
@export var wooden_courtyard_overview := false
@export var wooden_grounded_steps := false
@export var wooden_charge_tile_feedback := false
@export var wooden_charge_trace := false
@export var wooden_charge_review_link := false
@export var clarify_wooden_exchanges := false
@export var wooden_review_comparison := false
@export var animate_wheeled_charge := false
@export var formal_mobile_challenge := false
@export var wooden_courtyard_approach := false
@export var wooden_south_terrace := false
@export var wooden_contact_readout := false
@export var wooden_focus_ground := false
@export var wooden_terrain_inspection := false
@export var wooden_charge_readability := false
@export var wooden_charge_route_choice := false
@export var wooden_courtyard_portrayal := false
@export var wooden_courtyard_charge_contact := false
@export var wooden_charge_departure_preview := false
@export var wooden_courtyard_stage: Script
@export var wooden_linked_courtyard := false
@export var wooden_courtyard_pine_shadows := false
@export var wooden_courtyard_exchange_readout := false
@export var wooden_courtyard_arrival := false
@export var wooden_arrival_roles := false
@export var wooden_arrival_route_preview := false
@export var wooden_drag_contact_preview := false
@export var wooden_contact_result := false
@export var wooden_winning_pine_study := false
@export var wooden_south_block_review := false
@export var wooden_south_redeployment := false
@export var wooden_pine_trial := false
@export var wooden_pine_lesson := false
@export var wooden_push_landings := false
@export var manual_hex_rehearsal := false
@export var manual_opening_comparison := false
@export var wooden_winning_review := false
@export var wooden_mentor_archive := false

var _wooden_plan: Dictionary
var _wooden_plan_run := ""
var _manual_rehearsal_form := ""


func _create_session(pack: Dictionary) -> RefCounted:
	if pack.get("id") != CHAPTER_PACK:
		return super._create_session(pack)
	var session := WoodenSession.new()
	_configure_wooden_session(session)
	return session


func _configure_wooden_session(session: WoodenSession) -> void:
	_configure_duel_session(session)
	session.enable_formation_cover = wooden_formation_cover
	session.enable_mobile_challenge = formal_mobile_challenge
	session.resume_sweep_formation = wooden_sweep_retry
	session.archive_winning_review = wooden_winning_review
	session.enable_winning_pine_study = wooden_winning_pine_study
	session.enable_duel_pine_followup = wooden_duel_pine_followup
	if use_wooden_mentor_review:
		session.wooden_mentor_lines = _read_formation_lines(WOODEN_MENTOR_REVIEW)
	if wooden_learning_review:
		session.sweep_remedy_line = str(_read_formation_lines(WOODEN_LEARNING_NOTE).get("sweep", ""))


func _set_status(message: String, is_error: bool = false) -> void:
	if wooden_winning_review and not is_error:
		var receipt: Dictionary = _snapshot().get("last_result", {})
		if receipt.has(WoodenSession.WINNING_REVIEW) and message == receipt.message:
			message = "首胜战报已记入行旅，回听雨廊后可再次翻看。"
	if wooden_learning_review and not is_error and message.contains("\n" + WoodenSession.SWEEP_REMEDY_NOTE):
		message = message.get_slice("\n", 0)
	super._set_status(message, is_error)


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	var session := _session as WoodenSession
	if session == null:
		return
	if wooden_winning_review and state.last_result.has(WoodenSession.WINNING_REVIEW):
		_add_wooden_result_entry(parent, "", "", "翻看首胜战报", "WoodenReviewFromResult",
			_open_wooden_winning_review.bind(str(state.run_id), int(state.revision), "WoodenReviewFromResult"))
		var study := session.winning_pine_study_offer()
		if not study.is_empty():
			var button := _make_button("同阵试松风剑 · 免费", "WoodenWinningPineStudy",
				_open_winning_pine_study.bind(str(state.run_id), int(state.revision)), not _confirmation.is_empty())
			button.focus_mode = Control.FOCUS_ALL
			button.tooltip_text = "首胜时一人退阵。同阵试算松风守势挡 %d 点，两人都能留阵。" % study.guarded
			var controls := parent.find_child("WoodenReviewFromResult", true, false).get_parent()
			controls.add_child(button)
			controls.move_child(button, 1)
		return
	if wooden_entry_from_duel:
		var offer := session.formation_offer_from_duel()
		if not offer.is_empty():
			var summary := "松院木人阵已开放。先看中路破栅和南路绕行，开打后收场花 %d %s，首胜修为 +%d。" % [
				offer.duration, _clock_unit(), offer.growth]
			var practice := session.duel_pine_practice_offer()
			if not practice.is_empty():
				summary += "\n也可先练松风剑。命中后收剑入守，可减轻同拍反击。"
			_add_wooden_result_entry(parent, summary, "DuelWoodenOffer", "去松院布阵", "DuelWoodenEntry",
				_open_wooden_from_result.bind(str(state.run_id), int(state.revision), false))
			if not practice.is_empty():
				var label := "练松风剑 · %d%s · %d精力" % [practice.duration, _clock_unit(), practice.energy]
				var button := _make_button(label, "DuelPineTraining",
					_train_pine_after_duel.bind(str(state.run_id), int(state.revision)), not _confirmation.is_empty())
				button.focus_mode = Control.FOCUS_ALL
				var row := parent.find_child("DuelWoodenEntry", true, false).get_parent()
				row.add_child(button)
				row.move_child(button, 1)
			return
	var pine_plan := _pine_formation_plan()
	var pine_offer := session.pine_formation_offer(pine_plan)
	if not pine_offer.is_empty():
		var summary := "沿用松风留阵的站位和分工。实打收场花 %d %s。" % [pine_offer.duration, _clock_unit()]
		_add_wooden_result_entry(parent, summary, "WoodenPineOffer", "按试招阵谱闯冲阵", "WoodenPineChallenge",
			_open_pine_from_result.bind(str(state.run_id), int(state.revision)))
		return
	var learned := session.duel_pine_formation_offer()
	if not learned.is_empty():
		var summary := "可带刚学的松风剑去松院。实打收场花 %d %s。" % [learned.duration, _clock_unit()]
		_add_wooden_result_entry(parent, summary, "WoodenPineOffer", "带松风剑去松院", "WoodenPineChallenge",
			_resume_duel_pine_court.bind(str(state.run_id), int(state.revision)))
		return
	if not session.sweep_retry_plan().is_empty():
		var fee := int(_current_pack().actions[WoodenSession.FORMATION_PASS].duration)
		var summary := "沿用败阵阵形，起手换斜影剑。收场花 %d %s。" % [fee, _clock_unit()]
		_add_wooden_result_entry(parent, summary,
			"WoodenSweepRetryOffer", "按败阵复战", "WoodenSweepRetry",
			_open_wooden_from_result.bind(str(state.run_id), int(state.revision), true))
		return
	if not session.offers_sweep_review(state.last_result):
		return
	var button := _make_button("收下回报，翻看斜影剑", "WoodenSweepManual",
		_open_sweep_from_result.bind(str(state.run_id), int(state.revision)), not _confirmation.is_empty())
	button.focus_mode = Control.FOCUS_ALL
	parent.add_child(button)
	parent.move_child(button, parent.get_child_count() - 2)


func _add_wooden_result_entry(parent: VBoxContainer, summary: String, summary_id: String,
		entry_label: String, entry_id: String, open: Callable) -> void:
	var finish := parent.get_node_or_null("ResultContinueButton") as Button
	var entry := _make_button(entry_label, entry_id, open, not _confirmation.is_empty())
	entry.focus_mode = Control.FOCUS_ALL
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	if not summary.is_empty():
		var label := _make_label(summary, 15, TEAL, true, summary_id)
		if finish == null:
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			controls.add_child(label)
		else:
			parent.add_child(label)
			parent.move_child(label, finish.get_index())
	parent.add_child(controls)
	controls.add_child(entry)
	if finish != null:
		finish.reparent(controls, false)


func _open_wooden_from_result(run_id: String, revision: int, sweep: bool) -> void:
	var session := _session as WoodenSession
	if session == null or _input_busy or _is_performing() or is_instance_valid(_formation) or not _confirmation.is_empty():
		return
	_input_busy = true
	var result := session.open_formation_from_sweep(run_id, revision) if sweep else session.open_formation_from_duel(run_id, revision)
	_input_busy = false
	_set_status("" if result.ok else str(result.reason), not result.ok)
	_render()


func _train_pine_after_duel(run_id: String, revision: int) -> void:
	var session := _session as WoodenSession
	if session == null or _input_busy or _is_performing() or is_instance_valid(_formation) or not _confirmation.is_empty():
		return
	_input_busy = true
	var result := session.train_pine_from_duel(run_id, revision)
	_input_busy = false
	_set_status("" if result.ok else str(result.reason), not result.ok)
	_render()


func _resume_duel_pine_court(run_id: String, revision: int) -> void:
	var session := _session as WoodenSession
	if session == null or _input_busy or _is_performing() or is_instance_valid(_formation) or not _confirmation.is_empty():
		return
	_input_busy = true
	var result := session.open_formation_from_duel_pine(run_id, revision)
	_input_busy = false
	_set_status("" if result.ok else str(result.reason), not result.ok)
	_render()


func _open_sweep_from_result(run_id: String, revision: int) -> void:
	var state := _snapshot()
	var session := _session as WoodenSession
	if session == null or _input_busy or _is_performing() or not _confirmation.is_empty() \
			or state.run_id != run_id or int(state.revision) != revision or state.phase != "result" \
			or not session.offers_sweep_review(state.last_result):
		return
	_acknowledge_result()
	if _snapshot().phase == "ready":
		_open_manual_page(WoodenSession.SWEEP_PRACTICE)


func _open_pine_from_result(run_id: String, revision: int) -> void:
	var session := _session as WoodenSession
	if session == null or _input_busy or _is_performing() or is_instance_valid(_formation) or not _confirmation.is_empty():
		return
	_input_busy = true
	var result := session.open_formation_from_pine(run_id, revision, _pine_formation_plan())
	_input_busy = false
	_set_status("" if result.ok else str(result.reason), not result.ok)
	_render()


func _build_action_column() -> Control:
	var column := super._build_action_column()
	var state := _snapshot()
	var session := _session as WoodenSession
	if wooden_winning_review and state.scene == "tingyu_corridor" and session != null \
			and not session.winning_review_receipt().is_empty():
		var list := column.find_child("ActionList", true, false)
		var review := _make_button("翻看松院首胜战报\n逐拍复盘 · 免费", "WoodenReviewFromCorridor",
			_open_wooden_winning_review.bind(str(state.run_id), int(state.revision), "WoodenReviewFromCorridor"),
			_is_performing() or not _confirmation.is_empty())
		review.alignment = HORIZONTAL_ALIGNMENT_LEFT
		review.focus_mode = Control.FOCUS_ALL
		review.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		review.custom_minimum_size.y = 72
		list.add_child(review)
		list.move_child(review, 0)
	if not formal_mobile_challenge or _current_wooden_plan().get("opening", {}).get("layout") != "mobile":
		return column
	var regular := column.find_child("ActionButton_" + WoodenSession.FORMATION_START, true, false) as Button
	if regular == null or regular.disabled:
		return column
	var entry := _make_button("与听岚闯冲阵\n可取用阵谱 · 收场 1 时辰", "WoodenFormalMobile",
		_open_formal_mobile.bind(str(state.run_id), int(state.revision)))
	entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
	entry.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	entry.custom_minimum_size.y = regular.custom_minimum_size.y
	entry.tooltip_text = "可调站位和已学招式。原阵与冲阵共用首次破阵的进度和奖励。"
	regular.get_parent().add_child(entry)
	regular.get_parent().move_child(entry, regular.get_index() + 1)
	return column


func _build_event_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_event_content(parent, state)
	if not wooden_mentor_archive or state.scene != "tingyu_corridor":
		return
	var session := _session as WoodenSession
	if session == null:
		return
	var event: Dictionary = state.get("event", {})
	var topic := str(event.get("node", ""))
	if event.get("id") != WoodenSession.DEBRIEF or topic not in ["blade", "team"]:
		return
	if session.winning_review_receipt(true).is_empty():
		return
	var advance := parent.find_child("DialogContinueButton", true, false) as Button
	if advance == null:
		return
	var text := "回看开阵 · 免费" if topic == "blade" else "回看接应 · 免费"
	var open := _make_button(text, "WoodenReviewFromMentor", _open_wooden_winning_review.bind(
		str(state.run_id), int(state.revision), "WoodenReviewFromMentor", topic))
	open.focus_mode = Control.FOCUS_ALL
	open.tooltip_text = "打开本局的实战阵图，返回后继续当前交谈。"
	var controls := advance.get_parent()
	controls.add_child(open)
	controls.move_child(open, advance.get_index() + 1)


func _open_wooden_winning_review(run_id: String, revision: int, button_id: String, topic := "") -> void:
	var state := _snapshot()
	var session := _session as WoodenSession
	if session == null or _input_busy or _is_performing() or is_instance_valid(_formation) or not _confirmation.is_empty() \
			or state.run_id != run_id or int(state.revision) != revision:
		return
	var receipt := session.winning_review_receipt(not topic.is_empty())
	var board := session.restore_winning_review(receipt)
	if board == null:
		_set_status("这份战报暂时无法还原逐拍记录。", true)
		return
	var view := WoodenWinningReview.new()
	view.name = "WoodenWinningReview"
	view.return_button_id = button_id
	_configure_wooden_view(view)
	_configure_formation_presentation(view)
	view.enable_battle_review = true
	view.courtyard_hour = _clock_position_text(receipt.before, false)
	view.windup_mobile_charge = board.rehearsal_layout == "mobile"
	view.setup(board)
	view.closed.connect(_close_formation)
	_formation = view
	_screen.hide()
	add_child(view)
	view.start_review(board.recorded_review, topic)


func _open_winning_pine_study(run_id: String, revision: int) -> void:
	var state := _snapshot()
	var session := _session as WoodenSession
	if session == null or _input_busy or _is_performing() or is_instance_valid(_formation) or not _confirmation.is_empty() \
			or state.run_id != run_id or int(state.revision) != revision:
		return
	var offer := session.winning_pine_study_offer()
	if offer.is_empty():
		return
	var original: WoodenSession.WoodenFormation = offer.original
	var borrowed: WoodenSession.WoodenFormation = offer.borrowed
	var previous := WoodenRehearsal.summarize_attempt(original, original.recorded_opening(), original.recorded_review, true)
	_show_wooden_rehearsal(borrowed, previous, &"WoodenEntryPreview", false, {}, {
		"run_id": run_id, "revision": revision, "plan": borrowed.opening_plan(),
		"hour": _clock_position_text(state.last_result.before, false),
	})


func _open_formal_mobile(run_id: String, revision: int) -> void:
	var state := _snapshot()
	var session := _session as WoodenSession
	if session == null or _input_busy or _is_performing() or is_instance_valid(_formation) or not _confirmation.is_empty() \
			or state.run_id != run_id or int(state.revision) != revision or state.phase != "ready" \
			or _current_wooden_plan().get("opening", {}).get("layout") != "mobile":
		return
	_input_busy = true
	var result := session.select_mobile_formation()
	_input_busy = false
	_set_status("" if result.ok else str(result.reason), not result.ok)
	_render()


func _render() -> void:
	var session := _session as WoodenSession
	var arena := session.duel_formation as WoodenSession.WoodenFormation if session != null else null
	if arena == null:
		super._render()
		return
	if is_instance_valid(_formation):
		return
	var view := WoodenView.new()
	_configure_wooden_view(view)
	match session.formation_entry_receipt:
		WoodenSession.DUEL_PASS:
			view.receipt_return_label = "返回切磋回报"
		WoodenSession.SWEEP_PRACTICE, WoodenSession.PINE_PRACTICE:
			view.receipt_return_label = "返回练剑回报"
	var from_duel_training := (wooden_duel_pine_followup and session.formation_entry_receipt == WoodenSession.PINE_PRACTICE
		and arena.rehearsal_layout == "standard")
	view.show_form_in_summary = from_duel_training
	var show_arrival := (wooden_courtyard_arrival and session.formation_entry_receipt != WoodenSession.SWEEP_PRACTICE
		and (session.formation_entry_receipt != WoodenSession.PINE_PRACTICE or from_duel_training))
	view.court_in_foreground = show_arrival
	if arena.rehearsal_layout == "mobile":
		view.preview_mobile_routes = preview_mobile_routes
		view.windup_mobile_charge = true
	view.wooden_plan = _current_wooden_plan()
	view.setup(arena)
	_open_formal_formation(view, "WoodenFormation", session, arena)
	if show_arrival:
		view.show_courtyard_arrival()


func _settle_formation(session: SparringSession, board: RefCounted, run_id: String, operation: String) -> void:
	var view := _formation as WoodenView
	if not is_instance_valid(view) or not view.can_return_to_receipt():
		super._settle_formation(session, board, run_id, operation)
		return
	var wooden := session as WoodenSession
	if wooden == null or _session != wooden or wooden.duel_formation != board:
		return
	var entry_id := "DuelWoodenEntry" if wooden.opened_formation_from_duel else "WoodenSweepRetry"
	if wooden.formation_entry_receipt == WoodenSession.PINE_PRACTICE:
		entry_id = "WoodenPineChallenge"
	var returned := wooden.return_to_formation_result(run_id, operation)
	if not returned.ok:
		view.show_settlement_error(str(returned.reason))
		return
	_close_formation()
	_set_status("")
	_render()
	var entry := ui_control(entry_id)
	if entry != null:
		entry.grab_focus()


func _configure_wooden_view(view: WoodenView) -> void:
	view.show_blade_trails = formation_blade_trails
	_configure_duel_view(view, "formation")
	view.solid_wooden_figures = solid_wooden_figures
	view.enable_entry_preview = preview_wooden_routes
	view.enable_deployment_drag = wooden_deployment_drag
	view.show_ground_actions = wooden_ground_actions
	view.show_push_landings = wooden_push_landings
	view.show_pine_gate_collapse = show_pine_gate_collapse
	view.enable_opening_target = wooden_opening_target
	view.enable_opening_trace = wooden_opening_trace
	view.compare_jiang_routes = wooden_compare_jiang_routes
	view.focus_exchange_nameplates = wooden_focus_nameplates
	view.enable_cover_order = wooden_formation_cover
	view.enable_dummy_reach = inspect_wooden_reach
	view.focus_battlefield = wooden_combat_focus
	view.paved_courtyard = wooden_paved_courtyard
	view.frame_live_courtyard = wooden_live_courtyard_camera
	view.battlefield_edge_hud = wooden_edge_hud
	view.simple_deployment = wooden_simple_deployment
	view.quiet_courtyard = wooden_quiet_courtyard
	view.courtyard_overview = wooden_courtyard_overview
	view.grounded_steps = wooden_grounded_steps
	view.thin_battle_frame = wooden_edge_hud
	view.show_charge_tile_feedback = wooden_charge_tile_feedback
	view.show_charge_trace = wooden_charge_trace
	view.show_charge_review_link = wooden_charge_review_link
	view.show_charge_from_result = wooden_charge_readability
	view.enable_charge_route_choice = wooden_charge_route_choice
	view.preview_charge_departure = wooden_charge_departure_preview
	view.clarify_staged_exchanges = clarify_wooden_exchanges
	view.animate_wheeled_charge = animate_wheeled_charge
	view.combine_deployment_previews = deployment_preview_picker
	view.courtyard_arrival = wooden_courtyard_arrival
	view.offer_arrival_roles = wooden_arrival_roles
	view.preview_arrival_roles = wooden_arrival_route_preview
	view.preview_drag_contact = wooden_drag_contact_preview
	view.show_contact_result = wooden_contact_result
	view.enable_south_block_review = wooden_south_block_review
	view.enable_pine_guard_review = wooden_pine_trial
	if wooden_courtyard_time and _view_mode == "game":
		view.courtyard_hour = _clock_position_text(_snapshot(), false)
	if wooden_courtyard_stage != null:
		view.stage_script = wooden_courtyard_stage
	elif wooden_courtyard_charge_contact:
		view.stage_script = preload("res://scripts/formation_skirmish/courtyard_charge_contact_stage.gd")
	elif wooden_courtyard_portrayal:
		view.stage_script = preload("res://scripts/formation_skirmish/courtyard_portrayal_stage.gd")
	elif wooden_charge_readability:
		view.stage_script = preload("res://scripts/formation_skirmish/courtyard_charge_stage.gd")
	elif wooden_terrain_inspection:
		view.stage_script = preload("res://scripts/formation_skirmish/courtyard_terrain_stage.gd")
	elif wooden_focus_ground:
		view.stage_script = preload("res://scripts/formation_skirmish/courtyard_ground_stage.gd")
	elif wooden_contact_readout:
		view.stage_script = preload("res://scripts/formation_skirmish/courtyard_contact_readout_stage.gd")
	elif wooden_south_terrace:
		view.stage_script = preload("res://scripts/formation_skirmish/south_terrace_courtyard_stage.gd")
	elif wooden_courtyard_exchange_readout:
		view.stage_script = preload("res://scripts/formation_skirmish/courtyard_exchange_stage.gd")
	elif wooden_courtyard_pine_shadows:
		view.stage_script = preload("res://scripts/formation_skirmish/pine_shadow_courtyard_stage.gd")
	elif wooden_linked_courtyard:
		view.stage_script = preload("res://scripts/formation_skirmish/linked_courtyard_stage.gd")
	elif wooden_courtyard_approach:
		view.stage_script = preload("res://scripts/formation_skirmish/courtyard_approach_stage.gd")
	elif use_veranda_courtyard:
		view.stage_script = preload("res://scripts/formation_skirmish/veranda_courtyard_stage.gd")
	elif use_training_courtyard:
		view.stage_script = preload("res://scripts/formation_skirmish/wooden_courtyard_stage.gd")


func _has_wooden_rehearsal() -> bool:
	return use_wooden_rehearsal and _wooden_rehearsal_pack().get("id") == CHAPTER_PACK


func _wooden_rehearsal_pack() -> Dictionary:
	return _featured_pack() if title_bridge_rehearsal and _view_mode == "library" else _current_pack()


func _formation_entry_label() -> String:
	return "木人演阵 · 免费" if _has_wooden_rehearsal() else super._formation_entry_label()


func _open_formation() -> void:
	if not _has_wooden_rehearsal():
		super._open_formation()
		return
	if is_instance_valid(_formation) or _input_busy or _is_performing() or not _confirmation.is_empty():
		return
	var arena := _make_wooden_rehearsal()
	if arena == null:
		_set_status("无法打开木人演阵。", true)
		return
	_show_wooden_rehearsal(arena)


func _diagram(example: Dictionary) -> Control:
	var section := super._diagram(example)
	if manual_hex_rehearsal and _has_wooden_rehearsal():
		var button := section.get_node_or_null("SwordTrialOpen") as Button
		if button != null:
			button.text = "到松院试这一式"
			button.tooltip_text = "用当前剑式在六角格布阵。试招免费，正篇使用已习剑法。"
	return section


func _enter_trial() -> void:
	if not manual_hex_rehearsal or not _has_wooden_rehearsal():
		super._enter_trial()
		return
	if is_instance_valid(_formation) or not is_instance_valid(_manual) or _input_busy or not _confirmation.is_empty():
		return
	var form_id := str(_techniques[_practice_id].id)
	var arena := _make_wooden_rehearsal("standard", form_id)
	if arena == null or not arena.choose_form(form_id):
		_set_status("无法打开松院试招。", true)
		return
	_manual_rehearsal_form = form_id
	_show_wooden_rehearsal(arena, {}, &"WoodenOpeningTrace")


func _close_formation() -> void:
	if _formation is WoodenWinningReview:
		var button_id: String = _formation.return_button_id
		super._close_formation()
		var entry := ui_control(button_id)
		if entry != null:
			entry.grab_focus()
		return
	if _formation is WoodenRehearsal and not _formation.winning_pine_study.is_empty():
		super._close_formation()
		var entry := ui_control("WoodenWinningPineStudy")
		if entry != null:
			entry.grab_focus()
		return
	var from_manual := not _manual_rehearsal_form.is_empty()
	var refresh_actions: bool = not from_manual and formal_mobile_challenge and _formation is WoodenRehearsal \
		and _snapshot().get("scene") == "back_mountain" and _snapshot().get("phase") == "ready"
	super._close_formation()
	if from_manual:
		_manual_rehearsal_form = ""
		if is_instance_valid(_manual):
			var button := _manual.find_child("SwordTrialOpen", true, false) as Button
			if button != null:
				button.grab_focus()
		return
	if refresh_actions:
		_render()
		var entry := ui_control("OpenFormationSkirmish")
		if entry != null:
			entry.grab_focus()
		_reveal_mobile_entry()


func _reveal_mobile_entry() -> void:
	await get_tree().process_frame
	var mobile := ui_control("WoodenFormalMobile")
	if mobile == null or not mobile.is_visible_in_tree():
		return
	var scroll := mobile.get_parent().get_parent() as ScrollContainer
	if scroll != null:
		scroll.ensure_control_visible(mobile)


func _make_wooden_rehearsal(layout := "standard", borrowed_form := "") -> WoodenSession.WoodenFormation:
	var source := WoodenSession.new()
	source.swordbook_training = _swordbook
	source.enable_formation_cover = wooden_formation_cover
	source.windup_mobile_charge = windup_mobile_charge
	return source.make_wooden_rehearsal(_wooden_rehearsal_pack(), layout, borrowed_form)


func _switch_wooden_layout(layout: String, view: WoodenRehearsal) -> void:
	if _formation != view or layout not in view.rehearsal_layouts:
		return
	var current := view.get_opening()
	if current == null or current.rehearsal_layout == layout:
		return
	var borrowed := _manual_rehearsal_form
	if borrowed.is_empty() and wooden_pine_trial and not current.form(WoodenView.PINE_FORM).is_empty():
		borrowed = WoodenView.PINE_FORM
	var next := _make_wooden_rehearsal(layout, borrowed)
	if next == null or not next.apply_opening_plan(current.opening_plan()):
		view.show_layout_error()
		return
	var preview := view.active_preview()
	if layout == "mobile" and preview.is_empty() and not preview_mobile_routes:
		preview = &"ForecastBeat_0"
	_show_wooden_rehearsal(next, view.previous_attempt, preview, true)


func _show_wooden_rehearsal(arena: WoodenSession.WoodenFormation, completed_attempt: Dictionary = {},
		preview: StringName = &"", focus_layout: bool = false, south_step: Dictionary = {}, winning_study: Dictionary = {}) -> void:
	var previous := _formation as WoodenRehearsal
	var inspected := "center_dummy"
	var compared := _manual_rehearsal_form if manual_opening_comparison else ""
	if previous != null:
		compared = previous.compared_form
		if focus_layout:
			inspected = previous.inspected_dummy
		remove_child(previous)
		previous.queue_free()
	var view := WoodenRehearsal.new()
	view.name = "WoodenRehearsal"
	view.winning_pine_study = winning_study
	view.compare_rehearsals = compare_wooden_rehearsals
	view.compare_review_beats = wooden_review_comparison
	if winning_study.is_empty():
		if staggered_wooden_rehearsal:
			view.rehearsal_layouts.append("staggered")
		if mobile_wooden_rehearsal:
			view.rehearsal_layouts.append("mobile")
	view.initial_preview = preview
	view.preview_mobile_routes = preview_mobile_routes
	view.windup_mobile_charge = windup_mobile_charge
	if preview_mobile_routes and arena.rehearsal_layout == "mobile" and preview.is_empty():
		view.initial_preview = &"WoodenEntryPreview"
	view.inspected_dummy = inspected
	view.focus_layout_choice = focus_layout
	view.previous_attempt = completed_attempt
	view.enable_south_redeployment = wooden_south_redeployment and winning_study.is_empty()
	if wooden_pine_trial and winning_study.is_empty():
		view.pine_trial_factory = _make_wooden_rehearsal
	view.initial_south_step = south_step
	view.from_sword_manual = not _manual_rehearsal_form.is_empty()
	if wooden_pine_trial and not view.from_sword_manual and not arena.form(WoodenView.PINE_FORM).is_empty():
		compared = WoodenView.PINE_FORM
	view.compared_form = compared
	var state := _snapshot()
	view.allow_remember_opening = remember_wooden_opening and not view.from_sword_manual and state.get("scene") == "back_mountain" \
		and state.get("phase") == "ready" and not str(state.get("run_id", "")).is_empty()
	view.allow_pine_lesson = wooden_pine_lesson and view.allow_remember_opening and _view_mode == "game" \
		and state.get("flags", {}).get("mountain_duel_won", false) and not state.get("flags", {}).get("formation_cleared", false) \
		and int(state.get("counts", {}).get(WoodenSession.PINE_PRACTICE, 0)) == 0
	view.remembered_plan = _current_wooden_plan()
	_configure_wooden_view(view)
	if not winning_study.is_empty():
		view.courtyard_hour = winning_study.hour
	var show_arrival := wooden_courtyard_arrival and previous == null and not view.from_sword_manual and winning_study.is_empty()
	view.court_in_foreground = show_arrival
	_configure_formation_presentation(view)
	view.setup(arena)
	view.closed.connect(_close_formation)
	view.replay_requested.connect(_replay_wooden_rehearsal)
	view.layout_requested.connect(_switch_wooden_layout.bind(view))
	view.opening_remembered.connect(_remember_wooden_plan.bind(view))
	view.pine_lesson_requested.connect(_open_pine_lesson.bind(view))
	_formation = view
	_screen.hide()
	add_child(view)
	if show_arrival:
		view.show_courtyard_arrival()


func _replay_wooden_rehearsal(arena: WoodenSession.WoodenFormation, attempt: Dictionary, south_step: Dictionary) -> void:
	var preview := &"" if south_step.is_empty() else &"WoodenEntryPreview"
	var current := _formation as WoodenRehearsal
	if current != null and not current.winning_pine_study.is_empty():
		_show_wooden_rehearsal(arena, current.previous_attempt, preview, false, {}, current.winning_pine_study)
		return
	_show_wooden_rehearsal(arena, attempt, preview, false, south_step)


func _current_wooden_plan() -> Dictionary:
	if remember_wooden_opening and _wooden_plan_run == str(_snapshot().get("run_id", "")):
		return _wooden_plan.duplicate(true)
	return {}


func _pine_formation_plan() -> Dictionary:
	var plan := _current_wooden_plan()
	return plan.get("opening", {}) if wooden_pine_lesson and plan.get("pine_verified", false) else {}


func _open_pine_lesson(plan: Dictionary, view: WoodenRehearsal) -> void:
	var state := _snapshot()
	if not view.winning_pine_study.is_empty():
		var study := view.winning_pine_study
		if _formation != view or not view.winning_pine_study_completed() or _input_busy or not _confirmation.is_empty() \
				or state.run_id != study.run_id or int(state.revision) != int(study.revision) or state.phase != "result" \
				or state.last_result.get("action_id") != WoodenSession.FORMATION_PASS:
			return
		_close_formation()
		_acknowledge_result()
		if _snapshot().phase == "ready":
			_open_manual_page(WoodenSession.PINE_PRACTICE)
		return
	if _formation != view or not view.allow_pine_lesson or _input_busy or not _confirmation.is_empty() \
			or state.get("phase") != "ready" or state.get("scene") != "back_mountain" \
			or not _session.sword_techniques().has(WoodenSession.PINE_PRACTICE):
		return
	_remember_wooden_plan(plan, view)
	_close_formation()
	_open_manual_page(WoodenSession.PINE_PRACTICE)


func _remember_wooden_plan(plan: Dictionary, view: WoodenRehearsal) -> void:
	if remember_wooden_opening and _formation == view and view.allow_remember_opening:
		_wooden_plan_run = str(_snapshot().get("run_id", ""))
		_wooden_plan = plan.duplicate(true)
