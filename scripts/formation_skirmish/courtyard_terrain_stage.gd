extends "res://scripts/formation_skirmish/courtyard_ground_stage.gd"

const TERRAIN_INK := Color("#f0c781")

var _terrain_models: Dictionary[MeshInstance3D, Vector2i] = {}
var _terrain_faces: Dictionary[Mesh, PackedVector3Array] = {}
var _terrain_inspection: Dictionary


func _ready() -> void:
	super._ready()
	for cell: Vector2i in _battle.obstacles:
		var wall := _world.get_node_or_null("BlockedWall_%d_%d" % [cell.x, cell.y])
		if wall != null:
			_register_terrain(wall, cell)
	if _gate_index >= 0:
		var gate := _figures[_gate_index].get_node_or_null("PineGate")
		if gate != null:
			_register_terrain(gate, _battle.units[_gate_index].cell)
	tile_pressed.connect(_inspect_terrain)


func _register_terrain(subject: Node3D, cell: Vector2i) -> void:
	for model: MeshInstance3D in subject.find_children("*", "MeshInstance3D", true, false):
		_terrain_models[model] = cell
		if not _terrain_faces.has(model.mesh):
			_terrain_faces[model.mesh] = model.mesh.get_faces()


func _cell_at(point: Vector2) -> Vector2i:
	var cell := super._cell_at(point)
	if not _deploying or _arrival_active or _terrain_models.is_empty():
		return cell
	var vp_pt := _stage_to_viewport_point(point)
	var origin := _camera.project_ray_origin(vp_pt)
	var end := origin + _camera.project_ray_normal(vp_pt) * _camera.far
	var nearest := INF
	for model: MeshInstance3D in _terrain_models:
		if not model.is_visible_in_tree():
			continue
		var distance := _ray_mesh_distance_squared(origin, end, model, _terrain_faces[model.mesh])
		if distance < nearest:
			nearest = distance
			cell = _terrain_models[model]
	return cell


func present(battle: Rules, deploying: bool, selected: int, events: Array[Dictionary] = []) -> void:
	_terrain_inspection.clear()
	super.present(battle, deploying, selected, events)
	if _entry_paths != null:
		_entry_paths.queue_redraw()


func show_entry_routes(routes: Array[Dictionary], approach: Array[Dictionary] = [], captions := true) -> void:
	if _deploying and not _arrival_active and not _terrain_inspection.is_empty():
		var arena := _battle as WoodenFormationRules
		var cell: Vector2i = _terrain_inspection.cell
		_terrain_inspection = _terrain_preview(arena, cell, "gate" if cell == arena.gate.cell else "south")
	super.show_entry_routes(routes, approach, captions)


func _inspect_terrain(cell: Vector2i) -> void:
	_terrain_inspection.clear()
	if _deploying and not _arrival_active:
		var arena := _battle as WoodenFormationRules
		if cell == arena.gate.cell and arena.gate.hp > 0:
			_terrain_inspection = _terrain_preview(arena, cell, "gate")
		elif cell in arena.obstacles:
			_terrain_inspection = _terrain_preview(arena, cell, "south")
	_strike_layer.queue_redraw()
	if _entry_paths != null:
		_entry_paths.queue_redraw()


func _terrain_preview(arena: WoodenFormationRules, cell: Vector2i, landmark: String) -> Dictionary:
	var gate := landmark == "gate"
	var routes := arena.preview_entry_routes()
	var first := {}
	for index in routes.size():
		var route := routes[index]
		if route.landmark == landmark and (first.is_empty() or route.beat < first.beat):
			first = route.merged({"index": index})
	var landmark_caption := "松木栅 · 耐久 %d" % arena.gate.hp if gate else "矮墙 · 不可落位"
	var action := "击栅" if gate else "绕南路入阵"
	var forecast := "预演 · 前 %d 拍无人%s" % [WoodenFormationRules.ROUTE_PREVIEW_BEATS, action]
	if not first.is_empty():
		forecast = "预演 · 第 %d 拍%s%s" % [first.beat, arena.units[first.index].short_name, action]
		if gate:
			forecast += " %d 点" % int(first.steps.back().damage)
	return {"cell": cell, "label": landmark_caption, "forecast": forecast, "steps": first.get("steps", [])}


func _draw_entry_paths() -> void:
	if (_terrain_inspection.is_empty() or _entry_captions
			or not _dummy_reach.is_empty() or not _opening_trace.is_empty()):
		super._draw_entry_paths()


func _draw_strikes(canvas: Control) -> void:
	super._draw_strikes(canvas)
	if not _deploying or _arrival_active or _drag_index >= 0 or _terrain_inspection.is_empty():
		return
	var inspection := _terrain_inspection
	_draw_deployment_cell(canvas, inspection.cell, TERRAIN_INK, 0.15)
	for step: Dictionary in inspection.steps:
		var moving: bool = step.type == "move"
		_draw_forecast_arrow(canvas, step.from, step.to, ENTRY_INK[step.index] if moving else TERRAIN_INK, moving)
	var copy := "%s    %s" % [inspection.label, inspection.forecast]
	var width := get_theme_default_font().get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	_draw_field_caption(canvas, Vector2(canvas.size.x - width - 24.0, 34), copy, TERRAIN_INK)
