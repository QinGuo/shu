extends Node3D

const COAT := Color("#283744")
const TEAL := Color("#477a77")
const LINING := Color("#88aca1")
const GOLD := Color("#aa8553")
const HAIR := Color("#312827")
const STRAND := Color("#443532")
const SKIN := Color("#edb993")
const LEATHER := Color("#413531")
const STEEL := Color("#c3d2cf")
const SHOULDER_REST := -0.32
const ELBOW_REST := -0.51
const BLADE_REST := 0.99
const BLADE_LEAN := -0.30
const BLADE_BASE := 0.0885
const BLADE_LENGTH := 0.493
const JACKET_HEIGHT := 0.56
const FREE_SHOULDER_REST := 0.20
const FREE_ELBOW_REST := -0.38
const BOOT_HEIGHT := 0.36
const BOOT_STAGGER := 0.03

var _materials: Dictionary
var _jacket: Node3D
var _sword_shoulder: Node3D
var _sword_elbow: Node3D
var _free_shoulder: Node3D
var _free_elbow: Node3D
var _sword: Node3D
var _blade_material: StandardMaterial3D
var _ponytail: Node3D
var _legs: Array[Node3D] = []
var _lead_foot := 1.0
var _guard_motion: Tween
var _guard_weight := 0.0
var planted_guard := false


func _ready() -> void:
	_jacket = _joint(self, "Jacket", Vector3.UP * JACKET_HEIGHT)
	_build_clothes()
	_build_head()
	_build_arms()
	_build_boots()


func walk(duration: float, pace: Tween) -> void:
	_lead_foot *= -1.0
	pace.tween_method(_walk_pose, 0.0, 1.0, duration)


func step(duration: float, pace: Tween, lead: float) -> void:
	pace.tween_method(_step_pose.bind(lead), 0.0, 1.0, duration)


func _step_pose(progress: float, lead: float) -> void:
	var stride := sin(TAU * progress) * lead
	for index in _legs.size():
		var swing := stride if index == 0 else -stride
		var pitch := -0.94 * swing
		_legs[index].rotation.x = pitch
		_legs[index].position.y = BOOT_HEIGHT * cos(pitch) + maxf(0.0, swing) * 0.09
	_jacket.position.y = JACKET_HEIGHT - 0.055 * absf(stride)
	_jacket.rotation.x = 0.10 * absf(stride)
	_jacket.rotation.z = stride * 0.10
	_ponytail.rotation.x = 0.17 * absf(stride)


func show_recoil(progress: float, steps: int, stride: float, lead: int) -> void:
	var sway := _plant_boots(progress, steps, -stride, lead)
	var lift := absf(sway)
	_jacket.position.y = JACKET_HEIGHT - 0.065 * (1.0 - progress) - 0.028 * lift
	_jacket.rotation.x = -0.34 * (1.0 - progress)
	_jacket.rotation.z = 0.13 * sway
	_ponytail.rotation.x = 0.24 * (1.0 - progress) + 0.06 * lift


func step_planted(duration: float, pace: Tween, stride: float, lead: int) -> void:
	pace.tween_method(_planted_step_pose.bind(stride, lead), 0.0, 1.0, duration).set_trans(Tween.TRANS_SINE)


func _planted_step_pose(progress: float, stride: float, lead: int) -> void:
	var sway := _plant_boots(progress, 2, stride, lead)
	var lift := absf(sway)
	_jacket.position.y = JACKET_HEIGHT - 0.042 * lift
	_jacket.rotation.x = 0.12 * sin(PI * progress)
	_jacket.rotation.z = 0.11 * sway
	_ponytail.rotation.x = 0.16 * sin(PI * progress)


