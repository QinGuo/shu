extends "res://scripts/formation_skirmish/formation_skirmish_view.gd"

signal guard_rehearsal_requested(board: Escort, original: Dictionary)
signal guard_comparison_review_closed

const BridgeStage := preload("res://scripts/formation_skirmish/bridge_formation_stage.gd")
const BridgeRouteStage := preload("res://scripts/formation_skirmish/bridge_route_stage.gd")
const Escort := preload("res://scripts/formation_skirmish/bridge_formation_rules.gd")
const GUARD_ORDERS := ["迎敌", "守篓"]

var _escort: Escort
var stage_script: Script = BridgeStage
var use_tinglan_model := false
var connected_bridgehead := false
var use_bandit_models := false
var articulated_bandit_attacks := false
var enable_guard_order := false
var show_guard_comparison := false
var show_guard_difference_board := false
var show_guard_retreats := false
var compact_bridge_deployment := false
var _order_button: Button
var _guard_comparison: HBoxContainer
var _guard_buttons: Array[Button] = []
var _guard_difference: Label
var _guard_difference_toggle: Button
var _guard_retreat_toggle: Button
var enable_returning_tide := false
var show_push_landings := false
var show_result_highlights := false
var show_cargo_history := false
var enable_guard_rehearsal := false
var show_actual_guard_comparison := false
var show_basket_contact := false
var solid_basket := false
var _opening_buttons: Array[Button] = []
var _opening_comparison: Label
var enable_placement_trial := false
var rehearsal_lineup: Array[Vector2i] = []
var _rehearsal_button: Button
var bridge_hour := ""
var show_bridge_approach := false
var show_bridge_arrival := false
var ask_arrival_order := false
var use_dispatch_order := false
var bridge_aftermath := false
var bridge_retreat_motion := false
var show_deployment_briefing := true
var bridge_grounded_steps := false
var _placement_toggle: Button
var _placement_accept: Button
var _trying_placement := false
var _trial_cell := Vector2i(-1, -1)
var _landed_cover: Label
var _landed_tide: Label
var _result_highlights: HBoxContainer
var _highlight_buttons: Dictionary[String, Button] = {}
var _highlight_events: Dictionary
var _highlight_launcher: Button
var _cargo_history: HBoxContainer
var _cargo_opening: Label
var _cargo_beats: Array[Button] = []
var _cargo_actions := PackedInt32Array()
var _guard_rehearsal_button: Button
var _deployment_details: PanelContainer
var _deployment_details_toggle: Button
var _arrival_actions: Array[Button] = []
var _arrival_hover := -1
var _retreat_events: Dictionary[int, Vector2i] = {}
var _reviewing_guard_comparison := false


func _ready() -> void:
	if not str(court_dialogue.get("opening", "")).is_empty():
		_preview_beat = -1
	super._ready()
	_hint.custom_minimum_size.y = (2 if show_deployment_briefing else 1) * _hint.get_line_height()
	if enable_guard_order and show_guard_comparison:
		_add_guard_comparison()
	elif enable_guard_order:
		var header := _status.get_parent()
		_order_button = _button("", "BridgeGuardOrder", _toggle_guard_order)
		_order_button.toggle_mode = true
		_order_button.tooltip_text = "点击切换。迎敌会靠近敌人，守篓会先就近贴住药篓，敌人进入射程才出手。"
		header.add_child(_order_button)
		header.move_child(_order_button, _status.get_index() - _beat_buttons.size())
		_refresh_guard_order()
	if enable_returning_tide and _escort.knows_returning_tide():
		_add_escort_openings()
	if enable_placement_trial and enable_opening_forecast:
		_add_placement_controls()
	if not rehearsal_lineup.is_empty():
		_add_rehearsal_plan()
	if compact_bridge_deployment:
		_add_deployment_details()
	if focus_battlefield:
		if not live_exchange_cues:
			_landed_cover = _label("", 18, JADE)
			_landed_cover.name = "BridgeLiveCover"
			_landed_cover.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_landed_cover.hide()
			_live_roster.add_child(_landed_cover)
			(_field as BridgeStage).basket_covered.connect(_show_landed_cover)
		if show_push_landings:
			_landed_tide = _label("", 18, JADE)
			_landed_tide.name = "BridgeLiveTide"
			_landed_tide.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_landed_tide.hide()
			_live_roster.add_child(_landed_tide)
			(_field as BridgeStage).returning_tide_displaced.connect(_show_landed_tide)
	_add_preview_picker(_beat_buttons, "守住药篓 %d 拍，或击退两名拦路客" % Escort.HOLD_BEATS)
	if show_result_highlights and enable_battle_review:
		_add_result_highlights()
		if bridge_aftermath:
			for index in _cards.size():
				_cards[index].pressed.connect(_review_retreat.bind(index))
	if enable_guard_rehearsal:
		_guard_rehearsal_button = _button("", "BridgeGuardRehearsal", _request_guard_rehearsal)
		_guard_rehearsal_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_guard_rehearsal_button.tooltip_text = "沿用这场的站位和砚秋起手。演练结束后回到原收场。"
		_battle_footer.add_child(_guard_rehearsal_button)
		_battle_footer.move_child(_guard_rehearsal_button, _hint.get_index() + 1)
		_guard_rehearsal_button.hide()
	if show_bridge_arrival and _court_line != null:
		_add_bridge_arrival_actions()


