extends Node3D
class_name Hd2dStandeeFighter

## HD-2D upright paper-standee fighter with martial-arts body choreography:
##  - Jiang Yanqiu: 30fps painted sword routines with exact frame-event triggers (sets.json 出剑 frames)
##  - Tinglan / Staff / Blade: 4-stance articulated transitions (windup -> strike_a -> strike_b -> finisher)
##  - Coupled 8-frame 2D Song-ink weapon slashes, rising arcs, whirlwinds, and footwork dust
##  - Physical target reactions: airborne juggle launch, spin-turn, hitstop freeze, and stagger

const STANDEE_SHADER := preload("res://scripts/chapter1/hd2d_standee.gdshader")
const CELL_CROP := Rect2(50.0, 36.0, 390.0, 436.0)
const CELL_SIZE := 512.0
const ATLAS_COLS := 5

const CLIP_DIRS := {
	"idle": "res://assets/art/jiang_sword_cycle/idle",
	"songfeng": "res://assets/art/jiang_sword_cycle/action",
	"chuanyun": "res://assets/art/jiang_sword_cycle/action-chuanyun",
	"huilan": "res://assets/art/jiang_sword_cycle/action-huilan",
	"tiaoyue": "res://assets/art/jiang_sword_cycle/action-tiaoyue",
	"xieying": "res://assets/art/jiang_sword_cycle/action-xieying",
}

var _camera: Camera3D
var _vfx: Hd2dWuxiaVfx
var _card_root: Node3D
var _tilt_pivot: Node3D
var _quad_mesh_instance: MeshInstance3D
var _material: ShaderMaterial
var _edge_feather_inst: MeshInstance3D
var _edge_feather_mat: ShaderMaterial
var _front_weapon_arc: MeshInstance3D
var _front_arc_mat: ShaderMaterial
var _rear_cloak_arc: MeshInstance3D
var _rear_arc_mat: ShaderMaterial
var _shadow_disc: MeshInstance3D
var _shadow_mat: ShaderMaterial
var _sun_shadow_inst: MeshInstance3D
var _sun_shadow_mesh: PlaneMesh
var _sun_shadow_mat: ShaderMaterial

var _idle_tex: Texture2D
var _idle_normal_tex: Texture2D
var _idle_region: Rect2
var _attack_tex: Texture2D
var _attack_region: Rect2
var _attack_poses: Dictionary = {}
var _weapon_style := "sword"
var _ink_contrast := 1.04
var _has_idle_cycle := false
var _natural_facing := 1.0
var _facing_sign := 1.0
var _display_facing_sign := 1.0
var _tactical_facing := Vector3.RIGHT
var _pixel_scale := 0.0035
var _world_height := 1.56
var _card_world_size := Vector2(0.85, 1.56)
var _card_base_y := 0.80
var _turn_dip_y := 0.0
var _turn_angle_val := 0.0
var _orbit_turn_bias := 0.0
var _is_mid_turn_dorsal := false
var _camera_orbit_dorsal := false
var _active_pose_key := "strike_a"
var _turn_tween: Tween
var _breath_phase := 0.0
var _breath_time := 0.0
var _base_idle_weight := 1.0
var _is_attack_pose := false
var _defeated := false
var _base_tint := Color.WHITE
var _hitstop_timer := 0.0
var _hit_vib_timer := 0.0
var _hit_vib_duration := 0.08
var _hit_vib_amp := 0.052
var _hit_vib_phase := 0.0
var _body_lunge_val := 0.0
var _rim_decay_timer := 0.0
var _rim_peak_color := Color(1.0, 0.86, 0.62, 0.0)
var _weather_rim_color := Color(1.0, 0.88, 0.66, 0.14)
var _weather_env_tint := Color.WHITE
var _weather_wet_sheen := 0.0
var _sun_shadow_vec := Vector2(0.62, 0.42)
var _sun_shadow_opacity := 0.66
var _sun_shadow_len := 0.86
var _sun_shadow_softness := 1.0
var _sun_shadow_mul_tint := Color(0.38, 0.45, 0.56)
var _direct_light_occlusion := 0.0
var _local_light_shadow_offset := Vector2.ZERO
var _plate_tex_ref: Texture2D = null
var _plate_uv_rect := Vector4(0.0, 0.0, 1.0, 1.0)
var _plate_mood_tint := Vector3(1.0, 1.0, 1.0)

# Multi-frame sword clip + frame-accurate event triggers
var _active_clip := ""
var _clip_start_frame := 0
var _clip_end_frame := 0
var _clip_fps := 34.0
var _clip_elapsed := 0.0
var _clip_triggers: Array[Dictionary] = []
var _current_tex: Texture2D
var _current_region: Rect2

# Afterimage trail emitter state
var _afterimage_remaining := 0
var _afterimage_timer := 0.0
var _afterimage_interval := 0.045
var _afterimage_color := Color("#7ef4ff")
var _last_afterimage_pos := Vector3(9999.0, 9999.0, 9999.0)

var _locomotion_tex: Texture2D
var _locomotion_normal_tex: Texture2D
var _dorsal_idle_tex: Texture2D
var _dorsal_idle_normal_tex: Texture2D
var _dorsal_locomotion_tex: Texture2D
var _dorsal_locomotion_normal_tex: Texture2D
var _locomotion_cell_size := Vector2(256.0, 288.0)
var _locomotion_body_px := 236.0
var _locomotion_walk_frames := 6
var _locomotion_run_frames := 6
var _locomotion_tween: Tween

static var _cyl_unit_mesh: ArrayMesh
static var _edge_feather_mesh: ArrayMesh
static var _edge_feather_shader: Shader
static var _orbit_ribbon_shader: Shader
static var _contact_shadow_shader: Shader
static var _sun_silhouette_shader: Shader
static var _ghost_shader: Shader
static var _blade_glint_shader: Shader
static var _planar_refl_shader: Shader
static var _atlas_cache: Dictionary = {}
static var _boot_pad_cache: Dictionary = {}
static var global_shadow_taps: int = 12

var _century_cd_enabled := false
var _blade_glint_inst: MeshInstance3D = null
var _blade_glint_mat: ShaderMaterial = null
var _planar_refl_inst: MeshInstance3D = null
var _planar_refl_mat: ShaderMaterial = null
var _planar_refl_opacity: float = 0.16
var _planar_refl_tint: Color = Color(0.76, 0.88, 0.94, 1.0)
var _planar_refl_bounds: Vector4 = Vector4(-14.0, 14.0, -14.0, 14.0)
var _depth_clip_guard: float = 0.04
var _cd_flash_shadow_timer := 0.0
var _inertia_pos := 0.0
var _inertia_vel := 0.0
var _painted_ground_shadow_enabled: bool = false
var _cloud_shade: float = 1.0


static func _load_atlas_page(clip_id: String, page_idx: int) -> Texture2D:
	var dir_path: String = str(CLIP_DIRS.get(clip_id, ""))
	if dir_path.is_empty():
		return null
	var full_path := "%s/atlas-%02d.png" % [dir_path, page_idx]
	if _atlas_cache.has(full_path):
		return _atlas_cache[full_path] as Texture2D
	if not ResourceLoader.exists(full_path):
		# On Web before sword_arts.pck finishes streaming, gracefully reuse core songfeng slash frames
		# without caching under full_path so mounted pack frames take effect immediately afterwards.
		if clip_id not in ["idle", "songfeng"]:
			var fb_path := "%s/atlas-%02d.png" % [CLIP_DIRS["songfeng"], page_idx]
			if ResourceLoader.exists(fb_path):
				if _atlas_cache.has(fb_path):
					return _atlas_cache[fb_path] as Texture2D
				var fb_tex := load(fb_path) as Texture2D
				if fb_tex != null:
					_atlas_cache[fb_path] = fb_tex
				return fb_tex
		return null
	var tex := load(full_path) as Texture2D
	if tex != null:
		_atlas_cache[full_path] = tex
	return tex


static func _cell_region_for_frame(frame_in_page: int) -> Rect2:
	var col := frame_in_page % ATLAS_COLS
	var row := frame_in_page / ATLAS_COLS
	return Rect2(
		float(col) * CELL_SIZE + CELL_CROP.position.x,
		float(row) * CELL_SIZE + CELL_CROP.position.y,
		CELL_CROP.size.x,
		CELL_CROP.size.y
	)


static func authored_atlas_scale(tex: Texture2D) -> float:
	if tex == null:
		return 1.0
	var rp := tex.resource_path
	var auth_w := 0.0
	if rp.ends_with("_locomotion.webp") or rp.ends_with("park_unified_cast_6.webp"):
		auth_w = 1536.0
	elif rp.ends_with("hd2d_poses_park_beasts.webp"):
		auth_w = 1024.0
	elif rp.ends_with("hd2d_poses_heroines.webp") or rp.ends_with("hd2d_poses_villains.webp"):
		auth_w = 2688.0
	elif rp.ends_with("hd2d_poses_jiang.webp") or rp.ends_with("hd2d_poses_allies.webp") or rp.ends_with("hd2d_poses_rivals.webp") or rp.ends_with("hd2d_poses_bosses.webp"):
		auth_w = 3584.0
	if auth_w > 0.0:
		return maxf(0.25, float(tex.get_width()) / auth_w)
	return 1.0


func setup(config: Dictionary, camera: Camera3D, phase_offset := 0.0, vfx_director: Hd2dWuxiaVfx = null) -> void:
	_camera = camera
	_vfx = vfx_director
	_breath_phase = phase_offset
	_idle_tex = config.get("idle_tex") as Texture2D
	_idle_normal_tex = config.get("idle_normal_tex", null) as Texture2D
	_idle_region = config.get("idle_region", Rect2())
	_attack_tex = config.get("attack_tex", null) as Texture2D
	_attack_region = config.get("attack_region", Rect2())
	_attack_poses = config.get("attack_poses", {}).duplicate(true)
	_weapon_style = str(config.get("weapon_style", "sword"))
	_has_idle_cycle = bool(config.get("animated_jiang_cycle", false))
	_ink_contrast = float(config.get("ink_contrast", 1.16 if _has_idle_cycle else 1.04))
	_natural_facing = float(config.get("natural_facing", 1.0))
	_facing_sign = float(config.get("initial_facing", _natural_facing))
	_display_facing_sign = _facing_sign
	_tactical_facing = Vector3.RIGHT if _facing_sign >= 0.0 else Vector3.LEFT
	_world_height = float(config.get("height", 1.56))
	_base_idle_weight = clampf(float(config.get("idle_weight", 1.0)), 0.0, 1.2)
	_base_tint = config.get("tint", Color.WHITE)
	_locomotion_tex = config.get("locomotion_tex", null) as Texture2D
	_locomotion_normal_tex = config.get("locomotion_normal_tex", null) as Texture2D
	_dorsal_idle_tex = config.get("dorsal_idle_tex", null) as Texture2D
	_dorsal_idle_normal_tex = config.get("dorsal_idle_normal_tex", null) as Texture2D
	_dorsal_locomotion_tex = config.get("dorsal_locomotion_tex", null) as Texture2D
	_dorsal_locomotion_normal_tex = config.get("dorsal_locomotion_normal_tex", null) as Texture2D
	_locomotion_cell_size = config.get("locomotion_cell_size", Vector2(256.0, 288.0)) as Vector2
	_locomotion_body_px = float(config.get("locomotion_body_px", 236.0))
	_locomotion_walk_frames = int(config.get("locomotion_walk_frames", 6))
	_locomotion_run_frames = int(config.get("locomotion_run_frames", 6))

	if _has_idle_cycle and _idle_tex != null:
		_atlas_cache["res://assets/art/jiang_sword_cycle/idle/atlas-00.png"] = _idle_tex
		_idle_region = _cell_region_for_frame(0)

	if _idle_tex != null:
		var th0 := maxf(1.0, float(_idle_tex.get_height()))
		var idle_s := authored_atlas_scale(_idle_tex)
		var eff_idle_h := (_idle_region.size.y * idle_s) if (_idle_region.size.x > 0.0 and _idle_region.size.y > 0.0) else th0
		_pixel_scale = _world_height / maxf(1.0, eff_idle_h)

	_build_nodes()
	_apply_sprite(_idle_tex, _idle_region, 0.0, _idle_normal_tex)
	_sync_flip()
	_align_to_camera()


func set_vfx_director(vfx_director: Hd2dWuxiaVfx) -> void:
	_vfx = vfx_director


func card_anchor() -> Node3D:
	return _tilt_pivot if _tilt_pivot != null else self


func update_attack_poses(new_poses: Dictionary, idle_tex: Texture2D, idle_norm: Texture2D, idle_region: Rect2) -> void:
	_attack_poses = new_poses.duplicate(true)
	if idle_tex != null:
		_idle_tex = idle_tex
		_idle_normal_tex = idle_norm
		_idle_region = idle_region
		var idle_s := authored_atlas_scale(_idle_tex)
		var eff_h := (_idle_region.size.y * idle_s) if (_idle_region.size.x > 0.0 and _idle_region.size.y > 0.0) else maxf(1.0, float(_idle_tex.get_height()))
		_pixel_scale = _world_height / maxf(1.0, eff_h)
		if not _is_attack_pose:
			_apply_current_idle_sprite()


func facing_sign() -> float:
	return _facing_sign


func get_tactical_facing() -> Vector3:
	return _tactical_facing


func trigger_hitstop(duration := 0.055) -> void:
	_hitstop_timer = maxf(_hitstop_timer, duration)


## 58Hz Defender Kinetic Hit-Vibration: shakes violently during hitstop while attacker freezes at peak extension!
func trigger_hit_vibration(duration := 0.072, amplitude := 0.052) -> void:
	_hit_vib_duration = maxf(0.025, duration)
	_hit_vib_timer = maxf(_hit_vib_timer, _hit_vib_duration)
	_hit_vib_amp = amplitude
	_hit_vib_phase = 0.0


func _set_body_lunge_shear(val: float) -> void:
	_body_lunge_val = val
	if _material != null:
		_material.set_shader_parameter("body_lunge_shear", val)
	if _edge_feather_mat != null:
		_edge_feather_mat.set_shader_parameter("body_lunge_shear", val)
	if _blade_glint_mat != null:
		_blade_glint_mat.set_shader_parameter("body_lunge_shear", val)
	if _sun_shadow_mat != null:
		_sun_shadow_mat.set_shader_parameter("lunge_shear", val)


func pulse_rim_light(col: Color, intensity := 0.65, duration := 0.35) -> void:
	_rim_peak_color = Color(col.r, col.g, col.b, clampf(intensity, 0.0, 1.0))
	_rim_decay_timer = maxf(0.05, duration)
	if _material != null:
		_material.set_shader_parameter("rim_color", _rim_peak_color)


func set_wind_state(w_time: float, w_gust: float) -> void:
	var eff_gust := w_gust * clampf(_base_idle_weight, 0.08, 1.0)
	if _material != null:
		_material.set_shader_parameter("wind_time", w_time)
		_material.set_shader_parameter("wind_gust", eff_gust)
	if _edge_feather_mat != null:
		_edge_feather_mat.set_shader_parameter("wind_time", w_time)
		_edge_feather_mat.set_shader_parameter("wind_gust", eff_gust)
	if _sun_shadow_mat != null:
		_sun_shadow_mat.set_shader_parameter("wind_time", w_time)
		_sun_shadow_mat.set_shader_parameter("wind_gust", eff_gust)


func nudge_wind_impulse(vel_delta: float) -> void:
	_inertia_vel = clampf(_inertia_vel + vel_delta, -14.0, 14.0)


func set_weather_lighting(env_tint: Color, rim_col: Color, wet_sheen: float, sun_shadow_vec: Vector2, sun_shadow_alpha: float) -> void:
	_weather_env_tint = env_tint
	_weather_rim_color = rim_col
	_weather_wet_sheen = wet_sheen
	_sun_shadow_vec = sun_shadow_vec
	_sun_shadow_opacity = sun_shadow_alpha
	if _material != null:
		_material.set_shader_parameter("env_tint", env_tint)
		if _rim_decay_timer <= 0.0:
			_material.set_shader_parameter("rim_color", rim_col)
		_material.set_shader_parameter("wet_sheen", wet_sheen)
	if _edge_feather_mat != null:
		_edge_feather_mat.set_shader_parameter("env_tint", env_tint)
	if _sun_shadow_mat != null:
		_sun_shadow_mat.set_shader_parameter("shadow_dir", sun_shadow_vec)
		_sun_shadow_mat.set_shader_parameter("opacity", sun_shadow_alpha)


func set_rim_direction(dir_x: float) -> void:
	if _material != null:
		_material.set_shader_parameter("rim_dir_x", clampf(dir_x, -1.0, 1.0))


func is_century_park_cd_enabled() -> bool:
	return _century_cd_enabled


func set_century_park_cd_enabled(enabled: bool) -> void:
	_century_cd_enabled = enabled
	if _material != null:
		_material.set_shader_parameter("multiplane_depth", 1.0 if enabled else 0.0)
	if enabled and _blade_glint_inst == null and _tilt_pivot != null:
		_build_blade_glint_plane()
	if enabled and _planar_refl_inst == null:
		_build_planar_reflection_plane()
	if _blade_glint_inst != null:
		_blade_glint_inst.visible = enabled and not _defeated
		if enabled and _blade_glint_mat != null and _current_tex != null:
			_sync_blade_glint_texture(_current_tex, _current_region)
	if _planar_refl_inst != null:
		_planar_refl_inst.visible = enabled and not _defeated
		if enabled and _planar_refl_mat != null and _current_tex != null:
			_sync_planar_reflection_texture(_current_tex, _current_region)


