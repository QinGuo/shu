extends Node3D
## Selective reuse of Shu's approved daily town models and original clips.
## Presentation samples only; EngineSession / walker own position and actions.

signal foot_planted(left: bool)

var stage: Node
var role := ""
var skeleton: Skeleton3D
var animator: AnimationPlayer
var model: Node3D
var meshes: Array[MeshInstance3D] = []
var source_path := ""
var idle_clip: StringName
var walk_clip: StringName
var source_anchor := Vector3.ZERO
var display_scale := 1.0
var ground := Vector2.ZERO
var seat_height := 0.0
var elapsed := 0.0
var yaw := 0.0
var previous_point := Vector2.ZERO
var previous_stride := 0.0
var cycle_distance := 101.5
var available := false
var sampled_clip := ""
var sampled_seconds := 0.0
var contacts: Array[MeshInstance3D] = []
var floor_height := 0.0
var support_bone := -1
var support_anchor := Vector3.ZERO
var sole_indices: Array[int] = []
var gait_pixels := 0.0
var last_seconds := 0.0
var _fallback_sprite: Sprite3D = null
var _fallback_phase := 0

## Unified ~3.0-head 6-frame Walk/Run billboard (shared with Century Park & HD-2D battles).
const LOCO_SHEET_PATH := "res://assets/art/chapter1_cast/jiang_locomotion.webp"
const LOCO_IDLE_PATH := "res://assets/art/chapter1_cast/jiang_idle_unified.webp"
const LOCO_NORM_PATH := "res://assets/art/chapter1_cast/jiang_locomotion_normal.webp"
const LOCO_IDLE_NORM_PATH := "res://assets/art/chapter1_cast/jiang_idle_unified_normal.webp"
const DORSAL_LOCO_SHEET_PATH := "res://assets/art/chapter1_cast/jiang_dorsal_locomotion.webp"
const DORSAL_LOCO_NORM_PATH := "res://assets/art/chapter1_cast/jiang_dorsal_locomotion_normal.webp"
const DORSAL_IDLE_PATH := "res://assets/art/chapter1_cast/jiang_dorsal_idle.webp"
const DORSAL_IDLE_NORM_PATH := "res://assets/art/chapter1_cast/jiang_dorsal_idle_normal.webp"
const TOWN_VOL_SHADER_PATH := "res://scripts/chapter1/town_volumetric_standee.gdshader"
const LOCO_CELL := Vector2(256.0, 288.0)
const LOCO_BODY_PX := 236.0
const LOCO_RUN_BODY_PX := 224.0
const LOCO_FOOT_Y := 276.0
const LOCO_WALK_SPEED := 210.0
const LOCO_MODEL_HEIGHT := 2.096427
const CAMERA_PITCH_COS := 0.70710678
const FOLLOWER_REST_OFFSET := Vector2(-46.0, -14.0)
const COMPANION_SHEETS := {
	"chuxi": "res://assets/art/chapter1_cast/chuxi_locomotion.webp",
	"hongying": "res://assets/art/chapter1_cast/hongying_locomotion.webp",
	"tinglan": "res://assets/art/chapter1_cast/tinglan_locomotion.webp",
	"xiaotang": "res://assets/art/chapter1_cast/xiaotang_locomotion.webp",
	"yunzhou": "res://assets/art/chapter1_cast/yunzhou_locomotion.webp",
	"ally_xiaozhige": "res://assets/art/chapter1_cast/xiaozhige_locomotion.webp",
	"ally_moxiaosheng": "res://assets/art/chapter1_cast/moxiaosheng_locomotion.webp",
}
const COMPANION_NORMAL_SHEETS := {
	"chuxi": "res://assets/art/chapter1_cast/chuxi_locomotion_normal.webp",
	"hongying": "res://assets/art/chapter1_cast/hongying_locomotion_normal.webp",
	"tinglan": "res://assets/art/chapter1_cast/tinglan_locomotion_normal.webp",
	"xiaotang": "res://assets/art/chapter1_cast/xiaotang_locomotion_normal.webp",
	"yunzhou": "res://assets/art/chapter1_cast/yunzhou_locomotion_normal.webp",
	"ally_xiaozhige": "res://assets/art/chapter1_cast/xiaozhige_locomotion_normal.webp",
	"ally_moxiaosheng": "res://assets/art/chapter1_cast/moxiaosheng_locomotion_normal.webp",
}
var _loco_tex: Texture2D = null
var _idle_tex: Texture2D = null
var _loco_norm_tex: Texture2D = null
var _idle_norm_tex: Texture2D = null
var _dorsal_loco_tex: Texture2D = null
var _dorsal_loco_norm_tex: Texture2D = null
var _dorsal_idle_tex: Texture2D = null
var _dorsal_idle_norm_tex: Texture2D = null
var _loco_body_h := 1.52
var _loco_running := false
var _loco_speed_ema := 0.0
var _loco_anim_t := 0.0
var _loco_last_seconds := -1.0
var _loco_face_left := false
var _loco_face_dorsal := false
var companion_follower_id := ""
var _follower: Sprite3D = null
var _follower_tex: Texture2D = null
var _follower_norm_tex: Texture2D = null
var _player_vol_mat: ShaderMaterial = null
var _follower_vol_mat: ShaderMaterial = null
var _player_contact_shadow: MeshInstance3D = null
var _player_sun_shadow: MeshInstance3D = null
var _player_sun_shadow_mat: ShaderMaterial = null
var _follower_contact_shadow: MeshInstance3D = null
var _follower_sun_shadow: MeshInstance3D = null
var _follower_sun_shadow_mat: ShaderMaterial = null
var _follower_trail: Array[Vector2] = []
var _follower_anim_t := 0.0
var _follower_face_left := false
var _city_lighting_id := ""
var _city_time_phase := "day"
static var _contact_shadow_shader_res: Shader = null
static var _sun_shadow_shader_res: Shader = null
static var global_shadow_taps: int = 12

