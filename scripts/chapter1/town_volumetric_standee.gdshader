shader_type spatial;
render_mode unshaded, cull_disabled, depth_prepass_alpha;

uniform sampler2D sprite_tex : source_color, filter_linear, repeat_disable;
uniform sampler2D normal_tex : filter_linear, repeat_disable;
uniform bool has_normal_map = false;
uniform vec4 region_uv = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool flip_h = false;
uniform vec4 env_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.88, 0.68, 0.36);
uniform float rim_dir_x : hint_range(-1.0, 1.0) = -1.0;
uniform float wet_sheen : hint_range(0.0, 1.0) = 0.10;
uniform float ink_contrast : hint_range(0.85, 1.30) = 1.04;
uniform float breath_time = 0.0;
uniform float wind_strength : hint_range(0.0, 1.2) = 0.28;
uniform float canopy_shade : hint_range(0.65, 1.15) = 1.0;
uniform vec4 bounce_color : source_color = vec4(0.95, 0.78, 0.50, 0.0);

varying vec2 v_cell_lu;

vec2 clamp_cell_uv(vec2 raw_uv) {
	vec2 mn = region_uv.xy + region_uv.zw * 0.002;
	vec2 mx = region_uv.xy + region_uv.zw * 0.998;
	return clamp(raw_uv, mn, mx);
}

float samp_alpha(vec2 raw_uv) {
	return texture(sprite_tex, clamp_cell_uv(raw_uv)).a;
}

float samp_clean_lum(vec2 raw_uv) {
	vec4 c = texture(sprite_tex, clamp_cell_uv(raw_uv));
	float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	float ink_m = clamp((0.24 - l) / 0.16, 0.0, 1.0);
	return mix(l, 0.40, ink_m) * step(0.25, c.a);
}

void vertex() {
	vec2 lu = clamp((UV - region_uv.xy) / max(region_uv.zw, vec2(0.0001)), vec2(0.0), vec2(1.0));
	v_cell_lu = lu;
	mat4 facing = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	facing[0].xyz *= length(MODEL_MATRIX[0].xyz);
	facing[1].xyz *= length(MODEL_MATRIX[1].xyz);
	facing[2].xyz *= length(MODEL_MATRIX[2].xyz);
	facing[3].z += 0.03;
	MODELVIEW_MATRIX = facing;
}

