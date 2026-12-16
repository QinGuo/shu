shader_type canvas_item;

uniform sampler2D normal_tex : filter_linear, repeat_disable;
uniform bool has_normal_map = false;
uniform vec4 region_uv = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool flip_h = false;
uniform vec2 key_dir = vec2(-0.52, -0.58);
uniform vec4 rim_color : source_color = vec4(1.0, 0.90, 0.68, 0.46);
uniform float relief_strength : hint_range(0.0, 1.6) = 0.85;

// Scheme C+D uniforms: zone-adaptive environment, dynamic sword-qi/park point light,
// anatomical multi-plane Z-parallax & living idle breathing + breeze.
uniform vec4 env_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float canopy_shade : hint_range(0.55, 1.15) = 1.0;
uniform vec4 bounce_color : source_color = vec4(0.30, 0.84, 0.98, 0.0);
uniform vec3 point_light_local = vec3(0.5, 0.4, 0.0);
uniform vec4 point_light_color : source_color = vec4(0.48, 0.92, 1.0, 1.0);
uniform float breath_time = 0.0;
uniform float idle_weight : hint_range(0.0, 1.2) = 1.0;
uniform float wind_strength : hint_range(0.0, 1.2) = 0.35;
uniform float parallax_shift : hint_range(-1.0, 1.0) = 0.0;
uniform float hair_inertia : hint_range(-1.5, 1.5) = 0.0;

vec2 clamp_uv(vec2 raw_uv) {
	vec2 mn = region_uv.xy + region_uv.zw * 0.002;
	vec2 mx = region_uv.xy + region_uv.zw * 0.998;
	return clamp(raw_uv, mn, mx);
}

float clean_lum_of(vec4 c) {
	float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	float ink_m = clamp((0.24 - l) / 0.16, 0.0, 1.0);
	return mix(l, 0.40, ink_m) * step(0.25, c.a);
}

