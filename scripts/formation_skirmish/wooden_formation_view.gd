extends "res://scripts/formation_skirmish/duel_formation_view.gd"

const Wooden := preload("res://scripts/formation_skirmish/wooden_formation_rules.gd")
const WoodenStage := preload("res://scripts/formation_skirmish/wooden_formation_stage.gd")
const VerandaStage := preload("res://scripts/formation_skirmish/veranda_courtyard_stage.gd")
const LinkedStage := preload("res://scripts/formation_skirmish/linked_courtyard_stage.gd")
const ChargeStage := preload("res://scripts/formation_skirmish/courtyard_charge_stage.gd")
const PINE_FORM := Wooden.PINE_FORM
const CHARGE_REVIEW_LABELS := {"prepare": "看锁格", "release": "看撞中", "miss": "看冲空", "cancel": "看截势"}

var _routes: Array[Button] = []
var solid_wooden_figures := false
var enable_entry_preview := false
var show_ground_actions := false
var show_push_landings := false
var paved_courtyard := false
var courtyard_hour := ""
var frame_live_courtyard := false
var quiet_courtyard := false
var courtyard_overview := false
var simple_deployment := false
var show_form_in_summary := false
var courtyard_arrival := false
var offer_arrival_roles := false
var preview_arrival_roles := false
var enable_south_block_review := false
var enable_pine_guard_review := false
var grounded_steps := false
var receipt_return_label := ""
var show_charge_tile_feedback := false
var show_charge_trace := false
var show_charge_review_link := false
var show_charge_from_result := false
var enable_charge_route_choice := false
var preview_charge_departure := false
var clarify_staged_exchanges := false
var animate_wheeled_charge := false
var show_pine_gate_collapse := false
var enable_opening_target := false
var enable_opening_trace := false
var compare_jiang_routes := false
var enable_cover_order := false
var enable_dummy_reach := false
var preview_drag_contact := false
var show_contact_result := false
var preview_mobile_routes := false
var windup_mobile_charge := false
var inspected_dummy := "center_dummy"
var wooden_plan: Dictionary
var _entry_preview: Button
var _trace_button: Button
var _reach_button: Button
var _cover_button: Button
var _target_buttons: Dictionary
var _target_preview: Label
var _route_comparison: HBoxContainer
var _route_options: Array[Button] = []
var _use_plan_button: Button
var _plan_notice: Label
var _applied_plan: Dictionary
var _details_button: Button
var _details_panel: PanelContainer
var _charge_review_button: Button
var _charge_review_target := Stage.NO_CELL
var _charge_result_button: Button
var _first_charge_event := Stage.NO_CELL
var _reviewing_charge_result := false
var _charge_routes_button: Button
var _charge_choices: HBoxContainer
var _charge_route_forecasts: Array[Dictionary] = []
var _arrival_actions: Array[Button] = []
var _arrival_hidden_header: Array[Control] = []
var _arrival_seen := false
var _arrival_title_flags: int
var _arrival_hover := -1
var _route_assignment: Label
var _split_routes_button: Button
var _south_review_button: Button
var _south_review_event := Stage.NO_CELL
var _pine_guard_button: Button
var _pine_guard_event := Stage.NO_CELL
var _contact_result_row: HBoxContainer
var _before_drop_note: Label
var _no_contact_note: Label
var _contact_result_button: Button
var _actual_contact_event := Stage.NO_CELL
var _reviewing_actual_contact := false
var _before_drop: Wooden
var _accepted_drop_plan: Dictionary


func _closing_court_line() -> String:
	if not get_meta("wentian_trial", false):
		return super._closing_court_line()
	if _battle.outcome not in ["胜", "victory"]:
		return "再来一回。先让开红格，把青石留给第二剑。"
	match str(wentian_review_fact().get("kind", "")):
		"guard": return "方才那一剑，一个人接，哪有两个人接得稳。"
		"dodge": return "只慢半步，剑就落空了。师父若是看见……"
		"stone_break", "stone": return "听，剑石还在响。你竟把这座山也请来助阵了。"
		"break": return "剑还没落，你就找到了空门。"
		"friendly_fire": return "咱俩让开了，他的剑却收不住。"
		"hit": return "下一回，别拿肩头去试他的剑。"
	return "剑声停了。"


func _init() -> void:
	stage_script = WoodenStage


func _new_field() -> Stage:
	var field := super._new_field() as WoodenStage
	(_duel as Wooden).record_south_blocks = enable_south_block_review and enable_battle_review
	field.solid_wooden_figures = solid_wooden_figures
	field.show_ground_actions = show_ground_actions
	field.show_push_landings = show_push_landings
	field.preview_drag_contact = preview_drag_contact
	field.paved_courtyard = paved_courtyard
	field.quiet_courtyard = quiet_courtyard
	field.subtle_ground_grid = quiet_courtyard
	field.live_stone_grid = courtyard_overview
	if courtyard_overview:
		field.live_camera_pullback = 1.14
	field.grounded_steps = grounded_steps
	field.animate_wheeled_charge = animate_wheeled_charge
	field.show_charge_tile_feedback = show_charge_tile_feedback
	field.show_charge_trace = show_charge_trace
	field.show_pine_guard_readout = enable_pine_guard_review
	field.clarify_staged_exchanges = clarify_staged_exchanges
	field.show_pine_gate_collapse = show_pine_gate_collapse
	if field is VerandaStage:
		field.frame_live_courtyard = frame_live_courtyard
		field.courtyard_hour = courtyard_hour
	if field is LinkedStage:
		field.courtyard_approach_framing = courtyard_arrival
	return field


func _build_review() -> void:
	super._build_review()
	if not show_charge_review_link:
		return
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 7)
	_review_footer.add_child(actions)
	_review_actions.reparent(actions, false)
	_review_actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_charge_review_button = _button("", "ReviewChargePair", _jump_to_charge)
	_charge_review_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_charge_review_button.tooltip_text = "查看这次冲阵的锁格或实际结果。"
	actions.add_child(_charge_review_button)