func setup(host: Node, actor_role: String, profile: Dictionary, at: Vector2) -> void:
	stage = host
	role = actor_role
	source_path = str(profile.model)
	ground = at
	previous_point = at
	idle_clip = StringName(str(profile.idle))
	walk_clip = StringName(str(profile.get("walk", "")))
	display_scale = float(profile.get("scale", 1.0))
	var anchor: Array = profile.get("anchor", [0, 0, 0])
	source_anchor = Vector3(float(anchor[0]), float(anchor[1]), float(anchor[2]))
	seat_height = float(profile.get("seat_height", 0.0))
	yaw = float(profile.get("yaw", 0.0))
	cycle_distance = float(profile.get("cycle_distance", 101.5))
	position = stage.call("logical_to_world", ground) + Vector3.UP * seat_height
	rotation.y = yaw
	set_process(false)
	if role == "player":
		add_to_group("shu_city_player_actor")
	if not ResourceLoader.exists(source_path):
		if role == "player":
			_setup_player_sprite_fallback()
		return
	var scene := load(source_path) as PackedScene
	if scene == null:
		return
	model = scene.instantiate() as Node3D
	add_child(model)
	for node: Node in model.find_children("*", "Skeleton3D", true, false):
		skeleton = node as Skeleton3D
		break
	for node: Node in model.find_children("*", "AnimationPlayer", true, false):
		animator = node as AnimationPlayer
		break
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		meshes.append(node as MeshInstance3D)
	if skeleton == null or animator == null or not animator.has_animation(idle_clip):
		return
	_prepare_materials()
	model.scale = Vector3.ONE * display_scale
	model.position = -source_anchor * display_scale
	animator.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_sample(idle_clip, 0.0)
	for bone_name: String in ["foot.L", "foot.R"]:
		var index := skeleton.find_bone(bone_name)
		if index < 0:
			continue
		var sole := _bone_position(index)
		floor_height = sole.y if contacts.is_empty() else minf(floor_height, sole.y)
		sole_indices.append(index)
		contacts.append(_make_contact())
	available = true
	_sync_contacts()
	# Keep the GLB only as the clip source for residents; present the player with the
	# unified 6-frame Walk/Run billboard so proportions match the park and battles.
	if role == "player" and ResourceLoader.exists(LOCO_SHEET_PATH):
		model.visible = false
		for c: MeshInstance3D in contacts:
			c.visible = false
		_setup_player_sprite_fallback()

func _create_town_volumetric_mat() -> ShaderMaterial:
	if not ResourceLoader.exists(TOWN_VOL_SHADER_PATH):
		return null
	var sh := load(TOWN_VOL_SHADER_PATH) as Shader
	if sh == null:
		return null
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("env_tint", Color(1.0, 1.0, 1.0, 1.0))
	mat.set_shader_parameter("rim_color", Color(1.0, 0.88, 0.68, 0.36))
	mat.set_shader_parameter("rim_dir_x", -1.0)
	mat.set_shader_parameter("wet_sheen", 0.10)
	mat.set_shader_parameter("ink_contrast", 1.04)
	mat.set_shader_parameter("has_normal_map", false)
	return mat


func _make_ground_shadow_pair(parent_node: Node3D, prefix: String) -> Dictionary:
	if _contact_shadow_shader_res == null:
		_contact_shadow_shader_res = Shader.new()
		_contact_shadow_shader_res.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float opacity = 0.36;
