extends Node2D
## One ground mask and soft footprint brush for painted and rigged people.
const SHADER = preload("res://addons/cultivation_mode/chengdu_first_street_shadow.gdshader")
const MASK = preload("res://assets/masks/chengdu_first_street/ground.png")
const SOURCE = "res://assets/masks/chengdu_first_street/source.json"
var _brush := GradientTexture2D.new()
var _stage: Node
var _view := Rect2()
var _last_time := -1.0
var _last_player := Vector2.INF
var _grade := Color.WHITE


func _init() -> void:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.30, 0.66, 1.0])
	gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.80),
		Color(1, 1, 1, 0.27), Color(1, 1, 1, 0.0)])
	_brush.gradient = gradient
	_brush.width = 48
	_brush.height = 48
	_brush.fill = GradientTexture2D.FILL_RADIAL
	_brush.fill_from = Vector2(0.5, 0.5)
	_brush.fill_to = Vector2(0.5, 1.0)
	var ground := ShaderMaterial.new()
	ground.shader = SHADER
	ground.set_shader_parameter("ground_mask", MASK)
	material = ground


func present(stage: Node) -> void:
	var player: Node3D = stage.actors.player
	var view: Rect2 = stage.street_view.grow(55.0)
	if _stage == stage and _view == view and _last_time == player.last_seconds and _last_player == player.ground:
		return
	_stage = stage
	_view = view
	_last_time = player.last_seconds
	_last_player = player.ground
	queue_redraw()


func set_paper_tint(tint: Color) -> void:
	if _grade == tint:
		return
	_grade = tint
	queue_redraw()


func _mark(point: Vector2, radii: Vector2, strength: float) -> void:
	var ink := Color(0.21, 0.19, 0.16, strength) * _grade
	draw_texture_rect(_brush, Rect2(point - radii, radii * 2.0), false, ink)


func _draw() -> void:
	if not is_instance_valid(_stage):
		return
	for actor: Node3D in _stage.actors.values():
		if not actor.available or not actor.visible or not _view.has_point(actor.ground):
			continue
		_mark(actor.ground + Vector2(5.0, 3.0), Vector2(22.0, 8.0), 0.28)
		for index: int in actor.sole_indices:
			var bone: Vector3 = actor._bone_position(index)
			var foot: Vector3 = actor.transform * Vector3(bone.x, 0.0, bone.z + 0.052)
			var lift: float = maxf(bone.y - actor.floor_height, 0.0)
			_mark(_stage.world_to_logical(foot), Vector2(7.3, 4.1), lerpf(0.46, 0.06, smoothstep(0.01, 0.135, lift)))
	for actor: Node3D in _stage.painted_citizens.values():
		if actor.visible and _view.has_point(actor.ground):
			var width := float(actor.profile.width)
			_mark(actor.ground + Vector2(1.5, 1.0), Vector2(12.5 + width * 5.0, 5.2), 0.43)
	for resident: Dictionary in _stage.street_residents.values():
		if _view.has_point(resident.ground):
			_mark(resident.ground + Vector2(1.5, 2.0), Vector2(15.0, 5.0), 0.40)
