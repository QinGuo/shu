extends Node3D
## Reviewed four-view painted citizen in the existing camera/prop depth pass.
const STEAM = preload("res://addons/cultivation_mode/chengdu_first_street_cook_steam.gdshader")
var _steam: MeshInstance3D
var _steam_anchors: Array = []
const MEAL = "res://assets/art/town_noodle_service/catalog.json"
var _meal_frames: Array[Texture2D] = []
var _meal_materials: Array[ShaderMaterial] = []
var _meal_bounds: Array[Rect2] = []
var _active_meal_frame := -1
var _meal_anchor := Vector2(128,368)
const WORK = "res://assets/art/town_npc_work/catalog.json"
var current_pose := ""
var _active_work_frame := -1
var _work_bounds: Array[Rect2] = []
var _work_frames: Array[Texture2D] = []
var _work_materials: Array[ShaderMaterial] = []
const GAIT = preload("res://addons/cultivation_mode/chengdu_first_street_citizen_gait.gdshader")
var _stage: Node
var live_point := Vector2.ZERO
var current_facing := ""
var activity := ""
var _frames: Dictionary = {}
var _materials: Dictionary = {}
const Motion = preload("res://addons/cultivation_mode/town_npc_motion.gd")
const CATALOG = "res://assets/art/town_npc_painted/catalog.json"
const PLACEMENTS = "res://assets/data/chengdu-first-street-painted-citizens.json"
var profile: Dictionary
var sprite: Sprite3D
var contact: MeshInstance3D
var ground := Vector2.ZERO
var activity_bounds := Rect2()

func setup(stage: Node, person: Dictionary) -> void:
	_stage = stage
	profile = person.duplicate(true)
	live_point = Vector2(person.x,person.y)
	activity = str(person.occupation)
	name = "PaintedCitizen_" + str(profile.id)
	ground = Vector2(profile.x, profile.y) - Vector2(0, 800)
	position = stage.logical_to_world(ground)
	var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CATALOG))
	var entry: Dictionary = catalog.characters[profile.painted_id]
	for facing: String in ["down","up","left","right"]:
		var frame := AtlasTexture.new()
		frame.atlas = load(entry.path)
		frame.region = Rect2(["down","up","left","right"].find(facing)*256,0,256,384)
		frame.filter_clip = true
		_frames[facing] = frame
		var material := Motion.material(frame,true)
		material.shader = GAIT
		_materials[facing] = material
	_load_pose_set(WORK,_work_frames,_work_materials,_work_bounds,true)
	_load_pose_set(MEAL,_meal_frames,_meal_materials,_meal_bounds,false)
	sprite = Sprite3D.new()
	_set_facing(str(profile.facing))
	present_motion(0.0)
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.pixel_size = 56.0 * float(profile.height) / 340.0 / stage.PIXELS
	sprite.offset = Vector2(0, 176) # Cell (256,384), authored foot (128,368).
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sprite)
	if str(profile.id) == "cook" and not _steam_anchors.is_empty():
		_steam = MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(0.25,0.28)
		_steam.mesh = quad
		var steam_material := ShaderMaterial.new()
		steam_material.shader = STEAM
		_steam.material_override = steam_material
		_steam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_steam.visible = false
		add_child(_steam)
	# Soft ground contact, without inventing a skeleton for the painted standing pose.
	contact = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(0.40 * float(profile.width), 0.20)
	contact.mesh = plane
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	var fade := GradientTexture2D.new()
	fade.gradient = gradient
	fade.fill = GradientTexture2D.FILL_RADIAL
	fade.fill_from = Vector2(0.5, 0.5)
	fade.fill_to = Vector2(0.5, 1)
	material.albedo_texture = fade
	material.albedo_color = Color(0.20, 0.22, 0.17, 0.28)
	contact.material_override = material
	contact.position.y = 0.012
	contact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(contact)

