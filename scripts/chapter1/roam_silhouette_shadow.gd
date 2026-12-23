extends Control
## Shared 2D roam silhouette soft shadow (blend_mul sprite silhouette + sole contact AO).
## Used by Century Park, the tea street walk and district residents.

static var _park_shadow_shader: Shader
static var _boot_pad_cache: Dictionary = {}
static var global_shadow_taps: int = 12

var sun_offset: Vector2 = Vector2(16.0, -5.5)
var sun_rot: float = -0.18
var sun_alpha: float = 0.14
var contact_alpha: float = 0.30

var _sil_rect: ColorRect = null
var _sil_mat: ShaderMaterial = null
var _has_sprite: bool = false
var _last_tex_rid_key: String = ""
var _cached_boot_pad: float = 0.0


func set_sun_cast(off: Vector2, rot_rad: float, s_alpha: float, c_alpha: float) -> void:
	if off.distance_squared_to(sun_offset) > 0.04 or absf(rot_rad - sun_rot) > 0.004 or absf(s_alpha - sun_alpha) > 0.004 or absf(c_alpha - contact_alpha) > 0.004:
		sun_offset = off
		sun_rot = rot_rad
		sun_alpha = s_alpha
		contact_alpha = c_alpha
		if not _has_sprite:
			queue_redraw()


func _ensure_silhouette_rect() -> void:
	if _park_shadow_shader == null:
		_park_shadow_shader = Shader.new()
		_park_shadow_shader.code = """
shader_type canvas_item;
render_mode blend_mul;

uniform sampler2D sprite_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_disable;
uniform vec4 region_uv = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool flip_h = false;
uniform vec2 canvas_size = vec2(280.0, 200.0);
uniform float canvas_top = 115.0;
uniform vec2 sprite_size = vec2(110.0, 156.0);
uniform vec2 cast_vec = vec2(52.0, -28.0);
uniform float boot_pad = 0.0;
uniform float air_lift_px = 0.0;
uniform float penumbra_softness = 1.0;
uniform float canopy_occ = 0.0;
uniform float cast_opacity = 0.72;
uniform float contact_opacity = 0.76;
uniform vec3 shadow_mul_rgb = vec3(0.54, 0.62, 0.72);
uniform float wind_time = 0.0;
uniform float wind_strength = 0.35;
uniform int shadow_taps = 12;

float samp_sprite_a(vec2 lu) {
	if (lu.x < 0.0 || lu.x > 1.0 || lu.y < 0.0 || lu.y > 1.0) {
		return 0.0;
	}
	float sx = flip_h ? (1.0 - lu.x) : lu.x;
	vec2 uv = region_uv.xy + vec2(clamp(sx, 0.002, 0.998), clamp(lu.y, 0.002, 0.998)) * region_uv.zw;
	return texture(sprite_tex, uv).a;
}

void fragment() {
	vec2 p_px = vec2((UV.x - 0.5) * canvas_size.x, UV.y * canvas_size.y - canvas_top);
	float lift_frac = clamp(air_lift_px / max(24.0, sprite_size.y), 0.0, 0.55);
	vec2 lift_off = cast_vec * (lift_frac * 0.92);
	float lift_scale = clamp(1.0 - lift_frac * 0.22, 0.65, 1.0);
	float denom_y = (abs(cast_vec.y) > 4.0) ? cast_vec.y : -28.0;
	float h_frac = (p_px.y - lift_off.y) / denom_y;

	float cast_mask = 0.0;
	float umbra = 0.0;
	if (h_frac >= -0.04 && h_frac <= 1.08) {
		float h_clamped = clamp(h_frac, 0.0, 1.0);
		float sway_px = sin(wind_time * 3.4 + h_frac * 4.2) * (1.2 + 2.4 * wind_strength) * h_clamped;
		float x_rel = (p_px.x - lift_off.x - cast_vec.x * h_frac - sway_px) / max(12.0, sprite_size.x * lift_scale);
		vec2 lu = vec2(0.5 + x_rel, (1.0 - boot_pad) - h_frac * (1.0 - boot_pad));
		if (lu.x >= -0.06 && lu.x <= 1.06 && lu.y >= -0.04 && lu.y <= 1.04) {
			float eff_soft = penumbra_softness * (1.0 + canopy_occ * 0.85);
			float blur_r = 0.0012 + pow(h_clamped, 1.15) * 0.024 * eff_soft + lift_frac * 0.020 * eff_soft;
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
				vec2 off = vec2(cos(theta), sin(theta)) * (r_i * blur_uv);
				float w = exp(-r_i * r_i * 1.35);
				acc += samp_sprite_a(lu + off) * w;
				w_sum += w;
			}
			float occ = acc / max(0.001, w_sum);
			if (occ > 0.02) {
				umbra = smoothstep(0.36, 0.78, occ);
				float penumbra = smoothstep(0.03, 0.68, occ);
				float shape_m = mix(penumbra * 0.92, umbra, 0.36);
				float dist_fade = mix(1.0, 0.68, pow(h_clamped, 1.25));
				float air_fade = clamp(1.0 - lift_frac * 0.65, 0.28, 1.0);
				float env_vis = 1.0 - canopy_occ * 0.68;
				cast_mask = shape_m * cast_opacity * dist_fade * air_fade * env_vis;
			}
		}
	}

	// Sprite-driven boot-sole contact AO + soft ambient skirt
	float boot_ground = clamp(1.0 - air_lift_px / 14.0, 0.0, 1.0);
	float su = 0.5 + p_px.x / max(12.0, sprite_size.x);
	float sole_base = 1.0 - boot_pad;
	float s_occ = samp_sprite_a(vec2(su, sole_base - 0.008)) * 0.32
		+ samp_sprite_a(vec2(su, sole_base - 0.028)) * 0.28
		+ samp_sprite_a(vec2(su, sole_base - 0.052)) * 0.22
		+ samp_sprite_a(vec2(su, sole_base - 0.078)) * 0.18;
	float sole_ao = smoothstep(0.16, 0.66, s_occ) * smoothstep(5.5, 0.0, abs(p_px.y)) * boot_ground;

	vec2 c_dir = normalize(cast_vec + vec2(0.001, -0.001));
	vec2 b_off = c_dir * (4.0 + lift_frac * 10.0);
	float rx = sprite_size.x * 0.36 * (1.0 + lift_frac * 0.45);
	float ry = 11.0 * (1.0 + lift_frac * 0.45);
	vec2 d_b = (p_px - b_off) / vec2(max(10.0, rx), max(5.0, ry));
	float body_ao = smoothstep(1.0, 0.04, dot(d_b, d_b)) * 0.48 * clamp(1.0 - lift_frac * 0.45, 0.25, 1.0);
	float contact_mask = max(body_ao, sole_ao * 0.95) * contact_opacity;

	float final_mask = clamp(max(cast_mask, contact_mask), 0.0, 0.88);
	if (final_mask < 0.004) {
		COLOR = vec4(1.0);
	} else {
		vec3 pen_rgb = clamp(shadow_mul_rgb * vec3(0.96, 1.01, 1.07), vec3(0.25), vec3(0.92));
		vec3 umb_rgb = clamp(shadow_mul_rgb * 0.80, vec3(0.18), vec3(0.85));
		vec3 sole_rgb = clamp(shadow_mul_rgb * 0.56, vec3(0.14), vec3(0.75));
		vec3 eff_mul = mix(pen_rgb, umb_rgb, umbra);
		eff_mul = mix(eff_mul, sole_rgb, clamp(sole_ao * 0.85, 0.0, 1.0));
		COLOR = vec4(mix(vec3(1.0), eff_mul, final_mask), 1.0);
	}
}
"""
	if _sil_rect == null:
		_sil_mat = ShaderMaterial.new()
		_sil_mat.shader = _park_shadow_shader
		_sil_rect = ColorRect.new()
		_sil_rect.name = "ParkSilhouetteShadowRect"
		_sil_rect.color = Color.WHITE
		_sil_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sil_rect.material = _sil_mat
		add_child(_sil_rect)