func _refresh_review_replay_button() -> void:
	super._refresh_review_replay_button()
	if _charge_review_button == null:
		return
	var selection := _review_actions.get_selected_items()
	var event: Dictionary = {} if selection.is_empty() else _review_frames[selection[0]].action
	var rows := _review_source()
	_charge_review_target = _charge_review_destination(rows, event)
	_charge_review_button.visible = _charge_review_target != Stage.NO_CELL
	if _charge_review_button.visible:
		var row := rows[_charge_review_target.x]
		var phase: String = row.events[_charge_review_target.y].charge
		_charge_review_button.text = "第 %d 拍 · %s" % [row.beat, CHARGE_REVIEW_LABELS[phase]]


func _charge_review_destination(rows: Array[Dictionary], event: Dictionary) -> Vector2i:
	var phase := str(event.get("charge", ""))
	if not CHARGE_REVIEW_LABELS.has(phase):
		for beat in rows.size():
			var first: int = rows[beat].events.find_custom(func(action: Dictionary) -> bool:
				return action.get("charge") == "prepare")
			if first >= 0:
				return Vector2i(beat, first)
		return Stage.NO_CELL
	var from_prepare := phase == "prepare"
	var counterpart := _review_beat_index + (1 if from_prepare else -1)
	if counterpart < 0 or counterpart >= rows.size():
		return Stage.NO_CELL
	var paired: int = rows[counterpart].events.find_custom(func(action: Dictionary) -> bool:
		var other := str(action.get("charge", ""))
		return action.index == event.index and action.to == event.to \
			and CHARGE_REVIEW_LABELS.has(other) and (other == "prepare") != from_prepare)
	return Vector2i(counterpart, paired) if paired >= 0 else Stage.NO_CELL


func _jump_to_charge() -> void:
	if _charge_review_target != Stage.NO_CELL:
		_select_review_event(_charge_review_target.x, _charge_review_target.y)


func _title() -> String:
	var title := super._title()
	return title if courtyard_hour.is_empty() else "%s · %s" % [title, courtyard_hour]


func _ready() -> void:
	show_duel_forecast = show_duel_forecast or enable_entry_preview
	super._ready()
	if enable_pine_guard_review and _review_button != null:
		var header := _review_button.get_parent()
		_pine_guard_button = _button("看松风守势", "WoodenReviewPineGuard", _open_pine_guard_review)
		header.add_child(_pine_guard_button)
		header.move_child(_pine_guard_button, _review_button.get_index())
		_pine_guard_button.hide()
	if enable_south_block_review and _review_button != null:
		var header := _review_button.get_parent()
		_south_review_button = _button("看南路受阻", "WoodenReviewSouthBlock", _open_south_block_review)
		header.add_child(_south_review_button)
		header.move_child(_south_review_button, _review_button.get_index())
		_south_review_button.hide()
	if show_charge_from_result and _review_button != null:
		var header := _review_button.get_parent()
		_charge_result_button = _button("回看冲阵", "WoodenReviewCharge", _open_charge_result)
		header.add_child(_charge_result_button)
		header.move_child(_charge_result_button, _review_button.get_index())
		_charge_result_button.hide()
	if enable_entry_preview:
		_entry_preview = _button("路线预演", "WoodenEntryPreview", _toggle_entry_preview)
		_entry_preview.toggle_mode = true
		_entry_preview.tooltip_text = "查看两名弟子头三拍怎样接近入口。再次点击可收起。"
		var header := _status.get_parent()
		header.add_child(_entry_preview)
		header.move_child(_entry_preview, _beat_buttons[0].get_index())
	var route_controls := HBoxContainer.new()
	route_controls.add_theme_constant_override("separation", 8)
	_add_battle_controls(route_controls)
	route_controls.add_child(_label("路线" if compact_battle_ui else "入阵路线", 17, JADE))
	for index in _duel.deploy_count:
		var button := _button("", "WoodenRoute_%d" % index, _switch_route.bind(index))
		button.tooltip_text = "切换中路破栅或绕行南路"
		_routes.append(button)
		route_controls.add_child(button)
	if enable_cover_order:
		_cover_button = _button("听岚接应", "WoodenCoverOrder", _toggle_cover)
		_cover_button.toggle_mode = true
		route_controls.add_child(_cover_button)
	if offer_arrival_roles:
		_route_assignment = _label("", 19 if simple_deployment else 17, JADE)
		_route_assignment.name = "WoodenRouteAssignment"
		if simple_deployment:
			var orders := HBoxContainer.new()
			orders.name = "WoodenBasicOrders"
			orders.add_theme_constant_override("separation", 12)
			orders.add_child(_route_assignment)
			_split_routes_button = _button("", "WoodenSwapRoutes", _swap_split_routes)
			_split_routes_button.tooltip_text = "调整谁从中路破栅、谁从南路入阵。"
			orders.add_child(_split_routes_button)
			_battle_footer.add_child(orders)
			_battle_footer.move_child(orders, _hint.get_index())
		else:
			_battle_footer.add_child(_route_assignment)
			_battle_footer.move_child(_route_assignment, _hint.get_index())
	_update_routes()
	if enable_charge_route_choice and _split_routes_button != null and (_duel as Wooden).rehearsal_layout == "mobile":
		_build_charge_route_choice()
	if enable_opening_target:
		_build_opening_targets()
		if enable_opening_trace:
			_trace_button = _button("首击路线", "WoodenOpeningTrace", _toggle_opening_trace)
			_trace_button.toggle_mode = true
			_trace_button.tooltip_text = "查看砚秋从布阵到第一剑击中木人前的走位和受伤。"
			var header := _status.get_parent()
			header.add_child(_trace_button)
			header.move_child(_trace_button, _status.get_index())
		_refresh_target_preview()
	if not wooden_plan.is_empty():
		_build_plan_controls()
	if enable_dummy_reach:
		_reach_button = _button("木人射界", "WoodenDummyReach", _toggle_dummy_reach)
		_reach_button.toggle_mode = true
		_reach_button.tooltip_text = "查看木人从此刻站位能打到的格子。开着射界时点木人可切换。"
		var header := _status.get_parent()
		header.add_child(_reach_button)
		header.move_child(_reach_button, _status.get_index())
	if combine_deployment_previews:
		var previews := _beat_buttons.duplicate()
		for button: Button in [_entry_preview, _trace_button, _reach_button]:
			if button != null:
				previews.append(button)
		_add_preview_picker(previews, "%d 拍内停下 %d 具木人" % [_duel.beat_limit, _duel._remaining(1)])
	if battlefield_edge_hud:
		_build_deployment_details()
	if show_contact_result and enable_battle_review:
		_build_contact_result()
	if not receipt_return_label.is_empty() and _entry_preview != null and not show_form_in_summary:
		if simple_deployment and _details_button != null:
			_details_button.set_pressed_no_signal(true)
		_entry_preview.set_pressed_no_signal(true)
		_toggle_entry_preview()


