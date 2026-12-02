extends "res://scripts/formation_skirmish/wooden_formation_mode_view.gd"

const TrialSession := preload("res://scripts/formation_skirmish/trial_formation_session.gd")
const TrialView := preload("res://scripts/formation_skirmish/trial_formation_view.gd")
const TrialPractice := preload("res://scripts/formation_skirmish/trial_practice_view.gd")
const MorningTrial := preload("res://scripts/formation_skirmish/morning_trial_view.gd")
const TrialOrderRehearsal := preload("res://scripts/formation_skirmish/trial_order_rehearsal_view.gd")
const TrialArchive := preload("res://scripts/formation_skirmish/trial_archive_view.gd")
const TRIAL_EXCHANGE := "res://trunk/bamboo-trial-exchange.json"
const MORNING_TRIAL_ROUTE: Array[String] = ["go_to_mountain", TrialSession.START]

@export var trial_stage: Script = TrialView.TrialStage
@export var trial_arrival := false
@export var trial_opening_forecast := false
@export var trial_wooden_figures := false
@export var trial_combat_focus := false
@export var trial_basket_orders := false
@export var title_trial_practice := false
@export var trial_guard_detail := false
@export var trial_corridor_study := false
@export var trial_knot_cue := false
@export var trial_morning_preview := false
@export var trial_intent_cue := false
@export var trial_opening_guide := false
@export var trial_pine_comparison := false
@export var trial_knot_comparison := false
@export var trial_deployment_details := false
@export var trial_result_comparison := false
@export var trial_archive_review := false
@export var trial_morning_review := false

var _trial_comparison: TrialOrderRehearsal


func _build_choice_prompt(parent: VBoxContainer, event_view: Dictionary) -> void:
	super._build_choice_prompt(parent, event_view)
	var session := _session as TrialSession
	if trial_morning_preview and session != null and event_view.get("event_id") == TrialSession.EVENT:
		var state := _snapshot()
		var preview := _make_button("预看竹径首拍 · 免费", "MorningTrialPreview",
			_open_morning_trial.bind(str(state.run_id), int(state.revision)))
		preview.focus_mode = Control.FOCUS_ALL
		parent.add_child(preview)
	if session == null or event_view.get("event_id") != TrialSession.STUDY_EVENT:
		return
	var study := session.trial_study()
	if not study.is_empty():
		parent.add_child(_make_label("竹径战报 · 听岚%s · 药篓剩余 %d" % [
			_trial_order(study.opening.guard), study.hp], 15, TEAL, true, "TrialStudyReport"))


func _open_morning_trial(run_id: String, revision: int) -> void:
	var state := _snapshot()
	if not _morning_trial_intent(state, run_id, revision) or state.phase != "event" \
			or _session.event_view().get("event_id") != TrialSession.EVENT \
			or _session.event_view().get("type") != "choice":
		return
	_show_morning_trial(TrialSession.ROOTED, "near", "MorningRootSample")


