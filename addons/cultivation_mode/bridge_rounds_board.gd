extends "res://addons/cultivation_mode/touch_tactical_board.gd"

var _rounds: Array[Dictionary] = []
var _round_start: Dictionary = {}
var _round_events: Array = []
var _ledger_button: Button
var _ledger: ColorRect


func _build() -> void:
	super._build()
	_ledger_button = _button("回合复盘", _open_ledger)
	_ledger_button.custom_minimum_size.x = 126
	_ledger_button.focus_mode = Control.FOCUS_ALL
	var header := _leave.get_parent()
	header.add_child(_ledger_button)
	header.move_child(_ledger_button, _leave.get_index())


func _sync() -> void:
	super._sync()
	_ledger_button.visible = not _rounds.is_empty()
	_ledger_button.disabled = false


func _apply(result: Dictionary) -> void:
	if result.ok:
		_remember_round(result)
	super._apply(result)
	_ledger_button.disabled = _playback.is_playing()


func _remember_round(result: Dictionary) -> void:
	if _round_start.is_empty():
		_round_start = _settled_board
	_round_events.append_array(result.get("events", []))
	if result.has("resolved_round") or _battle.state.phase != "player":
		_rounds.append({"round": int(_round_start.round), "before": _round_start,
			"after": _battle.snapshot(), "events": _round_events})
		_round_start = {}
		_round_events = []


func ui_control(id: String) -> Control:
	if id == "BridgeReviewButton":
		return _ledger_button
	if is_instance_valid(_ledger):
		return _ledger.find_child(id, true, false) as Control
	return super.ui_control(id)


func _input(event: InputEvent) -> void:
	if not is_instance_valid(_ledger):
		super._input(event)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_close_ledger()
		get_viewport().set_input_as_handled()


func _open_ledger() -> void:
	if _playback.is_playing() or _rounds.is_empty():
		return
	if not _pending.is_empty():
		_cancel_pending()
	_show_round(_rounds.size() - 1)


func _show_round(index: int) -> void:
	_close_ledger(false)
	var row: Dictionary = _rounds[index]
	_ledger = ColorRect.new()
	_ledger.color = Color("#20342ee8")
	_ledger.mouse_filter = Control.MOUSE_FILTER_STOP
	_ledger.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_ledger)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ledger.add_child(center)
	var panel := PanelContainer.new()
	panel.name = "BridgeReviewPanel"
	panel.custom_minimum_size.x = 842
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#f4ebd8")
	style.border_color = JADE
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_content_margin(side, 22)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 11)
	panel.add_child(page)
	var header := HBoxContainer.new()
	page.add_child(header)
	var title := _label(_review_title(), 26, INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := _review_button("合上复盘", "BridgeReviewClose", _close_ledger)
	close.custom_minimum_size.x = 104
	header.add_child(close)
	var rounds := HBoxContainer.new()
	rounds.add_theme_constant_override("separation", 8)
	page.add_child(rounds)
	for number: int in _rounds.size():
		var button := _review_button("第 %d 回合" % _rounds[number].round,
			"BridgeReviewRound%d" % (number + 1), _show_round.bind(number))
		button.disabled = number == index
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if number == index:
			_tone(button, Color("#c6d8c8"), JADE, 2)
		rounds.add_child(button)
	_add_round_outcome(page, row)
	var replay := _review_button("重看这一回合", "BridgeReviewReplay", _replay_round.bind(index))
	replay.disabled = not row.events.any(func(event: Dictionary) -> bool: return BattlePlayback.DURATIONS.has(event.type))
	page.add_child(replay)
	close.grab_focus()


func _review_title() -> String:
	return "石桥复盘"


func _add_round_outcome(page: VBoxContainer, row: Dictionary) -> void:
	var before: Dictionary = row.before
	var after: Dictionary = row.after
	var totals := PackedStringArray()
	var names := {}
	if not before.objective.is_empty():
		var goal: String = before.objective.name
		totals.append("%s耐久 %d → %d" % [goal, int(before.objective.hp), int(after.objective.hp)])
		names["objective"] = goal
	for barricade: Dictionary in before.barricades:
		names[barricade.id] = barricade.name
	var allies := []
	for index: int in before.units.size():
		var unit: Dictionary = before.units[index]
		names[unit.id] = unit.name
		if unit.team == "player":
			allies.append(unit.id)
			totals.append("%s %d → %d" % [unit.name, int(unit.hp), int(after.units[index].hp)])
	var stats := _label("     ".join(totals), 20, INK)
	stats.name = "BridgeReviewTotals"
	page.add_child(stats)
	var entries := PackedStringArray()
	for event: Dictionary in row.events:
		var actor := str(names.get(event.unit_id, ""))
		var target := str(names.get(event.get("target_id", ""), ""))
		match event.type:
			"damage":
				if event.has("absorbed"):
					entries.append("护篓挡下 %d 点" % int(event.absorbed))
				if detailed_status and event.has("guard_absorbed"):
					entries.append("%s守势挡下 %d 点" % [target, int(event.guard_absorbed)])
				if int(event.amount) > 0:
					entries.append("%s击中%s · −%d" % [actor, target, int(event.amount)])
			"barricade_damage":
				entries.append("%s击中%s · −%d" % [actor, target, int(event.amount)])
			"move":
				if event.unit_id in allies:
					entries.append("%s移至第 %d 列第 %d 行" % [actor, int(event.to[0]) + 1, int(event.to[1]) + 1])
			"guard":
				entries.append("%s贯通换式，随剑入守势" % actor if event.get("source") == "varied_forms" else "%s进入守势" % actor)
			"familiar_step":
				entries.append("%s借熟招收势，可再移一步" % actor)
			"cover":
				entries.append("%s贴近%s护持" % [actor, target])
			"repair":
				entries.append("%s收紧绳结 · %s +%d" % [actor, target, int(event.amount)])
			"interrupt":
				entries.append("%s截住%s的来势" % [actor, target])
			"check_step":
				entries.append("%s识破%s的走位，%s留在原地出招" % [actor, target, target])
			"push":
				if int(event.amount) > 0:
					entries.append("%s将%s击退 %d 格" % [actor, target, int(event.amount)])
			"swap":
				entries.append("%s与%s换位" % [actor, target])
	if entries.is_empty():
		entries.append("本回合无人受击。")
	var history := _label("\n".join(entries), 18, INK)
	history.name = "BridgeReviewEvents"
	if entries.size() <= 8:
		page.add_child(history)
	else:
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.custom_minimum_size.y = 265
		history.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		page.add_child(scroll)
		scroll.add_child(history)


func _review_button(text: String, id: String, callback: Callable) -> Button:
	var button := _button(text, callback)
	button.name = id
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_color_override("font_focus_color", INK)
	return button


func _close_ledger(restore_focus: bool = true) -> void:
	if not is_instance_valid(_ledger):
		return
	_ledger.hide()
	_ledger.queue_free()
	_ledger = null
	if restore_focus:
		_ledger_button.grab_focus()


func _replay_round(index: int) -> void:
	var row: Dictionary = _rounds[index]
	_close_ledger(false)
	if _play_events(row.before, row.events):
		_headline.text = "重看第 %d 回合" % row.round
		_log.text = ""
		_ledger_button.disabled = true
		_review_toggle.disabled = true
