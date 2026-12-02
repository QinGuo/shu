extends "res://scripts/formation_skirmish/linked_courtyard_stage.gd"

const NEEDLE_TONES := [Color("#314637"), Color("#39533e"), Color("#435d44"), Color("#4c684b")]
const PAD_TUFTS := [Vector2(-0.48, 0.06), Vector2(-0.20, -0.31), Vector2(-0.10, 0.33),
	Vector2(0.16, -0.23), Vector2(0.25, 0.22), Vector2(0.46, -0.02), Vector2(0.02, 0.00)]

var _needle_material: StandardMaterial3D


func _configure_lighting(sun: DirectionalLight3D, ambient: Environment) -> void:
	super._configure_lighting(sun, ambient)
	# Frame the full courtyard depth, including the near trees that shade the terrace.
	sun.directional_shadow_max_distance = 28.0
	if courtyard_hour not in ["申时", "酉时"]:
		sun.rotation_degrees = Vector3(-34, -47, 0)
		sun.light_energy = 0.94
		ambient.ambient_light_energy = 0.43


func _place_paving(palettes: Array[Array], colors: Array, shade := 0.64) -> void:
	# Keep the stone grain and let the trees and eaves supply most of the broad shade.
	super._place_paving(palettes, colors, shade * 0.60)


func _pine(at: Vector3, height: float, lean: float, rng: RandomNumberGenerator) -> void:
	var foot := at + Vector3(-lean * 0.08, 0.14 * height, 0.04)
	var middle := at + Vector3(lean * 0.32, 1.28 * height, -0.04)
	var shoulder := at + Vector3(lean * 0.69, 2.18 * height, -0.17)
	var top := at + Vector3(lean, 2.85 * height, -0.14)
	_branch(at, foot, 0.16 * height, 0.13 * height)
	_branch(foot, middle, 0.13 * height, 0.103 * height)
	_branch(middle, shoulder, 0.104 * height, 0.071 * height)
	_branch(shoulder, top, 0.073 * height, 0.020 * height)

	var needles := SurfaceTool.new()
	needles.begin(Mesh.PRIMITIVE_TRIANGLES)
	needles.set_smooth_group(-1)
	for tier in 4:
		var fork := middle.lerp(top, float(tier) / 4.0)
		var turn := (0.14 if tier % 2 == 1 else PI) + rng.randf_range(-0.24, 0.24)
		var outward := Vector3(cos(turn), 0, sin(turn))
		var across := Vector3(-outward.z, 0, outward.x)
		var spread := height * (1.46 - tier * 0.27)
		var elbow := fork + outward * spread * 0.49 + Vector3.UP * height * 0.09
		var tip := fork + outward * spread + Vector3.UP * height * 0.30
		_branch(fork, elbow, height * 0.063, height * 0.040)
		_branch(elbow, tip, height * 0.041, height * 0.011)
		for side: float in [-1.0, 1.0]:
			var sprig := elbow.lerp(tip, 0.46) + across * side * height * 0.31
			_branch(elbow, sprig, height * 0.023, height * 0.007)
			_add_pine_pad(needles, sprig - at + Vector3.UP * 0.09 * height, turn + side * 0.62, height * 0.61, rng)
		_add_pine_pad(needles, tip - at + Vector3.UP * 0.10 * height, turn, height * 0.78, rng)
	_add_pine_pad(needles, top - at, 0.65, height * 0.56, rng)
	needles.generate_normals()
	if _needle_material == null:
		_needle_material = StandardMaterial3D.new()
		_needle_material.vertex_color_use_as_albedo = true
		_needle_material.cull_mode = BaseMaterial3D.CULL_DISABLED
		_needle_material.roughness = 0.98
	var crown := MeshInstance3D.new()
	crown.name = "PineNeedles"
	crown.position = at
	crown.mesh = needles.commit()
	crown.material_override = _needle_material
	crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	_world.add_child(crown)


func _add_pine_pad(mesh: SurfaceTool, at: Vector3, turn: float, radius: float, rng: RandomNumberGenerator) -> void:
	var forward := Vector3(cos(turn), 0, sin(turn))
	var across := Vector3(-forward.z, 0, forward.x)
	for offset: Vector2 in PAD_TUFTS:
		var lift := 0.26 - offset.length() * 0.40 + rng.randf_range(-0.06, 0.07)
		var center := at + (forward * offset.x + across * offset.y + Vector3.UP * lift) * radius
		_add_needle_tuft(mesh, center, turn + rng.randf_range(-0.72, 0.72), radius * rng.randf_range(0.40, 0.54), rng)


func _add_needle_tuft(mesh: SurfaceTool, at: Vector3, turn: float, radius: float, rng: RandomNumberGenerator) -> void:
	var forward := Vector3(cos(turn), 0, sin(turn))
	var across := Vector3(-forward.z, 0, forward.x)
	var shoulder := at + Vector3.UP * (radius * 0.39)
	var skirt := PackedVector3Array()
	for index in 8:
		var angle := TAU * index / 8.0
		var extension := rng.randf_range(0.74, 1.10)
		var offset := forward * cos(angle) + across * sin(angle) * 0.76
		skirt.append(at + offset * radius * extension + Vector3.UP * radius * rng.randf_range(-0.15, 0.08))
	var tint: Color = NEEDLE_TONES[rng.randi_range(0, NEEDLE_TONES.size() - 1)]
	for index in skirt.size():
		var edge := skirt[index]
		var next := skirt[(index + 1) % skirt.size()]
		_pine_triangle(mesh, shoulder, edge, next, tint.lightened(rng.randf_range(0.0, 0.06)))
		_pine_triangle(mesh, at - Vector3.UP * radius * 0.21, next, edge, tint.darkened(0.23))
		# Fine sprays overlap the edge of the clump and break up its shadow.
		var stem := edge.lerp(next, rng.randf_range(0.27, 0.68))
		var aim := Vector3(stem.x - at.x, 0, stem.z - at.z).normalized()
		var lateral := Vector3(-aim.z, 0, aim.x)
		var root := stem.lerp(shoulder, 0.43)
		var ridge := stem + Vector3.UP * radius * rng.randf_range(0.04, 0.16)
		var tip := ridge + aim * radius * rng.randf_range(0.19, 0.36) - Vector3.UP * radius * 0.12
		var width := lateral * radius * rng.randf_range(0.09, 0.15)
		_pine_triangle(mesh, root, ridge - width, tip, tint.lightened(0.09))
		_pine_triangle(mesh, root, tip, ridge + width, tint.darkened(0.06))


func _pine_triangle(mesh: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	mesh.set_color(color)
	mesh.add_vertex(a)
	mesh.add_vertex(b)
	mesh.add_vertex(c)