func _add_bridge_arrival_actions() -> void:
	var question := str(court_dialogue.get("arrival_order", ""))
	var choose_order := ask_arrival_order and enable_guard_order and not question.is_empty()
	if choose_order:
		_court_line.set_line(question)
		_add_bridge_arrival_action("你先迎敌", "BridgeArrivalOrder_0", 0)
		_add_bridge_arrival_action("你守药篓", "BridgeArrivalOrder_1", 1)
	else:
		var caption := "按原阵布阵" if use_dispatch_order else "开始布阵"
		_add_bridge_arrival_action(caption, "BridgeArrivalContinue", -1)
	_set_bridge_arrival(true)
	var focused := int(choose_order and _escort.basket_guard)
	_arrival_actions[focused].grab_focus()
	_refresh_arrival_order()


func _add_bridge_arrival_action(caption: String, id: String, order: int) -> void:
	var button := _button(caption, id, _finish_bridge_arrival.bind(order))
	button.custom_minimum_size.x = 145 if order < 0 else 128
	button.add_theme_stylebox_override("normal", _paper(Color("#345f50"), JADE, 1))
	_court_line.add_action(button)
	_arrival_actions.append(button)
	if _field.has_method("preview_arrival_order"):
		button.mouse_entered.connect(_hover_arrival_order.bind(order))
		button.mouse_exited.connect(_leave_arrival_order.bind(order))
		button.focus_entered.connect(_focus_arrival_order)
		button.focus_exited.connect(_refresh_arrival_order, CONNECT_DEFERRED)


func _hover_arrival_order(order: int) -> void:
	_arrival_hover = order
	_refresh_arrival_order()


func _leave_arrival_order(order: int) -> void:
	if _arrival_hover == order:
		_arrival_hover = -1
		_refresh_arrival_order()


func _focus_arrival_order() -> void:
	_arrival_hover = -1
	_refresh_arrival_order()


func _refresh_arrival_order() -> void:
	if _arrival_actions.is_empty() or not _field.has_method("preview_arrival_order"):
		return
	var order := _arrival_hover
	if order < 0:
		order = int(_escort.basket_guard)
		if _arrival_actions.size() == 2:
			for index in _arrival_actions.size():
				if _arrival_actions[index].has_focus():
					order = index
					break
	_field.call("preview_arrival_order", order)


func _set_bridge_arrival(active: bool) -> void:
	_battle_footer.visible = not active
	for control: Control in [_preview_picker, _deployment_goal, _order_button]:
		if control != null:
			control.visible = not active
	for button: Button in _beat_buttons:
		button.visible = not active and _preview_picker == null
	(_field as BridgeStage).show_arrival(active)
	if active:
		_status.text = "桥头照面"


func _finish_bridge_arrival(order: int) -> void:
	if _arrival_actions.is_empty() or (order >= 0 and not _escort.set_basket_guard(order == 1)):
		return
	var actions := _arrival_actions.duplicate()
	_arrival_actions.clear()
	_arrival_hover = -1
	for button: Button in actions:
		button.hide()
		button.queue_free()
	_set_bridge_arrival(false)
	_refresh_guard_order()
	_set_hint(_deployment_hint(_selected))
	_refresh_preview()
	_cards[_selected].grab_focus()


func _add_deployment_details() -> void:
	var detail_rows: Array[Control] = []
	var opening := _opening_buttons[0] if not _opening_buttons.is_empty() else null
	for button: Button in [opening, _placement_toggle, _rehearsal_button]:
		if button != null and button.get_parent() not in detail_rows:
			detail_rows.append(button.get_parent() as Control)
	if detail_rows.is_empty():
		return
	_deployment_details = PanelContainer.new()
	_deployment_details.name = "BridgeDeploymentDetails"
	_deployment_details.add_theme_stylebox_override("panel", _paper(Color("#29372d"), Color("#58634c"), 1))
	_battle_footer.add_child(_deployment_details)
	_battle_footer.move_child(_deployment_details, _hint.get_index())
	var rows := VBoxContainer.new()
	_deployment_details.add_child(rows)
	for row: Control in detail_rows:
		row.reparent(rows, false)
	_deployment_details_toggle = _button("布阵详情", "BridgeDetailsToggle", _refresh_deployment_details)
	_deployment_details_toggle.toggle_mode = true
	var lineup := _start.get_parent()
	lineup.add_child(_deployment_details_toggle)
	lineup.move_child(_deployment_details_toggle, _start.get_index())
	_refresh_deployment_details()


func _refresh_deployment_details() -> void:
	if _deployment_details_toggle == null:
		return
	var deploying := not _running and _battle.tick == 0
	var expanded := deploying and (_trying_placement or _deployment_details_toggle.button_pressed)
	_deployment_details.visible = expanded
	_deployment_details_toggle.visible = deploying
	_deployment_details_toggle.disabled = _trying_placement
	var label := "布阵详情"
	if not _opening_buttons.is_empty() and _escort.returning_tide_selected:
		label += " · 回澜剑"
	_deployment_details_toggle.text = "收起详情" if expanded else label
	_deployment_details_toggle.tooltip_text = "先确认落位或取消试摆。" if _trying_placement else _hint.text
	_hint.visible = not deploying or expanded


func _live_vitals_indices() -> Array[int]:
	return [Escort.BASKET, 0, 1]