func _show_morning_trial(lesson: String, stand: String, focus_id: String) -> void:
	var session := _session as TrialSession
	if session == null:
		return
	var board := session.make_morning_trial(lesson, stand)
	if board == null:
		return
	if _formation is MorningTrial:
		remove_child(_formation)
		_formation.queue_free()
	var view := MorningTrial.new()
	view.name = "MorningTrial"
	view.lesson = lesson
	view.stand = stand
	view.focus_id = focus_id
	_configure_trial_view(view)
	view.focus_battlefield = false
	view.compact_battle_ui = true
	view.enable_opening_forecast = false
	view.enable_deployment_drag = false
	view.combine_deployment_previews = false
	view.show_knot_forecast = false
	view.show_intent_forecast = false
	view.show_trial_opening = false
	view.use_deployment_details = false
	_configure_formation_presentation(view)
	view.enable_keyboard_deployment = false
	view.setup(board)
	view.sample_requested.connect(_show_morning_trial)
	view.closed.connect(_close_formation)
	_formation = view
	_screen.hide()
	add_child(view)


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	var session := _session as TrialSession
	if session != null and state.scene == "back_mountain" and not session.trial_review_receipt().is_empty():
		_add_wooden_result_entry(parent, "", "", "翻看竹径战报 · 免费", "TrialArchiveFromResult",
			_open_trial_archive.bind(str(state.run_id), int(state.revision), "TrialArchiveFromResult"))
		return
	if not trial_morning_preview or session == null or _route.total != 0:
		return
	var run_id := str(state.run_id)
	var revision := int(state.revision)
	var action := ""
	var label := ""
	var selected: Callable
	if state.scene == "tingyu_corridor" and state.last_result.get("action_id") in [TrialSession.ROOTED, TrialSession.STRIDE]:
		var itinerary := _planner.forecast_after_result(session, MORNING_TRIAL_ROUTE)
		if itinerary.is_empty():
			if not state.flags.get("mentor_lesson_heard", false):
				var note := _make_label("先听叶知闲指点，再去后山试剑。", 15, TEAL, true, "MorningTrialRequirement")
				parent.add_child(note)
				parent.move_child(note, parent.get_node("ResultContinueButton").get_index())
			return
		action = "MorningTrialTravel"
		label = "去后山验证晨课"
		selected = _travel_after_morning.bind(run_id, revision)
	elif not session.morning_trial_arrival().is_empty():
		var fee := int(_current_pack().actions[TrialSession.START].duration)
		action = "MorningTrialStart"
		label = "按示例布阵 · %d%s" % [fee, _clock_unit()]
		selected = _start_morning_trial.bind(run_id, revision)
	else:
		return
	var finish := parent.get_node("ResultContinueButton") as Button
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	var button := _make_button(label, action, selected, not _confirmation.is_empty())
	button.focus_mode = Control.FOCUS_ALL
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(button)
	finish.reparent(row, false)


func _morning_trial_intent(state: Dictionary, run_id: String, revision: int) -> bool:
	return (not _input_busy and not _is_performing() and not is_instance_valid(_formation)
		and not is_instance_valid(_manual) and _confirmation.is_empty()
		and state.get("run_id") == run_id and state.get("revision") == revision)


func _travel_after_morning(run_id: String, revision: int) -> void:
	var state := _snapshot()
	if not _morning_trial_intent(state, run_id, revision) or _route.total != 0 \
			or state.last_result.get("action_id") not in [TrialSession.ROOTED, TrialSession.STRIDE]:
		return
	var journey := _planner.forecast_after_result(_session as TrialSession, MORNING_TRIAL_ROUTE)
	if not journey.is_empty() and _session.acknowledge_result().ok:
		_run_planned_step(journey.rows[0])


func _start_morning_trial(run_id: String, revision: int) -> void:
	if not _morning_trial_intent(_snapshot(), run_id, revision) or _route.total != 0:
		return
	var result := (_session as TrialSession).trial_from_morning_arrival(run_id, revision)
	_set_status("" if result.ok else str(result.reason), not result.ok)
	_render()


