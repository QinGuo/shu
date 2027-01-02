extends Node3D
class_name Hd2dWuxiaVfx

## Action-Coupled HD-2D Martial Arts VFX Director:
## Prioritizes 8-frame hand-crafted Song-ink 2D motion strips (slashes, lances, rising arcs,
## whirlwinds, ground shock-plumes, cross-rends, footwork dust, and clash sparks) tightly
## synchronized to character stances, weapon trajectories, and footwork — avoiding cluttered
## 3D neon geometry that obscures character performance.

const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")

static var _vfx_strips_tex: Texture2D = null


static func _get_vfx_strips_tex() -> Texture2D:
	if _vfx_strips_tex != null:
		return _vfx_strips_tex
	var p := "res://assets/art/" + "chapter1_cast/" + "hd2d_martial_vfx_strips.webp"
	if ResourceLoader.exists(p):
		_vfx_strips_tex = load(p) as Texture2D
	return _vfx_strips_tex

const STRIP_ROWS := {
	"slash_arc": 0,
	"pierce_lance": 1,
	"rising_dragon": 2,
	"whirl_tornado": 3,
	"heavy_crush": 4,
	"cross_rend": 5,
	"boot_dust": 6,
	"clash_sparks": 7,
}

var _world: Node3D
var _camera: Camera3D
var _stage_host: Control = null
var _sun: DirectionalLight3D
var _env: Environment
var _base_sun_energy := 0.86
var _base_ambient_energy := 0.49
var _base_ambient_color := Color("#dce7e3")

var _overlay_2d: Control
var _cutin_panel: PanelContainer
var _cutin_badge: Label
var _cutin_title: Label
var _cutin_sub: Label
var _cutin_tween: Tween
var _domain_tween: Tween
var _shake_tween: Tween
var _cam_rest_pos := Vector3.ZERO
var _cam_rest_size := 6.0
var _has_cam_rest := false
var _active_fx: Array = []
var _active_point_lights: Array[OmniLight3D] = []
var _ballistic_sparks: Array[Dictionary] = []
var _recent_ribbon_slash_count: int = 0
var _stage_footstep_tint: Color = Color("#dcd3c0")
var _stage_footstep_kind: String = "stone"

static var _ink_vfx_shader: Shader
static var _sword_token_shader: Shader
static var _slash_ribbon_3d_shader: Shader
static var _impact_flash_shader: Shader
static var _spark_streak_shader: Shader
static var _stone_chip_mat: StandardMaterial3D
static var _slash_arc_unit_mesh: ArrayMesh
static var _spark_quad_mesh: QuadMesh
static var _stone_chip_mesh: BoxMesh
static var _array_shader: Shader
static var _snowflake_shader: Shader
static var _earth_crack_shader: Shader
static var _glow_shader: Shader
static var _beam_shader: Shader
static var _shockwave_ring_shader: Shader
static var _xuan_ink_bloom_shader: Shader
static var _fleck_quad: QuadMesh


func setup(world: Node3D, camera: Camera3D, ui_parent: Control) -> void:
	_world = world
	_camera = camera
	_stage_host = ui_parent
	for child in _world.get_children():
		if child is DirectionalLight3D and _sun == null:
			_sun = child as DirectionalLight3D
			_base_sun_energy = _sun.light_energy
		elif child is WorldEnvironment and _env == null:
			_env = (child as WorldEnvironment).environment
			if _env != null:
				_base_ambient_energy = _env.ambient_light_energy
				_base_ambient_color = _env.ambient_light_color
	_ensure_shaders()
	_build_cutin_overlay(ui_parent)


static func _ensure_shaders() -> void:
	if _ink_vfx_shader == null:
		_ink_vfx_shader = Shader.new()
		_ink_vfx_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform sampler2D strip_tex : source_color, filter_linear, repeat_disable;
uniform vec4 uv_rect = vec4(0.0, 0.0, 0.125, 0.125);
uniform bool flip_h = false;
uniform vec4 qi_color : source_color = vec4(0.38, 0.92, 0.82, 1.0);
uniform float opacity : hint_range(0.0, 1.5) = 1.0;

void fragment() {
	vec2 u = UV;
	if (flip_h) { u.x = 1.0 - u.x; }
	vec4 tex = texture(strip_tex, uv_rect.xy + u * uv_rect.zw);
	if (tex.a < 0.015) { discard; }
	float lum = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	vec3 ink_col = vec3(0.04, 0.06, 0.08);
	vec3 mid_col = mix(ink_col, qi_color.rgb * 1.18, smoothstep(0.12, 0.56, lum));
	vec3 col = mix(mid_col, vec3(1.0, 0.99, 0.96), smoothstep(0.76, 0.95, lum));
	ALBEDO = col;
	ALPHA = clamp(tex.a * opacity, 0.0, 0.98);
}
"""
	if _slash_ribbon_3d_shader == null:
		_slash_ribbon_3d_shader = Shader.new()
		_slash_ribbon_3d_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 qi_color : source_color = vec4(0.45, 0.94, 0.86, 1.0);
uniform float head_prog : hint_range(0.0, 1.4) = 0.0;
uniform float sweep_ratio : hint_range(0.2, 1.0) = 0.65;
uniform float opacity : hint_range(0.0, 1.5) = 1.0;
uniform bool flip_dir = false;

void fragment() {
	float u = flip_dir ? (1.0 - UV.x) : UV.x;
	// Active window trails behind `head_prog`
	float dist_behind = head_prog - u;
	float len = sweep_ratio;
	if (dist_behind < 0.0 || dist_behind > len) { discard; }
	float along = 1.0 - clamp(dist_behind / max(0.05, len), 0.0, 1.0);
	// Asymmetric calligraphy taper: wispy dry-brush tail (along=0) -> full belly -> sharp leading tip (along=1)
	float width_env = pow(sin(clamp(along, 0.0, 1.0) * 3.14159265 * 0.86), 0.72);
	float v = UV.y; // 0.0 = outer centrifugal edge, 1.0 = inner hub edge
	if (v > width_env) { discard; }
	float radial = 1.0 - clamp(v / max(0.04, width_env), 0.0, 1.0);
	// Feibai (飞白) dry-brush split-hair longitudinal filaments + Xuan-paper ink-bleed aura!
	float bristle = 0.72 + 0.28 * sin(v * 38.0 + u * 11.0) * sin(v * 19.0 - u * 6.0);
	float ink_splatter = sin(u * 42.0 + v * 29.0) * cos(u * 23.0 - v * 47.0);
	float tail_split = mix(step(0.38, bristle + ink_splatter * 0.14), 1.0, smoothstep(0.0, 0.42, along));
	float outer_ink = smoothstep(0.76, 0.98, radial) * (1.0 - smoothstep(0.80, 0.99, along));
	float inner_bleed = (1.0 - smoothstep(0.0, 0.26, radial)) * (0.45 + 0.55 * ink_splatter);
	float hot_edge = smoothstep(0.56, 0.94, radial) * smoothstep(0.32, 0.95, along);
	vec3 col = mix(qi_color.rgb * 1.22, vec3(0.03, 0.05, 0.08), clamp(outer_ink * 0.88 + inner_bleed * 0.36, 0.0, 0.92));
	col = mix(col, vec3(1.0, 0.99, 0.95), hot_edge * 0.95);
	float alpha = pow(along, 0.78) * smoothstep(0.0, 0.20, radial) * bristle * (0.48 + 0.52 * tail_split) * opacity;
	if (alpha < 0.02) { discard; }
	ALBEDO = col;
	ALPHA = clamp(alpha, 0.0, 0.96);
}
"""
	if _impact_flash_shader == null:
		_impact_flash_shader = Shader.new()
		_impact_flash_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 flash_col : source_color = vec4(1.0, 0.92, 0.68, 1.0);
uniform float energy : hint_range(0.0, 2.5) = 1.4;

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float r = length(p);
	if (r > 1.0) { discard; }
	// Razor-sharp anisotropic 4-point wuxia impact cross-star (`破甲寒星闪`) + hot core!
	float ray_h = exp(-abs(p.y) * 26.0) * pow(max(0.0, 1.0 - abs(p.x)), 1.4);
	float ray_v = exp(-abs(p.x) * 30.0) * pow(max(0.0, 1.0 - abs(p.y) * 1.25), 1.6);
	vec2 pd = vec2(p.x + p.y, p.x - p.y) * 0.7071;
	float ray_d = (exp(-abs(pd.y) * 38.0) * pow(max(0.0, 1.0 - abs(pd.x) * 1.6), 1.8)
		+ exp(-abs(pd.x) * 38.0) * pow(max(0.0, 1.0 - abs(pd.y) * 1.6), 1.8)) * 0.55;
	float core = exp(-r * 6.5) * 0.85;
	float m = clamp((ray_h * 1.25 + ray_v * 0.95 + ray_d + core) * energy, 0.0, 2.0);
	if (m < 0.02) { discard; }
	ALBEDO = mix(flash_col.rgb * 1.15, vec3(1.0, 0.99, 0.96), clamp(m * 0.55, 0.0, 1.0));
	ALPHA = clamp(m * 0.92, 0.0, 0.94);
}
"""
	if _spark_streak_shader == null:
		_spark_streak_shader = Shader.new()
		_spark_streak_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 spark_col : source_color = vec4(1.0, 0.86, 0.48, 1.0);
uniform float life_alpha : hint_range(0.0, 1.5) = 1.0;

void fragment() {
	// Oriented along +X: needle tip at UV.x=1, tapered glowing tail toward UV.x=0
	float x = UV.x;
	float y = abs(UV.y - 0.5) * 2.0;
	float env = sin(pow(x, 0.65) * 3.14159265);
	if (y > env) { discard; }
	float core = smoothstep(env, 0.0, y);
	float a = pow(core, 1.6) * life_alpha;
	if (a < 0.02) { discard; }
	ALBEDO = mix(spark_col.rgb * 1.15, vec3(1.0, 0.99, 0.95), smoothstep(0.45, 0.95, x) * core);
	ALPHA = clamp(a * 0.94, 0.0, 0.95);
}
"""
	if _stone_chip_mat == null:
		_stone_chip_mat = StandardMaterial3D.new()
		_stone_chip_mat.albedo_color = Color("#5d666e")
		_stone_chip_mat.roughness = 0.88
		_stone_chip_mat.metallic = 0.05
	if _spark_quad_mesh == null:
		_spark_quad_mesh = QuadMesh.new()
		_spark_quad_mesh.size = Vector2(0.28, 0.048)
	if _stone_chip_mesh == null:
		_stone_chip_mesh = BoxMesh.new()
		_stone_chip_mesh.size = Vector3(0.065, 0.042, 0.055)
	if _sword_token_shader == null:
		_sword_token_shader = Shader.new()
		_sword_token_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 blade_tint : source_color = vec4(1.0, 0.84, 0.36, 1.0);
uniform float opacity : hint_range(0.0, 1.2) = 1.0;

