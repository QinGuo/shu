extends "res://scripts/formation_skirmish/bamboo_trial_arrival_stage.gd"

const CONTACT_SHADE := preload("res://scripts/formation_skirmish/bamboo_contact_shade.gdshader")

var _shade_axis := Vector2.RIGHT


func _ready() -> void:
	super._ready()
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE
	var foot := _contact_material(Vector2(0.90, 0.70))
	var basket := _contact_material(Vector2(1.02, 0.88))
	var granite := _contact_material(Vector2(1.31, 1.08))
	for index in _figures.size():
		var cargo: bool = _battle.units[index].get("cargo", false)
		_add_contact_shade(_figures[index], plane, basket if cargo else foot)
	for boulder: MeshInstance3D in _blocking_rocks.values():
		_add_contact_shade(boulder, plane, granite)


func _configure_lighting(sun: DirectionalLight3D, ambient: Environment) -> void:
	super._configure_lighting(sun, ambient)
	sun.light_energy = 0.96
	ambient.ambient_light_energy = 0.49
	var lit := sun.basis.z
	_shade_axis = -Vector2(lit.x, lit.z).normalized()


func _build_trail() -> void:
	super._build_trail()
	var ground := _world.get_node("BambooTrailGround") as MeshInstance3D
	(ground.material_override as ShaderMaterial).set_shader_parameter("weathered_soil", true)


func _build_footing(actor: Node3D, side: Color) -> void:
	_build_thin_footing(actor, side, false, false)


func _contact_material(diameter: Vector2) -> ShaderMaterial:
	var shade := ShaderMaterial.new()
	shade.shader = CONTACT_SHADE
	shade.render_priority = -3
	shade.set_shader_parameter("shade_axis", _shade_axis)
	shade.set_shader_parameter("diameter", diameter)
	return shade


func _add_contact_shade(parent: Node3D, plane: PlaneMesh, material: ShaderMaterial) -> void:
	var shade := MeshInstance3D.new()
	shade.name = "ContactShade"
	shade.mesh = plane
	shade.material_override = material
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Culling accounts for the quad projected below the model in the vertex shader.
	shade.custom_aabb = AABB(Vector3(-1.20, -1.60, -1.20), Vector3(2.40, 2.0, 2.40))
	parent.add_child(shade)
