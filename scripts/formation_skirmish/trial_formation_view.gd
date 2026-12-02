extends "res://scripts/formation_skirmish/duel_formation_view.gd"

const RockPreviewStage := preload("res://scripts/formation_skirmish/bamboo_rock_preview_stage.gd")

signal practice_trial_started
signal trial_rehearsal_requested(board: TrialRules, original: Dictionary)
signal trial_result_review_closed

const TrialStage := preload("res://scripts/formation_skirmish/trial_formation_stage.gd")
const TrialArrivalStage := preload("res://scripts/formation_skirmish/bamboo_trial_arrival_stage.gd")
const TrialRules := preload("res://scripts/formation_skirmish/trial_formation_rules.gd")
const BASKET_ORDERS := ["迎敌", "守篓"]

var solid_wooden_figures := false
var solid_basket := false
var show_guard_detail := false
var show_knot_forecast := false
var show_intent_forecast := false
var show_trial_opening := false
var show_pine_comparison := false
var show_knot_comparison := false
var use_deployment_details := false
var show_trial_result_comparison := false
var show_morning_review := false
var practice_start_label := ""
var practice_timing := ""
var _practice_arrivals: Label
var _guard_buttons: Array[Button] = []
var _guard_difference: Label
var _guard_detail: Button
var _guard_detail_row: Dictionary = {}
var _guard_detail_hp := Vector2i.ZERO
var _knot_button: Button
var _knot_preview: Dictionary = {}
var _knot_comparison: Label
var _knot_review: Button
var _knot_review_location := Stage.NO_CELL
var _returning_from_knot_review := false
var _intent_button: Button
var _ordinary_intent: Button
var _intent_preview: Dictionary = {}
var _first_strike_button: Button
var _first_strike: Dictionary = {}
var _pine_comparison: HBoxContainer
var _pine_options: Array[Button] = []
var _pine_review: Button
var _pine_review_location := Stage.NO_CELL
var _returning_from_pine_review := false
var _trial_details: PanelContainer
var _trial_details_toggle: Button
var _arrival_buttons: Array[Button] = []
var _arrival_forecasts: Array[Dictionary] = []
var _arrival_hover := -1
var _trial_result_actions: HBoxContainer
var _basket_review: Button
var _basket_moment := Stage.NO_CELL
var _trial_rehearsal_button: Button
var _trial_review_focus: Button
var _morning_review: Dictionary
var _morning_result_button: Button
var _morning_review_detail: Label


func _init() -> void:
	stage_script = TrialStage


func _ready() -> void:
	if show_trial_opening:
		_preview_beat = -1
	super._ready()
	if not practice_timing.is_empty():
		_practice_arrivals = _label(practice_timing, 17, JADE)
		_practice_arrivals.name = "TrialPracticeArrivals"
		_battle_footer.add_child(_practice_arrivals)
		_battle_footer.move_child(_practice_arrivals, _hint.get_index())
	_add_preview_picker(_beat_buttons, "守篓 %d 拍，或击退两具木人" % _duel.beat_limit)
	if show_trial_opening:
		var first_form: Button = _form_buttons[Duel.BASIC]
		_first_strike_button = _button("看首击", "TrialFirstStrike", _toggle_first_strike)
		_first_strike_button.toggle_mode = true
		first_form.get_parent().add_child(_first_strike_button)
		_refresh_first_strike()
	if (_duel as TrialRules).enable_basket_orders:
		_add_guard_comparison()
	if show_pine_comparison and not _duel.form(TrialRules.PINE_FORM).is_empty():
		_add_pine_comparison()
	if show_knot_forecast and (_duel as TrialRules).knows_knot():
		var controls := HBoxContainer.new()
		_add_battle_controls(controls)
		_knot_button = _button("", "TrialKnotPreview", _toggle_knot_preview)
		_knot_button.toggle_mode = true
		_knot_button.tooltip_text = "查看砚秋在当前布阵中何时能靠近受损药篓并紧结。"
		controls.add_child(_knot_button)
		if show_knot_comparison:
			_knot_comparison = _label("", 17, JADE)
			_knot_comparison.name = "TrialKnotComparison"
			_knot_comparison.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			controls.add_child(_knot_comparison)
			if _review_button != null:
				_knot_review = _button("", "TrialKnotReview", _open_knot_review)
				var header := _review_button.get_parent()
				header.add_child(_knot_review)
				header.move_child(_knot_review, _review_button.get_index())
				_knot_review.hide()
		_refresh_knot_preview()
	if show_intent_forecast and (_duel as TrialRules).knows_read_intent():
		var controls := HBoxContainer.new()
		controls.add_theme_constant_override("separation", 8)
		_add_battle_controls(controls)
		_intent_button = _button("", "TrialIntentPreview", _toggle_intent_preview)
		_intent_button.toggle_mode = true
		controls.add_child(_intent_button)
		_ordinary_intent = _button("对照无识势", "TrialIntentOrdinary", _show_intent_preview)
		_ordinary_intent.toggle_mode = true
		_ordinary_intent.hide()
		controls.add_child(_ordinary_intent)
		_refresh_intent_preview()
	if use_deployment_details:
		_add_trial_details()
	if show_trial_result_comparison and _review_button != null:
		_add_trial_result_actions()
	if _court_line != null and _field is TrialArrivalStage:
		_show_trial_arrival()