void fragment() {
	// 2D Song-ink painted spirit sword oriented along +X (UV.x = 0 hilt -> 1 tip, UV.y = 0.5 spine)
	float x = UV.x;
	float y = abs(UV.y - 0.5) * 2.0;
	// Refined Daoist jian silhouette: tassel pommel + lotus crossguard + tapered fuller blade
	float blade_w = mix(0.18, 0.012, pow(smoothstep(0.66, 0.99, x), 0.9)) * step(0.20, x) * step(x, 0.99);
	float guard_w = mix(0.46, 0.26, abs(x - 0.195) * 22.0) * step(0.16, x) * step(x, 0.23);
	float grip_w = 0.095 * step(0.04, x) * step(x, 0.17);
	float pommel_w = smoothstep(0.04, 0.0, length(vec2((x - 0.035) * 1.4, y * 0.45))) * 0.16;
	float half_w = max(max(blade_w, pommel_w), max(guard_w, grip_w));
	if (y > half_w + 0.085) { discard; }
	float aura_mask = smoothstep(half_w + 0.085, half_w, y) * (0.42 + 0.58 * x);
	float outline = smoothstep(half_w + 0.035, half_w - 0.008, y);
	float fill_mask = smoothstep(half_w + 0.004, max(0.0, half_w - 0.048), y);
	float fuller = smoothstep(0.075, 0.018, y) * (1.0 - smoothstep(0.018, 0.0, y)) * step(0.23, x) * step(x, 0.86);
	float ridge = smoothstep(0.042, 0.0, y) * step(0.22, x) * step(x, 0.96);
	float rune_wave = smoothstep(0.55, 0.95, sin(x * 38.0)) * step(0.24, x) * step(x, 0.82) * fuller;
	vec3 ink_col = vec3(0.04, 0.06, 0.10);
	vec3 col = mix(blade_tint.rgb * 1.25, ink_col, outline);
	col = mix(col, mix(blade_tint.rgb * 1.15, vec3(0.98, 0.94, 0.84), 0.25), fill_mask);
	col = mix(col, vec3(1.0, 0.99, 0.95), clamp(ridge * 0.92 + rune_wave * 0.65, 0.0, 1.0));
	ALBEDO = col;
	ALPHA = clamp(max(outline, aura_mask * 0.36) * opacity, 0.0, 0.98);
}
"""
	if _array_shader == null:
		_array_shader = Shader.new()
		_array_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 primary_color : source_color = vec4(0.18, 0.92, 0.72, 1.0);
uniform vec4 secondary_color : source_color = vec4(1.0, 0.76, 0.22, 1.0);
uniform float phase = 0.0;
uniform float intensity : hint_range(0.0, 2.0) = 0.8;

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float r = length(p);
	if (r > 1.0) { discard; }
	float ang = atan(p.y, p.x);
	float ring_outer = smoothstep(0.032, 0.0, abs(r - 0.92));
	float ring_inner = smoothstep(0.024, 0.0, abs(r - 0.56));
	float runes = smoothstep(0.036, 0.0, abs(r - 0.76)) * step(0.25, sin(ang * 12.0 + phase * 3.0));
	float mask = clamp(ring_outer + ring_inner * 0.8 + runes * 0.9, 0.0, 1.2);
	vec3 grad = mix(primary_color.rgb, secondary_color.rgb, 0.5 + 0.5 * sin(ang * 2.0 - phase * 2.0));
	ALBEDO = mix(vec3(0.06, 0.09, 0.11), grad, clamp(mask, 0.0, 1.0));
	ALPHA = clamp(mask * 0.78 * intensity, 0.0, 0.76);
}
"""
	if _snowflake_shader == null:
		_snowflake_shader = Shader.new()
		_snowflake_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform float phase = 0.0;
uniform float intensity : hint_range(0.0, 2.0) = 0.8;

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float r = length(p);
	if (r > 1.0) { discard; }
	float ang = atan(p.y, p.x) + phase * 0.5;
	float fold6 = abs(sin(ang * 3.0));
	float arm = smoothstep(0.042, 0.0, fold6 * r) * step(r, 0.94);
	float hex_r = r / max(0.5, cos(asin(clamp(sin(ang * 3.0), -0.99, 0.99)) / 3.0));
	float hex1 = smoothstep(0.030, 0.0, abs(hex_r - 0.78));
	float mask = clamp(arm + hex1, 0.0, 1.2);
	vec3 ice_col = mix(vec3(0.22, 0.78, 1.0), vec3(0.94, 0.99, 1.0), clamp(mask * 0.65, 0.0, 1.0));
	ALBEDO = mix(vec3(0.06, 0.12, 0.18), ice_col, clamp(mask, 0.0, 1.0));
	ALPHA = clamp(mask * 0.75 * intensity, 0.0, 0.74);
}
"""
	if _earth_crack_shader == null:
		_earth_crack_shader = Shader.new()
		_earth_crack_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform float phase = 0.0;
uniform float intensity : hint_range(0.0, 2.0) = 0.85;

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float r = length(p);
	if (r > 1.0) { discard; }
	float ang = atan(p.y, p.x);
	float jag = sin(ang * 6.0 + sin(r * 13.0) * 1.6) * cos(ang * 5.0 - r * 8.0);
	float crack = smoothstep(0.065, 0.0, abs(jag) * (0.45 + r * 0.85)) * step(r, 0.92);
	float ring = smoothstep(0.045, 0.0, abs(r - clamp(phase * 1.25, 0.2, 0.88)));
	float mask = clamp(crack * 1.15 + ring * 0.85, 0.0, 1.2);
	if (mask < 0.05) { discard; }
	vec3 col = mix(vec3(0.14, 0.10, 0.07), vec3(0.96, 0.64, 0.22), clamp(mask * 0.85, 0.0, 1.0));
	ALBEDO = col;
	ALPHA = clamp(mask * 0.82 * intensity, 0.0, 0.78);
}
"""
	if _glow_shader == null:
		_glow_shader = Shader.new()
		_glow_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 glow_color : source_color = vec4(0.35, 0.88, 1.0, 1.0);
uniform float energy : hint_range(0.0, 3.0) = 1.2;
void fragment() {
	float edge = 1.0 - abs(UV.x - 0.5) * 2.0;
	vec3 col = mix(glow_color.rgb, vec3(1.0, 0.99, 0.92), clamp(pow(max(0.0, edge), 3.0) * 0.5, 0.0, 0.6));
	ALBEDO = col;
	ALPHA = clamp(glow_color.a * min(1.0, energy), 0.0, 0.92);
}
"""
	if _beam_shader == null:
		_beam_shader = Shader.new()
		_beam_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 beam_color : source_color = vec4(0.72, 0.45, 1.0, 1.0);
uniform float strength : hint_range(0.0, 3.0) = 1.3;
void fragment() {
	float x_abs = abs(UV.x - 0.5) * 2.0;
	float center = max(0.0, 1.0 - x_abs);
	float vert = smoothstep(0.0, 0.14, UV.y) * smoothstep(1.0, 0.62, UV.y);
	// Dual helical ascending sword-qi ribbons + ink-feathered outer shroud (ZERO hard plastic cylinder!)
	float swirl_a = sin(UV.y * 18.0 - TIME * 9.5 + UV.x * 12.56637) * 0.5 + 0.5;
	float swirl_b = cos(UV.y * 29.0 - TIME * 13.0 - UV.x * 18.84955) * 0.5 + 0.5;
	float helix = smoothstep(0.42, 0.96, swirl_a * 0.62 + swirl_b * 0.38) * smoothstep(0.95, 0.25, x_abs);
	float core_beam = pow(center, 2.8) * (0.55 + 0.45 * vert);
	float soft_shroud = pow(center, 1.45) * (0.28 + 0.48 * helix) * vert;
	float ink_edge = smoothstep(0.18, 0.48, x_abs) * (1.0 - smoothstep(0.48, 0.85, x_abs)) * (1.0 - swirl_a) * 0.38;
	vec3 col = mix(beam_color.rgb * 1.15, vec3(0.06, 0.08, 0.12), ink_edge);
	col = mix(col, vec3(1.0, 0.98, 0.92), clamp(pow(center, 3.6) * 0.90 + helix * core_beam * 0.45, 0.0, 1.0));
	float alpha_out = clamp((core_beam * 0.95 + soft_shroud * 0.58) * strength, 0.0, 0.90);
	if (alpha_out < 0.015) { discard; }
	ALBEDO = col;
	ALPHA = alpha_out;
}
"""
	if _shockwave_ring_shader == null:
		_shockwave_ring_shader = Shader.new()
		_shockwave_ring_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 wave_color : source_color = vec4(1.0, 0.88, 0.52, 0.85);
uniform float prog : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float r = length(p);
	float ang = atan(p.y, p.x);
	float brush = 0.86 + 0.14 * sin(ang * 13.0 + r * 9.0) * cos(ang * 7.0 - r * 5.0);
	float rad = mix(0.12, 0.96, prog);
	float outer = smoothstep(0.14, 0.0, abs(r - rad * brush));
	float ink_halo = smoothstep(0.22, 0.03, abs(r - rad * 1.06)) * (1.0 - outer) * 0.42;
	float inner = smoothstep(0.09, 0.0, abs(r - rad * 0.66)) * 0.52;
	float fade = pow(max(0.0, 1.0 - prog), 1.25);
	float a = (outer + ink_halo + inner) * fade * wave_color.a;
	if (a < 0.015) { discard; }
	vec3 col = mix(vec3(0.04, 0.06, 0.09), wave_color.rgb * 1.18, clamp(outer * 0.95 + inner * 0.85, 0.0, 1.0));
	col = mix(col, vec3(1.0, 0.99, 0.95), outer * 0.60);
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 0.90);
}
"""
	if _xuan_ink_bloom_shader == null:
		_xuan_ink_bloom_shader = Shader.new()
		_xuan_ink_bloom_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 ink_tint : source_color = vec4(0.14, 0.24, 0.28, 1.0);
uniform vec4 rim_qi_color : source_color = vec4(0.45, 0.94, 0.86, 1.0);
uniform float prog : hint_range(0.0, 1.0) = 0.0;
uniform float opacity : hint_range(0.0, 1.2) = 0.92;

void fragment() {
	// Xuan-paper ink-wash diffusion ring (`宣纸晕墨扩散`): dark capillary ink rim + feathered dry-paper bleed!
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float ang = atan(p.y, p.x);
	float warp = 0.09 * sin(ang * 5.0 + prog * 2.2) + 0.055 * cos(ang * 9.0 - prog * 1.8) + 0.03 * sin(ang * 17.0);
	float r = length(p) + warp;
	float front_r = mix(0.14, 0.90, pow(prog, 0.72));
	float paper_grain = 0.82 + 0.18 * sin(p.x * 46.0 + p.y * 31.0) * cos(p.y * 52.0 - p.x * 23.0);
	// Capillary sumi edge collects pigment right at the expanding diffusion rim
	float edge_band = exp(-pow((r - front_r) / 0.068, 2.0));
	float inner_wash = smoothstep(front_r + 0.04, front_r * 0.18, r) * (1.0 - smoothstep(0.0, front_r * 0.52, r) * 0.45) * 0.44;
	float qi_glint = exp(-pow((r - front_r * 0.92) / 0.032, 2.0)) * 0.78;
	float fade = smoothstep(0.0, 0.12, prog) * pow(max(0.0, 1.0 - prog), 1.35);
	float a = clamp((edge_band * 0.88 + inner_wash + qi_glint * 0.65) * paper_grain * fade * opacity, 0.0, 0.84);
	if (a < 0.015) { discard; }
	vec3 col = mix(ink_tint.rgb, vec3(0.04, 0.06, 0.09), clamp(edge_band * 0.72, 0.0, 0.82));
	col = mix(col, rim_qi_color.rgb * 1.24, clamp(qi_glint * 0.88, 0.0, 0.95));
	ALBEDO = col;
	ALPHA = a;
}
"""


