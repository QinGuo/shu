extends "res://scripts/formation_skirmish/wooden_formation_view.gd"

signal replay_requested(board: Wooden, completed_attempt: Dictionary, south_step: Dictionary)
signal layout_requested(layout: String)
signal opening_remembered(plan: Dictionary)
signal pine_lesson_requested(plan: Dictionary)

var compare_rehearsals := false
var compare_review_beats := false
const LAYOUT_CHOICES := {
	"standard": ["原阵", "三具木人集中在中路一带。"],
	"staggered": ["错落阵", "北阵靠后，南阵靠前。中阵位置照旧。"],
	"mobile": ["冲阵", "冲阵木人每拍至多移一步，贴邻后便出手。"],
}
var rehearsal_layouts := PackedStringArray(["standard"])
var initial_preview: StringName
var focus_layout_choice := false
var allow_remember_opening := false
var from_sword_manual := false
var compared_form := ""
var remembered_plan: Dictionary
var previous_attempt: Dictionary
var enable_south_redeployment := false
var initial_south_step: Dictionary
var pine_trial_factory: Callable
var allow_pine_lesson := false
var winning_pine_study: Dictionary
var _starting_formation: Wooden
var _completed_attempt: Dictionary
var _previous_note: Label
var _layout_choices: HBoxContainer
var _remember_button: Button
var _form_outcomes: HBoxContainer
var _basic_outcome: Button
var _selected_outcome: Button
var _review_attempt_buttons: Array[Button] = []
var _charge_jump: Button
var _reviewing_previous := false
var _south_step: Dictionary
var _south_draft: HBoxContainer
var _pine_trial: Wooden
var _replay_before_drop: Button


func _ready() -> void:
	super._ready()
	if _contact_result_row != null and compare_rehearsals and winning_pine_study.is_empty():
		_replay_before_drop = _button("照原阵实打", "WoodenReplayBeforeDrop", _play_before_drop)
		_replay_before_drop.tooltip_text = "按试落前的站位、分工和剑式布阵，再开打一场。"
		_contact_result_row.add_child(_replay_before_drop)
	if rehearsal_layouts.size() > 1:
		_build_layout_choices()
	if allow_remember_opening:
		_build_remember_button()
	if not initial_preview.is_empty():
		var preview := find_child(str(initial_preview), true, false) as Button
		if preview != null:
			preview.set_pressed_no_signal(true)
			preview.pressed.emit()
	if compare_rehearsals and not previous_attempt.is_empty():
		_previous_note = _label("", 17, JADE)
		_previous_note.name = "PreviousWoodenAttempt"
		_battle_footer.add_child(_previous_note)
		_battle_footer.move_child(_previous_note, _hint.get_index())
		_update_previous_note()
	if not compared_form.is_empty():
		_build_form_outcomes()
	if not initial_south_step.is_empty():
		_build_south_draft()
		_select_unit(initial_south_step.index)
		_refresh_south_draft()


func _build_form_outcomes() -> void:
	_form_outcomes = HBoxContainer.new()
	_form_outcomes.name = "WoodenFormOutcomes"
	_form_outcomes.add_theme_constant_override("separation", 8)
	var borrowed_pine := compared_form == PINE_FORM and pine_trial_factory.is_valid() and not from_sword_manual
	_form_outcomes.add_child(_label("借招预演" if borrowed_pine else "收场预演", 17, JADE))
	_basic_outcome = _button("", "WoodenCompareBasic", _select_form.bind(Wooden.BASIC))
	_selected_outcome = _button("", "WoodenCompareForm", _select_compared_form)
	for button: Button in [_basic_outcome, _selected_outcome]:
		button.toggle_mode = true
		_form_outcomes.add_child(button)
	_battle_footer.add_child(_form_outcomes)
	_battle_footer.move_child(_form_outcomes, _hint.get_index())
	_refresh_form_outcomes()


func _select_compared_form() -> void:
	_select_form(compared_form)