func _live_vitals_icon(index: int) -> Texture2D:
	return (_field as BridgeStage).basket_token if index == Escort.BASKET else super._live_vitals_icon(index)


func _show_landed_cover(fighter: String, amount: int) -> void:
	_landed_cover.text = "%s护篓 · 挡 %d" % [fighter, amount]
	_landed_cover.show()


func _show_landed_tide(fighter: String, beat: int) -> void:
	_landed_tide.text = "第 %d 拍 · %s停手" % [beat, fighter]
	_landed_tide.show()


func _add_escort_openings() -> void:
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	_add_battle_controls(controls)
	controls.add_child(_label("砚秋起手", 17, JADE))
	for index in 2:
		var button := _button(["照常出剑", "回澜剑"][index], "BridgeOpening_%d" % index,
			_select_escort_opening.bind(index == 1))
		button.toggle_mode = true
		controls.add_child(button)
		_opening_buttons.append(button)
	_opening_buttons[1].tooltip_text = "近身使出一次，击退至多两格。被推开的对手本拍停手。"
	if show_push_landings:
		_opening_comparison = _label("", 17, JADE)
		_opening_comparison.name = "BridgeOpeningComparison"
		_opening_comparison.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		controls.add_child(_opening_comparison)
		_refresh_opening_comparison(_escort, false)
	_refresh_escort_opening()


func _refresh_opening_comparison(board: Escort, trying: bool) -> void:
	if _opening_comparison == null:
		return
	var outcomes := board.compare_openings()
	if outcomes.is_empty():
		_opening_comparison.hide()
		return
	var summaries := PackedStringArray()
	for option: Dictionary in outcomes:
		summaries.append("%s %d/%d" % ["守住" if option.won else "失守", option.hp, option.max_hp])
	_opening_comparison.text = "%s · 照常 %s · 回澜 %s" % [
		"试摆收场" if trying else "预判收场", summaries[0], summaries[1]]
	_opening_comparison.show()


func _add_guard_comparison() -> void:
	_guard_comparison = HBoxContainer.new()
	_guard_comparison.name = "BridgeGuardComparison"
	_guard_comparison.add_theme_constant_override("separation", 8)
	_battle_footer.add_child(_guard_comparison)
	_battle_footer.move_child(_guard_comparison, _hint.get_index())
	_guard_comparison.add_child(_label("听岚命令", 17, JADE))
	for index in GUARD_ORDERS.size():
		var button := _button("", "BridgeCompareGuard_%d" % index, _select_guard_order.bind(index == 1))
		button.toggle_mode = true
		_guard_comparison.add_child(button)
		_guard_buttons.append(button)
	_guard_difference = _label("", 17, PAPER)
	_guard_difference.name = "BridgeGuardDifference"
	_guard_difference.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_guard_difference.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_guard_difference.clip_text = true
	_guard_difference.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_guard_comparison.add_child(_guard_difference)
	if show_guard_difference_board:
		_guard_difference_toggle = _button("", "BridgeGuardDifferenceToggle", _show_preview)
		_guard_difference_toggle.toggle_mode = true
		_guard_comparison.add_child(_guard_difference_toggle)
		if show_guard_retreats:
			_guard_retreat_toggle = _button("", "BridgeGuardRetreatToggle", _show_preview)
			_guard_retreat_toggle.toggle_mode = true
			var group := ButtonGroup.new()
			group.allow_unpress = true
			_guard_difference_toggle.button_group = group
			_guard_retreat_toggle.button_group = group
			_guard_comparison.add_child(_guard_retreat_toggle)
	_refresh_guard_comparison(_escort, false)


func _refresh_guard_comparison(board: Escort, trying: bool) -> void:
	if _guard_comparison == null or _running or board.tick != 0:
		return
	var orders := board.compare_guard_orders(show_guard_difference_board)
	for index in orders.size():
		var order := orders[index]
		var health: PackedInt32Array = order.durability
		var outcome := "守住" if order.won else ("失守" if health[-1] == 0 else "撤回")
		var button := _guard_buttons[index]
		button.text = "%s · %s %d/%d" % [GUARD_ORDERS[index], outcome, health[-1], health[0]]
		button.tooltip_text = _guard_order_detail(order)
		if show_guard_retreats:
			button.text += " · " + _retreat_summary(order.retreats)
		button.set_pressed_no_signal(board.basket_guard == (index == 1))
	var beat := _guard_difference_beat(orders)
	_guard_difference.text = ("试摆 · " if trying else "") + _first_guard_difference(orders, beat)
	_guard_difference.tooltip_text = _guard_difference.text
	if _guard_difference_toggle != null:
		_show_guard_difference(orders, beat, trying)


