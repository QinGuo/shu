extends "res://scripts/formation_skirmish/duel_formation_stage.gd"

const GRAIN := preload("res://scripts/formation_skirmish/wooden_puppet.gdshader")
const LACQUER := {
	"center_dummy": Color("#963f32"),
	"north_dummy": Color("#a78a47"),
	"south_dummy": Color("#4f7474"),
	"ram": Color("#a34332"),
	"sweep": Color("#5d6f91"),
}
const HARDWARE := Color("#796449")

var solid_wooden_figures := false
var _wooden_sprites: Dictionary
var _wood_material: ShaderMaterial
var _puppet_torsos: Dictionary
var _puppet_arms: Dictionary
var _puppet_tips: Dictionary[int, Node3D] = {}
var _puppet_wheels: Dictionary[int, Array] = {}


func _ready() -> void:
	if solid_wooden_figures:
		_wood_material = ShaderMaterial.new()
		_wood_material.shader = GRAIN
		_wood_material.set_shader_parameter("wood", Color("#a87846"))
	else:
		_wooden_sprites = JSON.parse_string(FileAccess.get_file_as_string(WOODEN_SPRITES)).sprites
	super._ready()


func _build_wooden_puppet(figure: Node3D, index: int, id: String) -> void:
	var lacquer: Color = LACQUER.get(id, Color("#775440"))
	var heel := _wooden_cylinder(figure, 0.23, 0.29, 0.14, Vector3.UP * 0.10, HARDWARE)
	heel.name = "Heel"
	_wooden_cylinder(figure, 0.18, 0.21, 0.074, Vector3.UP * 0.20, lacquer.darkened(0.23))
	_wooden_cylinder(figure, 0.11, 0.145, 0.52, Vector3.UP * 0.44, HARDWARE).material_override = _wood_material

	var torso := Node3D.new()
	torso.name = "WoodenTorso"
	torso.position.y = 0.71
	figure.add_child(torso)
	_puppet_torsos[index] = torso
	_wooden_cylinder(torso, 0.255, 0.204, 0.36, Vector3.UP * 0.09, HARDWARE).material_override = _wood_material
	_wooden_cylinder(torso, 0.213, 0.21, 0.077, Vector3.DOWN * 0.068, lacquer)
	_box(torso, Vector3(0.29, 0.19, 0.052), Vector3(0, 0.116, 0.222), lacquer)
	for x: float in [-0.104, 0.104]:
		_box(torso, Vector3(0.043, 0.045, 0.035), Vector3(x, 0.11, 0.251), HARDWARE.lightened(0.27))

	_wooden_cylinder(torso, 0.151, 0.143, 0.218, Vector3.UP * 0.381, HARDWARE).material_override = _wood_material
	_wooden_cylinder(torso, 0.129, 0.197, 0.085, Vector3.UP * 0.511, lacquer.darkened(0.14))
	_box(torso, Vector3(0.151, 0.031, 0.013), Vector3(0, 0.403, 0.144), Color("#39281a"))
	for direction: int in [-1, 1]:
		var arm := Node3D.new()
		arm.name = "StrikingArm" if direction == 1 else "OtherArm"
		arm.position = Vector3(0.215 * direction, 0.173, 0.022)
		torso.add_child(arm)
		var axle := _wooden_cylinder(arm, 0.094, 0.094, 0.077, Vector3(0.026 * direction, 0, 0), HARDWARE)
		axle.rotation.z = PI * 0.5
		var length := 0.37 if direction == 1 else 0.26
		var beam := _wooden_cylinder(arm, 0.067, 0.091, length, Vector3(0.042 * direction, -0.027, length * 0.5), HARDWARE)
		beam.rotation.x = PI * 0.5
		beam.material_override = _wood_material
		var cuff := _wooden_cylinder(arm, 0.073, 0.074, 0.073, Vector3(0.042 * direction, -0.027, length - 0.042), lacquer)
		cuff.rotation.x = PI * 0.5
		if direction == 1:
			_puppet_arms[index] = arm
			if id == "north_dummy":
				_box(arm, Vector3(0.28, 0.051, 0.071), Vector3(0.04, 0.021, 0.31), HARDWARE.lightened(0.21))
	if id == "ram" or _battle.units[index].get("advances", false):
		_build_ram_bar(torso, index, lacquer)
	elif id == "sweep":
		_build_sweep_staff(_puppet_arms[index], index, lacquer)
	if _battle.units[index].get("advances", false):
		_build_mobile_wheels(figure, index)


func _build_mobile_wheels(figure: Node3D, index: int) -> void:
	var wheels: Array[Node3D] = []
	for side: float in [-1.0, 1.0]:
		var wheel := Node3D.new()
		wheel.name = "WoodenWheel"
		wheel.position = Vector3(side * 0.245, 0.15, 0.0)
		figure.add_child(wheel)
		var disc := _wooden_cylinder(wheel, 0.15, 0.15, 0.076, Vector3.ZERO, HARDWARE.darkened(0.20))
		disc.rotation.z = PI * 0.5
		for angle: float in [0.0, PI * 0.5]:
			var brace := _box(wheel, Vector3(0.012, 0.24, 0.039), Vector3(side * 0.043, 0, 0), HARDWARE.lightened(0.38))
			brace.rotation.x = angle
		wheels.append(wheel)
	_puppet_wheels[index] = wheels


func _build_ram_bar(torso: Node3D, index: int, lacquer: Color) -> void:
	var bumper := _box(torso, Vector3(0.53, 0.18, 0.15), Vector3(0, 0.105, 0.33), lacquer)
	bumper.name = "RamBar"
	for x: float in [-0.18, 0.18]:
		_box(bumper, Vector3(0.058, 0.19, 0.16), Vector3(x, 0, 0.027), HARDWARE.lightened(0.15))
	_set_tip(index, bumper, Vector3(0, 0.018, 0.082))