func _show_trial_arrival() -> void:
	var board := _duel as TrialRules
	_arrival_forecasts = board.compare_guard_orders(true)
	if _arrival_forecasts.size() != BASKET_ORDERS.size():
		_court_line.hide()
		return
	for index in BASKET_ORDERS.size():
		var label := "你先迎敌" if index == 0 else "你守药篓"
		var action := _button(label, "TrialArrivalOrder_%d" % index, _finish_trial_arrival.bind(index))
		action.custom_minimum_size.x = 138.0
		action.add_theme_stylebox_override("normal", _paper(Color("#345f50"), JADE, 1))
		_court_line.add_action(action)
		_arrival_buttons.append(action)
		action.mouse_entered.connect(_hover_arrival_order.bind(index))
		action.mouse_exited.connect(_hover_arrival_order.bind(-1))
		action.focus_entered.connect(_hover_arrival_order.bind(-1))
		action.focus_exited.connect(_refresh_arrival_preview, CONNECT_DEFERRED)
	_set_trial_arrival(true)
	_arrival_buttons[int(board.basket_guard)].grab_focus()
	_refresh_arrival_preview()


func _hover_arrival_order(index: int) -> void:
	_arrival_hover = index
	_refresh_arrival_preview()


func _refresh_arrival_preview() -> void:
	if _arrival_buttons.is_empty():
		return
	var index := _arrival_hover
	if index < 0:
		index = _arrival_buttons.find_custom(func(button: Button) -> bool: return button.has_focus())
	if index < 0:
		index = int((_duel as TrialRules).basket_guard)
	(_field as TrialArrivalStage).preview_trial_arrival(index == 1, _arrival_forecasts[index].beats[0].events)


func _set_trial_arrival(active: bool) -> void:
	_battle_footer.visible = not active
	if _preview_picker != null:
		_preview_picker.visible = not active
		_deployment_goal.visible = not active
	for button: Button in _beat_buttons:
		button.visible = not active and _preview_picker == null
	(_field as TrialArrivalStage).show_trial_arrival(active)
	if active:
		_status.text = "竹径照面"


func _finish_trial_arrival(index: int) -> void:
	if _arrival_buttons.is_empty() or not (_duel as TrialRules).set_basket_guard(index == 1):
		return
	for button: Button in _arrival_buttons:
		button.hide()
		button.queue_free()
	_arrival_buttons.clear()
	_arrival_forecasts.clear()
	_set_trial_arrival(false)
	_set_hint(_deployment_hint(_selected))
	_refresh_preview()
	_cards[_selected].grab_focus()


func _add_trial_details() -> void:
	var preview_choices := HBoxContainer.new()
	preview_choices.add_theme_constant_override("separation", 8)
	for control: Control in [_first_strike_button, _guard_detail, _guard_difference]:
		if control != null:
			control.reparent(preview_choices, false)
	var rows: Array[Control] = []
	if preview_choices.get_child_count() > 0:
		rows.append(preview_choices)
	else:
		preview_choices.free()
	if _pine_comparison != null:
		rows.append(_pine_comparison)
	for preview: Button in [_knot_button, _intent_button]:
		if preview != null:
			rows.append(preview.get_parent() as Control)
	if rows.is_empty():
		return

	_trial_details = PanelContainer.new()
	_trial_details.name = "TrialDeploymentDetails"
	_trial_details.add_theme_stylebox_override("panel", _paper(Color("#29372d"), Color("#58634c"), 1))
	_battle_footer.add_child(_trial_details)
	_battle_footer.move_child(_trial_details, _hint.get_index())
	var detail_flow := HFlowContainer.new()
	detail_flow.add_theme_constant_override("h_separation", 14)
	detail_flow.add_theme_constant_override("v_separation", 6)
	_trial_details.add_child(detail_flow)
	for row: Control in rows:
		if row.get_parent() == null:
			detail_flow.add_child(row)
		else:
			row.reparent(detail_flow, false)
	_trial_details_toggle = _button("布阵详情", "TrialDetailsToggle", _toggle_trial_details)
	_trial_details_toggle.toggle_mode = true
	_trial_details_toggle.custom_minimum_size.x = 120.0
	_trial_details_toggle.tooltip_text = "查看首击、听岚命令的差别和已学招式的试算。"
	var lineup := _start.get_parent()
	lineup.add_child(_trial_details_toggle)
	lineup.move_child(_trial_details_toggle, _start.get_index())
	_refresh_trial_details()