func _show_guard_difference(orders: Array[Dictionary], beat: int, trying: bool) -> void:
	var field := _field as BridgeStage
	var toggle := _guard_difference_toggle
	toggle.visible = beat > 0
	if beat <= 0:
		toggle.set_pressed_no_signal(false)
	else:
		var caption := "看药篓 · 第 %d 拍" if show_guard_retreats else "看第 %d 拍"
		toggle.text = "收起对照" if toggle.button_pressed else caption % beat
	toggle.tooltip_text = "查看药篓耐久首次出现差别时，听岚两种命令的落位和实际推演中的来招。"
	var frame := {}
	if toggle.button_pressed:
		frame = {"beat": beat, "orders": [orders[0].board[beat - 1], orders[1].board[beat - 1]]}
	if _guard_retreat_toggle != null:
		var retreat_beat := _guard_retreat_difference_beat(orders)
		_guard_retreat_toggle.visible = retreat_beat > 0
		if retreat_beat <= 0:
			_guard_retreat_toggle.set_pressed_no_signal(false)
		else:
			_guard_retreat_toggle.text = "收起对照" if _guard_retreat_toggle.button_pressed else ("看退阵 · 第 %d 拍" % retreat_beat)
			if _guard_retreat_toggle.button_pressed:
				frame = _guard_retreat_frame(orders, retreat_beat)
	if frame.is_empty():
		field.show_guard_difference({})
		return
	field.show_guard_difference(frame)
	field.show_opening({})
	if _court_line != null:
		_court_line.hide()
	if _preview_picker != null:
		_preview_picker.text = "切换预演"
	_status.text = ("试摆 · " if trying else "") + "第 %d 拍对照" % frame.beat


func _retreat_summary(retreats: Dictionary) -> String:
	var names := PackedStringArray()
	for index: int in [Escort.JIANG, Escort.TINGLAN]:
		if retreats.has(index):
			names.append(_escort.units[index].short_name)
	return "无人退阵" if names.is_empty() else "、".join(names) + "退阵"


func _guard_retreat_difference_beat(orders: Array[Dictionary]) -> int:
	var beyond_battle := Escort.HOLD_BEATS + 1
	var first := beyond_battle
	for index: int in [Escort.JIANG, Escort.TINGLAN]:
		var meet: int = orders[0].retreats.get(index, {}).get("beat", beyond_battle)
		var guard: int = orders[1].retreats.get(index, {}).get("beat", beyond_battle)
		if meet != guard:
			first = mini(first, mini(meet, guard))
	return first if first <= Escort.HOLD_BEATS else 0


func _guard_retreat_frame(orders: Array[Dictionary], beat: int) -> Dictionary:
	var plans: Array[Dictionary] = []
	for order: Dictionary in orders:
		var hits: Array[Dictionary] = []
		for retreat: Dictionary in order.retreats.values():
			if retreat.beat == beat:
				hits.append(retreat.hit)
		plans.append({"hits": hits, "ended": beat >= order.durability.size()})
	return {"beat": beat, "orders": plans, "retreat": true}


func _guard_order_detail(order: Dictionary) -> String:
	var details := PackedStringArray()
	var retreat: Dictionary = order.raider_retreat
	if not retreat.is_empty():
		details.append("第 %d 拍，%s使拦桥客退阵。" % [retreat.beat, retreat.actor])
	var hit: Dictionary = order.first_hit
	if hit.is_empty():
		details.append("药篓未受击。")
	else:
		var line := "药篓第 %d 拍首次受击，%d→%d。" % [hit.beat, hit.before, hit.after]
		if not hit.cover.is_empty():
			line += "%s挡 %d 点。" % [hit.cover.name, hit.cover.amount]
		details.append(line)
	if show_guard_retreats:
		for index: int in order.retreats:
			details.append("%s第 %d 拍退阵。" % [_escort.units[index].short_name, order.retreats[index].beat])
	return "\n".join(details)


func _guard_difference_beat(orders: Array[Dictionary]) -> int:
	var meet: PackedInt32Array = orders[0].durability
	var guard: PackedInt32Array = orders[1].durability
	for beat in range(1, mini(meet.size(), guard.size())):
		if meet[beat] != guard[beat]:
			return beat
	return 0


func _first_guard_difference(orders: Array[Dictionary], beat: int) -> String:
	var meet: PackedInt32Array = orders[0].durability
	var guard: PackedInt32Array = orders[1].durability
	if beat > 0:
		var line := "第 %d 拍药篓 · 迎敌 %d / 守篓 %d" % [beat, meet[beat], guard[beat]]
		var kept := int(guard[beat] > meet[beat])
		var retreat: Dictionary = orders[kept].raider_retreat
		if not retreat.is_empty() and int(retreat.beat) <= beat and orders[kept].first_hit.is_empty():
			line += " · %s第 %d 拍截住拦桥客" % [retreat.actor, retreat.beat]
		return line
	if meet.size() != guard.size():
		return "%s第 %d 拍先收场" % [GUARD_ORDERS[int(guard.size() < meet.size())], mini(meet.size(), guard.size()) - 1]
	return "药篓耐久逐拍相同"


func _add_placement_controls() -> void:
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	_add_battle_controls(controls)
	_placement_toggle = _button("试摆", "BridgePlacementTrial", _toggle_placement_trial)
	_placement_toggle.tooltip_text = "先看另一个站位的来势，确认后落位。"
	controls.add_child(_placement_toggle)
	_placement_accept = _button("确认落位", "BridgePlacementAccept", _accept_placement)
	controls.add_child(_placement_accept)
	_placement_accept.hide()


func _toggle_placement_trial() -> void:
	_trying_placement = not _trying_placement
	_trial_cell = Vector2i(-1, -1)
	_placement_toggle.text = "取消试摆" if _trying_placement else "试摆"
	_placement_accept.visible = _trying_placement
	_placement_accept.disabled = true
	_start.disabled = _trying_placement
	_set_hint(_deployment_hint(_selected))
	_show_preview()


