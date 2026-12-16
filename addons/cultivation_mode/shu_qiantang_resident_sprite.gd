extends Node2D
## Foot-aligned Chengdu cutouts rendered in the gate painting's coordinate space.

const WALK_ATLAS := "res://assets/art/town_npc_painted/catalog.json"
const WORK_ATLAS := "res://assets/art/town_npc_work/catalog.json"
const PORTER := preload("res://assets/art/hangzhou_qiantang/porter-walk.png")
const MASK := preload("res://assets/art/hangzhou_qiantang/resident-occlusion.png")
const PAINTED_GAIT := preload("res://addons/cultivation_mode/shu_qiantang_resident.gdshader")
const FACINGS := ["down", "up", "left", "right"]
const BAKED_WALK_FRAMES := 8

var _body := Sprite2D.new()
var _shadow := Sprite2D.new()
var _shader := ShaderMaterial.new()
var _standing: Texture2D
var _work: Texture2D
var _work_mirrored := false


static func catalogs() -> Dictionary:
	var walk: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(WALK_ATLAS))
	var work: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(WORK_ATLAS))
	return {"walk": walk.characters, "work": work.characters}


func install(profile: Dictionary, art: Dictionary, ground_shadow: GradientTexture2D, gate_occlusion: bool) -> void:
	name = "Resident_" + str(profile.id)
	var path: String = profile.atlas if profile.has("atlas") else art.walk[profile.art].path
	_standing = load(path)
	if profile.has("work_atlas"):
		_work = load(profile.work_atlas)
	elif profile.has("work"):
		var entry: Dictionary = art.work[profile.work]
		_work = load(entry.path)
		var metadata: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(entry.metadata))
		_work_mirrored = bool(metadata.get("mirror_x", false))
	_shadow.texture = ground_shadow
	add_child(_shadow)
	add_child(_body)
	_shader.shader = PAINTED_GAIT
	_shader.set_shader_parameter("occluders", MASK)
	_shader.set_shader_parameter("gate_occlusion", gate_occlusion)
	_body.material = _shader


func present(citizen: Dictionary, height: float) -> void:
	var profile: Dictionary = citizen.profile
	position = citizen.foot
	var facing := str(citizen.facing)
	var walk := bool(citizen.walking)
	var working := int(citizen.work_frame) >= 0 and _work != null
	var use_porter := str(profile.id) == "porter" and facing != "down"
	var baked: bool = profile.get("baked_walk", false) and not working
	var cell := Vector2(256.0, 384.0)
	var feet := 368.0
	var standing_height := 340.0
	var sheet := _work if working else _standing
	var pose: int = int(citizen.work_frame) if working else FACINGS.find(facing)
	var rows := 1
	if use_porter:
		sheet = PORTER
		cell = Vector2(128.0, 192.0)
		feet = 184.0
		standing_height = 174.0
		pose = (0 if facing == "up" else 4) + posmod(floori(float(citizen.stride) / 8.0), 4)
		rows = 2
	elif baked:
		cell = Vector2(160.0, 240.0)
		feet = 203.0
		standing_height = 132.0
		rows = BAKED_WALK_FRAMES + 1
		if walk:
			pose += 4 * (1 + posmod(floori(float(citizen.stride) / 7.0), BAKED_WALK_FRAMES))
	if _body.texture != sheet:
		_body.texture = sheet
		_body.hframes = 4
		_body.vframes = rows
	_body.offset = Vector2(0.0, cell.y * 0.5 - feet)
	_body.frame = pose
	var factor := height / standing_height
	_body.scale = Vector2.ONE * factor
	_shadow.scale = Vector2(height * 0.0068, height * 0.0024)
	var shade := 0.94 - 0.15 * sin(smoothstep(637.0, 748.0, position.y) * PI)
	var cloth := Color.WHITE.lerp(Color(profile.tint), 0.62)
	_body.modulate = Color(shade, shade, shade) if use_porter else Color(cloth.r * shade, cloth.g * shade, cloth.b * shade)
	_shader.set_shader_parameter("foot", position)
	_shader.set_shader_parameter("art_scale", factor)
	_shader.set_shader_parameter("region", Vector4(float(pose % 4) * 0.25, float(floori(pose / 4.0)) / rows, 0.25, 1.0 / rows))
	_shader.set_shader_parameter("gait", 1.0 if walk and not use_porter and not baked else 0.0)
	_shader.set_shader_parameter("stride_phase", float(citizen.stride) * TAU / 29.0)
	_shader.set_shader_parameter("side_view", 1.0 if facing in ["left", "right"] else 0.0)
	_shader.set_shader_parameter("mirrored", (use_porter and facing == "left") or (working and _work_mirrored))


static func shadow_texture() -> GradientTexture2D:
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.48, 1.0])
	fade.colors = PackedColorArray([Color(0.19, 0.15, 0.11, 0.31), Color(0.19, 0.15, 0.11, 0.13), Color(0.19, 0.15, 0.11, 0.0)])
	var texture := GradientTexture2D.new()
	texture.width = 64
	texture.height = 64
	texture.gradient = fade
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture
