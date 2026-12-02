extends "res://scripts/formation_skirmish/courtyard_charge_contact_stage.gd"

const FLAGSTONES := ["#918b7e", "#878578", "#9b9486", "#a79a82"]
const OCHRE_TIMBER := Color("#683d30")
const END_GRAIN := Color("#92604a")


func _configure_lighting(sun: DirectionalLight3D, ambient: Environment) -> void:
	super._configure_lighting(sun, ambient)
	if courtyard_hour not in ["申时", "酉时"]:
		sun.rotation_degrees = Vector3(-34, -67, 0)
		sun.light_color = Color("#fff0db")
		sun.light_energy = 0.86
		ambient.ambient_light_energy = 0.49
		ambient.ambient_light_color = Color("#dce7e3")


func _courtyard_palette() -> Array:
	return FLAGSTONES


func _place_paving(palettes: Array[Array], colors: Array, shade := 0.64) -> void:
	var first := _world.get_child_count()
	super._place_paving(palettes, colors, shade * 0.34)
	for index in range(first, _world.get_child_count()):
		var tile := _world.get_child(index) as MultiMeshInstance3D
		var material := tile.material_override as ShaderMaterial
		material.set_shader_parameter("quarried_paving", true)


func _build_courtyard() -> void:
	super._build_courtyard()
	var hall := _world.get_node("TrainingHall") as Node3D
	_build_eaves(hall, [-3.34, -1.12, 1.12, 3.34], 0.60, 2.15, 7.30)
	var gallery := _world.get_node("WestGallery") as Node3D
	_build_eaves(gallery, [-1.58, 0.10, 1.58], 0.47, 1.72, 3.66)
	_hang_gallery_lantern(gallery, Vector3(-0.72, 1.34, 0.63))
	var approach := _world.get_node_or_null("WestGalleryApproach") as Node3D
	if approach != null:
		_build_eaves(approach, [-1.48, 0.02, 1.48], 0.47, 1.72, 3.49)
		_hang_gallery_lantern(approach, Vector3(0.76, 1.34, 0.63))


func _build_eaves(parent: Node3D, columns: Array[float], depth: float, beam: float, span: float) -> void:
	var timber := Node3D.new()
	timber.name = "EavesJoinery"
	parent.add_child(timber)
	_box(timber, Vector3(span, 0.09, 0.10), Vector3(0, beam + 0.04, depth + 0.13), OCHRE_TIMBER)
	for x in columns:
		_box(timber, Vector3(0.35, 0.09, 0.31), Vector3(x, beam - 0.16, depth), OCHRE_TIMBER)
		_box(timber, Vector3(0.43, 0.083, 0.23), Vector3(x, beam - 0.06, depth + 0.09), END_GRAIN)
		_box(timber, Vector3(0.14, 0.09, 0.30), Vector3(x, beam + 0.025, depth + 0.08), OCHRE_TIMBER)
		var brace := _box(timber, Vector3(0.10, 0.31, 0.10), Vector3(x, beam - 0.13, depth + 0.14), OCHRE_TIMBER)
		brace.rotation.x = 0.64


func _hang_gallery_lantern(parent: Node3D, center: Vector3) -> void:
	var frame := Node3D.new()
	frame.name = "GalleryPaperLantern"
	frame.position = center
	parent.add_child(frame)
	_box(frame, Vector3(0.024, 0.32, 0.024), Vector3.UP * 0.26, OCHRE_TIMBER)
	var profile := CylinderMesh.new()
	profile.radial_segments = 10
	profile.top_radius = 0.108
	profile.bottom_radius = 0.089
	profile.height = 0.214
	var paper := _part(frame, profile, Vector3.ZERO, Color("#a94c36"))
	for y: float in [-0.106, 0.109]:
		_box(frame, Vector3(0.19, 0.025, 0.19), Vector3.UP * y, OCHRE_TIMBER)
	_box(frame, Vector3(0.018, 0.10, 0.018), Vector3.DOWN * 0.15, Color("#ca8950"))
	if courtyard_hour == "酉时":
		_light_courtyard_lantern(frame, paper)