# Positive stride follows the actor's facing. Negative stride plants the boot during recoil.
func _plant_boots(progress: float, steps: int, stride: float, lead: int) -> float:
	var travelled := progress * steps
	# Half strides at each end keep the standing pose continuous.
	var segment := floori(travelled + 0.5)
	var start := maxf(-0.5, -float(segment))
	var end := minf(0.5, float(steps - segment))
	var offset := travelled - segment
	var arc := inverse_lerp(start, end, offset)
	var lift := sin(PI * arc)
	var lifted := (lead + segment) % 2
	for index in 2:
		var boot := _legs[index]
		var swinging := index == lifted
		var reach := lerpf(start, end, smoothstep(0.0, 1.0, arc)) if swinging else -offset
		boot.position.z = BOOT_STAGGER * (2 * index - 1) + stride * reach
		boot.position.y = BOOT_HEIGHT + (lift * 0.13 if swinging else 0.0)
		boot.rotation.x = signf(stride) * 0.21 * lift if swinging else 0.0
	return lift * (2 * lifted - 1)


func receive_charge(away: Vector3, recovery: Tween) -> void:
	_charge_pose(1.0, away)
	recovery.tween_method(_charge_pose.bind(away), 1.0, 0.0, 0.22) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _charge_pose(weight: float, away: Vector3) -> void:
	_jacket.position = Vector3.UP * (JACKET_HEIGHT - 0.11 * weight) + away * (0.10 * weight)
	_jacket.rotation = Vector3(away.z * 0.53, 0.0, -away.x * 0.42) * weight
	_sword_shoulder.rotation.x = lerpf(SHOULDER_REST, -0.82, weight)
	_sword_elbow.rotation.x = lerpf(ELBOW_REST, -0.77, weight)
	_sword.rotation.x = lerpf(BLADE_REST, 1.45, weight)
	_free_shoulder.rotation.x = lerpf(FREE_SHOULDER_REST, -0.54, weight)
	_free_shoulder.rotation.z = lerpf(-0.17, -0.52, weight)
	_ponytail.rotation.x = -0.25 * weight


func blade_tip() -> Vector3:
	return _sword.to_global(Vector3.UP * (BLADE_BASE + BLADE_LENGTH))


func show_closing_pose(lower: float, bow: float) -> void:
	_jacket.rotation = Vector3(bow, 0, 0)
	_ponytail.rotation.x = -bow * 0.40
	_sword_shoulder.rotation.x = lerpf(SHOULDER_REST, 0.11, lower)
	_sword_elbow.rotation.x = lerpf(ELBOW_REST, -0.26, lower)
	_sword.rotation.x = lerpf(BLADE_REST, 2.35, lower)


func show_retreat_pose(weight: float) -> void:
	_jacket.rotation = Vector3(0.44 * weight, 0.0, -0.16 * weight)
	_jacket.position = Vector3(-0.045 * weight, JACKET_HEIGHT - 0.15 * weight, -0.04 * weight)
	_sword_shoulder.rotation = Vector3(lerpf(SHOULDER_REST, -0.23, weight), 0.0, 0.17)
	_sword_elbow.rotation.x = lerpf(ELBOW_REST, -0.12, weight)
	_sword.rotation = Vector3(lerpf(BLADE_REST, 2.30, weight), 0.0, BLADE_LEAN)
	_free_shoulder.rotation.x = lerpf(FREE_SHOULDER_REST, -0.79, weight)
	_free_elbow.rotation.x = lerpf(FREE_ELBOW_REST, -0.62, weight)
	_ponytail.rotation = Vector3(-0.23 * weight, 0.0, 0.12 * weight)
	_legs[1].rotation.x = 0.61 * weight
	_legs[1].position = Vector3(0.095, BOOT_HEIGHT * cos(0.61 * weight), BOOT_STAGGER - 0.17 * weight)


func strike(contact: float, thrust: bool, swing: Tween) -> void:
	_sword_pose(swing, -0.55, -1.03, 1.50, -0.21, contact * 0.37)
	swing.chain()
	if thrust:
		_sword_pose(swing, -1.39, -0.10, 3.06, 0.11, contact * 0.63)
	else:
		_sword_pose(swing, -1.22, -0.27, 2.90, 0.55, contact * 0.63)
	swing.chain()
	_sword_pose(swing, SHOULDER_REST, ELBOW_REST, BLADE_REST, 0.0, 0.16)


func raise_guard(contact: float, motion: Tween) -> void:
	reset_guard()
	_guard_motion = motion
	motion.tween_method(_guard_pose, 0.0, 1.0, contact * 0.84).set_trans(Tween.TRANS_SINE)