func show_courtyard_arrival() -> void:
	if _court_line == null or not _field is LinkedStage or _arrival_seen:
		return
	_arrival_seen = true
	for control: Control in _status.get_parent().get_children():
		if control.visible and control not in [_title_label, _status, _audio_toggle, _leave]:
			_arrival_hidden_header.append(control)
			control.hide()
	_arrival_title_flags = _title_label.size_flags_horizontal
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_battle_footer.hide()
	_status.text = "松院照面"
	(_field as LinkedStage).show_arrival(true)
	_court_line.set_line(str(court_dialogue.opening))
	if offer_arrival_roles:
		_add_arrival_action("我破栅，你走南路", "WoodenArrivalJiangBreak", 0)
		_add_arrival_action("你破栅，我走南路", "WoodenArrivalTinglanBreak", 1)
		_arrival_actions[int((_duel as Wooden).is_south_route(0))].grab_focus()
		if preview_arrival_roles:
			_refresh_arrival_routes()
	else:
		_add_arrival_action("开始布阵", "WoodenArrivalContinue", -1)
		_arrival_actions[0].grab_focus()


func _add_arrival_action(caption: String, id: String, choice: int) -> void:
	var action := _button(caption, id, _finish_courtyard_arrival.bind(choice))
	action.custom_minimum_size.x = 145
	action.add_theme_stylebox_override("normal", _paper(Color("#345f50"), JADE, 1))
	_court_line.add_action(action)
	_arrival_actions.append(action)
	if preview_arrival_roles and choice >= 0:
		action.mouse_entered.connect(_set_arrival_hover.bind(choice))
		action.mouse_exited.connect(_clear_arrival_hover.bind(choice))
		action.focus_entered.connect(_focus_arrival_choice)
		action.focus_exited.connect(_refresh_arrival_routes, CONNECT_DEFERRED)


func _set_arrival_hover(choice: int) -> void:
	_arrival_hover = choice
	_refresh_arrival_routes()


func _clear_arrival_hover(choice: int) -> void:
	if _arrival_hover == choice:
		_arrival_hover = -1
		_refresh_arrival_routes()


func _focus_arrival_choice() -> void:
	_arrival_hover = -1
	_refresh_arrival_routes()


func _refresh_arrival_routes() -> void:
	if _arrival_actions.is_empty():
		return
	var arena := _duel as Wooden
	var choice := _arrival_hover
	if choice < 0:
		choice = int(arena.is_south_route(0))
		for index in _arrival_actions.size():
			if _arrival_actions[index].has_focus():
				choice = index
				break
	(_field as LinkedStage).preview_arrival_routes(choice, arena.preview_entry_routes(choice))


func _finish_courtyard_arrival(choice: int) -> void:
	if _arrival_actions.is_empty() or (choice >= 0 and not (_duel as Wooden).set_split_routes(choice == 1)):
		return
	var actions := _arrival_actions.duplicate()
	_arrival_actions.clear()
	for action: Button in actions:
		action.hide()
		action.queue_free()
	_arrival_hover = -1
	for control in _arrival_hidden_header:
		control.show()
	_arrival_hidden_header.clear()
	_title_label.size_flags_horizontal = _arrival_title_flags
	_battle_footer.show()
	(_field as LinkedStage).show_arrival(false)
	if choice >= 0:
		if _entry_preview != null and not simple_deployment:
			_entry_preview.set_pressed_no_signal(true)
		_update_routes()
		_refresh_preview()
	else:
		_show_preview()
	_cards[_selected].grab_focus()


func _leave_label() -> String:
	return super._leave_label() if receipt_return_label.is_empty() else receipt_return_label


func can_return_to_receipt() -> bool:
	return not receipt_return_label.is_empty() and not _running and _duel.tick == 0 and _duel.outcome.is_empty()


func _build_deployment_details() -> void:
	_details_panel = PanelContainer.new()
	_details_panel.name = "WoodenDeploymentDetails"
	_details_panel.add_theme_stylebox_override("panel", _paper(Color("#29372d"), Color("#58634c"), 1))
	_battle_footer.add_child(_details_panel)
	_battle_footer.move_child(_details_panel, _phase_controls.get_index())
	if simple_deployment:
		var rows := VBoxContainer.new()
		rows.add_theme_constant_override("separation", 5)
		_details_panel.add_child(rows)
		_phase_controls.reparent(rows, false)
		for info: Control in [_target_preview, _route_comparison]:
			if info != null:
				info.reparent(rows, false)
	else:
		_phase_controls.reparent(_details_panel, false)
	_details_button = _button("布阵详情", "WoodenDetailsToggle", func() -> void:
		if simple_deployment:
			cancel_deployment_drag()
			_show_preview()
		else:
			_refresh_deployment_details()
		_refresh_target_preview())
	_details_button.custom_minimum_size.x = 124.0
	_details_button.toggle_mode = true
	var lineup := _start.get_parent()
	lineup.add_child(_details_button)
	lineup.move_child(_details_button, _start.get_index())
	_refresh_deployment_details()
	_refresh_target_preview()


func _detail_previews_visible() -> bool:
	return not simple_deployment or (_details_button != null and _details_button.button_pressed)


