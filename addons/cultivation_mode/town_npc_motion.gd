extends RefCounted
## Painted idle presentation only. Explicit elapsed time, never shader TIME.
const CANVAS = preload("res://addons/cultivation_mode/town_npc_motion_canvas.gdshader")
const SPATIAL = preload("res://addons/cultivation_mode/town_npc_motion_spatial.gdshader")
const MODES = ["still", "breathe", "sway"]
const DEFAULT = {"mode":"still", "speed":1.0, "amount":1.0}
const SAVE_PATH = "user://town_npc_motion_v1.json"

static func config(person: Dictionary) -> Dictionary:
	return person.get("motion", DEFAULT).duplicate(true)

static func validate(value: Variant) -> String:
	if not value is Dictionary or value.size() != 3:
		return "动态须包含类型、速度和幅度。"
	for key: String in value:
		if key not in DEFAULT: return "动态参数无效。"
	if value.get("mode") not in MODES: return "请选择静止、呼吸或轻摆。"
	for key: String in ["speed", "amount"]:
		if (not value.get(key) is float and not value.get(key) is int) or not is_finite(float(value[key])):
			return "动态参数须为有限数值。"
	if value.speed < 0.5 or value.speed > 2.0 or value.amount < 0.0 or value.amount > 2.0:
		return "速度范围为 0.5 至 2，幅度为 0 至 2。"
	return ""

static func material(texture: Texture2D, spatial: bool = false) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = SPATIAL if spatial else CANVAS
	var region := Vector4(0, 0, 1, 1)
	var source: Texture2D = texture
	if texture is AtlasTexture:
		source = texture.atlas
		var extent := source.get_size()
		region = Vector4(texture.region.position.x / extent.x, texture.region.position.y / extent.y, texture.region.size.x / extent.x, texture.region.size.y / extent.y)
	result.set_shader_parameter("region", region)
	if spatial: result.set_shader_parameter("art_texture", source)
	return result

static func present(target: ShaderMaterial, person: Dictionary, elapsed: float) -> void:
	var settings := config(person)
	target.set_shader_parameter("motion_mode", MODES.find(settings.mode))
	target.set_shader_parameter("amount", float(settings.amount))
	target.set_shader_parameter("phase", elapsed * TAU / 3.6 * float(settings.speed))

static func read_overrides(people: Array, path: String = SAVE_PATH) -> Dictionary:
	var result := {"people":people.duplicate(true), "error":""}
	if not FileAccess.file_exists(path): return result
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > 32768:
		result.error = "动态文件无法读取或超过 32 KB，已显示初始动态。"
		return result
	var parser := JSON.new()
	var parsed := parser.parse(file.get_as_text())
	var data: Variant = parser.data if parsed == OK else null
	if not data is Dictionary or data.size() != 2 or data.get("schema_version") != 1 or not data.get("motions") is Dictionary:
		result.error = "动态文件格式无效，已显示初始动态。"
		return result
	var ids: Array = people.map(func(p: Dictionary): return str(p.id))
	for id: Variant in data.motions:
		if id not in ids or not validate(data.motions[id]).is_empty():
			result.error = "动态文件参数无效，已显示初始动态。"
			return result
	for p: Dictionary in result.people:
		if data.motions.has(p.id): p.motion = data.motions[p.id].duplicate(true)
	return result

static func save_overrides(people: Array, path: String = SAVE_PATH) -> String:
	var data := {"schema_version":1, "motions":{}}
	for p: Dictionary in people:
		var settings := config(p)
		var error := validate(settings)
		if not error.is_empty(): return error
		data.motions[str(p.id)] = settings
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null: return "未能写入人物动态。"
	file.store_string(JSON.stringify(data, "\t") + "\n")
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK: return "写入动态失败。"
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".tmp"), ProjectSettings.globalize_path(path)) != OK:
		return "未能替换人物动态。"
	return ""