func receive_guard_contact(motion: Tween) -> void:
	if _guard_motion != null and _guard_motion.is_valid():
		_guard_motion.kill()
	_guard_motion = motion
	_guard_pose(1.0)
	_blade_material.emission_energy_multiplier = 0.72
	motion.tween_property(_blade_material, "emission_energy_multiplier", 0.0, 0.12)
	motion.tween_method(_guard_pose, 1.0, 0.0, 0.105).set_trans(Tween.TRANS_SINE)


func show_review_guard() -> void:
	reset_guard()
	_guard_pose(1.0)


func reset_guard() -> void:
	if _guard_motion != null and _guard_motion.is_valid():
		_guard_motion.kill()
	_guard_motion = null
	if _guard_weight > 0.0:
		_guard_pose(0.0)
	_blade_material.emission_energy_multiplier = 0.0


func _guard_pose(weight: float) -> void:
	_guard_weight = weight
	_sword_shoulder.rotation.x = lerpf(SHOULDER_REST, -1.22, weight)
	_sword_shoulder.rotation.z = lerpf(0.17, 0.43, weight)
	_sword_elbow.rotation.x = lerpf(ELBOW_REST, -0.84, weight)
	_sword.rotation.x = lerpf(BLADE_REST, 1.94, weight)
	_sword.rotation.z = lerpf(BLADE_LEAN, 1.13, weight)
	_free_shoulder.rotation.x = lerpf(FREE_SHOULDER_REST, -0.82, weight)
	_free_elbow.rotation.x = lerpf(FREE_ELBOW_REST, -0.95, weight)
	_jacket.position.y = JACKET_HEIGHT - 0.055 * weight
	_jacket.rotation.x = 0.14 * weight
	_ponytail.rotation.z = -0.16 * weight
	if planted_guard:
		_guard_footing(weight)
	else:
		_legs[0].rotation.x = 0.25 * weight
		_legs[1].rotation.x = -0.19 * weight


func _guard_footing(weight: float) -> void:
	var advance := smoothstep(0.0, 0.54, weight)
	var brace := smoothstep(0.54, 1.0, weight)
	var front := _legs[0]
	var rear := _legs[1]
	front.position = Vector3(-0.095 - 0.029 * advance, BOOT_HEIGHT + 0.067 * sin(PI * advance),
		-BOOT_STAGGER + 0.205 * advance)
	rear.position = Vector3(0.095 + 0.036 * brace, BOOT_HEIGHT + 0.072 * sin(PI * brace), BOOT_STAGGER - 0.154 * brace)
	_jacket.position.y -= 0.038 * weight
	_jacket.rotation.z = -0.09 * weight


func _walk_pose(progress: float) -> void:
	var step := _lead_foot * sin(progress * PI)
	_legs[0].rotation.x = 0.54 * step
	_legs[1].rotation.x = -0.54 * step
	_jacket.rotation.z = step * 0.065
	_ponytail.rotation.x = sin(progress * PI) * 0.19


func _sword_pose(swing: Tween, shoulder: float, elbow: float, edge: float, turn: float, duration: float) -> void:
	swing.tween_property(_sword_shoulder, "rotation:x", shoulder, duration).set_trans(Tween.TRANS_SINE)
	swing.parallel().tween_property(_sword_elbow, "rotation:x", elbow, duration)
	swing.parallel().tween_property(_sword, "rotation:x", edge, duration)
	swing.parallel().tween_property(_sword, "rotation:z", BLADE_LEAN if turn == 0.0 else 0.0, duration)
	swing.parallel().tween_property(_jacket, "rotation:y", turn, duration).set_trans(Tween.TRANS_SINE)
	swing.parallel().tween_property(_ponytail, "rotation:z", turn * 0.28, duration)


