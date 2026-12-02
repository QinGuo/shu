extends "res://addons/cultivation_mode/sparring_board.gd"

const BRIDGE_PAINTING = preload("res://assets/art/shanxia_stone_bridge/stone-bridge.webp")
const BACKDROP_SHADE = preload("res://addons/cultivation_mode/tactical_backdrop.gdshader")
const PATH_TEAL := Color("#28594b")
const PATH_RUST := Color("#8d493b")
const PATH_GOLD := Color("#874e12")
const QUIET_PAPER := Color("#e0d7bf")


class Routes extends Control:
	var tiles: Dictionary = {}
	var plans: Array = []
	var spotlight := ""
	var action_events: Array = []

	func _draw() -> void:
		for plan: Dictionary in plans:
			if plan.interrupted:
				continue
			var emphasized: bool = spotlight == plan.unit_id
			var color := PATH_RUST if spotlight.is_empty() or emphasized else Color("#8d493b60")
			if plan.path.size() > 1:
				_draw_route(plan.path, color, 0.29, true, 4.0 if emphasized else 2.5)
			if emphasized and not plan.cells.is_empty():
				var strike_route: Array = [plan.move_to]
				strike_route.append_array(plan.cells)
				_draw_route(strike_route, PATH_RUST, -0.30, false, 4.0)
		for event: Dictionary in action_events:
			if event.type == "move":
				_draw_route(event.path, PATH_TEAL, 0.20, false, 4.0)
			elif event.type == "push":
				_draw_route([event.from, event.to], PATH_GOLD, 0.21, false, 4.0)

	func _draw_route(path: Array, color: Color, offset: float, dashed: bool, width: float) -> void:
		for index: int in range(1, path.size()):
			var from := _point(path[index - 1], offset)
			var to := _point(path[index], offset)
			if dashed:
				draw_dashed_line(from, to, color, width, 8.0, true, true)
			else:
				draw_line(from, to, color, width, true)
		var destination := _point(path.back(), offset)
		draw_circle(destination, width + 2.5, QUIET_PAPER, true, -1.0, true)
		draw_arc(destination, width + 2.5, 0.0, TAU, 18, color, width, true)

	func _point(cell: Array, offset: float) -> Vector2:
		var tile: Button = tiles["%d,%d" % cell]
		var rect := tile.get_global_rect()
		return rect.get_center() - global_position + Vector2(0, offset * rect.size.y)


var _routes_overlay: Routes
var _forecast_title: Label
var _estimate: Label
var _threats := {}
var _spotlight := ""
var _baseline := {}
var _potential := {}
var _hovering_tile: Array = []


func ui_control(id: String) -> Control:
	if id == "BattleEstimate":
		return _estimate
	if id == "BattleRoutes":
		return _routes_overlay
	if id.begins_with("Threat_"):
		return _threats.get(id.trim_prefix("Threat_")) as Control
	return super.ui_control(id)


func _build() -> void:
	super._build()
	if not _presentation.is_empty() and not _battle.state.objective.is_empty():
		_art.texture = BRIDGE_PAINTING
	var shade := ShaderMaterial.new()
	shade.shader = BACKDROP_SHADE
	_art_shade.material = shade
	_sidebar.custom_minimum_size.x = 327
	_sidebar.add_theme_constant_override("separation", 7)
	for tile: Button in _tiles.values():
		tile.set_meta("terrain_tile", true)
		tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tile.add_theme_font_size_override("font_size", 20)

	_forecast_title = _label("本回合来势", 18, PAPER)
	var insert_at := _feedback.get_index()
	_sidebar.add_child(_forecast_title)
	_sidebar.move_child(_forecast_title, insert_at)
	insert_at += 1
	for member: Dictionary in _battle.snapshot().units:
		if member.team == "enemy":
			var button := _button(member.name, _spotlight_enemy.bind(member.id))
			button.custom_minimum_size.y = 34
			button.clip_text = true
			button.add_theme_font_size_override("font_size", 16)
			_threats[member.id] = button
			_sidebar.add_child(button)
			_sidebar.move_child(button, insert_at)
			insert_at += 1
	_estimate = _label("", 17, PAPER)
	_sidebar.add_child(_estimate)
	_sidebar.move_child(_estimate, insert_at)
	_log.max_lines_visible = 4
	_legend.text = "朱格会受击，虚线是对手走位。点来势可查看一路的攻击方向，悬停落点或招式目标可先看变化。"

	_routes_overlay = Routes.new()
	_routes_overlay.tiles = _tiles
	_routes_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_routes_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_routes_overlay)
	_grid.resized.connect(_routes_overlay.queue_redraw)


func _sync() -> void:
	_potential.clear()
	_hovering_tile.clear()
	_baseline = _battle.forecast_round()
	super._sync()