void fragment() {
	vec2 q = (UV - vec2(0.5)) * 2.0;
	float d = length(q);
	float core = pow(max(0.0, 1.0 - length(q * vec2(1.0, 1.25)) * 1.35), 1.6);
	ALBEDO = vec3(0.06, 0.07, 0.10);
	ALPHA = clamp(pow(max(0.0, 1.0 - d), 1.75) * 0.72 + core * 0.45, 0.0, 1.0) * opacity;
}
"""
	if _sun_shadow_shader_res == null:
		_sun_shadow_shader_res = Shader.new()
		_sun_shadow_shader_res.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D sprite_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 region_uv = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool flip_h = false;
uniform vec2 card_size = vec2(0.80, 1.60);
uniform float boot_pad = 0.0;
uniform vec2 sun_ground = vec2(0.40, -0.57);
uniform float opacity = 0.42;
uniform float penumbra_softness = 1.0;
uniform vec3 shadow_rgb = vec3(0.10, 0.12, 0.18);
uniform int shadow_taps = 12;

void vertex() {
	float h_frac = 1.0 - UV.y;
	float g_len = max(0.001, length(sun_ground));
	vec2 D = sun_ground / g_len;
	float s_z = (D.y >= 0.0) ? 1.0 : -1.0;
	vec2 perp_D = vec2(abs(D.y), -s_z * D.x);
	vec2 lat_axis = normalize(mix(vec2(1.0, 0.0), perp_D, 0.66 * smoothstep(0.0, 0.34, h_frac)));
	vec2 cast = sun_ground * (h_frac * card_size.y);
	vec2 pos = lat_axis * ((UV.x - 0.5) * card_size.x) + cast;
	VERTEX = vec3(pos.x, 0.0, pos.y);
}

float samp_a(vec2 lu) {
	if (lu.x < 0.0 || lu.x > 1.0 || lu.y < 0.0 || lu.y > 1.0) {
		return 0.0;
	}
	float sx = flip_h ? (1.0 - lu.x) : lu.x;
	return texture(sprite_tex, region_uv.xy + vec2(clamp(sx, 0.002, 0.998), clamp(lu.y, 0.002, 0.998)) * region_uv.zw).a;
}

void fragment() {
	float h_frac = 1.0 - UV.y;
	vec2 lu = vec2(UV.x, (1.0 - boot_pad) - h_frac * (1.0 - boot_pad));
	float blur_r = 0.0012 + pow(h_frac, 1.15) * 0.024 * penumbra_softness;
	vec2 blur_uv = vec2(blur_r * 1.15, blur_r * 0.92);
	float ign_rot = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) * 0.52;
	float acc = 0.0;
	float w_sum = 0.0;
	int tap_n = clamp(shadow_taps, 4, 12);
	float tap_nf = float(tap_n);
	for (int i = 0; i < 12; i++) {
		if (i >= tap_n) {
			break;
		}
		float fi = float(i);
		float r_i = sqrt((fi + 0.5) / tap_nf);
		float theta = fi * 2.39996323 + ign_rot;
		float w = exp(-r_i * r_i * 1.35);
		acc += samp_a(lu + vec2(cos(theta), sin(theta)) * (r_i * blur_uv)) * w;
		w_sum += w;
	}
	float occ = acc / max(0.001, w_sum);
	if (occ < 0.025) {
		discard;
	}
	float umbra = smoothstep(0.36, 0.78, occ);
	float penumbra = smoothstep(0.03, 0.68, occ);
	float shape_m = mix(penumbra * 0.92, umbra, 0.36);
	float dist_fade = mix(1.0, 0.68, pow(h_frac, 1.25));
	ALBEDO = shadow_rgb;
	ALPHA = clamp(shape_m * dist_fade * opacity, 0.0, 0.85);
}
"""
	var cm := PlaneMesh.new()
	cm.size = Vector2(0.52, 0.28)
	var cmat := ShaderMaterial.new()
	cmat.shader = _contact_shadow_shader_res
	cmat.set_shader_parameter("opacity", _shadow_contact_opacity())
	var contact := MeshInstance3D.new()
	contact.name = prefix + "ContactShadow"
	contact.mesh = cm
	contact.material_override = cmat
	contact.position = Vector3(0.0, 0.004, -0.01)
	contact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	contact.custom_aabb = AABB(Vector3(-1.5, -0.2, -1.5), Vector3(3.0, 1.0, 3.0))
	parent_node.add_child(contact)

	var sm := PlaneMesh.new()
	sm.size = Vector2(1.0, 1.0)
	sm.subdivide_width = 8
	sm.subdivide_depth = 16
	var sun_mat := ShaderMaterial.new()
	sun_mat.shader = _sun_shadow_shader_res
	_apply_shadow_style_to_mat(sun_mat)
	var sun := MeshInstance3D.new()
	sun.name = prefix + "SunSilhouetteShadow"
	sun.mesh = sm
	sun.material_override = sun_mat
	sun.position = Vector3(0.0, 0.002, 0.0)
	sun.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sun.custom_aabb = AABB(Vector3(-3.0, -0.4, -3.0), Vector3(6.0, 1.4, 6.0))
	sun.extra_cull_margin = 2.0
	parent_node.add_child(sun)
	return {"contact": contact, "sun": sun, "sun_mat": sun_mat, "contact_mat": cmat}


func _stage_sun_ground() -> Vector2:
	if stage != null and is_instance_valid(stage):
		var sun_v: Variant = stage.get("sun")
		if sun_v is DirectionalLight3D and is_instance_valid(sun_v):
			var ray: Vector3 = -(sun_v as DirectionalLight3D).basis.z
			var g := Vector2(ray.x, ray.z) / maxf(0.25, -ray.y)
			# Shortened so painted streets never get long shadows climbing walls/facades.
			return (g * 0.55).limit_length(0.40)
	return Vector2(0.25, -0.20)


func _shadow_style() -> Dictionary:
	var phase := _city_time_phase
	var op := 0.42
	var soft := 1.0
	var rgb := Vector3(0.10, 0.12, 0.18)
	match phase:
		"dusk", "sunset":
			op = 0.46
			rgb = Vector3(0.10, 0.11, 0.18)
		"rain":
			op = 0.26
			soft = 1.6
			rgb = Vector3(0.08, 0.11, 0.17)
		"night":
			op = 0.30
			soft = 1.35
			rgb = Vector3(0.06, 0.08, 0.16)
	return {"opacity": op, "softness": soft, "rgb": rgb}


func _shadow_contact_opacity() -> float:
	return 0.30 if _city_time_phase in ["rain", "night"] else 0.36