func _toggle_trial_details() -> void:
	cancel_deployment_drag()
	if not _trial_details_toggle.button_pressed:
		_close_first_strike()
		_close_intent_preview()
		_close_guard_detail()
		_close_knot_preview()
	_refresh_trial_details()


func _refresh_trial_details() -> void:
	if _trial_details_toggle == null:
		return
	var deploying := not _running and _duel.tick == 0 and _duel.outcome.is_empty()
	var expanded := deploying and _trial_details_toggle.button_pressed
	_trial_details_toggle.visible = deploying
	_trial_details_toggle.text = "收起详情" if expanded else "布阵详情"
	_trial_details.visible = expanded


func _add_guard_comparison() -> void:
	var row := HBoxContainer.new()
	row.name = "TrialGuardComparison"
	row.add_theme_constant_override("separation", 8)
	_add_battle_controls(row)
	row.add_child(_label("听岚命令", 17, JADE))
	for index in BASKET_ORDERS.size():
		var option := _button("", "TrialGuardOrder_%d" % index, _choose_guard_order.bind(index == 1))
		option.toggle_mode = true
		_guard_buttons.append(option)
		row.add_child(option)
	_guard_difference = _label("", 17, PAPER)
	_guard_difference.name = "TrialGuardDifference"
	_guard_difference.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(_guard_difference)
	if show_guard_detail:
		_guard_detail = _button("", "TrialGuardDetail", _toggle_guard_detail)
		_guard_detail.toggle_mode = true
		_guard_detail.tooltip_text = "看两条命令下药篓耐久第一次不同的交手。"
		row.add_child(_guard_detail)
	_refresh_guard_comparison()


func _choose_guard_order(guard: bool) -> void:
	if not _running and (_duel as TrialRules).set_basket_guard(guard):
		_set_hint(_deployment_hint(_selected))
		_refresh_preview()


func _add_pine_comparison() -> void:
	_pine_comparison = HBoxContainer.new()
	_pine_comparison.name = "TrialPineComparison"
	_pine_comparison.add_theme_constant_override("separation", 8)
	_add_battle_controls(_pine_comparison)
	_pine_comparison.add_child(_label("预计收场", 17, JADE))
	for form_id: String in [TrialRules.BASIC, TrialRules.PINE_FORM]:
		var option := _button("", "TrialComparePine_" + form_id, _select_form.bind(form_id))
		option.toggle_mode = true
		option.tooltip_text = "在同一站位与听岚命令下试算。点此选用该起手。"
		_pine_comparison.add_child(option)
		_pine_options.append(option)
	if _review_button != null:
		_pine_review = _button("", "TrialPineGuardReview", _open_pine_review)
		var header := _review_button.get_parent()
		header.add_child(_pine_review)
		header.move_child(_pine_review, _review_button.get_index())
		_pine_review.hide()
	_refresh_pine_comparison()


func _refresh_pine_comparison() -> void:
	if _pine_comparison == null:
		return
	var trial := _duel as TrialRules
	var outcomes := trial.compare_pine_openings()
	_pine_comparison.visible = not outcomes.is_empty()
	for index in outcomes.size():
		var score := outcomes[index]
		var button := _pine_options[index]
		button.text = "%s · 砚秋 %d · 药篓 %d/%d" % [trial.form(score.form).label, score.jiang_hp,
			score.basket_hp, trial.basket.max_hp]
		if score.form == TrialRules.PINE_FORM:
			button.text += " · 挡 %d 点" % score.guarded if score.guarded > 0 else " · 守势未挡伤"
		button.set_pressed_no_signal(trial.chosen == score.form)


