extends Control

signal return_requested

const Rules = preload("res://addons/cultivation_mode/sparring_rules.gd")
const BACKDROP = preload("res://assets/art/back_mountain_training/far.png")
const BRIDGE_BACKDROP = preload("res://assets/art/shanxia_town/route-sketch.png")
const PAPER := Color("#efe5cf")
const INK := Color("#2f352f")
const JADE := Color("#577769")
const GOLD := Color("#b48c45")
const RUST := Color("#a05245")

var detailed_status := false
var _battle: Rules
var _presentation: Dictionary = {}
var _units := {}
var _tiles := {}
var _actions := {}
var _selected := "jiang"
var _action := "move"
var _headline: Label
var _objective: Label
var _feedback: Label
var _log: Label
var _end: Button
var _leave: Button
var _skill_by_id := {}
var _hover_cells: Array = []
var _hover_landing: Array = []
var _grid: GridContainer
var _sidebar: VBoxContainer
var _art: TextureRect
var _art_shade: ColorRect
var _legend: Label


func setup(battle: Rules) -> void:
	_battle = battle
	_presentation = battle.definition.get("presentation", {})
	for skill: Dictionary in battle.definition.skills:
		_skill_by_id[skill.id] = skill
	_build()
	_sync()


func ui_control(id: String) -> Control:
	if id == "SparringEnd":
		return _end
	if id == "SparringLeave":
		return _leave
	if id == "SparringGoal":
		return _objective
	return _tiles.get(id, _units.get(id, _actions.get(id))) as Control


func show_error(message: String) -> void:
	_feedback.text = message


func _build() -> void:
	_art = TextureRect.new()
	_art.texture = BACKDROP if _presentation.is_empty() or _battle.state.objective.is_empty() else BRIDGE_BACKDROP
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_art)
	_art_shade = ColorRect.new()
	_art_shade.color = Color("#20342eee")
	_art_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_art_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_art_shade)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 28)
	add_child(margin)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 14)
	margin.add_child(page)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	page.add_child(header)
	_headline = _label("", 29, PAPER)
	_headline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_headline)
	_leave = _button("收剑离场", _leave_battle)
	_leave.custom_minimum_size.x = 164
	header.add_child(_leave)
	_objective = _label("", 19, PAPER)
	page.add_child(_objective)

	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 18)
	page.add_child(row)
	_grid = GridContainer.new()
	_grid.columns = int(_battle.definition.width)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 5)
	_grid.add_theme_constant_override("v_separation", 5)
	row.add_child(_grid)
	for y in int(_battle.definition.height):
		for x in _grid.columns:
			var tile: Array = [x, y]
			var button := _button("", _choose_tile.bind(tile))
			button.clip_text = true
			button.size_flags_vertical = Control.SIZE_EXPAND_FILL
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.mouse_entered.connect(_preview_tile.bind(tile))
			button.mouse_exited.connect(_clear_preview)
			_tiles[_key(tile)] = button
			_grid.add_child(button)

	_sidebar = VBoxContainer.new()
	_sidebar.custom_minimum_size.x = 282
	_sidebar.add_theme_constant_override("separation", 8)
	row.add_child(_sidebar)
	for member: Dictionary in _battle.snapshot().units:
		if member.team == "player":
			var button := _button(member.name, _select_unit.bind(member.id))
			_units[member.id] = button
			_sidebar.add_child(button)
	var tactics := GridContainer.new()
	tactics.columns = 2
	tactics.add_theme_constant_override("h_separation", 6)
	tactics.add_theme_constant_override("v_separation", 6)
	_sidebar.add_child(tactics)
	_actions["move"] = _button("移动", _select_action.bind("move"))
	tactics.add_child(_actions.move)
	for skill: Dictionary in _battle.definition.skills:
		var button := _button(skill.label, _select_action.bind(skill.id))
		button.tooltip_text = skill.description
		_actions[skill.id] = button
		tactics.add_child(button)
	for button: Button in _actions.values():
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_feedback = _label("", 16, PAPER)
	_sidebar.add_child(_feedback)
	_log = _label("", 15, Color("#c8d1bb"))
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_sidebar.add_child(_log)
	_end = _button("结束回合", _advance)
	_sidebar.add_child(_end)
	_legend = _label("青色为可移动格，金框标出命中格与击退落点，朱色为对手将攻击的格。", 16, PAPER)
	page.add_child(_legend)