func _refresh_form_outcomes() -> void:
	var board := get_opening()
	if _form_outcomes == null or board == null:
		return
	if board.chosen != Wooden.BASIC:
		compared_form = board.chosen
	var results := board.preview_form_outcomes(compared_form)
	_form_outcomes.visible = not results.is_empty()
	if results.is_empty():
		return
	var buttons: Array[Button] = [_basic_outcome, _selected_outcome]
	for index in results.size():
		var result := results[index]
		var button := buttons[index]
		button.text = "%s · %s · 木人余 %d" % [board.form(result.form).label, _score_line(result), result.remaining]
		if pine_trial_factory.is_valid() and compared_form == PINE_FORM and not from_sword_manual:
			button.text += " · 砚秋 %d 听岚 %d" % result.hp
		button.tooltip_text = "首击未中木人" if result.first_hit.is_empty() else _opening_hit_line(result.first_hit)
		button.set_pressed_no_signal(board.chosen == result.form)


func _new_field() -> Stage:
	var field := super._new_field() as WoodenStage
	field.show_opening_sweep_area = rehearsal_layouts.size() > 1
	return field


func _build_remember_button() -> void:
	_remember_button = _button("记下阵谱", "WoodenRememberPlan", _remember_opening)
	_remember_button.tooltip_text = "本次游玩可在正篇木人阵取用。记录布阵和起手，正篇只能使用已学招式。"
	var header := _status.get_parent()
	header.add_child(_remember_button)
	var index := _entry_preview.get_index() if _entry_preview != null else _status.get_index()
	header.move_child(_remember_button, index)
	_refresh_remember_button()


func _remember_opening() -> void:
	var board := get_opening() if _duel.outcome.is_empty() else _starting_formation
	if _running or board == null:
		return
	remembered_plan = {"opening": board.opening_plan(), "form_label": str(board.form(board.chosen).label)}
	opening_remembered.emit(remembered_plan)
	_refresh_remember_button()


func _refresh_remember_button() -> void:
	if _remember_button == null:
		return
	_remember_button.visible = not _running
	if _running:
		return
	var board := get_opening() if _duel.outcome.is_empty() else _starting_formation
	var recorded: bool = board != null and board.opening_plan() == remembered_plan.get("opening", {})
	_remember_button.disabled = board == null or recorded
	_remember_button.text = "阵谱已记" if recorded else "记下阵谱"


func _build_layout_choices() -> void:
	var board := _duel as Wooden
	_layout_choices = HBoxContainer.new()
	_layout_choices.add_theme_constant_override("separation", 8)
	_layout_choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var header := _title_label.get_parent()
	if rehearsal_layouts.size() > 2 and allow_remember_opening:
		header.add_theme_constant_override("separation", 8)
	header.add_child(_layout_choices)
	header.move_child(_layout_choices, _title_label.get_index() + 1)
	_title_label.size_flags_horizontal = Control.SIZE_FILL
	var group := ButtonGroup.new()
	for layout: String in rehearsal_layouts:
		var button := _button(LAYOUT_CHOICES[layout][0], "WoodenLayout" + layout.capitalize(),
			func() -> void: layout_requested.emit(layout))
		button.toggle_mode = true
		button.button_group = group
		button.set_pressed_no_signal(layout == board.rehearsal_layout)
		button.tooltip_text = LAYOUT_CHOICES[layout][1]
		if layout == "mobile" and windup_mobile_charge:
			button.tooltip_text = "冲阵木人贴邻时先锁定一格，下一拍冲向该格。"
		_layout_choices.add_child(button)
		if focus_layout_choice and button.button_pressed:
			button.grab_focus.call_deferred()


func get_opening() -> Wooden:
	return _duel as Wooden if not _running and _duel.tick == 0 else null


func active_preview() -> StringName:
	if _reach_button != null and _reach_button.button_pressed:
		return _reach_button.name
	if _trace_button != null and _trace_button.button_pressed:
		return _trace_button.name
	if _entry_preview != null and _entry_preview.button_pressed:
		return _entry_preview.name
	return _beat_buttons[_preview_beat].name if _preview_beat >= 0 else &""


func show_layout_error() -> void:
	var board := _duel as Wooden
	var active := _layout_choices.get_child(rehearsal_layouts.find(board.rehearsal_layout)) as Button
	active.button_pressed = true
	_set_hint("阵形资料无法读取。可继续演练当前阵形。")