func _refresh_deployment_details() -> void:
	if _details_button == null:
		return
	var deploying := not _running and _duel.tick == 0
	var expanded := deploying and _details_button.button_pressed
	_details_button.visible = deploying
	_details_button.text = "收起详情" if expanded else "布阵详情"
	_details_panel.visible = expanded
	if simple_deployment and _preview_picker != null:
		_preview_picker.visible = expanded
	if _split_routes_button != null:
		_route_assignment.get_parent().visible = deploying and not expanded
	elif _route_assignment != null:
		_route_assignment.visible = deploying and not expanded
	if deploying:
		var arena := _duel as Wooden
		var cf := arena.form(arena.chosen)
		var c_lbl := str(cf.get("label", "起手剑式")) if not cf.is_empty() else "起手剑式"
		_details_button.tooltip_text = "起手 · %s\n%s" % [c_lbl, _deployment_hint(_selected)]
	_hint.visible = not deploying or expanded or (_detail_previews_visible() \
		and (_preview_beat >= 0 or _trace_active() or _reach_active() \
			or (_entry_preview != null and _entry_preview.button_pressed)))
	_refresh_charge_route_choice(deploying and not expanded)


func _build_charge_route_choice() -> void:
	_charge_routes_button = _button("冲阵预演", "WoodenChargeRoutes", _show_preview)
	_charge_routes_button.toggle_mode = true
	_split_routes_button.get_parent().add_child(_charge_routes_button)
	_charge_choices = HBoxContainer.new()
	_charge_choices.add_theme_constant_override("separation", 8)
	_battle_footer.add_child(_charge_choices)
	_battle_footer.move_child(_charge_choices, _hint.get_index())
	for index in 2:
		var button := _button("", "WoodenChargeRoute_%d" % index, _choose_jiang_route.bind(index == 1))
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.mouse_entered.connect(_show_charge_route.bind(index))
		button.focus_entered.connect(_show_charge_route.bind(index))
		button.mouse_exited.connect(_show_current_charge_route)
		button.focus_exited.connect(_show_current_charge_route)
		_charge_choices.add_child(button)
	_refresh_charge_route_choice(true)


func _refresh_charge_route_choice(deploying: bool) -> void:
	if _charge_routes_button == null:
		return
	_charge_choices.visible = deploying and _charge_routes_button.button_pressed
	if not _charge_choices.visible:
		(_field as ChargeStage).show_charge_forecast({})
		return
	var arena := _duel as Wooden
	_charge_route_forecasts.clear()
	for index in 2:
		var forecast := arena.preview_first_charge(index == 1, preview_charge_departure)
		_charge_route_forecasts.append(forecast)
		var button := _charge_choices.get_child(index) as Button
		var label := "砚秋破栅 · 听岚走南路" if index == 0 else "听岚破栅 · 砚秋走南路"
		button.text = "%s\n%s" % [label, _charge_forecast_text(arena, forecast)]
		button.set_pressed_no_signal(arena.is_south_route(0) == (index == 1) and arena.is_south_route(1) == (index == 0))
	_show_current_charge_route()


func _charge_forecast_text(arena: Wooden, forecast: Dictionary) -> String:
	var lock: Dictionary = forecast.get("lock", {})
	var result: Dictionary = forecast.get("resolution", {})
	if lock.is_empty():
		return "木人未蓄势"
	if result.is_empty():
		return "第 %d 拍锁格 · 木人未冲出" % lock.beat
	var prefix := "第 %d 拍锁格 · 第 %d 拍" % [lock.beat, result.beat]
	match str(result.charge):
		"release":
			var target: Dictionary = arena.units[result.target]
			if result.damage == 0:
				return "%s%s挡下冲撞" % [prefix, target.short_name]
			return "%s撞中%s −%d" % [prefix, target.short_name, result.damage]
		"cancel":
			return prefix + "冲势被截"
	return prefix + "冲空"


func _show_current_charge_route() -> void:
	if not _charge_choices.visible:
		return
	for index in _charge_choices.get_child_count():
		if (_charge_choices.get_child(index) as Button).button_pressed:
			_show_charge_route(index)
			return
	(_field as ChargeStage).show_charge_forecast({})


func _show_charge_route(index: int) -> void:
	if _charge_choices.visible and index < _charge_route_forecasts.size():
		(_field as ChargeStage).show_charge_forecast(_charge_route_forecasts[index])


func _build_opening_targets() -> void:
	var choices := HBoxContainer.new()
	choices.add_theme_constant_override("separation", 8)
	_add_battle_controls(choices)
	choices.add_child(_label("起手目标", 17, JADE))
	_add_target_choice(choices, "", "自择", "由砚秋自行择敌")
	for unit: Dictionary in _duel.units:
		if unit.team == 1 and not unit.get("cargo", false):
			_add_target_choice(choices, unit.id, unit.short_name, "按入阵路线接近这具木人，优先对它使出第一击。")
	_target_preview = _label("", 17, PAPER)
	_target_preview.name = "WoodenOpeningTargetPreview"
	_target_preview.tooltip_text = "入阵后优先接近指定木人。目标退阵或无路可达时自行择敌。也可点木人脚下的格子更换目标。"
	_target_preview.mouse_filter = Control.MOUSE_FILTER_STOP
	_battle_footer.add_child(_target_preview)
	_battle_footer.move_child(_target_preview, _hint.get_index())
	if compare_jiang_routes and _entry_preview != null:
		_route_comparison = HBoxContainer.new()
		_route_comparison.name = "WoodenRouteComparison"
		_route_comparison.hide()
		_battle_footer.add_child(_route_comparison)
		_battle_footer.move_child(_route_comparison, _target_preview.get_index() + 1)
		for index in 2:
			var option := _button("", "WoodenCompareRoute_%d" % index, _choose_jiang_route.bind(index == 1))
			option.alignment = HORIZONTAL_ALIGNMENT_LEFT
			option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			option.toggle_mode = true
			option.tooltip_text = "采用这组分工。气血按砚秋首次击中木人前计算，站位、择敌和起手沿用当前选择。" if offer_arrival_roles \
				else "采用这条路线。气血按砚秋首次击中木人前计算，听岚路线、站位、择敌和起手保持当前选择。"
			_route_comparison.add_child(option)
			_route_options.append(option)


