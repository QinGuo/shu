shader_type canvas_item;

uniform sampler2D occ_mask : filter_linear, repeat_disable;
uniform int occ_mode = 0; // 0 = 2.5D Y-sort depth band slice; 1 = 3D dynamic multi-actor capsule test
uniform vec2 band_uv_range = vec2(0.0, 1.01);
uniform vec4 player_uv_box = vec4(0.0, 0.0, 0.0, 0.0); // center_u, foot_v, half_w_u, height_v
uniform int actor_count = 0;
uniform vec4 actor_capsules[12]; // center_u, foot_v, half_w_u, top_v

uniform vec4 modulate_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec3 mood_tint = vec3(1.0, 1.0, 1.0);
uniform float sunset_warmth : hint_range(0.0, 1.0) = 0.0;
uniform float night_glow : hint_range(0.0, 1.0) = 0.0;
uniform float combat_dof_blur : hint_range(0.0, 1.2) = 0.0;
uniform vec2 focus_uv = vec2(0.5, 0.55);

uniform float u_time = 0.0;
uniform float fg_sway_strength : hint_range(0.0, 1.0) = 0.0;
uniform float blast_wind_x = 0.0;
uniform float lantern_flicker : hint_range(0.0, 1.2) = 0.0;
uniform float arena_focus : hint_range(0.0, 1.0) = 0.0;
uniform vec3 haze_color = vec3(0.75, 0.85, 0.92);
uniform vec2 spell_light_uv = vec2(0.5, 0.55);
uniform vec3 spell_light_col = vec3(0.5, 0.9, 1.0);
uniform float spell_light_energy = 0.0;
uniform float cloud_shadow_strength : hint_range(0.0, 1.0) = 0.0;
uniform float ink_domain_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec3 ink_domain_col = vec3(0.45, 0.94, 0.86);
uniform float impact_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec2 impact_uv = vec2(0.5, 0.52);

float _eval_cloud_band(vec2 p_uv, float t) {
	float drift = t * 0.058;
	float w1 = sin((p_uv.x * 3.1 + p_uv.y * 1.9) - drift * 1.25);
	float w2 = sin((p_uv.x * 1.7 - p_uv.y * 2.6) - drift * 0.85 + 1.4);
	float w3 = cos((p_uv.x * 4.8 + p_uv.y * 3.4) - drift * 1.75);
	return smoothstep(-0.18, 0.72, w1 * 0.48 + w2 * 0.34 + w3 * 0.18);
}

float _capsule_weight(vec2 uv, float cx, float foot_v, float hw, float top_v) {
	float du = abs(uv.x - cx) / max(0.001, hw);
	float v_top = top_v - 0.014;
	float v_bot = foot_v + 0.012;
	float hor = 1.0 - smoothstep(0.68, 1.10, du);
	float ver = smoothstep(v_top - 0.016, v_top + 0.012, uv.y) * (1.0 - smoothstep(v_bot - 0.012, v_bot + 0.016, uv.y));
	return clamp(hor * ver, 0.0, 1.0);
}