func _title() -> String:
	if not winning_pine_study.is_empty():
		return "同阵试松风"
	return "剑谱试招" if from_sword_manual else "木人演阵"


func _start_label() -> String:
	return "开始演阵"


func _leave_label() -> String:
	if not winning_pine_study.is_empty():
		return "返回首胜回报"
	return "回到剑谱" if from_sword_manual else "离开演阵"


func _advance_or_reset() -> void:
	if not _running and _duel.outcome.is_empty():
		_starting_formation = _duel._copy_opening() as Wooden
		if _layout_choices != null:
			_layout_choices.hide()
			_title_label.text = _title() + " · " + LAYOUT_CHOICES[_starting_formation.rehearsal_layout][0]
			_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if _previous_note != null:
			_previous_note.hide()
		if _form_outcomes != null:
			_form_outcomes.hide()
		if _south_draft != null:
			_south_draft.hide()
			(_field as WoodenStage).show_south_step({})
	super._advance_or_reset()
	_refresh_remember_button()


func _show_result() -> void:
	super._show_result()
	if _replay_before_drop != null:
		_replay_before_drop.visible = _before_drop != null
		if _before_drop == null and _starting_formation.opening_plan() == previous_attempt.get("comparison_plan", {}):
			_before_drop_note.text = "试落后实战 · " + str(previous_attempt.drop_contact)
			_before_drop_note.show()
			_contact_result_button.text = "原阵 · %s · 回看首伤" % _actual_contact_summary()
			_no_contact_note.text = "原阵 · 本局无人失血"
	_start.text = "再摆一局"
	_leave.text = _leave_label()
	if compare_rehearsals:
		_completed_attempt = _attempt_result(_duel as Wooden)
		if not previous_attempt.is_empty():
			_show_comparison()
			if _can_compare_review():
				_review_button.text = "对照复盘"
	if enable_south_redeployment and _duel.outcome != "胜" and _south_review_event != Stage.NO_CELL:
		var incident: Dictionary = _review_rows[_south_review_event.x].events[_south_review_event.y]
		_south_step = _starting_formation.propose_south_step(incident.index, _south_review_event.x + 1)
		if not _south_step.is_empty():
			_show_south_step_option()
	_offer_pine_trial(_duel as Wooden)
	_offer_pine_lesson(_duel as Wooden)
	_refresh_remember_button()


func _play_before_drop() -> void:
	if _before_drop != null and not _completed_attempt.is_empty():
		var comparison := _completed_attempt.merged({
			"comparison_plan": _before_drop.opening_plan(), "drop_contact": _actual_contact_summary(),
		})
		replay_requested.emit(_before_drop, comparison, {})


func _after_result() -> void:
	replay_requested.emit(_starting_formation, _completed_attempt, {})


func _show_south_step_option() -> void:
	_add_rehearsal_option(_button("试摆%s" % _south_step.name, "WoodenTrySouthStep", _try_south_step), _south_forecast(_south_step))


func _add_rehearsal_option(action: Button, forecast: String) -> void:
	var options := HBoxContainer.new()
	options.add_theme_constant_override("separation", 12)
	_battle_footer.add_child(options)
	_battle_footer.move_child(options, _hint.get_index())
	options.add_child(action)
	options.add_child(_label(forecast, 18, JADE))


func _offer_pine_trial(board: Wooden) -> void:
	if not pine_trial_factory.is_valid() or board.outcome != "胜" or board.chosen == PINE_FORM \
			or board._remaining(0) != 1 or board.south_crossing_beats.is_empty():
		return
	var trial := pine_trial_factory.call(board.rehearsal_layout, PINE_FORM) as Wooden
	if trial == null or not trial.apply_opening_plan(_starting_formation.opening_plan()) or not trial.choose_form(PINE_FORM):
		return
	var forecast: Dictionary = trial.preview_form_outcomes(PINE_FORM)[1]
	if forecast.outcome != "胜" or forecast.hp[0] <= 0 or forecast.hp[1] <= 0:
		return
	_pine_trial = trial
	var action := _button("同阵试松风剑 · 免费", "WoodenTryPineForm", _try_pine_form)
	action.tooltip_text = "沿用原局布阵。演练可借用松风剑，正篇需要先练过这式。"
	_add_rehearsal_option(action, "预计第 %d 拍破阵 · 两人留阵 · 砚秋 %d 听岚 %d" % [forecast.beats, forecast.hp[0], forecast.hp[1]])


