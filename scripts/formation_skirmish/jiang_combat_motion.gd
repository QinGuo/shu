extends RefCounted

const STUDY := &"SwordStudy"
const FPS := 60.0
const READY_FRAME := 9
const RECOVERY := 0.36
const GUARD_READY := 0.14
const GUARD_CONTACT := 0.21
const GUARD_RECOVERY := 0.41
# Measured in the right-hand bind space of the shipped JiangSword mesh.
const BLADE_GUARD := Vector3(0.045, 0.00251, -0.02931)
const BLADE_TIP := Vector3(0.56033, -0.13413, -0.36495)
const FRAMES := {
	"strike": Vector3i(99, 124, 138),
	"pierce": Vector3i(192, 122, 123),
	"push": Vector3i(235, 248, 260),
	"sweep": Vector3i(366, 384, 397),
}

var _player: AnimationPlayer
var _skeleton: Skeleton3D
var _right_hand: int
var _sample_time := 0.0
var _step_joints: Array[int] = []
var _step_rest: Array[Quaternion] = []
var _step_axes: Array[Vector3] = []
var _step_toes: Array[int] = []
var _closing_spine: int
var _closing_torso: Transform3D
var _closing_wrist: Quaternion


func _init(model: Node3D, player: AnimationPlayer, contact: float) -> void:
	_player = player
	_skeleton = model.find_child("Skeleton3D", true, false) as Skeleton3D
	_right_hand = _skeleton.find_bone("rhand")
	var library := AnimationLibrary.new()
	var study := _player.get_animation(STUDY)
	var times := PackedFloat32Array([0.0, 0.06, contact, contact + 0.073, RECOVERY])
	for effect: String in FRAMES:
		var frames: Vector3i = FRAMES[effect]
		var samples := PackedInt32Array([READY_FRAME, frames.x, frames.y, frames.z, READY_FRAME])
		library.add_animation(effect, _take(study, times, samples))
	# Sample the front-facing, cross-body section of the same sword study.
	var guard_times := PackedFloat32Array([0.0, 0.054, GUARD_READY, GUARD_CONTACT, GUARD_RECOVERY])
	var guard_frames := PackedInt32Array([READY_FRAME, 192, 259, 261, READY_FRAME])
	library.add_animation(&"guard", _take(study, guard_times, guard_frames))
	_player.add_animation_library(&"combat", library)


func step(figure: Node3D, duration: float, pace: Tween, lead: float) -> void:
	_prepare_ready_legs()
	pace.tween_method(_step_pose.bind(figure, _lowest_toe(), lead), 0.0, 1.0, duration)


func _prepare_ready_legs() -> void:
	_player.play(STUDY)
	_player.seek(float(READY_FRAME) / FPS, true)
	_player.pause()
	_skeleton.force_update_all_bone_transforms()
	if _step_joints.is_empty():
		for name: String in ["lfemur", "ltibia", "lfoot", "rfemur", "rtibia", "rfoot"]:
			var joint := _skeleton.find_bone(name)
			var parent := _skeleton.get_bone_parent(joint)
			_step_joints.append(joint)
			_step_rest.append(_skeleton.get_bone_pose_rotation(joint))
			# Pitch around the model's right axis in each joint parent's space.
			_step_axes.append((_skeleton.get_bone_global_pose(parent).basis.inverse() * Vector3.RIGHT).normalized())
		_step_toes.assign([_skeleton.find_bone("ltoes"), _skeleton.find_bone("rtoes")])


func prepare_retreat() -> float:
	_prepare_ready_legs()
	prepare_closing_pose()
	return _lowest_toe()


func show_retreat_pose(weight: float, figure: Node3D, ground: float, right: Vector3) -> void:
	for leg in 2:
		var bends := Vector3(-0.83, 1.05, -0.18) if leg == 0 else Vector3(-0.58, 0.89, -0.23)
		for joint in 3:
			var offset := leg * 3 + joint
			var rotation := Quaternion(_step_axes[offset], bends[joint] * weight) * _step_rest[offset]
			_skeleton.set_bone_pose_rotation(_step_joints[offset], rotation)
	_skeleton.force_update_all_bone_transforms()
	figure.position.y = clampf((ground - _lowest_toe()) * _skeleton.global_basis.y.length(), -0.23, 0.02)
	show_closing_pose(weight, weight * 0.58, right)


func _step_pose(progress: float, figure: Node3D, ground: float, lead: float) -> void:
	var stride := sin(TAU * progress) * lead
	for leg in 2:
		var swing := stride if leg == 0 else -stride
		var lift := maxf(0.0, swing)
		var bends := Vector3(-0.55 * swing - 0.23 * lift, 0.72 * lift, 0.20 * swing - 0.10 * lift)
		for joint in 3:
			var offset := leg * 3 + joint
			var rotation := Quaternion(_step_axes[offset], bends[joint]) * _step_rest[offset]
			_skeleton.set_bone_pose_rotation(_step_joints[offset], rotation)
	_skeleton.force_update_all_bone_transforms()
	var offset_y := (ground - _lowest_toe()) * _skeleton.global_basis.y.length()
	figure.position.y = clampf(offset_y, -0.11, 0.04)


