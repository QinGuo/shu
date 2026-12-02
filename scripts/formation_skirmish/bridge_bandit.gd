extends Node3D

const HAIR := Color("#342b27")
const SKIN := Color("#d4a081")
const BOOTS := Color("#3a332e")
const WRAPS := Color("#c2aa88")
const STEEL := Color("#bbc7c8")
const CLUB := Color("#835b3b")
const REST := Vector3(-0.27, -0.63, 1.12)
const CLUB_LENGTH := 0.51
const SABER_LENGTH := 0.53
const BOOT_HEIGHT := 0.40

var _is_ram := false
var _coat: Color
var _trim: Color
var _torso: Node3D
var _legs: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _elbow: Node3D
var _weapon: Node3D
var _tip: Node3D
var _materials: Dictionary
var _lead := -1.0
var planted_staff := false


func _init(is_ram: bool) -> void:
	_is_ram = is_ram
	_coat = Color("#994f3d") if is_ram else Color("#525069")
	_trim = Color("#bc7860") if is_ram else Color("#86879a")


func _ready() -> void:
	_torso = _joint(self, "Torso", Vector3.UP * 0.56)
	_build_clothes()
	_build_head()
	_build_limbs()
	_build_weapon()


func walk(duration: float, pace: Tween) -> void:
	_lead = -_lead
	pace.tween_method(_step_pose, 0.0, 1.0, duration)


func step(duration: float, pace: Tween, lead: float) -> void:
	set_attack_pose(0.0, 0.0, 0.0, false)
	pace.tween_method(_grounded_step_pose.bind(lead), 0.0, 1.0, duration)


func _grounded_step_pose(progress: float, lead: float) -> void:
	var stride := sin(TAU * progress) * lead
	for index in _legs.size():
		var swing := stride if index == 0 else -stride
		var pitch := swing * (-0.83 if _is_ram else -0.97)
		_legs[index].rotation.x = pitch
		_legs[index].position.y = 0.40 * cos(pitch) + maxf(0.0, swing) * (0.06 if _is_ram else 0.10)
	_torso.rotation.x = absf(stride) * (0.22 if _is_ram else 0.11)
	_torso.rotation.z = stride * 0.08
	_torso.position.y = 0.56 - absf(stride) * 0.06
	_arms[0].rotation.x = 0.22 + stride * 0.37
	_arms[1].rotation.x = REST.x - stride * 0.20


func strike(contact: float, swing: Tween) -> void:
	if _is_ram:
		_pose(swing, Vector3(-0.42, -1.35, 1.58), -0.23, -0.24, contact * 0.40)
		swing.chain()
		_pose(swing, Vector3(-1.38, -0.11, 2.91), 0.45, 0.10, contact * 0.60)
	else:
		_pose(swing, Vector3(-0.75, -1.32, 1.27), -0.11, -0.72, contact * 0.41)
		swing.chain()
		_pose(swing, Vector3(-1.37, -0.25, 3.04), 0.14, 0.37, contact * 0.59)
	swing.chain()
	_pose(swing, REST, 0.0, 0.0, 0.17)


func weapon_tip() -> Vector3:
	return _tip.global_position


func blade_heel() -> Vector3:
	return _weapon.to_global(Vector3.UP * 0.093)


func aim_staff(target: Vector3, weight: float) -> void:
	if weight <= 0.0:
		return
	var shaft := _weapon.global_basis.y
	var delta := target - _weapon.global_position
	var heading := delta.normalized()
	var reach := shaft.length() * (0.084 + CLUB_LENGTH)
	var lean := clampf(delta.length() - reach, -0.15, 0.26)
	_torso.global_position += heading * (lean * weight)
	var turn := Quaternion(shaft.normalized(), heading)
	_weapon.global_basis = Basis(Quaternion.IDENTITY.slerp(turn, weight)) * _weapon.global_basis


func set_attack_pose(load: float, impact: float, follow: float, at_basket: bool) -> void:
	# The legs stay on their own pivots while the chest and weapon shift forward.
	var travel := -0.09 * load + (0.20 if _is_ram else 0.12) * impact
	_torso.position = Vector3(0.0, 0.56 - 0.055 * load - 0.048 * impact, travel)
	_legs[0].position.z = -0.035 + 0.235 * impact
	_legs[1].position.z = 0.035 - 0.09 * load
	_legs[0].rotation.x = 0.14 * load - 0.30 * impact
	_legs[1].rotation.x = -0.25 * load + 0.22 * impact
	if planted_staff:
		_plant_staff_feet(load, impact)
	if _is_ram:
		var low := float(at_basket)
		_torso.rotation = Vector3(-0.25 * load + (0.31 + 0.09 * low) * impact, -0.28 * load, 0.04 * impact)
		_arms[0].rotation = Vector3(0.22 - 0.77 * load - 1.48 * impact, -0.37 * impact, -0.28 + 0.46 * impact)
		_arms[1].rotation = Vector3(REST.x - 1.24 * load - 1.15 * impact, 0.04 * load, 0.28 - 0.37 * impact)
		_elbow.rotation.x = REST.y - 0.49 * load + 0.26 * impact
		_weapon.rotation = Vector3(REST.z + 0.23 * load + (2.51 + 0.24 * low) * impact, 0.0, 0.0)
	else:
		_torso.rotation = Vector3(-0.14 * load + 0.16 * impact, 0.68 * load - 0.56 * impact - 0.29 * follow, -0.09 * impact)
		_arms[0].rotation = Vector3(0.22 - 0.63 * load + 0.30 * impact, -0.36 * load + 0.27 * follow, -0.28 - 0.46 * impact)
		_arms[1].rotation = Vector3(REST.x - 0.86 * load - 1.00 * impact, 1.03 * load + 0.30 * impact - 0.47 * follow, 0.28 - 0.35 * impact)
		_elbow.rotation.x = REST.y - 0.37 * load + 0.47 * impact
		_weapon.rotation.x = REST.z + 0.43 * load + 2.04 * impact


