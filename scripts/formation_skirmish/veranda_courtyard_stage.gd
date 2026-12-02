extends "res://scripts/formation_skirmish/wooden_courtyard_stage.gd"

const TILES := Color("#3e6159")
const WOOD := Color("#49352d")
const WALL := Color("#aca38c")
const PAVEMENT := ["#8b8879", "#838172", "#928c7e", "#a19881"]
const SUNLIT_PAVEMENT := ["#998d7a", "#8d8170", "#a0927f", "#aa957a"]

var frame_live_courtyard := false
var courtyard_hour := ""


func _aim_camera() -> void:
	if not paved_courtyard:
		super._aim_camera()
		return
	_camera.position = Vector3(4.30, 8.9, 11.7)
	_camera.look_at(Vector3(-0.12, 0, -0.87))


func _fit_live_camera() -> void:
	if frame_live_courtyard:
		_frame_live_board(Vector2(80, 74), 18.0)


func _configure_lighting(sun: DirectionalLight3D, ambient: Environment) -> void:
	super._configure_lighting(sun, ambient)
	sun.rotation_degrees = Vector3(-37, -42, 0)
	sun.light_color = Color("#ffe4bd")
	sun.light_energy = 0.88
	ambient.ambient_light_color = Color("#e3e2d6")
	ambient.ambient_light_energy = 0.46
	match courtyard_hour:
		"申时":
			sun.rotation_degrees = Vector3(-29, -67, 0)
			sun.light_color = Color("#ffd1a2")
			sun.light_energy = 0.78
			ambient.ambient_light_color = Color("#e1d9c8")
		"酉时":
			sun.rotation_degrees = Vector3(-20, -87, 0)
			sun.light_color = Color("#efbb92")
			sun.light_energy = 0.35
			ambient.ambient_light_color = Color("#bdcee8")
			ambient.ambient_light_energy = 0.49


func _backdrop_tint() -> Color:
	match courtyard_hour:
		"申时":
			return Color("#d3c6b4")
		"酉时":
			return Color("#a0b0ce")
	return super._backdrop_tint()


func _courtyard_palette() -> Array:
	return SUNLIT_PAVEMENT if paved_courtyard else PAVEMENT


func _build_courtyard() -> void:
	super._build_courtyard()
	var landing := Node3D.new()
	landing.name = "SouthApproach"
	landing.position = Vector3(-0.24, 0, 3.78)
	_world.add_child(landing)
	var path := _terrain_material(Color("#8c8674"), 0.52)
	for row in range(4):
		var y := -0.11 - row * 0.065
		for column in range(3):
			var paver := _box(landing, Vector3(0.58, 0.25, 0.46), Vector3((column - 1) * 0.61, y, row * 0.48), STONE)
			paver.material_override = path
		for side: float in [-1.0, 1.0]:
			var curb := _box(landing, Vector3(0.17, 0.30, 0.47), Vector3(side * 0.99, y, row * 0.48), STONE)
			curb.material_override = path


func _build_courtyard_ground(earth: Material) -> void:
	_box(_world, Vector3(23.0, 0.22, 9.26), Vector3(0, -0.19, -0.85), STONE).material_override = earth
	var slope := _terrain_material(Color("#5b6049"), 0.86)
	_box(_world, Vector3(23.0, 0.36, 4.8), Vector3(0, -0.43, 5.7), STONE).material_override = slope
	_box(_world, Vector3(18.8, 0.39, 3.9), Vector3(0, 0.06, -6.70), STONE).material_override = slope


