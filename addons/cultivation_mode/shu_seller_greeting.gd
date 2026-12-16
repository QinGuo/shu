extends RefCounted
## The same rigid ceramic mesh passes between the working hand and the painted table.
var held: MeshInstance3D
var parked: MeshInstance3D
var keeper: Node3D
var rig: Skeleton3D
var shared: Dictionary
var talking := false
var hand: int
var elbow: int
var shoulder: int
var head: int
var bind: Transform3D
var table_center: Vector3

func setup(stage: Node, history: Dictionary, in_dialogue: bool) -> void:
	shared = history
	talking = in_dialogue
	keeper = stage.actors.keeper
	rig = keeper.skeleton
	if rig == null:
		return
	for part: MeshInstance3D in keeper.meshes:
		if str(part.name).begins_with("SellerCeladonCup"):
			held = part
			break
	if held == null:
		return
	hand = rig.find_bone("hand.R")
	elbow = rig.find_bone("forearm.R")
	shoulder = rig.find_bone("upper_arm.R")
	head = rig.find_bone("head")
	bind = rig.get_bone_global_rest(hand).affine_inverse()
	var arrays := held.mesh.surface_get_arrays(0)
	arrays[Mesh.ARRAY_BONES] = null
	arrays[Mesh.ARRAY_WEIGHTS] = null
	var ceramic := ArrayMesh.new()
	ceramic.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	ceramic.surface_set_material(0, held.mesh.surface_get_material(0))
	parked = MeshInstance3D.new()
	parked.name = "CupOnTeaTable"
	parked.mesh = ceramic
	stage.world.add_child(parked)
	parked.hide()
	# At this ground depth the lip projects to the near half of the painted table.
	table_center = stage.logical_to_world(Vector2(1159, 277.5)) + Vector3.UP * 1.00
	keeper.rotation.y = keeper.yaw

func present(stage: Node, delta: float) -> void:
	if held == null:
		return
	var t := move_toward(float(shared.get("greeting", 0.0)), 1.0 if talking else 0.0, delta / 1.05)
	if stage.has_method("keeper_at_counter") and not stage.keeper_at_counter():
		t = 0.0
	if t <= 0.0:
		shared.erase("cup_rest")
	shared.greeting = t
	var down := smoothstep(0.0, 0.57, t)
	var attend := smoothstep(0.55, 1.0, t)
	if t <= 0.0:
		held.show()
		parked.hide()
		return
	var phase := float(shared.elapsed)
	keeper._sample(keeper.idle_clip, lerpf(fposmod(phase, 14.0), 0.0, down))
	var hand_pose := rig.get_bone_global_pose(hand)
	var cup_frame := rig.global_transform * hand_pose * bind
	var centre := held.mesh.get_aabb().get_center()
	var offset := rig.global_transform.basis.inverse() * (table_center - cup_frame * centre)
	var reach := offset * down + Vector3(0.0, 0.15, -0.09) * attend
	# Extend the arm from its actual sampled joint positions, retaining the cup grip.
	var a := rig.get_bone_global_pose(shoulder)
	var b := rig.get_bone_global_pose(elbow)
	var upper := a.origin.distance_to(b.origin)
	var lower := b.origin.distance_to(hand_pose.origin)
	var axis := (hand_pose.origin + reach - a.origin).normalized()
	var length := clampf(a.origin.distance_to(hand_pose.origin + reach), absf(upper-lower)+0.001, upper+lower-0.001)
	var along := (upper*upper - lower*lower + length*length) / (2.0*length)
	var pole := (b.origin-a.origin).slide(axis).normalized()
	var bend := a.origin + axis*along + pole*sqrt(maxf(0.0, upper*upper-along*along))
	var wrist := a.origin + axis*length
	a.basis = Basis(Quaternion((b.origin-a.origin).normalized(), (bend-a.origin).normalized())) * a.basis
	rig.set_bone_global_pose(shoulder, a)
	var new_elbow := rig.get_bone_global_pose(elbow)
	new_elbow.basis = Basis(Quaternion((rig.get_bone_global_pose(hand).origin-new_elbow.origin).normalized(), (wrist-bend).normalized())) * new_elbow.basis
	rig.set_bone_global_pose(elbow, new_elbow)
	hand_pose.origin = wrist
	rig.set_bone_global_pose(hand, hand_pose)
	# Lowered wrist reaches the painted counter; let the ceramic stay there while the hand lifts.
	if t >= 0.57:
		if not shared.has("cup_rest"):
			var release_frame := rig.global_transform * hand_pose * bind
			shared.cup_rest = release_frame
		parked.global_transform = shared.cup_rest
		# Bring the cup just in front of the painted tabletop depth card at the same screen position.
		parked.global_position += stage.camera.global_basis.z * 0.55
		parked.show()
		held.hide()
	else:
		shared.erase("cup_rest")
		parked.hide()
		held.show()
	var to_player: Vector3 = keeper.to_local(stage.actors.player.global_position)
	var turn := clampf(atan2(to_player.x, to_player.z), -0.8, 0.8)
	var neck := rig.get_bone_global_pose(head)
	neck.basis = Basis(Vector3.UP, turn * attend) * Basis(Vector3.RIGHT, -0.19 * attend) * neck.basis
	rig.set_bone_global_pose(head, neck)