func _apply_shadow_style_to_mat(sun_mat: ShaderMaterial) -> void:
	if sun_mat == null:
		return
	var st := _shadow_style()
	sun_mat.set_shader_parameter("opacity", float(st["opacity"]))
	sun_mat.set_shader_parameter("penumbra_softness", float(st["softness"]))
	sun_mat.set_shader_parameter("shadow_rgb", st["rgb"] as Vector3)
	sun_mat.set_shader_parameter("sun_ground", _stage_sun_ground())
	sun_mat.set_shader_parameter("shadow_taps", global_shadow_taps)


func _refresh_shadow_styles() -> void:
	for m: ShaderMaterial in [_player_sun_shadow_mat, _follower_sun_shadow_mat]:
		_apply_shadow_style_to_mat(m)
	for c: MeshInstance3D in [_player_contact_shadow, _follower_contact_shadow]:
		if is_instance_valid(c) and c.material_override is ShaderMaterial:
			(c.material_override as ShaderMaterial).set_shader_parameter("opacity", _shadow_contact_opacity())


func _create_player_ground_shadows() -> void:
	if _player_contact_shadow == null or _player_sun_shadow == null:
		var pair := _make_ground_shadow_pair(self, "Player")
		_player_contact_shadow = pair["contact"] as MeshInstance3D
		_player_sun_shadow = pair["sun"] as MeshInstance3D
		_player_sun_shadow_mat = pair["sun_mat"] as ShaderMaterial


func _setup_player_sprite_fallback() -> void:
	# Match the authored jiang-town.glb stature (2.096427 model units * display_scale ≈ 1.55 m)
	# so the billboard stands as tall as the original 3D hero beside the painted residents.
	rotation.y = 0.0
	_loco_body_h = LOCO_MODEL_HEIGHT * display_scale * CAMERA_PITCH_COS
	if ResourceLoader.exists(LOCO_SHEET_PATH):
		_loco_tex = load(LOCO_SHEET_PATH) as Texture2D
	if ResourceLoader.exists(LOCO_IDLE_PATH):
		_idle_tex = load(LOCO_IDLE_PATH) as Texture2D
	if ResourceLoader.exists(LOCO_NORM_PATH):
		_loco_norm_tex = load(LOCO_NORM_PATH) as Texture2D
	if ResourceLoader.exists(LOCO_IDLE_NORM_PATH):
		_idle_norm_tex = load(LOCO_IDLE_NORM_PATH) as Texture2D
	if ResourceLoader.exists(DORSAL_LOCO_SHEET_PATH):
		_dorsal_loco_tex = load(DORSAL_LOCO_SHEET_PATH) as Texture2D
	if ResourceLoader.exists(DORSAL_LOCO_NORM_PATH):
		_dorsal_loco_norm_tex = load(DORSAL_LOCO_NORM_PATH) as Texture2D
	if ResourceLoader.exists(DORSAL_IDLE_PATH):
		_dorsal_idle_tex = load(DORSAL_IDLE_PATH) as Texture2D
	if ResourceLoader.exists(DORSAL_IDLE_NORM_PATH):
		_dorsal_idle_norm_tex = load(DORSAL_IDLE_NORM_PATH) as Texture2D
	if _loco_tex != null:
		_fallback_sprite = _make_billboard("PlayerLocomotionSprite")
		_player_vol_mat = _create_town_volumetric_mat()
		if _player_vol_mat != null:
			_fallback_sprite.material_override = _player_vol_mat
		add_child(_fallback_sprite)
		_create_player_ground_shadows()
		_apply_player_frame(false, 0.0)
		available = true
		return
	_setup_static_player_sprite()


func _make_billboard(node_name: String) -> Sprite3D:
	var spr := Sprite3D.new()
	spr.name = node_name
	spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	spr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spr.shaded = false
	return spr