func _build_training_hall() -> void:
	var hall := Node3D.new()
	hall.name = "TrainingHall"
	hall.position = Vector3(-2.66, 0, -4.53)
	_world.add_child(hall)
	var footing := _terrain_material(Color("#7a7c70"), 0.56)
	_box(hall, Vector3(7.12, 0.37, 2.40), Vector3(0, 0.075, -0.35), STONE).material_override = footing
	_box(hall, Vector3(7.16, 0.09, 2.47), Vector3(0, 0.265, -0.35), STONE).material_override = footing
	_box(hall, Vector3(6.82, 2.11, 0.20), Vector3(0, 1.29, -1.34), WALL)
	_box(hall, Vector3(7.05, 0.19, 0.19), Vector3(0, 2.15, 0.60), WOOD)
	for x: float in [-3.34, -1.12, 1.12, 3.34]:
		_box(hall, Vector3(0.40, 0.15, 0.40), Vector3(x, 0.39, 0.60), STONE).material_override = footing
		_box(hall, Vector3(0.20, 1.66, 0.20), Vector3(x, 1.24, 0.60), WOOD)
		_box(hall, Vector3(0.33, 0.13, 0.34), Vector3(x, 1.98, 0.60), WOOD.lightened(0.14))
	_small_stair(hall, Vector3(0, 0, 0.97), 2.24, 3, footing)
	for x: float in [-2.17, 2.17]:
		_build_lattice(hall, Vector3(x, 1.27, -1.23))
		_box(hall, Vector3(0.038, 0.24, 0.038), Vector3(x, 1.89, 0.69), WOOD)
		var lamp := CylinderMesh.new()
		lamp.radial_segments = 8
		lamp.top_radius = 0.12
		lamp.bottom_radius = 0.10
		lamp.height = 0.23
		var lantern := _part(hall, lamp, Vector3(x, 1.68, 0.69), Color("#a85439"))
		if courtyard_hour == "酉时":
			_light_courtyard_lantern(hall, lantern)
	_box(hall, Vector3(1.45, 1.84, 0.095), Vector3(0, 1.17, -1.20), WOOD.darkened(0.22))
	_box(hall, Vector3(0.05, 1.78, 0.12), Vector3(0, 1.17, -1.14), WOOD.lightened(0.12))
	_tile_roof(hall, Vector3(0, 2.81, -0.22), 7.62, 1.44, 0.63)


func _light_courtyard_lantern(hall: Node3D, lantern: MeshInstance3D) -> void:
	var paper := lantern.material_override as StandardMaterial3D
	paper.albedo_color = Color("#d28a50")
	paper.emission_enabled = true
	paper.emission = Color("#ffb66e")
	paper.emission_energy_multiplier = 0.68
	var glow := OmniLight3D.new()
	glow.position = lantern.position + Vector3(0, -0.14, 0.12)
	glow.light_color = Color("#ffc393")
	glow.light_energy = 0.7
	glow.omni_range = 3.0
	hall.add_child(glow)


func _build_lattice(parent: Node3D, at: Vector3) -> void:
	_box(parent, Vector3(1.47, 0.94, 0.13), at, WOOD)
	_box(parent, Vector3(1.24, 0.76, 0.14), at + Vector3.FORWARD * 0.01, Color("#79634b"))
	for span in range(-3, 4):
		_box(parent, Vector3(0.035, 0.78, 0.045), at + Vector3(span * 0.16, 0, 0.075), WOOD.lightened(0.18))
	for rail: float in [-0.73, -0.24, 0.24, 0.73]:
		_box(parent, Vector3(1.27, 0.034, 0.05), at + Vector3(0, rail * 0.39, 0.09), WOOD)


func _build_rear_wall(granite: Material) -> void:
	var wall := Node3D.new()
	wall.name = "GardenWall"
	wall.position = Vector3(0, 0, -4.58)
	_world.add_child(wall)
	var plaster := _terrain_material(WALL, 0.12)
	for span: Vector2 in [Vector2(0.84, 3.35), Vector2(5.23, 8.72)]:
		var width := span.y - span.x
		var center := (span.x + span.y) * 0.5
		_box(wall, Vector3(width, 0.37, 0.53), Vector3(center, 0.18, 0), STONE).material_override = granite
		_box(wall, Vector3(width, 1.13, 0.32), Vector3(center, 0.88, 0), WALL).material_override = plaster
		_box(wall, Vector3(width + 0.06, 0.09, 0.57), Vector3(center, 1.44, 0), TILES.darkened(0.16))
		_tile_roof(wall, Vector3(center, 1.61, 0), width + 0.12, 0.30, 0.15)
	var gate := Node3D.new()
	gate.name = "GardenGate"
	gate.position = Vector3(4.29, 0, 0)
	wall.add_child(gate)
	for side: float in [-1.0, 1.0]:
		var x := side * 0.94
		_box(gate, Vector3(0.37, 0.30, 0.60), Vector3(x, 0.17, 0.04), STONE).material_override = granite
		_box(gate, Vector3(0.24, 1.63, 0.26), Vector3(x, 1.05, 0.02), WOOD)
		_box(gate, Vector3(0.32, 0.16, 0.35), Vector3(x, 1.83, 0.03), WOOD.lightened(0.13))
		var leaf := _box(gate, Vector3(0.70, 1.28, 0.10), Vector3(side * 0.78, 0.96, -0.22), WOOD.lightened(0.08))
		leaf.rotation.y = side * 1.17
	_box(gate, Vector3(2.21, 0.20, 0.37), Vector3(0, 1.80, 0), WOOD)
	_box(gate, Vector3(1.59, 0.33, 1.36), Vector3(0, 0.11, -0.41), STONE).material_override = granite
	_small_stair(gate, Vector3(0, 0, 0.34), 1.62, 3, granite)
	_tile_roof(gate, Vector3(0, 2.45, -0.07), 2.77, 0.72, 0.49)