void fragment() {
	vec2 lu = clamp((UV - region_uv.xy) / max(region_uv.zw, vec2(0.0001)), vec2(0.0), vec2(1.0));
	float u_c = (lu.x - 0.5) * (flip_h ? -1.0 : 1.0);
	float boot_pin = smoothstep(0.04, 0.16, 1.0 - lu.y);

	float dome_h = cos(clamp(u_c * 2.1, -1.5, 1.5)) * sin(clamp(lu.y, 0.04, 0.96) * 3.14159265) * 0.72;
	if (has_normal_map) {
		dome_h = texture(normal_tex, clamp_uv(UV)).a;
	}

	// Anatomical 3-plane depth stratification: forward blade/arm > torso dome > rear ponytail/hem
	float fore_arm = smoothstep(0.05, 0.35, u_c) * smoothstep(0.20, 0.34, lu.y) * (1.0 - smoothstep(0.72, 0.86, lu.y)) * 0.36;
	float torso_mid = (dome_h - 0.45) * 0.45;
	float rear_tail = -smoothstep(0.05, 0.35, -u_c) * clamp(smoothstep(0.42, 0.10, lu.y) + smoothstep(0.52, 0.90, lu.y) * 0.85, 0.0, 1.0) * 0.34;
	float depth_layer = fore_arm + torso_mid + rear_tail;

	float border_guard = smoothstep(0.01, 0.09, min(min(lu.x, 1.0 - lu.x), min(lu.y, 1.0 - lu.y)));
	float dy_breath = -sin(breath_time * 2.35) * 0.0075 * smoothstep(0.20, 0.82, 1.0 - lu.y) * idle_weight * boot_pin * border_guard;
	float cloth_m = boot_pin * border_guard * smoothstep(0.12, 0.42, abs(u_c)) * clamp(smoothstep(0.40, 0.08, lu.y) + smoothstep(0.48, 0.88, lu.y), 0.0, 1.0);
	float dx_wind = sin(breath_time * 3.4 + lu.y * 5.8) * 0.0065 * wind_strength * cloth_m;
	float dx_para = depth_layer * parallax_shift * 0.013 * boot_pin * border_guard;
	float inertia_mask = boot_pin * border_guard * clamp(smoothstep(0.38, 0.06, lu.y) * 1.15 + smoothstep(0.54, 0.88, lu.y) * 0.85, 0.0, 1.15);
	float dx_inertia = hair_inertia * 0.016 * inertia_mask;
	vec2 s_uv = clamp_uv(UV + vec2(dx_wind - dx_para + dx_inertia, dy_breath) * region_uv.zw);

	vec4 tex = texture(TEXTURE, s_uv);
	if (tex.a < 0.02) {
		COLOR = tex;
	} else {
		vec2 e1 = region_uv.zw * vec2(0.015, 0.012);
		float a_l = texture(TEXTURE, clamp_uv(s_uv - vec2(e1.x, 0.0))).a;
		float a_r = texture(TEXTURE, clamp_uv(s_uv + vec2(e1.x, 0.0))).a;
		float a_u = texture(TEXTURE, clamp_uv(s_uv - vec2(0.0, e1.y))).a;
		float a_d = texture(TEXTURE, clamp_uv(s_uv + vec2(0.0, e1.y))).a;

		vec3 n3;
		if (has_normal_map) {
			vec3 nm = texture(normal_tex, s_uv).rgb * 2.0 - 1.0;
			if (flip_h) {
				nm.x = -nm.x;
			}
			n3 = normalize(vec3(nm.x * relief_strength, -nm.y * relief_strength, max(0.24, nm.z)));
		} else {
			vec2 e2 = region_uv.zw * vec2(0.045, 0.036);
			vec2 e3 = region_uv.zw * vec2(0.090, 0.072);
			float b_l = texture(TEXTURE, clamp_uv(s_uv - vec2(e2.x, 0.0))).a;
			float b_r = texture(TEXTURE, clamp_uv(s_uv + vec2(e2.x, 0.0))).a;
			float b_u = texture(TEXTURE, clamp_uv(s_uv - vec2(0.0, e2.y))).a;
			float b_d = texture(TEXTURE, clamp_uv(s_uv + vec2(0.0, e2.y))).a;

			float c_l = texture(TEXTURE, clamp_uv(s_uv - vec2(e3.x, 0.0))).a;
			float c_r = texture(TEXTURE, clamp_uv(s_uv + vec2(e3.x, 0.0))).a;
			float c_u = texture(TEXTURE, clamp_uv(s_uv - vec2(0.0, e3.y))).a;
			float c_d = texture(TEXTURE, clamp_uv(s_uv + vec2(0.0, e3.y))).a;

			vec2 ef = e1 * 0.55;
			float lum_l = clean_lum_of(texture(TEXTURE, clamp_uv(s_uv - vec2(ef.x, 0.0))));
			float lum_r = clean_lum_of(texture(TEXTURE, clamp_uv(s_uv + vec2(ef.x, 0.0))));
			float lum_u = clean_lum_of(texture(TEXTURE, clamp_uv(s_uv - vec2(0.0, ef.y))));
			float lum_d = clean_lum_of(texture(TEXTURE, clamp_uv(s_uv + vec2(0.0, ef.y))));

			float gx = (a_l - a_r) * 0.50 + (b_l - b_r) * 0.85 + (c_l - c_r) * 0.45 + (lum_l - lum_r) * 0.85;
			float gy = (a_u - a_d) * 0.45 + (b_u - b_d) * 0.72 + (c_u - c_d) * 0.38 + (lum_u - lum_d) * 0.75;
			if (flip_h) {
				gx = -gx;
			}
			n3 = normalize(vec3(gx * relief_strength + sin(u_c * 1.35) * 0.42, gy * relief_strength - 0.18, 0.88));
		}

		// Metallic sword blade vs matte cloth detection (keep dark ink lines untouched)
		float luma = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
		float max_c = max(tex.r, max(tex.g, tex.b));
		float min_c = min(tex.r, min(tex.g, tex.b));
		float sat = (max_c - min_c) / max(0.02, max_c);
		float steel_ice = smoothstep(0.64, 0.90, luma) * (1.0 - smoothstep(0.12, 0.38, sat));
		float gold_brass = smoothstep(0.48, 0.78, luma) * smoothstep(0.35, 0.72, sat) * step(tex.b + 0.10, tex.r);
		float metal_mask = clamp(steel_ice + gold_brass * 0.85, 0.0, 1.0) * smoothstep(0.24, 0.40, luma);

		vec3 l3 = normalize(vec3(key_dir.x, key_dir.y, 0.72));
		float ndl = dot(n3, l3) * 0.5 + 0.5;
		float sculpt = smoothstep(0.18, 0.86, ndl);
		// Scheme G: Anime porcelain-face protection keeps faces luminous while sculpting cloth drapery deeply
		float skin_mask = smoothstep(0.05, 0.18, tex.r - tex.b) * smoothstep(0.42, 0.68, luma) * (1.0 - metal_mask) * smoothstep(0.46, 0.24, lu.y);
		float eff_sculpt = mix(sculpt, smoothstep(0.10, 0.60, ndl) * 0.30 + 0.68, skin_mask * 0.78);
		vec3 shade_col = mix(vec3(0.79, 0.84, 0.94), vec3(1.13, 1.10, 1.04), eff_sculpt);
		float canopy_mix = mix(1.0, canopy_shade, smoothstep(0.90, 0.16, lu.y));
		float boot_ao = smoothstep(1.005, 0.895, lu.y) * 0.24 + 0.76;

		// Upward water-caustic / golden ginkgo bounce light (confined to lower hem)
		float bounce_w = smoothstep(0.56, 0.96, lu.y) * clamp(0.45 + 0.55 * n3.y, 0.15, 1.0) * bounce_color.a * 0.55;
		vec3 gi_add = bounce_color.rgb * bounce_w * (0.35 + 0.65 * tex.rgb);

		float edge_f = clamp(1.0 - min(min(a_l, a_r), min(a_u, a_d)), 0.0, 1.0);
		float fresnel = clamp(1.0 - n3.z, 0.0, 1.0);
		float key_side = clamp(0.5 + 0.5 * dot(n3.xy, normalize(key_dir + vec2(0.0001))), 0.20, 1.0);
		vec3 rim = rim_color.rgb * ((edge_f * 0.42 + pow(fresnel, 2.0) * 0.54) * rim_color.a * key_side * 0.54);

		// Dynamic point-light (sword-qi sparks & park fountain/lamps)
		vec3 pt_add = vec3(0.0);
		if (point_light_local.z > 0.005) {
			vec3 p_vec = vec3((point_light_local.x - lu.x) * 1.15, (point_light_local.y - lu.y) * 1.65, 0.36);
			float p_dist = length(p_vec);
			vec3 p_dir = p_vec / max(0.001, p_dist);
			float p_atten = clamp(1.0 - p_dist * 0.62, 0.0, 1.0) * point_light_local.z;
			float p_ndl = clamp(dot(n3, p_dir) * 0.65 + 0.35, 0.08, 1.0);
			vec3 p_H = normalize(p_dir + vec3(0.0, 0.0, 1.0));
			float p_spec = pow(max(0.0, dot(n3, p_H)), mix(14.0, 38.0, metal_mask)) * mix(0.20, 0.90, metal_mask);
			float pt_side = clamp(0.5 + 0.5 * dot(n3.xy, normalize(p_dir.xy + vec2(0.0001))), 0.0, 1.0);
			float pt_rim = (edge_f * 0.52 + pow(fresnel, 1.8) * 0.48) * pt_side * p_atten * smoothstep(0.14, 0.36, luma);
			pt_add = point_light_color.rgb * (p_atten * (tex.rgb * p_ndl * 0.78 + vec3(p_spec * 0.68)) + vec3(pt_rim * 0.52));
		}

		// Cold-steel blade sweep sheen (strictly on metallic pixels)
		float blade_sweep = smoothstep(0.085, 0.0, abs(fract(lu.x * 0.65 + lu.y * 0.72) - fract(breath_time * 0.24 + parallax_shift * 0.40))) * metal_mask * 0.28;

		vec3 out_rgb = tex.rgb * COLOR.rgb * env_tint.rgb * shade_col * canopy_mix * boot_ao + gi_add + rim + pt_add + vec3(blade_sweep * 0.85, blade_sweep * 0.95, blade_sweep);
		COLOR = vec4(clamp(out_rgb, vec3(0.0), vec3(1.0)), tex.a * COLOR.a);
	}
}