## Sets one Sprite3D to an idle (full texture) or locomotion cell with the foot pinned to the origin.
func _set_sheet_frame(spr: Sprite3D, sheet: Texture2D, idle: Texture2D, moving: bool, running: bool, frame: int, face_left: bool, body_h: float, sheet_norm: Texture2D = null, idle_norm: Texture2D = null, vol_mat: ShaderMaterial = null, sun_mat: ShaderMaterial = null) -> void:
	if spr == null:
		return
	var active_tex: Texture2D = null
	var active_norm: Texture2D = null
	var r_uv := Vector4(0.0, 0.0, 1.0, 1.0)
	if moving or idle == null:
		var s := maxf(0.25, float(sheet.get_width()) / 1536.0) if sheet != null else 1.0
		var cell := LOCO_CELL * s
		var foot_y := LOCO_FOOT_Y * s
		spr.texture = sheet
		spr.region_enabled = true
		var row := 1 if running else 0
		var rx := float(frame % 6) * cell.x
		var ry := float(row) * cell.y
		spr.region_rect = Rect2(rx, ry, cell.x, cell.y)
		var ref_px := (LOCO_RUN_BODY_PX if running else LOCO_BODY_PX) * s
		spr.pixel_size = body_h / ref_px
		spr.offset = Vector2(0.0, cell.y * 0.5 - (cell.y - foot_y))
		active_tex = sheet
		active_norm = sheet_norm
		if sheet != null:
			var sw := maxf(float(sheet.get_width()), 1.0)
			var sh := maxf(float(sheet.get_height()), 1.0)
			r_uv = Vector4(rx / sw, ry / sh, cell.x / sw, cell.y / sh)
	else:
		spr.texture = idle
		spr.region_enabled = false
		var ih := float(idle.get_height())
		spr.pixel_size = body_h / maxf(ih, 1.0)
		spr.offset = Vector2(0.0, ih * 0.5)
		active_tex = idle
		active_norm = idle_norm
	spr.flip_h = face_left
	var mat := vol_mat if vol_mat != null else (spr.material_override as ShaderMaterial)
	if mat != null:
		mat.set_shader_parameter("sprite_tex", active_tex)
		mat.set_shader_parameter("normal_tex", active_norm)
		mat.set_shader_parameter("has_normal_map", active_norm != null)
		mat.set_shader_parameter("region_uv", r_uv)
		mat.set_shader_parameter("flip_h", face_left)
		mat.set_shader_parameter("breath_time", float(Time.get_ticks_msec()) * 0.001)
		mat.set_shader_parameter("wind_strength", 0.34 if not moving else 0.48)
	if sun_mat != null:
		sun_mat.set_shader_parameter("sprite_tex", active_tex)
		sun_mat.set_shader_parameter("region_uv", r_uv)
		sun_mat.set_shader_parameter("flip_h", face_left)
		var reg_px := spr.region_rect.size if spr.region_enabled else (active_tex.get_size() if active_tex != null else Vector2(256.0, 288.0))
		var card := reg_px * spr.pixel_size
		card.y /= CAMERA_PITCH_COS
		sun_mat.set_shader_parameter("card_size", card)
		var bp := 0.0
		if spr.region_enabled:
			bp = (LOCO_CELL.y - LOCO_FOOT_Y) / LOCO_CELL.y
		sun_mat.set_shader_parameter("boot_pad", bp)
		sun_mat.set_shader_parameter("sun_ground", _stage_sun_ground())
		sun_mat.set_shader_parameter("shadow_taps", global_shadow_taps)


func _apply_player_frame(moving: bool, dt: float) -> void:
	if _loco_tex == null:
		return
	if moving:
		_loco_anim_t += dt
	else:
		_loco_anim_t = 0.0
	var fps := 13.5 if _loco_running else 9.0
	var use_dorsal := _loco_face_dorsal and _dorsal_loco_tex != null
	var sheet := _dorsal_loco_tex if use_dorsal else _loco_tex
	var sheet_norm := _dorsal_loco_norm_tex if use_dorsal else _loco_norm_tex
	var idle := (_dorsal_idle_tex if _dorsal_idle_tex != null else _idle_tex) if use_dorsal else _idle_tex
	var idle_norm := (_dorsal_idle_norm_tex if _dorsal_idle_tex != null else _idle_norm_tex) if use_dorsal else _idle_norm_tex
	_set_sheet_frame(_fallback_sprite, sheet, idle, moving, _loco_running, int(floor(_loco_anim_t * fps)), _loco_face_left, _loco_body_h, sheet_norm, idle_norm, _player_vol_mat, _player_sun_shadow_mat)


func set_companion_follower(comp_id: String) -> void:
	if comp_id == companion_follower_id:
		return
	companion_follower_id = comp_id
	if is_instance_valid(_follower):
		_follower.queue_free()
	_follower = null
	_follower_tex = null
	_follower_norm_tex = null
	_follower_vol_mat = null
	_follower_contact_shadow = null
	_follower_sun_shadow = null
	_follower_sun_shadow_mat = null
	_follower_trail.clear()
	var path := str(COMPANION_SHEETS.get(comp_id, ""))
	if path.is_empty() or not ResourceLoader.exists(path) or get_parent() == null:
		return
	_follower_tex = load(path) as Texture2D
	if _follower_tex == null:
		return
	var norm_path := str(COMPANION_NORMAL_SHEETS.get(comp_id, ""))
	if not norm_path.is_empty() and ResourceLoader.exists(norm_path):
		_follower_norm_tex = load(norm_path) as Texture2D
	_follower = _make_billboard("CompanionFollowerSprite_" + comp_id)
	_follower_vol_mat = _create_town_volumetric_mat()
	if _follower_vol_mat != null:
		_follower.material_override = _follower_vol_mat
		if not _city_lighting_id.is_empty():
			_apply_city_profile_to_mat(_follower_vol_mat, _city_lighting_id, _city_time_phase)
	get_parent().add_child(_follower)
	var f_pair := _make_ground_shadow_pair(_follower, "Follower")
	_follower_contact_shadow = f_pair["contact"] as MeshInstance3D
	_follower_sun_shadow = f_pair["sun"] as MeshInstance3D
	_follower_sun_shadow_mat = f_pair["sun_mat"] as ShaderMaterial
	_follower_trail = [ground + FOLLOWER_REST_OFFSET, ground]
	var init_pos: Vector3 = (stage.call("logical_to_world", ground + FOLLOWER_REST_OFFSET) + Vector3(0.0, 0.0, -0.06)) if stage != null else (position + Vector3(-0.88, 0.0, -0.27))
	_follower.position = init_pos
	_follower.scale = scale
	_set_sheet_frame(_follower, _follower_tex, null, true, false, 0, false, _loco_body_h * 0.97, _follower_norm_tex, null, _follower_vol_mat, _follower_sun_shadow_mat)