func _add_rehearsal_plan() -> void:
	var controls: HBoxContainer
	if _placement_toggle == null:
		controls = HBoxContainer.new()
		_add_battle_controls(controls)
	else:
		controls = _placement_toggle.get_parent() as HBoxContainer
	_rehearsal_button = _button("按演练落位", "BridgeUseRehearsal", _apply_rehearsal_plan)
	_rehearsal_button.tooltip_text = "用廊下记下的两人站位。"
	controls.add_child(_rehearsal_button)
	_refresh_rehearsal_button()


func _refresh_rehearsal_button() -> void:
	if _rehearsal_button == null:
		return
	var fits := rehearsal_lineup.size() == _escort.deploy_count and rehearsal_lineup[0] != rehearsal_lineup[1] \
		and rehearsal_lineup.all(_escort.can_deploy)
	if not fits:
		_rehearsal_button.text = "记阵落点被占"
		_rehearsal_button.tooltip_text = "本趟药篓或地形占住了记下的落点。可在当前桥面调整。"
		_rehearsal_button.disabled = true
		return
	var matches := true
	for index in rehearsal_lineup.size():
		if _escort.units[index].cell != rehearsal_lineup[index]:
			matches = false
			break
	_rehearsal_button.text = "与演练站位一致" if matches else "按演练落位"
	_rehearsal_button.disabled = _running or _trying_placement or matches


func _apply_rehearsal_plan() -> void:
	if _running or _trying_placement or not _escort.deploy_lineup(rehearsal_lineup):
		return
	if _preview_beat < 0 and not _preview_rows.is_empty():
		_preview_beat = _preview_rows.size() - 1
	_field.present(_battle, true, _selected)
	_refresh_preview()


func _accept_placement() -> void:
	if not _trying_placement or _trial_cell.x < 0:
		return
	var cell := _trial_cell
	_toggle_placement_trial()
	super._board_click(cell)


func _select_unit(index: int) -> void:
	if _trying_placement and _selected == index:
		_refresh_lineup()
		return
	var previous := _selected
	super._select_unit(index)
	if _trying_placement and previous != _selected:
		_trial_cell = Vector2i(-1, -1)
		_show_preview()


func _board_click(cell: Vector2i) -> void:
	if not _trying_placement:
		var route_field := _field as BridgeRouteStage
		if route_field != null and route_field.select_route(cell):
			_clear_guard_comparison()
			_preview_beat = -1
			_show_preview()
			return
		super._board_click(cell)
		return
	if not _escort.can_deploy(cell):
		return
	_trial_cell = cell if cell != _escort.units[_selected].cell else Vector2i(-1, -1)
	if _preview_beat < 0 and _trial_cell.x >= 0:
		_preview_beat = _preview_rows.size() - 1
	_show_preview()


func _drop_deployment(index: int, cell: Vector2i) -> void:
	if _running or _battle.tick > 0:
		return
	if not show_bridge_approach and not _trying_placement and _preview_beat < 0 and not _preview_rows.is_empty():
		_preview_beat = _preview_rows.size() - 1
	super._drop_deployment(index, cell)


func _select_preview_choice(id: int) -> void:
	if _preview_beat == id - 1 and _clear_guard_comparison():
		_show_preview()
		return
	super._select_preview_choice(id)


func _select_preview(beat: int) -> void:
	if _trying_placement and _trial_cell.x >= 0 and _preview_beat == beat:
		return
	_clear_guard_comparison()
	super._select_preview(beat)


func _clear_guard_comparison() -> bool:
	var cleared := false
	for button: Button in [_guard_difference_toggle, _guard_retreat_toggle]:
		if button != null and button.button_pressed:
			button.set_pressed_no_signal(false)
			cleared = true
	return cleared


func _show_preview() -> void:
	super._show_preview()
	var route_field := _field as BridgeRouteStage
	if route_field != null:
		var comparing := (_guard_difference_toggle != null and _guard_difference_toggle.button_pressed) \
			or (_guard_retreat_toggle != null and _guard_retreat_toggle.button_pressed)
		if _preview_beat >= 0 or _trying_placement or comparing:
			route_field.clear_route()
		else:
			route_field.refresh_route()
	if show_bridge_arrival and _arrival_actions.is_empty() and _court_line != null and _battle.tick == 0:
		_court_line.hide()
	_refresh_deployment_details()
	if show_bridge_approach:
		(_field as BridgeStage).show_approach(_preview_rows if _preview_beat < 0 else [])
	_refresh_rehearsal_button()
	if _preview_picker != null:
		var menu := _preview_picker.get_popup()
		var pending := _trying_placement and _trial_cell.x >= 0
		menu.set_item_disabled(0, pending)
		menu.set_item_tooltip(0, "确认落位或取消试摆后可关闭预演。" if pending else "")
	if _placement_toggle == null:
		_refresh_opening_comparison(_escort, false)
		_refresh_guard_comparison(_escort, false)
		return
	var field := _field as BridgeStage
	var positions: Array[Vector2i] = []
	_placement_accept.disabled = _trial_cell.x < 0
	if _trial_cell.x < 0:
		field.show_placement_trial(positions)
		_refresh_opening_comparison(_escort, false)
		_refresh_guard_comparison(_escort, false)
		return
	for index in _escort.deploy_count:
		positions.append(_escort.units[index].cell)
	var trial := _escort.trial_copy(positions) as Escort
	trial.deploy(_selected, _trial_cell)
	for index in positions.size():
		positions[index] = trial.units[index].cell
	field.show_placement_trial(positions)
	_refresh_opening_comparison(trial, true)
	var rows := trial.opening_forecast()
	var row := rows[mini(_preview_beat, rows.size() - 1)]
	field.show_opening(row)
	_status.text = "药篓 · 已布 %d / 试摆 %d" % [_preview_rows[_preview_beat].after, row.after]
	_refresh_guard_comparison(trial, true)