func _try_pine_form() -> void:
	replay_requested.emit(_pine_trial, _completed_attempt, {})


func _offer_pine_lesson(board: Wooden) -> void:
	if not winning_pine_study.is_empty():
		if winning_pine_study_completed():
			var action := _button("收下首胜回报，翻松风剑", "WoodenWinningPineLesson", func() -> void: pine_lesson_requested.emit({}))
			_add_rehearsal_option(action, "本局守势挡 %d 点 · 两人留阵" % board.guard_absorbed)
		return
	if not allow_pine_lesson or board.rehearsal_layout != "mobile" or board.outcome != "胜" \
			or board._remaining(0) != 2 or _pine_guard_event == Stage.NO_CELL:
		return
	var plan := {"opening": _starting_formation.opening_plan(), "form_label": str(board.form(PINE_FORM).label),
		"pine_verified": true}
	var action := _button("记阵谱，翻松风剑", "WoodenPineLesson", func() -> void: pine_lesson_requested.emit(plan))
	_add_rehearsal_option(action, "翻阅免费 · 阵谱本次游玩可用")


func winning_pine_study_completed() -> bool:
	return not winning_pine_study.is_empty() and not _running and _starting_formation != null \
		and _starting_formation.opening_plan() == winning_pine_study.plan and _duel.outcome == "胜" \
		and _duel._remaining(0) == 2 and _pine_guard_event != Stage.NO_CELL


func _south_forecast(step: Dictionary) -> String:
	return "预计第 %d 拍进南路 · 第 %d 拍破阵    收场气血  砚秋 %d  听岚 %d" % [
		step.crossed, step.beat, step.hp[0], step.hp[1]]


func _try_south_step() -> void:
	var board: Wooden = _starting_formation._copy_opening()
	if not board.deploy(_south_step.index, _south_step.to):
		return
	var step := _south_step.merged({"setup": board.opening_plan()})
	replay_requested.emit(board, _completed_attempt, step)


func _build_south_draft() -> void:
	_south_draft = HBoxContainer.new()
	_south_draft.add_theme_constant_override("separation", 12)
	_battle_footer.add_child(_south_draft)
	_battle_footer.move_child(_south_draft, _hint.get_index())
	_south_draft.add_child(_button("还原原落点", "WoodenUndoSouthStep", _undo_south_step))
	_south_draft.add_child(_label(_south_forecast(initial_south_step), 18, JADE))


func _undo_south_step() -> void:
	var board := get_opening()
	if not _south_draft.visible or board == null or not board.deploy(initial_south_step.index, initial_south_step.from):
		return
	_select_unit(initial_south_step.index)
	_refresh_preview()
	_cards[_selected].grab_focus()


func _refresh_south_draft() -> void:
	if _south_draft == null:
		return
	var board := get_opening()
	var active: bool = board != null and board.opening_plan() == initial_south_step.setup
	_south_draft.visible = active
	(_field as WoodenStage).show_south_step(initial_south_step if active else {})


func _refresh_preview() -> void:
	super._refresh_preview()
	_refresh_remember_button()
	if _previous_note != null and not _running and _duel.tick == 0:
		_update_previous_note()
	_refresh_form_outcomes()
	_refresh_south_draft()


func _set_reviewing(reviewing: bool) -> void:
	super._set_reviewing(reviewing)
	if _remember_button != null:
		_remember_button.visible = not reviewing


func _can_compare_review() -> bool:
	# The actor models and names belong to the current formation layout.
	return compare_review_beats and not previous_attempt.get("review_rows", []).is_empty() \
		and previous_attempt.setup.layout == _duel.rehearsal_layout


func _review_beat_count() -> int:
	return maxi(super._review_beat_count(), previous_attempt.review_rows.size()) if _can_compare_review() else super._review_beat_count()


func _review_source() -> Array[Dictionary]:
	return previous_attempt.review_rows if _reviewing_previous else super._review_source()