func _small_stair(parent: Node3D, at: Vector3, width: float, count: int, stone: Material) -> void:
	for index in range(count):
		var rise := 0.10 * (count - index)
		var tread := _box(parent, Vector3(width + index * 0.08, rise, 0.26), at + Vector3(0, rise * 0.5 - 0.035, 0.24 * index), STONE)
		tread.material_override = stone


func _plant_courtyard_trees(rng: RandomNumberGenerator) -> void:
	_pine(Vector3(7.04, 0.26, -5.48), 1.63, -0.62, rng)
	_pine(Vector3(3.21, 0.26, -7.78), 1.28, 0.27, rng)
	_pine(Vector3(-6.94, 0, -4.26), 1.13, -0.24, rng)
	for at: Vector3 in [Vector3(5.79, 0.26, -5.86), Vector3(8.06, 0.26, -5.29)]:
		_bamboo(at, rng)


func _bamboo(at: Vector3, rng: RandomNumberGenerator) -> void:
	var leaf := SphereMesh.new()
	leaf.radial_segments = 5
	leaf.rings = 2
	for index in range(6):
		var height := rng.randf_range(1.5, 2.9)
		var base := at + Vector3((index - 2) * 0.16, 0, rng.randf_range(-0.23, 0.23))
		var lean := rng.randf_range(-0.16, 0.16)
		var stem := _box(_world, Vector3(0.040, height, 0.038), base + Vector3(0, height * 0.5, 0), Color("#556448").lightened(index * 0.04))
		stem.rotation.z = lean
		for tier in range(3):
			var y := height * (0.52 + 0.16 * tier)
			var direction := -1 if (index + tier) % 2 == 0 else 1
			var offset := Vector3(direction * 0.16 - lean * (y - height * 0.5), y, 0)
			var plume := _part(_world, leaf, base + offset, Color("#4c6354").lightened(0.06 * tier))
			plume.scale = Vector3(0.64, 0.24, 0.28)
			plume.rotation.z = -direction * 0.29


func _build_planting_bed(at: Vector3, length: float, rng: RandomNumberGenerator) -> void:
	var coping := _terrain_material(Color("#797e6d"), 0.52)
	_box(_world, Vector3(length, 0.25, 0.70), at + Vector3.UP * 0.08, STONE).material_override = coping
	_box(_world, Vector3(length - 0.18, 0.062, 0.54), at + Vector3.UP * 0.21, Color("#4e4d39"))
	var foliage := SphereMesh.new()
	foliage.radial_segments = 8
	foliage.rings = 4
	for index in range(11):
		var x := (float(index) / 10.0 - 0.5) * (length - 0.38)
		var center := at + Vector3(x, rng.randf_range(0.29, 0.40), rng.randf_range(-0.15, 0.15))
		var ink := Color("#506344").lightened(rng.randf_range(-0.04, 0.17))
		var leaves := _part(_world, foliage, center, ink)
		leaves.scale = Vector3(rng.randf_range(0.23, 0.37), rng.randf_range(0.18, 0.28), 0.28)
		leaves.rotation.z = rng.randf_range(-0.42, 0.42)
	for x: float in [-0.75, 0.18, 0.69]:
		_grass(at + Vector3(x, 0.23, 0.13), rng)