func _build_sweep_staff(arm: Node3D, index: int, lacquer: Color) -> void:
	var shaft := _wooden_cylinder(arm, 0.043, 0.043, 0.92, Vector3(-0.15, 0.006, 0.335), HARDWARE)
	shaft.name = "SweepStaff"
	shaft.rotation.z = PI * 0.50
	shaft.material_override = _wood_material
	for side: float in [-1.0, 1.0]:
		_wooden_cylinder(shaft, 0.050, 0.050, 0.095, Vector3.UP * side * 0.42, lacquer)
	_set_tip(index, shaft, Vector3.UP * -0.46)


func _set_tip(index: int, parent: Node3D, at: Vector3) -> void:
	var tip := Node3D.new()
	tip.name = "ContactTip"
	tip.position = at
	parent.add_child(tip)
	_puppet_tips[index] = tip


func _wooden_cylinder(parent: Node3D, top: float, bottom: float, height: float, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 8
	return _part(parent, mesh, at, color)


func _play_step(index: int, cell: Vector2i, duration: float) -> void:
	var distance_moved := _actors[index].position.distance_to(_world_position(cell))
	super._play_step(index, cell, duration)
	if _puppet_wheels.has(index):
		var spin := _presentation_tween().set_parallel(true)
		for wheel: Node3D in _puppet_wheels[index]:
			spin.tween_property(wheel, "rotation:x", wheel.rotation.x + distance_moved / 0.15, duration)
	if not _puppet_tips.has(index):
		return
	var torso: Node3D = _puppet_torsos[index]
	var lean := 0.19 if _battle.units[index].id == "ram" or _puppet_wheels.has(index) else 0.08
	var roll := _presentation_tween()
	roll.tween_property(torso, "rotation:x", lean, duration * 0.44)
	roll.tween_property(torso, "rotation:x", 0.0, duration * 0.56)


func _strike(event: Dictionary) -> void:
	var index: int = event.index
	var torso := _puppet_torsos.get(index) as Node3D
	if torso == null:
		super._strike(event)
		return
	_face(_actors[index], _world_position(event.to) - _world_position(event.from))
	var arm: Node3D = _puppet_arms[index]
	var basic: Dictionary = event.get("basic_attack", {})
	if _battle.units[index].id == "ram" or _puppet_wheels.has(index):
		_play_bump(index, torso, arm)
		return
	if basic.get("effect") == "shot":
		var release := _presentation_tween()
		release.tween_property(arm, "rotation:x", -0.19, PUSH_CONTACT * 0.55)
		release.tween_property(arm, "rotation:x", 0.13, PUSH_CONTACT * 0.45)
		release.tween_property(arm, "rotation:x", 0.0, 0.16).set_trans(Tween.TRANS_SINE)
		return
	var swing := _presentation_tween().set_parallel(true)
	swing.tween_property(torso, "rotation:y", -0.47, 0.06)
	swing.tween_property(arm, "rotation:x", -0.45, 0.06)
	swing.chain().tween_property(torso, "rotation:y", 0.57, PUSH_CONTACT - 0.06).set_trans(Tween.TRANS_QUAD)
	swing.parallel().tween_property(arm, "rotation:x", 0.18, PUSH_CONTACT - 0.06).set_trans(Tween.TRANS_QUAD)
	swing.chain().tween_property(torso, "rotation:y", 0.0, 0.17).set_trans(Tween.TRANS_SINE)
	swing.parallel().tween_property(arm, "rotation:x", 0.0, 0.17).set_trans(Tween.TRANS_SINE)


func _play_bump(index: int, torso: Node3D, arm: Node3D) -> void:
	var body := _figures[index]
	var bump := _presentation_tween().set_parallel(true)
	bump.tween_property(torso, "rotation:x", -0.20, 0.065)
	bump.tween_property(body, "position:z", -0.09, 0.065)
	bump.chain().tween_property(torso, "rotation:x", 0.39, PUSH_CONTACT - 0.065)
	bump.parallel().tween_property(body, "position:z", 0.37, PUSH_CONTACT - 0.065)
	bump.parallel().tween_property(arm, "rotation:x", 0.20, PUSH_CONTACT - 0.065)
	bump.chain().tween_property(torso, "rotation:x", 0.0, 0.20).set_trans(Tween.TRANS_SINE)
	bump.parallel().tween_property(body, "position:z", 0.0, 0.20).set_trans(Tween.TRANS_SINE)
	bump.parallel().tween_property(arm, "rotation:x", 0.0, 0.20).set_trans(Tween.TRANS_SINE)


func _basic_attack_origin(hit: Dictionary) -> Vector2:
	var tip := _puppet_tips.get(hit.index) as Node3D
	if tip != null:
		return _camera.unproject_position(tip.global_position)
	return super._basic_attack_origin(hit)


func _draw_basic_attack(canvas: Control, from: Vector2, to: Vector2, elapsed: float, blade: Color, effect: String) -> void:
	if not solid_wooden_figures or effect != "shot":
		super._draw_basic_attack(canvas, from, to, elapsed, blade, effect)
		return
	var flight := (elapsed - 0.025) / (PUSH_CONTACT - 0.025)
	if flight > 0.0 and flight <= 1.0:
		var tip := from.lerp(to, flight)
		var tail := tip.move_toward(from, 20.0)
		canvas.draw_line(tail, tip, Color("#51402c"), 5.0, true)
		canvas.draw_line(tail, tip, Color("#f0d385"), 2.1, true)