func _sync() -> void:
	var state: Dictionary = _battle.snapshot()
	var playing: bool = state.phase == "player"
	var actor: Dictionary = _battle.unit(_selected)
	if actor.hp <= 0:
		for member: Dictionary in state.units:
			if member.team == "player" and member.hp > 0:
				_selected = member.id
				actor = member
				break
	var title: String = _presentation.get("title", "后山试剑")
	var detail := "第 %d / %d 回合" % [state.round, _battle.round_limit()]
	if not playing:
		detail = _presentation.get("win", "护篓成功") if state.phase == "won" else _presentation.get("loss", "演练结束")
	_headline.text = "%s  ·  %s" % [title, detail]
	_sync_objective(state)
	_leave.text = _presentation.get("exit", "收剑离场") if playing else _presentation.get("return", "收下回报")
	_end.disabled = not playing
	for id: String in _units:
		var member: Dictionary = _battle.unit(id)
		var button: Button = _units[id]
		var readiness := ("已出招" if member.acted else "可出招") + (" · 已移动" if member.moved else "") if playing else "已收势"
		if playing and member.get("familiar_step", false):
			readiness += " · 可再走一格"
		if detailed_status and playing and member.hp > 0:
			var distance := _battle.remaining_move_range(id)
			var movement := "可移%d格" % distance if distance > 0 else "已移步"
			readiness = movement + (" · 已出招" if member.acted else " · 可出招")
			for status: String in _ally_status(member, int(state.round)):
				readiness += " · " + status
		button.text = "%s · %d/%d\n%s" % [member.name, member.hp, member.max_hp, readiness]
		button.disabled = not playing or member.hp <= 0
		_tone(button, Color("#cbdcca") if id == _selected else PAPER, JADE)
	for id: String in _actions:
		var button: Button = _actions[id]
		var spent: bool = id in actor.get("spent_skills", [])
		var teamwork_spent: bool = state.get("teamwork_spent", false) and id in ["cover", "swap"]
		button.disabled = not playing or (actor.moved if id == "move" else actor.acted or id not in actor.skills or spent or teamwork_spent)
		_tone(button, Color("#cbdcca") if id == _action else PAPER, JADE)
		var requirement: Dictionary = _battle.definition.get("training_requirements", {}).get(id, {})
		if requirement.is_empty():
			continue
		var trainee := _battle.unit(requirement.actor)
		if actor.id != trainee.id:
			button.tooltip_text = "由%s施展。" % trainee.name
		elif teamwork_spent:
			button.tooltip_text = "全队这轮已经用过一次换位或护篓。"
		elif spent:
			button.tooltip_text = "这场已经用过。"
		elif id in actor.skills:
			button.tooltip_text = str(_skill_by_id[id].description)
		else:
			button.tooltip_text = "完成「%s」后可用。" % requirement.label
	var lines: Array = state.log.slice(maxi(0, state.log.size() - 3))
	_log.text = "\n".join(lines)
	_sync_tiles(state)


func _ally_status(member: Dictionary, round_number: int) -> PackedStringArray:
	var statuses := PackedStringArray()
	if member.guarded:
		var opening := round_number == 1 and bool(member.get("opening_guard", false))
		statuses.append(str(member.get("opening_guard_label", "定桩")) if opening else "守势")
	if member.get("familiar_step", false):
		statuses.append("熟招")
	elif not member.moved and round_number == 1 and int(member.get("opening_steps", 0)) > 0:
		statuses.append("活步")
	return statuses


func _sync_objective(state: Dictionary) -> void:
	var goal: String = _presentation.get("goal", "守住药篓两回合，或让木人全数停下")
	_objective.text = goal
	if not state.objective.is_empty():
		_objective.text += "    %s耐久 %d / %d" % [state.objective.name, state.objective.hp, state.objective.max_hp]
		if state.objective.has("cover"):
			_objective.text += " · 首击减 %d" % state.objective.cover