void fragment() {
	vec2 s_uv = UV;
	if ((fg_sway_strength > 0.01 || abs(blast_wind_x) > 0.005) && occ_mode == 1) {
		vec4 occ0 = texture(occ_mask, UV);
		float est_base_v = occ0.g;
		if (occ0.r <= 0.015) {
			float gl = texture(occ_mask, clamp(UV - vec2(0.0022, 0.0), vec2(0.001), vec2(0.999))).g;
			float gr = texture(occ_mask, clamp(UV + vec2(0.0022, 0.0), vec2(0.001), vec2(0.999))).g;
			est_base_v = max(gl, gr);
		}
		float sway_h = (est_base_v > 0.01) ? smoothstep(0.0, 0.22, est_base_v - UV.y) : 0.0;
		float sway_dx = (sin(u_time * 1.85 + UV.y * 8.0 + UV.x * 4.5) * 0.0018 * fg_sway_strength + blast_wind_x * 0.0062) * sway_h;
		s_uv = clamp(UV + vec2(sway_dx, 0.0), vec2(0.001), vec2(0.999));
	}
	vec4 occ = texture(occ_mask, s_uv);
	float mask_a = occ.r;
	float prop_base_v = occ.g;
	float peek_allow = occ.b;

	if (mask_a < 0.015) {
		discard;
	}

	if (occ_mode == 0) {
		if (prop_base_v < band_uv_range.x || prop_base_v >= band_uv_range.y) {
			discard;
		}
		if (player_uv_box.w > 0.001 && player_uv_box.y < prop_base_v - 0.006) {
			float pw = _capsule_weight(s_uv, player_uv_box.x, player_uv_box.y, player_uv_box.z, player_uv_box.y - player_uv_box.w);
			mask_a *= (1.0 - 0.22 * peek_allow * pw);
		}
	} else {
		float front_suppress = 0.0;
		float behind_peek = 0.0;
		for (int i = 0; i < 12; i++) {
			if (i >= actor_count) {
				break;
			}
			vec4 cap = actor_capsules[i];
			if (cap.z <= 0.0005) {
				continue;
			}
			float cw = _capsule_weight(s_uv, cap.x, cap.y, cap.z, cap.w);
			if (cw <= 0.001) {
				continue;
			}
			if (cap.y >= prop_base_v - 0.008) {
				front_suppress = max(front_suppress, cw);
			} else {
				behind_peek = max(behind_peek, cw);
			}
		}
		mask_a *= (1.0 - front_suppress);
		mask_a *= (1.0 - 0.20 * peek_allow * behind_peek * (1.0 - front_suppress));
		if (mask_a < 0.015) {
			discard;
		}
	}

	vec4 base = texture(TEXTURE, s_uv);
	vec3 col = base.rgb;
	if (combat_dof_blur > 0.01) {
		float dist = distance(s_uv * vec2(1.45, 1.0), focus_uv * vec2(1.45, 1.0));
		float blur_k = smoothstep(0.16, 0.54, dist) * clamp(combat_dof_blur, 0.0, 1.0);
		if (blur_k > 0.01) {
			vec2 r = TEXTURE_PIXEL_SIZE * (3.2 * blur_k);
			vec3 acc = col * 2.0;
			acc += texture(TEXTURE, s_uv + vec2(r.x, 0.0)).rgb;
			acc += texture(TEXTURE, s_uv - vec2(r.x, 0.0)).rgb;
			acc += texture(TEXTURE, s_uv + vec2(0.0, r.y)).rgb;
			acc += texture(TEXTURE, s_uv - vec2(0.0, r.y)).rgb;
			acc += texture(TEXTURE, s_uv + r * 0.72).rgb;
			acc += texture(TEXTURE, s_uv - r * 0.72).rgb;
			acc += texture(TEXTURE, s_uv + vec2(-r.x, r.y) * 0.72).rgb;
			acc += texture(TEXTURE, s_uv + vec2(r.x, -r.y) * 0.72).rgb;
			col = mix(col, acc / 10.0, clamp(blur_k * 0.85, 0.0, 0.90));
		}
	}
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	if (lantern_flicker > 0.01) {
		float warm_lamp = step(col.b * 1.28, col.r) * step(col.g * 1.04, col.r) * smoothstep(0.44, 0.78, lum);
		float flk = (sin(u_time * 5.3 + s_uv.x * 19.0) * 0.6 + sin(u_time * 11.7 - s_uv.y * 13.0) * 0.4) * 0.09 * lantern_flicker;
		col *= (1.0 + warm_lamp * flk);
	}
	vec3 out_col = col * mood_tint;
	if (sunset_warmth > 0.01) {
		float sky_w = (1.0 - smoothstep(0.15, 0.65, s_uv.y)) * sunset_warmth;
		out_col = mix(out_col, out_col * vec3(1.10, 0.92, 0.76) + vec3(0.06, 0.02, 0.0), sky_w * 0.65);
	}
	if (night_glow > 0.01) {
		float city_band = smoothstep(0.06, 0.22, s_uv.y) * (1.0 - smoothstep(0.32, 0.50, s_uv.y));
		float bright_pts = smoothstep(0.58, 0.90, lum);
		float glow_mask = bright_pts * mix(0.24, 1.0, city_band) * night_glow;
		out_col += vec3(1.0, 0.78, 0.34) * glow_mask * 0.62;
	}
	if (arena_focus > 0.01) {
		float sky_haze = (1.0 - smoothstep(0.05, 0.36, s_uv.y)) * 0.11 * arena_focus;
		out_col = mix(out_col, haze_color * mood_tint, sky_haze);
		float perim = distance(s_uv * vec2(1.25, 1.0), vec2(0.50 * 1.25, 0.56));
		float edge_dim = smoothstep(0.38, 0.85, perim) * 0.10 * arena_focus;
		out_col *= (1.0 - edge_dim);
	}
	if (cloud_shadow_strength > 0.01) {
		float c_band = _eval_cloud_band(s_uv, u_time) * cloud_shadow_strength * smoothstep(0.08, 0.36, s_uv.y);
		out_col *= mix(vec3(1.0), vec3(0.82, 0.87, 0.96), c_band * 0.78);
	}
	if (spell_light_energy > 0.005) {
		vec2 d_sp = (s_uv - spell_light_uv) * vec2(1.0, 1.65);
		float falloff = exp(-dot(d_sp, d_sp) * 32.0);
		out_col += spell_light_col * (falloff * spell_light_energy * 0.55) * (0.30 + 0.70 * out_col);
	}
	if (ink_domain_strength > 0.005) {
		float d_lum = dot(out_col, vec3(0.299, 0.587, 0.114));
		vec3 ink_wash = mix(vec3(0.07, 0.09, 0.11), vec3(0.88, 0.84, 0.76), smoothstep(0.06, 0.90, d_lum));
		out_col = mix(out_col, ink_wash, 0.74 * ink_domain_strength);
		float perim_d = distance(s_uv * vec2(1.35, 1.0), focus_uv * vec2(1.35, 1.0));
		out_col *= (1.0 - smoothstep(0.18, 0.72, perim_d) * 0.26 * ink_domain_strength);
		out_col += ink_domain_col * (exp(-perim_d * perim_d * 9.0) * 0.14 * ink_domain_strength);
	}
	if (impact_flash > 0.005) {
		vec2 d_im = (s_uv - impact_uv) * vec2(1.35, 1.0);
		float ang_im = atan(d_im.y, d_im.x);
		float rays = smoothstep(0.55, 0.96, abs(sin(ang_im * 26.0))) * smoothstep(0.06, 0.42, length(d_im));
		float f_lum = dot(out_col, vec3(0.299, 0.587, 0.114));
		vec3 stark = mix(vec3(0.04, 0.05, 0.07), vec3(0.98, 0.95, 0.88), clamp(smoothstep(0.24, 0.72, f_lum) + rays * 0.45, 0.0, 1.0));
		out_col = mix(out_col, stark, clamp(impact_flash * 0.68, 0.0, 0.68));
	}
	out_col *= modulate_tint.rgb;
	COLOR = vec4(clamp(out_col, vec3(0.0), vec3(1.15)), base.a * mask_a * modulate_tint.a);
}