func set_adaptive_stage_lighting(bounce_override: Color, canopy_eaves: float) -> void:
	if _material != null:
		_material.set_shader_parameter("ground_bounce_override", bounce_override)
		_material.set_shader_parameter("eaves_shade", clampf(canopy_eaves, 0.55, 1.05))
	if _planar_refl_mat != null:
		var refl_o := maxf(_planar_refl_opacity, 0.24) if (bounce_override.a > 0.28 and bounce_override.b > 0.70) else _planar_refl_opacity
		_planar_refl_mat.set_shader_parameter("refl_opacity", refl_o)


func set_spatial_lighting(c_shade: float, zone_rim: Color, use_zone_override := true) -> void:
	_cloud_shade = clampf(c_shade, 0.65, 1.05)
	if _material != null:
		_material.set_shader_parameter("cloud_shade", _cloud_shade)
		_material.set_shader_parameter("zone_light_rim", zone_rim)
		_material.set_shader_parameter("zone_light_override", 1.0 if use_zone_override else 0.0)


func set_shadow_style(shadow_len: float, softness: float, mul_tint: Color, sun_contrast := 0.30) -> void:
	_sun_shadow_len = clampf(shadow_len, 0.25, 1.80)
	_sun_shadow_softness = clampf(softness, 0.4, 2.6)
	_sun_shadow_mul_tint = mul_tint
	var tint_v := Vector3(mul_tint.r, mul_tint.g, mul_tint.b)
	if _sun_shadow_mat != null:
		_sun_shadow_mat.set_shader_parameter("shadow_len", _sun_shadow_len)
		_sun_shadow_mat.set_shader_parameter("penumbra_softness", _sun_shadow_softness)
		_sun_shadow_mat.set_shader_parameter("shadow_mul_tint", tint_v)
	if _shadow_mat != null:
		_shadow_mat.set_shader_parameter("shadow_mul_tint", tint_v)
	if _material != null:
		_material.set_shader_parameter("sun_side_contrast", clampf(sun_contrast, 0.0, 1.0))


func set_shadow_plate_context(plate_tex: Texture2D, uv_rect: Vector4, mood_tint := Vector3.ONE) -> void:
	_plate_tex_ref = plate_tex
	_plate_uv_rect = uv_rect
	_plate_mood_tint = mood_tint
	var has_pt := plate_tex != null
	if _sun_shadow_mat != null:
		_sun_shadow_mat.set_shader_parameter("has_plate_tex", has_pt)
		if has_pt:
			_sun_shadow_mat.set_shader_parameter("plate_tex", plate_tex)
		_sun_shadow_mat.set_shader_parameter("plate_uv_rect", uv_rect)
		_sun_shadow_mat.set_shader_parameter("plate_mood_tint", mood_tint)
	if _shadow_mat != null:
		_shadow_mat.set_shader_parameter("has_plate_tex", has_pt)
		if has_pt:
			_shadow_mat.set_shader_parameter("plate_tex", plate_tex)
		_shadow_mat.set_shader_parameter("plate_uv_rect", uv_rect)
		_shadow_mat.set_shader_parameter("plate_mood_tint", mood_tint)


func set_shadow_environment_modulation(direct_occ: float, local_light_off := Vector2.ZERO) -> void:
	_direct_light_occlusion = clampf(direct_occ, 0.0, 0.90)
	_local_light_shadow_offset = local_light_off


func set_sun_shadow_vector(sun_shadow_vec: Vector2, sun_shadow_alpha: float) -> void:
	_sun_shadow_vec = sun_shadow_vec
	_sun_shadow_opacity = clampf(sun_shadow_alpha, 0.08, 0.86)
	if _sun_shadow_mat != null:
		_sun_shadow_mat.set_shader_parameter("shadow_dir", _sun_shadow_vec)
		_sun_shadow_mat.set_shader_parameter("opacity", _sun_shadow_opacity)


func set_painted_ground_shadow_enabled(enabled: bool) -> void:
	_painted_ground_shadow_enabled = enabled
	if enabled and _sun_shadow_inst == null:
		_build_sun_silhouette_shadow()
	if _sun_shadow_inst != null:
		_sun_shadow_inst.visible = enabled and not _defeated
		if enabled and _current_tex != null:
			_sync_sun_shadow_texture(_current_tex, _current_region)
	if enabled and _plate_tex_ref != null:
		set_shadow_plate_context(_plate_tex_ref, _plate_uv_rect, _plate_mood_tint)


func _compute_boot_pad_frac(tex: Texture2D, region: Rect2) -> float:
	if tex == null:
		return 0.0
	var key := "%d_%d_%d_%d_%d" % [tex.get_rid().get_id(), int(region.position.x), int(region.position.y), int(region.size.x), int(region.size.y)]
	if _boot_pad_cache.has(key):
		return float(_boot_pad_cache[key])
	var img := tex.get_image()
	var pad := 0.0
	if img != null and region.size.x > 4.0 and region.size.y > 4.0:
		if img.is_compressed():
			img.decompress()
		var x0 := clampi(int(region.position.x), 0, img.get_width() - 1)
		var x1 := clampi(int(region.position.x + region.size.x) - 1, x0, img.get_width() - 1)
		var y0 := clampi(int(region.position.y), 0, img.get_height() - 1)
		var y1 := clampi(int(region.position.y + region.size.y) - 1, y0, img.get_height() - 1)
		var max_opaque_y := y1
		var found := false
		var min_scan := maxi(y0, y1 - int(region.size.y * 0.22))
		for yy in range(y1, min_scan - 1, -1):
			for xx in range(x0, x1 + 1, 2):
				if img.get_pixel(xx, yy).a > 0.28:
					max_opaque_y = yy
					found = true
					break
			if found:
				break
		if found:
			pad = clampf(float(y1 - max_opaque_y) / maxf(1.0, float(y1 - y0 + 1)), 0.0, 0.16)
	_boot_pad_cache[key] = pad
	return pad


func _sync_sun_shadow_texture(tex: Texture2D, region: Rect2) -> void:
	if tex == null:
		return
	var tw := maxf(1.0, float(tex.get_width()))
	var th := maxf(1.0, float(tex.get_height()))
	var uv_vec := Vector4(region.position.x / tw, region.position.y / th, region.size.x / tw, region.size.y / th)
	var should_flip := (_display_facing_sign * _natural_facing) < 0.0
	var shadow_w: float = _card_world_size.x * lerpf(1.0, 0.86, absf(sin(_turn_angle_val)))
	var boot_pad := _compute_boot_pad_frac(tex, region)
	if _sun_shadow_mat != null:
		_sun_shadow_mat.set_shader_parameter("sprite_tex", tex)
		_sun_shadow_mat.set_shader_parameter("uv_rect", uv_vec)
		_sun_shadow_mat.set_shader_parameter("flip_h", should_flip)
		_sun_shadow_mat.set_shader_parameter("card_size", Vector2(shadow_w, _card_world_size.y))
		_sun_shadow_mat.set_shader_parameter("boot_pad", boot_pad)
	if _shadow_mat != null:
		_shadow_mat.set_shader_parameter("has_sprite_tex", true)
		_shadow_mat.set_shader_parameter("sprite_tex", tex)
		_shadow_mat.set_shader_parameter("uv_rect", uv_vec)
		_shadow_mat.set_shader_parameter("flip_h", should_flip)
		_shadow_mat.set_shader_parameter("card_size", Vector2(shadow_w, _card_world_size.y))
		_shadow_mat.set_shader_parameter("boot_pad", boot_pad)


func _build_blade_glint_plane() -> void:
	if _tilt_pivot == null:
		return
	if _blade_glint_shader == null:
		_blade_glint_shader = Shader.new()
		_blade_glint_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform sampler2D sprite_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool flip_h = false;
uniform vec2 mesh_size = vec2(0.85, 1.60);
uniform float turn_angle = 0.0;
uniform float body_lunge_shear = 0.0;
uniform float breath_lift = 0.0;
uniform float idle_time = 0.0;
uniform float idle_weight = 1.0;
uniform vec4 glint_color : source_color = vec4(0.76, 0.96, 1.0, 1.0);

vec2 map_atlas_uv(vec2 local_u) {
	vec2 cu = clamp(local_u, vec2(0.001), vec2(0.999));
	if (flip_h) { cu.x = 1.0 - cu.x; }
	return uv_rect.xy + cu * uv_rect.zw;
}

void vertex() {
	float u_centered = UV.x - 0.5;
	float h_from_boots = clamp(1.0 - UV.y, 0.0, 1.0);
	float boot_pin = smoothstep(0.04, 0.16, h_from_boots);
	float eff_turn = clamp(turn_angle + sin(idle_time * 1.55) * 0.025 * idle_weight * boot_pin, -1.55, 1.55);
	float breadth = mix(1.0, 0.86, abs(sin(turn_angle)));
	float vx = VERTEX.x * mesh_size.x * breadth;
	float vy = VERTEX.y * mesh_size.y;
	float skeletal_dx = pow(h_from_boots, 1.26) * body_lunge_shear * mesh_size.y * 0.38;
	float skeletal_dy = smoothstep(0.18, 0.88, h_from_boots) * breath_lift * mesh_size.y;
	float b_wave = sin(idle_time * 2.45);
	float b_lag = sin(idle_time * 2.45 - 0.95);
	float limb_outer = smoothstep(0.15, 0.42, abs(u_centered)) * boot_pin;
	float poise_dy = b_lag * 0.014 * limb_outer * idle_weight;
	float poise_dz = b_lag * 0.026 * sign(u_centered) * limb_outer * idle_weight;
	float u_lead = u_centered * (flip_h ? -1.0 : 1.0);
	float fore_z = smoothstep(0.04, 0.34, u_lead) * smoothstep(0.18, 0.34, UV.y) * (1.0 - smoothstep(0.72, 0.88, UV.y)) * 0.054 * boot_pin;
	float barrel_z = cos(u_centered * 2.35) * 0.024 + sin(u_centered * 2.2) * sin(eff_turn) * 0.135;
	VERTEX = vec3(vx + skeletal_dx, vy + skeletal_dy + poise_dy, barrel_z + fore_z + poise_dz + 0.028);
}

void fragment() {
	vec4 tex = texture(sprite_tex, map_atlas_uv(UV));
	float luma = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	float max_c = max(tex.r, max(tex.g, tex.b));
	float min_c = min(tex.r, min(tex.g, tex.b));
	float sat = (max_c - min_c) / max(0.02, max_c);
	float steel_ice = smoothstep(0.68, 0.92, luma) * (1.0 - smoothstep(0.12, 0.34, sat));
	float gold_brass = smoothstep(0.52, 0.82, luma) * smoothstep(0.36, 0.72, sat) * step(tex.b + 0.12, tex.r);
	float metal_mask = clamp(steel_ice + gold_brass * 0.85, 0.0, 1.0);
	if (tex.a < 0.58 || metal_mask < 0.45) {
		discard;
	}
	float sweep = smoothstep(0.095, 0.0, abs(fract(UV.x * 0.65 + UV.y * 0.72) - fract(idle_time * 0.24 + sin(turn_angle) * 0.45)));
	if (sweep < 0.02) {
		discard;
	}
	ALBEDO = glint_color.rgb;
	ALPHA = clamp(sweep * metal_mask * 0.34, 0.0, 0.38);
}
"""
	_blade_glint_mat = ShaderMaterial.new()
	_blade_glint_mat.shader = _blade_glint_shader
	_blade_glint_mat.render_priority = 2
	_blade_glint_mat.set_shader_parameter("mesh_size", _card_world_size)
	_blade_glint_mat.set_shader_parameter("flip_h", (_display_facing_sign * _natural_facing) < 0.0)
	_blade_glint_inst = MeshInstance3D.new()
	_blade_glint_inst.name = "StandeeBladeGlintMesh"
	_blade_glint_inst.mesh = _get_edge_feather_mesh()
	_blade_glint_inst.custom_aabb = AABB(Vector3(-1.8, -1.8, -0.8), Vector3(3.6, 3.6, 1.6))
	_blade_glint_inst.material_override = _blade_glint_mat
	_blade_glint_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_blade_glint_inst.position = Vector3(0.0, _card_base_y + _turn_dip_y, 0.0)
	_blade_glint_inst.visible = _century_cd_enabled and not _defeated
	_tilt_pivot.add_child(_blade_glint_inst)


func _sync_blade_glint_texture(tex: Texture2D, region: Rect2) -> void:
	if _blade_glint_mat == null or tex == null:
		return
	var tw := maxf(1.0, float(tex.get_width()))
	var th := maxf(1.0, float(tex.get_height()))
	var uv_vec := Vector4(region.position.x / tw, region.position.y / th, region.size.x / tw, region.size.y / th)
	_blade_glint_mat.set_shader_parameter("mesh_size", _card_world_size)
	_blade_glint_mat.set_shader_parameter("sprite_tex", tex)
	_blade_glint_mat.set_shader_parameter("uv_rect", uv_vec)


func _build_planar_reflection_plane() -> void:
	if _planar_refl_shader == null:
		_planar_refl_shader = Shader.new()
		_planar_refl_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform sampler2D sprite_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool flip_h = false;
uniform vec2 card_size = vec2(0.85, 1.60);
uniform float wind_time = 0.0;
uniform float air_lift = 0.0;
uniform float refl_opacity : hint_range(0.0, 0.6) = 0.16;
uniform float refl_ripple_boost : hint_range(0.0, 2.0) = 0.0;
uniform vec3 refl_tint : source_color = vec3(0.76, 0.88, 0.94);
uniform vec4 stage_refl_bounds = vec4(-14.0, 14.0, -14.0, 14.0);

varying vec3 v_refl_world;

void vertex() {
	VERTEX.x = (UV.x - 0.5) * card_size.x;
	VERTEX.z = UV.y * card_size.y * 0.52 + 0.02;
	VERTEX.y = 0.0;
	v_refl_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (v_refl_world.x < stage_refl_bounds.x || v_refl_world.x > stage_refl_bounds.y || v_refl_world.z < stage_refl_bounds.z || v_refl_world.z > stage_refl_bounds.w) {
		discard;
	}
	float local_v = clamp(1.0 - UV.y * 0.58, 0.02, 0.995);
	float rip_amp = 0.008 * (1.0 + refl_ripple_boost * 1.45);
	float local_u = clamp(UV.x + (sin(UV.y * 22.0 + wind_time * 3.4) * 0.72 + cos(UV.y * 39.0 - wind_time * 2.3) * 0.28) * rip_amp * UV.y, 0.005, 0.995);
	if (flip_h) {
		local_u = 1.0 - local_u;
	}
	vec4 c = texture(sprite_tex, uv_rect.xy + vec2(local_u, local_v) * uv_rect.zw);
	if (c.a < 0.25) {
		discard;
	}
	float fade = pow(1.0 - UV.y, 2.2) * refl_opacity * clamp(1.0 - air_lift * 1.4, 0.0, 1.0);
	float glint = smoothstep(0.76, 0.98, sin(UV.y * 46.0 - wind_time * 2.8 + UV.x * 11.0)) * 0.14 * (1.0 + refl_ripple_boost * 0.5);
	ALBEDO = mix(c.rgb, refl_tint, 0.32) * 0.74 + refl_tint * glint;
	ALPHA = c.a * fade;
}
"""
	var rm := PlaneMesh.new()
	rm.size = Vector2(1.0, 1.0)
	rm.subdivide_width = 2
	rm.subdivide_depth = 4
	_planar_refl_mat = ShaderMaterial.new()
	_planar_refl_mat.shader = _planar_refl_shader
	_planar_refl_mat.render_priority = -2
	_planar_refl_mat.set_shader_parameter("card_size", _card_world_size)
	_planar_refl_mat.set_shader_parameter("flip_h", (_display_facing_sign * _natural_facing) < 0.0)
	_planar_refl_mat.set_shader_parameter("refl_opacity", _planar_refl_opacity)
	_planar_refl_mat.set_shader_parameter("refl_tint", Vector3(_planar_refl_tint.r, _planar_refl_tint.g, _planar_refl_tint.b))
	_planar_refl_mat.set_shader_parameter("stage_refl_bounds", _planar_refl_bounds)
	_planar_refl_inst = MeshInstance3D.new()
	_planar_refl_inst.name = "StandeePlanarReflection"
	_planar_refl_inst.mesh = rm
	_planar_refl_inst.material_override = _planar_refl_mat
	_planar_refl_inst.position = Vector3(0.0, 0.013, 0.0)
	_planar_refl_inst.custom_aabb = AABB(Vector3(-1.4, -0.2, -0.4), Vector3(2.8, 0.6, 2.2))
	_planar_refl_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_planar_refl_inst.visible = _century_cd_enabled and not _defeated
	add_child(_planar_refl_inst)


func set_planar_reflection_opacity(op: float) -> void:
	_planar_refl_opacity = clampf(op, 0.04, 0.42)
	if _planar_refl_mat != null:
		_planar_refl_mat.set_shader_parameter("refl_opacity", _planar_refl_opacity)


func set_planar_reflection_style(op: float, tint: Color) -> void:
	_planar_refl_opacity = clampf(op, 0.04, 0.42)
	_planar_refl_tint = tint
	if _planar_refl_mat != null:
		_planar_refl_mat.set_shader_parameter("refl_opacity", _planar_refl_opacity)
		_planar_refl_mat.set_shader_parameter("refl_tint", Vector3(tint.r, tint.g, tint.b))


func set_reflection_bounds(bounds: Vector4) -> void:
	_planar_refl_bounds = bounds
	if _planar_refl_mat != null:
		_planar_refl_mat.set_shader_parameter("stage_refl_bounds", _planar_refl_bounds)


