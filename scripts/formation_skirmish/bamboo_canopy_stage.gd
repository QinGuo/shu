extends "res://scripts/formation_skirmish/bamboo_rock_preview_stage.gd"

const CANOPY_SHADER := preload("res://scripts/formation_skirmish/bamboo_canopy.gdshader")
# The first three culms frame the stair side; the next four fill the far bank.
const SHADE_CULMS := [
	Vector4(-7.85, 1.46, 4.65, 0.94), Vector4(-7.54, 1.81, 3.65, 0.49),
	Vector4(-7.37, 0.58, 4.45, 0.68), Vector4(-3.83, -4.31, 4.50, 0.35),
	Vector4(-1.62, -4.29, 4.80, -0.67), Vector4(0.03, -4.52, 5.30, -0.95),
	Vector4(2.41, -4.07, 4.40, -0.76), Vector4(6.88, -2.64, 4.60, -0.96),
	Vector4(7.79, 0.49, 4.35, -0.55), Vector4(7.28, 1.62, 3.85, -0.80),
	Vector4(-6.18, 4.12, 2.85, 0.42), Vector4(-5.76, 4.98, 3.38, 0.25),
	Vector4(-6.52, 4.67, 2.50, 0.42),
]
const FERNS := [
	Vector2(-7.26, 1.07), Vector2(-6.75, 0.28), Vector2(-5.55, 0.91),
	Vector2(-4.02, -3.76), Vector2(-2.18, -3.89), Vector2(0.41, -3.70),
	Vector2(2.67, -3.35), Vector2(5.46, -2.64), Vector2(6.59, -0.74),
	Vector2(6.91, 0.94), Vector2(4.77, 3.44), Vector2(-4.66, 3.07),
	Vector2(-5.11, 3.73), Vector2(-5.93, 3.61),
]
const FERN_INK := [Color("#37543e"), Color("#4b6a44"), Color("#6b804d")]

var _canopy_ink: ShaderMaterial
var _breeze := 0.0


func _process(delta: float) -> void:
	super._process(delta)
	if _canopy_ink != null and not _playback_paused and _review_frame.is_empty():
		_breeze += delta
		_canopy_ink.set_shader_parameter("breeze", _breeze)


func _configure_lighting(sun: DirectionalLight3D, ambient: Environment) -> void:
	super._configure_lighting(sun, ambient)
	sun.rotation_degrees = Vector3(-47, 151, 0)
	sun.light_energy = 0.90
	sun.light_color = Color("#ffebc7")
	var lit := sun.basis.z
	_shade_axis = -Vector2(lit.x, lit.z).normalized()
	ambient.ambient_light_color = Color("#c1d1b9")


func _build_trail() -> void:
	super._build_trail()
	var ground := _world.get_node("BambooTrailGround") as MeshInstance3D
	(ground.material_override as ShaderMaterial).set_shader_parameter("forest_floor", true)


func _build_courtyard() -> void:
	super._build_courtyard()
	var rng := RandomNumberGenerator.new()
	rng.seed = 19827
	_build_shade_bamboo(rng)
	_build_ferns(rng)


func _build_shade_bamboo(rng: RandomNumberGenerator) -> void:
	var culms: Array[Transform3D] = []
	var inks := PackedColorArray()
	var crown := SurfaceTool.new()
	crown.begin(Mesh.PRIMITIVE_TRIANGLES)
	for stalk: Vector4 in SHADE_CULMS:
		var root := Vector3(stalk.x, _trail_height(stalk.x, stalk.y) - 0.02, stalk.y)
		var lean := Vector3(stalk.w, 0.0, rng.randf_range(0.10, 0.72))
		var joint := root
		var ink: Color = CULM[rng.randi_range(0, CULM.size() - 1)].darkened(0.15)
		var width := rng.randf_range(0.040, 0.068)
		for segment in range(1, 9):
			var fraction := float(segment) / 8.0
			var tip := root + Vector3.UP * stalk.z * fraction + lean * fraction * fraction
			culms.append(_span(joint, tip, width * lerpf(1.0, 0.42, fraction)))
			inks.append(ink.lightened(rng.randf_range(-0.06, 0.06)))
			if segment >= 4 and segment <= 7:
				_grow_bamboo_spray(tip, culms, inks, crown, rng)
				_grow_bamboo_spray(tip + Vector3.UP * 0.055, culms, inks, crown, rng)
			joint = tip
	_batch_stalks("ShadeCulms", culms, inks)
	_finish_leaves("ShadedBambooCrowns", crown, true)
	_canopy_ink = ShaderMaterial.new()
	_canopy_ink.shader = CANOPY_SHADER
	(_world.get_node("ShadedBambooCrowns") as MeshInstance3D).material_override = _canopy_ink


func _build_ferns(rng: RandomNumberGenerator) -> void:
	var fronds := SurfaceTool.new()
	fronds.begin(Mesh.PRIMITIVE_TRIANGLES)
	for pocket: Vector2 in FERNS:
		var root := Vector3(pocket.x, _trail_height(pocket.x, pocket.y) + 0.015, pocket.y)
		var phase := rng.randf() * TAU
		for index in 5:
			var angle := phase + TAU * index / 5.0
			var outward := Vector3(cos(angle), 0, sin(angle))
			var across := outward.cross(Vector3.UP)
			var size := rng.randf_range(0.38, 0.72)
			var ink: Color = FERN_INK[rng.randi_range(0, FERN_INK.size() - 1)]
			for leaflet in range(1, 6):
				var t := float(leaflet) / 6.0
				var branch := root + outward * t * size + Vector3.UP * sin(t * 2.3) * size * 0.52
				var length := size * (1.0 - t) * 0.55
				for side: float in [-1.0, 1.0]:
					var tip := (outward * 0.55 + across * side) * length
					_add_leaf(fronds, branch, tip, length * 0.19, ink)
	_finish_leaves("BankFerns", fronds, true)


func _rebuild_grid() -> void:
	super._rebuild_grid()
	_grid.visible = not _arrival_active and not _live_battle


func set_live_battle(active: bool, deployment_pose: Dictionary = {}) -> void:
	super.set_live_battle(active, deployment_pose)
	_grid.visible = not _arrival_active and not active
