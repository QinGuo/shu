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

float _capsule_weight(vec2 uv, float cx, float foot_v, float hw, float top_v) {
	float du = abs(uv.x - cx) / max(0.001, hw);
	float v_top = top_v - 0.014;
	float v_bot = foot_v + 0.012;
	float hor = 1.0 - smoothstep(0.68, 1.10, du);
	float ver = smoothstep(v_top - 0.016, v_top + 0.012, uv.y) * (1.0 - smoothstep(v_bot - 0.012, v_bot + 0.016, uv.y));
	return clamp(hor * ver, 0.0, 1.0);
}

void fragment() {
	vec4 occ = texture(occ_mask, UV);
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
			float pw = _capsule_weight(UV, player_uv_box.x, player_uv_box.y, player_uv_box.z, player_uv_box.y - player_uv_box.w);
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
			float cw = _capsule_weight(UV, cap.x, cap.y, cap.z, cap.w);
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

	vec4 base = texture(TEXTURE, UV);
	vec3 col = base.rgb;
	if (combat_dof_blur > 0.01) {
		float dist = distance(UV * vec2(1.45, 1.0), focus_uv * vec2(1.45, 1.0));
		float blur_k = smoothstep(0.16, 0.54, dist) * clamp(combat_dof_blur, 0.0, 1.0);
		if (blur_k > 0.01) {
			vec2 r = TEXTURE_PIXEL_SIZE * (3.2 * blur_k);
			vec3 acc = col * 2.0;
			acc += texture(TEXTURE, UV + vec2(r.x, 0.0)).rgb;
			acc += texture(TEXTURE, UV - vec2(r.x, 0.0)).rgb;
			acc += texture(TEXTURE, UV + vec2(0.0, r.y)).rgb;
			acc += texture(TEXTURE, UV - vec2(0.0, r.y)).rgb;
			acc += texture(TEXTURE, UV + r * 0.72).rgb;
			acc += texture(TEXTURE, UV - r * 0.72).rgb;
			acc += texture(TEXTURE, UV + vec2(-r.x, r.y) * 0.72).rgb;
			acc += texture(TEXTURE, UV + vec2(r.x, -r.y) * 0.72).rgb;
			col = mix(col, acc / 10.0, clamp(blur_k * 0.85, 0.0, 0.90));
		}
	}
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	vec3 out_col = col * mood_tint;
	if (sunset_warmth > 0.01) {
		float sky_w = (1.0 - smoothstep(0.15, 0.65, UV.y)) * sunset_warmth;
		out_col = mix(out_col, out_col * vec3(1.10, 0.92, 0.76) + vec3(0.06, 0.02, 0.0), sky_w * 0.65);
	}
	if (night_glow > 0.01) {
		float city_band = smoothstep(0.06, 0.22, UV.y) * (1.0 - smoothstep(0.32, 0.50, UV.y));
		float bright_pts = smoothstep(0.58, 0.90, lum);
		float glow_mask = bright_pts * mix(0.24, 1.0, city_band) * night_glow;
		out_col += vec3(1.0, 0.78, 0.34) * glow_mask * 0.62;
	}
	out_col *= modulate_tint.rgb;
	COLOR = vec4(clamp(out_col, vec3(0.0), vec3(1.15)), base.a * mask_a * modulate_tint.a);
}