func _sync_tiles(state: Dictionary) -> void:
	var playing: bool = state.phase == "player"
	var forecast: Dictionary = _potential if _potential.get("ok", false) else _baseline
	var plans: Array = forecast.get("plans", [])
	state.plans = plans
	var action_events: Array = forecast.get("action_events", [])
	var swap_preview := false
	for event: Dictionary in action_events:
		if event.type == "swap":
			swap_preview = true
			for member: Dictionary in state.units:
				if member.id == event.unit_id:
					member.pos = event.to
				elif member.id == event.target_id:
					member.pos = event.from
	super._sync_tiles(state)
	_routes_overlay.plans = plans
	_routes_overlay.spotlight = _spotlight
	_routes_overlay.action_events = action_events
	_routes_overlay.queue_redraw()

	_forecast_title.visible = playing
	_estimate.visible = playing
	for id: String in _threats:
		var button: Button = _threats[id]
		button.visible = playing
		var member := _battle.unit(id)
		button.disabled = member.hp <= 0
		var line := "本轮无攻势"
		for plan: Dictionary in plans:
			if plan.unit_id == id:
				if plan.interrupted:
					line = "已被截势"
				elif plan.get("held", false):
					line = "原地出招 · " + str(plan.label)
				elif plan.cells.is_empty():
					line = "未够到目标"
				else:
					line = str(plan.label)
				break
		button.text = "%s · %s" % [member.name, line]
		button.tooltip_text = button.text
		_tone(button, Color("#e7c59d") if _spotlight == id else Color("#dbcbb2"), RUST)
	if not playing:
		return

	var header := "直接结束回合"
	if not _potential.is_empty():
		header = "若走到这里" if _action == "move" else "若在这里出招"
	if swap_preview:
		header = "换位并守势"
	var damage: Dictionary = forecast.damage
	var player_losses := PackedStringArray()
	for member: Dictionary in state.units:
		if member.team != "player":
			continue
		var loss := int(damage.get(member.id, 0))
		var blocked := int(forecast.get("guard_absorbed", {}).get(member.id, 0)) if detailed_status else 0
		if loss > 0 or blocked > 0:
			var guard_note := "（守势挡%d）" % blocked if blocked > 0 else ""
			player_losses.append("%s −%d%s" % [member.name, loss, guard_note])
	var takes_damage := false
	if state.objective.is_empty():
		_estimate.text = header + (" · 这一轮可避开来势" if player_losses.is_empty() else "\n" + "  ".join(player_losses))
		takes_damage = not player_losses.is_empty()
	else:
		var tail := "" if player_losses.is_empty() else "\n" + "  ".join(player_losses)
		var target_hp := int(forecast.objective_hp)
		_estimate.text = "%s · %s %d → %d%s" % [header, state.objective.name, state.objective.hp, target_hp, tail]
		takes_damage = target_hp < int(state.objective.hp) or (detailed_status and damage.values().any(func(amount): return int(amount) > 0))
	var dealt := 0
	for event: Dictionary in action_events:
		if event.type == "damage":
			dealt += int(event.amount)
		elif event.type == "check_step":
			_estimate.text += "\n对方停步，仍会出招"
		elif event.type == "repair":
			_estimate.text += "\n紧结先补 %d 点耐久" % int(event.amount)
		elif event.type == "familiar_step":
			_estimate.text += "\n熟招 · 出剑后可再走一格"
		elif event.type == "guard" and event.get("source") == "varied_forms":
			_estimate.text += "\n贯通 · 换式后接守势"
		elif event.type == "barricade_damage":
			for barricade: Dictionary in state.barricades:
				if barricade.id == event.target_id:
					var after := int(event.hp_after)
					var opened := " · 通路打开" if after == 0 else ""
					_estimate.text += "\n%s %d → %d%s" % [barricade.name, after + int(event.amount), after, opened]
					break
	if dealt > 0:
		_estimate.text += "\n预计打出 %d 点伤害" % dealt
	var ink := Color("#f7ce9c") if takes_damage else Color("#d2e4cf")
	_estimate.add_theme_color_override("font_color", ink)


func _preview_tile(tile: Array) -> void:
	if _hovering_tile == tile:
		return
	_hovering_tile = tile.duplicate()
	_potential = _battle.forecast_round(_selected, _action, tile)
	_hover_cells = []
	_hover_landing = []
	if _potential.ok:
		if _action == "move":
			_hover_cells = [tile]
		else:
			var aim := _battle.preview(_selected, _action, tile)
			_hover_cells = aim.cells
			if aim.push_to != tile:
				_hover_landing = aim.push_to
	else:
		_potential.clear()
	_sync_tiles(_battle.snapshot())


func _clear_preview() -> void:
	if _hovering_tile.is_empty():
		return
	_hovering_tile.clear()
	_potential.clear()
	_hover_cells.clear()
	_hover_landing.clear()
	_sync_tiles(_battle.snapshot())


func _choose_tile(tile: Array) -> void:
	if _action == "move":
		for member: Dictionary in _battle.snapshot().units:
			if member.team == "enemy" and member.hp > 0 and member.pos == tile:
				_spotlight_enemy(member.id)
				return
	super._choose_tile(tile)


func _spotlight_enemy(id: String) -> void:
	_spotlight = "" if _spotlight == id else id
	_sync_tiles(_battle.snapshot())


func _tone(button: Button, color: Color, edge: Color, width: int = 1) -> void:
	if button.has_meta("terrain_tile"):
		color.a = 0.53 if button.text.is_empty() else 0.87
		edge.a = 0.95
	super._tone(button, color, edge, width)