func set_reflection_ripple(boost: float) -> void:
	if _planar_refl_mat != null:
		_planar_refl_mat.set_shader_parameter("refl_ripple_boost", clampf(boost, 0.0, 2.0))


func set_depth_clip_guard(guard_z: float) -> void:
	_depth_clip_guard = clampf(guard_z, -0.35, 0.35)
	if _material != null:
		_material.set_shader_parameter("depth_clip_guard", _depth_clip_guard)


func _sync_planar_reflection_texture(tex: Texture2D, region: Rect2) -> void:
	if _planar_refl_mat == null or tex == null:
		return
	var tw := maxf(1.0, float(tex.get_width()))
	var th := maxf(1.0, float(tex.get_height()))
	var uv_vec := Vector4(region.position.x / tw, region.position.y / th, region.size.x / tw, region.size.y / th)
	_planar_refl_mat.set_shader_parameter("card_size", _card_world_size)
	_planar_refl_mat.set_shader_parameter("sprite_tex", tex)
	_planar_refl_mat.set_shader_parameter("uv_rect", uv_vec)


func _spawn_cd_sword_point_light(qi_col: Color) -> void:
	if not _century_cd_enabled or _vfx == null or not is_inside_tree():
		return
	_vfx.spawn_combat_point_light(global_position + Vector3(0.54 * _facing_sign, 0.96, 0.34), qi_col, 0.85, 4.5, 0.32)
	_cd_flash_shadow_timer = 0.32
	if _sun_shadow_mat != null:
		_sun_shadow_mat.set_shader_parameter("shadow_dir", _sun_shadow_vec + Vector2(-0.16 * _facing_sign, 0.06))


static func _get_cylindrical_unit_mesh() -> ArrayMesh:
	if _cyl_unit_mesh != null:
		return _cyl_unit_mesh
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()

	# 1. Three recessed 3D miniature side-thickness shells (16x16 each, COLOR.r = 0.2, COLOR.g = slice 0.34..1.0)
	var rim_cols := 16
	var rim_rows := 16
	for s_idx in range(3):
		var slice_t := float(3 - s_idx) / 3.0
		var base_v := verts.size()
		for iy in range(rim_rows + 1):
			var v := float(iy) / float(rim_rows)
			var vy := 0.5 - v
			for ix in range(rim_cols + 1):
				var u := float(ix) / float(rim_cols)
				var vx := u - 0.5
				verts.append(Vector3(vx, vy, 0.0))
				norms.append(Vector3(0.0, 0.0, 1.0))
				uvs.append(Vector2(u, v))
				colors.append(Color(0.2, slice_t, 0.0, 1.0))
		var r_stride := rim_cols + 1
		for iy in range(rim_rows):
			for ix in range(rim_cols):
				var i0 := base_v + iy * r_stride + ix
				var i1 := i0 + 1
				var i2 := i0 + r_stride
				var i3 := i2 + 1
				indices.append(i0)
				indices.append(i1)
				indices.append(i2)
				indices.append(i1)
				indices.append(i3)
				indices.append(i2)

	# 2. Front High-Resolution 28x28 Sculpted 3D Relief Surface (COLOR.r = 1.0)
	var cols := 28
	var rows := 28
	var front_base := verts.size()
	for iy in range(rows + 1):
		var v := float(iy) / float(rows)
		var vy := 0.5 - v
		for ix in range(cols + 1):
			var u := float(ix) / float(cols)
			var vx := u - 0.5
			verts.append(Vector3(vx, vy, 0.0))
			norms.append(Vector3(0.0, 0.0, 1.0))
			uvs.append(Vector2(u, v))
			colors.append(Color(1.0, 0.0, 0.0, 1.0))
	var stride := cols + 1
	for iy in range(rows):
		for ix in range(cols):
			var i0 := front_base + iy * stride + ix
			var i1 := i0 + 1
			var i2 := i0 + stride
			var i3 := i2 + 1
			indices.append(i0)
			indices.append(i1)
			indices.append(i2)
			indices.append(i1)
			indices.append(i3)
			indices.append(i2)

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_COLOR] = colors
	arr[Mesh.ARRAY_INDEX] = indices
	_cyl_unit_mesh = ArrayMesh.new()
	_cyl_unit_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return _cyl_unit_mesh


static func _get_edge_feather_mesh() -> ArrayMesh:
	if _edge_feather_mesh != null:
		return _edge_feather_mesh
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var cols := 20
	var rows := 20
	for iy in range(rows + 1):
		var v := float(iy) / float(rows)
		var vy := 0.5 - v
		for ix in range(cols + 1):
			var u := float(ix) / float(cols)
			verts.append(Vector3(u - 0.5, vy, 0.0))
			norms.append(Vector3(0.0, 0.0, 1.0))
			uvs.append(Vector2(u, v))
	var stride := cols + 1
	for iy in range(rows):
		for ix in range(cols):
			var i0 := iy * stride + ix
			var i1 := i0 + 1
			var i2 := i0 + stride
			var i3 := i2 + 1
			indices.append(i0)
			indices.append(i1)
			indices.append(i2)
			indices.append(i1)
			indices.append(i3)
			indices.append(i2)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = indices
	_edge_feather_mesh = ArrayMesh.new()
	_edge_feather_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return _edge_feather_mesh


func _build_nodes() -> void:
	_build_contact_shadow()

	_card_root = Node3D.new()
	_card_root.name = "StandeeCardRoot"
	add_child(_card_root)

	_tilt_pivot = Node3D.new()
	_tilt_pivot.name = "StandeeTiltPivot"
	_card_root.add_child(_tilt_pivot)

	_material = ShaderMaterial.new()
	_material.shader = STANDEE_SHADER
	_material.set_shader_parameter("tint", _base_tint)
	_material.set_shader_parameter("flash_amount", 0.0)
	_material.set_shader_parameter("paper_lift", 0.012)
	_material.set_shader_parameter("ink_contrast", _ink_contrast)
	_material.set_shader_parameter("mesh_size", _card_world_size)
	_material.set_shader_parameter("cylinder_depth", 0.105)
	_material.set_shader_parameter("relief_depth", 0.148)
	_material.set_shader_parameter("rim_thickness", 0.056)
	_material.set_shader_parameter("turn_angle", 0.0)
	_material.set_shader_parameter("env_tint", _weather_env_tint)
	_material.set_shader_parameter("rim_color", _weather_rim_color)
	_material.set_shader_parameter("wet_sheen", _weather_wet_sheen)
	_material.set_shader_parameter("multiplane_depth", 0.0)
	_material.set_shader_parameter("depth_clip_guard", _depth_clip_guard)

	_quad_mesh_instance = MeshInstance3D.new()
	_quad_mesh_instance.name = "StandeeCylMesh"
	_quad_mesh_instance.mesh = _get_cylindrical_unit_mesh()
	_quad_mesh_instance.custom_aabb = AABB(Vector3(-1.8, -1.8, -0.8), Vector3(3.6, 3.6, 1.6))
	_quad_mesh_instance.material_override = _material
	# Casts real 4096px DirectionalLight3D silhouette shadows aligned 100% with the 3D stone table, columns & pines!
	_quad_mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	_tilt_pivot.add_child(_quad_mesh_instance)

	_build_edge_feather()
	_build_orbit_parallax_arcs()


func _build_edge_feather() -> void:
	if _edge_feather_shader == null:
		_edge_feather_shader = Shader.new()
		_edge_feather_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform sampler2D sprite_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D normal_tex : filter_linear, repeat_disable;
uniform bool has_normal_map = false;
uniform vec4 uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool flip_h = false;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 env_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec2 mesh_size = vec2(0.85, 1.60);
uniform float cylinder_depth = 0.105;
uniform float relief_depth = 0.148;
uniform float turn_angle = 0.0;
uniform float body_lunge_shear = 0.0;
uniform float breath_lift = 0.0;
uniform float idle_time = 0.0;
uniform float idle_weight = 1.0;
uniform float wind_time = 0.0;
uniform float wind_gust = 0.35;

vec2 map_atlas_uv(vec2 local_u) {
	vec2 cu = clamp(local_u, vec2(0.001), vec2(0.999));
	if (flip_h) { cu.x = 1.0 - cu.x; }
	return uv_rect.xy + cu * uv_rect.zw;
}

void vertex() {
	float u_centered = UV.x - 0.5;
	float h_from_boots = clamp(1.0 - UV.y, 0.0, 1.0);
	float boot_pin = smoothstep(0.04, 0.16, h_from_boots);
	float idle_yaw = sin(idle_time * 1.55) * 0.105 * idle_weight;
	float eff_turn = clamp(turn_angle + idle_yaw * boot_pin, -1.55, 1.55);
	float breadth = mix(1.0, 0.86, abs(sin(turn_angle)));
	float vx = VERTEX.x * mesh_size.x * breadth;
	float vy = VERTEX.y * mesh_size.y;

	float dome_h = cos(clamp(u_centered * 2.1, -1.5, 1.5)) * sin(clamp(UV.y, 0.02, 0.98) * 3.14159265);
	if (has_normal_map) {
		dome_h = textureLod(normal_tex, map_atlas_uv(UV), 0.0).a;
	}
	float skeletal_dx = pow(h_from_boots, 1.26) * body_lunge_shear * mesh_size.y * 0.38;
	float skeletal_dy = smoothstep(0.18, 0.88, h_from_boots) * breath_lift * mesh_size.y;
	float b_wave = sin(idle_time * 2.45);
	float b_lag = sin(idle_time * 2.45 - 0.95);
	float knee_sway_x = sin(idle_time * 1.225) * 0.011 * boot_pin * (1.0 - smoothstep(0.45, 0.85, h_from_boots)) * idle_weight;
	float chest_z = b_wave * 0.016 * smoothstep(0.28, 0.78, h_from_boots) * idle_weight;
	float limb_outer = smoothstep(0.15, 0.42, abs(u_centered)) * boot_pin;
	float poise_dy = b_lag * 0.014 * limb_outer * idle_weight;
	float poise_dz = b_lag * 0.026 * sign(u_centered) * limb_outer * idle_weight;

	vec3 inst_w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float cloth_mask = smoothstep(0.14, 0.78, UV.y) * boot_pin * smoothstep(0.12, 0.44, abs(u_centered));
	float w_wave = sin(wind_time * 3.8 + UV.y * 5.2 - inst_w.x * 0.8) * 0.65 + sin(wind_time * 6.4 - UV.x * 4.5) * 0.35;
	float cloth_dx = w_wave * (0.012 + 0.024 * wind_gust) * cloth_mask;
	float cloth_dz = cos(wind_time * 4.4 + UV.y * 6.0) * (0.012 + 0.022 * wind_gust) * cloth_mask;

	float barrel_z = cos(u_centered * 2.35) * cylinder_depth;
	float sculpt_z = dome_h * relief_depth;
	float yaw_z = sin(u_centered * 2.2) * sin(eff_turn) * 0.135;
	float parallax_x = (barrel_z + sculpt_z - 0.095) * sin(eff_turn * 0.90) * boot_pin;

	VERTEX = vec3(
		vx + skeletal_dx + knee_sway_x + cloth_dx + parallax_x,
		vy + skeletal_dy + poise_dy,
		barrel_z + sculpt_z + yaw_z + chest_z + poise_dz + cloth_dz - 0.004
	);
}

void fragment() {
	vec4 tex = texture(sprite_tex, map_atlas_uv(UV));
	float fw = clamp(fwidth(tex.a), 0.025, 0.22);
	float aa = smoothstep(0.30 - fw * 1.65, 0.30 + fw * 0.35, tex.a);
	if (aa <= 0.015 || tex.a > 0.30 + fw * 0.75) {
		discard;
	}
	ALBEDO = tex.rgb * tint.rgb * env_tint.rgb * 0.48;
	ALPHA = aa * 0.86;
}
"""
	_edge_feather_mat = ShaderMaterial.new()
	_edge_feather_mat.shader = _edge_feather_shader
	_edge_feather_mat.render_priority = 1
	_edge_feather_mat.set_shader_parameter("tint", _base_tint)
	_edge_feather_mat.set_shader_parameter("env_tint", _weather_env_tint)
	_edge_feather_mat.set_shader_parameter("mesh_size", _card_world_size)

	_edge_feather_inst = MeshInstance3D.new()
	_edge_feather_inst.name = "StandeeEdgeFeather"
	_edge_feather_inst.mesh = _get_edge_feather_mesh()
	_edge_feather_inst.custom_aabb = AABB(Vector3(-1.8, -1.8, -0.8), Vector3(3.6, 3.6, 1.6))
	_edge_feather_inst.material_override = _edge_feather_mat
	_edge_feather_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_edge_feather_inst.visible = false
	_tilt_pivot.add_child(_edge_feather_inst)


func _build_orbit_parallax_arcs() -> void:
	if _orbit_ribbon_shader == null:
		_orbit_ribbon_shader = Shader.new()
		_orbit_ribbon_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform vec4 arc_color : source_color = vec4(0.65, 0.96, 0.92, 1.0);
uniform vec4 core_color : source_color = vec4(1.0, 0.99, 0.94, 1.0);
uniform float arc_alpha : hint_range(0.0, 1.0) = 0.0;
uniform bool flip_dir = false;

void fragment() {
	float u = flip_dir ? (1.0 - UV.x) : UV.x;
	float arch = sin(u * 3.14159265) * 0.22;
	float dv = abs((UV.y - 0.5) + arch - 0.11);
	float half_w = sin(pow(u, 0.78) * 3.14159265) * 0.28;
	if (dv > half_w || arc_alpha <= 0.01) {
		discard;
	}
	float edge = smoothstep(half_w, half_w * 0.18, dv);
	float head_glow = smoothstep(0.25, 0.92, u);
	vec3 ink_rim = arc_color.rgb * 0.35;
	vec3 body_col = mix(arc_color.rgb, core_color.rgb, edge * 0.68 * head_glow);
	ALBEDO = mix(ink_rim, body_col, smoothstep(0.0, 0.38, edge));
	ALPHA = edge * arc_alpha * sin(u * 3.14159265);
}
"""
	var weapon_col := Color("#9ef6e4")
	var cloak_col := Color("#3d9e96")
	match _weapon_style:
		"frost":
			weapon_col = Color("#7ef2ff")
			cloak_col = Color("#4aa8b8")
		"staff":
			weapon_col = Color("#ffc458")
			cloak_col = Color("#c84b39")
		"blade":
			weapon_col = Color("#ff4769")
			cloak_col = Color("#7c527d")
		"lotus":
			weapon_col = Color("#58d8c2")
			cloak_col = Color("#f6a8c0")
		"crimson_flame":
			weapon_col = Color("#e8422e")
			cloak_col = Color("#f4be42")
		"mask_opera":
			weapon_col = Color("#d83b2d")
			cloak_col = Color("#3c1e2a")
		"heavy_iron":
			weapon_col = Color("#c99c4a")
			cloak_col = Color("#2f2a24")

	var front_q := QuadMesh.new()
	front_q.size = Vector2(0.66, 0.24)
	_front_arc_mat = ShaderMaterial.new()
	_front_arc_mat.shader = _orbit_ribbon_shader
	_front_arc_mat.render_priority = 4
	_front_arc_mat.set_shader_parameter("arc_color", weapon_col)
	_front_arc_mat.set_shader_parameter("core_color", Color("#fffdf5"))
	_front_arc_mat.set_shader_parameter("arc_alpha", 0.0)
	_front_weapon_arc = MeshInstance3D.new()
	_front_weapon_arc.name = "FrontWeaponOrbitArc"
	_front_weapon_arc.mesh = front_q
	_front_weapon_arc.material_override = _front_arc_mat
	_front_weapon_arc.visible = false
	_front_weapon_arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tilt_pivot.add_child(_front_weapon_arc)

	var rear_q := QuadMesh.new()
	rear_q.size = Vector2(0.54, 0.26)
	_rear_arc_mat = ShaderMaterial.new()
	_rear_arc_mat.shader = _orbit_ribbon_shader
	_rear_arc_mat.render_priority = -1
	_rear_arc_mat.set_shader_parameter("arc_color", cloak_col)
	_rear_arc_mat.set_shader_parameter("core_color", cloak_col.lightened(0.32))
	_rear_arc_mat.set_shader_parameter("arc_alpha", 0.0)
	_rear_cloak_arc = MeshInstance3D.new()
	_rear_cloak_arc.name = "RearCloakOrbitArc"
	_rear_cloak_arc.mesh = rear_q
	_rear_cloak_arc.material_override = _rear_arc_mat
	_rear_cloak_arc.visible = false
	_rear_cloak_arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tilt_pivot.add_child(_rear_cloak_arc)


func _build_sun_silhouette_shadow() -> void:
	if _sun_silhouette_shader == null:
		_sun_silhouette_shader = Shader.new()
		_sun_silhouette_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform sampler2D sprite_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D plate_tex : source_color, hint_default_white, filter_linear, repeat_disable;
uniform bool has_plate_tex = false;
uniform vec4 plate_uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec3 plate_mood_tint = vec3(1.0, 1.0, 1.0);
uniform vec3 shadow_mul_tint = vec3(0.38, 0.45, 0.56);
uniform vec4 uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool flip_h = false;
uniform vec2 shadow_dir = vec2(0.62, 0.42);
uniform float shadow_len : hint_range(0.25, 1.80) = 0.86;
uniform float penumbra_softness : hint_range(0.4, 2.6) = 1.0;
uniform float direct_occlusion : hint_range(0.0, 0.95) = 0.0;
uniform vec2 card_size = vec2(1.0, 1.6);
uniform float air_lift = 0.0;
uniform float opacity : hint_range(0.0, 0.95) = 0.66;
uniform float wind_time = 0.0;
uniform float wind_gust = 0.35;
uniform float lunge_shear = 0.0;
uniform float boot_pad = 0.0;
uniform int shadow_taps = 12;

