extends "res://addons/cultivation_mode/painted_town_mode_view.gd"

const TrialRules := preload("res://addons/cultivation_mode/sparring_rules.gd")
const TRIAL_BUTTON := "SwordTrialFromResult"

var _in_trial := false
var _trial: Dictionary = {}
var _aim: Array = []
var _moving := false
var _resolved: Dictionary = {}
var _trial_problem := ""


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	var practice := str(state.last_result.get("action_id", ""))
	if not _current_pack().has("journey_home") or practice not in PRACTICES:
		return
	var button := _make_button("在木人坪试这一式", TRIAL_BUTTON,
		_open_from_result.bind(practice, str(state.run_id), int(state.revision)), not _confirmation.is_empty())
	button.focus_mode = Control.FOCUS_ALL
	parent.add_child(button)
	parent.move_child(button, parent.get_child_count() - 2)


func _open_from_result(practice: String, run_id: String, revision: int) -> void:
	var state := _snapshot()
	if is_instance_valid(_manual) or _input_busy or not _confirmation.is_empty():
		return
	if state.phase != "result" or state.run_id != run_id or int(state.revision) != revision:
		return
	_in_trial = true
	_open_manual_page(practice)
	if not is_instance_valid(_manual):
		_in_trial = false


func _close_manual(restore_focus: bool = true) -> void:
	var came_from_result: bool = _in_trial and is_instance_valid(_manual) and _snapshot().get("phase") == "result"
	_in_trial = false
	_trial.clear()
	_resolved.clear()
	super._close_manual(restore_focus and not came_from_result)
	if restore_focus and came_from_result:
		var button := ui_control(TRIAL_BUTTON)
		if button != null:
			button.grab_focus()


func _select_practice(practice: String) -> void:
	if not _in_trial:
		super._select_practice(practice)
		return
	_practice_id = practice
	_stone = false
	_reset_trial("SwordManual_" + practice)


func _enter_trial() -> void:
	_in_trial = true
	_reset_trial("SwordTrialMove")


func _reset_trial(focus: String) -> void:
	_trial = _examples.make_board(_practice_id, _techniques[_practice_id], _stone)
	_aim = _trial.get("aim", [])
	_moving = false
	_resolved = {}
	_trial_problem = ""
	_draw_manual(focus)


func _toggle_stone() -> void:
	if not _in_trial:
		super._toggle_stone()
		return
	_stone = not _stone
	_reset_trial("SwordManualStone")


func _toggle_move() -> void:
	_moving = not _moving
	_trial_problem = ""
	_draw_manual("SwordTrialMove")


func _trial_cell(cell: Array) -> void:
	var board: TrialRules = _trial.rules
	var actor_id: String = _trial.actor_id
	_trial_problem = ""
	if _moving:
		var moved := board.move_unit(actor_id, cell)
		if moved.ok:
			_moving = false
			_aim = []
		else:
			_trial_problem = moved.reason
	else:
		_aim = cell
		var checked := board.preview(actor_id, _techniques[_practice_id].id, cell)
		if not checked.ok:
			_trial_problem = checked.reason.replace("敌人", "木人")
	_draw_manual("SwordTrialCell_%d_%d" % cell)


func _try_turn() -> void:
	var board: TrialRules = _trial.rules
	var actor_id: String = _trial.actor_id
	var skill_id: String = _techniques[_practice_id].id
	var preview := _examples.describe(_trial, skill_id, _aim)
	if _moving or not _resolved.is_empty() or preview.is_empty():
		return
	var hp_before := int(board.unit(actor_id).hp)
	var move := board.use_skill(actor_id, skill_id, _aim)
	if not move.ok:
		return
	if board.state.phase == "player":
		board.end_round()
	_resolved = preview
	_resolved.board = board.snapshot()
	_resolved.events = move.events
	_resolved.after = hp_before - int(board.unit(actor_id).hp)
	_draw_manual("SwordTrialReset")


func _manual_example(skill: Dictionary) -> Dictionary:
	if not _in_trial or _trial.is_empty():
		return super._manual_example(skill)
	if not _resolved.is_empty():
		return _resolved
	var board: TrialRules = _trial.rules
	var example := _examples.describe(_trial, skill.id, _aim)
	if example.is_empty():
		example = {"size": _trial.size, "stone": _trial.stone, "board": board.snapshot(),
			"cells": [], "events": [], "damage_by_target": {}}
	example["reachable"] = board.reachable(_trial.actor_id)
	var threats := []
	for plan: Dictionary in example.board.plans:
		for cell: Array in plan.cells:
			if not cell in threats:
				threats.append(cell)
	example["threats"] = threats
	return example