func apply_city_lighting_profile(city_id: String, time_phase := "day") -> void:
	_city_lighting_id = city_id
	_city_time_phase = time_phase
	if _player_vol_mat != null:
		_apply_city_profile_to_mat(_player_vol_mat, city_id, time_phase)
	if _follower_vol_mat != null:
		_apply_city_profile_to_mat(_follower_vol_mat, city_id, time_phase)
	_refresh_shadow_styles()


static func _apply_city_profile_to_mat(mat: ShaderMaterial, city_id: String, time_phase: String) -> void:
	if mat == null:
		return
	var is_rain := time_phase == "rain"
	var is_night := time_phase == "night"
	var is_dusk := time_phase in ["dusk", "sunset", "night", "rain"]
	if city_id == "hangzhou":
		var hz_tint := Color(0.80, 0.90, 0.98) if is_night else (Color(0.86, 0.95, 1.00) if is_dusk else Color(0.92, 0.99, 1.02))
		mat.set_shader_parameter("env_tint", hz_tint)
		mat.set_shader_parameter("rim_color", Color(0.72, 0.96, 0.92, 0.48 if is_dusk else 0.40))
		mat.set_shader_parameter("rim_dir_x", 0.78)
		mat.set_shader_parameter("wet_sheen", 0.56 if is_rain else (0.46 if is_dusk else 0.36))
		mat.set_shader_parameter("ink_contrast", 1.06)
		mat.set_shader_parameter("canopy_shade", 0.92 if is_dusk else 1.0)
		mat.set_shader_parameter("bounce_color", Color(0.56, 0.88, 0.86, 0.24 if is_dusk else 0.16))
		mat.set_shader_parameter("wind_strength", 0.44 if is_rain else 0.30)
	elif city_id == "chengdu":
		var cd_tint := Color(0.94, 0.84, 0.74) if is_night else (Color(1.05, 0.92, 0.80) if is_dusk else Color(1.02, 0.96, 0.89))
		mat.set_shader_parameter("env_tint", cd_tint)
		mat.set_shader_parameter("rim_color", Color(1.0, 0.82, 0.50, 0.50 if is_dusk else 0.42))
		mat.set_shader_parameter("rim_dir_x", -0.85)
		mat.set_shader_parameter("wet_sheen", 0.36 if is_rain else (0.26 if is_dusk else 0.16))
		mat.set_shader_parameter("ink_contrast", 1.07)
		mat.set_shader_parameter("canopy_shade", 0.93 if is_dusk else 1.01)
		mat.set_shader_parameter("bounce_color", Color(1.0, 0.76, 0.42, 0.26 if is_dusk else 0.14))
		mat.set_shader_parameter("wind_strength", 0.38 if is_rain else 0.26)
	else:
		mat.set_shader_parameter("env_tint", Color(1.0, 1.0, 1.0))
		mat.set_shader_parameter("rim_color", Color(1.0, 0.88, 0.68, 0.36))
		mat.set_shader_parameter("wet_sheen", 0.10)
		mat.set_shader_parameter("ink_contrast", 1.04)
		mat.set_shader_parameter("canopy_shade", 1.0)
		mat.set_shader_parameter("bounce_color", Color(0.95, 0.78, 0.50, 0.0))
		mat.set_shader_parameter("wind_strength", 0.24)


func _step_follower(point: Vector2, dt: float) -> void:
	if not is_instance_valid(_follower) or _follower_tex == null:
		return
	if _follower_trail.is_empty():
		_follower_trail = [point + FOLLOWER_REST_OFFSET, point]
	elif _follower_trail[-1].distance_to(point) > 2.0:
		_follower_trail.append(point)
	_follower.scale = scale
	# Trail ~58 logical px behind the hero along the walked path, never stepping onto them.
	var keep_px := 58.0
	var target := point
	var acc := 0.0
	for i in range(_follower_trail.size() - 1, 0, -1):
		var seg := _follower_trail[i].distance_to(_follower_trail[i - 1])
		if acc + seg >= keep_px:
			target = _follower_trail[i].lerp(_follower_trail[i - 1], (keep_px - acc) / maxf(seg, 0.001))
			while _follower_trail.size() > i + 1 and _follower_trail.size() > 96:
				_follower_trail.remove_at(0)
			break
		acc += seg
		target = _follower_trail[i - 1]
	var want: Vector3 = stage.call("logical_to_world", target) + Vector3(0.0, 0.0, -0.12)
	var prev := _follower.position
	_follower.position = prev.lerp(want, clampf(dt * 9.0, 0.0, 1.0))
	var moved := _follower.position.distance_to(prev)
	var moving := moved > 0.0015
	if absf(_follower.position.x - prev.x) > 0.0008:
		_follower_face_left = _follower.position.x < prev.x
	if moving:
		_follower_anim_t += dt
	else:
		_follower_anim_t = 0.0
	var fps := 13.5 if _loco_running else 9.0
	_set_sheet_frame(_follower, _follower_tex, null, true, _loco_running and moving, int(floor(_follower_anim_t * fps)) if moving else 1, _follower_face_left, _loco_body_h * 0.97, _follower_norm_tex, null, _follower_vol_mat, _follower_sun_shadow_mat)


func _exit_tree() -> void:
	if is_instance_valid(_follower):
		_follower.queue_free()
		_follower = null