func _load_pose_set(path: String, frames: Array[Texture2D], materials: Array[ShaderMaterial], bounds: Array[Rect2], with_steam: bool) -> void:
	if not FileAccess.file_exists(path):return
	var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not catalog.characters.has(str(profile.painted_id)):return
	var entry: Dictionary = catalog.characters[str(profile.painted_id)]
	var sheet: Texture2D = load(entry.path)
	var metadata: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(entry.metadata))
	if with_steam:_steam_anchors = metadata.get("steam_anchors",[])
	else:_meal_anchor = Vector2(metadata.foot_anchor[0],metadata.foot_anchor[1])
	var cell := Vector2(metadata.cell_size[0],metadata.cell_size[1])
	for pose: Dictionary in metadata.poses:
		var box: Array = pose.packed_bounds
		bounds.append(Rect2(cell.x-float(box[0])-float(box[2]) if metadata.get("mirror_x",false) else box[0],box[1],box[2],box[3]))
	for i: int in range(4):
		var frame := AtlasTexture.new()
		frame.atlas = sheet
		frame.region = Rect2(i*cell.x,0,cell.x,cell.y)
		frame.filter_clip = true
		frames.append(frame)
		var material := Motion.material(frame,true)
		material.shader = GAIT
		material.set_shader_parameter("pose_mirror_x",bool(metadata.get("mirror_x",false)))
		materials.append(material)

func hit_rect() -> Rect2:
	if activity_bounds.size.length_squared()>0.0:return activity_bounds
	var foot := live_point
	if _active_meal_frame >= 0:
		var meal_scale := 56.0*float(profile.height)/340.0
		var meal_box := _meal_bounds[_active_meal_frame]
		return Rect2(foot+(meal_box.position-_meal_anchor)*meal_scale,meal_box.size*meal_scale).grow(3.0)
	if _active_work_frame >= 0 and _active_work_frame < _work_bounds.size():
		var bounds := _work_bounds[_active_work_frame]
		var scale_factor := 56.0*float(profile.height)/340.0
		return Rect2(foot+(bounds.position-Vector2(128,368))*scale_factor,bounds.size*scale_factor).grow(3.0)
	return Rect2(foot - Vector2(18, 56 * float(profile.height)), Vector2(36, 56 * float(profile.height) + 4))

func present_motion(elapsed: float) -> void:
	Motion.present(sprite.material_override, profile, elapsed + float(posmod(str(profile.id).hash(), 360)) / 100.0)

static func preview_textures(person: Dictionary) -> Array:
	var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CATALOG))
	var sheet: Texture2D = load(catalog.characters[person.painted_id].path)
	var result: Array = []
	for i: int in range(4):
		var frame := AtlasTexture.new()
		frame.atlas = sheet
		frame.region = Rect2(i * 256, 0, 256, 384)
		frame.filter_clip = true
		result.append(frame)
	return result

func _set_facing(facing: String) -> void:
	if current_pose == facing: return
	current_pose = facing
	_active_work_frame = -1
	_active_meal_frame = -1
	current_facing = facing
	sprite.texture = _frames[facing]
	sprite.material_override = _materials[facing]

func present_activity(state: Dictionary, elapsed: float) -> void:
	live_point = state.point
	ground = live_point-Vector2(0,800)
	position = _stage.logical_to_world(ground)
	activity = str(state.label)
	var meal_index := int(state.get("meal_frame",-1))
	var frame_index := int(state.get("work_frame",-1))
	if meal_index >= 0 and meal_index < _meal_frames.size():
		_active_meal_frame = meal_index
		_active_work_frame = -1
		var key := "meal_"+str(meal_index)
		if current_pose != key:
			current_pose = key
			current_facing = "down"
			sprite.texture = _meal_frames[meal_index]
			sprite.material_override = _meal_materials[meal_index]
	elif frame_index >= 0 and frame_index < _work_frames.size():
		_active_meal_frame = -1
		_active_work_frame = frame_index
		var key := "work_"+str(frame_index)
		if current_pose != key:
			current_pose = key
			current_facing = "down"
			sprite.texture = _work_frames[frame_index]
			sprite.material_override = _work_materials[frame_index]
	else:
		_set_facing(str(state.facing))
	present_motion(elapsed)
	var material: ShaderMaterial = sprite.material_override
	material.set_shader_parameter("gait", float(state.gait))
	material.set_shader_parameter("stride_phase",float(state.stride)*TAU/14.0)
	material.set_shader_parameter("side_view",1.0 if current_facing in ["left","right"] else 0.0)

	if _steam != null:
		_steam.visible = _active_work_frame >= 0
		if _steam.visible:
			var anchor: Array = _steam_anchors[_active_work_frame]
			var basis: Basis = _stage.camera.transform.basis
			_steam.position = basis.x*((float(anchor[0])-128.0)*sprite.pixel_size)+basis.y*((368.0-float(anchor[1]))*sprite.pixel_size+0.12)
			_steam.material_override.set_shader_parameter("elapsed",elapsed)