func _show_result() -> void:
	super._show_result()
	_offer_knot_review()
	if _morning_result_button != null and not _review_rows.is_empty():
		_morning_review = (_duel as TrialRules).first_morning_comparison(_review_rows[0])
		_morning_result_button.visible = not _morning_review.is_empty()
		if _morning_result_button.visible:
			_morning_result_button.text = "回看" + str(_morning_review.lesson)
	_show_trial_result_actions()
	if _pine_review == null:
		return
	var guard: Dictionary = (_duel as TrialRules).first_pine_guard
	for index in _review_rows.size():
		var row := _review_rows[index]
		if row.beat == guard.get("beat", -1):
			var event: int = row.events.find(guard.event)
			if event >= 0:
				_pine_review_location = Vector2i(index, event)
				_pine_review.text = "第 %d 拍 · 看松风挡伤" % row.beat
				_pine_review.show()
			return


func _open_pine_review() -> void:
	if _pine_review_location != Stage.NO_CELL:
		_returning_from_pine_review = true
		_open_review()
		_select_review_event(_pine_review_location.x, _pine_review_location.y)


func _close_review() -> void:
	super._close_review()
	if _returning_from_knot_review:
		_returning_from_knot_review = false
		_knot_review.grab_focus()
	if _returning_from_pine_review:
		_returning_from_pine_review = false
		_pine_review.grab_focus()
	if is_instance_valid(_trial_review_focus):
		_trial_review_focus.grab_focus()
		_trial_review_focus = null
	trial_result_review_closed.emit()


func _set_reviewing(reviewing: bool) -> void:
	super._set_reviewing(reviewing)
	if _knot_review != null:
		_knot_review.visible = not reviewing and _knot_review_location != Stage.NO_CELL
	if _pine_review != null:
		_pine_review.visible = not reviewing and _pine_review_location != Stage.NO_CELL


func _add_trial_result_actions() -> void:
	_trial_result_actions = HBoxContainer.new()
	_trial_result_actions.add_theme_constant_override("separation", 8)
	_battle_footer.add_child(_trial_result_actions)
	_battle_footer.move_child(_trial_result_actions, _hint.get_index())
	_basket_review = _button("", "TrialBasketReview", _open_basket_review)
	_trial_result_actions.add_child(_basket_review)
	_trial_rehearsal_button = _button("", "TrialOrderRehearsal", _request_trial_rehearsal)
	_trial_rehearsal_button.tooltip_text = "沿用本局站位和起手，只换听岚分工。演练后回到这场收场。"
	_trial_result_actions.add_child(_trial_rehearsal_button)
	if show_morning_review:
		_morning_result_button = _button("", "TrialMorningResultReview", _open_morning_result_review)
		_trial_result_actions.add_child(_morning_result_button)
	_trial_result_actions.hide()


func _show_trial_result_actions() -> void:
	if _trial_result_actions == null or _review_rows.is_empty():
		return
	var trial := _duel as TrialRules
	var cargo := trial.units.find(trial.basket)
	_basket_moment = Stage.NO_CELL
	for beat in _review_rows.size():
		var frames := Review.frames(_review_rows[beat])
		for index in frames.size():
			var event: Dictionary = frames[index].action
			if event.target != cargo or event.type != "hit" or event.damage <= 0:
				continue
			var lost: bool = event.damage == frames[index].units[cargo].hp
			if _basket_moment == Stage.NO_CELL or lost:
				_basket_moment = Vector2i(beat, index)
				_basket_review.text = "第 %d 拍 · 看%s" % [_review_rows[beat].beat, "失守" if lost else "药篓受损"]
				_basket_review.tooltip_text = frames[index].title
	_basket_review.visible = _basket_moment != Stage.NO_CELL
	_trial_rehearsal_button.visible = trial.enable_basket_orders
	_trial_rehearsal_button.text = "换%s · 免费演练" % BASKET_ORDERS[int(not trial.basket_guard)]
	_trial_result_actions.visible = _basket_review.visible or _trial_rehearsal_button.visible \
		or (_morning_result_button != null and _morning_result_button.visible)


func _open_morning_result_review() -> void:
	if not _morning_review.is_empty():
		open_trial_result_review(Vector2i(0, _morning_review.index), _morning_result_button)


func _build_review() -> void:
	super._build_review()
	if not show_morning_review or _review_rows.is_empty():
		return
	_morning_review = (_duel as TrialRules).first_morning_comparison(_review_rows[0])
	if _morning_review.is_empty():
		return
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_review_footer.add_child(row)
	_review_footer.move_child(row, _review_actions.get_index())
	var jump := _button("第 1 拍 · 看" + str(_morning_review.lesson), "TrialMorningReviewMoment", func() -> void:
		_select_review_event(0, _morning_review.index))
	row.add_child(jump)
	var line: String
	if _morning_review.has("blocked"):
		line = "定桩挡 %d · 首拍后气血 %d · 同阵未用定桩 %d" % [
			_morning_review.blocked, _morning_review.actual_hp, _morning_review.ordinary_hp]
	else:
		line = "活步移 %d 格 · 同阵未用活步移 %d 格" % [_morning_review.actual_steps, _morning_review.ordinary_steps]
	_morning_review_detail = _label(line, 18, PAPER)
	_morning_review_detail.name = "TrialMorningContrast"
	row.add_child(_morning_review_detail)