varying vec2 v_plate_uv;

void vertex() {
	float h_frac = 1.0 - UV.y;
	float h_m = h_frac * card_size.y;
	float lift_scale = clamp(1.0 - air_lift * 0.18, 0.58, 1.0);
	float wind_sway = sin(wind_time * 3.8 + h_frac * 4.5) * (0.012 + 0.022 * wind_gust) * h_frac;
	float skel_lean = pow(h_frac, 1.28) * lunge_shear * card_size.y * 0.38;
	float u_lat = (UV.x - 0.5) * card_size.x * lift_scale + wind_sway + skel_lean;

	float dir_len = max(0.001, length(shadow_dir));
	vec2 D = shadow_dir / dir_len;
	float s_z = (D.y >= 0.0) ? 1.0 : -1.0;
	vec2 perp_D = vec2(abs(D.y), -s_z * D.x);
	float vol_blend = smoothstep(0.0, 0.34, h_frac);
	vec2 lat_axis = normalize(mix(vec2(1.0, 0.0), perp_D, 0.66 * vol_blend));

	vec2 cast_off = D * (dir_len * (h_m * shadow_len + air_lift * 0.74));
	vec2 pos_xz = lat_axis * u_lat + cast_off;
	VERTEX = vec3(pos_xz.x, 0.0, pos_xz.y);

	vec4 clip_p = PROJECTION_MATRIX * VIEW_MATRIX * MODEL_MATRIX * vec4(VERTEX, 1.0);
	vec2 vp_uv = vec2(clip_p.x * 0.5 + 0.5, 0.5 - clip_p.y * 0.5);
	v_plate_uv = plate_uv_rect.xy + vp_uv * plate_uv_rect.zw;
}

float samp_a(vec2 u_raw) {
	vec2 cu = vec2(clamp(u_raw.x, 0.001, 0.999), clamp(u_raw.y - boot_pad * (1.0 - u_raw.y * 0.0), 0.001, 0.999));
	if (flip_h) {
		cu.x = 1.0 - cu.x;
	}
	return texture(sprite_tex, uv_rect.xy + cu * uv_rect.zw).a;
}

void fragment() {
	// 12-tap Gaussian-weighted Golden-Angle Vogel Disk Contact-Hardening Penumbra
	float h_frac = 1.0 - UV.y;
	float eff_soft = penumbra_softness * (1.0 + direct_occlusion * 0.85);
	float blur_r = 0.0010 + pow(h_frac, 1.12) * 0.022 * eff_soft + air_lift * 0.016 * eff_soft;
	vec2 blur_uv = vec2(blur_r * 1.18, blur_r * 0.92);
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
		vec2 off = vec2(cos(theta), sin(theta)) * (r_i * blur_uv);
		float w = exp(-r_i * r_i * 1.35);
		acc += samp_a(UV + off) * w;
		w_sum += w;
	}
	float occ = acc / max(0.001, w_sum);
	if (occ < 0.025) {
		discard;
	}
	float umbra = smoothstep(0.36, 0.78, occ);
	float penumbra = smoothstep(0.03, 0.68, occ);
	float shape_mask = mix(penumbra * 0.92, umbra, 0.38);
	float dist_fade = mix(1.0, 0.72, pow(h_frac, 1.30));
	float air_fade = clamp(1.0 - air_lift * 0.34, 0.28, 1.0);
	float env_vis = 1.0 - direct_occlusion * 0.72;
	float alpha_out = clamp(shape_mask * clamp(opacity * 1.18, 0.16, 0.88) * dist_fade * air_fade * env_vis, 0.0, 0.88);
	if (alpha_out < 0.006) {
		discard;
	}
	if (has_plate_tex) {
		vec3 plate_c = texture(plate_tex, clamp(v_plate_uv, vec2(0.001), vec2(0.999))).rgb * plate_mood_tint;
		vec3 lin_mul = pow(clamp(shadow_mul_tint, vec3(0.08), vec3(0.92)), vec3(2.2));
		vec3 pen_tint = clamp(lin_mul * vec3(1.12, 1.24, 1.48), vec3(0.04), vec3(0.75));
		vec3 umb_tint = lin_mul * 0.72;
		ALBEDO = plate_c * mix(pen_tint, umb_tint, umbra);
	} else {
		ALBEDO = pow(clamp(shadow_mul_tint, vec3(0.08), vec3(0.92)), vec3(2.2)) * 0.35;
	}
	ALPHA = alpha_out;
}
"""
	_sun_shadow_mesh = PlaneMesh.new()
	_sun_shadow_mesh.size = Vector2(1.0, 1.0)
	_sun_shadow_mesh.subdivide_depth = 16
	_sun_shadow_mesh.subdivide_width = 8

	_sun_shadow_mat = ShaderMaterial.new()
	_sun_shadow_mat.shader = _sun_silhouette_shader
	_sun_shadow_mat.render_priority = -2
	_sun_shadow_mat.set_shader_parameter("shadow_dir", _sun_shadow_vec)
	_sun_shadow_mat.set_shader_parameter("shadow_len", _sun_shadow_len)
	_sun_shadow_mat.set_shader_parameter("penumbra_softness", _sun_shadow_softness)
	_sun_shadow_mat.set_shader_parameter("shadow_mul_tint", Vector3(_sun_shadow_mul_tint.r, _sun_shadow_mul_tint.g, _sun_shadow_mul_tint.b))
	_sun_shadow_mat.set_shader_parameter("opacity", _sun_shadow_opacity)
	_sun_shadow_mat.set_shader_parameter("shadow_taps", global_shadow_taps)

	_sun_shadow_inst = MeshInstance3D.new()
	_sun_shadow_inst.name = "StandeeSunShadow"
	_sun_shadow_inst.mesh = _sun_shadow_mesh
	_sun_shadow_inst.material_override = _sun_shadow_mat
	_sun_shadow_inst.position = Vector3(0.0, 0.015, 0.0)
	_sun_shadow_inst.custom_aabb = AABB(Vector3(-3.2, -0.5, -3.2), Vector3(6.4, 1.5, 6.4))
	_sun_shadow_inst.extra_cull_margin = 2.5
	_sun_shadow_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sun_shadow_inst.visible = _painted_ground_shadow_enabled and not _defeated
	add_child(_sun_shadow_inst)


func _build_contact_shadow() -> void:
	if _contact_shadow_shader == null:
		_contact_shadow_shader = Shader.new()
		_contact_shadow_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform sampler2D sprite_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_disable;
uniform bool has_sprite_tex = false;
uniform vec4 uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool flip_h = false;
uniform vec2 card_size = vec2(0.85, 1.56);
uniform sampler2D plate_tex : source_color, hint_default_white, filter_linear, repeat_disable;
uniform bool has_plate_tex = false;
uniform vec4 plate_uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec3 plate_mood_tint = vec3(1.0, 1.0, 1.0);
uniform vec3 shadow_mul_tint = vec3(0.38, 0.45, 0.56);
uniform vec2 shadow_bias_dir = vec2(0.0, 0.05);
uniform float opacity : hint_range(0.0, 1.0) = 0.76;
uniform float air_lift : hint_range(0.0, 2.0) = 0.0;
uniform float boot_pad = 0.0;

varying vec2 v_plate_uv;

void vertex() {
	vec4 clip_p = PROJECTION_MATRIX * VIEW_MATRIX * MODEL_MATRIX * vec4(VERTEX, 1.0);
	vec2 vp_uv = vec2(clip_p.x * 0.5 + 0.5, 0.5 - clip_p.y * 0.5);
	v_plate_uv = plate_uv_rect.xy + vp_uv * plate_uv_rect.zw;
}

float samp_sole_a(float su_raw, float vy) {
	if (su_raw < 0.01 || su_raw > 0.99) {
		return 0.0;
	}
	float cu = flip_h ? (1.0 - su_raw) : su_raw;
	float adj_y = clamp(vy - boot_pad, 0.01, 0.995);
	return texture(sprite_tex, uv_rect.xy + vec2(cu, adj_y) * uv_rect.zw).a;
}

void fragment() {
	float boot_ground = clamp(1.0 - air_lift * 3.0, 0.0, 1.0);
	float spread = 1.0 + air_lift * 0.34;
	vec2 bias_uv = clamp(shadow_bias_dir * 0.12, vec2(-0.10), vec2(0.10));
	vec2 d_outer = (UV - vec2(0.5, 0.5) - bias_uv) * vec2(1.92 / spread, 2.15 / spread);
	vec2 d_center = (UV - vec2(0.5, 0.5) - bias_uv * 0.45) * vec2(2.35, 2.75);
	float body_ao = smoothstep(1.0, 0.04, dot(d_outer, d_outer)) * 0.42 * clamp(1.0 - air_lift * 0.36, 0.22, 1.0);
	float core_ao = smoothstep(1.0, 0.06, dot(d_center, d_center)) * 0.56;

	float sole_mask = 0.0;
	if (has_sprite_tex) {
		float su = 0.5 + (UV.x - 0.5) * (1.18 / max(0.25, card_size.x));
		float s_occ = samp_sole_a(su, 0.985) * 0.30
			+ samp_sole_a(su, 0.962) * 0.28
			+ samp_sole_a(su, 0.938) * 0.20
			+ samp_sole_a(su, 0.916) * 0.13
			+ samp_sole_a(su, 0.896) * 0.09;
		float s_wide = (samp_sole_a(su - 0.032, 0.96) + samp_sole_a(su + 0.032, 0.96)) * 0.5;
		float z_crease = smoothstep(0.22, 0.0, abs(UV.y - 0.50));
		float z_soft = smoothstep(0.34, 0.0, abs(UV.y - 0.50));
		sole_mask = max(smoothstep(0.16, 0.68, s_occ) * z_crease, smoothstep(0.12, 0.62, s_wide) * z_soft * 0.58);
	} else {
		vec2 d_left = (UV - vec2(0.35, 0.52)) * vec2(5.6, 6.2);
		vec2 d_right = (UV - vec2(0.65, 0.52)) * vec2(5.6, 6.2);
		sole_mask = max(smoothstep(1.0, 0.04, dot(d_left, d_left)), smoothstep(1.0, 0.04, dot(d_right, d_right)));
	}
	float sole_core = clamp(sole_mask * boot_ground, 0.0, 1.0);
	float alpha = clamp(max(body_ao, max(core_ao, sole_mask * 0.96) * boot_ground), 0.0, 1.0) * opacity;
	if (alpha < 0.008) {
		discard;
	}
	if (has_plate_tex) {
		vec3 plate_c = texture(plate_tex, clamp(v_plate_uv, vec2(0.001), vec2(0.999))).rgb * plate_mood_tint;
		vec3 lin_mul = pow(clamp(shadow_mul_tint, vec3(0.08), vec3(0.92)), vec3(2.2));
		ALBEDO = plate_c * mix(lin_mul * 1.15, lin_mul * 0.42, sole_core);
	} else {
		ALBEDO = pow(clamp(shadow_mul_tint, vec3(0.08), vec3(0.92)), vec3(2.2)) * 0.25;
	}
	ALPHA = alpha;
}
"""
	var quad := PlaneMesh.new()
	quad.size = Vector2(1.18, 0.68)
	_shadow_mat = ShaderMaterial.new()
	_shadow_mat.shader = _contact_shadow_shader
	_shadow_mat.render_priority = -1
	_shadow_mat.set_shader_parameter("opacity", 0.68)
	_shadow_mat.set_shader_parameter("shadow_mul_tint", Vector3(_sun_shadow_mul_tint.r, _sun_shadow_mul_tint.g, _sun_shadow_mul_tint.b))

	_shadow_disc = MeshInstance3D.new()
	_shadow_disc.name = "StandeeContactShadow"
	_shadow_disc.mesh = quad
	_shadow_disc.material_override = _shadow_mat
	_shadow_disc.position = Vector3(0.0, 0.020, 0.0)
	_shadow_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_shadow_disc)


func _apply_sprite(tex: Texture2D, region: Rect2, override_body_px := 0.0, normal_map: Texture2D = null) -> void:
	if tex == null or _material == null or _quad_mesh_instance == null:
		return
	_current_tex = tex
	var tw := maxf(1.0, float(tex.get_width()))
	var th := maxf(1.0, float(tex.get_height()))
	var s := authored_atlas_scale(tex)
	var r := region
	var eff_body_px := override_body_px * s if override_body_px > 1.0 else 0.0
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		r = Rect2(0.0, 0.0, tw, th)
	else:
		r = Rect2(r.position * s, r.size * s)
		if r.position.x + r.size.x > tw * 1.02 or r.position.y + r.size.y > th * 1.02:
			var uv_fit := minf(tw / maxf(tw, r.position.x + r.size.x), th / maxf(th, r.position.y + r.size.y))
			r = Rect2(r.position * uv_fit, r.size * uv_fit)
			if eff_body_px > 1.0:
				eff_body_px *= uv_fit
	_current_region = r
	var pscale := (_world_height / eff_body_px) if eff_body_px > 1.0 else _pixel_scale
	var w := r.size.x * pscale
	var h := r.size.y * pscale
	_card_world_size = Vector2(w, h)
	_card_base_y = h * 0.5 + 0.012
	_quad_mesh_instance.position = Vector3(0.0, _card_base_y + _turn_dip_y, 0.0)
	if _edge_feather_inst != null:
		_edge_feather_inst.position = _quad_mesh_instance.position
	var uv_vec := Vector4(r.position.x / tw, r.position.y / th, r.size.x / tw, r.size.y / th)
	_material.set_shader_parameter("mesh_size", _card_world_size)
	_material.set_shader_parameter("sprite_tex", tex)
	_material.set_shader_parameter("uv_rect", uv_vec)
	_material.set_shader_parameter("has_normal_map", normal_map != null)
	if normal_map != null:
		_material.set_shader_parameter("normal_tex", normal_map)
	if _edge_feather_mat != null:
		_edge_feather_mat.set_shader_parameter("mesh_size", _card_world_size)
		_edge_feather_mat.set_shader_parameter("sprite_tex", tex)
		_edge_feather_mat.set_shader_parameter("uv_rect", uv_vec)
		_edge_feather_mat.set_shader_parameter("has_normal_map", normal_map != null)
		if normal_map != null:
			_edge_feather_mat.set_shader_parameter("normal_tex", normal_map)
	if _blade_glint_inst != null:
		_blade_glint_inst.position.y = _quad_mesh_instance.position.y
		_blade_glint_inst.visible = _century_cd_enabled and not _defeated
		_sync_blade_glint_texture(tex, r)
	if _planar_refl_inst != null:
		_planar_refl_inst.visible = _century_cd_enabled and not _defeated
		_sync_planar_reflection_texture(tex, r)
	if _sun_shadow_inst != null:
		_sun_shadow_inst.visible = _painted_ground_shadow_enabled and not _defeated
	_sync_sun_shadow_texture(tex, r)