func _select_escort_opening(returning_tide: bool) -> void:
	if _running or not _escort.choose_returning_tide(returning_tide):
		return
	_refresh_escort_opening()
	_refresh_preview()


func _refresh_escort_opening() -> void:
	for index in _opening_buttons.size():
		var button := _opening_buttons[index]
		button.disabled = _running or _battle.tick > 0
		button.set_pressed_no_signal(_escort.returning_tide_selected == (index == 1))


func setup(escort: Escort) -> void:
	_escort = escort
	_battle = escort


func _reset() -> void:
	_show_deployment()


func _title() -> String:
	return _escort.title


func _new_field() -> Stage:
	var field := stage_script.new() as BridgeStage
	field.use_tinglan_model = use_tinglan_model
	field.connected_bridgehead = connected_bridgehead
	field.use_bandit_models = use_bandit_models
	field.articulated_bandit_attacks = articulated_bandit_attacks
	field.show_push_landings = show_push_landings
	field.show_guard_review = show_result_highlights
	field.preserve_result_facings = bridge_aftermath
	field.show_retreat_motion = bridge_retreat_motion
	field.show_basket_contact = show_basket_contact
	field.solid_basket = solid_basket and staged_exchanges
	field.bridge_hour = bridge_hour
	field.paved_courtyard = show_bridge_approach
	field.grounded_steps = bridge_grounded_steps
	field.subtle_ground_grid = bridge_grounded_steps
	field.compare_bridge_approach = show_bridge_approach and bridge_grounded_steps
	return field


func _leave_label() -> String:
	return "撤回 · 1 时辰"


func _start_label() -> String:
	return "开始护送"


func _deployment_hint(index: int) -> String:
	var hint := "已选%s · 点青格落位；点同伴所在格可交换。" % _battle.units[index].name
	if enable_deployment_drag:
		hint = "已选%s · 点青格落位，也可按住弟子移位。" % _battle.units[index].name
	if _trying_placement:
		hint = "试摆%s · 点青格看另一个站位，确认后落位。" % _battle.units[index].name
	var perks := _escort.update_perks_text()
	if not perks.is_empty():
		hint += "   " + perks
	if _escort.basket_guard:
		hint += "   听岚守篓 · 优先贴邻"
	return _escort.briefing + " 拦桥客会直取药篓。\n" + hint if show_deployment_briefing else hint


func _toggle_guard_order() -> void:
	_select_guard_order(not _escort.basket_guard)


func _select_guard_order(guard: bool) -> void:
	if _running or not _escort.set_basket_guard(guard):
		return
	_refresh_guard_order()
	_set_hint(_deployment_hint(_selected))
	_refresh_preview()


func _refresh_guard_order() -> void:
	if _order_button == null:
		return
	_order_button.text = "听岚 · 守篓" if _escort.basket_guard else "听岚 · 迎敌"
	_order_button.set_pressed_no_signal(_escort.basket_guard)


func _advance_or_reset() -> void:
	if _trying_placement or not _arrival_actions.is_empty():
		return
	if _guard_difference_toggle != null and not _running:
		_clear_guard_comparison()
		(_field as BridgeStage).show_guard_difference({})
	if show_bridge_approach:
		if _battle.outcome.is_empty():
			(_field as BridgeStage).show_approach([])
		else:
			_preview_beat = -1
	if _landed_cover != null and not _running:
		_landed_cover.hide()
	if _landed_tide != null and not _running:
		_landed_tide.hide()
	super._advance_or_reset()
	_refresh_escort_opening()
	if _order_button != null and _running:
		_order_button.hide()
	if _guard_comparison != null and _running:
		_guard_comparison.hide()
	if _placement_toggle != null and _running:
		_placement_toggle.get_parent().hide()
	if _rehearsal_button != null and _running:
		_rehearsal_button.hide()
	_refresh_deployment_details()


func _show_deployment() -> void:
	_retreat_events.clear()
	if show_bridge_approach and bridge_grounded_steps:
		(_field as BridgeStage).reset_approach()
	if _guard_rehearsal_button != null:
		_guard_rehearsal_button.hide()
	if _guard_comparison != null:
		_guard_comparison.show()
	if _result_highlights != null:
		_result_highlights.hide()
		_highlight_events.clear()
		_highlight_launcher = null
	super._show_deployment()
	_refresh_deployment_details()


func _add_result_highlights() -> void:
	_result_highlights = HBoxContainer.new()
	_result_highlights.add_theme_constant_override("separation", 8)
	_battle_footer.add_child(_result_highlights)
	_battle_footer.move_child(_result_highlights, _hint.get_index() + 1)
	if show_cargo_history:
		_cargo_history = HBoxContainer.new()
		_cargo_history.name = "BridgeCargoTimeline"
		_cargo_history.add_theme_constant_override("separation", 6)
		_result_highlights.add_child(_cargo_history)
		_cargo_opening = _label("", 17, JADE)
		_cargo_history.add_child(_cargo_opening)
		for beat in Escort.HOLD_BEATS:
			var button := _button("", "BridgeCargoBeat_%d" % beat, _open_cargo_beat.bind(beat))
			button.add_theme_font_size_override("font_size", 17)
			_cargo_history.add_child(button)
			_cargo_beats.append(button)
	for key: String in ["Basket", "Cover", "Tide"]:
		var button := _button("", "BridgeHighlight" + key, _open_highlight.bind(key))
		_result_highlights.add_child(button)
		_highlight_buttons[key] = button
	_result_highlights.hide()