func _plant_staff_feet(load: float, impact: float) -> void:
	var back := smoothstep(0.0, 0.35, load + impact)
	var front := smoothstep(0.40, 0.96, impact)
	_legs[0].position.y = BOOT_HEIGHT + 0.096 * sin(PI * front)
	_legs[0].position.z = -0.035 + 0.235 * front
	_legs[1].position.y = BOOT_HEIGHT + 0.063 * sin(PI * back)
	_legs[1].position.z = 0.035 - 0.09 * back
	_legs[0].rotation.x = 0.0
	_legs[1].rotation.x = 0.0


func _step_pose(progress: float) -> void:
	var stride := sin(progress * PI)
	var swing := stride * _lead
	_legs[0].rotation.x = -0.57 * swing
	_legs[1].rotation.x = 0.57 * swing
	_arms[0].rotation.x = 0.22 + 0.53 * swing
	_arms[1].rotation.x = REST.x - 0.31 * swing
	_torso.rotation.z = swing * 0.10
	_torso.rotation.x = stride * (0.24 if _is_ram else 0.09)


func _pose(swing: Tween, angle: Vector3, lean: float, turn: float, duration: float) -> void:
	swing.tween_property(_arms[1], "rotation:x", angle.x, duration).set_trans(Tween.TRANS_SINE)
	swing.parallel().tween_property(_elbow, "rotation:x", angle.y, duration)
	swing.parallel().tween_property(_weapon, "rotation:x", angle.z, duration)
	swing.parallel().tween_property(_torso, "rotation", Vector3(lean, turn, 0.0), duration)
	swing.parallel().tween_property(_arms[0], "rotation:x", 0.22 + lean * 0.83, duration)


func _build_clothes() -> void:
	var shoulder := 0.263 if _is_ram else 0.208
	var waist := 0.175 if _is_ram else 0.140
	_ring(_torso, Vector3(0, 0.174, 0), shoulder, waist, 0.32, 0.73, _coat)
	_ring(_torso, Vector3(0, -0.120, 0), waist, shoulder * 1.16, 0.27, 0.76, _coat.darkened(0.12))
	_ring(_torso, Vector3(0, 0.02, 0), waist + 0.013, waist + 0.020, 0.063, 0.81, WRAPS.darkened(0.28))
	_ring(_torso, Vector3(0, 0.333, 0.025), 0.078, 0.084, 0.121, 0.94, SKIN)
	for side: float in [-1.0, 1.0]:
		var lapel := _box(_torso, Vector3(0.059, 0.278, 0.029), Vector3(side * 0.066, 0.201, 0.151), _trim)
		lapel.rotation.z = side * -0.55
		var hem := _box(_torso, Vector3(0.107, 0.235, 0.032), Vector3(side * 0.053, -0.112, 0.136), _coat.lightened(0.13))
		hem.rotation = Vector3(-0.25, side * 0.26, side * 0.15)


func _build_head() -> void:
	var head := _joint(_torso, "Head", Vector3(0, 0.487, 0.023))
	_oval(head, Vector3.ZERO, Vector3(0.193, 0.202, 0.175), SKIN)
	_oval(head, Vector3(0, 0.072, -0.059), Vector3(0.209, 0.172, 0.160), HAIR)
	_oval(head, Vector3(0, -0.035, 0.173), Vector3(0.040, 0.048, 0.035), SKIN.lightened(0.10))
	for side: float in [-1.0, 1.0]:
		_oval(head, Vector3(side * 0.185, -0.017, 0.005), Vector3(0.043, 0.061, 0.035), SKIN)
		var eyebrow := _box(head, Vector3(0.063, 0.021, 0.021), Vector3(side * 0.081, 0.041, 0.160), HAIR)
		eyebrow.rotation.z = side * 0.25
		_oval(head, Vector3(side * 0.076, 0.009, 0.170), Vector3(0.025, 0.012, 0.010), HAIR)
	if _is_ram:
		_ring(head, Vector3(0, 0.111, 0.004), 0.198, 0.194, 0.065, 0.93, _coat)
		_oval(head, Vector3(-0.039, 0.228, -0.084), Vector3(0.088, 0.083, 0.083), HAIR)
		_oval(head, Vector3(0, -0.148, 0.079), Vector3(0.144, 0.078, 0.097), HAIR)
		var tie := _box(head, Vector3(0.062, 0.169, 0.029), Vector3(-0.176, 0.062, -0.119), _trim)
		tie.rotation.z = -0.58
	else:
		_build_hat(head)


