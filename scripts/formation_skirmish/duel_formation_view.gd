extends "res://scripts/formation_skirmish/formation_skirmish_view.gd"

signal practice_requested(upper_lane: bool, cell: Vector2i, form: String, hold: bool)

const Duel := preload("res://scripts/formation_skirmish/duel_formation_rules.gd")
const DuelStage := preload("res://scripts/formation_skirmish/duel_formation_stage.gd")
const TerrainStage := preload("res://scripts/formation_skirmish/sword_court_terrain_stage.gd")
const VERDICTS := {"胜": "切磋取胜", "和": "切磋和局", "败": "切磋落败"}

var _duel: Duel
var _form_buttons: Dictionary = {}
var stage_script: Script = DuelStage
var use_mountain_court := false
var court_surroundings := false
var show_duel_forecast := false
var use_tinglan_model := false
var compare_duel_openings := false
var duel_contact_staging := false
var show_jiang_guard := false
var tinglan_duel_recoil := false
var enable_landing_forecast := false
var enable_opening_orders := false
var enable_defeat_coaching := false
var closing_courtesy := false
var practice_mode := false
var practice_upper_lane := false
var practice_lane_switch := true
var return_to_retry_result := false
var show_live_exchange_card := false
var offer_duel_arrival := false
var _compared_form := ""
var _duel_opening_buttons: Array[Button] = []
var _opening_order_buttons: Array[Button] = []
var _landing_preview: Button
var _landing_forecast: Dictionary[Vector2i, Dictionary] = {}
var _loss_feedback: HBoxContainer
var _loss_review_button: Button
var _retry_button: Button
var _retry_hint: Label
var _first_loss_hit := Vector2i(-1, -1)
var _retry_suggestion: Dictionary
var _reviewing_first_loss := false
var _exchange_card: PanelContainer
var _exchange_title: Label
var _exchange_detail: Label
var _exchange_health := 0
var _first_exchange_button: Button
var _first_exchange := Stage.NO_CELL
var _reviewing_first_exchange := false
var _duel_arrival_actions: Array[Button] = []
var _duel_arrival_controls: Array[Control] = []
var _duel_arrival_hover := -1
var _duel_arrival_confirmed := false


func setup(duel: Duel) -> void:
	_duel = duel
	_battle = duel