func _setup_static_player_sprite() -> void:
	var fallback_path := "res://assets/art/chapter1_cast/jiang_standing.webp"
	if not ResourceLoader.exists(fallback_path):
		return
	var tex := load(fallback_path) as Texture2D
	if tex == null:
		return
	_fallback_sprite = Sprite3D.new()
	_fallback_sprite.name = "PlayerFallbackSprite"
	_fallback_sprite.texture = tex
	_fallback_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_fallback_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_fallback_sprite.alpha_scissor_threshold = 0.15
	var target_h := 1.52 * display_scale
	_fallback_sprite.pixel_size = target_h / maxf(float(tex.get_height()), 1.0)
	_fallback_sprite.offset = Vector2(0.0, float(tex.get_height()) * 0.48)
	_fallback_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_fallback_sprite)
	available = true


func sync(point: Vector2, stride: float, walking: bool, seconds: float) -> void:
	if not available:
		return
	if _fallback_sprite != null:
		var travel := maxf(stride - previous_stride, 0.0)
		var direction := point - previous_point
		var dt := clampf(seconds - _loco_last_seconds, 0.0, 0.1) if _loco_last_seconds >= 0.0 else 0.0
		_loco_last_seconds = seconds
		var dlen := direction.length()
		if walking and dlen > 0.5:
			if absf(direction.x) > 0.25:
				_loco_face_left = direction.x < 0.0
				if _loco_tex == null:
					_fallback_sprite.flip_h = _loco_face_left
			if direction.y < -0.28 * dlen:
				_loco_face_dorsal = true
			elif direction.y > -0.08 * dlen:
				_loco_face_dorsal = false
		if dt > 0.0:
			var inst_speed := direction.length() / dt
			_loco_speed_ema = lerpf(_loco_speed_ema, inst_speed, clampf(dt * 8.0, 0.0, 1.0))
		if not walking:
			_loco_speed_ema = 0.0
		_loco_running = walking and _loco_speed_ema > LOCO_WALK_SPEED * 1.25
		ground = point
		# The authored 6-frame cycle carries its own vertical stride; only bob the static fallback.
		var bob := absf(sin(gait_pixels * 0.12)) * 0.06 if (walking and _loco_tex == null) else 0.0
		position = stage.call("logical_to_world", ground) + Vector3.UP * (seat_height + bob)
		_apply_player_frame(walking, dt)
		_step_follower(point, dt)
		if walking and travel > 0.0:
			var horizontal_unit: float = stage.logical_to_world(Vector2.RIGHT).distance_to(stage.logical_to_world(Vector2.ZERO))
			var floor_distance: float = stage.logical_to_world(point).distance_to(stage.logical_to_world(previous_point))
			gait_pixels += floor_distance / maxf(horizontal_unit * maxf(scale.x, 0.001), 0.001)
			var cur_phase := int(floorf(gait_pixels / maxf(cycle_distance * 0.5, 1.0)))
			if cur_phase != _fallback_phase:
				_fallback_phase = cur_phase
				foot_planted.emit(cur_phase % 2 == 0)
		previous_point = point
		previous_stride = stride
		return
	if role == "player":
		var travel := maxf(stride - previous_stride, 0.0)
		var direction := point - previous_point
		if walking and direction.length_squared() > 0.25:
			var world_direction: Vector3 = stage.logical_to_world(point) - stage.logical_to_world(previous_point)
			yaw = rotate_toward(yaw, atan2(world_direction.x, world_direction.z), travel * 0.085)
		rotation.y = yaw
		ground = point
		position = stage.call("logical_to_world", ground)
		var clip := walk_clip if walking and animator.has_animation(walk_clip) else idle_clip
		var length := animator.get_animation(clip).length
		if walking and travel > 0.0:
			# Convert the foreshortened street coordinates back to floor distance.
			var horizontal_unit: float = stage.logical_to_world(Vector2.RIGHT).distance_to(stage.logical_to_world(Vector2.ZERO))
			var floor_distance: float = stage.logical_to_world(point).distance_to(stage.logical_to_world(previous_point))
			gait_pixels += floor_distance / (horizontal_unit * maxf(scale.x, 0.001))
		var phase := fposmod(gait_pixels / cycle_distance, 1.0) if clip == walk_clip else fposmod(seconds, length) / length
		_sample(clip, phase * length)
		var previous_support := support_bone
		_plant_support_foot(clip == walk_clip, seconds)
		if travel > 0.0 and support_bone >= 0 and support_bone != previous_support:
			foot_planted.emit(support_bone == sole_indices[0])
		previous_point = point
		previous_stride = stride
	else:
		_sample(idle_clip, fposmod(seconds, animator.get_animation(idle_clip).length))
	_sync_contacts()

func _plant_support_foot(walking: bool, seconds: float) -> void:
	var rest := -source_anchor * model.scale
	var dt := clampf(seconds - last_seconds, 0.0, 0.10)
	last_seconds = seconds
	if not walking or sole_indices.size() != 2:
		support_bone = -1
		model.position = model.position.lerp(rest, 1.0 - exp(-20.0 * dt))
		return
	var left := sole_indices[0]
	var right := sole_indices[1]
	var lower := left if _bone_position(left).y < _bone_position(right).y else right
	if support_bone < 0 or _bone_position(support_bone).y > _bone_position(lower).y + 0.015:
		support_bone = lower
		support_anchor = transform * _bone_position(lower)
	var delta_local := transform.affine_inverse() * support_anchor - _bone_position(support_bone)
	var shift := model.position - rest + Vector3(delta_local.x, 0.0, delta_local.z)
	model.position = rest + shift.limit_length(0.15)