func _process(delta: float) -> void:
	if not visible:
		return
	_align_to_camera()
	_sync_3d_ground_shadow_and_eaves(delta)
	if _defeated:
		if _quad_mesh_instance != null:
			_quad_mesh_instance.position.x = 0.0
		if _edge_feather_inst != null:
			_edge_feather_inst.position.x = 0.0
		if _blade_glint_inst != null:
			_blade_glint_inst.visible = false
		if _planar_refl_inst != null:
			_planar_refl_inst.visible = false
		if _sun_shadow_inst != null:
			_sun_shadow_inst.visible = false
		return

	# 58Hz Defender Kinetic Hit-Vibration runs EVEN during hitstop!
	var vib_x := 0.0
	if _hit_vib_timer > 0.0:
		_hit_vib_timer = maxf(0.0, _hit_vib_timer - delta)
		_hit_vib_phase += delta
		var decay: float = clampf(_hit_vib_timer / maxf(0.01, _hit_vib_duration), 0.0, 1.0)
		vib_x = sin(_hit_vib_phase * 365.0) * _hit_vib_amp * decay
	if _quad_mesh_instance != null:
		_quad_mesh_instance.position.x = vib_x
	if _edge_feather_inst != null:
		_edge_feather_inst.position.x = vib_x
	if _blade_glint_inst != null:
		_blade_glint_inst.position.x = vib_x
	if _cd_flash_shadow_timer > 0.0:
		_cd_flash_shadow_timer = maxf(0.0, _cd_flash_shadow_timer - delta)
	if _century_cd_enabled and _material != null:
		var dt_i := minf(delta, 0.05)
		_inertia_vel += (-42.0 * _inertia_pos - 9.0 * _inertia_vel) * dt_i
		_inertia_pos = clampf(_inertia_pos + _inertia_vel * dt_i, -1.35, 1.35)
		_material.set_shader_parameter("inertia_whip", _inertia_pos)

	if _hitstop_timer > 0.0:
		_hitstop_timer -= delta
		return

	if _afterimage_remaining > 0:
		_afterimage_timer -= delta
		if _afterimage_timer <= 0.0:
			_afterimage_timer = _afterimage_interval
			_afterimage_remaining -= 1
			if global_position.distance_to(_last_afterimage_pos) >= 0.20:
				_last_afterimage_pos = global_position
				_emit_single_afterimage(_afterimage_color)

	# Advance multi-frame painted sword clip with martial ease-in/snap/ease-out pacing + frame-locked VFX!
	if not _active_clip.is_empty():
		var total_frames := maxi(1, _clip_end_frame - _clip_start_frame)
		var est_prog: float = clampf((_clip_elapsed * _clip_fps) / float(total_frames), 0.0, 1.0)
		# Martial rhythm: brief coil (0..18%), lightning mid-swing acceleration (18..72%), crisp follow-through hold (72..100%)
		var speed_mult := 1.0
		if est_prog < 0.18:
			speed_mult = 0.84
		elif est_prog < 0.72:
			speed_mult = 1.18
		else:
			speed_mult = 0.88
		_clip_elapsed += delta * speed_mult
		var frame_offset := int(floor(_clip_elapsed * _clip_fps))
		var frame_idx := _clip_start_frame + frame_offset

		if not _clip_triggers.is_empty():
			var pending: Array[Dictionary] = []
			for trig: Dictionary in _clip_triggers:
				if frame_idx >= int(trig["frame"]):
					var cb: Callable = trig["cb"]
					if cb.is_valid():
						cb.call()
				else:
					pending.append(trig)
			_clip_triggers = pending

		if frame_idx > _clip_end_frame:
			_active_clip = ""
			_clip_triggers.clear()
			if not _is_attack_pose:
				_apply_current_idle_sprite()
		else:
			var page_idx := frame_idx / 25
			var in_page := frame_idx % 25
			var tex := _load_atlas_page(_active_clip, page_idx)
			if tex != null:
				_apply_sprite(tex, _cell_region_for_frame(in_page))
		return

	_breath_time += delta
	if _has_idle_cycle and not _is_attack_pose and not _is_mid_turn_dorsal and not _camera_orbit_dorsal and _idle_tex != null:
		var cycle_pos := int(floor(_breath_time * 16.0)) % 48
		var pingpong_frame := cycle_pos if cycle_pos < 25 else (48 - cycle_pos)
		_apply_sprite(_idle_tex, _cell_region_for_frame(clampi(pingpong_frame, 0, 24)), 0.0, _idle_normal_tex)

	var breath := sin(_breath_time * 2.45 + _breath_phase)
	var idle_t := _breath_time + _breath_phase
	var idle_w := (0.25 if _is_attack_pose else 1.0) * _base_idle_weight
	var b_lift := (breath * 0.013 * _base_idle_weight) if not _is_attack_pose else 0.0
	if _material != null:
		_material.set_shader_parameter("idle_time", idle_t)
		_material.set_shader_parameter("idle_weight", idle_w)
		_material.set_shader_parameter("breath_lift", b_lift)
	if _edge_feather_mat != null:
		_edge_feather_mat.set_shader_parameter("idle_time", idle_t)
		_edge_feather_mat.set_shader_parameter("idle_weight", idle_w)
		_edge_feather_mat.set_shader_parameter("breath_lift", b_lift)
	if _blade_glint_mat != null:
		_blade_glint_mat.set_shader_parameter("idle_time", idle_t)
		_blade_glint_mat.set_shader_parameter("idle_weight", idle_w)
		_blade_glint_mat.set_shader_parameter("breath_lift", b_lift)
	if _quad_mesh_instance != null:
		_quad_mesh_instance.scale = Vector3(1.0 - breath * 0.005 * _base_idle_weight, 1.0, 1.0)
		_quad_mesh_instance.position.y = _card_base_y + _turn_dip_y
	if _edge_feather_inst != null and _quad_mesh_instance != null:
		_edge_feather_inst.scale = _quad_mesh_instance.scale
		_edge_feather_inst.position.y = _quad_mesh_instance.position.y
	if _blade_glint_inst != null and _quad_mesh_instance != null:
		_blade_glint_inst.scale = _quad_mesh_instance.scale
		_blade_glint_inst.position.y = _quad_mesh_instance.position.y


func play_sword_clip(clip_id: String, start_frame: int, end_frame: int, fps := 34.0, triggers: Array[Dictionary] = []) -> void:
	if not _has_idle_cycle or not CLIP_DIRS.has(clip_id):
		return
	_active_clip = clip_id
	_clip_start_frame = maxi(0, start_frame)
	_clip_end_frame = maxi(_clip_start_frame, end_frame)
	_clip_fps = maxf(10.0, fps)
	_clip_elapsed = 0.0
	_clip_triggers = triggers.duplicate()
	var page_idx := _clip_start_frame / 25
	var tex := _load_atlas_page(clip_id, page_idx)
	if tex != null:
		_apply_sprite(tex, _cell_region_for_frame(_clip_start_frame % 25))


func start_afterimage_trail(count: int, interval: float, color: Color) -> void:
	_afterimage_remaining = clampi(count, 0, 3)
	_afterimage_interval = maxf(0.025, interval)
	_afterimage_timer = 0.0
	_afterimage_color = color
	_last_afterimage_pos = global_position


func _emit_single_afterimage(glow_color: Color) -> void:
	if not is_inside_tree() or _current_tex == null or _quad_mesh_instance == null:
		return
	var world_parent := get_parent()
	if world_parent != null and world_parent.get_parent() != null:
		world_parent = world_parent.get_parent()
	if world_parent == null or not (world_parent is Node3D):
		return

	if _ghost_shader == null:
		_ghost_shader = Shader.new()
		_ghost_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform sampler2D sprite_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool flip_h = false;
