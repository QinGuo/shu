extends "res://scripts/formation_skirmish/wooden_formation_stage.gd"

const BEAM := Color("#453226")
const PLASTER := Color("#a59b7f")
const ROOF := Color("#386863")
const COURT_PAVING := ["#827a65", "#8c806d", "#7d8477", "#ae916b"]


func _aim_camera() -> void:
	_camera.position = Vector3(3.7, 10.0, 11.6)
	_camera.look_at(Vector3(-0.27, 0.0, -0.92))


func _configure_lighting(sun: DirectionalLight3D, ambient: Environment) -> void:
	super._configure_lighting(sun, ambient)
	sun.rotation_degrees = Vector3(-40, -48, 0)
	sun.light_color = Color("#fbe4bd")
	ambient.ambient_light_color = Color("#dbe4df")


func _build_courtyard() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1096
	var earth := _terrain_material(Color("#646550"), 0.91)
	_build_courtyard_ground(earth)
	_pave_court(rng, _courtyard_palette())
	_build_training_hall()

	var granite := _terrain_material(Color("#616e64"), 0.45)
	_build_mountain_obstacles(null, granite)
	var rules := _battle as WoodenFormationRules
	var north_wall := _world_position(Vector2i(rules.gate.cell.x, 0))
	_box(_world, Vector3(0.45, 0.46, 0.75), north_wall + Vector3(0, 0.22, -0.67), STONE).material_override = granite
	_box(_world, Vector3(0.53, 0.09, 0.77), north_wall + Vector3(0, 0.48, -0.67), STONE)
	var next_wall := _world_position(Vector2i(rules.gate.cell.x, 1))
	var joint := _box(_world, Vector3(0.38, 0.37, 0.51), north_wall.lerp(next_wall, 0.5) + Vector3.UP * 0.18, STONE)
	joint.rotation.y = 0.52
	joint.material_override = granite
	_build_rear_wall(granite)

	_build_planting_bed(Vector3(-3.85, 0, 3.42), 2.55, rng)
	_build_planting_bed(Vector3(3.0, 0, 3.46), 2.4, rng)
	_plant_courtyard_trees(rng)


func _build_courtyard_ground(earth: Material) -> void:
	_box(_world, Vector3(23.0, 0.2, 13.5), Vector3(0, -0.20, 1.2), STONE).material_override = earth


func _plant_courtyard_trees(rng: RandomNumberGenerator) -> void:
	_pine(Vector3(4.6, 0, -3.98), 1.42, -0.27, rng)
	_pine(Vector3(6.85, 0, -1.94), 1.10, 0.34, rng)
	_pine(Vector3(-6.4, 0, -3.9), 1.09, -0.24, rng)


func _courtyard_palette() -> Array:
	return COURT_PAVING


func _paving_tone(at: Vector3, tone: int) -> int:
	var rules := _battle as WoodenFormationRules
	var south := _world_position(Vector2i(rules.gate.cell.x, rules.board_size.y - 1))
	if absf(at.z - south.z) < 0.58 or (at.z > south.z and absf(at.x - south.x) < 1.15):
		return 3 if tone != 1 else 1
	return 2 if tone == 3 else tone


func _build_rear_wall(granite: Material) -> void:
	var base := _box(_world, Vector3(5.48, 0.49, 0.42), Vector3(4.65, 0.23, -4.44), STONE)
	base.material_override = granite
	for index in range(7):
		_box(_world, Vector3(0.77, 0.10, 0.51), Vector3(2.31 + index * 0.78, 0.49, -4.44), STONE.lightened(0.12))


