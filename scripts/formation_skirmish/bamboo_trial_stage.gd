extends "res://scripts/formation_skirmish/trial_formation_stage.gd"

const EARTH := preload("res://scripts/formation_skirmish/bamboo_trial_ground.gdshader")
const BANKS := [Vector2(-7.3, -3.0), Vector2(-6.8, -5.5), Vector2(-3.6, -5.1),
	Vector2(-2.0, -4.4), Vector2(-0.3, -5.8), Vector2(1.5, -4.5), Vector2(3.2, -5.3),
	Vector2(5.1, -4.8), Vector2(6.8, -4.0), Vector2(8.1, -1.8), Vector2(-7.5, -0.6)]
const CULM := [Color("#839052"), Color("#637745"), Color("#506744"), Color("#9f9a60")]
const FOLIAGE := [Color("#3d5540"), Color("#577047"), Color("#6c8049"), Color("#92975d")]
const LITTER := [Color("#785433"), Color("#9c7344"), Color("#b49757"), Color("#6c723d")]


func _init() -> void:
	use_mountain_court = true


func _aim_camera() -> void:
	_camera.position = Vector3(4.0, 8.7, 10.8)
	_camera.look_at(Vector3(0.08, 0.06, -0.53))


func _wide_camera_size() -> float:
	return super._wide_camera_size() * 1.04


func _fit_live_camera() -> void:
	_frame_live_board(Vector2(76, 100), 14.0)


func _configure_lighting(sun: DirectionalLight3D, ambient: Environment) -> void:
	super._configure_lighting(sun, ambient)
	sun.rotation_degrees = Vector3(-42, 144, 0)
	sun.light_energy = 0.88
	sun.light_color = Color("#ffe8bc")
	sun.directional_shadow_max_distance = 23.0
	ambient.ambient_light_color = Color("#cad6b9")
	ambient.ambient_light_energy = 0.55


func _build_courtyard() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 19021
	_build_trail()
	_build_trail_stones(rng)
	_build_bamboo(rng)
	_build_ground_cover(rng)


func _trail_height(x: float, z: float) -> float:
	var back := smoothstep(2.68, 7.5, -z)
	var side := smoothstep(4.45, 9.6, absf(x))
	var front := smoothstep(2.75, 7.0, z)
	return back * (0.68 + 0.18 * cos(x * 0.75)) + side * (0.29 + 0.13 * sin(z)) - front * 0.58


func _build_trail() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var size := Vector2i(56, 41)
	var stride := 0.47
	for row in range(size.y + 1):
		for column in range(size.x + 1):
			var x := (float(column) - size.x * 0.5) * stride
			var z := (float(row) - size.y * 0.5) * stride - 0.82
			var dx := (_trail_height(x + 0.05, z) - _trail_height(x - 0.05, z)) / 0.1
			var dz := (_trail_height(x, z + 0.05) - _trail_height(x, z - 0.05)) / 0.1
			surface.set_normal(Vector3(-dx, 1.0, -dz).normalized())
			surface.add_vertex(Vector3(x, _trail_height(x, z), z))
	var row_width := size.x + 1
	for row in size.y:
		for column in size.x:
			var first := row * row_width + column
			for index: int in [first, first + 1, first + row_width, first + 1, first + row_width + 1, first + row_width]:
				surface.add_index(index)
	var ground := MeshInstance3D.new()
	ground.name = "BambooTrailGround"
	ground.mesh = surface.commit()
	var soil := ShaderMaterial.new()
	soil.shader = EARTH
	ground.material_override = soil
	_world.add_child(ground)


func _build_trail_stones(rng: RandomNumberGenerator) -> void:
	var rock := SphereMesh.new()
	rock.radius = 0.45
	rock.height = 0.79
	rock.radial_segments = 7
	rock.rings = 3
	var granite := _terrain_material(Color("#686c56"), 0.29)
	_build_mountain_obstacles(rock, granite)
	var bank_stone := _terrain_material(Color("#74715a"), 0.32)
	for point: Vector2 in [Vector2(-6.37, -2.98), Vector2(-5.82, -3.38), Vector2(-3.25, -3.21),
			Vector2(-2.63, -3.57), Vector2(0.63, -3.63), Vector2(1.58, -3.23), Vector2(3.86, -3.40),
			Vector2(4.95, -2.45), Vector2(5.3, -2.0), Vector2(5.79, 0.91), Vector2(-5.62, 2.66)]:
		var at := Vector3(point.x, _trail_height(point.x, point.y), point.y)
		_rock(rock, bank_stone, at, Vector3(rng.randf_range(0.52, 1.55), rng.randf_range(0.44, 0.66),
			rng.randf_range(0.50, 0.85)), rng.randf() * TAU)
	_build_trail_steps(rock, bank_stone, rng)


func _build_trail_steps(rock: Mesh, bank_stone: Material, rng: RandomNumberGenerator) -> void:
	for step in 8:
		var at := Vector3(-4.86 + 0.18 * sin(step * 0.67), 0, -0.75 - step * 0.63)
		at.y = _trail_height(at.x, at.z) + 0.017
		var slab := _rock(rock, bank_stone, at, Vector3(rng.randf_range(1.05, 1.45), 0.24, 0.69), rng.randf() * TAU)
		slab.rotation.x = 0.04
		slab.rotation.z = 0.025