func _build_clothes() -> void:
	_ring(_jacket, Vector3(0, 0.142, 0), 0.205, 0.133, 0.303, 0.67, COAT)
	_ring(_jacket, Vector3(0, -0.173, 0), 0.137, 0.282, 0.375, 0.78, COAT)
	_ring(_jacket, Vector3(0, -0.339, 0), 0.271, 0.284, 0.033, 0.79, GOLD.darkened(0.18))
	_ring(_jacket, Vector3(0, 0.009, 0), 0.153, 0.157, 0.068, 0.84, TEAL)
	var skirt_panel := _box(_jacket, Vector3(0.171, 0.344, 0.028), Vector3(-0.048, -0.169, 0.169), TEAL)
	skirt_panel.rotation.x = -0.26
	skirt_panel.rotation.z = -0.11
	_box(skirt_panel, Vector3(0.149, 0.015, 0.009), Vector3(0, -0.149, 0.017), GOLD)
	var back_panel := _box(_jacket, Vector3(0.19, 0.34, 0.026), Vector3(0.039, -0.149, -0.161), TEAL)
	back_panel.rotation.x = 0.26
	back_panel.rotation.z = 0.10
	var collar := _box(_jacket, Vector3(0.047, 0.221, 0.026), Vector3(0.034, 0.193, 0.104), LINING)
	collar.rotation.z = -0.53
	var lapel := _box(_jacket, Vector3(0.046, 0.235, 0.026), Vector3(-0.037, 0.153, 0.134), TEAL)
	lapel.rotation.z = 0.61
	_oval(_jacket, Vector3(0.019, 0.01, 0.148), Vector3(0.038, 0.029, 0.019), GOLD)
	_ring(_jacket, Vector3(0, 0.32, 0.03), 0.066, 0.065, 0.092, 0.91, SKIN)


func _build_head() -> void:
	var head := _joint(_jacket, "Face", Vector3(0, 0.50, 0.037))
	_oval(head, Vector3.ZERO, Vector3(0.203, 0.197, 0.172), SKIN)
	_oval(head, Vector3(0, 0.066, -0.044), Vector3(0.229, 0.193, 0.176), HAIR)
	_oval(head, Vector3(0, -0.04, -0.137), Vector3(0.193, 0.159, 0.077), HAIR)
	for side: int in [-1, 1]:
		_oval(head, Vector3(side * 0.193, -0.009, 0.008), Vector3(0.041, 0.055, 0.038), SKIN)
		var eye := _joint(head, "Eye", Vector3(side * 0.087, 0.014, 0.156))
		eye.rotation.y = side * 0.35
		_oval(eye, Vector3.ZERO, Vector3(0.046, 0.026, 0.010), Color("#f6e9d7"))
		_oval(eye, Vector3(0, -0.001, 0.010), Vector3(0.025, 0.023, 0.004), Color("#40354b"))
		_oval(eye, Vector3(-0.008, 0.009, 0.014), Vector3(0.006, 0.006, 0.003), Color("#fff5e8"))
		var eyebrow := _box(head, Vector3(0.056, 0.010, 0.012), Vector3(side * 0.094, 0.054, 0.155), HAIR)
		eyebrow.rotation.z = -0.16 * side
		var side_lock := _oval(head, Vector3(side * 0.186, 0.065, 0.072), Vector3(0.055, 0.126, 0.068), STRAND)
		side_lock.rotation.z = -0.25 * side
	_oval(head, Vector3(0, -0.043, 0.175), Vector3(0.023, 0.022, 0.022), SKIN.lightened(0.05))
	_oval(head, Vector3(0.004, -0.09, 0.152), Vector3(0.026, 0.006, 0.008), Color("#975845"))
	var fringe := _oval(head, Vector3(-0.061, 0.119, 0.108), Vector3(0.13, 0.082, 0.091), STRAND)
	fringe.rotation.z = 0.43
	_oval(head, Vector3(0.071, 0.199, -0.127), Vector3(0.115, 0.097, 0.094), TEAL)
	_oval(head, Vector3(0.096, 0.255, -0.122), Vector3(0.042, 0.023, 0.036), GOLD)
	_ponytail = _joint(head, "Ponytail", Vector3(0.069, 0.238, -0.163))
	_oval(_ponytail, Vector3(-0.022, 0.032, -0.08), Vector3(0.126, 0.088, 0.147), HAIR)
	var fall := _oval(_ponytail, Vector3(-0.067, -0.159, -0.172), Vector3(0.113, 0.223, 0.096), HAIR)
	fall.rotation.x = 0.29
	fall.rotation.z = -0.27
	var tip := _oval(_ponytail, Vector3(-0.142, -0.308, -0.212), Vector3(0.075, 0.153, 0.057), STRAND)
	tip.rotation.z = -0.56
	var ribbon := _box(_ponytail, Vector3(0.046, 0.242, 0.019), Vector3(0.086, -0.058, -0.098), LINING)
	ribbon.rotation_degrees = Vector3(26, 18, 23)
	var ribbon_end := _box(_ponytail, Vector3(0.035, 0.16, 0.016), Vector3(0.13, -0.172, -0.13), TEAL)
	ribbon_end.rotation_degrees = Vector3(9, 12, 32)