func _build_phase_panel() -> PanelContainer:
	var panel := super._build_phase_panel()
	var session := _session as TrialSession
	if session == null:
		return panel
	var state := _snapshot()
	if state.scene == "tingyu_corridor" and not session.trial_review_receipt().is_empty():
		var entry := _make_button("翻看竹径战报 · 免费", "TrialArchiveFromCorridor",
			_open_trial_archive.bind(str(state.run_id), int(state.revision), "TrialArchiveFromCorridor"), not _confirmation.is_empty())
		entry.focus_mode = Control.FOCUS_ALL
		entry.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		panel.get_node("PhaseContent").add_child(entry)
	var board := session.make_study_trial()
	if board == null:
		return panel
	var study := session.trial_study()
	var orders := board.compare_guard_orders()
	var opposite: PackedInt32Array = orders[int(board.basket_guard)].durability
	var body := panel.get_node("PhaseContent") as VBoxContainer
	var note := _make_label("药篓 · 本局%s %d/%d · 同阵换%s预计 %d/%d" % [
		_trial_order(study.opening.guard), study.hp, board.basket.max_hp,
		_trial_order(board.basket_guard), opposite[-1], board.basket.max_hp], 15, TEAL, true, "TrialStudyComparison")
	body.add_child(note)
	var action := _make_button("同阵复演 · 免费", "OpenTrialStudy",
		_open_trial_study.bind(str(state.run_id), int(state.revision)), not _confirmation.is_empty())
	action.focus_mode = Control.FOCUS_ALL
	var finish := body.get_node_or_null("ResultContinueButton") as Button
	if finish == null:
		body.add_child(action)
		return panel
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	body.add_child(controls)
	action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	finish.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(action)
	finish.reparent(controls, false)
	return panel


func _trial_order(guard: bool) -> String:
	return "守篓" if guard else "迎敌"


func _open_trial_study(run_id: String, revision: int) -> void:
	var session := _session as TrialSession
	var state := _snapshot()
	if session == null or is_instance_valid(_formation) or _input_busy or _is_performing() \
			or not _confirmation.is_empty() or state.get("run_id") != run_id or state.get("revision") != revision:
		return
	_present_trial_practice(session.make_study_trial(), "study")


func _open_trial_archive(run_id: String, revision: int, button_id: String) -> void:
	var session := _session as TrialSession
	if session == null or not _morning_trial_intent(_snapshot(), run_id, revision):
		return
	var board := session.restore_trial_review(session.trial_review_receipt())
	if board == null:
		_set_status("这份竹径战报暂时无法还原逐拍记录。", true)
		return
	var view := TrialArchive.new()
	view.name = "TrialArchive"
	view.return_button_id = button_id
	_configure_trial_view(view)
	_configure_formation_presentation(view)
	view.enable_battle_review = true
	view.setup(board)
	view.closed.connect(_close_formation)
	_formation = view
	_screen.hide()
	add_child(view)
	view.start_review(board.recorded_review)


func _build_chapter_actions(pack: Dictionary) -> PanelContainer:
	var panel := super._build_chapter_actions(pack)
	if not title_trial_practice or pack.get("id") != CHAPTER_PACK:
		return panel
	var wooden := panel.find_child("OpenFormationSkirmish", true, false) as Button
	var row := wooden.get_parent() as HBoxContainer
	var controls := row.get_parent() if row != null else wooden.get_parent()
	var members: Array = row.get_children() if row != null else [wooden]
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	controls.add_child(grid)
	controls.move_child(grid, row.get_index() if row != null else wooden.get_index())
	for button: Button in members:
		button.reparent(grid, false)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if row != null:
		controls.remove_child(row)
		row.queue_free()
	var entry := _make_button("竹径守篓 · 免费", "OpenTrialPractice", _open_title_trial, not _confirmation.is_empty())
	entry.focus_mode = Control.FOCUS_ALL
	entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(entry)
	return panel


func _open_title_trial() -> void:
	if (_view_mode != "library" or _show_all_chapters or is_instance_valid(_formation)
			or _input_busy or _is_performing() or not _confirmation.is_empty()):
		return
	_show_trial_practice("upper", {})


func _show_trial_practice(preset: String, plan: Dictionary) -> void:
	var source := TrialSession.new()
	source.swordbook_training = _swordbook
	_present_trial_practice(source.make_trial_practice(_featured_pack(), preset, plan), preset)


