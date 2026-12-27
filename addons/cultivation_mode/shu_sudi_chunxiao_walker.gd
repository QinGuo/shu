extends "res://addons/cultivation_mode/shu_huagang_walker.gd"

const LAKE_MASK := preload("res://assets/art/hangzhou_sudi_chunxiao/lake-mask.png")
const SIT := "chunxiao_sit"

var layout: Dictionary
var _seat_foot: Vector2
var _seat_pelvis: Vector2


func setup(host: RefCounted, map_id: String, map: Dictionary, font: Font, enabled: bool) -> void:
	var foot: Array = map.interactions[SIT].position
	_seat_foot = Vector2(foot[0], foot[1])
	var pelvis: Array = layout.seat.pelvis
	_seat_pelvis = Vector2(pelvis[0], pelvis[1])
	super.setup(host, map_id, map, font, enabled)

	var inscription := Label.new()
	inscription.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inscription.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inscription.text = "\n".join(str(layout.stele.inscription).split(""))
	inscription.add_theme_font_override("font", font)
	inscription.add_theme_font_size_override("font_size", 23)
	inscription.add_theme_color_override("font_color", Color("#774932"))
	inscription.add_theme_constant_override("line_spacing", 1)
	var at: Array = layout.stele.position
	inscription.position = Vector2(at[0], at[1])
	inscription.size.x = 30.0
	_foreground.add_child(inscription)


func _water_mask() -> Texture2D:
	return LAKE_MASK


func _marker_offset(id: String) -> Vector2:
	var offset := super._marker_offset(id)
	if id == SIT and visual_state.get("seated", false):
		offset.y -= 55.0
	return offset


func _request_interaction(id: String) -> void:
	if id == SIT and visual_state.get("seated", false):
		visual_state.seated = false
		_present()
		return
	super._request_interaction(id)


func _present() -> void:
	if player_position.distance_to(_seat_foot) > 28.0 or not route.is_empty() or _keyboard_walking:
		visual_state.seated = false
	var seated: bool = visual_state.get("seated", false)
	_markers[SIT].text = "起身" if seated else str(definition.interactions[SIT].label)
	super._present()
	_contact_shadow.visible = not seated
	var actor = _stage.actors.player
	for contact: MeshInstance3D in actor.contacts:
		contact.visible = not seated
	if seated and actor.available and actor.is_inside_tree():
		_sit_on_bench(actor)


func _sit_on_bench(actor: Node3D) -> void:
	var rig: Skeleton3D = actor.skeleton
	actor.rotation.y = float(layout.seat.yaw)
	for side: String in ["L", "R"]:
		var outward := 1.0 if side == "L" else -1.0
		var foot := rig.find_bone("foot." + side)
		var standing_foot := rig.get_bone_global_pose(foot).basis
		_aim_bone(rig, "thigh." + side, Vector3(outward * 0.14, -0.07, 1.0))
		_aim_bone(rig, "shin." + side, Vector3(outward * 0.05, -1.0, -0.14))
		_set_bone_basis(rig, foot, standing_foot)
		_aim_bone(rig, "skirt.front." + side, Vector3(outward * 0.18, -0.32, 1.0))
		_aim_bone(rig, "skirt.back." + side, Vector3(outward * 0.18, -1.0, 0.65))
		_aim_bone(rig, "upper_arm." + side, Vector3(outward * 0.14, -1.0, 0.17))
		_aim_bone(rig, "forearm." + side, Vector3(-outward * 0.45, -0.4, 0.85))

	var pelvis := rig.to_global(rig.get_bone_global_pose(rig.find_bone("pelvis")).origin)
	var seat_on_screen := _seat_pelvis - camera_top_left
	var vp_size := Vector2(_stage.viewport.size).max(Vector2.ONE)
	var unprojected := (_stage.camera as Camera3D).unproject_position(pelvis) * (view_size / vp_size)
	var correction := seat_on_screen - unprojected
	actor.position += _stage.logical_to_world(correction)


func _aim_bone(rig: Skeleton3D, bone_name: String, direction: Vector3) -> void:
	var bone := rig.find_bone(bone_name)
	var basis := rig.get_bone_global_pose(bone).basis.orthonormalized()
	var aim := Basis(Quaternion(basis.y, direction.normalized())) * basis
	_set_bone_basis(rig, bone, aim)


func _set_bone_basis(rig: Skeleton3D, bone: int, basis: Basis) -> void:
	var parent_pose := rig.get_bone_global_pose(rig.get_bone_parent(bone))
	var local_basis := parent_pose.basis.inverse() * basis
	rig.set_bone_pose_rotation(bone, local_basis.orthonormalized().get_rotation_quaternion())
	rig.force_update_all_bone_transforms()
