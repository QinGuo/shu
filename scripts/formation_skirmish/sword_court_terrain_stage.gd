extends "res://scripts/formation_skirmish/mountain_duel_court_stage.gd"

const SwordRules := preload("res://scripts/formation_skirmish/duel_formation_rules.gd")
const OBSTACLE_INK := Color("#e3b486")

var _inspected_rock := NO_CELL
var _stone_pieces: Dictionary[MeshInstance3D, Vector2i] = {}
var _rock_faces: PackedVector3Array
var _terrain_context: Dictionary


func _ready() -> void:
	super._ready()
	tile_pressed.connect(_inspect_rock)


func _build_mountain_obstacles(rock: Mesh, granite: Material) -> void:
	super._build_mountain_obstacles(rock, granite)
	_rock_faces = rock.get_faces()
	for cell: Vector2i in _battle.obstacles:
		for prefix: String in ["BlockedRock", "RockFoot"]:
			var model := _world.get_node("%s_%d_%d" % [prefix, cell.x, cell.y]) as MeshInstance3D
			_stone_pieces[model] = cell


func _cell_at(point: Vector2) -> Vector2i:
	var cell := super._cell_at(point)
	if not _deploying or _duel_arrival_active:
		return cell
	var vp_pt := _stage_to_viewport_point(point)
	var origin := _camera.project_ray_origin(vp_pt)
	var end := origin + _camera.project_ray_normal(vp_pt) * _camera.far
	var nearest := INF
	for model: MeshInstance3D in _stone_pieces:
		var depth := _ray_mesh_distance_squared(origin, end, model, _rock_faces)
		if depth < nearest:
			nearest = depth
			cell = _stone_pieces[model]
	return cell


func _inspect_rock(cell: Vector2i) -> void:
	_inspected_rock = cell if cell in _battle.obstacles else NO_CELL
	_strike_layer.queue_redraw()


func show_terrain_context(first: Dictionary) -> void:
	_terrain_context.clear()
	if first.is_empty():
		return
	var blocked := (_battle as SwordRules).opening_pierce_obstacle()
	if blocked != NO_CELL:
		_terrain_context = {"cell": blocked, "origin": _battle.units[0].cell}
	else:
		for action: Dictionary in first.actions:
			var shove: Dictionary = action.get("push", {})
			if shove.get("blocked_cell", NO_CELL) in _battle.obstacles:
				_terrain_context = {"cell": shove.blocked_cell, "action": action}
				break
	_strike_layer.queue_redraw()


func present(battle: Rules, deploying: bool, selected: int, events: Array[Dictionary] = []) -> void:
	_inspected_rock = NO_CELL
	super.present(battle, deploying, selected, events)


func _draw_strikes(canvas: Control) -> void:
	super._draw_strikes(canvas)
	if _deploying and not _duel_arrival_active:
		_draw_terrain_context(canvas)
	elif not _review_frame.is_empty() and not is_replaying_review():
		var action: Dictionary = _review_frame.get("action", {})
		var blocked: Vector2i = action.get("push", {}).get("blocked_cell", NO_CELL)
		if blocked in _battle.obstacles:
			_draw_deployment_cell(canvas, blocked, OBSTACLE_INK, 0.10)


func _draw_terrain_context(canvas: Control) -> void:
	var relevant: Vector2i = _terrain_context.get("cell", NO_CELL)
	var cell := relevant if _inspected_rock == NO_CELL else _inspected_rock
	if cell == NO_CELL:
		return
	_draw_deployment_cell(canvas, cell, OBSTACLE_INK, 0.10)
	var caption := "山石 · 不可落位"
	if cell == relevant:
		if _terrain_context.has("origin"):
			_draw_forecast_arrow(canvas, _terrain_context.origin, cell, OBSTACLE_INK, true)
			caption = "穿云剑 · 山石挡住剑路"
		else:
			var action: Dictionary = _terrain_context.action
			if _opening.is_empty():
				_draw_push(canvas, action, true, PUSH_LANDING_INK)
			caption = "回澜剑 · 退 %d 格 · 山石挡路" % int(action.push.steps)
	_draw_tile_caption(canvas, cell, caption, OBSTACLE_INK, true)