func _refresh_review_replay_button() -> void:
	super._refresh_review_replay_button()
	if _morning_review_detail == null:
		return
	var selected := _review_actions.get_selected_items()
	_morning_review_detail.visible = _review_beat_index == 0 and selected.has(int(_morning_review.index))


func _open_basket_review() -> void:
	open_trial_result_review(_basket_moment, _basket_review)


func open_trial_result_review(moment: Vector2i, launcher: Button = null) -> void:
	if moment.x < 0 or moment.x >= _review_rows.size() or _running:
		return
	_trial_review_focus = launcher
	_open_review()
	if moment.y >= 0:
		_select_review_event(moment.x, moment.y)
		return
	_select_review_beat(moment.x)
	_review_actions.deselect_all()
	_field.show_review({"units": _review_rows[moment.x].after, "action": {}})
	_refresh_review_replay_button()


func _request_trial_rehearsal() -> void:
	if _running or _review_rows.is_empty():
		return
	var trial := _duel as TrialRules
	var alternate := trial.alternate_basket_order(_deploy_cells) as TrialRules
	if alternate != null:
		trial_rehearsal_requested.emit(alternate, {"guard": trial.basket_guard, "rows": _review_rows})


func resume_trial_rehearsal_source(audio_enabled: bool) -> void:
	show()
	battle_audio_enabled = audio_enabled
	if _audio_toggle != null:
		_field.set_battle_audio_enabled(audio_enabled)
		_refresh_audio_toggle()
	if _trial_rehearsal_button != null:
		_trial_rehearsal_button.grab_focus()


func _refresh_preview() -> void:
	super._refresh_preview()
	_refresh_guard_comparison()
	_refresh_pine_comparison()
	_refresh_knot_preview()
	_refresh_intent_preview()
	_refresh_first_strike()


func _show_preview() -> void:
	super._show_preview()
	if _field is RockPreviewStage:
		(_field as RockPreviewStage).refresh_rock_preview(_preview_beat < 0)
	if _field is TrialArrivalStage and _court_line != null and _arrival_buttons.is_empty():
		_court_line.hide()
	if show_trial_opening:
		var approach: Array[Dictionary] = []
		if _preview_beat < 0:
			approach = _preview_rows
		(_field as TrialStage).show_basket_approach(approach)


func _board_click(cell: Vector2i) -> void:
	if _field is RockPreviewStage and (_field as RockPreviewStage).select_rock(cell):
		_preview_beat = -1
		_show_preview()
		return
	super._board_click(cell)


func _refresh_first_strike() -> void:
	if _first_strike_button == null or _running:
		return
	_first_strike = (_duel as TrialRules).forecast_first_strike()
	var name := str(_duel.form(_duel.chosen).label)
	if _first_strike.is_empty():
		_close_first_strike()
		_first_strike_button.disabled = true
		_first_strike_button.text = "本阵未出此式"
		_first_strike_button.tooltip_text = "当前布阵下，砚秋直到收场都未使出%s。" % name
	else:
		_first_strike_button.disabled = false
		_first_strike_button.text = "看首击 · 第%d拍" % _first_strike.beat
		_first_strike_button.tooltip_text = "查看%s的第一次实际命中与落脚。" % name
		if _first_strike_button.button_pressed:
			_show_first_strike()


func _toggle_first_strike() -> void:
	if _first_strike_button.button_pressed:
		_close_guard_detail()
		_close_knot_preview()
		_close_intent_preview()
		_show_first_strike()
	else:
		_restore_trial_deployment()
		_refresh_first_strike()


func _show_first_strike() -> void:
	var frame := Review.frames(_first_strike)[_first_strike.hit]
	var name := str(_duel.form(_duel.chosen).label)
	_inspect_trial_frame(frame, "第 %d 拍 · %s" % [_first_strike.beat, name])
	_set_hint("%s · 药篓收场 %d/%d" % [frame.title, _first_strike.hp, (_duel as TrialRules).basket.max_hp])
	_first_strike_button.text = "返回布阵"