func _build_bamboo(rng: RandomNumberGenerator) -> void:
	var wood: Array[Transform3D] = []
	var wood_inks := PackedColorArray()
	var rings: Array[Transform3D] = []
	var ring_inks := PackedColorArray()
	var leaves := SurfaceTool.new()
	leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	for bank: Vector2 in BANKS:
		for stalk in 6:
			var x := bank.x + rng.randf_range(-0.72, 0.72)
			var z := bank.y + rng.randf_range(-0.55, 0.55)
			var root := Vector3(x, _trail_height(x, z) - 0.02, z)
			var height := rng.randf_range(2.25, 4.80)
			var lean := Vector3(rng.randf_range(-0.68, 0.68), 0, rng.randf_range(-0.38, 0.38))
			var radius := rng.randf_range(0.036, 0.072)
			var ink: Color = CULM[(stalk + rng.randi_range(0, 3)) % CULM.size()]
			var joint := root
			for segment in range(1, 9):
				var elevation := float(segment) * 0.125
				var tip := root + Vector3.UP * height * elevation + lean * elevation * elevation
				var width := radius * lerpf(1.05, 0.48, elevation)
				wood.append(_span(joint, tip, width))
				wood_inks.append(ink * rng.randf_range(0.93, 1.07))
				var along := (tip - joint).normalized() * 0.011
				rings.append(_span(tip - along, tip + along, width * 1.16))
				ring_inks.append(ink.darkened(0.34))
				if segment >= 4 and segment <= 7:
					_grow_bamboo_spray(tip, wood, wood_inks, leaves, rng)
				joint = tip
	_batch_stalks("BambooStems", wood, wood_inks)
	_batch_stalks("BambooJoints", rings, ring_inks)
	_finish_leaves("BambooCanopy", leaves, true)


func _grow_bamboo_spray(start: Vector3, wood: Array[Transform3D], inks: PackedColorArray,
		leaves: SurfaceTool, rng: RandomNumberGenerator) -> void:
	var azimuth := rng.randf() * TAU
	var across := Vector3(cos(azimuth), 0, sin(azimuth))
	var span := rng.randf_range(0.55, 1.04)
	var end := start + across * span + Vector3.UP * rng.randf_range(0.12, 0.35)
	wood.append(_span(start, end, 0.012))
	inks.append(Color("#607342"))
	for index in range(1, 10):
		var offset := start.lerp(end, float(index) / 9.0)
		var wing := PI * (0.48 if index % 2 == 0 else -0.48) + rng.randf_range(-0.32, 0.32)
		var direction := across.rotated(Vector3.UP, wing) + Vector3.UP * rng.randf_range(-0.38, 0.37)
		var length := rng.randf_range(0.17, 0.39)
		_add_leaf(leaves, offset, direction * length, length * 0.13, FOLIAGE[rng.randi_range(0, 3)])


func _build_ground_cover(rng: RandomNumberGenerator) -> void:
	var leaves := SurfaceTool.new()
	leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	for cluster in 52:
		var x := rng.randf_range(-8.5, 8.2)
		var z := rng.randf_range(-6.5, 4.5)
		if absf(x) < 4.35 and absf(z) < 2.70:
			continue
		for leaf in rng.randi_range(9, 19):
			var px := x + rng.randf_range(-0.52, 0.52)
			var pz := z + rng.randf_range(-0.40, 0.40)
			var root := Vector3(px, _trail_height(px, pz) + 0.020, pz)
			var turn := rng.randf() * TAU
			var length := rng.randf_range(0.070, 0.17)
			_add_leaf(leaves, root, Vector3(cos(turn), 0.03, sin(turn)) * length,
				length * 0.16, LITTER[rng.randi_range(0, 3)])
	_finish_leaves("BambooLeafLitter", leaves, false)


func _add_leaf(surface: SurfaceTool, root: Vector3, stem: Vector3, width: float, ink: Color) -> void:
	var wing := stem.cross(Vector3.UP).normalized() * width
	var belly := root + stem * 0.43
	var ridge := belly + Vector3.UP * width * 0.39
	var rim := [root, belly + wing, root + stem, belly - wing]
	for edge in 4:
		var first: Vector3 = rim[edge]
		var next: Vector3 = rim[(edge + 1) % 4]
		var normal := (next - ridge).cross(first - ridge).normalized()
		for point: Vector3 in [ridge, first, next]:
			surface.set_normal(normal)
			surface.set_color(ink if point == ridge else ink.darkened(0.21))
			surface.add_vertex(point)


func _span(start: Vector3, end: Vector3, radius: float) -> Transform3D:
	var offset := end - start
	var basis := Basis(Quaternion(Vector3.UP, offset.normalized()))
	return Transform3D(basis.scaled_local(Vector3(radius, offset.length(), radius)), start.lerp(end, 0.5))


func _batch_stalks(batch_name: String, spans: Array[Transform3D], colors: PackedColorArray) -> void:
	var cylinder := CylinderMesh.new()
	cylinder.height = 1.0
	cylinder.bottom_radius = 1.0
	cylinder.top_radius = 0.93
	cylinder.radial_segments = 6
	cylinder.rings = 0
	var stems := MultiMesh.new()
	stems.transform_format = MultiMesh.TRANSFORM_3D
	stems.use_colors = true
	stems.mesh = cylinder
	stems.instance_count = spans.size()
	for index in spans.size():
		stems.set_instance_transform(index, spans[index])
		stems.set_instance_color(index, colors[index])
	var cluster := MultiMeshInstance3D.new()
	cluster.name = batch_name
	cluster.multimesh = stems
	var material := StandardMaterial3D.new()
	material.roughness = 0.86
	material.vertex_color_use_as_albedo = true
	cluster.material_override = material
	_world.add_child(cluster)


func _finish_leaves(batch_name: String, surface: SurfaceTool, casts_shadow: bool) -> void:
	var cluster := MeshInstance3D.new()
	cluster.name = batch_name
	cluster.mesh = surface.commit()
	if not casts_shadow:
		cluster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.roughness = 0.94
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.vertex_color_use_as_albedo = true
	cluster.material_override = material
	_world.add_child(cluster)