static func _compute_boot_pad(base_tex: Texture2D, region_px: Rect2) -> float:
	if base_tex == null:
		return 0.0
	var key := "%d_%d_%d_%d_%d" % [base_tex.get_rid().get_id(), int(region_px.position.x), int(region_px.position.y), int(region_px.size.x), int(region_px.size.y)]
	if _boot_pad_cache.has(key):
		return float(_boot_pad_cache[key])
	var pad := 0.0
	var img := base_tex.get_image()
	if img != null and region_px.size.x > 4.0 and region_px.size.y > 4.0:
		if img.is_compressed():
			img.decompress()
		var x0 := clampi(int(region_px.position.x), 0, img.get_width() - 1)
		var x1 := clampi(int(region_px.position.x + region_px.size.x) - 1, x0, img.get_width() - 1)
		var y0 := clampi(int(region_px.position.y), 0, img.get_height() - 1)
		var y1 := clampi(int(region_px.position.y + region_px.size.y) - 1, y0, img.get_height() - 1)
		var max_opaque_y := y1
		var found := false
		var min_scan := maxi(y0, y1 - int(region_px.size.y * 0.22))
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


func sync_silhouette(
	tex: Texture2D,
	vis_size: Vector2,
	is_flipped: bool,
	foot_off_y: float,
	air_lift_px: float,
	cast_vec: Vector2,
	cast_op: float,
	cont_op: float,
	mul_rgb: Color,
	softness: float,
	canopy_occ: float,
	w_time: float,
	w_str: float
) -> void:
	if tex == null:
		_clear_silhouette()
		return
	var base_tex: Texture2D = tex
	var region_uv := Vector4(0.0, 0.0, 1.0, 1.0)
	var region_px := Rect2(Vector2.ZERO, tex.get_size())
	if tex is AtlasTexture:
		var atl := tex as AtlasTexture
		if atl.atlas != null:
			base_tex = atl.atlas
			var aw := maxf(1.0, float(base_tex.get_width()))
			var ah := maxf(1.0, float(base_tex.get_height()))
			region_px = atl.region
			region_uv = Vector4(region_px.position.x / aw, region_px.position.y / ah, region_px.size.x / aw, region_px.size.y / ah)
	var tkey := "%d_%d_%d_%d_%d" % [base_tex.get_rid().get_id(), int(region_px.position.x), int(region_px.position.y), int(region_px.size.x), int(region_px.size.y)]
	if tkey != _last_tex_rid_key:
		_last_tex_rid_key = tkey
		_cached_boot_pad = _compute_boot_pad(base_tex, region_px)
	sync_silhouette_region(base_tex, region_uv, vis_size, is_flipped, _cached_boot_pad, foot_off_y, air_lift_px, cast_vec, cast_op, cont_op, mul_rgb, softness, canopy_occ, w_time, w_str)