func _close_first_strike() -> void:
	if _first_strike_button != null and _first_strike_button.button_pressed:
		_first_strike_button.set_pressed_no_signal(false)
		_restore_trial_deployment()
		if not _first_strike.is_empty():
			_first_strike_button.text = "看首击 · 第%d拍" % _first_strike.beat


func _refresh_intent_preview() -> void:
	if _intent_button == null or _running:
		return
	_intent_preview = (_duel as TrialRules).forecast_read_intent()
	_intent_button.disabled = _intent_preview.is_empty()
	if _intent_preview.is_empty():
		_close_intent_preview()
		_intent_button.text = "识势 · 本阵未触发"
		_intent_button.tooltip_text = "砚秋须在三格内看见将移向药篓的木人。"
	else:
		_intent_button.text = "看识势 · 第 %d 拍" % _intent_preview.beat
		_intent_button.tooltip_text = "按当前布阵查看本次识势与同阵对照。"
		if _intent_button.button_pressed:
			_show_intent_preview()


func _toggle_intent_preview() -> void:
	if _intent_button.button_pressed:
		_close_first_strike()
		_close_guard_detail()
		_close_knot_preview()
		_show_intent_preview()
	else:
		_ordinary_intent.set_pressed_no_signal(false)
		_ordinary_intent.hide()
		_restore_trial_deployment()
		_refresh_intent_preview()


func _show_intent_preview() -> void:
	var learned := Review.frames(_intent_preview.learned)
	var mark := learned[learned.find_custom(func(row: Dictionary) -> bool: return row.action.type == TrialRules.READ_INTENT)]
	var frame := mark
	var caption := "第 %d 拍 · 识势停步" % _intent_preview.beat
	if _ordinary_intent.button_pressed:
		var target: int = mark.action.target
		var frames := Review.frames(_intent_preview.ordinary)
		var index := frames.find_custom(func(row: Dictionary) -> bool: return row.action.index == target)
		frame = frames[index] if index >= 0 else {"units": _intent_preview.ordinary.before, "action": {}}
		caption = "第 %d 拍 · 无识势对照" % _intent_preview.beat
	_inspect_trial_frame(frame, caption)
	var detail := str(frame.get("title", "木人本拍停在原地"))
	var maximum: int = (_duel as TrialRules).basket.max_hp
	_set_hint("%s · 药篓收场 有识势 %d/%d，无识势 %d/%d" % [
		detail, _intent_preview.learned_hp, maximum, _intent_preview.ordinary_hp, maximum])
	_intent_button.text = "返回布阵"
	_ordinary_intent.show()


func _close_intent_preview() -> void:
	if _intent_button != null and _intent_button.button_pressed:
		_intent_button.set_pressed_no_signal(false)
		_ordinary_intent.set_pressed_no_signal(false)
		_ordinary_intent.hide()
		_restore_trial_deployment()
		if not _intent_preview.is_empty():
			_intent_button.text = "看识势 · 第 %d 拍" % _intent_preview.beat


func _refresh_knot_preview() -> void:
	if _knot_button == null or _running:
		return
	var trial := _duel as TrialRules
	var forecast := trial.forecast_knot(_knot_comparison != null)
	if _knot_comparison != null and not forecast.is_empty():
		var maximum: int = trial.basket.max_hp
		_knot_comparison.text = "同阵收场 · 已学 %d/%d · 未学 %d/%d" % [forecast.hp, maximum,
			forecast.ordinary_hp, maximum]
	_knot_preview = forecast.get("repair", {})
	if _knot_preview.is_empty():
		_close_knot_preview()
		_knot_button.text = "紧结 · 本阵未触发"
		_knot_button.tooltip_text = "药篓受损时，砚秋要活着站在相邻格才会紧结。"
		_knot_button.disabled = true
		return
	_knot_button.disabled = false
	var event: Dictionary = _knot_preview.events.filter(func(cue: Dictionary) -> bool: return cue.type == "repair").front()
	_knot_button.text = "看紧结 · 第 %d 拍 +%d" % [_knot_preview.beat, event.amount]
	_knot_button.tooltip_text = "当前布阵预计收场 %d/%d。点按查看砚秋收紧药篓的落脚格。" % [forecast.hp, trial.basket.max_hp]
	if _knot_button.button_pressed:
		_show_knot_preview()


func _offer_knot_review() -> void:
	if _knot_review == null:
		return
	for index in _review_rows.size():
		var row := _review_rows[index]
		var event: int = row.events.find_custom(func(action: Dictionary) -> bool:
			return action.type == "repair" and action.index == 0)
		if event >= 0:
			_knot_review_location = Vector2i(index, event)
			_knot_review.text = "第 %d 拍 · 看紧结" % row.beat
			_knot_review.show()
			return