func _open_review() -> void:
	_reviewing_previous = false
	super._open_review()
	_refresh_review_attempt()


func _build_review() -> void:
	super._build_review()
	if not _can_compare_review():
		return
	var attempts := HBoxContainer.new()
	attempts.add_theme_constant_override("separation", 7)
	_review_footer.add_child(attempts)
	_review_footer.move_child(attempts, 0)
	for index in 2:
		var attempt := previous_attempt if index == 0 else _completed_attempt
		var charge: Dictionary = attempt.charge
		var label := _attempt_title(index == 0)
		var summary := _score_line(attempt) if charge.is_empty() else str(charge.text)
		var button := _button(label + " · " + summary, ["ReviewPreviousAttempt", "ReviewCurrentAttempt"][index],
			_select_review_attempt.bind(index == 0))
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.tooltip_text = "切换时保留拍数。若该局已结束，就停在它的收场拍。"
		attempts.add_child(button)
		_review_attempt_buttons.append(button)
	if not show_charge_review_link:
		_charge_jump = _button("看冲阵", "ReviewWoodenCharge", _show_review_charge)
		attempts.add_child(_charge_jump)


func _select_review_attempt(previous: bool) -> void:
	if previous != _reviewing_previous:
		_reviewing_previous = previous
		_select_review_beat(_review_beat_index)
	_refresh_review_attempt()


func _refresh_review_attempt() -> void:
	if _review_attempt_buttons.is_empty():
		return
	_review_attempt_buttons[0].set_pressed_no_signal(_reviewing_previous)
	_review_attempt_buttons[1].set_pressed_no_signal(not _reviewing_previous)
	if _charge_jump == null:
		return
	var attempt := previous_attempt if _reviewing_previous else _completed_attempt
	_charge_jump.visible = _duel.rehearsal_layout == "mobile"
	_charge_jump.disabled = attempt.charge.is_empty()


func _show_review_charge() -> void:
	var attempt := previous_attempt if _reviewing_previous else _completed_attempt
	var charge: Dictionary = attempt.charge
	_select_review_event(charge.beat_index, charge.action_index)


static func _first_charge(rows: Array[Dictionary]) -> Dictionary:
	var windup := {}
	for beat_index in rows.size():
		var row := rows[beat_index]
		for action_index in row.events.size():
			var event: Dictionary = row.events[action_index]
			var text := ""
			match str(event.get("charge", "")):
				"prepare":
					if windup.is_empty():
						windup = {"beat_index": beat_index, "action_index": action_index,
							"text": "第 %d 拍蓄势 · 未冲出" % row.beat}
				"release":
					text = "冲中%s · %d 伤" % [row.before[event.target].short_name, event.damage]
				"miss", "cancel":
					text = str(event.label)
			if not text.is_empty():
				return {"beat_index": beat_index, "action_index": action_index,
					"text": "第 %d 拍%s" % [row.beat, text]}
	return windup


func _update_previous_note() -> void:
	_previous_note.text = "%s · %s · %s    /    %s" % [_attempt_title(true), _attempt_form_label(previous_attempt),
		_score_line(previous_attempt), _changed_setup(_opening_setup(_duel as Wooden))]


func _attempt_form_label(attempt: Dictionary) -> String:
	return LAYOUT_CHOICES[attempt.setup.layout][0] + " · " + attempt.form_label if rehearsal_layouts.size() > 1 else attempt.form_label


func _opening_setup(board: Wooden) -> Dictionary:
	return board.opening_plan()


func _attempt_result(board: Wooden) -> Dictionary:
	return summarize_attempt(board, _opening_setup(_starting_formation), _review_rows if compare_review_beats else [], enable_south_redeployment)


static func summarize_attempt(board: Wooden, setup: Dictionary, rows: Array[Dictionary], track_south: bool) -> Dictionary:
	var result := {"setup": setup, "form_label": str(board.form(board.chosen).label),
		"outcome": board.outcome, "beats": board.tick, "gate_beat": board.gate_broken_beat,
		"gate_breaker": board.broken_by, "jiang_hp": int(board.units[0].hp), "tinglan_hp": int(board.units[1].hp),
		"cover_amount": board.cover_amount, "cover_beat": board.cover_beat,
		"target_name": board.opening_target_unit().get("short_name", "自择"), "first_hit": board.opening_hit.duplicate()}
	if not rows.is_empty():
		result.review_rows = rows.duplicate(true)
		result.charge = _first_charge(rows)
	if track_south:
		result.south_crossings = board.south_crossing_beats.duplicate()
	return result