void fragment() {
	vec2 lu = v_cell_lu;
	float u_c = (lu.x - 0.5) * (flip_h ? -1.0 : 1.0);
	float boot_pin = smoothstep(0.04, 0.16, 1.0 - lu.y);
	float border_guard = smoothstep(0.01, 0.09, min(min(lu.x, 1.0 - lu.x), min(lu.y, 1.0 - lu.y)));
	float face_clean_mask = smoothstep(0.36, 0.12, lu.y) * smoothstep(0.30, 0.10, abs(lu.x - 0.5));
	float dy_breath = -sin(breath_time * 2.35) * 0.0026 * (1.0 - face_clean_mask * 0.88) * smoothstep(0.22, 0.80, 1.0 - lu.y) * boot_pin * border_guard;
	float cloth_m = boot_pin * border_guard * smoothstep(0.14, 0.44, abs(u_c)) * clamp(smoothstep(0.40, 0.08, lu.y) + smoothstep(0.50, 0.88, lu.y), 0.0, 1.0);
	float dx_wind = sin(breath_time * 3.1 + lu.y * 5.2) * 0.0045 * wind_strength * cloth_m;
	vec2 s_uv = clamp_cell_uv(UV + vec2(dx_wind, dy_breath) * region_uv.zw);

	vec4 tex = texture(sprite_tex, s_uv);
	if (tex.a < 0.02) {
		discard;
	}
	vec2 e1 = region_uv.zw * vec2(0.015, 0.012);
	float a_l = samp_alpha(s_uv - vec2(e1.x, 0.0));
	float a_r = samp_alpha(s_uv + vec2(e1.x, 0.0));
	float a_u = samp_alpha(s_uv - vec2(0.0, e1.y));
	float a_d = samp_alpha(s_uv + vec2(0.0, e1.y));

	vec3 n_local;
	if (has_normal_map) {
		vec4 nm_s = texture(normal_tex, s_uv);
		vec3 nm = nm_s.rgb * 2.0 - 1.0;
		if (flip_h) {
			nm.x = -nm.x;
		}
		n_local = normalize(vec3(nm.x, nm.y * 0.94 + 0.12, max(0.22, nm.z)));
	} else {
		vec2 e2 = region_uv.zw * vec2(0.045, 0.036);
		vec2 e3 = region_uv.zw * vec2(0.092, 0.074);
		float b_l = samp_alpha(s_uv - vec2(e2.x, 0.0));
		float b_r = samp_alpha(s_uv + vec2(e2.x, 0.0));
		float b_u = samp_alpha(s_uv - vec2(0.0, e2.y));
		float b_d = samp_alpha(s_uv + vec2(0.0, e2.y));
		float c_l = samp_alpha(s_uv - vec2(e3.x, 0.0));
		float c_r = samp_alpha(s_uv + vec2(e3.x, 0.0));
		float c_u = samp_alpha(s_uv - vec2(0.0, e3.y));
		float c_d = samp_alpha(s_uv + vec2(0.0, e3.y));
		vec2 ef = e1 * 0.55;
		float lum_l = samp_clean_lum(s_uv - vec2(ef.x, 0.0));
		float lum_r = samp_clean_lum(s_uv + vec2(ef.x, 0.0));
		float lum_u = samp_clean_lum(s_uv - vec2(0.0, ef.y));
		float lum_d = samp_clean_lum(s_uv + vec2(0.0, ef.y));
		float gx = (a_l - a_r) * 0.55 + (b_l - b_r) * 0.85 + (c_l - c_r) * 0.45 + (lum_l - lum_r) * 0.95;
		float gy = (a_d - a_u) * 0.50 + (b_d - b_u) * 0.72 + (c_d - c_u) * 0.38 + (lum_d - lum_u) * 0.85;
		if (flip_h) {
			gx = -gx;
		}
		n_local = normalize(vec3(gx + sin(u_c * 1.4) * 0.42, gy + (0.48 - lu.y) * 0.28, 0.86));
	}

	vec3 col_raw = tex.rgb;
	if (abs(ink_contrast - 1.0) > 0.01) {
		float l_raw = dot(col_raw, vec3(0.299, 0.587, 0.114));
		vec3 sat_b = mix(vec3(l_raw), col_raw, 1.0 + (ink_contrast - 1.0) * 0.45);
		col_raw = clamp((sat_b - vec3(0.46)) * ink_contrast + vec3(0.46), vec3(0.0), vec3(1.0));
	}

	float luma = dot(col_raw, vec3(0.299, 0.587, 0.114));
	float max_c = max(col_raw.r, max(col_raw.g, col_raw.b));
	float min_c = min(col_raw.r, min(col_raw.g, col_raw.b));
	float sat = (max_c - min_c) / max(0.02, max_c);
	float brass_metal = smoothstep(0.46, 0.80, luma) * smoothstep(0.32, 0.72, sat) * step(col_raw.b + 0.10, col_raw.r);

	vec3 key_L = normalize(vec3(-0.48 * sign(-rim_dir_x), 0.54, 0.70));
	float ndl = dot(n_local, key_L) * 0.5 + 0.5;
	float sculpt = smoothstep(0.18, 0.86, ndl);
	float skin_mask = smoothstep(0.05, 0.18, col_raw.r - col_raw.b) * smoothstep(0.40, 0.72, luma) * smoothstep(0.46, 0.18, lu.y);
	float eff_sculpt = mix(sculpt, smoothstep(0.12, 0.62, ndl) * 0.24 + 0.76, max(skin_mask * 0.82, face_clean_mask * 0.70));
	vec3 shade_col = mix(vec3(0.84, 0.88, 0.96), vec3(1.10, 1.08, 1.03), eff_sculpt);
	float canopy_mix = mix(1.0, canopy_shade, smoothstep(0.92, 0.16, lu.y));

	// Grounded boot-sole contact AO + stone/canal warm bounce light onto lower hems & boots.
	float boot_ao = smoothstep(1.005, 0.895, lu.y) * 0.22 + 0.78;
	float ground_bounce = smoothstep(0.98, 0.76, lu.y) * (1.0 - smoothstep(0.76, 0.48, lu.y));
	float edge_factor = clamp(1.0 - min(min(a_l, a_r), min(a_u, a_d)), 0.0, 1.0);
	float fresnel_rim = clamp(1.0 - n_local.z, 0.0, 1.0);
	float side_bias = clamp(0.50 + 0.50 * n_local.x * sign(rim_dir_x), 0.18, 1.0);

	vec3 base = col_raw * env_tint.rgb * shade_col * canopy_mix * boot_ao;
	base += mix(vec3(0.052, 0.048, 0.038), vec3(0.034, 0.058, 0.078), wet_sheen) * ground_bounce;
	base += bounce_color.rgb * bounce_color.a * ground_bounce;
	vec3 sky_hemi = base * mix(vec3(0.035, 0.045, 0.065), vec3(0.060, 0.072, 0.088), n_local.y * 0.5 + 0.5);
	vec3 H = normalize(key_L + vec3(0.0, 0.0, 1.0));
	float spec = pow(max(0.0, dot(n_local, H)), mix(16.0, 42.0, brass_metal)) * mix(0.05, 0.34, brass_metal) * (1.0 - face_clean_mask * 0.72);
	vec3 rim_emit = rim_color.rgb * ((edge_factor * 0.42 + pow(fresnel_rim, 2.0) * 0.54) * rim_color.a * side_bias * 0.56) * (1.0 - face_clean_mask * 0.62);

	ALBEDO = clamp(base + sky_hemi + vec3(spec) * env_tint.rgb + rim_emit, vec3(0.0), vec3(1.0));
	ALPHA = tex.a;
}