func _build_plan_controls() -> void:
	_use_plan_button = _button("按阵谱布阵", "WoodenUsePlan", _apply_remembered_plan)
	_use_plan_button.tooltip_text = "带入演阵站位、路线、择敌及已学招式，再看正篇阵形的首击。"
	var header := _status.get_parent()
	header.add_child(_use_plan_button)
	header.move_child(_use_plan_button, _entry_preview.get_index() if _entry_preview != null else _status.get_index())
	_plan_notice = _label("", 17, JADE)
	_plan_notice.name = "WoodenPlanNotice"
	_battle_footer.add_child(_plan_notice)
	_battle_footer.move_child(_plan_notice, _hint.get_index())
	_refresh_plan_notice()


func _apply_remembered_plan() -> void:
	var arena := _duel as Wooden
	if _running or not arena.apply_opening_plan(wooden_plan.opening):
		return
	_applied_plan = arena.opening_plan()
	cancel_deployment_drag()
	_update_routes()
	_refresh_forms()
	_select_unit(_selected)
	if _trace_button != null:
		_trace_button.set_pressed_no_signal(true)
		_toggle_opening_trace()
	else:
		_refresh_preview()


func _refresh_plan_notice() -> void:
	if _use_plan_button == null:
		return
	var arena := _duel as Wooden
	var deploying := not _running and arena.tick == 0
	_use_plan_button.visible = deploying
	_plan_notice.visible = deploying
	if not deploying:
		return
	var plan: Dictionary = wooden_plan.opening
	var applied := _applied_plan == arena.opening_plan()
	_use_plan_button.disabled = applied
	_use_plan_button.text = "已照阵谱" if applied else "按阵谱布阵"
	var parts := PackedStringArray(["已照阵谱布阵" if applied else "演阵阵谱可用"])
	if plan.layout != arena.rehearsal_layout:
		parts.append("正篇用原阵")
	if arena.form(plan.form).is_empty():
		parts.append("未学%s，采用基础剑式" % wooden_plan.form_label)
	if plan.cover and not arena.cover_available:
		parts.append("未练护篓，听岚走原路")
	_plan_notice.text = "    ·    ".join(parts)


func _add_target_choice(parent: Control, id: String, label: String, tooltip: String) -> void:
	var button := _button(label, "WoodenTarget_" + ("auto" if id.is_empty() else id), _select_opening_target.bind(id))
	button.toggle_mode = true
	button.tooltip_text = tooltip
	parent.add_child(button)
	_target_buttons[id] = button


func _select_opening_target(id: String) -> void:
	if not _running and (_duel as Wooden).choose_opening_target(id):
		_refresh_preview()


func _board_click(cell: Vector2i) -> void:
	if (enable_opening_target or _reach_active()) and _detail_previews_visible() and _duel.tick == 0 and not _running:
		var index := _duel.unit_at(cell)
		if index >= 0:
			var unit: Dictionary = _duel.units[index]
			if _reach_active() and unit.team == 1 and not unit.get("cargo", false):
				inspected_dummy = unit.id
				_show_preview()
				return
			if unit.id in _target_buttons:
				_select_opening_target("" if unit.id == (_duel as Wooden).opening_target else unit.id)
				return
	super._board_click(cell)


func _refresh_preview() -> void:
	super._refresh_preview()
	if show_form_in_summary:
		_update_routes()
	_refresh_target_preview()
	_refresh_plan_notice()


func _refresh_target_preview() -> void:
	if _target_preview == null:
		return
	var arena := _duel as Wooden
	var choosing := not _running and arena.tick == 0
	for id: String in _target_buttons:
		var button: Button = _target_buttons[id]
		button.disabled = not choosing
		button.set_pressed_no_signal(arena.opening_target == id)
	var comparing := choosing and _detail_previews_visible() and _route_comparison != null and _entry_preview.button_pressed
	var details_visible := _details_panel == null or _details_panel.visible or _trace_active()
	_target_preview.visible = choosing and not comparing and details_visible
	if _route_comparison != null:
		_route_comparison.visible = comparing
	var trace := {}
	if choosing:
		trace = arena.preview_opening_trace()
		if comparing:
			_show_route_comparison(arena, trace)
		var hit: Dictionary = trace.hit
		_target_preview.text = "首击预演 · 砚秋未能击中木人" if hit.is_empty() else "首击预演 · " + _opening_hit_line(hit)
		if _trace_active():
			var damage_label := "首击前受伤"
			if hit.is_empty():
				damage_label = "退阵前受伤" if int(trace.damage_before) >= int(arena.units[0].hp) else "全程受伤"
			_target_preview.text += "    ·    %s %d 点" % [damage_label, trace.damage_before]
		if arena.cover_order:
			var covered: Dictionary = trace.covered
			_target_preview.text += "    ·    接应未成" if covered.is_empty() else "    ·    第 %d 拍接应挡 %d 点" % [covered.beat, covered.cover.amount]
		_field._strike_layer.queue_redraw()
	if _trace_button != null:
		(_field as WoodenStage).show_opening_trace(trace if choosing and _trace_active() else {})


func _show_route_comparison(arena: Wooden, trace: Dictionary) -> void:
	var other := {} if offer_arrival_roles else arena.preview_opening_trace(true)
	var split := arena.is_south_route(0) != arena.is_south_route(1)
	var hp := int(arena.units[0].hp)
	for index in _route_options.size():
		var active := (index == 1) == arena.is_south_route(0) and (split or not offer_arrival_roles)
		var facts := trace if active else other
		if offer_arrival_roles and not active:
			facts = arena.preview_opening_trace(false, index)
		var hit: Dictionary = facts.hit
		var health := maxi(0, hp - int(facts.damage_before))
		var outcome := "未击中木人"
		if not hit.is_empty():
			outcome = "第 %d 拍击中%s" % [hit.beat, hit.name]
		elif health == 0:
			outcome = "首击前退阵"
		var route := "走南路" if index == 1 else _barricade_route_label(arena)
		var label := "砚秋 · " + route
		if offer_arrival_roles:
			label = "砚秋破栅 · 听岚走南路" if index == 0 else "听岚破栅 · 砚秋走南路"
		var health_label := "首击前" if not hit.is_empty() else "收场时"
		var option := _route_options[index]
		if offer_arrival_roles:
			outcome = "砚秋" + outcome
			health_label = "砚秋" + health_label
		option.text = "%s\n%s · %s气血 %d/%d" % [label, outcome, health_label, health, hp]
		option.set_pressed_no_signal(active)