func _ready() -> void:
	var arriving := offer_duel_arrival and not return_to_retry_result and not court_dialogue.is_empty()
	if arriving:
		court_in_foreground = true
	if show_live_exchange_card:
		live_exchange_cues = false
	if show_duel_forecast:
		enable_opening_forecast = true
		_preview_beat = -1
	super._ready()
	if show_duel_forecast:
		var font := _status.get_theme_font("font")
		var font_size := _status.get_theme_font_size("font_size")
		var preview_width := font.get_string_size("第 2 拍推演", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		_status.custom_minimum_size.x = maxf(_status.get_minimum_size().x, preview_width)
		_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		for button: Button in _beat_buttons:
			button.tooltip_text = "虚线表示移步，实线表示出招。再次点击可收起。"
	if not compact_battle_ui:
		_hint.custom_minimum_size.y = 2 * _hint.get_line_height()
	var selected_forms := HBoxContainer.new()
	selected_forms.add_theme_constant_override("separation", 8)
	_add_battle_controls(selected_forms)
	selected_forms.add_child(_label(_opening_heading(), 17, JADE))
	for skill: Dictionary in _duel.learned_forms:
		var form_id := str(skill.id)
		var button := _button(str(skill.label), "DuelForm_" + form_id, _select_form.bind(form_id))
		button.toggle_mode = true
		button.tooltip_text = str(skill.description)
		selected_forms.add_child(button)
		_form_buttons[form_id] = button
	if practice_mode and practice_lane_switch:
		var label := "换回首战站位" if practice_upper_lane else "换到上侧"
		var switch := _button(label, "DuelPracticeSwitch",
			func() -> void: practice_requested.emit(not practice_upper_lane, Stage.NO_CELL, "", false))
		selected_forms.add_child(switch)
	_refresh_forms()
	if compare_duel_openings:
		var previews := _beat_buttons.duplicate()
		if enable_landing_forecast and not _beat_buttons.is_empty():
			_landing_preview = _button("首拍落位", "DuelLandingForecast", _toggle_landing_preview)
			_landing_preview.toggle_mode = true
			_landing_preview.tooltip_text = "按当前起手，比较每个站位第一拍会损失多少气血。"
			_status.get_parent().add_child(_landing_preview)
			previews.append(_landing_preview)
		_add_preview_picker(previews, "切磋至 %d 拍" % _duel.beat_limit)
		_add_duel_opening_comparison()
	if enable_opening_orders:
		_add_opening_orders()
	if enable_defeat_coaching and enable_battle_review:
		_add_loss_feedback()
	if show_live_exchange_card:
		_add_live_exchange_card()
	if arriving:
		_show_duel_arrival()


func _show_duel_arrival() -> void:
	if _court_line == null:
		return
	for control: Control in _status.get_parent().get_children():
		if control.visible and control not in [_title_label, _status, _audio_toggle, _leave]:
			_duel_arrival_controls.append(control)
			control.hide()
	_battle_footer.hide()
	_status.text = "首拍预看"
	(_field as DuelStage).show_duel_arrival(true)
	_court_line.set_line(str(court_dialogue.opening))
	for index in 2:
		var copy := "首拍守位" if index == 1 else "首拍进身"
		var action := _button(copy, "DuelArrivalOrder_%d" % index, _confirm_duel_arrival.bind(index == 1))
		action.custom_minimum_size.x = 132
		action.tooltip_text = "够得着就出剑，否则" + ("原地等候。" if index == 1 else "向听岚移步。")
		action.add_theme_stylebox_override("normal", _paper(Color("#345f50"), JADE, 1))
		_court_line.add_action(action)
		_duel_arrival_actions.append(action)
		action.mouse_entered.connect(_preview_duel_arrival.bind(index))
		action.mouse_exited.connect(_clear_duel_arrival_hover.bind(index))
		action.focus_entered.connect(_preview_duel_arrival.bind(-1))
		action.focus_exited.connect(_refresh_duel_arrival_preview, CONNECT_DEFERRED)
	_duel_arrival_actions[int(_duel.opening_hold)].grab_focus()
	_preview_duel_arrival(-1)


func _clear_duel_arrival_hover(index: int) -> void:
	if _duel_arrival_hover == index:
		_preview_duel_arrival(-1)


func _preview_duel_arrival(hover: int) -> void:
	_duel_arrival_hover = hover
	_refresh_duel_arrival_preview()


func _refresh_duel_arrival_preview() -> void:
	if _duel_arrival_actions.is_empty():
		return
	var choice := _duel_arrival_hover
	if choice < 0:
		choice = int(_duel.opening_hold)
		for index in _duel_arrival_actions.size():
			if _duel_arrival_actions[index].has_focus():
				choice = index
				break
	var forecast := _duel.preview_opening_order(choice == 1)
	if not forecast.is_empty():
		_status.text = "首拍预看 · 守位" if choice == 1 else "首拍预看 · 进身"
		_field.show_opening(forecast.rows.front())


func _confirm_duel_arrival(hold: bool) -> void:
	if _duel_arrival_actions.is_empty() or not _duel.set_opening_hold(hold):
		return
	for action in _duel_arrival_actions:
		action.hide()
		action.queue_free()
	_duel_arrival_actions.clear()
	_duel_arrival_confirmed = true
	for control in _duel_arrival_controls:
		control.show()
	_duel_arrival_controls.clear()
	_battle_footer.show()
	(_field as DuelStage).show_duel_arrival(false)
	_refresh_preview()
	_cards[_selected].grab_focus()


func _add_live_exchange_card() -> void:
	_exchange_card = PanelContainer.new()
	_exchange_card.name = "DuelLiveExchange"
	_exchange_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_exchange_card.z_index = 1
	var skin := _paper(Color("#182720f5"), Color("#6e785b"), 1)
	skin.set_content_margin_all(13.0)
	_exchange_card.add_theme_stylebox_override("panel", skin)
	var copy := VBoxContainer.new()
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	copy.add_theme_constant_override("separation", 4)
	_exchange_card.add_child(copy)
	_exchange_title = _label("", 22, PAPER)
	_exchange_title.name = "DuelExchangeTitle"
	copy.add_child(_exchange_title)
	_exchange_detail = _label("", 20, PAPER)
	_exchange_detail.name = "DuelExchangeDetail"
	copy.add_child(_exchange_detail)
	_field.add_child(_exchange_card)
	_exchange_card.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_exchange_card.offset_left = -396.0
	_exchange_card.offset_right = -16.0
	_exchange_card.hide()
	_field.exchange_cue.connect(_show_duel_exchange)
	if _review_button != null:
		_first_exchange_button = _button("回看首次交手", "DuelFirstExchangeReview", _open_first_exchange)
		var header := _review_button.get_parent()
		header.add_child(_first_exchange_button)
		header.move_child(_first_exchange_button, _review_button.get_index())
		_first_exchange_button.hide()


func _show_duel_exchange(events: Array[Dictionary], landed: bool) -> void:
	if not _exchange_card.visible:
		var header := _status.get_parent() as Control
		_exchange_card.offset_top = maxf(0.0, header.get_global_rect().end.y - _field.global_position.y) + 16.0
	var hit := events[0]
	var actor: String = _battle.units[hit.index].short_name
	var target: String = _battle.units[hit.target].short_name
	_exchange_title.text = "第 %d 拍 · %s · %s" % [_duel.tick, actor, Review.attack_name(hit)]
	if landed:
		var guard := int(hit.get("guarded", 0))
		_exchange_detail.text = "%s  %d → %d" % [target, _exchange_health, _field.display_health(hit.target)]
		if guard > 0:
			_exchange_detail.text += " · %s挡 %d" % [hit.get("guard_label", "守势"), guard]
		_exchange_detail.add_theme_color_override("font_color", JADE if guard > 0 else LIVE_HURT)
	else:
		_exchange_health = _field.display_health(hit.target)
		_exchange_detail.text = "出招指向 %s" % target
		_exchange_detail.add_theme_color_override("font_color", LIVE_ATTACK)
	_exchange_card.show()


func _offer_first_exchange() -> void:
	if _first_exchange_button == null:
		return
	_first_exchange = Review.first_hit(_review_rows)
	_first_exchange_button.visible = _first_exchange != Stage.NO_CELL


func _open_first_exchange() -> void:
	_reviewing_first_exchange = true
	_open_review()
	_select_review_event(_first_exchange.x, _first_exchange.y)


func _add_loss_feedback() -> void:
	_loss_feedback = HBoxContainer.new()
	_loss_feedback.add_theme_constant_override("separation", 8)
	_battle_footer.add_child(_loss_feedback)
	_battle_footer.move_child(_loss_feedback, _hint.get_index() + 1)
	_loss_review_button = _button("", "DuelLossReview", _open_first_loss_review)
	_loss_feedback.add_child(_loss_review_button)
	_retry_hint = _label("", 17, JADE)
	_retry_hint.name = "DuelRetryHint"
	_retry_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_retry_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_loss_feedback.add_child(_retry_hint)
	if practice_mode:
		_retry_button = _button("按建议布阵", "DuelRetrySuggestion", _apply_retry_suggestion)
		_loss_feedback.add_child(_retry_button)
	_loss_feedback.hide()


func _show_loss_feedback() -> void:
	if _loss_feedback == null or _duel.outcome != "败" or _deploy_cells.is_empty():
		return
	for beat in _review_rows.size():
		var row: Dictionary = _review_rows[beat]
		var hit: int = row.events.find_custom(func(event: Dictionary) -> bool:
			return event.type == "hit" and event.target == 0 and event.damage > 0)
		if hit < 0:
			continue
		_first_loss_hit = Vector2i(beat, hit)
		var event: Dictionary = row.events[hit]
		var health: int = row.before[0].hp
		_loss_review_button.text = "第 %d 拍失血 %d→%d · 回看" % [row.beat, health, health - event.damage]
		_loss_review_button.tooltip_text = Review.attack_name(event)
		break
	_retry_suggestion = _duel.retry_suggestion(_deploy_cells[0], enable_opening_orders)
	if _retry_suggestion.get("change", "") == "cell":
		(_field as DuelStage).show_retry_landing(_retry_suggestion.cell)
	_retry_hint.text = _duel.retry_summary(_retry_suggestion)
	if _retry_button != null:
		_retry_button.visible = not _retry_suggestion.is_empty()
	_loss_review_button.visible = _first_loss_hit.x >= 0
	_loss_feedback.visible = _loss_review_button.visible or not _retry_suggestion.is_empty()


func _open_first_loss_review() -> void:
	_reviewing_first_loss = true
	_open_review()
	_select_review_event(_first_loss_hit.x, _first_loss_hit.y)


func _close_review() -> void:
	super._close_review()
	if _reviewing_first_exchange:
		_reviewing_first_exchange = false
		_first_exchange_button.grab_focus()
	if _reviewing_first_loss:
		_reviewing_first_loss = false
		_loss_review_button.grab_focus()


func _apply_retry_suggestion() -> void:
	practice_requested.emit(practice_upper_lane, _retry_suggestion.cell, _retry_suggestion.form, _retry_suggestion.hold)


func _add_opening_orders() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_add_battle_controls(row)
	row.add_child(_label("首拍命令", 17, JADE))
	for index in 2:
		var button := _button("", "DuelOpeningOrder_%d" % index, _choose_opening_order.bind(index == 1))
		button.toggle_mode = true
		row.add_child(button)
		_opening_order_buttons.append(button)
	row.add_child(_label("够得着就出剑", 17, PAPER))
	_refresh_opening_orders()


func _choose_opening_order(hold: bool) -> void:
	if _running or not _duel.set_opening_hold(hold):
		return
	if not _landing_preview_active():
		_preview_beat = 0
	_refresh_preview()


func _refresh_opening_orders() -> void:
	for index in _opening_order_buttons.size():
		var hold := index == 1
		var button := _opening_order_buttons[index]
		var forecast := _duel.preview_opening_order(hold)
		if forecast.is_empty():
			continue
		var health: Vector2i = forecast.health
		var command := "守位" if hold else "进身"
		button.text = "%s · 预计%s" % [command, forecast.outcome]
		var instruction := "首拍够不着时只停步。" if hold else "首拍够不着时向听岚移步。"
		button.tooltip_text = "%s 两拍后砚秋 %d，听岚 %d。" % [instruction, health.x, health.y]
		button.set_pressed_no_signal(hold == _duel.opening_hold)


func _add_duel_opening_comparison() -> void:
	for skill: Dictionary in _duel.learned_forms:
		if skill.id != Duel.BASIC:
			_compared_form = str(skill.id)
			break
	if _compared_form.is_empty():
		return
	if _duel.chosen != Duel.BASIC:
		_compared_form = _duel.chosen
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_add_battle_controls(row)
	row.add_child(_label("两拍后气血 · 砚秋 / 听岚", 17, JADE))
	for index in 2:
		var button := _button("", "DuelCompareOpening_%d" % index, _choose_duel_comparison.bind(index))
		button.toggle_mode = true
		_duel_opening_buttons.append(button)
		row.add_child(button)
	_refresh_duel_opening_comparison()


func _choose_duel_comparison(index: int) -> void:
	if _preview_beat < 0 and not _landing_preview_active():
		_preview_beat = 0
	_select_form(Duel.BASIC if index == 0 else _compared_form)


func _refresh_duel_opening_comparison() -> void:
	if _duel_opening_buttons.is_empty():
		return
	if _duel.chosen != Duel.BASIC:
		_compared_form = _duel.chosen
	var forms := [Duel.BASIC, _compared_form]
	for index in forms.size():
		var id: String = forms[index]
		var result := _duel.preview_duel_exchange(id)
		if result.is_empty():
			continue
		var button := _duel_opening_buttons[index]
		var name: String = _duel.form(id).label
		button.text = "%s · %d/%d" % [name, result.health[0], result.health[1]]
		var hit: Dictionary = result.first_hit
		button.tooltip_text = "两拍内未击中听岚。" if hit.is_empty() else "第 %d 拍击中听岚 %d 点。" % [hit.beat, hit.damage]
		button.set_pressed_no_signal(_duel.chosen == id)


func _refresh_preview() -> void:
	super._refresh_preview()
	_refresh_duel_opening_comparison()
	_refresh_opening_orders()


func _landing_preview_active() -> bool:
	return _landing_preview != null and _landing_preview.button_pressed


func _toggle_landing_preview() -> void:
	_preview_beat = -1
	_show_preview()


func _select_preview(beat: int) -> void:
	if _landing_preview != null:
		_landing_preview.set_pressed_no_signal(false)
	super._select_preview(beat)


func _active_preview_row() -> Dictionary:
	if _landing_preview_active() and not _preview_rows.is_empty():
		return _preview_rows[0]
	return super._active_preview_row()


func _show_preview() -> void:
	if not _duel_arrival_actions.is_empty():
		return
	super._show_preview()
	if _duel_arrival_confirmed and _court_line != null and _duel.tick == 0 and not _running:
		_court_line.hide()
	if _field is TerrainStage:
		(_field as TerrainStage).show_terrain_context(_preview_rows.front() if not _preview_rows.is_empty() else {})
	if _landing_preview == null:
		return
	if _landing_preview_active():
		_landing_forecast = _duel.preview_first_beat_landings()
		_status.text = "落位预演"
	else:
		_landing_forecast.clear()
	(_field as DuelStage).show_landing_forecast(_landing_forecast)
	_set_hint(_deployment_hint(_selected))


func _title() -> String:
	if practice_mode:
		return "剑坪试招 · 上侧" if practice_upper_lane else "剑坪试招"
	return _duel.title


func _opening_heading() -> String:
	return "起手剑式"


func _new_field() -> Stage:
	var field: DuelStage = stage_script.new()
	field.use_mountain_court = field.use_mountain_court or use_mountain_court
	field.court_surroundings = court_surroundings
	field.use_tinglan_model = use_tinglan_model
	field.duel_contact_staging = duel_contact_staging
	field.show_jiang_guard = show_jiang_guard
	field.tinglan_duel_recoil = tinglan_duel_recoil
	field.closing_courtesy = closing_courtesy
	if show_live_exchange_card:
		field.show_live_exchange_card = true
		field.live_attack_captions = false
	if duel_contact_staging:
		field.clarify_staged_exchanges = true
		field.show_push_landings = true
		field.push_landing_pause = 0.34
	return field


func _leave_label() -> String:
	if can_return_to_retry_result():
		return "返回败局回报"
	return "返回封面" if practice_mode else "收剑 · 1 时辰"


func can_return_to_retry_result() -> bool:
	return return_to_retry_result and not _running and _duel.tick == 0 and _duel.outcome.is_empty()


func _start_label() -> String:
	return "开始切磋"


func _reset() -> void:
	_show_deployment()


func _after_result() -> void:
	if practice_mode:
		practice_requested.emit(practice_upper_lane, _deploy_cells[0], _duel.chosen, _duel.opening_hold)
	else:
		closed.emit()


func _battle_status() -> String:
	if not _review_rows.is_empty() and _review_rows.back().has("manual_round"):
		var current: Dictionary = _review_rows.back()
		if _duel.outcome.is_empty():
			return "第 %d 回合 · 第 %d 拍" % [current.manual_round, current.beat]
		return "共 %d 回合 · %d 拍" % [current.manual_round, current.beat]
	return "第 %d/%d 拍" % [_duel.tick, _duel.beat_limit]


func _deployment_hint(_index: int) -> String:
	var skill := _duel.form(_duel.chosen)
	if _landing_preview_active() and _landing_forecast.has(_duel.units[0].cell):
		var forecast: Dictionary = _landing_forecast[_duel.units[0].cell]
		var hp: int = _duel.units[0].hp
		return "首拍 · 砚秋 %d → %d    红格受击，金格挡伤后仍扣血，青格无损。拖砚秋或点格换位。" % [hp, hp - int(forecast.damage)]
	var reach := "当前站位可先出剑" if _duel.opening_reaches() else "当前站位须先移步"
	if _duel.opening_hold and not _duel.opening_reaches():
		reach = "首拍守位，留在原格"
	if _duel.rival_reaches():
		reach += " · 听岚的直刺也够得着"
	var stance := ""
	if _duel.units[0].guard_beat == 1:
		stance = " · 定桩首拍守势"
	elif _duel.units[0].opening_steps > 0:
		stance = " · 活步首拍可多走一格"
	var deploy := "拖砚秋或点青格布阵" if enable_deployment_drag else "点青色格布阵"
	return "%s · %s%s\n%s" % [deploy, reach, stance, _opening_description(skill)]


func _opening_description(skill: Dictionary) -> String:
	var description := str(skill.description)
	match str(skill.effect):
		"push":
			description = "近身伤害 %d，击退至多 %d 格。被推开的对手这拍收势。" % [skill.damage, skill.push_distance]
		"sweep":
			description = "横扫前排，切磋中只命中听岚，伤害 %d。" % skill.damage
	return description


func _running_hint() -> String:
	if _duel.opening_hold:
		return "砚秋首拍守位，够得着就出剑，次拍起照常接敌。"
	return "砚秋会先找机会使出%s，之后用基础剑式。" % _duel.form(_duel.chosen).label


func _board_click(cell: Vector2i) -> void:
	super._board_click(cell)
	if not _running and _duel.tick == 0:
		_set_hint(_deployment_hint(_selected))


func _select_form(id: String) -> void:
	if not _running and _duel.choose_form(id):
		_set_hint(_deployment_hint(_selected))
		_refresh_forms()
		_refresh_preview()


func _refresh_forms() -> void:
	for id: String in _form_buttons:
		var button: Button = _form_buttons[id]
		button.disabled = _running or _duel.tick > 0
		button.set_pressed_no_signal(_duel.chosen == id)


func _advance_or_reset() -> void:
	super._advance_or_reset()
	if return_to_retry_result and _running:
		_leave.text = _leave_label()
	if _landing_preview != null and _running:
		_landing_preview.set_pressed_no_signal(false)
		_landing_preview.hide()
		_landing_forecast.clear()
		(_field as DuelStage).show_landing_forecast({})
	_refresh_forms()


func _after_beat(events: Array[Dictionary]) -> void:
	super._after_beat(events)
	if _duel.outcome.is_empty() and not _duel.first_form_used.is_empty():
		_set_hint(_form_report())


func _show_result() -> void:
	var status := _duel.win_text if _duel.outcome == "胜" else _duel.loss_text
	if enable_defeat_coaching:
		status = VERDICTS.get(_duel.outcome, status)
	# Long victory dialogue must not increase the minimum width of the entire battle panel.
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.size_flags_stretch_ratio = 3.0
	_status.text = "%s   ·   %s" % [status, _battle_status()]
	_start.text = "再试一局" if practice_mode else "收下回报"
	_leave.text = _leave_label() if practice_mode else "收下回报"
	var report := _form_report()
	if report.is_empty() and not enable_defeat_coaching:
		report = "双方按当前站位交手。"
	if _duel.outcome == "和":
		report += "\n%d 拍已到，两人收剑。" % _duel.beat_limit
	_set_hint(report.strip_edges())
	_hint.visible = not report.is_empty()
	_show_loss_feedback()
	if _exchange_card != null:
		_exchange_card.hide()
		_offer_first_exchange()
	if closing_courtesy:
		(_field as DuelStage).show_duel_closing(true, true)


func _set_reviewing(reviewing: bool) -> void:
	super._set_reviewing(reviewing)
	if _first_exchange_button != null:
		_first_exchange_button.visible = not reviewing and _first_exchange != Stage.NO_CELL
	if closing_courtesy:
		(_field as DuelStage).show_duel_closing(not reviewing)


func _closing_court_line() -> String:
	return str(court_dialogue.get(_court_result_line(), ""))


func _court_result_line() -> String:
	match _duel.outcome:
		"胜":
			return "victory"
		"和":
			return "timeout"
		_:
			return "defeat"


func _form_report() -> String:
	var message := _duel.performed_form_text()
	if _duel.units[0].get("familiar_used", false):
		message += "熟招再前移一格。"
	if _duel.guard_absorbed > 0:
		message += "守势挡下 %d 点伤害。" % _duel.guard_absorbed
	if _duel.stride_used:
		message += "活步在首拍多移了一格。"
	return message
