extends "res://scripts/formation_skirmish/bridge_ground_stage.gd"

const BridgeReview := preload("res://scripts/formation_skirmish/formation_review.gd")
const ROUTE_INK := Color("#ecc189")

var _route_target := -1
var _route_steps: Array[Dictionary] = []
var _route_contact: Dictionary
var _route_caption := ""
var _route_available := false
var _route_meshes: Dictionary[MeshInstance3D, int] = {}
var _route_faces: Dictionary[Mesh, PackedVector3Array] = {}


func _ready() -> void:
	super._ready()
	for index in range(BridgeRules.RAIDER, BridgeRules.BASKET + 1):
		for model: MeshInstance3D in _figures[index].find_children("*", "MeshInstance3D", true, false):
			_route_meshes[model] = index
			if not _route_faces.has(model.mesh):
				_route_faces[model.mesh] = model.mesh.get_faces()


func _cell_at(point: Vector2) -> Vector2i:
	var cell := super._cell_at(point)
	if not _deploying or _arrival_active or _drag_index >= 0 or not _trial_positions.is_empty():
		return cell
	var vp_pt := _stage_to_viewport_point(point)
	var origin := _camera.project_ray_origin(vp_pt)
	var end := origin + _camera.project_ray_normal(vp_pt) * _camera.far
	var nearest := INF
	for model: MeshInstance3D in _route_meshes:
		if not model.is_visible_in_tree():
			continue
		var distance := _ray_mesh_distance_squared(origin, end, model, _route_faces[model.mesh])
		if distance < nearest:
			nearest = distance
			cell = _battle.units[_route_meshes[model]].cell
	return cell


func select_route(cell: Vector2i) -> bool:
	if not _deploying or _arrival_active:
		return false
	var index := _battle.unit_at(cell)
	if index < BridgeRules.RAIDER or index > BridgeRules.BASKET:
		return false
	_route_target = -1 if index == _route_target else index
	return true


func clear_route() -> void:
	_route_target = -1
	_route_available = false
	_strike_layer.queue_redraw()


func refresh_route() -> void:
	_route_available = true
	_strike_layer.queue_redraw()
	if _route_target < 0:
		return
	var board := _battle as BridgeRules
	var route := board.forecast_first_contact(_route_target)
	if route.is_empty():
		clear_route()
		return
	_route_steps = route.steps
	_route_contact = {}
	if route.ordinal >= 0:
		var frame := BridgeReview.frames(route)[route.ordinal]
		_route_contact = frame.action
		_route_caption = "预演 · 第 %d 拍 · %s" % [route.beat, frame.title]
	else:
		var caption := "药篓未受击" if _route_target == BridgeRules.BASKET else "%s未交锋" % board.units[_route_target].short_name
		_route_caption = "预演 · %d 拍内 · %s" % [route.beat, caption]


func present(battle: Rules, deploying: bool, selected: int, events: Array[Dictionary] = []) -> void:
	if not deploying:
		clear_route()
	super.present(battle, deploying, selected, events)


func _draw_approach(canvas: Control) -> void:
	if _route_target < 0:
		super._draw_approach(canvas)


func _draw_strikes(canvas: Control) -> void:
	super._draw_strikes(canvas)
	if not _deploying or _arrival_active or not _route_available or _drag_index >= 0:
		return
	if _route_target < 0:
		_draw_route_caption(canvas, "点拦路客或药篓看预演")
		return
	_draw_deployment_cell(canvas, _battle.units[_route_target].cell, ROUTE_INK, 0.12)
	for step: Dictionary in _route_steps:
		_draw_forecast_arrow(canvas, step.from, step.to, ROUTE_INK, true)
	if not _route_contact.is_empty():
		_draw_deployment_cell(canvas, _route_contact.to, HIT_INK, 0.16)
		_draw_forecast_arrow(canvas, _route_contact.from, _route_contact.to, HIT_INK, false)
	_draw_route_caption(canvas, _route_caption)


func _draw_route_caption(canvas: Control, caption: String) -> void:
	var width := get_theme_default_font().get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	_draw_field_caption(canvas, Vector2(canvas.size.x - width - 24.0, 34.0), caption, ROUTE_INK)