func _choose_jiang_route(south: bool) -> void:
	var arena := _duel as Wooden
	if offer_arrival_roles:
		if not _running and arena.set_split_routes(south):
			_update_routes()
			_refresh_preview()
	elif arena.is_south_route(0) == south:
		_route_options[int(south)].set_pressed_no_signal(true)
	else:
		_switch_route(0)


func _trace_active() -> bool:
	return _trace_button != null and _trace_button.button_pressed and _detail_previews_visible()


func _reach_active() -> bool:
	return _reach_button != null and _reach_button.button_pressed and _detail_previews_visible()


func _toggle_dummy_reach() -> void:
	if _entry_preview != null:
		_entry_preview.set_pressed_no_signal(false)
	if _trace_button != null:
		_trace_button.set_pressed_no_signal(false)
	_preview_beat = -1
	_refresh_preview()


func _toggle_opening_trace() -> void:
	if _entry_preview != null:
		_entry_preview.set_pressed_no_signal(false)
	if _reach_button != null:
		_reach_button.set_pressed_no_signal(false)
	_preview_beat = -1
	_refresh_preview()


func _toggle_cover() -> void:
	var arena := _duel as Wooden
	if not _running and arena.choose_cover(not arena.cover_order):
		_update_routes()
		_refresh_preview()


func _opening_hit_line(hit: Dictionary) -> String:
	return "第 %d 拍击中%s · %d 点耐久" % [hit.beat, hit.name, hit.damage]


func _opening_heading() -> String:
	return "砚秋起手"


func _start_label() -> String:
	return "开始破阵"


func _battle_status() -> String:
	var standing := _duel._remaining(1)
	var has_wooden := false
	for u_chk: Dictionary in _duel.units:
		if int(u_chk.get("team", -1)) == 1 and not bool(u_chk.get("cargo", false)):
			var un := str(u_chk.get("name", ""))
			if "木人" in un or str(u_chk.get("kind", "")) == "wooden":
				has_wooden = true
				break
	if staged_exchanges:
		standing = 0
		for index in _duel.units.size():
			var unit: Dictionary = _duel.units[index]
			if unit.team == 1 and not unit.get("cargo", false) and _field.display_health(index) > 0:
				standing += 1
	var noun := "木人" if has_wooden else "敌阵"
	return "%s余 %d   ·   %s" % [noun, standing, super._battle_status()]


func _deployment_hint(_index: int) -> String:
	var opening := _opening_description(_duel.form(_duel.chosen))
	if _reach_active():
		return "当前射界 · 红格可达，白虚线遇阻。点木人切换查看，拖动弟子可继续布阵。"
	if _trace_active():
		var legend := "青虚线移步 · 金线击栅 · 朱线首次受击 · 紫线首击"
		return legend + " · 绿线接应。" if (_duel as Wooden).cover_order else legend + "。"
	if _entry_preview != null and _entry_preview.button_pressed:
		if preview_mobile_routes and (_duel as Wooden).rehearsal_layout == "mobile":
			if windup_mobile_charge:
				return "红虚线移步，金线锁格，红实线命中，白虚线冲空或被截。\n" + opening
			return "红虚线是木人移步，红实线是出手。箭头上的数字对应拍数。\n" + opening
		return "虚线为移步，实线为击栅。换位或切换路线可比较。\n" + opening
	if (_duel as Wooden).cover_order:
		return "听岚首击前贴邻接应一次，至多挡 3 点，随后按原路线行动。\n" + opening
	if enable_deployment_drag:
		return "按住弟子移到青格，贴栅可首拍破栅。\n" + opening
	if compact_battle_ui:
		return "点青格落位。贴栅可首拍破栅，南路从缺口绕行。\n" + opening
	if preview_drag_contact:
		return "拖动弟子试落可比较开局首伤，也可点青格落位。\n" + opening
	return "选弟子、点青格落位。贴着木栅可在首拍打开中路，南路由下侧绕进。\n" + opening


func _opening_description(skill: Dictionary) -> String:
	if skill.is_empty():
		return ""
	if skill.get("effect", "") == "sweep":
		if enable_opening_target:
			return "横扫目标与两侧，最多击中三具。仍有两具可扫中时，再出手一次。"
		return "朝木人较多的一侧横扫，最多击中三具。仍有两具可扫中时，再出手一次。"
	return super._opening_description(skill)


func _running_hint() -> String:
	return "两人按各自路线入阵。砚秋会把起手留给木人。"


func _advance_or_reset() -> void:
	if _before_drop != null and not _running and _duel.tick == 0 \
			and (_duel as Wooden).opening_plan() != _accepted_drop_plan:
		_before_drop = null
	super._advance_or_reset()
	if not receipt_return_label.is_empty() and _running:
		_leave.text = super._leave_label()
	if _entry_preview != null and _running:
		_entry_preview.set_pressed_no_signal(false)
		_entry_preview.hide()
		(_field as WoodenStage).show_entry_routes([])
	if _trace_button != null and _running:
		_trace_button.set_pressed_no_signal(false)
		_trace_button.hide()
	if _reach_button != null and _running:
		_reach_button.set_pressed_no_signal(false)
		_reach_button.hide()
		(_field as WoodenStage).show_dummy_reach({})
	_update_routes()
	_refresh_target_preview()
	_refresh_plan_notice()
	_refresh_deployment_details()


func _toggle_entry_preview() -> void:
	if _trace_button != null:
		_trace_button.set_pressed_no_signal(false)
	if _reach_button != null:
		_reach_button.set_pressed_no_signal(false)
	_preview_beat = -1
	_show_preview()
	_refresh_target_preview()