func _build_hat(head: Node3D) -> void:
	var hat := _joint(head, "RainHat", Vector3(0, 0.151, -0.022))
	hat.rotation.x = 0.12
	_ring(hat, Vector3.UP * 0.029, 0.314, 0.320, 0.051, 0.93, _trim)
	_ring(hat, Vector3.UP * 0.128, 0.064, 0.311, 0.169, 0.93, _coat)
	_oval(hat, Vector3.UP * 0.205, Vector3(0.071, 0.054, 0.067), _trim)
	for slat in range(10):
		var pivot := _joint(hat, "Rib", Vector3.ZERO)
		pivot.rotation.y = TAU * float(slat) / 10.0
		var rib := _box(pivot, Vector3(0.007, 0.008, 0.288), Vector3(0, 0.144, 0.179), _trim)
		rib.rotation.x = 0.60


func _build_limbs() -> void:
	var width := 0.227 if _is_ram else 0.184
	for side: float in [-1.0, 1.0]:
		var leg := _joint(self, "Leg", Vector3(side * width * 0.57, 0.40, 0.035 * side))
		_legs.append(leg)
		_ring(leg, Vector3.DOWN * 0.118, 0.103, 0.091, 0.24, 0.86, BOOTS)
		_ring(leg, Vector3.DOWN * 0.264, 0.084, 0.065, 0.17, 0.94, WRAPS.darkened(0.14))
		_oval(leg, Vector3(0, -0.354, 0.044), Vector3(0.084, 0.049, 0.114), BOOTS)
		var arm := _joint(_torso, "WeaponArm" if side > 0.0 else "FreeArm", Vector3(side * width, 0.252, 0.04))
		_arms.append(arm)
		arm.rotation.z = side * 0.28
		arm.rotation.x = REST.x if side > 0.0 else 0.22
		_ring(arm, Vector3.DOWN * 0.087, 0.097, 0.105, 0.186, 0.90, _coat.darkened(0.23))
		var elbow := _joint(arm, "Elbow", Vector3.DOWN * 0.168)
		elbow.rotation.x = REST.y if side > 0.0 else -0.44
		_ring(elbow, Vector3.DOWN * 0.036, 0.093, 0.084, 0.085, 0.91, WRAPS)
		_ring(elbow, Vector3.DOWN * 0.111, 0.035, 0.057, 0.146, 0.91, SKIN)
		_oval(elbow, Vector3(0, -0.179, 0.017), Vector3(0.050, 0.057, 0.044), SKIN)
		if side > 0.0:
			_elbow = elbow


func _build_weapon() -> void:
	_weapon = _joint(_elbow, "Club" if _is_ram else "Saber", Vector3(0, -0.181, 0.019))
	_weapon.rotation.x = REST.z
	_ring(_weapon, Vector3.UP * 0.013, 0.030, 0.028, 0.146, 0.93, BOOTS)
	if _is_ram:
		_ring(_weapon, Vector3.UP * (0.084 + CLUB_LENGTH * 0.5), 0.071, 0.032, CLUB_LENGTH, 0.93, CLUB)
		_ring(_weapon, Vector3.UP * 0.508, 0.068, 0.067, 0.037, 0.94, CLUB.darkened(0.34))
		_tip = _joint(_weapon, "Tip", Vector3.UP * (0.084 + CLUB_LENGTH))
	else:
		_box(_weapon, Vector3(0.108, 0.029, 0.049), Vector3.UP * 0.085, Color("#af9367"))
		var blade := _ring(_weapon, Vector3(0.024, 0.085 + SABER_LENGTH * 0.5, 0), 0.001, 0.061, SABER_LENGTH, 0.22, STEEL)
		blade.rotation.z = -0.10
		_tip = _joint(_weapon, "Tip", Vector3(0.05, 0.085 + SABER_LENGTH, 0))


func _joint(parent: Node3D, joint_name: String, at: Vector3) -> Node3D:
	var joint := Node3D.new()
	joint.name = joint_name
	joint.position = at
	parent.add_child(joint)
	return joint


func _ring(parent: Node3D, at: Vector3, top: float, bottom: float, height: float, depth: float, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 10
	mesh.rings = 0
	var ring := _part(parent, mesh, at, color)
	ring.scale.z = depth
	return ring


func _oval(parent: Node3D, at: Vector3, radii: Vector3, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 10
	mesh.rings = 5
	_part(parent, mesh, at, color).scale = radii * 2.0


func _box(parent: Node3D, dimensions: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	return _part(parent, mesh, at, color)


func _part(parent: Node3D, mesh: Mesh, at: Vector3, color: Color) -> MeshInstance3D:
	if not _materials.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.86
		_materials[color] = material
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = _materials[color]
	part.position = at
	parent.add_child(part)
	return part