func sync_silhouette_region(
	base_tex: Texture2D,
	region_uv: Vector4,
	vis_size: Vector2,
	is_flipped: bool,
	boot_pad: float,
	foot_off_y: float,
	air_lift_px: float,
	cast_vec: Vector2,
	cast_op: float,
	cont_op: float,
	mul_rgb: Color,
	softness: float,
	canopy_occ: float,
	w_time: float,
	w_str: float
) -> void:
	if base_tex == null:
		_clear_silhouette()
		return
	_ensure_silhouette_rect()
	var bp := boot_pad
	if bp < 0.0:
		var aw := maxf(1.0, float(base_tex.get_width()))
		var ah := maxf(1.0, float(base_tex.get_height()))
		bp = _compute_boot_pad(base_tex, Rect2(region_uv.x * aw, region_uv.y * ah, region_uv.z * aw, region_uv.w * ah))

	var canvas_w := maxf(240.0, vis_size.x + absf(cast_vec.x) * 2.0 + 96.0)
	var canvas_top := maxf(96.0, maxf(0.0, -cast_vec.y) + 64.0)
	var canvas_bot := maxf(54.0, maxf(0.0, cast_vec.y) + 64.0) + air_lift_px * 0.6
	var canvas_h := canvas_top + canvas_bot
	_sil_rect.visible = true
	_sil_rect.size = Vector2(canvas_w, canvas_h)
	_sil_rect.position = Vector2(size.x * 0.5 - canvas_w * 0.5, size.y * 0.5 + 2.0 + foot_off_y - canvas_top)

	_sil_mat.set_shader_parameter("sprite_tex", base_tex)
	_sil_mat.set_shader_parameter("region_uv", region_uv)
	_sil_mat.set_shader_parameter("flip_h", is_flipped)
	_sil_mat.set_shader_parameter("canvas_size", Vector2(canvas_w, canvas_h))
	_sil_mat.set_shader_parameter("canvas_top", canvas_top)
	_sil_mat.set_shader_parameter("sprite_size", vis_size)
	_sil_mat.set_shader_parameter("cast_vec", cast_vec)
	_sil_mat.set_shader_parameter("boot_pad", bp)
	_sil_mat.set_shader_parameter("air_lift_px", air_lift_px)
	_sil_mat.set_shader_parameter("penumbra_softness", softness)
	_sil_mat.set_shader_parameter("canopy_occ", canopy_occ)
	_sil_mat.set_shader_parameter("cast_opacity", cast_op)
	_sil_mat.set_shader_parameter("contact_opacity", cont_op)
	_sil_mat.set_shader_parameter("shadow_mul_rgb", Vector3(mul_rgb.r, mul_rgb.g, mul_rgb.b))
	_sil_mat.set_shader_parameter("wind_time", w_time)
	_sil_mat.set_shader_parameter("wind_strength", w_str)
	_sil_mat.set_shader_parameter("shadow_taps", global_shadow_taps)

	if not _has_sprite:
		_has_sprite = true
		queue_redraw()


func has_silhouette() -> bool:
	return _has_sprite


func _clear_silhouette() -> void:
	if _has_sprite:
		_has_sprite = false
		if _sil_rect != null:
			_sil_rect.visible = false
		queue_redraw()


func _draw() -> void:
	if _has_sprite:
		return
	var ry := size.y / maxf(1.0, size.x)
	# Fallback angled sun-cast directional shadow + tight boot-sole contact AO core.
	if sun_alpha > 0.005:
		draw_set_transform(Vector2(size.x * 0.5, size.y * 0.5) + sun_offset, sun_rot, Vector2(1.12, ry * 0.85))
		draw_circle(Vector2.ZERO, size.x * 0.44, Color(0.05, 0.09, 0.08, sun_alpha))
	draw_set_transform(Vector2(size.x * 0.5, size.y * 0.5), 0.0, Vector2(1.0, ry))
	draw_circle(Vector2.ZERO, size.x * 0.5, Color(0.04, 0.07, 0.06, contact_alpha))