func _attempt_title(previous: bool) -> String:
	if not winning_pine_study.is_empty():
		return "正式首胜" if previous else "免费试招"
	return "上一局" if previous else "这一局"


func _score_line(attempt: Dictionary) -> String:
	var outcome: String = {"胜": "破阵", "败": "退阵", "和": "到时"}[attempt.outcome]
	return "%s · 第 %d 拍" % [outcome, attempt.beats]


func _changed_setup(setup: Dictionary) -> String:
	var before: Dictionary = previous_attempt.setup
	var changes := PackedStringArray()
	if setup.cells != before.cells:
		changes.append("站位")
	if setup.routes != before.routes:
		changes.append("路线")
	if setup.form != before.form:
		changes.append("起手")
	if setup.target != before.target:
		changes.append("目标")
	if setup.cover != before.cover:
		changes.append("接应")
	if setup.layout != before.layout:
		changes.append("阵形")
	if changes.is_empty():
		if enable_cover_order:
			return "布阵设置相同"
		if enable_opening_target:
			return "站位、路线、起手和目标相同"
		return "站位、路线和起手相同"
	return ("只换" if changes.size() == 1 else "改了") + "、".join(changes)


func _show_comparison() -> void:
	if _phase_controls != null:
		_phase_controls.hide()
	var comparison := VBoxContainer.new()
	comparison.name = "WoodenAttemptComparison"
	_battle_footer.add_child(comparison)
	_battle_footer.move_child(comparison, _hint.get_index())
	var change := _label(_changed_setup(_completed_attempt.setup), 19, JADE)
	change.name = "WoodenAttemptChange"
	comparison.add_child(change)
	var results := HBoxContainer.new()
	results.add_theme_constant_override("separation", 9)
	comparison.add_child(results)
	results.add_child(_attempt_box(_attempt_title(true), previous_attempt, MUTE))
	results.add_child(_attempt_box(_attempt_title(false), _completed_attempt, JADE))
	var actions := _start.get_parent() as HBoxContainer
	for control: Control in actions.get_children():
		control.visible = control == _start
	_hint.reparent(actions, false)
	actions.move_child(_hint, 0)
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _attempt_box(title: String, attempt: Dictionary, accent: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _paper(Color("#29342c"), accent.darkened(0.46), 1))
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 2)
	panel.add_child(lines)
	lines.add_child(_label("%s · %s · %s" % [title, _attempt_form_label(attempt), _score_line(attempt)], 19, accent))
	var gate := "松木栅仍立" if attempt.gate_beat == 0 else "第 %d 拍%s破栅" % [attempt.gate_beat, attempt.gate_breaker]
	lines.add_child(_label("%s    ·    余下气血  砚秋 %d  听岚 %d" % [gate, attempt.jiang_hp, attempt.tinglan_hp], 17, PAPER))
	if attempt.has("south_crossings"):
		var crossings := PackedStringArray()
		for name: String in attempt.south_crossings:
			crossings.append("第 %d 拍%s进南路" % [attempt.south_crossings[name], name])
		lines.add_child(_label("南路未入阵" if crossings.is_empty() else " · ".join(crossings), 17, PAPER))
	if enable_opening_target:
		var actual := "未击中木人" if attempt.first_hit.is_empty() else _opening_hit_line(attempt.first_hit)
		lines.add_child(_label("目标 %s    ·    首击 %s" % [attempt.target_name, actual], 17, PAPER))
	if enable_cover_order:
		var cover := "各走原路"
		if attempt.setup.cover:
			cover = "接应未成" if attempt.cover_beat == 0 else "第 %d 拍接应挡 %d 点" % [attempt.cover_beat, attempt.cover_amount]
		lines.add_child(_label(cover, 17, PAPER))
	return panel