uniform vec4 ghost_color : source_color = vec4(0.4, 0.9, 1.0, 0.36);
uniform float dissolve : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	vec2 u = UV;
	if (flip_h) { u.x = 1.0 - u.x; }
	vec4 tex = texture(sprite_tex, uv_rect.xy + u * uv_rect.zw);
	if (tex.a < 0.36) { discard; }
	vec2 eps = vec2(0.015, 0.012);
	float a_min = min(
		min(texture(sprite_tex, uv_rect.xy + clamp(u - vec2(eps.x, 0.0), vec2(0.001), vec2(0.999)) * uv_rect.zw).a,
		    texture(sprite_tex, uv_rect.xy + clamp(u + vec2(eps.x, 0.0), vec2(0.001), vec2(0.999)) * uv_rect.zw).a),
		min(texture(sprite_tex, uv_rect.xy + clamp(u - vec2(0.0, eps.y), vec2(0.001), vec2(0.999)) * uv_rect.zw).a,
		    texture(sprite_tex, uv_rect.xy + clamp(u + vec2(0.0, eps.y), vec2(0.001), vec2(0.999)) * uv_rect.zw).a)
	);
	float edge = clamp(1.0 - a_min * 1.15, 0.0, 1.0);
	float feibai = sin(u.y * 44.0 + u.x * 14.0) * 0.5 + 0.5;
	float keep = smoothstep(dissolve * 0.85, dissolve * 0.85 + 0.25, feibai * 0.55 + edge * 0.45);
	if (keep < 0.05) { discard; }
	vec3 ink_core = mix(vec3(0.08, 0.12, 0.18), ghost_color.rgb, 0.55);
	ALBEDO = mix(ink_core, ghost_color.rgb * 1.25, edge * 0.75 + 0.25);
	ALPHA = tex.a * ghost_color.a * keep * (edge * 0.75 + 0.25);
}
"""
	var ghost_mesh := QuadMesh.new()
	ghost_mesh.size = _card_world_size
	var mat := ShaderMaterial.new()
	mat.shader = _ghost_shader
	var tw := maxf(1.0, float(_current_tex.get_width()))
	var th := maxf(1.0, float(_current_tex.get_height()))
	var r := _current_region
	mat.set_shader_parameter("sprite_tex", _current_tex)
	mat.set_shader_parameter("uv_rect", Vector4(r.position.x / tw, r.position.y / th, r.size.x / tw, r.size.y / th))
	mat.set_shader_parameter("flip_h", (_display_facing_sign * _natural_facing) < 0.0)
	mat.set_shader_parameter("ghost_color", Color(glow_color.r, glow_color.g, glow_color.b, 0.36))
	mat.set_shader_parameter("dissolve", 0.0)

	var ghost := MeshInstance3D.new()
	ghost.mesh = ghost_mesh
	ghost.material_override = mat
	ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(world_parent as Node3D).add_child(ghost)
	ghost.global_transform = _quad_mesh_instance.global_transform
	ghost.global_position -= _card_root.global_basis.z * 0.04
	var start_gpos := ghost.global_position
	var drift_vec := -_card_root.global_basis.x * _facing_sign * 0.06

	var fade := ghost.create_tween()
	fade.tween_method(func(u: float) -> void:
		if is_instance_valid(mat):
			mat.set_shader_parameter("dissolve", u)
			mat.set_shader_parameter("ghost_color", Color(glow_color.r, glow_color.g, glow_color.b, lerpf(0.36, 0.0, u)))
		if is_instance_valid(ghost):
			ghost.global_position = start_gpos + drift_vec * u
	, 0.0, 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fade.tween_callback(ghost.queue_free)


func _align_to_camera() -> void:
	if _camera == null or _card_root == null or not is_inside_tree():
		return
	var cam_z := _camera.global_basis.z
	var flat_fwd := Vector3(cam_z.x, 0.0, cam_z.z)
	if flat_fwd.length_squared() < 0.0001:
		return
	flat_fwd = flat_fwd.normalized()
	var right := Vector3.UP.cross(flat_fwd).normalized()
	# Dynamic HD-2D Diorama Pitch Alignment (-5 deg at eye-level up to -21 deg at bird's-eye):
	# Faces any elevated or low camera pitch naturally without foreshortening while boots stay planted!
	var cam_elev := asin(clampf(cam_z.y, 0.15, 0.96))
	var tilt_rad := clampf(-cam_elev * 0.44, deg_to_rad(-24.0), deg_to_rad(-6.0))
	var upright_basis := Basis(right, Vector3.UP, flat_fwd)
	_card_root.global_basis = upright_basis.rotated(right, tilt_rad)
	if _shadow_disc != null:
		_shadow_disc.global_basis = upright_basis
	if _sun_shadow_inst != null:
		_sun_shadow_inst.global_basis = upright_basis
	if _planar_refl_inst != null:
		_planar_refl_inst.global_basis = upright_basis

	# 360-Degree Camera-Orbit World Facing, Sculpted Relief Roll & Over-the-Shoulder Dorsal View!
	if not _defeated and (_turn_tween == null or not _turn_tween.is_valid()):
		var proj_right := _tactical_facing.dot(right)
		if absf(proj_right) > 0.14:
			var orbit_sign := 1.0 if proj_right >= 0.0 else -1.0
			if absf(orbit_sign - _facing_sign) > 0.1:
				_facing_sign = orbit_sign
				_display_facing_sign = orbit_sign
				_sync_flip()

		var cam_look_dir := -flat_fwd
		var proj_away := _tactical_facing.dot(cam_look_dir)
		# Baseline isometric courtyard angle has |proj_away| ~ 0.33; orbiting beyond that rolls 3D relief & normals!
		var excess_away := maxf(0.0, absf(proj_away) - 0.33) * signf(proj_away)
		var target_bias := clampf(-excess_away * 0.62 * _display_facing_sign, -0.48, 0.48)
		if absf(target_bias - _orbit_turn_bias) > 0.004:
			_orbit_turn_bias = target_bias
			_set_turn_angle(_orbit_turn_bias)

		# Hysteresis over-the-shoulder dorsal view when camera looks from behind the fighter's back!
		if not _is_mid_turn_dorsal:
			if not _camera_orbit_dorsal and proj_away > 0.46 and _active_clip.is_empty():
				_camera_orbit_dorsal = true
				_apply_dorsal_turn_pose(false)
			elif _camera_orbit_dorsal and proj_away < 0.32:
				_camera_orbit_dorsal = false
				if _active_clip.is_empty():
					_set_attack_pose(_is_attack_pose, _active_pose_key)


func _sync_3d_ground_shadow_and_eaves(delta: float) -> void:
	if not is_inside_tree():
		return
	var gp := global_position
	var pivot_y := _tilt_pivot.position.y if _tilt_pivot != null else 0.0
	var air_y := maxf(0.0, gp.y + pivot_y)

	var inv_scale_y := 1.0 / maxf(0.1, global_basis.y.length())
	if _shadow_disc != null:
		_shadow_disc.position.y = (0.020 - gp.y) * inv_scale_y
	if _sun_shadow_inst != null:
		_sun_shadow_inst.position.y = (0.015 - gp.y) * inv_scale_y
	if _planar_refl_inst != null:
		_planar_refl_inst.position.y = (0.013 - gp.y) * inv_scale_y
	if _planar_refl_mat != null:
		_planar_refl_mat.set_shader_parameter("air_lift", air_y)
		_planar_refl_mat.set_shader_parameter("wind_time", _breath_time)
	if _sun_shadow_mat != null:
		_sun_shadow_mat.set_shader_parameter("air_lift", air_y)
		var cloud_occ := clampf((1.0 - _cloud_shade) / 0.24, 0.0, 0.62)
		var eff_occ := clampf(maxf(_direct_light_occlusion, cloud_occ) + _direct_light_occlusion * cloud_occ * 0.25, 0.0, 0.90)
		var flash_su := clampf(_cd_flash_shadow_timer / 0.32, 0.0, 1.0)
		var attack_shift := Vector2(0.06 * _facing_sign, 0.02) if _is_attack_pose else Vector2.ZERO
		var eff_dir := _sun_shadow_vec + _local_light_shadow_offset + Vector2(-0.16 * _facing_sign, 0.06) * flash_su + attack_shift
		if eff_dir.length_squared() < 0.01:
			eff_dir = Vector2(0.30, 0.30)
		_sun_shadow_mat.set_shader_parameter("shadow_dir", eff_dir)
		_sun_shadow_mat.set_shader_parameter("direct_occlusion", eff_occ)
		_sun_shadow_mat.set_shader_parameter("opacity", clampf(_sun_shadow_opacity, 0.14, 0.86))
		_sun_shadow_mat.set_shader_parameter("shadow_taps", global_shadow_taps)
	if _shadow_mat != null:
		_shadow_mat.set_shader_parameter("air_lift", air_y)
		_shadow_mat.set_shader_parameter("opacity", clampf(0.68 * (1.0 - air_y * 0.42), 0.18, 0.68))
		_shadow_mat.set_shader_parameter("shadow_bias_dir", (_sun_shadow_vec + _local_light_shadow_offset).limit_length(0.85))

	# Architectural bounce & spell rim decay (real tree/eaves shadows now cast directly by DirectionalLight3D!)
	if _material != null:
		_material.set_shader_parameter("air_lift", air_y)
		if _rim_decay_timer > 0.0:
			_rim_decay_timer = maxf(0.0, _rim_decay_timer - delta)
			var frac := _rim_decay_timer / 0.35
			var blended := _weather_rim_color.lerp(_rim_peak_color, clampf(frac, 0.0, 1.0))
			_material.set_shader_parameter("rim_color", blended)


func _cam_horizontal_right() -> Vector3:
	if _camera != null and is_inside_tree():
		var r := Vector3(_camera.global_basis.x.x, 0.0, _camera.global_basis.x.z)
		if r.length_squared() > 0.0001:
			return r.normalized()
	return Vector3.RIGHT


func set_facing_instant(sign_val: float) -> void:
	if _turn_tween != null and _turn_tween.is_valid():
		_turn_tween.kill()
	_facing_sign = 1.0 if sign_val >= 0.0 else -1.0
	_display_facing_sign = _facing_sign
	_tactical_facing = _cam_horizontal_right() * _facing_sign
	_is_mid_turn_dorsal = false
	_camera_orbit_dorsal = false
	_orbit_turn_bias = 0.0
	_set_turn_angle(0.0)
	_turn_dip_y = 0.0
	_hide_orbit_arcs()
	_sync_flip()


func _refresh_tactical_dorsal_state() -> void:
	if _camera == null or not is_inside_tree():
		return
	var cam_z := _camera.global_basis.z
	var flat_fwd := Vector3(cam_z.x, 0.0, cam_z.z)
	if flat_fwd.length_squared() < 0.0001:
		return
	var cam_look_dir := -flat_fwd.normalized()
	var proj_away := _tactical_facing.dot(cam_look_dir)
	if not _camera_orbit_dorsal and proj_away > 0.38:
		_camera_orbit_dorsal = true
	elif _camera_orbit_dorsal and proj_away < 0.24:
		_camera_orbit_dorsal = false


func set_facing_world_instant(world_dir: Vector3) -> void:
	if _turn_tween != null and _turn_tween.is_valid():
		_turn_tween.kill()
	var flat := Vector3(world_dir.x, 0.0, world_dir.z)
	if flat.length_squared() > 0.0001:
		_tactical_facing = flat.normalized()
	var proj := _tactical_facing.dot(_cam_horizontal_right())
	_facing_sign = 1.0 if proj >= 0.0 else -1.0
	_display_facing_sign = _facing_sign
	_is_mid_turn_dorsal = false
	_orbit_turn_bias = 0.0
	_set_turn_angle(0.0)
	_turn_dip_y = 0.0
	_hide_orbit_arcs()
	_sync_flip()
	_align_to_camera()
	_refresh_tactical_dorsal_state()
	if not _is_attack_pose and _active_clip.is_empty() and (_locomotion_tween == null or not _locomotion_tween.is_running()):
		_apply_current_idle_sprite()


func set_facing_world(world_dir: Vector3) -> void:
	if _camera == null or world_dir.length_squared() < 0.0001:
		return
	var flat := Vector3(world_dir.x, 0.0, world_dir.z)
	if flat.length_squared() > 0.0001:
		_tactical_facing = flat.normalized()
	var prev_dorsal := _camera_orbit_dorsal
	_refresh_tactical_dorsal_state()
	var cam_right := _camera.global_basis.x
	var proj := world_dir.x * cam_right.x + world_dir.z * cam_right.z
	var switched_lr := false
	if absf(proj) > 0.05:
		var new_sign: float = 1.0 if proj >= 0.0 else -1.0
		if absf(new_sign - _facing_sign) > 0.1:
			var prev_sign: float = _facing_sign
			_facing_sign = new_sign
			switched_lr = true
			if is_inside_tree() and visible and not _defeated:
				_start_volumetric_turn(prev_sign, new_sign, 0.17)
			else:
				_display_facing_sign = new_sign
				_sync_flip()
		else:
			_sync_flip()
	if not switched_lr and _camera_orbit_dorsal != prev_dorsal:
		if not _is_attack_pose and _active_clip.is_empty() and (_locomotion_tween == null or not _locomotion_tween.is_running()):
			_apply_current_idle_sprite()


func set_facing_sign_direct(sign_val: float) -> void:
	var new_sign: float = 1.0 if sign_val >= 0.0 else -1.0
	_tactical_facing = _cam_horizontal_right() * new_sign
	if absf(new_sign - _facing_sign) > 0.1:
		var prev_sign: float = _facing_sign
		_facing_sign = new_sign
		if is_inside_tree() and visible and not _defeated:
			_start_volumetric_turn(prev_sign, new_sign, 0.17)
		else:
			_display_facing_sign = new_sign
			_sync_flip()
	else:
		_sync_flip()


## Interactive on-the-spot 180° martial volumetric turn (used when clicking the selected fighter!)
func play_turn_around_demo() -> void:
	if _defeated or not is_inside_tree():
		return
	var prev_sign: float = _facing_sign
	var next_sign: float = -_facing_sign
	_facing_sign = next_sign
	_tactical_facing = -_tactical_facing if _tactical_facing.length_squared() > 0.01 else (_cam_horizontal_right() * next_sign)
	if _vfx != null:
		_vfx.spawn_boot_dust(global_position, next_sign, Color("#dcd2be"), 0.78)
	pulse_rim_light(_style_qi_color(Color("#9ef5d8")), 0.48, 0.26)
	_start_volumetric_turn(prev_sign, next_sign, 0.24)


func _set_turn_angle(rad: float) -> void:
	_turn_angle_val = rad
	if _material != null:
		_material.set_shader_parameter("turn_angle", rad)
	if _edge_feather_mat != null:
		_edge_feather_mat.set_shader_parameter("turn_angle", rad)
	if _blade_glint_mat != null:
		_blade_glint_mat.set_shader_parameter("turn_angle", rad)
	if _sun_shadow_mat != null:
		var shadow_w: float = _card_world_size.x * lerpf(1.0, 0.86, absf(sin(rad)))
		_sun_shadow_mat.set_shader_parameter("card_size", Vector2(shadow_w, _card_world_size.y))
	if _shadow_mat != null:
		var shadow_w2: float = _card_world_size.x * lerpf(1.0, 0.86, absf(sin(rad)))
		_shadow_mat.set_shader_parameter("card_size", Vector2(shadow_w2, _card_world_size.y))


func _hide_orbit_arcs() -> void:
	if _front_weapon_arc != null:
		_front_weapon_arc.visible = false
	if _rear_cloak_arc != null:
		_rear_cloak_arc.visible = false
	if _front_arc_mat != null:
		_front_arc_mat.set_shader_parameter("arc_alpha", 0.0)
	if _rear_arc_mat != null:
		_rear_arc_mat.set_shader_parameter("arc_alpha", 0.0)


func _update_orbit_arcs(progress: float, to_sign: float, intensity := 1.0) -> void:
	if _front_weapon_arc == null or _rear_cloak_arc == null:
		return
	var p := clampf(progress, 0.0, 1.0)
	if p <= 0.01 or p >= 0.99:
		_hide_orbit_arcs()
		return

	_front_weapon_arc.visible = true
	_rear_cloak_arc.visible = true
	var turn_right := to_sign > 0.0
	# Front weapon sweeps +Z in front of torso; Rear cloak whips -Z behind torso in opposite X direction!
	var theta_f: float = lerpf(PI, 0.0, p) if turn_right else lerpf(0.0, PI, p)
	var fx: float = cos(theta_f) * 0.34
	var fz: float = sin(theta_f) * 0.17 + 0.05
	var fy: float = _world_height * 0.48 + sin(p * PI) * 0.04
	_front_weapon_arc.position = Vector3(fx, fy, fz)
	_front_weapon_arc.rotation = Vector3(0.0, -cos(theta_f) * 0.48, sin(p * PI) * 0.22 * to_sign)
	_front_arc_mat.set_shader_parameter("flip_dir", not turn_right)
	_front_arc_mat.set_shader_parameter("arc_alpha", sin(p * PI) * 0.86 * intensity)

	# Rear cloak/sash streamer trails with 40ms inertia behind the body (-Z)!
	var p_lag: float = clampf((p - 0.09) / 0.91, 0.0, 1.0)
	var theta_r: float = lerpf(PI, 0.0, p_lag) if turn_right else lerpf(0.0, PI, p_lag)
	var rx: float = -cos(theta_r) * 0.29
	var rz: float = -sin(theta_r) * 0.15 - 0.04
	var ry: float = _world_height * 0.52 - sin(p_lag * PI) * 0.03
	_rear_cloak_arc.position = Vector3(rx, ry, rz)
	_rear_cloak_arc.rotation = Vector3(0.0, cos(theta_r) * 0.42, -sin(p_lag * PI) * 0.18 * to_sign)
	_rear_arc_mat.set_shader_parameter("flip_dir", turn_right)
	_rear_arc_mat.set_shader_parameter("arc_alpha", sin(p_lag * PI) * 0.76 * intensity)


func is_dorsal_view_active() -> bool:
	return _camera_orbit_dorsal or _is_mid_turn_dorsal


func _apply_current_idle_sprite() -> void:
	if _camera_orbit_dorsal:
		if _dorsal_idle_tex != null:
			_apply_sprite(_dorsal_idle_tex, Rect2(), 0.0, _dorsal_idle_normal_tex)
			return
		if _attack_poses.has("turn_back"):
			var p: Dictionary = _attack_poses["turn_back"]
			var p_tex := p.get("tex", null) as Texture2D
			if p_tex != null:
				_apply_sprite(p_tex, p.get("region", Rect2()), float(p.get("body_px", 0.0)), p.get("normal_tex", null) as Texture2D)
				return
	_apply_sprite(_idle_tex, _idle_region, 0.0, _idle_normal_tex)


func _apply_dorsal_turn_pose(pivot_second_half: bool) -> void:
	if not _is_attack_pose and _dorsal_idle_tex != null:
		_apply_sprite(_dorsal_idle_tex, Rect2(), 0.0, _dorsal_idle_normal_tex)
		return
	if _has_idle_cycle:
		# If Jiang Yanqiu isn't already mid-sword-clip, show his painted center-axis rotational pivot frames (action-xieying 69..70)!
		if _active_clip.is_empty():
			var p_frame := 70 if pivot_second_half else 69
			var tex := _load_atlas_page("xieying", p_frame / 25)
			if tex != null:
				_apply_sprite(tex, _cell_region_for_frame(p_frame % 25))
		return
	if _attack_poses.has("turn_back"):
		var p: Dictionary = _attack_poses["turn_back"]
		_apply_sprite(p.get("tex") as Texture2D, p.get("region", Rect2()), float(p.get("body_px", 0.0)), p.get("normal_tex", null) as Texture2D)


func _restore_post_turn_pose() -> void:
	_is_mid_turn_dorsal = false
	if not _active_clip.is_empty():
		return
	_set_attack_pose(_is_attack_pose, _active_pose_key)


## 3-Phase Volumetric Cylindrical Turn (ZERO flat scale.x->0 paper squishing!):
##   Phase 1 (0..30%): sink into hips + rotate cylindrical normals & +Z/-Z weapon/cloak arcs
##   Phase 2 (30..72%): true painterly dorsal `turn_back` mid-pose + seamless center flip
##   Phase 3 (72..100%): unwind cylindrical normals & rear sash follow-through into new facing
func _start_volumetric_turn(from_sign: float, to_sign: float, duration := 0.17) -> void:
	if _turn_tween != null and _turn_tween.is_valid():
		_turn_tween.kill()
	_display_facing_sign = from_sign
	_sync_flip()
	if _century_cd_enabled:
		_inertia_vel = clampf(_inertia_vel + 5.5 * to_sign, -12.0, 12.0)

	_turn_tween = create_tween()
	_turn_tween.tween_method(func(p: float) -> void:
		# Martial knee-dip at center of pivot (沉胯拧腰)
		_turn_dip_y = -sin(p * PI) * 0.042
		if _quad_mesh_instance != null:
			_quad_mesh_instance.position.y = _card_base_y + _turn_dip_y
		if _edge_feather_inst != null:
			_edge_feather_inst.position.y = _card_base_y + _turn_dip_y

		# Smooth 3D cylindrical normal & breadth rotation (breadth >= 0.85 always!)
		var cyl_ang: float = 0.0
		if p < 0.5:
			cyl_ang = lerpf(0.0, 1.24 * to_sign, p / 0.5)
		else:
			cyl_ang = lerpf(-1.24 * to_sign, 0.0, (p - 0.5) / 0.5)
		_set_turn_angle(cyl_ang)

		# 2.5D Front-Weapon (+Z) & Rear-Cloak (-Z) counter-directional parallax orbit!
		_update_orbit_arcs(p, to_sign, 1.0)

		# Dorsal back-view mid-pose window (30%..72%)
		if p >= 0.30 and p < 0.72:
			var second_half := p >= 0.50
			if second_half and _display_facing_sign != to_sign:
				_display_facing_sign = to_sign
				_sync_flip()
			if not _is_mid_turn_dorsal or second_half:
				_is_mid_turn_dorsal = true
				_apply_dorsal_turn_pose(second_half)
		elif p >= 0.72:
			if _display_facing_sign != to_sign:
				_display_facing_sign = to_sign
				_sync_flip()
			if _is_mid_turn_dorsal:
				_restore_post_turn_pose()
	, 0.0, 1.0, maxf(0.09, duration)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_turn_tween.tween_callback(func() -> void:
		_display_facing_sign = _facing_sign
		_turn_dip_y = 0.0
		_set_turn_angle(0.0)
		_hide_orbit_arcs()
		_sync_flip()
		if _is_mid_turn_dorsal:
			_restore_post_turn_pose()
	)


func _sync_flip() -> void:
	if _material == null:
		return
	var should_flip := (_display_facing_sign * _natural_facing) < 0.0
	_material.set_shader_parameter("flip_h", should_flip)
	_material.set_shader_parameter("rim_dir_x", -_display_facing_sign)
	if _edge_feather_mat != null:
		_edge_feather_mat.set_shader_parameter("flip_h", should_flip)
	if _blade_glint_mat != null:
		_blade_glint_mat.set_shader_parameter("flip_h", should_flip)
	if _planar_refl_mat != null:
		_planar_refl_mat.set_shader_parameter("flip_h", should_flip)
	if _sun_shadow_mat != null:
		_sun_shadow_mat.set_shader_parameter("flip_h", should_flip)
	if _shadow_mat != null:
		_shadow_mat.set_shader_parameter("flip_h", should_flip)


func reset_pose() -> void:
	_defeated = false
	_active_clip = ""
	_clip_triggers.clear()
	_afterimage_remaining = 0
	_hitstop_timer = 0.0
	_hit_vib_timer = 0.0
	if _turn_tween != null and _turn_tween.is_valid():
		_turn_tween.kill()
	_display_facing_sign = _facing_sign
	_is_mid_turn_dorsal = false
	_turn_dip_y = 0.0
	_set_turn_angle(0.0)
	_set_body_lunge_shear(0.0)
	_hide_orbit_arcs()
	_sync_flip()
	_set_attack_pose(false)
	if _quad_mesh_instance != null:
		_quad_mesh_instance.position = Vector3(0.0, _card_base_y, 0.0)
	if _edge_feather_inst != null:
		_edge_feather_inst.position = Vector3(0.0, _card_base_y, 0.0)
		_edge_feather_inst.scale = Vector3.ONE
	if _tilt_pivot != null:
		_tilt_pivot.position = Vector3.ZERO
		_tilt_pivot.rotation = Vector3.ZERO
		_tilt_pivot.scale = Vector3.ONE
	if _material != null:
		_material.set_shader_parameter("tint", _base_tint)
		_material.set_shader_parameter("flash_amount", 0.0)
		_material.set_shader_parameter("breath_lift", 0.0)
	if _edge_feather_mat != null:
		_edge_feather_mat.set_shader_parameter("tint", _base_tint)
		_edge_feather_mat.set_shader_parameter("breath_lift", 0.0)
	if _shadow_disc != null:
		_shadow_disc.scale = Vector3.ONE
	if _shadow_mat != null:
		_shadow_mat.set_shader_parameter("opacity", 0.56)


func set_pose_explicit(pose_key: String) -> void:
	_active_pose_key = pose_key
	if _has_idle_cycle:
		match pose_key:
			"windup":
				play_sword_clip("chuanyun", 18, 40, 28.0)
			"finisher":
				play_sword_clip("tiaoyue", 72, 96, 26.0)
			"strike_a":
				play_sword_clip("songfeng", 42, 62, 30.0)
			"strike_b":
				play_sword_clip("xieying", 64, 88, 30.0)
			"guard_brace":
				play_sword_clip("songfeng", 30, 48, 32.0)
			"hit_recoil":
				play_sword_clip("chuanyun", 12, 26, 28.0)
			"turn_back":
				_apply_dorsal_turn_pose(false)
		return
	_set_attack_pose(true, pose_key)


func _set_attack_pose(active: bool, pose_key := "strike_a") -> void:
	_is_attack_pose = active
	if active:
		_active_pose_key = pose_key
	if not _active_clip.is_empty():
		return
	if _is_mid_turn_dorsal and pose_key != "turn_back":
		# Remember desired combat pose so as soon as the dorsal mid-turn finishes (~40ms), it lands directly in this pose!
		return
	if active:
		var resolved_key := pose_key
		if not _attack_poses.has(resolved_key):
			if pose_key == "primary" and _attack_poses.has("strike_a"):
				resolved_key = "strike_a"
			elif pose_key == "secondary" and _attack_poses.has("strike_b"):
				resolved_key = "strike_b"
			elif _attack_poses.has("strike_a"):
				resolved_key = "strike_a"
		if _attack_poses.has(resolved_key):
			var p: Dictionary = _attack_poses[resolved_key]
			_apply_sprite(p.get("tex") as Texture2D, p.get("region", Rect2()), float(p.get("body_px", 0.0)), p.get("normal_tex", null) as Texture2D)
			return
		elif _attack_tex != null:
			_apply_sprite(_attack_tex, _attack_region)
			return
	_apply_current_idle_sprite()


func _style_qi_color(fallback: Color) -> Color:
	match _weapon_style:
		"staff":
			return Color("#ffa638")
		"blade":
			return Color("#ff2b52")
		"frost":
			return Color("#62ecff")
		"lotus":
			return Color("#58d8c2")
		"crimson_flame":
			return Color("#e8422e")
		"mask_opera":
			return Color("#d83b2d")
		"heavy_iron":
			return Color("#c99c4a")
	return fallback


func _style_flash_color(fallback: Color) -> Color:
	match _weapon_style:
		"staff":
			return Color("#ffe29a")
		"blade":
			return Color("#ff9eb0")
		"frost":
			return Color("#ccfaff")
		"lotus":
			return Color("#f6a8c0")
		"crimson_flame":
			return Color("#f4be42")
		"mask_opera":
			return Color("#ff8a75")
		"heavy_iron":
			return Color("#f0ce82")
	return fallback


func _style_accent_color(fallback: Color) -> Color:
	match _weapon_style:
		"lotus":
			return Color("#f6a8c0")
		"crimson_flame":
			return Color("#f4be42")
		"mask_opera":
			return Color("#52283a")
		"heavy_iron":
			return Color("#3a332b")
	return fallback


func play_locomotion_burst(duration: float, is_run := true) -> void:
	if _tilt_pivot == null or _defeated:
		return
	_refresh_tactical_dorsal_state()
	var use_dorsal := _camera_orbit_dorsal and _dorsal_locomotion_tex != null
	var step_sheet := _dorsal_locomotion_tex if use_dorsal else _locomotion_tex
	var step_norm := _dorsal_locomotion_normal_tex if use_dorsal else _locomotion_normal_tex
	if step_sheet == null:
		return
	_is_attack_pose = false
	_active_clip = ""
	var row_idx := 1 if is_run else 0
	var fcount := maxi(1, _locomotion_run_frames if is_run else _locomotion_walk_frames)
	var cw := _locomotion_cell_size.x
	var ch := _locomotion_cell_size.y
	if _locomotion_tween != null and _locomotion_tween.is_valid():
		_locomotion_tween.kill()
	_locomotion_tween = create_tween()
	_locomotion_tween.tween_method(func(u: float) -> void:
		if _is_attack_pose or _defeated or step_sheet == null:
			return
		var fi := clampi(int(floor(u * float(fcount))), 0, fcount - 1)
		_apply_sprite(step_sheet, Rect2(float(fi) * cw, float(row_idx) * ch, cw, ch), _locomotion_body_px, step_norm)
	, 0.0, 1.0, maxf(0.08, duration))
	_locomotion_tween.tween_callback(func() -> void:
		if not _is_attack_pose and not _defeated:
			_apply_current_idle_sprite()
	)


func play_step(duration: float, pace: Tween, _lead: float, force_run := false) -> void:
	if _tilt_pivot == null:
		return
	_refresh_tactical_dorsal_state()
	if _vfx != null and is_inside_tree():
		_vfx.spawn_boot_dust(global_position, _facing_sign, Color("#dcd2be"), 0.88)
	var is_fast_dash := force_run or duration <= 0.21
	if is_fast_dash:
		start_afterimage_trail(2, 0.038, _style_qi_color(Color("#8be9f5")))
	var use_dorsal := _camera_orbit_dorsal and _dorsal_locomotion_tex != null
	var step_sheet := _dorsal_locomotion_tex if use_dorsal else _locomotion_tex
	var step_norm := _dorsal_locomotion_normal_tex if use_dorsal else _locomotion_normal_tex
	var has_loco := (step_sheet != null and not _is_attack_pose)
	if has_loco:
		var is_run := force_run or duration <= 0.21
		var row_idx := 1 if is_run else 0
		var fcount := maxi(1, _locomotion_run_frames if is_run else _locomotion_walk_frames)
		var cw := _locomotion_cell_size.x
		var ch := _locomotion_cell_size.y
		if _locomotion_tween != null and _locomotion_tween.is_valid():
			_locomotion_tween.kill()
		_locomotion_tween = create_tween()
		_locomotion_tween.tween_method(func(u: float) -> void:
			if _is_attack_pose or _defeated or step_sheet == null:
				return
			var fi := clampi(int(floor(u * float(fcount))), 0, fcount - 1)
			_apply_sprite(step_sheet, Rect2(float(fi) * cw, float(row_idx) * ch, cw, ch), _locomotion_body_px, step_norm)
		, 0.0, 1.0, maxf(0.08, duration))
		_locomotion_tween.tween_callback(func() -> void:
			if not _is_attack_pose and not _defeated:
				_apply_current_idle_sprite()
		)
	var lean := (-0.06 if has_loco else -0.09) * _facing_sign
	var lift := 0.06 if has_loco else 0.16
	var half := maxf(0.06, duration * 0.48)
	pace.tween_property(_tilt_pivot, "position:y", lift, half).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	pace.tween_property(_tilt_pivot, "rotation:z", lean, half).set_trans(Tween.TRANS_SINE)
	pace.tween_property(_tilt_pivot, "scale", Vector3(0.95, 1.06, 1.0), half).set_trans(Tween.TRANS_SINE)
	if _shadow_disc != null:
		pace.tween_property(_shadow_disc, "scale", Vector3(0.76, 1.0, 0.76), half).set_trans(Tween.TRANS_SINE)
	pace.chain().set_parallel(true)
	pace.tween_property(_tilt_pivot, "position:y", 0.0, duration - half).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	pace.tween_property(_tilt_pivot, "rotation:z", 0.0, duration - half).set_trans(Tween.TRANS_SINE)
	pace.tween_property(_tilt_pivot, "scale", Vector3(1.05, 0.94, 1.0), (duration - half) * 0.65)
	if _shadow_disc != null:
		pace.tween_property(_shadow_disc, "scale", Vector3.ONE, duration - half)
	pace.chain().tween_callback(func() -> void:
		if _vfx != null and is_inside_tree():
			_vfx.spawn_boot_dust(global_position, -_facing_sign, Color("#dcd2be"), 0.72)
	)
	pace.tween_property(_tilt_pivot, "scale", Vector3.ONE, 0.08).set_trans(Tween.TRANS_SINE)
	if _century_cd_enabled:
		pace.tween_callback(func() -> void:
			_inertia_vel = clampf(_inertia_vel + 3.8 * _facing_sign, -12.0, 12.0)
		)


func play_windup(duration: float, tween: Tween) -> void:
	if _tilt_pivot == null:
		return
	if _has_idle_cycle:
		play_sword_clip("songfeng", 14, 42, 32.0)
	elif not _attack_poses.is_empty():
		_set_attack_pose(true, "windup")
	var coil_shear := -0.18 * _facing_sign
	var t1 := maxf(0.04, duration * 0.65)
	tween.set_parallel(true)
	tween.tween_method(_set_body_lunge_shear, 0.0, coil_shear, t1).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_tilt_pivot, "rotation:z", 0.05 * _facing_sign, t1).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_tilt_pivot, "scale", Vector3(1.05, 0.93, 1.0), t1).set_trans(Tween.TRANS_SINE)
	tween.chain().set_parallel(true)
	tween.tween_method(_set_body_lunge_shear, coil_shear, 0.0, maxf(0.03, duration - t1))
	tween.tween_property(_tilt_pivot, "rotation:z", 0.0, maxf(0.03, duration - t1))
	tween.tween_property(_tilt_pivot, "scale", Vector3.ONE, maxf(0.03, duration - t1))


func play_spin_turn(flips: int, duration: float, tween: Tween) -> void:
	## Full 360° Volumetric Cylindrical Whirlwind Spin (ZERO scale.x -> 0.35 paper-card flattening!):
	## Cycles front stance -> dorsal `turn_back` -> opposite stance -> dorsal `turn_back` -> front finisher
	## with continuous cylindrical 3D normal roll and orbiting +Z weapon / -Z sash arcs!
	if _turn_tween != null and _turn_tween.is_valid():
		_turn_tween.kill()
	var total_t := maxf(0.18, duration)
	var half_turns := maxi(2, flips)
	var base_sign := _facing_sign
	tween.tween_method(func(u: float) -> void:
		var seg_f := u * float(half_turns)
		var seg_idx := mini(half_turns - 1, int(floor(seg_f)))
		var local_p := seg_f - float(seg_idx)
		var cur_target_sign: float = -base_sign if (seg_idx % 2 == 0) else base_sign
		var prev_s: float = base_sign if (seg_idx % 2 == 0) else -base_sign

		# Cylindrical 3D normal sweep + slight martial crouch (breadth stays >= 0.85!)
		var cyl_ang: float = lerpf(0.0, 1.32 * cur_target_sign, local_p * 2.0) if local_p < 0.5 else lerpf(-1.32 * cur_target_sign, 0.0, (local_p - 0.5) * 2.0)
		_set_turn_angle(cyl_ang)
		_turn_dip_y = -sin(local_p * PI) * 0.038
		_update_orbit_arcs(local_p, cur_target_sign, 1.15)

		if local_p >= 0.28 and local_p < 0.72:
			_display_facing_sign = cur_target_sign if local_p >= 0.5 else prev_s
			_sync_flip()
			_is_mid_turn_dorsal = true
			if not _has_idle_cycle:
				_apply_dorsal_turn_pose(local_p >= 0.5)
		else:
			_display_facing_sign = cur_target_sign if local_p >= 0.72 else prev_s
			_sync_flip()
			_is_mid_turn_dorsal = false
			if not _has_idle_cycle:
				var p_key := "strike_b" if (seg_idx % 2 == 0) else "strike_a"
				_set_attack_pose(true, p_key)
	, 0.0, 1.0, total_t)
	tween.tween_callback(func() -> void:
		_facing_sign = base_sign
		_display_facing_sign = base_sign
		_is_mid_turn_dorsal = false
		_turn_dip_y = 0.0
		_set_turn_angle(0.0)
		_hide_orbit_arcs()
		_sync_flip()
		if _tilt_pivot != null:
			_tilt_pivot.scale = Vector3.ONE
		if not _has_idle_cycle:
			_set_attack_pose(true, "strike_b")
	)


func _jiang_clip_with_2d_vfx(effect: String, qi_col: Color) -> void:
	var anchor := card_anchor()
	match effect:
		"guard_strike", "strike", "heal":
			play_sword_clip("songfeng", 28, 102, 42.0, [
				{"frame": 45, "cb": func() -> void:
					if _vfx != null: _vfx.spawn_weapon_slash(anchor, Vector3(0.32 * _facing_sign, 0.88, 0.0), _facing_sign, qi_col, 18.0, 0.95)},
				{"frame": 76, "cb": func() -> void:
					if _vfx != null: _vfx.spawn_weapon_slash(anchor, Vector3(0.38 * _facing_sign, 0.82, 0.0), _facing_sign, qi_col.lightened(0.18), -8.0, 0.88)},
			])
		"pierce", "lunge":
			play_sword_clip("chuanyun", 28, 100, 44.0, [
				{"frame": 45, "cb": func() -> void:
					if _vfx != null: _vfx.spawn_weapon_slash(anchor, Vector3(0.42 * _facing_sign, 0.86, 0.0), _facing_sign, qi_col, 0.0, 0.90)},
			])
		"push":
			play_sword_clip("huilan", 28, 100, 42.0, [
				{"frame": 45, "cb": func() -> void:
					if _vfx != null: _vfx.spawn_weapon_slash(anchor, Vector3(0.36 * _facing_sign, 0.84, 0.0), _facing_sign, qi_col, -12.0, 1.05)},
				{"frame": 70, "cb": func() -> void:
					if _vfx != null: _vfx.spawn_weapon_slash(anchor, Vector3(0.40 * _facing_sign, 0.88, 0.0), _facing_sign, qi_col.lightened(0.2), 14.0, 0.95)},
			])
		"uppercut", "interrupt":
			play_sword_clip("tiaoyue", 28, 102, 42.0, [
				{"frame": 45, "cb": func() -> void:
					if _vfx != null: _vfx.spawn_weapon_slash(anchor, Vector3(0.30 * _facing_sign, 0.55, 0.0), _facing_sign, qi_col, -24.0, 0.85)},
				{"frame": 68, "cb": func() -> void:
					if _vfx != null: _vfx.spawn_rising_dragon(anchor, Vector3(0.35 * _facing_sign, 0.92, 0.0), _facing_sign, qi_col, 1.0)},
			])
		"sweep":
			play_sword_clip("xieying", 30, 102, 44.0, [
				{"frame": 45, "cb": func() -> void:
					if _vfx != null: _vfx.spawn_whirl_sweep(anchor, _facing_sign, qi_col, 0.98)},
				{"frame": 66, "cb": func() -> void:
					if _vfx != null: _vfx.spawn_weapon_slash(anchor, Vector3(0.35 * _facing_sign, 0.85, 0.0), _facing_sign, qi_col.lightened(0.2), -18.0, 0.95)},
			])
		"flurry":
			play_sword_clip("xieying", 32, 104, 46.0, [
				{"frame": 45, "cb": func() -> void:
					if _vfx != null: _vfx.spawn_weapon_slash(anchor, Vector3(0.34 * _facing_sign, 0.88, 0.0), _facing_sign, qi_col, 26.0, 0.96)},
				{"frame": 66, "cb": func() -> void:
					if _vfx != null: _vfx.spawn_weapon_slash(anchor, Vector3(0.36 * _facing_sign, 0.86, 0.0), _facing_sign, Color("#ffffff"), -28.0, 0.98)},
				{"frame": 81, "cb": func() -> void:
					if _vfx != null: _vfx.spawn_weapon_slash(anchor, Vector3(0.40 * _facing_sign, 0.88, 0.0), _facing_sign, qi_col.lightened(0.25), 6.0, 1.02)},
			])
		"thunder_fall", "myriad_swords", "dual_taiji":
			play_sword_clip("tiaoyue", 32, 104, 38.0, [
				{"frame": 68, "cb": func() -> void:
					if _vfx != null: _vfx.spawn_weapon_slash(anchor, Vector3(0.36 * _facing_sign, 0.92, 0.0), _facing_sign, qi_col, 14.0, 1.0)},
			])


## Standard strike choreography used in 2v2 Live Hex Combat (and simple strikes)
func play_strike(target_dir: Vector3, contact_time: float, tween: Tween, effect := "strike", emit_coupled_vfx := true) -> void:
	set_facing_world(target_dir)
	if _tilt_pivot == null:
		return

	var qi_col := _style_qi_color(Color("#8ceec4"))
	if effect == "uppercut" or effect == "interrupt":
		qi_col = _style_qi_color(Color("#ffe282"))
	elif effect == "pierce":
		qi_col = _style_qi_color(Color("#7de8ff"))
	elif effect == "sweep":
		qi_col = _style_qi_color(Color("#d89eff"))
	elif effect == "lunge":
		qi_col = _style_qi_color(Color("#ffd470"))

	if _vfx != null and is_inside_tree() and emit_coupled_vfx:
		_vfx.spawn_boot_dust(global_position, _facing_sign, Color("#dcd2be"), 0.92)
		_spawn_cd_sword_point_light(qi_col)
	if _century_cd_enabled:
		_inertia_vel = clampf(_inertia_vel - 6.2 * _facing_sign, -12.0, 12.0)

	if _has_idle_cycle:
		if emit_coupled_vfx:
			_jiang_clip_with_2d_vfx(effect, qi_col)
		else:
			play_sword_clip("xieying" if effect in ["flurry", "sweep"] else ("tiaoyue" if effect in ["uppercut", "thunder_fall"] else "chuanyun"), 30, 100, 42.0)

	var fwd_lean := -0.17 * _facing_sign
	var lunge_x := 0.28 * _facing_sign
	var lift_y := 0.09
	var flash := _style_flash_color(Color("#fff5d2"))
	var peak_scale := Vector3(1.09, 0.95, 1.0)
	var pose_1 := "windup"
	var pose_2 := "strike_a"
	var pose_3 := "strike_b"

	match effect:
		"pierce":
			lunge_x = 0.38 * _facing_sign
			fwd_lean = -0.20 * _facing_sign
			lift_y = 0.05
			peak_scale = Vector3(1.13, 0.92, 1.0)
			pose_3 = "strike_a"
			start_afterimage_trail(3, 0.04, qi_col)
		"uppercut", "interrupt":
			lunge_x = 0.26 * _facing_sign
			fwd_lean = (-0.18 if _weapon_style == "staff" else 0.12) * _facing_sign
			lift_y = 0.56 if _weapon_style == "staff" else 0.48
			peak_scale = Vector3(0.95, 1.12, 1.0)
			if _weapon_style == "staff":
				pose_1 = "finisher"
				pose_2 = "finisher"
				pose_3 = "strike_a"
			else:
				pose_1 = "windup"
				pose_2 = "strike_a"
				pose_3 = "strike_b"
			start_afterimage_trail(4, 0.038, qi_col)
		"lunge":
			lunge_x = 0.52 * _facing_sign
			fwd_lean = -0.24 * _facing_sign
			lift_y = 0.14
			peak_scale = Vector3(1.15, 0.91, 1.0)
			pose_2 = "strike_a"
			pose_3 = "finisher"
			start_afterimage_trail(5, 0.032, qi_col)
		"sweep":
			lunge_x = 0.30 * _facing_sign
			fwd_lean = -0.15 * _facing_sign
			lift_y = 0.06
			peak_scale = Vector3(1.14, 0.92, 1.0)
			pose_2 = "strike_a"
			pose_3 = "strike_b"
			start_afterimage_trail(3, 0.04, qi_col)
		"push":
			lunge_x = 0.36 * _facing_sign
			fwd_lean = -0.19 * _facing_sign
			lift_y = 0.06
			peak_scale = Vector3(1.13, 0.92, 1.0)
			pose_2 = "strike_a"
			pose_3 = "strike_b"
			start_afterimage_trail(3, 0.04, qi_col)
		"heal":
			lunge_x = 0.18 * _facing_sign
			fwd_lean = -0.08 * _facing_sign
			lift_y = 0.20
			pose_2 = "strike_b"
			pose_3 = "finisher"
		"windup_strike_a":
			lunge_x = 0.36 * _facing_sign
			fwd_lean = -0.18 * _facing_sign
			lift_y = 0.07
			pose_1 = "windup"
			pose_2 = "strike_a"
			pose_3 = "strike_a"
			start_afterimage_trail(3, 0.036, qi_col)
		"strike_a_fast":
			lunge_x = 0.42 * _facing_sign
			fwd_lean = -0.22 * _facing_sign
			lift_y = 0.08
			peak_scale = Vector3(1.13, 0.93, 1.0)
			pose_1 = "strike_a"
			pose_2 = "strike_a"
			pose_3 = "strike_a"
			start_afterimage_trail(4, 0.032, qi_col)
		"windup_strike_b":
			lunge_x = 0.38 * _facing_sign
			fwd_lean = -0.20 * _facing_sign
			lift_y = 0.12
			peak_scale = Vector3(1.14, 0.92, 1.0)
			pose_1 = "windup"
			pose_2 = "strike_b"
			pose_3 = "strike_b"
			start_afterimage_trail(4, 0.035, qi_col)
		"strike_b_rise":
			lunge_x = 0.30 * _facing_sign
			fwd_lean = 0.10 * _facing_sign
			lift_y = 0.46
			peak_scale = Vector3(0.96, 1.12, 1.0)
			pose_1 = "windup"
			pose_2 = "strike_b"
			pose_3 = "strike_b"
			start_afterimage_trail(4, 0.036, qi_col)
		"flurry":
			start_afterimage_trail(5, 0.035, qi_col)
			_play_flurry_strike(contact_time, tween, qi_col, emit_coupled_vfx)
			return
		"thunder_fall", "myriad_swords", "frost_blossom", "dual_taiji", "finisher_aoe":
			_play_ultimate_leap(effect, contact_time, tween, emit_coupled_vfx)
			return

	_set_attack_pose(true, pose_1)
	tween.set_parallel(true)
	if not _has_idle_cycle and not _attack_poses.is_empty():
		tween.tween_callback(_set_attack_pose.bind(true, pose_2)).set_delay(maxf(0.03, contact_time * 0.28))
		tween.tween_callback(func() -> void:
			_set_attack_pose(true, pose_3)
			if _vfx != null and emit_coupled_vfx:
				var anc := card_anchor()
				var sub_col := _style_accent_color(qi_col)
				if effect in ["uppercut", "interrupt", "strike_b_rise"] and _weapon_style != "staff":
					_vfx.spawn_rising_dragon(anc, Vector3(0.34 * _facing_sign, 0.88, 0.0), _facing_sign, qi_col, 0.95)
				elif effect == "sweep":
					_vfx.spawn_whirl_sweep(anc, _facing_sign, qi_col, 0.95)
				else:
					_vfx.spawn_weapon_slash(anc, Vector3(0.36 * _facing_sign, 0.82, 0.0), _facing_sign, qi_col, 14.0 if _weapon_style != "blade" else -10.0, 0.96)
				if _weapon_style in ["lotus", "crimson_flame", "mask_opera", "heavy_iron"] and is_inside_tree():
					_vfx.spawn_clash_sparks(global_position + Vector3(0.45 * _facing_sign, 0.82, 0.0), sub_col, 0.92, Vector3(_facing_sign, 0.35, 0.0))
		).set_delay(maxf(0.07, contact_time * 0.62))

	tween.tween_property(_tilt_pivot, "position:x", lunge_x, contact_time).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "position:y", lift_y, contact_time * 0.65).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_tilt_pivot, "rotation:z", fwd_lean * 0.45, contact_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_method(_set_body_lunge_shear, -0.10 * _facing_sign, 0.24 * _facing_sign, contact_time).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "scale", peak_scale, contact_time).set_trans(Tween.TRANS_QUAD)
	if _material != null:
		_material.set_shader_parameter("flash_color", flash)
		tween.tween_method(_set_flash, 0.40, 0.0, contact_time + 0.14)
	tween.chain().set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:x", 0.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "position:y", 0.0, 0.20).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_tilt_pivot, "rotation:z", 0.0, 0.24).set_trans(Tween.TRANS_SINE)
	tween.tween_method(_set_body_lunge_shear, 0.24 * _facing_sign, 0.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "scale", Vector3.ONE, 0.24).set_trans(Tween.TRANS_SINE)
	tween.chain().tween_callback(_set_attack_pose.bind(false))


func _play_ultimate_leap(effect: String, contact_time: float, tween: Tween, emit_coupled_vfx := true) -> void:
	_set_attack_pose(true, "finisher")
	var aura := Color("#ffe27a")
	var apex_y := 0.62
	match effect:
		"thunder_fall":
			aura = Color("#c89cff")
			apex_y = 0.68
		"myriad_swords":
			aura = Color("#ffe580")
			apex_y = 0.64
		"frost_blossom":
			aura = Color("#8ef4ff")
			apex_y = 0.56
		"dual_taiji":
			aura = Color("#7effd4")
			apex_y = 0.66
		"finisher_aoe":
			aura = _style_qi_color(Color("#ffe27a"))
			apex_y = 0.64
	start_afterimage_trail(5, 0.045, aura)
	if _material != null:
		_material.set_shader_parameter("flash_color", aura)
	var rise := maxf(0.16, contact_time * 0.95)
	tween.set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:y", apex_y, rise).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "position:x", 0.16 * _facing_sign, rise).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "rotation:z", 0.06 * _facing_sign, rise)
	if _shadow_disc != null:
		tween.tween_property(_shadow_disc, "scale", Vector3(0.55, 1.0, 0.55), rise)
	if _material != null:
		tween.tween_method(_set_flash, 0.52, 0.12, rise)
	# Command thrust at apex: keep `finisher` pose for AoE finishers; `strike_a` for sword volleys
	tween.chain().tween_callback(func() -> void:
		if not _has_idle_cycle:
			_set_attack_pose(true, "finisher" if effect == "finisher_aoe" else "strike_a")
		if _vfx != null and emit_coupled_vfx:
			_vfx.spawn_weapon_slash(card_anchor(), Vector3(0.38 * _facing_sign, 0.85, 0.0), _facing_sign, aura, 8.0, 1.05)
			if _weapon_style in ["lotus", "crimson_flame", "mask_opera", "heavy_iron"] and is_inside_tree():
				var sub_col := _style_accent_color(aura)
				_vfx.spawn_qi_shockwave_ring(global_position, sub_col, 2.2, 0.42)
				_vfx.spawn_clash_sparks(global_position + Vector3(0.25 * _facing_sign, 0.90, 0.0), sub_col, 1.15, Vector3(_facing_sign, 0.4, 0.0))
	)
	tween.tween_property(_tilt_pivot, "position:x", 0.34 * _facing_sign, 0.12).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_tilt_pivot, "rotation:z", -0.15 * _facing_sign, 0.12)
	tween.tween_interval(0.16)
	tween.chain().set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:y", 0.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(_tilt_pivot, "position:x", 0.0, 0.24).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_tilt_pivot, "rotation:z", 0.0, 0.24)
	tween.tween_property(_tilt_pivot, "scale", Vector3.ONE, 0.24)
	if _shadow_disc != null:
		tween.tween_property(_shadow_disc, "scale", Vector3.ONE, 0.24)
	if _material != null:
		tween.tween_method(_set_flash, 0.28, 0.0, 0.24)
	tween.chain().tween_callback(_set_attack_pose.bind(false))


func _play_flurry_strike(contact_time: float, tween: Tween, qi_col: Color, emit_coupled_vfx := true) -> void:
	_set_attack_pose(true, "strike_a")
	if _vfx != null and emit_coupled_vfx and not _has_idle_cycle:
		_vfx.spawn_weapon_slash(card_anchor(), Vector3(0.36 * _facing_sign, 0.82, 0.0), _facing_sign, qi_col, 24.0, 0.96)
	var half := maxf(0.08, contact_time * 0.55)
	if _material != null:
		_material.set_shader_parameter("flash_color", _style_flash_color(Color("#c6f3ff")))
	tween.set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:x", 0.26 * _facing_sign, half).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "position:y", 0.10, half)
	tween.tween_property(_tilt_pivot, "rotation:z", -0.20 * _facing_sign, half)
	tween.tween_property(_tilt_pivot, "scale", Vector3(1.11, 0.94, 1.0), half)
	if _material != null:
		tween.tween_method(_set_flash, 0.44, 0.12, half)
	tween.chain().tween_callback(func() -> void:
		_set_attack_pose(true, "strike_b")
		if _vfx != null and emit_coupled_vfx and not _has_idle_cycle:
			_vfx.spawn_weapon_slash(card_anchor(), Vector3(0.38 * _facing_sign, 0.88, 0.0), _facing_sign, qi_col.lightened(0.22), -28.0, 1.0)
	)
	tween.chain().set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:x", 0.40 * _facing_sign, half).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "position:y", 0.24, half)
	tween.tween_property(_tilt_pivot, "rotation:z", 0.12 * _facing_sign, half)
	tween.tween_property(_tilt_pivot, "scale", Vector3(0.95, 1.10, 1.0), half)
	if _material != null:
		tween.tween_method(_set_flash, 0.48, 0.0, half + 0.08)
	tween.chain().set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:x", 0.0, 0.22).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_tilt_pivot, "position:y", 0.0, 0.18).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_tilt_pivot, "rotation:z", 0.0, 0.22).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_tilt_pivot, "scale", Vector3.ONE, 0.22).set_trans(Tween.TRANS_SINE)
	tween.chain().tween_callback(_set_attack_pose.bind(false))


func play_guard(tween: Tween) -> void:
	if _tilt_pivot == null:
		return
	if _material != null:
		_material.set_shader_parameter("flash_color", Color("#a8f0d0"))
		tween.set_parallel(true)
		tween.tween_method(_set_flash, 0.45, 0.0, 0.24)
	tween.tween_property(_tilt_pivot, "scale", Vector3(1.06, 0.93, 1.0), 0.10).set_trans(Tween.TRANS_SINE)
	tween.chain().tween_property(_tilt_pivot, "scale", Vector3.ONE, 0.16).set_trans(Tween.TRANS_SINE)


func play_heal_aura(tween: Tween) -> void:
	if _tilt_pivot == null:
		return
	if _material != null:
		_material.set_shader_parameter("flash_color", Color("#9af0c4"))
		tween.set_parallel(true)
		tween.tween_method(_set_flash, 0.52, 0.0, 0.36)
	tween.tween_property(_tilt_pivot, "position:y", 0.14, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "scale", Vector3(0.97, 1.07, 1.0), 0.15).set_trans(Tween.TRANS_SINE)
	tween.chain().set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:y", 0.0, 0.21).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_tilt_pivot, "scale", Vector3.ONE, 0.21).set_trans(Tween.TRANS_SINE)


func play_airborne_hit(impact_dir: Vector3, launch_height: float, tween: Tween) -> void:
	if _tilt_pivot == null:
		return
	var knock_sign := -_facing_sign
	if _camera != null and impact_dir.length_squared() > 0.001:
		var cam_right := _camera.global_basis.x
		var proj := impact_dir.x * cam_right.x + impact_dir.z * cam_right.z
		if absf(proj) > 0.05:
			knock_sign = 1.0 if proj >= 0.0 else -1.0
	set_pose_explicit("hit_recoil")
	trigger_hit_vibration(0.085, 0.062)
	pulse_rim_light(Color("#ffd6a6"), 0.88, 0.34)
	if _material != null:
		_material.set_shader_parameter("flash_color", Color("#fff0dc"))
		tween.set_parallel(true)
		tween.tween_method(_set_flash, 0.85, 0.0, 0.22)
	tween.set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:y", launch_height, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "position:x", knock_sign * 0.25, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "rotation:z", -knock_sign * 0.34, 0.17)
	tween.tween_method(_set_body_lunge_shear, 0.0, knock_sign * 0.22, 0.17)
	if _shadow_disc != null:
		tween.tween_property(_shadow_disc, "scale", Vector3(0.44, 1.0, 0.44), 0.17)
	# Apex hang-time
	tween.chain().tween_interval(0.065)
	# Heavy slam onto courtyard stone!
	tween.chain().set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:y", 0.0, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(_tilt_pivot, "position:x", knock_sign * 0.12, 0.17).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_tilt_pivot, "rotation:z", -knock_sign * 0.16, 0.17)
	if _shadow_disc != null:
		tween.tween_property(_shadow_disc, "scale", Vector3(1.12, 1.0, 1.12), 0.17)
	tween.chain().tween_callback(func() -> void:
		trigger_hit_vibration(0.045, 0.035)
		if _vfx != null and is_inside_tree():
			_vfx.spawn_boot_dust(global_position, -knock_sign, Color("#d8ceba"), 1.02)
	)
	# Secondary ground-bounce (`砸地弹起落尘`) -> settle cleanly to idle!
	tween.tween_property(_tilt_pivot, "scale", Vector3(1.13, 0.87, 1.0), 0.045)
	tween.chain().set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:y", 0.14, 0.075).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "scale", Vector3(0.97, 1.04, 1.0), 0.075)
	tween.chain().set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:y", 0.0, 0.095).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(_tilt_pivot, "position:x", 0.0, 0.12).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_tilt_pivot, "rotation:z", 0.0, 0.12)
	tween.tween_method(_set_body_lunge_shear, knock_sign * 0.22, 0.0, 0.12)
	tween.tween_property(_tilt_pivot, "scale", Vector3.ONE, 0.10)
	if _shadow_disc != null:
		tween.tween_property(_shadow_disc, "scale", Vector3.ONE, 0.10)
	tween.chain().tween_callback(_set_attack_pose.bind(false))


func play_hit(impact_dir: Vector3, remaining: int, tween: Tween) -> void:
	if _tilt_pivot == null:
		return
	var knock_sign := -_facing_sign
	if _camera != null and impact_dir.length_squared() > 0.001:
		var cam_right := _camera.global_basis.x
		var proj := impact_dir.x * cam_right.x + impact_dir.z * cam_right.z
		if absf(proj) > 0.05:
			knock_sign = 1.0 if proj >= 0.0 else -1.0
	set_pose_explicit("hit_recoil")
	trigger_hit_vibration(0.075, 0.055)
	pulse_rim_light(Color("#ffc8a8"), 0.78, 0.26)
	if remaining > 0 and _vfx != null and is_inside_tree():
		_vfx.spawn_boot_dust(global_position, knock_sign, Color("#dcd2be"), 0.84)
	if _material != null:
		_material.set_shader_parameter("flash_color", Color("#fff0dc") if remaining > 0 else Color("#e68068"))
		tween.set_parallel(true)
		tween.tween_method(_set_flash, 0.80, 0.0, 0.18)
	if remaining <= 0:
		_defeated = true
		tween.tween_property(_tilt_pivot, "rotation:z", -knock_sign * 0.78, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(_tilt_pivot, "position:y", -0.10, 0.22).set_trans(Tween.TRANS_QUAD)
		if _material != null:
			tween.tween_method(_set_tint_alpha, 1.0, 0.35, 0.22)
		return
	tween.tween_property(_tilt_pivot, "position:x", knock_sign * 0.20, 0.065).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "rotation:z", -knock_sign * 0.12, 0.065).set_trans(Tween.TRANS_QUAD)
	tween.tween_method(_set_body_lunge_shear, 0.0, knock_sign * 0.26, 0.065).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "scale", Vector3(0.90, 1.09, 1.0), 0.065)
	tween.chain().tween_interval(0.05)
	tween.chain().set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:x", 0.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "rotation:z", 0.0, 0.18).set_trans(Tween.TRANS_SINE)
	tween.tween_method(_set_body_lunge_shear, knock_sign * 0.26, 0.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_SINE)
	tween.chain().tween_callback(_set_attack_pose.bind(false))


## Martial Weapon Parry / Deflect Reaction (横兵架招 · 金铁火花 · 微滑卸力)!
func play_parry_block(incoming_dir: Vector3, tween: Tween) -> void:
	if _tilt_pivot == null:
		return
	# Face into the incoming blade to brace weapon across chest in true `guard_brace` stance!
	if incoming_dir.length_squared() > 0.001:
		set_facing_world(-incoming_dir)
	set_pose_explicit("guard_brace")

	trigger_hit_vibration(0.058, 0.036)
	pulse_rim_light(Color("#fff2b2"), 0.88, 0.28)
	if _vfx != null and is_inside_tree():
		_vfx.spawn_boot_dust(global_position, _facing_sign, Color("#dcd2be"), 0.88)

	var slide_back := -_facing_sign * 0.15
	if _material != null:
		_material.set_shader_parameter("flash_color", Color("#fff6cc"))
		tween.set_parallel(true)
		tween.tween_method(_set_flash, 0.62, 0.0, 0.20)
	tween.set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:x", slide_back, 0.07).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_method(_set_body_lunge_shear, 0.0, -_facing_sign * 0.18, 0.07).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "scale", Vector3(1.07, 0.93, 1.0), 0.07)
	tween.chain().tween_interval(0.06)
	tween.chain().set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:x", 0.0, 0.17).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_method(_set_body_lunge_shear, -_facing_sign * 0.18, 0.0, 0.17).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "scale", Vector3.ONE, 0.17).set_trans(Tween.TRANS_SINE)
	tween.chain().tween_callback(_set_attack_pose.bind(false))


## Heavy Backstab / Guard-Break Stagger Reaction (背袭破防 · 深重震颤硬直)!
func play_backstab_hit(impact_dir: Vector3, remaining: int, tween: Tween) -> void:
	if _tilt_pivot == null:
		return
	set_pose_explicit("hit_recoil")
	trigger_hit_vibration(0.095, 0.068)
	pulse_rim_light(Color("#ff5252"), 0.94, 0.38)
	var knock_sign := _facing_sign
	if _camera != null and impact_dir.length_squared() > 0.001:
		var cam_right := _camera.global_basis.x
		var proj := impact_dir.x * cam_right.x + impact_dir.z * cam_right.z
		if absf(proj) > 0.05:
			knock_sign = 1.0 if proj >= 0.0 else -1.0
	if _material != null:
		_material.set_shader_parameter("flash_color", Color("#ffd4b8"))
		tween.set_parallel(true)
		tween.tween_method(_set_flash, 0.90, 0.0, 0.24)
	if remaining <= 0:
		play_hit(impact_dir, 0, tween)
		return
	tween.set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:x", knock_sign * 0.28, 0.08).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "position:y", 0.09, 0.08).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(_tilt_pivot, "rotation:z", -knock_sign * 0.16, 0.08).set_trans(Tween.TRANS_QUAD)
	tween.tween_method(_set_body_lunge_shear, 0.0, knock_sign * 0.32, 0.08).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "scale", Vector3(0.87, 1.13, 1.0), 0.08)
	tween.chain().tween_interval(0.07)
	tween.chain().set_parallel(true)
	tween.tween_property(_tilt_pivot, "position:x", 0.0, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "position:y", 0.0, 0.18).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_tilt_pivot, "rotation:z", 0.0, 0.20).set_trans(Tween.TRANS_SINE)
	tween.tween_method(_set_body_lunge_shear, knock_sign * 0.32, 0.0, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tilt_pivot, "scale", Vector3.ONE, 0.20).set_trans(Tween.TRANS_SINE)
	tween.chain().tween_callback(_set_attack_pose.bind(false))


func _set_flash(value: float) -> void:
	if _material != null:
		_material.set_shader_parameter("flash_amount", value)


func _set_tint_alpha(alpha: float) -> void:
	var dim := lerpf(0.45, 1.0, clampf(alpha, 0.0, 1.0))
	var col := Color(_base_tint.r * dim, _base_tint.g * dim, _base_tint.b * dim, 1.0)
	if _material != null:
		_material.set_shader_parameter("tint", col)
	if _edge_feather_mat != null:
		_edge_feather_mat.set_shader_parameter("tint", col)