func _sync_tiles(state: Dictionary) -> void:
	var danger: Array = []
	for plan: Dictionary in state.plans:
		for cell: Array in plan.cells:
			danger.append(cell)
	var barricades := {}
	for barricade: Dictionary in state.barricades:
		if int(barricade.hp) > 0:
			barricades[_key(barricade.pos)] = barricade
	var reachable := _battle.reachable(_selected) if _action == "move" else []
	for y in int(_battle.definition.height):
		for x in int(_battle.definition.width):
			var tile: Array = [x, y]
			var tile_key := _key(tile)
			var button: Button = _tiles[tile_key]
			var threatened: bool = tile in danger and state.phase == "player"
			var tone := Color("#dab6a0") if threatened else Color("#e3dbc6")
			var edge := RUST if threatened else Color("#88998a")
			var text := "险" if threatened else ""
			if tile in reachable and not threatened:
				tone = Color("#c3d4bd")
			if tile in _battle.definition.obstacles:
				text = _presentation.get("obstacle", "山石")
				tone = Color("#bcbfb0")
			elif barricades.has(tile_key):
				var barricade: Dictionary = barricades[tile_key]
				text = "%s\n%d / %d" % [barricade.name, barricade.hp, barricade.max_hp]
				tone = Color("#c9ae85")
				edge = RUST
			elif tile == state.objective.get("pos", []):
				text = "%s\n%d / %d" % [state.objective.name, state.objective.hp, state.objective.max_hp]
				edge = GOLD
			for member: Dictionary in state.units:
				if member.pos == tile and member.hp > 0:
					text = "%s\n%d / %d" % [member.name, member.hp, member.max_hp]
					if not threatened:
						tone = Color("#a9c5ad") if member.team == "player" else Color("#c79a85")
					if member.id == _selected:
						edge = JADE
					break
			var outlined: bool = tile in _hover_cells or tile == _hover_landing
			if outlined:
				edge = GOLD
			if tile == _hover_landing:
				text = "击退落点"
			button.text = text
			button.disabled = state.phase != "player"
			_tone(button, tone, edge, 3 if outlined else 1)


func _select_unit(id: String) -> void:
	_selected = id
	_action = "move"
	_hover_cells.clear()
	_hover_landing.clear()
	_feedback.text = "先移动或选择招式。"
	_sync()


func _select_action(id: String) -> void:
	_action = id
	_hover_cells.clear()
	_hover_landing.clear()
	if id == "guard":
		_apply(_battle.use_skill(_selected, id, []))
		return
	_feedback.text = "选择落脚格。" if id == "move" else str(_skill_by_id[id].description)
	_sync()


func _choose_tile(tile: Array) -> void:
	if _skill_by_id.get(_action, {}).get("effect") == "swap":
		var swap := _battle.use_skill(_selected, _action, tile)
		if swap.ok:
			_action = "move"
		_apply(swap)
		return
	for member: Dictionary in _battle.snapshot().units:
		if member.team == "player" and member.pos == tile and member.hp > 0 and member.id != _selected:
			_select_unit(member.id)
			return
	if _action == "move":
		var result := _battle.move_unit(_selected, tile)
		if result.ok:
			_action = "strike"
		_apply(result)
	else:
		_apply(_battle.use_skill(_selected, _action, tile))


func _preview_tile(tile: Array) -> void:
	if _action != "move":
		var preview := _battle.preview(_selected, _action, tile)
		_hover_cells = preview.cells if preview.ok else []
		_hover_landing = preview.push_to if preview.ok and preview.push_to != tile else []
		_sync_tiles(_battle.snapshot())


func _clear_preview() -> void:
	if not _hover_cells.is_empty():
		_hover_cells.clear()
		_hover_landing.clear()
		_sync_tiles(_battle.snapshot())


func _advance() -> void:
	_action = "move"
	_apply(_battle.end_round())


func _leave_battle() -> void:
	if _battle.snapshot().phase == "player":
		_apply(_battle.abandon())
	return_requested.emit()


func _apply(result: Dictionary) -> void:
	_hover_cells.clear()
	_hover_landing.clear()
	_feedback.text = str(result.reason) if not result.ok else ""
	_sync()


func _key(tile: Array) -> String:
	return "%d,%d" % tile


func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 45
	if callback.is_valid():
		button.pressed.connect(callback)
	for state: String in ["", "_hover", "_pressed", "_disabled"]:
		button.add_theme_color_override("font" + state + "_color", INK)
	_tone(button, PAPER, JADE)
	return button


func _tone(button: Button, color: Color, edge: Color, width: int = 1) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = edge
	style.set_border_width_all(width)
	style.set_corner_radius_all(4)
	button.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = color.lightened(0.13)
	hover.border_color = GOLD
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	var disabled := style.duplicate() as StyleBoxFlat
	disabled.bg_color = color.darkened(0.19)
	button.add_theme_stylebox_override("disabled", disabled)