func _diagram(example: Dictionary) -> Control:
	if not _in_trial or _trial.is_empty():
		var section := super._diagram(example)
		if not example.is_empty():
			var open := _make_button("在木人坪试招", "SwordTrialOpen", _enter_trial)
			open.focus_mode = Control.FOCUS_ALL
			section.add_child(open)
		return section

	var section := VBoxContainer.new()
	section.custom_minimum_size.x = 375
	section.add_theme_constant_override("separation", 8)
	section.add_child(_make_label("木人坪", 18, TEAL, false))
	section.add_child(_board_grid(example))
	if _resolved.is_empty():
		section.add_child(_make_label("朱线标来势，金框标剑路。", 14, MUTED_INK, false))
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 6)
	section.add_child(controls)
	controls.add_child(_make_button("选目标" if _moving else "移步", "SwordTrialMove", _toggle_move,
		not _resolved.is_empty() or (not _moving and example.reachable.is_empty())))
	controls.add_child(_make_button("出招", "SwordTrialCast", _try_turn,
		_moving or not _resolved.is_empty() or example.cells.is_empty()))
	controls.add_child(_make_button("复位", "SwordTrialReset", _reset_trial.bind("SwordTrialMove")))
	if _trial.has_stone:
		controls.add_child(_make_button("移开山石" if _stone else "放置山石", "SwordManualStone", _toggle_stone))
	for button: Button in controls.get_children():
		button.focus_mode = Control.FOCUS_ALL
	return section


func _diagram_tile(example: Dictionary, cell: Array) -> Control:
	var tile := super._diagram_tile(example, cell)
	if not _in_trial or _trial.is_empty():
		return tile
	if not _resolved.is_empty():
		var label := tile.get_node("SwordManualCell_%d_%d_label" % cell) as Label
		for unit: Dictionary in example.board.units:
			if cell == unit.pos and label != null:
				label.text = "%s\n%d/%d" % ["砚秋" if unit.team == "player" else "木人", int(unit.hp), int(unit.max_hp)]
		return tile
	var board: TrialRules = _trial.rules
	var eligible := false
	if _moving:
		eligible = cell in example.reachable
	else:
		eligible = board.preview(_trial.actor_id, _techniques[_practice_id].id, cell).ok
	var button := _make_button("", "SwordTrialCell_%d_%d" % cell, _trial_cell.bind(cell))
	button.custom_minimum_size = Vector2.ZERO
	button.focus_mode = Control.FOCUS_ALL if eligible else Control.FOCUS_NONE
	button.tooltip_text = "%s（%d，%d）" % ["移步" if _moving else "试招目标", int(cell[0]) + 1, int(cell[1]) + 1]
	var clear := Color(0, 0, 0, 0)
	var outline := clear
	if _aim == cell:
		outline = CINNABAR
	elif eligible:
		outline = TEAL
	var fill := Color("#7fba9c47") if _moving and eligible else clear
	button.add_theme_stylebox_override("normal", _panel_style(fill, outline, 4, 2, 0))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#fbf1c75a"), TEAL, 4, 2, 0))
	button.add_theme_stylebox_override("pressed", _panel_style(fill, CINNABAR, 4, 2, 0))
	tile.add_child(button)
	if cell in example.threats:
		var danger := ColorRect.new()
		danger.mouse_filter = Control.MOUSE_FILTER_IGNORE
		danger.color = Color("#ab5947")
		danger.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		danger.offset_left = 5
		danger.offset_right = -5
		danger.offset_top = -5
		danger.offset_bottom = -2
		button.add_child(danger)
	return tile


func _manual_detail(skill: Dictionary, example: Dictionary, state: Dictionary) -> Control:
	if not _in_trial or _trial.is_empty():
		return super._manual_detail(skill, example, state)
	var detail := VBoxContainer.new()
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("separation", 12)
	detail.add_child(_make_label(str(skill.label), 26, INK, false, "SwordTrialTitle"))
	detail.add_child(_make_label(str(skill.description), 18, INK, true))
	var help := "可先移步，也可直接选格出招。"
	if _moving:
		help = "点青框移步，再挑出剑的方向或目标。"
	elif not _resolved.is_empty():
		help = "这一回合已试完。格中显示剩余气血。"
	detail.add_child(_make_label(help, 16, MUTED_INK, true, "SwordTrialHelp"))
	var effect := _trial_problem
	if example.has("incoming"):
		effect = _example_effect(example, _resolved.is_empty())
		if not _resolved.is_empty():
			effect += "\n砚秋气血 %d/%d" % [example.board.units[0].hp, example.board.units[0].max_hp]
		elif example.incoming == example.after:
			effect += "\n预计受伤 %d" % example.after
	if not effect.is_empty():
		detail.add_child(_make_label(effect, 17, CINNABAR if not _trial_problem.is_empty() else TEAL, true, "SwordTrialEffect"))
	detail.add_child(_make_label("试招免费。正式交手使用已习剑法。", 15, MUTED_INK, true))
	return detail