func _present_trial_practice(board: TrialSession.TrialFormation, preset: String) -> void:
	var previous := _formation as TrialPractice
	if board == null:
		if previous == null:
			_set_status("无法打开竹径守篓。", true)
		else:
			previous.show_settlement_error("无法重摆竹径。")
		return
	if previous != null:
		remove_child(previous)
		previous.queue_free()
	var view := TrialPractice.new()
	view.name = "TrialPractice"
	view.preset = preset
	_configure_trial_view(view)
	if previous == null and not view.is_corridor_study():
		_configure_trial_arrival(view, board)
	_configure_formation_presentation(view)
	view.setup(board)
	view.closed.connect(_close_formation)
	view.trial_practice_requested.connect(_restart_trial_practice.bind(view))
	_formation = view
	_screen.hide()
	add_child(view)


func _restart_trial_practice(preset: String, plan: Dictionary, view: TrialPractice) -> void:
	if _formation != view:
		return
	if preset == "study":
		_present_trial_practice((_session as TrialSession).make_study_trial(plan), preset)
	elif preset == "return_study":
		var next := (_session as TrialSession).study_after_trial_return(plan)
		_present_trial_practice(next.get("alternate"), preset)
	else:
		_show_trial_practice(preset, plan)


func _close_formation() -> void:
	var practice := _formation as TrialPractice
	var launcher := ""
	if practice != null:
		launcher = "OpenTrialStudy" if practice.is_corridor_study() else "OpenTrialPractice"
	elif _formation is MorningTrial:
		launcher = "MorningTrialPreview"
	elif _formation is TrialArchive:
		launcher = _formation.return_button_id
	super._close_formation()
	if not launcher.is_empty():
		var entry := ui_control(launcher)
		if entry != null:
			entry.grab_focus()


func _input(event: InputEvent) -> void:
	if is_instance_valid(_trial_comparison) and event is InputEventKey and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		return
	super._input(event)


func _create_session(pack: Dictionary) -> RefCounted:
	if pack.get("id") != CHAPTER_PACK:
		return super._create_session(pack)
	var session := TrialSession.new()
	_configure_wooden_session(session)
	session.enable_trial_study = trial_corridor_study
	session.archive_trial_review = trial_archive_review
	session.report_trial_knot = trial_knot_cue
	session.enable_practice_preparation = first_trial_preparation
	return session


func _set_status(message: String, is_error: bool = false) -> void:
	if trial_pine_comparison and not is_error:
		var receipt: Dictionary = _snapshot().get("last_result", {})
		if receipt.has("trial_study") and message == receipt.get("message", ""):
			message = message.get_slice("\n", 0)
	super._set_status(message, is_error)


func _render() -> void:
	var session := _session as TrialSession
	var board := session.duel_formation as TrialSession.TrialFormation if session != null else null
	if board == null:
		super._render()
		return
	if is_instance_valid(_formation):
		return
	var view := TrialView.new()
	_configure_trial_view(view)
	if session.preparing_practice_trial:
		var state := _snapshot()
		var fee := int(_current_pack().actions[TrialSession.CLOSE].duration)
		var timing := _first_trial_arrivals(state, fee)
		view.practice_start_label = "开始守篓 · %d%s" % [fee, _clock_unit()]
		if not timing.is_empty():
			view.practice_timing = "现在下山 %s    ｜    试剑后下山 %s" % [timing.now, timing.after]
		view.practice_trial_started.connect(session.commit_practice_trial.bind(str(state.run_id), session.battle_operation))
	board.enable_basket_orders = trial_basket_orders
	_configure_trial_arrival(view, board)
	view.setup(board)
	_open_formal_formation(view, "TrialFormation", session, board)


func _settle_formation(session: SparringSession, board: RefCounted, run_id: String, operation: String) -> void:
	var view := _formation as TrialView
	if not is_instance_valid(view) or not view.can_return_to_practice_receipt():
		super._settle_formation(session, board, run_id, operation)
		return
	var trial := session as TrialSession
	if trial == null or _session != trial or trial.duel_formation != board:
		return
	var returned := trial.return_to_practice_receipt(run_id, operation)
	if not returned.ok:
		view.show_settlement_error(str(returned.reason))
		return
	_close_formation()
	_set_status("")
	_render()
	var entry := ui_control("FirstPracticeTrial")
	if entry != null:
		entry.grab_focus()