func _build_cutin_overlay(ui_parent: Control) -> void:
	if ui_parent == null:
		return
	_overlay_2d = Control.new()
	_overlay_2d.name = "WuxiaCutinOverlay"
	_overlay_2d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_2d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_parent.add_child(_overlay_2d)

	_cutin_panel = PanelContainer.new()
	_cutin_panel.visible = false
	_cutin_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.05, 0.08, 0.09, 0.90)
	st.border_color = Color("#f3d285")
	st.border_width_left = 5
	st.border_width_top = 1
	st.border_width_bottom = 1
	st.border_width_right = 1
	st.corner_radius_top_right = 8
	st.corner_radius_bottom_right = 8
	st.content_margin_left = 16
	st.content_margin_right = 20
	st.content_margin_top = 6
	st.content_margin_bottom = 6
	_cutin_panel.add_theme_stylebox_override("panel", st)
	_cutin_panel.position = Vector2(26, 94)
	_overlay_2d.add_child(_cutin_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	_cutin_panel.add_child(vbox)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	vbox.add_child(top_row)

	_cutin_badge = Label.new()
	_cutin_badge.add_theme_font_size_override("font_size", 15)
	_cutin_badge.add_theme_color_override("font_color", Color("#ffd97d"))
	top_row.add_child(_cutin_badge)

	_cutin_title = Label.new()
	_cutin_title.add_theme_font_size_override("font_size", 22)
	_cutin_title.add_theme_color_override("font_color", Color("#fff9ea"))
	top_row.add_child(_cutin_title)

	_cutin_sub = Label.new()
	_cutin_sub.add_theme_font_size_override("font_size", 15)
	_cutin_sub.add_theme_color_override("font_color", Color("#b8e6d4"))
	vbox.add_child(_cutin_sub)


func set_lighting_baseline(sun_energy: float, amb_energy: float, amb_color: Color) -> void:
	_base_sun_energy = sun_energy
	_base_ambient_energy = amb_energy
	_base_ambient_color = amb_color


func clear_all() -> void:
	for node: Variant in _active_fx:
		if is_instance_valid(node):
			(node as Node).queue_free()
	_active_fx.clear()
	_active_point_lights.clear()
	_ballistic_sparks.clear()
	if _domain_tween != null and _domain_tween.is_valid():
		_domain_tween.kill()
	if _shake_tween != null and _shake_tween.is_valid():
		_shake_tween.kill()
	if _has_cam_rest and _camera != null:
		_camera.position = _cam_rest_pos
		_camera.size = _cam_rest_size
		_has_cam_rest = false
	if _sun != null:
		_sun.light_energy = _base_sun_energy
	if _env != null:
		_env.ambient_light_energy = _base_ambient_energy
		_env.ambient_light_color = _base_ambient_color
	if _cutin_panel != null:
		_cutin_panel.visible = false


func _process(delta: float) -> void:
	if _ballistic_sparks.is_empty():
		return
	var kept: Array[Dictionary] = []
	for p: Dictionary in _ballistic_sparks:
		var node: MeshInstance3D = p.get("node") as MeshInstance3D
		if node == null or not is_instance_valid(node):
			continue
		var age: float = float(p["age"]) + delta
		var max_life: float = float(p["life"])
		if age >= max_life:
			node.queue_free()
			continue
		p["age"] = age
		var vel: Vector3 = p["vel"]
		var grav: float = float(p.get("gravity", 14.5))
		vel.y -= grav * delta
		var pos: Vector3 = node.position + vel * delta
		# Real courtyard floor bounce at y = 0.036!
		if pos.y <= 0.036 and vel.y < 0.0:
			pos.y = 0.036
			vel.y = -vel.y * float(p.get("restitution", 0.48))
			vel.x *= 0.72
			vel.z *= 0.72
		p["vel"] = vel
		node.position = pos
		var is_stone: bool = bool(p.get("is_stone", false))
		if is_stone:
			var spin: Vector3 = p["spin"]
			node.rotation += spin * delta
			var fade_s: float = clampf(1.0 - smoothstep(0.68, 1.0, age / max_life), 0.05, 1.0)
			node.scale = Vector3.ONE * (float(p["base_scale"]) * fade_s)
		else:
			if _camera != null and vel.length_squared() > 0.002:
				var cam_r: Vector3 = _camera.global_basis.x
				var cam_u: Vector3 = _camera.global_basis.y
				var ang: float = atan2(vel.dot(cam_u), vel.dot(cam_r))
				node.global_basis = _camera_billboard_basis(ang)
				var spd_stretch: float = clampf(0.55 + vel.length() * 0.18, 0.45, 1.55)
				node.scale = Vector3(spd_stretch, 1.0, 1.0)
			var mat: ShaderMaterial = p.get("mat") as ShaderMaterial
			if mat != null and is_instance_valid(mat):
				mat.set_shader_parameter("life_alpha", pow(maxf(0.0, 1.0 - age / max_life), 0.85))
		kept.append(p)
	_ballistic_sparks = kept


static func _get_slash_arc_unit_mesh() -> ArrayMesh:
	if _slash_arc_unit_mesh != null:
		return _slash_arc_unit_mesh
	# Unit annular disc ribbon in XZ plane: radius 1.0 (outer UV.y=0) -> 0.56 (inner UV.y=1), angle -135..+135 deg (UV.x=0..1)
	var segs := 32
	var a_start := deg_to_rad(-135.0)
	var a_end := deg_to_rad(135.0)
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for i in range(segs + 1):
		var u := float(i) / float(segs)
		var ang := lerpf(a_start, a_end, u)
		var ca := cos(ang)
		var sa := sin(ang)
		verts.append(Vector3(ca * 1.0, 0.0, sa * 1.0))
		uvs.append(Vector2(u, 0.0))
		verts.append(Vector3(ca * 0.54, 0.0, sa * 0.54))
		uvs.append(Vector2(u, 1.0))
	for i in range(segs):
		var b := i * 2
		indices.append(b)
		indices.append(b + 2)
		indices.append(b + 1)
		indices.append(b + 2)
		indices.append(b + 3)
		indices.append(b + 1)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = indices
	_slash_arc_unit_mesh = ArrayMesh.new()
	_slash_arc_unit_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return _slash_arc_unit_mesh


## True 3D spatial blade-plane ribbon carving around the fighter in isometric 3D space!
func spawn_3d_slash_arc(
	world_center: Vector3,
	facing_sign: float,
	qi_color: Color,
	tilt_deg := 18.0,
	radius := 1.18,
	sweep_ratio := 0.68,
	duration := 0.24
) -> void:
	if _world == null:
		return
	var holder := Node3D.new()
	_world.add_child(holder)
	holder.position = world_center
	# Orient 0-deg apex toward `facing_sign` (+X right or -X left), tilted along the swing plane!
	var base_yaw: float = 0.0 if facing_sign >= 0.0 else PI
	holder.rotation = Vector3(
		deg_to_rad(tilt_deg * 0.85),
		base_yaw,
		deg_to_rad(-tilt_deg * 0.45 * facing_sign)
	)
	holder.scale = Vector3(radius, 1.0, radius * 0.88)
	_track(holder)

	var mat := ShaderMaterial.new()
	mat.shader = _slash_ribbon_3d_shader
	mat.set_shader_parameter("qi_color", qi_color)
	mat.set_shader_parameter("sweep_ratio", clampf(sweep_ratio, 0.25, 0.95))
	mat.set_shader_parameter("head_prog", 0.14)
	mat.set_shader_parameter("opacity", 0.96)
	mat.set_shader_parameter("flip_dir", facing_sign < 0.0)

	var inst := MeshInstance3D.new()
	inst.mesh = _get_slash_arc_unit_mesh()
	inst.material_override = mat
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(inst)

	var tw := holder.create_tween().set_parallel(true)
	tw.tween_method(func(hp: float) -> void:
		if is_instance_valid(mat):
			mat.set_shader_parameter("head_prog", hp)
	, 0.16, 1.0 + sweep_ratio * 0.88, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(op: float) -> void:
		if is_instance_valid(mat):
			mat.set_shader_parameter("opacity", op)
	, 0.98, 0.0, duration * 0.55).set_delay(duration * 0.45)
	tw.chain().tween_callback(holder.queue_free)


func get_recent_ribbon_slash_count() -> int:
	return _recent_ribbon_slash_count


func spawn_century_park_ribbon_slash_3d(
	world_center: Vector3,
	atk_pos: Vector3,
	qi_color: Color,
	secondary_col: Color,
	tilt_deg := 24.0,
	radius := 1.24,
	is_heavy := false
) -> void:
	if _world == null:
		return
	_recent_ribbon_slash_count += 1
	var dir_xz := world_center - atk_pos
	var facing_sign := 1.0 if dir_xz.x >= -0.05 else -1.0
	var impact_dir := dir_xz.normalized() if dir_xz.length_squared() > 0.002 else Vector3.RIGHT
	spawn_3d_slash_arc(
		world_center,
		facing_sign,
		qi_color,
		tilt_deg,
		radius * (1.22 if is_heavy else 1.06),
		0.92,
		0.30 if is_heavy else 0.24
	)
	var inner_col := secondary_col.lightened(0.32) if secondary_col.a > 0.05 else qi_color.lightened(0.32)
	spawn_3d_slash_arc(
		world_center + Vector3(0.0, 0.06, 0.0),
		-facing_sign,
		inner_col,
		-tilt_deg * 0.72,
		radius * 0.88,
		0.86,
		0.26 if is_heavy else 0.20
	)
	spawn_impact_flash_and_sparks_3d(world_center, impact_dir, qi_color, 1.15 if is_heavy else 0.88, false)
	var mq := QuadMesh.new()
	mq.size = Vector2(0.09, 0.09)
	for m_i in 4:
		var ang := float(m_i) * (TAU * 0.25) + 0.4
		var m_mat := StandardMaterial3D.new()
		m_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m_mat.albedo_color = Color(inner_col.r, inner_col.g, inner_col.b, 0.88)
		var mote := MeshInstance3D.new()
		mote.mesh = mq
		mote.material_override = m_mat
		mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var start_p := world_center + Vector3(cos(ang) * 0.26, -0.08 + float(m_i) * 0.06, sin(ang) * 0.26)
		mote.position = start_p
		_world.add_child(mote)
		_track(mote)
		var mtw := mote.create_tween().set_parallel(true)
		mtw.tween_property(mote, "position", start_p + Vector3(cos(ang) * 0.42, 0.56, sin(ang) * 0.42), 0.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		mtw.tween_method(func(a: float) -> void:
			if is_instance_valid(m_mat):
				m_mat.albedo_color.a = a
		, 0.88, 0.0, 0.48)
		mtw.chain().tween_callback(mote.queue_free)


## Instant 50ms Impact Cross-Star Flash (`破甲寒星一闪`) + 3D Floor-Bouncing Sparks & Bluestone Chips!
func spawn_impact_flash_and_sparks_3d(
	world_hit_pos: Vector3,
	impact_dir: Vector3,
	qi_color: Color,
	scale_mult := 1.0,
	heavy_stone := false
) -> void:
	if _world == null:
		return
	# 1. Instant 55ms anisotropic impact cross-star flash
	var f_holder := Node3D.new()
	_world.add_child(f_holder)
	f_holder.position = world_hit_pos + Vector3(0.0, 0.0, 0.18)
	f_holder.global_basis = _camera_billboard_basis(deg_to_rad(16.0 if impact_dir.x >= 0.0 else -16.0))
	_track(f_holder)

	var fq := QuadMesh.new()
	fq.size = Vector2(1.42, 1.42) * scale_mult
	var fmat := ShaderMaterial.new()
	fmat.shader = _impact_flash_shader
	fmat.set_shader_parameter("flash_col", qi_color.lightened(0.28))
	fmat.set_shader_parameter("energy", 1.55)
	var finst := MeshInstance3D.new()
	finst.mesh = fq
	finst.material_override = fmat
	finst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f_holder.add_child(finst)

	var ftw := f_holder.create_tween().set_parallel(true)
	ftw.tween_property(f_holder, "scale", Vector3.ONE * 1.28, 0.065).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	ftw.tween_method(func(e: float) -> void:
		if is_instance_valid(fmat):
			fmat.set_shader_parameter("energy", e)
	, 1.65, 0.0, 0.085).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	ftw.chain().tween_callback(f_holder.queue_free)

	# 2. 3D Ballistic bouncing metal spark needles!
	var base_dir := impact_dir.normalized() if impact_dir.length_squared() > 0.001 else Vector3.RIGHT
	var spark_n := clampi(int(round(10.0 * scale_mult)), 6, 16)
	for i in spark_n:
		var ang_h := (float(i) / float(spark_n) - 0.5) * 2.35 + sin(float(i) * 3.7) * 0.25
		var out_dir := base_dir.rotated(Vector3.UP, ang_h)
		var spd := (3.2 + float(i % 4) * 1.15) * clampf(scale_mult, 0.75, 1.35)
		var up_v := 1.8 + float((i * 3) % 5) * 0.68
		var vel := Vector3(out_dir.x * spd, up_v, out_dir.z * spd + 0.35)

		var smat := ShaderMaterial.new()
		smat.shader = _spark_streak_shader
		var scol := Color("#fff5c0") if (i % 2 == 0) else qi_color.lightened(0.25)
		smat.set_shader_parameter("spark_col", scol)
		smat.set_shader_parameter("life_alpha", 1.0)

		var snode := MeshInstance3D.new()
		snode.mesh = _spark_quad_mesh
		snode.material_override = smat
		snode.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		snode.position = world_hit_pos + Vector3(0.0, 0.0, 0.12)
		_world.add_child(snode)
		_track(snode)
		_ballistic_sparks.append({
			"node": snode,
			"mat": smat,
			"vel": vel,
			"age": 0.0,
			"life": 0.34 + float(i % 3) * 0.08,
			"gravity": 15.2,
			"restitution": 0.52,
			"is_stone": false,
		})

	# 3. Shattered 3D bluestone rock chips for heavy staff / crater slams!
	if heavy_stone:
		var chip_origin := Vector3(world_hit_pos.x, 0.08, world_hit_pos.z)
		for k in 8:
			var c_ang := float(k) * (TAU / 8.0) + 0.28
			var c_spd := 1.65 + float(k % 3) * 0.75
			var c_vel := Vector3(cos(c_ang) * c_spd, 2.85 + float(k % 4) * 0.62, sin(c_ang) * c_spd)
			var cnode := MeshInstance3D.new()
			cnode.mesh = _stone_chip_mesh
			cnode.material_override = _stone_chip_mat
			cnode.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			cnode.position = chip_origin
			var bscale := 0.85 + float(k % 3) * 0.32
			cnode.scale = Vector3.ONE * bscale
			_world.add_child(cnode)
			_track(cnode)
			_ballistic_sparks.append({
				"node": cnode,
				"vel": c_vel,
				"spin": Vector3(8.5 - float(k) * 2.1, 6.2, -9.4 + float(k) * 1.8),
				"base_scale": bscale,
				"age": 0.0,
				"life": 0.62 + float(k % 3) * 0.10,
				"gravity": 16.8,
				"restitution": 0.36,
				"is_stone": true,
			})


func _track(node: Node) -> void:
	_active_fx.append(node)
	if _active_fx.size() > 90:
		var kept: Array = []
		for item: Variant in _active_fx:
			if is_instance_valid(item):
				kept.append(item)
		_active_fx = kept


func show_cutin(badge: String, title_text: String, subtitle: String, accent: Color, hold := 1.0) -> void:
	if _cutin_panel == null:
		return
	if _cutin_tween != null and _cutin_tween.is_valid():
		_cutin_tween.kill()
	var st := _cutin_panel.get_theme_stylebox("panel") as StyleBoxFlat
	if st != null:
		st.border_color = accent
	_cutin_badge.text = badge
	_cutin_badge.add_theme_color_override("font_color", accent.lightened(0.2))
	_cutin_title.text = title_text
	_cutin_sub.text = subtitle
	_cutin_sub.visible = not subtitle.is_empty()
	_cutin_sub.add_theme_color_override("font_color", accent.lerp(Color.WHITE, 0.45))

	_cutin_panel.visible = true
	_cutin_panel.reset_size()
	_cutin_panel.modulate.a = 0.0
	_cutin_panel.position = Vector2(-36.0, 52.0)
	_cutin_tween = create_tween()
	_cutin_tween.set_parallel(true)
	_cutin_tween.tween_property(_cutin_panel, "modulate:a", 1.0, 0.12).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_cutin_tween.tween_property(_cutin_panel, "position:x", 24.0, 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_cutin_tween.chain().tween_interval(hold)
	_cutin_tween.chain().set_parallel(true)
	_cutin_tween.tween_property(_cutin_panel, "modulate:a", 0.0, 0.20)
	_cutin_tween.tween_property(_cutin_panel, "position:x", 48.0, 0.20)
	_cutin_tween.chain().tween_callback(_cutin_panel.hide)


func _camera_billboard_basis(roll_rad := 0.0) -> Basis:
	if _camera == null:
		return Basis.IDENTITY
	var cam_z := _camera.global_basis.z
	var flat_fwd := Vector3(cam_z.x, 0.0, cam_z.z)
	if flat_fwd.length_squared() < 0.0001:
		flat_fwd = Vector3.BACK
	else:
		flat_fwd = flat_fwd.normalized()
	var right := Vector3.UP.cross(flat_fwd).normalized()
	var base := Basis(right, Vector3.UP, flat_fwd)
	if absf(roll_rad) > 0.001:
		base = base.rotated(flat_fwd, roll_rad)
	return base


# ==============================================================================
# CORE 8-FRAME 2D SONG-INK MARTIAL VFX PLAYER
# ==============================================================================
func spawn_2d_strip(
	strip_name: String,
	pos: Vector3,
	facing_sign: float,
	qi_color: Color,
	quad_size := Vector2(1.85, 1.85),
	fps := 26.0,
	roll_deg := 0.0,
	travel := Vector3.ZERO,
	attach_parent: Node3D = null
) -> void:
	if _world == null or not STRIP_ROWS.has(strip_name):
		return
	var strip_tex := _get_vfx_strips_tex()
	if strip_tex == null:
		return
	var row := int(STRIP_ROWS[strip_name])
	var holder := Node3D.new()
	var parent_node: Node3D = attach_parent if (attach_parent != null and is_instance_valid(attach_parent)) else _world
	parent_node.add_child(holder)
	holder.position = pos
	_track(holder)

	var roll_rad := deg_to_rad(roll_deg * facing_sign)
	holder.global_basis = _camera_billboard_basis(roll_rad)

	var qmesh := QuadMesh.new()
	qmesh.size = quad_size
	var mat := ShaderMaterial.new()
	mat.shader = _ink_vfx_shader
	mat.set_shader_parameter("strip_tex", strip_tex)
	mat.set_shader_parameter("uv_rect", Vector4(0.0, float(row) * 0.125, 0.125, 0.125))
	mat.set_shader_parameter("flip_h", facing_sign < 0.0)
	mat.set_shader_parameter("qi_color", qi_color)
	mat.set_shader_parameter("opacity", 1.0)

	var inst := MeshInstance3D.new()
	inst.mesh = qmesh
	inst.material_override = mat
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Slight nudge toward camera so weapon arcs read cleanly in front of the fighter card
	inst.position = Vector3(0.0, 0.0, 0.12)
	holder.add_child(inst)

	var duration := 8.0 / maxf(8.0, fps)
	var start_pos := holder.position
	var tw := holder.create_tween().set_parallel(true)
	tw.tween_method(func(t_norm: float) -> void:
		if not is_instance_valid(holder) or not is_instance_valid(mat):
			return
		var frame_i := clampi(int(floor(t_norm * 8.0)), 0, 7)
		mat.set_shader_parameter("uv_rect", Vector4(float(frame_i) * 0.125, float(row) * 0.125, 0.125, 0.125))
		holder.global_basis = _camera_billboard_basis(roll_rad)
		if travel.length_squared() > 0.0001:
			holder.position = start_pos + travel * ease(t_norm, 0.45)
	, 0.0, 0.999, duration)
	tw.chain().tween_callback(holder.queue_free)


func set_stage_footstep_theme(tint: Color, kind: String = "stone") -> void:
	_stage_footstep_tint = tint
	_stage_footstep_kind = kind


func spawn_boot_dust(world_foot_pos: Vector3, move_facing_sign: float, tint := Color("#dcd3c0"), scale_mult := 1.0) -> void:
	var eff_tint := tint
	if tint.is_equal_approx(Color("#dcd3c0")) or tint.is_equal_approx(Color("#dcd2be")) or tint.is_equal_approx(Color("#d8ceba")):
		eff_tint = _stage_footstep_tint
	var pscale := float(SettingsStore.graphics_profile().get("particle_scale", 1.0))
	if pscale <= 0.15:
		return
	var eff_scl := scale_mult * lerpf(0.65, 1.0, pscale)
	spawn_2d_strip(
		"boot_dust",
		world_foot_pos + Vector3(-0.18 * move_facing_sign, 0.44 * eff_scl, 0.04),
		move_facing_sign,
		eff_tint,
		Vector2(1.18, 1.18) * eff_scl,
		26.0
	)
	if pscale >= 0.5:
		if _stage_footstep_kind == "water":
			spawn_qi_shockwave_ring(world_foot_pos, eff_tint.lightened(0.22), 0.56 * eff_scl, 0.28)
		elif _stage_footstep_kind == "snow":
			spawn_qi_shockwave_ring(world_foot_pos, Color("#e8f5ff"), 0.46 * eff_scl, 0.26)
		elif _stage_footstep_kind == "rune":
			spawn_qi_shockwave_ring(world_foot_pos, eff_tint, 0.58 * eff_scl, 0.30)
	_spawn_footstep_terrain_flecks(world_foot_pos, move_facing_sign, eff_tint, eff_scl, pscale)


func _spawn_footstep_terrain_flecks(world_foot_pos: Vector3, move_facing_sign: float, eff_tint: Color, eff_scl: float, pscale: float) -> void:
	if _world == null or pscale < 0.35:
		return
	if _fleck_quad == null:
		_fleck_quad = QuadMesh.new()
		_fleck_quad.size = Vector2(0.09, 0.09)
	var kind := _stage_footstep_kind
	var count := 3
	if kind == "water" or kind == "leaves":
		count = 4
	elif kind == "snow":
		count = 5
	for i: int in range(count):
		var frac := float(i) / maxf(1.0, float(count - 1))
		var seed_a := fmod(world_foot_pos.x * 3.7 + world_foot_pos.z * 5.3 + float(i) * 1.9, TAU)
		var mi := MeshInstance3D.new()
		mi.mesh = _fleck_quad
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.no_depth_test = false
		var start_pos := world_foot_pos + Vector3((frac - 0.5) * 0.24 - 0.08 * move_facing_sign, 0.06, sin(seed_a) * 0.10)
		var end_pos := start_pos
		var apex_y := 0.22
		var dur := 0.30
		var base_col := eff_tint
		if kind == "water":
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			base_col = Color("#d8f6ff")
			apex_y = (0.26 + frac * 0.20) * eff_scl
			end_pos += Vector3(-move_facing_sign * (0.22 + frac * 0.16) + cos(seed_a) * 0.12, 0.02, sin(seed_a) * 0.18)
			dur = 0.28 + frac * 0.08
			mi.scale = Vector3.ONE * (0.85 + 0.35 * frac) * eff_scl
		elif kind == "snow":
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			base_col = Color("#eef7ff")
			apex_y = (0.18 + frac * 0.16) * eff_scl
			end_pos += Vector3(-move_facing_sign * (0.18 + frac * 0.14) + cos(seed_a) * 0.18, 0.04, sin(seed_a) * 0.16)
			dur = 0.30 + frac * 0.12
			mi.scale = Vector3.ONE * (0.95 + 0.45 * frac) * eff_scl
		elif kind == "leaves":
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			var warm_leaf := eff_tint.r > eff_tint.g + 0.08
			base_col = Color("#eb8d44") if (warm_leaf and i % 2 == 0) else (Color("#f0c456") if warm_leaf else (Color("#8ec97e") if i % 2 == 0 else Color("#cbe6a4")))
			apex_y = (0.24 + frac * 0.24) * eff_scl
			end_pos += Vector3(-move_facing_sign * (0.24 + frac * 0.20) + cos(seed_a) * 0.16, 0.06 + frac * 0.12, sin(seed_a) * 0.20)
			dur = 0.38 + frac * 0.14
			mi.scale = Vector3(1.4, 0.65, 1.0) * eff_scl
			mi.rotation = Vector3(-0.35, seed_a * 0.4, seed_a)
		elif kind == "rune":
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			base_col = eff_tint.lightened(0.25)
			apex_y = (0.35 + frac * 0.23) * eff_scl
			end_pos += Vector3(cos(seed_a) * 0.18, apex_y, sin(seed_a) * 0.18)
			dur = 0.32
			mi.scale = Vector3.ONE * (0.75 + 0.30 * frac) * eff_scl
		else:
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			apex_y = (0.14 + frac * 0.14) * eff_scl
			end_pos += Vector3(-move_facing_sign * (0.20 + frac * 0.18) + cos(seed_a) * 0.12, 0.02, sin(seed_a) * 0.14)
			dur = 0.26 + frac * 0.08
			mi.scale = Vector3.ONE * (0.80 + 0.30 * frac) * eff_scl
		mat.albedo_color = Color(base_col.r, base_col.g, base_col.b, 0.88)
		mi.material_override = mat
		mi.position = start_pos
		_world.add_child(mi)
		_track(mi)
		var tw := mi.create_tween()
		tw.set_parallel(true)
		tw.tween_method(func(u: float) -> void:
			if not is_instance_valid(mi):
				return
			var p := start_pos.lerp(end_pos, u)
			if kind != "rune":
				p.y += sin(u * PI) * apex_y
			mi.position = p
			if kind == "leaves":
				mi.rotation.z = seed_a + u * 4.2 * (1.0 if i % 2 == 0 else -1.0)
			mat.albedo_color.a = 0.88 * (1.0 - u * u)
		, 0.0, 1.0, dur)
		tw.chain().tween_callback(mi.queue_free)


func spawn_combat_point_light(world_pos: Vector3, color: Color, peak_energy := 2.2, omni_range := 4.2, duration := 0.26) -> void:
	if _world == null:
		return
	var kept_lights: Array[OmniLight3D] = []
	for pl: OmniLight3D in _active_point_lights:
		if is_instance_valid(pl):
			kept_lights.append(pl)
	_active_point_lights = kept_lights
	while _active_point_lights.size() >= 2:
		var old_pl := _active_point_lights.pop_front() as OmniLight3D
		if is_instance_valid(old_pl):
			old_pl.queue_free()
	var safe_energy := minf(peak_energy * 0.38, 0.85)
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = safe_energy
	light.omni_range = omni_range
	light.omni_attenuation = 1.45
	light.position = world_pos
	_world.add_child(light)
	_active_point_lights.append(light)
	_track(light)
	if _stage_host != null and is_instance_valid(_stage_host) and _stage_host.has_method("pulse_painted_ground_light"):
		_stage_host.call("pulse_painted_ground_light", world_pos, color, peak_energy, duration)
	var tw := light.create_tween()
	tw.tween_property(light, "light_energy", 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void:
		_active_point_lights.erase(light)
		if is_instance_valid(light):
			light.queue_free()
	)


func spawn_qi_shockwave_ring(ground_pos: Vector3, color: Color, max_radius := 1.65, duration := 0.34) -> void:
	if _world == null:
		return
	if max_radius >= 1.15 and _stage_host != null and is_instance_valid(_stage_host) and _stage_host.has_method("pulse_combat_wind_blast"):
		_stage_host.call("pulse_combat_wind_blast", ground_pos, 0.0, clampf((max_radius - 0.9) * 0.65, 0.35, 1.35), duration + 0.15)
	var plane := PlaneMesh.new()
	plane.size = Vector2(max_radius * 2.0, max_radius * 2.0)
	var rmat := ShaderMaterial.new()
	rmat.shader = _shockwave_ring_shader
	rmat.set_shader_parameter("wave_color", Color(color.r, color.g, color.b, 0.85))
	rmat.set_shader_parameter("prog", 0.0)
	var r_inst := MeshInstance3D.new()
	r_inst.mesh = plane
	r_inst.material_override = rmat
	r_inst.position = Vector3(ground_pos.x, 0.046, ground_pos.z)
	r_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(r_inst)
	_track(r_inst)
	var tw := r_inst.create_tween()
	tw.tween_method(func(p: float) -> void:
		if is_instance_valid(rmat):
			rmat.set_shader_parameter("prog", p)
	, 0.0, 1.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(r_inst.queue_free)


func spawn_clash_sparks(world_hit_pos: Vector3, qi_color: Color, scale_mult := 1.0, impact_dir := Vector3.RIGHT, heavy_stone := false) -> void:
	spawn_2d_strip(
		"clash_sparks",
		world_hit_pos,
		1.0 if impact_dir.x >= 0.0 else -1.0,
		qi_color,
		Vector2(1.42, 1.42) * scale_mult,
		30.0
	)
	spawn_impact_flash_and_sparks_3d(world_hit_pos, impact_dir, qi_color, scale_mult, heavy_stone)
	spawn_combat_point_light(world_hit_pos + Vector3(0.0, 0.15, 0.22), qi_color.lightened(0.22), 2.55 * scale_mult, 4.2, 0.22)
	if scale_mult >= 0.90:
		spawn_qi_shockwave_ring(Vector3(world_hit_pos.x, 0.0, world_hit_pos.z), qi_color, 1.28 * scale_mult, 0.28)


func spawn_burst_sparks(center: Vector3, color: Color, _count := 12) -> void:
	spawn_clash_sparks(center, color, 0.95)


func spawn_weapon_slash(anchor_parent: Node3D, local_offset: Vector3, facing_sign: float, qi_color: Color, roll_deg := 0.0, scale_mult := 1.0, fps := 28.0) -> void:
	spawn_2d_strip(
		"slash_arc",
		local_offset,
		facing_sign,
		qi_color,
		Vector2(2.02, 2.02) * scale_mult,
		fps,
		roll_deg,
		Vector3(0.24 * facing_sign, 0.0, 0.0),
		anchor_parent
	)
	if anchor_parent != null and is_instance_valid(anchor_parent):
		var wcenter := anchor_parent.global_position + Vector3(0.10 * facing_sign, local_offset.y * 0.92, 0.04)
		spawn_3d_slash_arc(wcenter, facing_sign, qi_color, clampf(16.0 + roll_deg * 0.65, -48.0, 48.0), 1.18 * scale_mult, 0.66, 0.23)
		spawn_combat_point_light(anchor_parent.global_position + local_offset + Vector3(0.2 * facing_sign, 0.0, 0.2), qi_color, 1.75 * scale_mult, 3.8, 0.20)


func spawn_rising_dragon(anchor_parent: Node3D, local_offset: Vector3, facing_sign: float, qi_color: Color, scale_mult := 1.0) -> void:
	spawn_2d_strip(
		"rising_dragon",
		local_offset,
		facing_sign,
		qi_color,
		Vector2(2.12, 2.32) * scale_mult,
		26.0,
		0.0,
		Vector3(0.12 * facing_sign, 0.26, 0.0),
		anchor_parent
	)
	if anchor_parent != null and is_instance_valid(anchor_parent):
		var gp := anchor_parent.global_position
		spawn_3d_slash_arc(gp + Vector3(0.12 * facing_sign, 0.92, 0.06), facing_sign, qi_color, -68.0, 1.26 * scale_mult, 0.72, 0.26)
		spawn_combat_point_light(gp + Vector3(0.0, 1.0, 0.2), qi_color, 2.35 * scale_mult, 4.4, 0.26)
		spawn_qi_shockwave_ring(gp, qi_color, 1.48 * scale_mult, 0.32)


func spawn_whirl_sweep(anchor_parent: Node3D, facing_sign: float, qi_color: Color, scale_mult := 1.0) -> void:
	spawn_2d_strip(
		"whirl_tornado",
		Vector3(0.0, 0.66, 0.0),
		facing_sign,
		qi_color,
		Vector2(2.62, 1.82) * scale_mult,
		25.0,
		0.0,
		Vector3.ZERO,
		anchor_parent
	)
	if anchor_parent != null and is_instance_valid(anchor_parent):
		var gp2 := anchor_parent.global_position
		spawn_3d_slash_arc(gp2 + Vector3(0.0, 0.74, 0.0), facing_sign, qi_color, 6.0, 1.52 * scale_mult, 0.92, 0.30)
		spawn_combat_point_light(gp2 + Vector3(0.0, 0.75, 0.2), qi_color, 2.2 * scale_mult, 4.5, 0.28)
		spawn_qi_shockwave_ring(gp2, qi_color, 1.78 * scale_mult, 0.36)


func spawn_pierce_lance(origin: Vector3, target: Vector3, qi_color: Color, scale_mult := 1.0) -> void:
	var delta := target - origin
	var cam_right := _camera.global_basis.x if _camera != null else Vector3.RIGHT
	var dx := delta.dot(cam_right)
	var facing := 1.0 if dx >= 0.0 else -1.0
	var start_p := origin + Vector3(0.35 * facing, 0.86, 0.08)
	var end_p := target + Vector3(-0.15 * facing, 0.86, 0.08)
	spawn_2d_strip(
		"pierce_lance",
		start_p,
		facing,
		qi_color,
		Vector2(2.35, 1.45) * scale_mult,
		28.0,
		0.0,
		end_p - start_p
	)
	spawn_combat_point_light(origin.lerp(target, 0.6) + Vector3(0.0, 0.85, 0.2), qi_color, 2.2 * scale_mult, 4.4, 0.24)


func spawn_arrow_flight(origin: Vector3, target: Vector3, col := Color("#ffe6a3"), duration := 0.24) -> void:
	if _world == null:
		return
	var start_p := origin + Vector3(0.0, 0.86, 0.04)
	var end_p := target + Vector3(0.0, 0.80, 0.04)
	var arrow_root := Node3D.new()
	arrow_root.position = start_p
	_world.add_child(arrow_root)
	_track(arrow_root)
	var shaft_mesh := BoxMesh.new()
	shaft_mesh.size = Vector3(0.045, 0.045, 0.68)
	var shaft := MeshInstance3D.new()
	shaft.mesh = shaft_mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("#5a3b1f")
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 1.4
	shaft.material_override = mat
	arrow_root.add_child(shaft)
	var dir_v := (end_p - start_p)
	if dir_v.length_squared() > 0.0001:
		arrow_root.look_at(end_p, Vector3.UP)
	spawn_combat_point_light(start_p, col, 1.5, 2.8, 0.14)
	var tw := arrow_root.create_tween()
	tw.tween_property(arrow_root, "position", end_p, duration).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		spawn_impact_flash_and_sparks_3d(end_p, (start_p - end_p).normalized(), col, 0.95, true)
		if is_instance_valid(arrow_root):
			arrow_root.queue_free()
	)


func spawn_sword_wave_arc(origin: Vector3, target: Vector3, col := Color("#78e8ff"), duration := 0.28) -> void:
	if _world == null:
		return
	var start_p := origin + Vector3(0.0, 0.78, 0.0)
	var end_p := target + Vector3(0.0, 0.76, 0.0)
	var wave := MeshInstance3D.new()
	wave.mesh = _get_slash_arc_unit_mesh()
	wave.scale = Vector3(1.15, 0.85, 1.15)
	var mat := ShaderMaterial.new()
	if _slash_ribbon_3d_shader != null:
		mat.shader = _slash_ribbon_3d_shader
		mat.set_shader_parameter("qi_color", col)
		mat.set_shader_parameter("sweep_ratio", 0.72)
		mat.set_shader_parameter("head_prog", 0.85)
		mat.set_shader_parameter("opacity", 0.92)
		mat.set_shader_parameter("flip_dir", end_p.x < start_p.x)
	wave.material_override = mat
	wave.position = start_p
	_world.add_child(wave)
	_track(wave)
	if (end_p - start_p).length_squared() > 0.001:
		wave.look_at(end_p, Vector3.UP)
		wave.rotate_object_local(Vector3.UP, PI * 0.5)
	var tw := wave.create_tween()
	tw.tween_property(wave, "position", end_p, duration)
	tw.tween_callback(func() -> void:
		spawn_impact_flash_and_sparks_3d(end_p, Vector3.UP, col, 1.0, false)
		if is_instance_valid(wave):
			wave.queue_free()
	)


func spawn_heavy_crush(ground_pos: Vector3, qi_color := Color("#ffa034"), scale_mult := 1.0) -> void:
	spawn_2d_strip(
		"heavy_crush",
		ground_pos + Vector3(0.0, 0.92 * scale_mult, 0.12),
		1.0,
		qi_color,
		Vector2(2.55, 2.22) * scale_mult,
		24.0
	)
	spawn_impact_flash_and_sparks_3d(ground_pos + Vector3(0.0, 0.25, 0.0), Vector3.UP, qi_color, 1.15 * scale_mult, true)
	spawn_compact_ground_crack(ground_pos, 1.35 * scale_mult)
	spawn_combat_point_light(ground_pos + Vector3(0.0, 0.65, 0.25), qi_color, 2.9 * scale_mult, 5.4, 0.34)
	spawn_qi_shockwave_ring(ground_pos, qi_color, 1.98 * scale_mult, 0.38)
	if _stage_host != null and is_instance_valid(_stage_host) and _stage_host.has_method("pulse_combat_wind_blast"):
		_stage_host.call("pulse_combat_wind_blast", ground_pos, 0.0, clampf(0.95 * scale_mult, 0.5, 1.4), 0.55)


## Water-geyser splash burst when knocking a foe into West Lake / Jinjiang River water edges (`逼水落澜`).
## Strictly uses blend_mix + explicit ALPHA inside transparent SubViewport.
func spawn_water_splash_burst_3d(world_pos: Vector3, scale_mult := 1.0) -> void:
	if _world == null:
		return
	var foam_col := Color("#e8fbff")
	var wave_col := Color("#5cd8ff")
	spawn_2d_strip(
		"heavy_crush",
		world_pos + Vector3(0.0, 1.05 * scale_mult, 0.10),
		1.0,
		wave_col,
		Vector2(2.35, 2.65) * scale_mult,
		24.0
	)
	spawn_qi_shockwave_ring(world_pos, foam_col, 1.75 * scale_mult, 0.40)
	spawn_qi_shockwave_ring(world_pos + Vector3(0.0, 0.02, 0.0), wave_col, 2.35 * scale_mult, 0.56)
	spawn_combat_point_light(world_pos + Vector3(0.0, 0.75, 0.22), wave_col, 2.0 * scale_mult, 4.4, 0.32)
	var drop_origin := Vector3(world_pos.x, 0.18, world_pos.z)
	for i in 10:
		var ang := float(i) * (TAU / 10.0) + 0.15
		var spd := (1.85 + float(i % 3) * 0.65) * clampf(scale_mult, 0.8, 1.35)
		var up_v := (3.9 + float((i * 2) % 5) * 0.72) * clampf(scale_mult, 0.85, 1.3)
		var vel := Vector3(cos(ang) * spd, up_v, sin(ang) * spd)
		var smat := ShaderMaterial.new()
		smat.shader = _spark_streak_shader
		smat.set_shader_parameter("spark_col", foam_col if (i % 2 == 0) else wave_col)
		smat.set_shader_parameter("life_alpha", 0.96)
		var snode := MeshInstance3D.new()
		snode.mesh = _spark_quad_mesh
		snode.material_override = smat
		snode.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		snode.position = drop_origin
		_world.add_child(snode)
		_track(snode)
		_ballistic_sparks.append({
			"node": snode,
			"mat": smat,
			"vel": vel,
			"age": 0.0,
			"life": 0.44 + float(i % 3) * 0.08,
			"gravity": 14.8,
			"restitution": 0.25,
			"is_stone": false,
		})


func spawn_cross_rend(target_pos: Vector3, qi_color: Color, scale_mult := 1.0) -> void:
	spawn_2d_strip(
		"cross_rend",
		target_pos + Vector3(0.0, 0.90, 0.16),
		1.0,
		qi_color,
		Vector2(1.95, 1.95) * scale_mult,
		26.0
	)
	spawn_combat_point_light(target_pos + Vector3(0.0, 0.90, 0.24), qi_color, 2.3 * scale_mult, 4.2, 0.24)


# ==============================================================================
# CHOREOGRAPHED 2D SONG-INK SPIRIT-SWORD COMMAND VOLLEY (剑随剑指齐发)
# ==============================================================================
func spawn_command_swords_2d(caster_pos: Vector3, targets: Array[Vector3], primary_col: Color, sword_count := 7, secondary_col := Color.TRANSPARENT, command_delay := 0.28) -> void:
	if _world == null or targets.is_empty():
		return
	var cam_right: Vector3 = _camera.global_basis.x if _camera != null else Vector3.RIGHT
	var cam_up: Vector3 = _camera.global_basis.y if _camera != null else Vector3.UP
	var dir_to_target := targets[0] - caster_pos
	var facing := 1.0 if dir_to_target.dot(cam_right) >= 0.0 else -1.0

	var quad := QuadMesh.new()
	quad.size = Vector2(1.16, 0.30)
	var tail_quad := QuadMesh.new()
	tail_quad.size = Vector2(1.45, 0.15)

	for i in sword_count:
		var use_b := secondary_col.a > 0.01 and (i % 2 == 1)
		var col := secondary_col if use_b else primary_col
		var ratio := float(i) / maxf(1.0, float(sword_count - 1))
		var fan_ang := lerpf(-0.92, 0.92, ratio)
		# Fan out neatly behind caster's shoulders during skyward sword-seal!
		var hover_offset := Vector3(
			(-0.46 - cos(fan_ang) * 0.26) * facing,
			1.32 + cos(fan_ang) * 0.66,
			sin(fan_ang) * 0.42
		)
		var hover_pos := caster_pos + hover_offset
		var tgt := targets[i % targets.size()] + Vector3(cos(float(i) * 2.1) * 0.22, 0.78 + float(i % 2) * 0.16, sin(float(i) * 1.7) * 0.18)
		# High sweeping Quadratic Bezier control point so swords arc dramatically through the sky like homing飞剑!
		var arch_sign: float = 1.0 if (i % 2 == 0) else -1.0
		var ctrl_pos: Vector3 = hover_pos.lerp(tgt, 0.42) + Vector3(
			-0.25 * facing,
			0.95 + absf(fan_ang) * 0.72 + float(i % 3) * 0.24,
			arch_sign * (0.48 + absf(fan_ang) * 0.35)
		)

		var holder := Node3D.new()
		holder.position = caster_pos + Vector3(0.0, 0.95, 0.0)
		holder.scale = Vector3.ONE * 0.1
		_world.add_child(holder)
		_track(holder)

		var mat := ShaderMaterial.new()
		mat.shader = _sword_token_shader
		mat.set_shader_parameter("blade_tint", col)
		mat.set_shader_parameter("opacity", 1.0)

		var s_inst := MeshInstance3D.new()
		s_inst.mesh = quad
		s_inst.material_override = mat
		s_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(s_inst)

		# Streaming silk-qi ribbon tail attached behind the spirit-sword pommel!
		var tail_mat := ShaderMaterial.new()
		tail_mat.shader = _spark_streak_shader
		tail_mat.set_shader_parameter("spark_col", col.lightened(0.22))
		tail_mat.set_shader_parameter("life_alpha", 0.0)
		var tail_inst := MeshInstance3D.new()
		tail_inst.mesh = tail_quad
		tail_inst.material_override = tail_mat
		tail_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tail_inst.position = Vector3(-0.92, 0.0, -0.02)
		holder.add_child(tail_inst)

		var init_tan := (ctrl_pos - hover_pos)
		holder.global_basis = _camera_billboard_basis(atan2(init_tan.dot(cam_up), init_tan.dot(cam_right)))

		var launch_wait := maxf(0.04, command_delay - 0.14) + float(i) * 0.038
		var tw := holder.create_tween()
		# Phase 1: Unfurl into disciplined fan halo while caster forms sword-seal!
		tw.set_parallel(true)
		tw.tween_property(holder, "position", hover_pos, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(holder, "scale", Vector3.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		# Phase 2: Poised at the ready until caster sweeps arm forward!
		tw.chain().tween_interval(launch_wait)
		# Phase 3: Curved Quadratic Bezier homing dive orienting tangent every frame with streaming qi tail!
		tw.chain().tween_method(func(bt: float) -> void:
			if not is_instance_valid(holder):
				return
			var omt := 1.0 - bt
			var cur_p: Vector3 = (omt * omt) * hover_pos + (2.0 * omt * bt) * ctrl_pos + (bt * bt) * tgt
			var tang: Vector3 = 2.0 * omt * (ctrl_pos - hover_pos) + 2.0 * bt * (tgt - ctrl_pos)
			holder.position = cur_p
			if tang.length_squared() > 0.0001:
				var cr: Vector3 = _camera.global_basis.x if _camera != null else Vector3.RIGHT
				var cu: Vector3 = _camera.global_basis.y if _camera != null else Vector3.UP
				holder.global_basis = _camera_billboard_basis(atan2(tang.dot(cu), tang.dot(cr)))
			if is_instance_valid(tail_mat):
				tail_mat.set_shader_parameter("life_alpha", sin(clampf(bt, 0.0, 1.0) * PI * 0.88) * 1.15)
		, 0.0, 1.0, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.chain().tween_callback(func() -> void:
			if is_instance_valid(tail_mat):
				tail_mat.set_shader_parameter("life_alpha", 0.0)
			if i % 2 == 0:
				spawn_clash_sparks(tgt, col, 0.86, (tgt - ctrl_pos).normalized())
			if i == sword_count - 1:
				spawn_qi_shockwave_ring(Vector3(tgt.x, 0.0, tgt.z), primary_col, 1.88, 0.36)
		)
		tw.chain().tween_method(func(op: float) -> void:
			if is_instance_valid(mat):
				mat.set_shader_parameter("opacity", op)
		, 1.0, 0.0, 0.14)
		tw.chain().tween_callback(holder.queue_free)


# ==============================================================================
# SUBTLE GROUNDED ACCENTS (Never obscure the 2D character silhouettes!)
# ==============================================================================
func trigger_sword_domain(focus_pos: Vector3, light_color: Color, duration := 0.95, dim_ratio := 0.58) -> void:
	if _stage_host != null and is_instance_valid(_stage_host) and _stage_host.has_method("trigger_ink_domain_shift"):
		_stage_host.call("trigger_ink_domain_shift", focus_pos, light_color, duration, 0.86)
	if _domain_tween != null and _domain_tween.is_valid():
		_domain_tween.kill()
	_domain_tween = create_tween()
	var safe_dim := clampf(dim_ratio, 0.52, 0.85)
	if _sun != null and _env != null:
		_domain_tween.set_parallel(true)
		_domain_tween.tween_property(_sun, "light_energy", _base_sun_energy * safe_dim, 0.12)
		_domain_tween.tween_property(_env, "ambient_light_energy", _base_ambient_energy * safe_dim, 0.12)
		_domain_tween.tween_property(_env, "ambient_light_color", _base_ambient_color.lerp(light_color, 0.16), 0.12)
		_domain_tween.chain().tween_interval(maxf(0.10, duration - 0.34))
		_domain_tween.chain().set_parallel(true)
		_domain_tween.tween_property(_sun, "light_energy", _base_sun_energy, 0.22)
		_domain_tween.tween_property(_env, "ambient_light_energy", _base_ambient_energy, 0.22)
		_domain_tween.tween_property(_env, "ambient_light_color", _base_ambient_color, 0.22)

	var omni := OmniLight3D.new()
	omni.light_color = light_color
	omni.light_energy = 1.25
	omni.omni_range = 4.8
	omni.position = focus_pos + Vector3(0, 1.2, 0.35)
	_world.add_child(omni)
	_track(omni)
	var lt := omni.create_tween()
	lt.tween_interval(maxf(0.08, duration - 0.24))
	lt.tween_property(omni, "light_energy", 0.0, 0.22)
	lt.tween_callback(omni.queue_free)


## Anisotropic Directional Spring Camera Punch: snaps along exact strike vector & rebounds with damped harmonic oscillation!
func directional_camera_punch(impact_dir: Vector3, strength := 0.09, zoom_delta := -0.16, duration := 0.30) -> void:
	if _overlay_2d != null and _overlay_2d.has_method("trigger_camera_punch"):
		_overlay_2d.call("trigger_camera_punch", impact_dir, strength, zoom_delta, duration)
		return
	if _camera == null:
		return
	if not _has_cam_rest:
		_cam_rest_pos = _camera.position
		_cam_rest_size = _camera.size
		_has_cam_rest = true
	if _shake_tween != null and _shake_tween.is_valid():
		_shake_tween.kill()

	var right: Vector3 = _camera.global_basis.x
	var up: Vector3 = _camera.global_basis.y
	var dir_n: Vector3 = impact_dir.normalized() if impact_dir.length_squared() > 0.001 else (right + up * 0.35).normalized()
	var sx: float = dir_n.dot(right)
	var sy: float = dir_n.dot(up)
	if absf(sx) < 0.15 and absf(sy) < 0.15:
		sx = 0.85
		sy = -0.45
	var punch_vec: Vector3 = (right * sx + up * sy).normalized() * strength
	var clamped_zoom: float = clampf(zoom_delta, -0.28, 0.0)

	_shake_tween = create_tween()
	if clamped_zoom != 0.0:
		_shake_tween.tween_property(_camera, "size", maxf(4.55, _cam_rest_size + clamped_zoom), 0.055).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	# 1. Sharp 26ms impact snap along strike vector
	_shake_tween.parallel().tween_property(_camera, "position", _cam_rest_pos + punch_vec, 0.026).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	# 2. Damped harmonic spring rebound (3 crisp diminishing oscillations)
	_shake_tween.tween_property(_camera, "position", _cam_rest_pos - punch_vec * 0.68, 0.036).set_trans(Tween.TRANS_SINE)
	_shake_tween.tween_property(_camera, "position", _cam_rest_pos + punch_vec * 0.38, 0.038).set_trans(Tween.TRANS_SINE)
	_shake_tween.tween_property(_camera, "position", _cam_rest_pos - punch_vec * 0.16, 0.040).set_trans(Tween.TRANS_SINE)
	_shake_tween.tween_property(_camera, "position", _cam_rest_pos, 0.052).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if clamped_zoom != 0.0:
		_shake_tween.tween_interval(maxf(0.02, duration - 0.22))
		_shake_tween.tween_property(_camera, "size", _cam_rest_size, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_shake_tween.tween_callback(func() -> void:
		if _camera != null:
			_camera.position = _cam_rest_pos
			_camera.size = _cam_rest_size
		_has_cam_rest = false
	)


func pulse_camera(strength := 0.07, zoom_delta := -0.18, duration := 0.32) -> void:
	directional_camera_punch(Vector3(1.0, -0.35, 0.0), strength, zoom_delta, duration)


func spawn_sword_array(center: Vector3, radius: float, col_a: Color, col_b: Color, duration := 0.95) -> void:
	var clamped_r := minf(radius, 1.35)
	var plane := PlaneMesh.new()
	plane.size = Vector2(clamped_r * 2.0, clamped_r * 2.0)
	var mat := ShaderMaterial.new()
	mat.shader = _array_shader
	mat.set_shader_parameter("primary_color", col_a)
	mat.set_shader_parameter("secondary_color", col_b)
	mat.set_shader_parameter("phase", 0.0)
	mat.set_shader_parameter("intensity", 0.0)

	var inst := MeshInstance3D.new()
	inst.mesh = plane
	inst.material_override = mat
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	inst.position = Vector3(center.x, 0.042, center.z)
	inst.scale = Vector3(0.3, 1.0, 0.3)
	_world.add_child(inst)
	_track(inst)

	spawn_combat_point_light(center + Vector3(0.0, 0.55, 0.0), col_a.lerp(col_b, 0.4), 2.1, 4.6, duration * 0.85)
	spawn_qi_shockwave_ring(center, col_a, 1.55, 0.34)
	var tw := inst.create_tween().set_parallel(true)
	tw.tween_property(inst, "scale", Vector3.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(v: float) -> void:
		if is_instance_valid(mat): mat.set_shader_parameter("phase", v * 2.2)
	, 0.0, duration, duration)
	var ftw := inst.create_tween()
	ftw.tween_method(func(v: float) -> void:
		if is_instance_valid(mat): mat.set_shader_parameter("intensity", v)
	, 0.0, 0.95, 0.14)
	ftw.tween_interval(maxf(0.08, duration - 0.36))
	ftw.tween_method(func(v: float) -> void:
		if is_instance_valid(mat): mat.set_shader_parameter("intensity", v)
	, 0.95, 0.0, 0.22)
	ftw.tween_callback(inst.queue_free)


func spawn_snowflake_sigil(center: Vector3, radius: float, duration := 0.90) -> void:
	var clamped_r := minf(radius, 1.28)
	var plane := PlaneMesh.new()
	plane.size = Vector2(clamped_r * 2.0, clamped_r * 2.0)
	var mat := ShaderMaterial.new()
	mat.shader = _snowflake_shader
	mat.set_shader_parameter("phase", 0.0)
	mat.set_shader_parameter("intensity", 0.0)

	var inst := MeshInstance3D.new()
	inst.mesh = plane
	inst.material_override = mat
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	inst.position = Vector3(center.x, 0.044, center.z)
	inst.scale = Vector3(0.3, 1.0, 0.3)
	_world.add_child(inst)
	_track(inst)

	spawn_combat_point_light(center + Vector3(0.0, 0.65, 0.0), Color("#7ef4ff"), 2.35, 4.8, duration * 0.85)
	spawn_qi_shockwave_ring(center, Color("#8ef6ff"), 1.65, 0.34)
	var tw := inst.create_tween().set_parallel(true)
	tw.tween_property(inst, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(v: float) -> void:
		if is_instance_valid(mat): mat.set_shader_parameter("phase", v * 1.6)
	, 0.0, duration, duration)
	var ftw := inst.create_tween()
	ftw.tween_method(func(v: float) -> void:
		if is_instance_valid(mat): mat.set_shader_parameter("intensity", v)
	, 0.0, 0.92, 0.12)
	ftw.tween_interval(maxf(0.08, duration - 0.34))
	ftw.tween_method(func(v: float) -> void:
		if is_instance_valid(mat): mat.set_shader_parameter("intensity", v)
	, 0.92, 0.0, 0.22)
	ftw.tween_callback(inst.queue_free)


func spawn_compact_ground_crack(center: Vector3, radius := 1.25) -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(radius * 2.0, radius * 2.0)
	var cmat := ShaderMaterial.new()
	cmat.shader = _earth_crack_shader
	cmat.set_shader_parameter("phase", 0.0)
	cmat.set_shader_parameter("intensity", 0.95)
	var crater := MeshInstance3D.new()
	crater.mesh = plane
	crater.material_override = cmat
	crater.position = Vector3(center.x, 0.042, center.z)
	crater.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(crater)
	_track(crater)
	var ctw := crater.create_tween().set_parallel(true)
	ctw.tween_method(func(v: float) -> void:
		if is_instance_valid(cmat): cmat.set_shader_parameter("phase", v)
	, 0.0, 1.0, 0.36)
	ctw.tween_method(func(v: float) -> void:
		if is_instance_valid(cmat): cmat.set_shader_parameter("intensity", v)
	, 0.95, 0.0, 0.55).set_delay(0.14)
	ctw.chain().tween_callback(crater.queue_free)


func spawn_low_ice_crystals(origin: Vector3, target: Vector3, count := 3) -> void:
	var spire_mesh := CylinderMesh.new()
	spire_mesh.top_radius = 0.015
	spire_mesh.bottom_radius = 0.11
	spire_mesh.height = 0.58
	spire_mesh.radial_segments = 6

	for i in count:
		var t := float(i + 1) / float(count)
		var pt := origin.lerp(target, t)
		var mat := ShaderMaterial.new()
		mat.shader = _glow_shader
		mat.set_shader_parameter("glow_color", Color("#64e8ff").lerp(Color.WHITE, 0.35))
		mat.set_shader_parameter("energy", 1.25)

		var spire := MeshInstance3D.new()
		spire.mesh = spire_mesh
		spire.material_override = mat
		spire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spire.position = Vector3(pt.x, -0.25, pt.z + 0.18)
		spire.rotation = Vector3(0.12, float(i) * 0.8, -0.14)
		spire.scale = Vector3.ONE * 0.2
		_world.add_child(spire)
		_track(spire)

		var tw := spire.create_tween()
		tw.tween_interval(float(i) * 0.04)
		tw.set_parallel(true)
		tw.tween_property(spire, "position:y", 0.24, 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(spire, "scale", Vector3.ONE, 0.10)
		tw.chain().tween_interval(0.22)
		tw.chain().tween_method(func(e: float) -> void:
			if is_instance_valid(mat): mat.set_shader_parameter("energy", e)
		, 1.25, 0.0, 0.18)
		tw.chain().tween_callback(spire.queue_free)


func spawn_sky_pillar(target_pos: Vector3, color: Color, with_lightning := true, duration := 0.52) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.22
	cyl.bottom_radius = 0.30
	cyl.height = 7.0
	cyl.radial_segments = 12
	var mat := ShaderMaterial.new()
	mat.shader = _beam_shader
	mat.set_shader_parameter("beam_color", color)
	mat.set_shader_parameter("strength", 1.35)

	var pillar := MeshInstance3D.new()
	pillar.mesh = cyl
	pillar.material_override = mat
	pillar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pillar.position = Vector3(target_pos.x, 3.5, target_pos.z)
	pillar.scale = Vector3(0.1, 1.0, 0.1)
	_world.add_child(pillar)
	_track(pillar)

	spawn_heavy_crush(target_pos, color, 0.85)
	spawn_combat_point_light(target_pos + Vector3(0.0, 1.4, 0.25), color.lightened(0.28), 3.4, 6.2, duration)
	if with_lightning:
		for bolt_i in 2:
			_spawn_lightning_bolt(target_pos, color, float(bolt_i) * 2.4)

	var tw := pillar.create_tween()
	tw.tween_property(pillar, "scale", Vector3(1.0, 1.0, 1.0), 0.07).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.set_parallel(true)
	tw.tween_property(pillar, "scale", Vector3(0.05, 1.0, 0.05), duration - 0.07).set_delay(0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_method(func(s: float) -> void:
		if is_instance_valid(mat): mat.set_shader_parameter("strength", s)
	, 1.35, 0.0, duration)
	tw.chain().tween_callback(pillar.queue_free)


func _spawn_lightning_bolt(target_pos: Vector3, color: Color, seed_angle: float) -> void:
	var imm := ImmediateMesh.new()
	var mat := ShaderMaterial.new()
	mat.shader = _glow_shader
	mat.set_shader_parameter("glow_color", Color.WHITE.lerp(color, 0.4))
	mat.set_shader_parameter("energy", 1.8)

	imm.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var cur := target_pos + Vector3(cos(seed_angle) * 0.35, 6.6, sin(seed_angle) * 0.35)
	var segs := 9
	for i in range(segs + 1):
		var t := float(i) / float(segs)
		var jitter := Vector3(sin(seed_angle * 3.1 + float(i) * 2.7) * 0.24, 0.0, cos(seed_angle * 2.3 + float(i) * 3.5) * 0.18) * (1.0 - t)
		var pt := cur.lerp(target_pos + Vector3(0, 0.1, 0), t) + jitter
		var w := 0.06 * (1.15 - t * 0.5)
		imm.surface_add_vertex(pt + Vector3(-w, 0, 0))
		imm.surface_add_vertex(pt + Vector3(w, 0, 0))
	imm.surface_end()

	var inst := MeshInstance3D.new()
	inst.mesh = imm
	inst.material_override = mat
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(inst)
	_track(inst)
	var tw := inst.create_tween()
	tw.tween_method(func(e: float) -> void:
		if is_instance_valid(mat): mat.set_shader_parameter("energy", e)
	, 1.8, 0.0, 0.24)
	tw.tween_callback(inst.queue_free)


func play_shield_shatter_burst(world_pos: Vector3, accent_col := Color("#ffd66b")) -> void:
	if _world == null or not is_inside_tree():
		return
	var mid_p := world_pos + Vector3(0.0, 0.72, 0.0)
	spawn_qi_shockwave_ring(world_pos, accent_col, 2.25, 0.44)
	spawn_xuan_ink_bloom(world_pos, accent_col, 2.15, 0.58, 8)
	spawn_impact_flash_and_sparks_3d(mid_p, Vector3.UP, accent_col, 1.45, true)
	spawn_combat_point_light(mid_p + Vector3(0.0, 0.3, 0.2), accent_col.lightened(0.25), 3.6, 5.8, 0.36)
	directional_camera_punch(Vector3(0.85, -0.45, 0.0), 0.14, -0.18, 0.34)


## Layered Xuan-paper ink-wash diffusion (`宣纸晕墨扩散` + drifting sumi-ink & qi petals)
func spawn_xuan_ink_bloom(ground_pos: Vector3, accent_col: Color, radius := 1.85, duration := 0.62, petal_count := 6) -> void:
	if _world == null or _xuan_ink_bloom_shader == null:
		return
	var pscale := float(SettingsStore.graphics_profile().get("particle_scale", 1.0))
	if pscale <= 0.15:
		return
	# 1. Grounded Xuan-paper ink-wash diffusion pool (capillary pigment rim + qi highlight)
	var plane := PlaneMesh.new()
	plane.size = Vector2(radius * 2.0, radius * 2.0)
	var imat := ShaderMaterial.new()
	imat.shader = _xuan_ink_bloom_shader
	imat.set_shader_parameter("ink_tint", Color(0.08, 0.11, 0.14, 1.0).lerp(accent_col.darkened(0.55), 0.38))
	imat.set_shader_parameter("rim_qi_color", accent_col.lightened(0.18))
	imat.set_shader_parameter("prog", 0.08)
	imat.set_shader_parameter("opacity", 0.88)
	var bloom_inst := MeshInstance3D.new()
	bloom_inst.mesh = plane
	bloom_inst.material_override = imat
	bloom_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bloom_inst.position = Vector3(ground_pos.x, 0.038, ground_pos.z)
	_world.add_child(bloom_inst)
	_track(bloom_inst)
	var btw := bloom_inst.create_tween()
	btw.tween_method(func(p: float) -> void:
		if is_instance_valid(imat):
			imat.set_shader_parameter("prog", p)
	, 0.06, 1.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	btw.tween_callback(bloom_inst.queue_free)

	# 2. Ascending layered ink-mist & qi-petal flakes (`墨瓣散韵`)
	var eff_n := clampi(int(round(float(petal_count) * pscale)), 2, 12)
	if _fleck_quad == null:
		_fleck_quad = QuadMesh.new()
		_fleck_quad.size = Vector2(0.14, 0.075)
	for i in eff_n:
		var ang := float(i) * (TAU / float(maxi(1, eff_n))) + 0.35
		var r0 := 0.28 + float(i % 3) * 0.22 * (radius / 1.85)
		var is_ink := (i % 3 == 0)
		var p_col := Color(0.06, 0.08, 0.11, 0.84) if is_ink else Color(accent_col.r, accent_col.g, accent_col.b, 0.88)
		var pmat := StandardMaterial3D.new()
		pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		pmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		pmat.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
		pmat.albedo_color = p_col
		var pnode := MeshInstance3D.new()
		pnode.mesh = _fleck_quad
		pnode.material_override = pmat
		pnode.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var start_p := ground_pos + Vector3(cos(ang) * r0, 0.18 + float(i % 3) * 0.16, sin(ang) * r0)
		pnode.position = start_p
		pnode.rotation = Vector3(0.45, ang, float(i) * 0.7)
		var p_scale := (0.85 + float(i % 3) * 0.35) * (1.25 if is_ink else 1.0)
		pnode.scale = Vector3.ONE * p_scale
		_world.add_child(pnode)
		_track(pnode)
		var swirl_end := start_p + Vector3(cos(ang + 0.85) * (0.72 * radius * 0.55), 0.72 + float(i % 4) * 0.26, sin(ang + 0.85) * (0.72 * radius * 0.55))
		var ptw := pnode.create_tween().set_parallel(true)
		ptw.tween_method(func(u: float) -> void:
			if not is_instance_valid(pnode):
				return
			pnode.position = start_p.lerp(swirl_end, ease(u, 0.48))
			pnode.rotation.z = float(i) * 0.7 + u * 4.8 * (1.0 if i % 2 == 0 else -1.0)
			if is_instance_valid(pmat):
				pmat.albedo_color.a = p_col.a * (1.0 - pow(u, 1.5))
		, 0.0, 1.0, duration * (0.88 + float(i % 3) * 0.14))
		ptw.chain().tween_callback(pnode.queue_free)