func _open_knot_review() -> void:
	_returning_from_knot_review = true
	_open_review()
	_select_review_event(_knot_review_location.x, _knot_review_location.y)


func _toggle_knot_preview() -> void:
	if _knot_button.button_pressed:
		_close_first_strike()
		_close_intent_preview()
		_close_guard_detail()
		_refresh_guard_comparison()
		_show_knot_preview()
	else:
		_restore_trial_deployment()
		_refresh_knot_preview()


func _show_knot_preview() -> void:
	var frames := Review.frames(_knot_preview)
	var frame := frames[frames.find_custom(func(entry: Dictionary) -> bool: return entry.action.type == "repair")]
	var before: int = frame.units[frame.action.target].hp
	_inspect_trial_frame(frame, "第 %d 拍 · 药篓 %d→%d" % [_knot_preview.beat, before, before + frame.action.amount])
	_knot_button.text = "返回布阵"


func _close_knot_preview() -> void:
	if _knot_button != null and _knot_button.button_pressed:
		_knot_button.set_pressed_no_signal(false)
		_restore_trial_deployment()


func _refresh_guard_comparison() -> void:
	if _guard_buttons.is_empty() or _running:
		return
	var trial := _duel as TrialRules
	var orders := trial.compare_guard_orders(_guard_detail != null)
	for index in orders.size():
		var order := orders[index]
		var durability: PackedInt32Array = order.durability
		var outcome := "守住" if order.won else ("失守" if durability[-1] == 0 else "败退")
		var option := _guard_buttons[index]
		option.text = "%s · %s %d/%d" % [BASKET_ORDERS[index], outcome, durability[-1], trial.basket.max_hp]
		option.tooltip_text = ("留在篓旁，在出手范围内截势。" if index == 1 else "向最近的木人接敌。") \
			+ "\n听岚收场气血 %d。" % order.health
		option.set_pressed_no_signal(trial.basket_guard == (index == 1))
	if orders.is_empty():
		return
	var beat := _first_order_difference(orders)
	if beat == 0:
		_guard_difference.text = "听岚余血 %d / %d" % [orders[0].health, orders[1].health]
	else:
		_guard_difference.text = "第 %d 拍药篓 %d / %d" % [beat, orders[0].durability[beat], orders[1].durability[beat]]
	if _guard_detail == null:
		return
	_guard_difference.visible = beat == 0
	_guard_detail.visible = beat > 0
	if beat == 0:
		_close_guard_detail()
		_guard_detail_row.clear()
		return
	var chosen: Dictionary = orders[int(trial.basket_guard)]
	_guard_detail_row = chosen.beats[beat - 1]
	_guard_detail_hp = Vector2i(chosen.durability[beat - 1], chosen.durability[beat])
	_guard_detail.text = "看第 %d 拍 · %d / %d" % [beat, orders[0].durability[beat], orders[1].durability[beat]]
	if _guard_detail.button_pressed:
		_show_guard_detail()


func _first_order_difference(orders: Array[Dictionary]) -> int:
	var meet: PackedInt32Array = orders[0].durability
	var guard: PackedInt32Array = orders[1].durability
	for beat in range(1, mini(meet.size(), guard.size())):
		if meet[beat] != guard[beat]:
			return beat
	return 0


func _toggle_guard_detail() -> void:
	if _guard_detail.button_pressed:
		_close_first_strike()
		_close_intent_preview()
		_close_knot_preview()
		_refresh_knot_preview()
		_show_guard_detail()
	else:
		_restore_trial_deployment()
		_refresh_guard_comparison()


func _show_guard_detail() -> void:
	var trial := _duel as TrialRules
	var cargo := trial.units.find(trial.basket)
	var frames := Review.frames(_guard_detail_row)
	var focus := frames.find_custom(func(frame: Dictionary) -> bool:
		return frame.action.target == cargo and frame.action.type in ["hit", "repair"])
	if focus < 0:
		focus = frames.find_custom(func(frame: Dictionary) -> bool:
			return frame.action.get("interrupted", false) and frame.units[frame.action.target].get("cargo_target", -1) == cargo)
	if focus < 0:
		focus = frames.find_custom(func(frame: Dictionary) -> bool: return frame.action.index == TrialRules.TINGLAN)
	var frame: Dictionary = frames[focus] if focus >= 0 else {"units": _guard_detail_row.before, "action": {}}
	_inspect_trial_frame(frame, "第 %d 拍 · 药篓 %d→%d" % [_guard_detail_row.beat, _guard_detail_hp.x, _guard_detail_hp.y])
	_guard_detail.text = "返回布阵"