func _refresh_result_highlights() -> void:
	if _result_highlights == null:
		return
	_highlight_events.clear()
	_retreat_events.clear()
	if _cargo_history != null:
		_cargo_history.visible = not _review_rows.is_empty()
		_cargo_actions.clear()
		for button: Button in _cargo_beats:
			button.hide()
		if not _review_rows.is_empty():
			_cargo_opening.text = "药篓开局 %d" % _review_rows[0].before[Escort.BASKET].hp
	for beat_index in _review_rows.size():
		var row: Dictionary = _review_rows[beat_index]
		var frames := Review.frames(row)
		if _cargo_history != null:
			_set_cargo_beat(beat_index, row, frames)
		for action_index in frames.size():
			var frame := frames[action_index]
			var hit: Dictionary = frame.action
			if hit.type != "hit":
				continue
			if bridge_aftermath and hit.target < _cards.size() and frame.units[hit.target].hp > 0 \
					and hit.damage == frame.units[hit.target].hp:
				_retreat_events[hit.target] = Vector2i(beat_index, action_index)
			var caption := ""
			var key := ""
			if hit.target == Escort.BASKET:
				var hp: int = frame.units[Escort.BASKET].hp
				if hit.damage > 0 and hp == hit.damage:
					key = "Basket"
					caption = "药篓 %d→0" % hp
				elif int(hit.get("cover", {}).get("amount", 0)) > 0:
					key = "Cover"
					caption = "%s挡 %d" % [hit.cover.name, hit.cover.amount]
				elif hit.damage > 0 and not _highlight_events.has("Basket"):
					key = "Basket"
					caption = "药篓 %d→%d" % [hp, hp - hit.damage]
			elif hit.get("effect") == "push":
				key = "Tide"
				caption = "回澜剑"
				var shove: Dictionary = hit.get("push", {})
				if int(shove.get("steps", 0)) > 0:
					caption = "回澜击退 %d 格" % shove.steps
				elif shove.has("blocked_cell"):
					caption = "回澜受阻"
			if not key.is_empty():
				_highlight_events[key] = {"beat": beat_index, "action": action_index,
					"label": "第 %d 拍 · %s" % [row.beat, caption], "detail": frame.title}
	for key: String in _highlight_buttons:
		var button := _highlight_buttons[key]
		var event: Dictionary = _highlight_events.get(key, {})
		button.visible = not event.is_empty() and (key != "Basket" or _cargo_history == null)
		if button.visible:
			button.text = event.label
			button.tooltip_text = event.detail
	_result_highlights.visible = not _highlight_events.is_empty() or (_cargo_history != null and _cargo_history.visible)
	for index: int in _retreat_events:
		var location := _retreat_events[index]
		_cards[index].text = "%s退阵 · 看第 %d 拍" % [_battle.units[index].short_name, _review_rows[location.x].beat]
		_cards[index].disabled = false


func _review_retreat(index: int) -> void:
	if not _retreat_events.has(index):
		return
	var location := _retreat_events[index]
	_review_from_result(_cards[index], location.x, location.y)


func _set_cargo_beat(index: int, row: Dictionary, frames: Array[Dictionary]) -> void:
	var before: int = row.before[Escort.BASKET].hp
	var after: int = row.after[Escort.BASKET].hp
	var action := frames.find_custom(func(frame: Dictionary) -> bool:
		var hit: Dictionary = frame.action
		return (hit.type == "hit" and hit.target == Escort.BASKET
			and frame.units[Escort.BASKET].hp - hit.damage == after))
	_cargo_actions.append(action)
	var button := _cargo_beats[index]
	var value := str(after) if after == before else "%d→%d" % [before, after]
	button.text = "第%d拍 · %s" % [row.beat, value]
	button.tooltip_text = frames[action].title if action >= 0 else "查看这拍的站位和交手"
	if after < before:
		button.add_theme_stylebox_override("normal", _paper(Color("#49372d"), LIVE_HURT, 1))
	else:
		button.remove_theme_stylebox_override("normal")
	button.show()


func _open_cargo_beat(beat: int) -> void:
	if not _running and beat < _cargo_actions.size():
		_review_from_result(_cargo_beats[beat], beat, _cargo_actions[beat])


func _open_highlight(key: String) -> void:
	if _running or not _highlight_events.has(key):
		return
	var event: Dictionary = _highlight_events[key]
	_review_from_result(_highlight_buttons[key], event.beat, event.action)


func _review_from_result(button: Button, beat: int, action: int) -> void:
	_highlight_launcher = button
	_open_review()
	if action < 0:
		_select_review_beat(beat)
	else:
		_select_review_event(beat, action)


func _review_beat_count() -> int:
	var recorded := super._review_beat_count()
	return maxi(recorded, Escort.HOLD_BEATS) if show_result_highlights else recorded