func _configure_trial_view(view: TrialView) -> void:
	view.show_morning_review = trial_morning_review
	view.stage_script = trial_stage
	view.enable_opening_forecast = trial_opening_forecast
	view.show_guard_detail = trial_guard_detail
	view.show_knot_forecast = trial_knot_cue
	view.show_knot_comparison = trial_knot_comparison
	view.use_deployment_details = trial_deployment_details
	view.show_intent_forecast = trial_intent_cue
	view.show_trial_opening = trial_opening_guide
	view.show_pine_comparison = trial_pine_comparison
	view.staged_exchanges = staged_guard_battles
	view.use_tinglan_model = staged_guard_battles and use_tinglan_duel_model
	view.solid_wooden_figures = trial_wooden_figures
	view.focus_battlefield = trial_combat_focus
	view.focus_exchange_nameplates = escort_focus_nameplates
	view.solid_basket = solid_escort_basket
	view.compact_battle_ui = trial_combat_focus
	view.enable_deployment_drag = trial_combat_focus
	view.combine_deployment_previews = trial_combat_focus and deployment_preview_picker
	if trial_result_comparison and not view is TrialOrderRehearsal and not view is MorningTrial and not view is TrialArchive:
		view.show_trial_result_comparison = true
		view.trial_rehearsal_requested.connect(_open_trial_rehearsal.bind(view))


func _configure_trial_arrival(view: TrialView, board: TrialSession.TrialFormation) -> void:
	if not trial_arrival or not board.enable_basket_orders:
		return
	view.court_dialogue = _read_formation_lines(TRIAL_EXCHANGE)
	view.court_speaker = str(view.court_dialogue.get("speaker", ""))
	view.court_in_foreground = true


func _open_trial_rehearsal(board: TrialSession.TrialFormation, original: Dictionary, source: TrialView) -> void:
	if _formation != source or is_instance_valid(_trial_comparison):
		return
	var rehearsal := TrialOrderRehearsal.new()
	rehearsal.name = "TrialOrderComparison"
	_configure_trial_view(rehearsal)
	_configure_formation_presentation(rehearsal)
	rehearsal.original = original
	rehearsal.setup(board)
	rehearsal.closed.connect(_return_from_trial_rehearsal.bind(rehearsal, source))
	rehearsal.original_basket_review_requested.connect(_review_original_trial.bind(rehearsal, source))
	_trial_comparison = rehearsal
	source.hide()
	source.process_mode = Node.PROCESS_MODE_DISABLED
	_formation = rehearsal
	add_child(rehearsal)


func _return_from_trial_rehearsal(rehearsal: TrialOrderRehearsal, source: TrialView) -> void:
	if _formation != rehearsal:
		return
	_trial_comparison = null
	remove_child(rehearsal)
	rehearsal.queue_free()
	_restore_original_trial(source)


func _restore_original_trial(source: TrialView) -> void:
	_formation = source
	source.process_mode = Node.PROCESS_MODE_INHERIT
	source.resume_trial_rehearsal_source(_battle_audio_enabled)


func _review_original_trial(moment: Vector2i, rehearsal: TrialOrderRehearsal, source: TrialView) -> void:
	if _formation != rehearsal:
		return
	rehearsal.hide()
	rehearsal.process_mode = Node.PROCESS_MODE_DISABLED
	_restore_original_trial(source)
	source.trial_result_review_closed.connect(_resume_trial_comparison.bind(rehearsal, source), CONNECT_ONE_SHOT)
	source.open_trial_result_review(moment)


func _resume_trial_comparison(rehearsal: TrialOrderRehearsal, source: TrialView) -> void:
	source.hide()
	source.process_mode = Node.PROCESS_MODE_DISABLED
	_formation = rehearsal
	rehearsal.process_mode = Node.PROCESS_MODE_INHERIT
	rehearsal.resume_comparison(_battle_audio_enabled)