func _build_arms() -> void:
	for side: int in [-1, 1]:
		var shoulder := _joint(_jacket, "SwordShoulder" if side == 1 else "FreeShoulder",
			Vector3(side * 0.18, 0.242, 0.026))
		shoulder.rotation.z = 0.17 * side
		shoulder.rotation.x = SHOULDER_REST if side == 1 else FREE_SHOULDER_REST
		_ring(shoulder, Vector3.DOWN * 0.085, 0.077, 0.096, 0.177, 0.84, TEAL)
		var elbow := _joint(shoulder, "Elbow", Vector3.DOWN * 0.172)
		elbow.rotation.x = ELBOW_REST if side == 1 else FREE_ELBOW_REST
		_ring(elbow, Vector3.DOWN * 0.064, 0.074, 0.062, 0.147, 0.90, TEAL)
		_ring(elbow, Vector3.DOWN * 0.146, 0.067, 0.061, 0.032, 0.90, LINING)
		_oval(elbow, Vector3(0, -0.17, 0.004), Vector3(0.04, 0.055, 0.038), SKIN)
		if side == 1:
			_sword_shoulder = shoulder
			_sword_elbow = elbow
			_sword = _joint(elbow, "Sword", Vector3(0, -0.174, 0.012))
		else:
			_free_shoulder = shoulder
			_free_elbow = elbow
	_sword.rotation.x = BLADE_REST
	_sword.rotation.z = BLADE_LEAN
	_ring(_sword, Vector3.UP * 0.008, 0.025, 0.024, 0.139, 0.88, LEATHER)
	_oval(_sword, Vector3.DOWN * 0.072, Vector3(0.029, 0.018, 0.026), GOLD)
	_box(_sword, Vector3(0.145, 0.029, 0.041), Vector3.UP * 0.086, GOLD)
	var blade := _ring(_sword, Vector3.UP * (BLADE_BASE + BLADE_LENGTH * 0.5), 0.003, 0.034, BLADE_LENGTH, 0.44, STEEL)
	blade.name = "Blade"
	_blade_material = blade.material_override.duplicate() as StandardMaterial3D
	_blade_material.emission_enabled = true
	_blade_material.emission = Color("#ace3c2")
	_blade_material.emission_energy_multiplier = 0.0
	blade.material_override = _blade_material


func _build_boots() -> void:
	for side: int in [-1, 1]:
		var leg := _joint(self, "Boot", Vector3(side * 0.095, BOOT_HEIGHT, BOOT_STAGGER * side))
		_legs.append(leg)
		_ring(leg, Vector3.DOWN * 0.18, 0.08, 0.067, 0.24, 0.97, LEATHER)
		_ring(leg, Vector3.DOWN * 0.225, 0.074, 0.073, 0.026, 1.01, GOLD.darkened(0.16))
		_oval(leg, Vector3(0, -0.308, 0.043), Vector3(0.078, 0.051, 0.105), LEATHER)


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
	var part := _part(parent, mesh, at, color)
	part.scale.z = depth
	return part


func _oval(parent: Node3D, at: Vector3, radii: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 11
	mesh.rings = 6
	var part := _part(parent, mesh, at, color)
	part.scale = radii * 2.0
	return part


func _box(parent: Node3D, size_3d: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size_3d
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