func _lowest_toe() -> float:
	return minf(_skeleton.get_bone_global_pose(_step_toes[0]).origin.y,
		_skeleton.get_bone_global_pose(_step_toes[1]).origin.y)


func strike(effect: String, figure: Node3D, pace: Tween, contact: float) -> void:
	var advance := _begin_combat_clip(effect)
	_sample(0.0)
	pace.tween_method(_sample, 0.0, RECOVERY, RECOVERY)
	pace.parallel().tween_property(figure, "position:z", advance, contact).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	pace.parallel().tween_property(figure, "position:z", 0.0, RECOVERY - contact).from(advance).set_delay(contact).set_trans(Tween.TRANS_SINE)


func show_contact_pose(effect: String, figure: Node3D, contact: float) -> void:
	figure.position.z = _begin_combat_clip(effect)
	_sample(contact)


func _begin_combat_clip(effect: String) -> float:
	var clip := effect if FRAMES.has(effect) else "strike"
	_play_clip(clip)
	return 0.34 if clip == "pierce" else 0.22


func raise_guard(pace: Tween, windup: float) -> void:
	_play_clip("guard")
	_sample(0.0)
	pace.tween_method(_sample, 0.0, GUARD_READY, minf(0.18, windup * 0.84)).set_trans(Tween.TRANS_SINE)


func receive_guard_contact(figure: Node3D, pace: Tween) -> void:
	_sample(GUARD_CONTACT)
	figure.position.z = -0.11
	pace.tween_method(_sample, GUARD_CONTACT, GUARD_RECOVERY, 0.19).set_trans(Tween.TRANS_SINE)
	pace.parallel().tween_property(figure, "position:z", 0.0, 0.19).set_trans(Tween.TRANS_SINE)


func show_prepared_guard() -> void:
	_play_clip("guard")
	_sample(GUARD_READY)


func prepare_closing_pose() -> void:
	_skeleton.force_update_all_bone_transforms()
	_closing_spine = _skeleton.find_bone("lowerback")
	_closing_torso = _skeleton.get_bone_global_pose(_closing_spine)
	_closing_wrist = _skeleton.get_bone_pose_rotation(_right_hand)


func show_closing_pose(lower: float, bow: float, world_right: Vector3) -> void:
	var right := (_skeleton.global_basis.inverse() * world_right).normalized()
	var torso := _closing_torso
	torso.basis = Basis(Quaternion(right, bow)) * _closing_torso.basis
	_skeleton.set_bone_global_pose(_closing_spine, torso)
	_skeleton.set_bone_pose_rotation(_right_hand, _closing_wrist)
	var hand := _skeleton.get_bone_global_pose(_right_hand)
	var blade := (hand.basis * (BLADE_TIP - BLADE_GUARD)).normalized()
	var down := (_skeleton.global_basis.inverse() * Vector3.DOWN).normalized()
	var lowered := (down + right * 0.39).normalized()
	hand.basis = Basis(Quaternion.IDENTITY.slerp(Quaternion(blade, lowered), lower)) * hand.basis
	_skeleton.set_bone_global_pose(_right_hand, hand)


func _play_clip(clip: String) -> void:
	_player.play("combat/" + clip)
	_player.pause()
	_sample_time = 0.0


func contact(time: float) -> void:
	_sample(time)


func blade_point(tip: bool) -> Vector3:
	return _skeleton.to_global(_skeleton.get_bone_global_pose(_right_hand) * (BLADE_TIP if tip else BLADE_GUARD))


func phase() -> float:
	return _sample_time



func _sample(time: float) -> void:
	_sample_time = maxf(time, _sample_time)
	_player.seek(_sample_time, true)
	_skeleton.force_update_all_bone_transforms()


func _take(study: Animation, times: PackedFloat32Array, samples: PackedInt32Array) -> Animation:
	var clip := Animation.new()
	clip.length = times[-1]
	for index in study.get_track_count():
		var kind := study.track_get_type(index)
		var track := clip.add_track(kind)
		clip.track_set_path(track, study.track_get_path(index))
		for key in times.size():
			var source := float(samples[key]) / FPS
			match kind:
				Animation.TYPE_POSITION_3D:
					clip.position_track_insert_key(track, times[key], study.position_track_interpolate(index, source))
				Animation.TYPE_ROTATION_3D:
					clip.rotation_track_insert_key(track, times[key], study.rotation_track_interpolate(index, source))
				Animation.TYPE_SCALE_3D:
					clip.scale_track_insert_key(track, times[key], study.scale_track_interpolate(index, source))
	return clip