func _build_training_hall() -> void:
	var hall := Node3D.new()
	hall.name = "TrainingHall"
	hall.position = Vector3(-1.45, 0, -4.49)
	_world.add_child(hall)
	var foundation := _terrain_material(Color("#6f7468"), 0.59)
	_box(hall, Vector3(6.95, 0.22, 2.66), Vector3(0, 0.09, -0.08), STONE).material_override = foundation
	_box(hall, Vector3(6.62, 1.79, 0.21), Vector3(0, 1.08, -1.22), PLASTER)
	_box(hall, Vector3(6.82, 0.22, 0.25), Vector3(0, 1.88, 0.75), BEAM)
	for x: float in [-3.27, -1.10, 1.10, 3.27]:
		_box(hall, Vector3(0.34, 0.17, 0.32), Vector3(x, 0.24, 0.75), STONE)
		_box(hall, Vector3(0.19, 1.54, 0.19), Vector3(x, 1.06, 0.75), BEAM)
		_box(hall, Vector3(0.30, 0.17, 0.34), Vector3(x, 1.72, 0.75), BEAM.lightened(0.15))
	for run in range(3):
		var run_height := 0.16 - run * 0.055
		_box(hall, Vector3(2.1, run_height, 0.22), Vector3(0, run_height * 0.5, 1.24 + run * 0.22), STONE).material_override = foundation
	for x: float in [-2.21, 2.21]:
		_box(hall, Vector3(1.35, 0.84, 0.05), Vector3(x, 1.14, -1.10), BEAM)
		for slat in range(-3, 4):
			_box(hall, Vector3(0.029, 0.72, 0.04), Vector3(x + slat * 0.16, 1.14, -1.06), PLASTER.darkened(0.24))
		_box(hall, Vector3(1.22, 0.04, 0.04), Vector3(x, 1.13, -1.03), PLASTER.darkened(0.24))
	_box(hall, Vector3(7.41, 0.16, 0.16), Vector3(0, 2.84, -0.15), ROOF.darkened(0.33))
	for side: float in [-1.0, 1.0]:
		for course in range(3):
			var at := Vector3(0, 2.72 - course * 0.25, -0.15 + side * (0.28 + course * 0.56))
			var row := _box(hall, Vector3(7.34, 0.15, 0.64), at, ROOF.lightened(course * 0.048))
			row.rotation.x = side * 0.42
			_add_roof_tile_joints(row)


func _add_roof_tile_joints(row: MeshInstance3D) -> void:
	var rib := BoxMesh.new()
	rib.size = Vector3(0.062, 0.065, 0.63)
	var material := StandardMaterial3D.new()
	material.albedo_color = ROOF.darkened(0.24)
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = rib
	batch.instance_count = 25
	for column in batch.instance_count:
		batch.set_instance_transform(column, Transform3D(Basis.IDENTITY, Vector3((column - 12) * 0.30, 0.084, 0)))
	var joints := MultiMeshInstance3D.new()
	joints.multimesh = batch
	joints.material_override = material
	joints.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	row.add_child(joints)


func _build_planting_bed(at: Vector3, length: float, rng: RandomNumberGenerator) -> void:
	_box(_world, Vector3(length, 0.28, 0.77), at + Vector3.UP * 0.10, STONE)
	_box(_world, Vector3(length - 0.13, 0.065, 0.64), at + Vector3.UP * 0.24, Color("#4e4936"))
	var foliage := SphereMesh.new()
	foliage.radial_segments = 7
	foliage.rings = 4
	for index in range(7):
		var x := (float(index) / 6.0 - 0.5) * (length - 0.45)
		var center := at + Vector3(x, 0.31, rng.randf_range(-0.10, 0.10))
		var leaves := Color("#4b613e").lightened(rng.randf_range(0.0, 0.14))
		var bush := _part(_world, foliage, center, leaves)
		bush.scale = Vector3(rng.randf_range(0.34, 0.49), rng.randf_range(0.26, 0.40), 0.46)
		var crown := _part(_world, foliage, center + Vector3(0.04, 0.10, -0.055), leaves.lightened(0.10))
		crown.scale = Vector3(0.27, rng.randf_range(0.16, 0.28), 0.25)