func _inspect_trial_frame(frame: Dictionary, caption: String) -> void:
	_field.present(_battle, false, -1)
	_field.show_review(frame)
	_refresh_lineup()
	_status.text = caption
	_set_hint(str(frame.get("title", "本拍未击中药篓。")))
	if _preview_picker != null:
		_preview_picker.disabled = true


func _close_guard_detail() -> void:
	if _guard_detail != null and _guard_detail.button_pressed:
		_guard_detail.set_pressed_no_signal(false)
		_restore_trial_deployment()


func _restore_trial_deployment() -> void:
	_field.show_review({})
	_field.present(_battle, true, _selected)
	_refresh_lineup()
	if _preview_picker != null:
		_preview_picker.disabled = false
	_set_hint(_deployment_hint(_selected))
	_show_preview()


func _select_unit(index: int) -> void:
	_close_first_strike()
	_close_intent_preview()
	var was_viewing := _guard_detail != null and _guard_detail.button_pressed
	_close_guard_detail()
	var was_knot := _knot_button != null and _knot_button.button_pressed
	_close_knot_preview()
	super._select_unit(index)
	if was_viewing:
		_refresh_guard_comparison()
	if was_knot:
		_refresh_knot_preview()


func _advance_or_reset() -> void:
	if not _arrival_buttons.is_empty():
		return
	var preparing := can_return_to_practice_receipt()
	_close_first_strike()
	_close_intent_preview()
	_close_guard_detail()
	_close_knot_preview()
	super._advance_or_reset()
	_refresh_trial_details()
	if preparing and _running:
		practice_trial_started.emit()
		_leave.text = _leave_label()
		if _practice_arrivals != null:
			_practice_arrivals.hide()


func _new_field() -> Stage:
	var field := super._new_field() as TrialStage
	if show_pine_comparison and not _duel.form(TrialRules.PINE_FORM).is_empty():
		field.show_jiang_guard = true
	field.solid_wooden_figures = solid_wooden_figures
	field.show_basket_contact = focus_battlefield
	field.solid_basket = solid_basket and staged_exchanges
	field.drag_visible_fighter_first = enable_deployment_drag
	return field


func _live_vitals_indices() -> Array[int]:
	var trial := _duel as TrialRules
	return [trial.units.find(trial.basket), 0, 1]


func _live_vitals_icon(index: int) -> Texture2D:
	if _duel.units[index].get("cargo", false):
		return (_field as TrialStage).basket_token
	return super._live_vitals_icon(index)


func _start_label() -> String:
	return practice_start_label if not practice_start_label.is_empty() else "开始守篓"


func _leave_label() -> String:
	return "返回练剑回报" if can_return_to_practice_receipt() else super._leave_label()


func can_return_to_practice_receipt() -> bool:
	return not practice_start_label.is_empty() and not _running and _duel.tick == 0 and _duel.outcome.is_empty()


func _battle_status() -> String:
	var trial := _duel as TrialRules
	if battlefield_edge_hud and _running:
		return "守篓 · %d/%d 拍" % [trial.tick, trial.beat_limit]
	var durability := _field.display_health(trial.units.find(trial.basket))
	return "药篓 %d/%d    第 %d/%d 拍" % [durability, trial.basket.max_hp, trial.tick, trial.beat_limit]


func _deployment_hint(index: int) -> String:
	var lesson := _opening_description(_duel.form(_duel.chosen))
	if enable_deployment_drag:
		return "%s已选 · 拖动弟子或点青格落位。\n%s" % [_duel.units[index].short_name, lesson]
	return "%s已选 · 点青格落位。守住药篓 %d 拍，或击退两具木人。\n%s" % [_duel.units[index].short_name, _duel.beat_limit, lesson]


func _opening_description(skill: Dictionary) -> String:
	if skill.effect == "sweep":
		return str(skill.description)
	return super._opening_description(skill)


func _running_hint() -> String:
	if (_duel as TrialRules).basket_guard:
		return "听岚先回到篓旁，可就近截势。\n" + super._running_hint()
	return "撞阵木人直取药篓，听岚可近身截势。\n" + super._running_hint()


func _form_report() -> String:
	var trial := _duel as TrialRules
	var notes := PackedStringArray([super._form_report()])
	if trial.intercepted_charge:
		notes.append("听岚拦下一次冲撞。")
	if not trial.cover_used_by.is_empty():
		notes.append("同门挡下一部分药篓伤害。")
	var report := "".join(notes)
	return report if trial.support_notes.is_empty() else report + "\n" + "".join(trial.support_notes)
