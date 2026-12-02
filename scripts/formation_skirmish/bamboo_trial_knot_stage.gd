extends "res://scripts/formation_skirmish/bamboo_trial_exchange_stage.gd"

const ARMS := [["lhumerus", "lradius", "lhand"], ["rhumerus", "rradius", "rhand"]]

var _knot_rig: Skeleton3D
var _knot_swords: Array[Node3D] = []
var _knot_bindings: Array[MeshInstance3D] = []
var _tying := false


func _ready() -> void:
	super._ready()
	_knot_rig = _figures[0].find_child("Skeleton3D", true, false) as Skeleton3D
	for id: String in ["JiangSword", "JiangSwordInkEdge"]:
		var blade := _figures[0].find_child(id, true, false) as Node3D
		if blade != null:
			_knot_swords.append(blade)
	var cord := CylinderMesh.new()
	cord.top_radius = 0.022
	cord.bottom_radius = 0.022
	cord.height = 1.0
	cord.radial_segments = 8
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color("#80b3a1")
	cloth.roughness = 0.9
	for side in 2:
		var binding := MeshInstance3D.new()
		binding.name = "KnotBinding%d" % side
		binding.mesh = cord
		binding.material_override = cloth
		binding.hide()
		_world.add_child(binding)
		_knot_bindings.append(binding)


func can_replay_support(event: Dictionary) -> bool:
	return _knot_rig != null and _basket_model != null and event.get("type") == "repair" \
		and event.get("target") == _basket_model_index and event.get("index") == 0


func _queue_support(sequence: Tween, event: Dictionary) -> void:
	if not can_replay_support(event):
		super._queue_support(sequence, event)
		return
	sequence.tween_callback(_aim_at_binding.bind(event))
	sequence.tween_method(_pose_knot, 0.0, 1.0, 0.32).set_trans(Tween.TRANS_SINE)
	sequence.tween_callback(_begin_support.bind(event))
	sequence.tween_interval(0.22)
	sequence.tween_method(_pose_knot, 1.0, 0.0, 0.28).set_trans(Tween.TRANS_SINE)
	sequence.tween_callback(_clear_knot)


func _aim_at_binding(event: Dictionary) -> void:
	_clear_knot()
	_tying = true
	_face(_actors[0], _world_position(event.to) - _world_position(event.from))
	for blade: Node3D in _knot_swords:
		blade.hide()


func _pose_knot(amount: float) -> void:
	_pose_jiang()
	_knot_rig.force_update_all_bone_transforms()
	var spine := _knot_rig.find_bone("lowerback")
	var torso := _knot_rig.get_bone_global_pose(spine)
	var side := (_knot_rig.global_basis.inverse() * _actors[0].global_basis.x).normalized()
	torso.basis = Basis(Quaternion(side, amount * 0.61)) * torso.basis
	_knot_rig.set_bone_global_pose(spine, torso)
	for index in ARMS.size():
		var names: Array = ARMS[index]
		var arm := _knot_rig.find_bone(names[0])
		var elbow := _knot_rig.find_bone(names[1])
		var hand := _knot_rig.find_bone(names[2])
		var corner := Vector3(-0.20 if index == 0 else 0.20, 0.63, -0.12)
		var anchor := _basket_model.to_global(corner)
		var toward := _knot_rig.to_local(anchor + Vector3.UP * lerpf(0.17, 0.035, amount))
		_aim_bone(arm, elbow, toward, amount)
		_aim_bone(elbow, hand, toward, amount)
		var palm := _knot_rig.to_global(_knot_rig.get_bone_global_pose(hand).origin)
		var binding := _knot_bindings[index]
		var delta := palm - anchor
		var axis := Basis(Quaternion(Vector3.UP, delta.normalized()))
		binding.global_transform = Transform3D(axis.scaled_local(Vector3(1, delta.length(), 1)), (palm + anchor) * 0.5)
		binding.visible = amount > 0.30


func _aim_bone(bone: int, child: int, toward: Vector3, amount: float) -> void:
	var pose := _knot_rig.get_bone_global_pose(bone)
	var normal := (_knot_rig.get_bone_global_pose(child).origin - pose.origin).normalized()
	var rotation := Quaternion(normal, (toward - pose.origin).normalized())
	pose.basis = Basis(Quaternion.IDENTITY.slerp(rotation, amount)) * pose.basis
	_knot_rig.set_bone_global_pose(bone, pose)


func _clear_knot() -> void:
	if not _tying:
		return
	_tying = false
	for blade: Node3D in _knot_swords:
		blade.show()
	for binding: MeshInstance3D in _knot_bindings:
		binding.hide()
	_pose_jiang()


func show_review(frame: Dictionary) -> void:
	_clear_knot()
	super.show_review(frame)


func _fit_camera() -> void:
	super._fit_camera()
	var event: Dictionary = _review_frame.get("action", {})
	if not _review_close_up or not can_replay_support(event):
		return
	var from := _world_position(event.from)
	var to := _world_position(event.to)
	var center := (from + to) * 0.5 + Vector3.UP * 0.67
	var facing := (to - from).normalized()
	var lateral := facing.cross(Vector3.UP)
	var offset := _camera.position - center
	if offset.dot(lateral) < 0:
		lateral = -lateral
	var distance := Vector2(offset.x, offset.z).length()
	_camera.position = center + (lateral * 0.94 - facing * 0.34) * distance + Vector3.UP * offset.y
	_camera.look_at(center)