func _drop_deployment(index: int, cell: Vector2i) -> void:
	var before: Wooden
	if _contact_result_row != null and not _running and _duel.tick == 0 and _duel.can_deploy(cell):
		before = _duel._copy_opening() as Wooden
	if not simple_deployment and _entry_preview != null and _preview_beat < 0 and not _running and _battle.tick == 0 \
			and not _trace_active() and not _reach_active():
		_entry_preview.set_pressed_no_signal(true)
	super._drop_deployment(index, cell)
	if before != null:
		var plan := (_duel as Wooden).opening_plan()
		if plan.cells != before.opening_plan().cells:
			_before_drop = before
			_accepted_drop_plan = plan


func _select_preview(beat: int) -> void:
	if _entry_preview != null:
		_entry_preview.set_pressed_no_signal(false)
	if _trace_button != null:
		_trace_button.set_pressed_no_signal(false)
	if _reach_button != null:
		_reach_button.set_pressed_no_signal(false)
	super._select_preview(beat)
	_refresh_target_preview()


func _active_preview_row() -> Dictionary:
	return super._active_preview_row() if _detail_previews_visible() else {}


func _select_unit(index: int) -> void:
	super._select_unit(index)
	if simple_deployment and not _detail_previews_visible() and not _running and _duel.tick == 0 \
			and _arrival_actions.is_empty():
		_show_basic_entry()


func _show_basic_entry() -> void:
	var routes := (_duel as Wooden).preview_entry_routes()
	for index in routes.size():
		var steps: Array = routes[index].steps
		routes[index].steps = steps.slice(0, 1) if index == _selected else []
	(_field as WoodenStage).show_entry_routes(routes, [], false)


func _show_preview() -> void:
	if not _arrival_actions.is_empty():
		return
	super._show_preview()
	if _arrival_seen:
		_court_line.hide()
	if _entry_preview == null and _trace_button == null and _reach_button == null:
		return
	var routes: Array[Dictionary] = []
	var approach: Array[Dictionary] = []
	if _entry_preview != null and _entry_preview.button_pressed and _detail_previews_visible():
		routes = (_duel as Wooden).preview_entry_routes()
		if preview_mobile_routes:
			for row: Dictionary in _preview_rows:
				for action: Dictionary in row.actions:
					if _duel.units[action.index].get("advances", false) and (action.type != "hold" or action.has("charge")):
						approach.append(action.merged({"beat": row.beat}))
		if _court_line != null:
			_court_line.set_line("")
		_status.text = "预演 · 前 %d 拍" % Wooden.ROUTE_PREVIEW_BEATS
		if windup_mobile_charge and (_duel as Wooden).rehearsal_layout == "mobile":
			_status.text = "预演 · 前 %d 拍" % _preview_rows.size()
	if _trace_active():
		if _court_line != null:
			_court_line.set_line("")
		_status.text = "预演 · 首击"
	var field := _field as WoodenStage
	if simple_deployment and not _detail_previews_visible():
		_show_basic_entry()
	else:
		field.show_entry_routes(routes, approach)
	var reach := {}
	if _reach_active():
		if _court_line != null:
			_court_line.set_line("")
		_status.text = "木人射界"
		reach = (_duel as Wooden).preview_dummy_reach(inspected_dummy)
	field.show_dummy_reach(reach)
	_set_hint(_deployment_hint(_selected))
	_refresh_deployment_details()


func _after_beat(events: Array[Dictionary]) -> void:
	super._after_beat(events)
	if _duel.outcome.is_empty():
		_set_hint(_form_report())


func _show_result() -> void:
	super._show_result()
	_refresh_contact_result()
	_refresh_pine_guard_result()
	if _charge_result_button != null:
		_first_charge_event = _charge_review_destination(_review_rows, {})
		_charge_result_button.visible = _first_charge_event != Stage.NO_CELL
	if _south_review_button == null:
		return
	for beat in _review_rows.size():
		var first: int = _review_rows[beat].events.find_custom(func(event: Dictionary) -> bool:
			return event.type == "route_block")
		if first >= 0:
			_south_review_event = Vector2i(beat, first)
			_south_review_button.text = "第 %d 拍 · 看南路受阻" % _review_rows[beat].beat
			_south_review_button.show()
			return
	_south_review_event = Stage.NO_CELL
	_south_review_button.hide()


func _show_deployment() -> void:
	super._show_deployment()
	if _charge_result_button != null:
		_first_charge_event = Stage.NO_CELL
		_charge_result_button.hide()


func _open_charge_result() -> void:
	if _first_charge_event == Stage.NO_CELL:
		return
	_reviewing_charge_result = true
	_open_review()
	_select_review_event(_first_charge_event.x, _first_charge_event.y)


func _build_contact_result() -> void:
	_contact_result_row = HBoxContainer.new()
	_contact_result_row.add_theme_constant_override("separation", 8)
	_battle_footer.add_child(_contact_result_row)
	_battle_footer.move_child(_contact_result_row, _hint.get_index() + 1)
	_before_drop_note = _label("", 17, JADE)
	_before_drop_note.name = "WoodenBeforeDropContact"
	_contact_result_row.add_child(_before_drop_note)
	_no_contact_note = _label("本局无人失血", 17, JADE)
	_no_contact_note.name = "WoodenNoContactResult"
	_contact_result_row.add_child(_no_contact_note)
	_contact_result_button = _button("", "WoodenActualContactReview", _open_actual_contact_review)
	_contact_result_button.tooltip_text = "定位本局第一次实际失血的交手。"
	_contact_result_row.add_child(_contact_result_button)
	_contact_result_row.hide()


func _refresh_contact_result() -> void:
	if _contact_result_row == null or _review_rows.is_empty():
		return
	_before_drop_note.visible = _before_drop != null
	if _before_drop != null:
		var estimate := _before_drop.preview_first_ally_damage()
		var summary := "前 %d 拍无人失血" % Wooden.CONTACT_FORECAST_BEATS if estimate.is_empty() else _contact_summary(
			estimate.beat, estimate.target, estimate.before_hp, estimate.after_hp)
		_before_drop_note.text = "试落前推算 · " + summary
	_actual_contact_event = Stage.NO_CELL
	for index in _review_rows.size():
		var row := _review_rows[index]
		var first := Wooden.first_ally_damage_index(row.events, _duel.deploy_count)
		if first >= 0:
			_actual_contact_event = Vector2i(index, first)
			break
	_contact_result_button.text = "实战 · %s · 回看首伤" % _actual_contact_summary()
	_contact_result_button.visible = _actual_contact_event != Stage.NO_CELL
	_no_contact_note.visible = _actual_contact_event == Stage.NO_CELL
	_contact_result_row.show()