func copy_walk_from(source: Node3D) -> void:
	if source == null or source.animator == null or animator == null or skeleton == null:
		return
	var animation: Animation = source.animator.get_animation(source.walk_clip).duplicate(true)
	var relative_path := str(animator.get_node(animator.root_node).get_path_to(skeleton))
	for index in animation.get_track_count():
		var track := str(animation.track_get_path(index))
		animation.track_set_path(index, NodePath(relative_path + ":" + track.get_slice(":", 1)))
	var library := AnimationLibrary.new()
	library.add_animation(&"walk", animation)
	animator.add_animation_library(&"street", library)
	walk_clip = &"street/walk"


func _sample(clip: StringName, seconds: float) -> void:
	animator.play(clip)
	animator.seek(seconds, true)
	animator.pause()
	skeleton.force_update_all_bone_transforms()
	sampled_clip = str(clip)
	sampled_seconds = seconds

func _make_contact() -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(0.25, 0.43)
	node.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.36, 0.74, 1.0])
	gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.24), Color(1, 1, 1, 0)])
	var fade := GradientTexture2D.new()
	fade.gradient = gradient
	fade.fill = GradientTexture2D.FILL_RADIAL
	fade.fill_from = Vector2(0.5, 0.5)
	fade.fill_to = Vector2(0.5, 1)
	mat.albedo_texture = fade
	mat.albedo_color = Color(0.16, 0.18, 0.13, 0.35)
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node

func _sync_contacts() -> void:

	for index: int in range(contacts.size()):
		var at := _bone_position(sole_indices[index])
		# Contacts are actor children. Local coordinates work before the view is
		# attached and follow its yaw without global-transform access.
		contacts[index].position = Vector3(at.x, 0.004 - position.y, at.z + 0.065)
		var lift := maxf(at.y - floor_height, 0.0)
		(contacts[index].material_override as StandardMaterial3D).albedo_color.a = lerpf(0.61, 0.06, clampf(lift / 0.14, 0.0, 1.0))

func _bone_position(index: int) -> Vector3:
	# Bone global poses are relative to Skeleton3D, not the scene tree. Compose
	# the authored local node chain so detached UI construction stays valid.
	var relative := Transform3D.IDENTITY
	var cursor: Node = skeleton
	while cursor != null and cursor != self:
		if cursor is Node3D:
			relative = (cursor as Node3D).transform * relative
		cursor = cursor.get_parent()
	return relative * skeleton.get_bone_global_pose(index).origin

func _prepare_materials() -> void:
	# Retain original embedded texture payloads. Match the approved Compatibility
	# adapter's vertex-color conversion once at runtime, never rebake the GLBs.
	for instance: MeshInstance3D in meshes:
		var source := instance.mesh
		var local_mesh := ArrayMesh.new()
		for surface: int in range(source.get_surface_count()):
			var arrays := source.surface_get_arrays(surface)
			var original := instance.get_active_material(surface) as StandardMaterial3D
			var mat := original.duplicate() as StandardMaterial3D if original != null else StandardMaterial3D.new()
			if arrays[Mesh.ARRAY_COLOR] != null:
				var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
				if not colors.is_empty():
					var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
					for index: int in range(colors.size()):
						var dye := colors[index].linear_to_srgb()
						if role == "player" and dye.b > dye.r * 1.08:
							var shoulder := smoothstep(0.78, 1.35, vertices[index].y)
							dye = dye.lerp(Color(0.70, 0.85, 0.92, dye.a), shoulder * 0.28)
						colors[index] = dye
					arrays[Mesh.ARRAY_COLOR] = colors
					mat.vertex_color_use_as_albedo = true
					mat.vertex_color_is_srgb = true
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
			mat.roughness = maxf(mat.roughness, 0.82) if role == "player" else clampf(mat.roughness, 0.28, 1.0)
			mat.metallic = 0.0
			local_mesh.add_surface_from_arrays(source.surface_get_primitive_type(surface), arrays)
			local_mesh.surface_set_material(surface, mat)
		instance.mesh = local_mesh

func audit() -> Dictionary:
	var mat := _player_vol_mat if _follower_vol_mat == null else _follower_vol_mat
	return {"available": available, "role": role, "model": source_path,
		"locomotion_sheet": _loco_tex != null, "running": _loco_running,
		"dorsal": _loco_face_dorsal,
		"volumetric_shader": _player_vol_mat != null,
		"companion_follower": companion_follower_id if is_instance_valid(_follower) else "",
		"companion_normal_map": _follower_norm_tex != null,
		"follower_shadows": is_instance_valid(_follower_contact_shadow) and is_instance_valid(_follower_sun_shadow),
		"city_lighting": _city_lighting_id,
		"has_shadow_mat": mat != null,
		"bone_count": skeleton.get_bone_count() if skeleton != null else 0,
		"mesh_count": meshes.size(), "clip": sampled_clip, "seconds": sampled_seconds,
		"point": ground, "world_position": position, "yaw": yaw,
		"model_scale": display_scale, "source_anchor": source_anchor,
		"time_authority": "walker distance for walk; stage controlled elapsed for idle",
		"foot_contacts": contacts.size()}