func _close_review() -> void:
	super._close_review()
	if _highlight_launcher != null and _highlight_launcher.is_visible_in_tree():
		_highlight_launcher.grab_focus()
	_highlight_launcher = null
	if _reviewing_guard_comparison:
		_reviewing_guard_comparison = false
		_guard_review_close_button().text = "回到收场"
		guard_comparison_review_closed.emit()


func open_guard_comparison_review(moment: Vector2i) -> void:
	_open_guard_review_moment(moment)
	_reviewing_guard_comparison = true
	_guard_review_close_button().text = "回两局对照"


func _guard_review_close_button() -> Button:
	return _review_footer.find_child("CloseFormationReview", true, false) as Button


func _open_guard_review_moment(moment: Vector2i) -> void:
	_open_review()
	if moment.y >= 0:
		_select_review_event(moment.x, moment.y)
		return
	_select_review_beat(moment.x)
	_review_actions.deselect_all()
	_field.show_review({"units": _review_rows[moment.x].after, "action": {}})
	_refresh_review_replay_button()


func _request_guard_rehearsal() -> void:
	if _running or _battle.outcome.is_empty() or _deploy_cells.size() != _battle.deploy_count:
		return
	var alternate := _escort.trial_copy(_deploy_cells) as Escort
	if not alternate.set_basket_guard(not _escort.basket_guard):
		return
	var cargo: Dictionary = _escort.units[Escort.BASKET]
	var result := {
		"guard": _escort.basket_guard, "won": _escort.outcome == "胜", "hp": cargo.hp, "max_hp": cargo.max_hp,
	}
	if show_actual_guard_comparison:
		result.rows = _review_rows
	guard_rehearsal_requested.emit(alternate, result)


func restore_guard_rehearsal_launcher(audio_enabled: bool) -> void:
	_resume_guard_screen(audio_enabled)
	_guard_rehearsal_button.grab_focus()


func _resume_guard_screen(audio_enabled: bool) -> void:
	show()
	if _audio_toggle != null:
		battle_audio_enabled = audio_enabled
		_field.set_battle_audio_enabled(audio_enabled)
		_refresh_audio_toggle()


func _battle_status() -> String:
	if focus_battlefield and _running:
		return "守篓 · %d/%d 拍" % [_battle.tick, Escort.HOLD_BEATS]
	var cargo: Dictionary = _battle.units[Escort.BASKET]
	return "药篓 %d/%d   ·   %d/%d 拍" % [_field.display_health(Escort.BASKET), cargo.max_hp, _battle.tick, Escort.HOLD_BEATS]


func _running_hint() -> String:
	return "拦桥客直取药篓。拦住去路，或在接药人到来前击退两人。"


func _show_result() -> void:
	_status.text = (_escort.win_text if _battle.outcome == "胜" else _escort.loss_text) + "   ·   " + _battle_status()
	_start.text = "回到街口"
	_leave.text = "回到街口"
	if show_cargo_history:
		_start.text = "交割 · 1时辰" if _battle.outcome == "胜" else "返回街口 · 1时辰"
	var cargo: Dictionary = _battle.units[Escort.BASKET]
	var copy := "药篓保住了。"
	if _battle.outcome == "败":
		copy = "药篓损尽，交割中止。" if cargo.hp == 0 else "两人力竭，交割中止。"
	if _escort.basket_guard:
		copy += "  本场选了守篓。"
	if _escort.pierce_uses > 0:
		copy += "  穿云剑出手 %d 次。" % _escort.pierce_uses
	if _escort.guarded_damage > 0:
		copy += "  首拍调息挡下 %d 点伤害。" % _escort.guarded_damage
	var teamwork: Dictionary = _escort.settlement().teamwork
	if int(teamwork.absorbed) > 0:
		copy += "  护篓挡下 %d 点伤害。" % int(teamwork.absorbed)
	var opening := _escort.returning_tide_report()
	if not opening.is_empty():
		copy += "  " + opening
	_hint.text = copy
	_refresh_result_highlights()
	if _guard_rehearsal_button != null:
		_guard_rehearsal_button.text = "同阵试%s · 免费" % GUARD_ORDERS[int(not _escort.basket_guard)]
		_guard_rehearsal_button.show()


func _after_result() -> void:
	closed.emit()


func _closing_court_line() -> String:
	var endings: Dictionary = court_dialogue.get("endings", {})
	var cargo: Dictionary = _battle.units[Escort.BASKET]
	var key := "intact" if cargo.hp == cargo.max_hp else "worn"
	if _battle.outcome == "败":
		key = "basket_lost" if cargo.hp == 0 else "team_lost"
		if bridge_aftermath and key == "basket_lost":
			var retreated := _escort.allied_retreats()
			if retreated.size() == 1:
				key += "_" + retreated[0]
	else:
		var receipt := _escort.settlement()
		if receipt.teamwork.absorbed > 0:
			key = "tinglan_cover" if receipt.skill_uses.has("tinglan") else "jiang_cover"
		elif int(_escort.returning_tide_hit.get("push", {}).get("steps", 0)) > 0:
			var target: Dictionary = _escort.units[_escort.returning_tide_hit.target]
			if target.id == "ram":
				key = "returning_tide"
		if bridge_aftermath:
			var retreated := _escort.allied_retreats()
			if not retreated.is_empty():
				return str(endings.get(retreated[0] + "_retreat", endings.get(key, "")))
	return str(endings.get(key, ""))