func _actual_contact_summary() -> String:
	if _actual_contact_event == Stage.NO_CELL:
		return "本局无人失血"
	var row := _review_rows[_actual_contact_event.x]
	var event: Dictionary = row.events[_actual_contact_event.y]
	var before: int = row.before[event.target].hp
	return _contact_summary(row.beat, event.target, before, before - int(event.damage))


func _contact_summary(beat: int, target: int, before: int, after: int) -> String:
	return "第 %d 拍 %s %d→%d" % [beat, _duel.units[target].short_name, before, after]


func _open_actual_contact_review() -> void:
	if _actual_contact_event == Stage.NO_CELL:
		return
	_reviewing_actual_contact = true
	_open_review()
	_select_review_event(_actual_contact_event.x, _actual_contact_event.y)


func _close_review() -> void:
	super._close_review()
	if _reviewing_charge_result:
		_reviewing_charge_result = false
		_charge_result_button.grab_focus()
	if _reviewing_actual_contact:
		_reviewing_actual_contact = false
		_contact_result_button.grab_focus()


func _refresh_pine_guard_result() -> void:
	if _pine_guard_button == null or _duel.first_form_used != PINE_FORM:
		return
	for index in _review_rows.size():
		var row := _review_rows[index]
		var pine_started := false
		for action_index in row.events.size():
			var action: Dictionary = row.events[action_index]
			if action.index == 0 and action.get("form") == _duel.form(PINE_FORM).label and action.get("guard_after", false):
				pine_started = true
			elif pine_started and action.target == 0 and action.get("guarded", 0) > 0:
				_pine_guard_event = Vector2i(index, action_index)
				_pine_guard_button.text = "第 %d 拍 · 看松风守势" % row.beat
				_pine_guard_button.show()
				return


func _open_pine_guard_review() -> void:
	if _pine_guard_event != Stage.NO_CELL:
		_open_review()
		_select_review_event(_pine_guard_event.x, _pine_guard_event.y)


func _open_south_block_review() -> void:
	if _south_review_event == Stage.NO_CELL:
		return
	_open_review()
	_select_review_event(_south_review_event.x, _south_review_event.y)


func _set_reviewing(reviewing: bool) -> void:
	super._set_reviewing(reviewing)
	if _charge_result_button != null:
		_charge_result_button.visible = not reviewing and _first_charge_event != Stage.NO_CELL
	if _south_review_button != null:
		_south_review_button.visible = not reviewing and _south_review_event != Stage.NO_CELL
	if _pine_guard_button != null:
		_pine_guard_button.visible = not reviewing and _pine_guard_event != Stage.NO_CELL


func _form_report() -> String:
	var arena := _duel as Wooden
	var routing := arena.route_summary()
	var opening := super._form_report()
	var report := opening if routing.is_empty() else routing + "\n" + opening
	var cover := arena.cover_summary()
	if not cover.is_empty():
		report = cover + "\n" + report
	if enable_opening_target and not arena.opening_hit.is_empty():
		return "首击 · " + _opening_hit_line(arena.opening_hit) + "\n" + report
	return report


func _court_result_line() -> String:
	var arena := _duel as Wooden
	if arena.outcome == "胜":
		if arena.broken_by == "砚秋" and "听岚" in arena.south_crossings:
			return "split_victory"
		if arena.broken_by == "听岚" and "砚秋" in arena.south_crossings:
			return "reverse_victory"
	return super._court_result_line()


func _switch_route(index: int) -> void:
	var arena := _duel as Wooden
	if not _running and arena.set_south_route(index, not arena.is_south_route(index)):
		_update_routes()
		_refresh_preview()


func _swap_split_routes() -> void:
	_choose_jiang_route(not (_duel as Wooden).is_south_route(0))


func _barricade_route_label(arena: Wooden) -> String:
	for u_var: Variant in arena.units:
		if u_var is Dictionary:
			var u := u_var as Dictionary
			if bool(u.get("cargo", false)):
				var bname := str(u.get("name", ""))
				if "货箱" in bname or "木匣" in bname:
					return "中路破箱"
				if "石栏" in bname or "木栏" in bname:
					return "中路破栏"
				if "石台" in bname:
					return "中路破台"
				if "牌坊" in bname:
					return "中路破坊"
				break
	return "中路破栅"


func _update_routes() -> void:
	var arena := _duel as Wooden
	var mid_label := _barricade_route_label(arena)
	for index in _routes.size():
		var button := _routes[index]
		button.disabled = _running or arena.tick > 0
		button.text = "%s · %s" % [arena.units[index].short_name, "走南路" if arena.is_south_route(index) else mid_label]
	if _route_assignment != null:
		_route_assignment.visible = not _running and arena.tick == 0
		var assignments: PackedStringArray = []
		for route: Button in _routes:
			assignments.append(route.text)
		_route_assignment.text = "    ".join(assignments)
		if show_form_in_summary:
			_route_assignment.text += "    ·    起手 %s" % arena.form(arena.chosen).label
	if _split_routes_button != null:
		_split_routes_button.visible = _routes.size() >= 2
		if _routes.size() >= 2:
			_split_routes_button.text = "交换分工" if arena.is_south_route(0) != arena.is_south_route(1) else "改为分路"
	if _cover_button != null:
		_cover_button.disabled = _running or arena.tick > 0 or not arena.cover_available
		_cover_button.set_pressed_no_signal(arena.cover_order)
		_cover_button.tooltip_text = "砚秋首击木人前，听岚靠到邻格，至多挡下 3 点伤害一次。之后按原路线行动。" if arena.cover_available else "先在后山与听岚合练护篓。"
