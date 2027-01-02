shader_type spatial;
render_mode cull_disabled, depth_draw_always, diffuse_burley, specular_schlick_ggx;

uniform sampler2D sprite_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D normal_tex : filter_linear, repeat_disable;
uniform bool has_normal_map = false;
uniform vec4 uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool flip_h = false;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 flash_color : source_color = vec4(1.0, 0.96, 0.86, 1.0);
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;
uniform float paper_lift : hint_range(0.0, 0.30) = 0.012;
uniform float ink_contrast : hint_range(0.85, 1.35) = 1.0;

// Volumetric 3D relief, extruded side-rim thickness & rotational turn parameters
uniform vec2 mesh_size = vec2(0.85, 1.60);
uniform float cylinder_depth : hint_range(0.0, 0.25) = 0.105;
uniform float relief_depth : hint_range(0.0, 0.28) = 0.148;
uniform float rim_thickness : hint_range(0.0, 0.12) = 0.056;
uniform float turn_angle : hint_range(-1.57, 1.57) = 0.0;

// Foot-pinned skeletal martial drive & 4-zone idle puppet breathing
uniform float body_lunge_shear : hint_range(-0.50, 0.50) = 0.0;
uniform float breath_lift : hint_range(-0.06, 0.08) = 0.0;
uniform float idle_time = 0.0;
uniform float idle_weight : hint_range(0.0, 1.0) = 1.0;
uniform float air_lift : hint_range(0.0, 2.0) = 0.0;

// Dynamic 3D courtyard environment & spell lighting integration
uniform vec4 env_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.86, 0.62, 0.0);
uniform float rim_dir_x : hint_range(-1.0, 1.0) = 0.6;
uniform float eaves_shade : hint_range(0.45, 1.0) = 1.0;
uniform float wet_sheen : hint_range(0.0, 1.0) = 0.0;
uniform float wind_time = 0.0;
uniform float wind_gust = 0.35;
uniform float multiplane_depth : hint_range(0.0, 1.5) = 0.0;
uniform vec4 ground_bounce_override : source_color = vec4(0.32, 0.88, 0.98, 0.0);
uniform float inertia_whip : hint_range(-1.5, 1.5) = 0.0;
uniform float depth_clip_guard : hint_range(-0.35, 0.35) = 0.04;
uniform float cloud_shade : hint_range(0.65, 1.05) = 1.0;
uniform vec4 zone_light_rim : source_color = vec4(1.0, 0.62, 0.28, 0.0);
uniform float zone_light_override : hint_range(0.0, 1.0) = 0.0;
uniform float sun_side_contrast : hint_range(0.0, 1.0) = 0.30;

varying vec3 v_world;
varying float v_cyl_phi;
varying float v_eff_turn;
varying float v_is_rim;
varying float v_rim_slice;

vec2 map_atlas_uv(vec2 local_u) {
	vec2 cu = clamp(local_u, vec2(0.001), vec2(0.999));
	if (flip_h) {
		cu.x = 1.0 - cu.x;
	}
	return uv_rect.xy + cu * uv_rect.zw;
}

void vertex() {
	// COLOR.r > 0.6 = Front 28x28 sculpted surface; COLOR.r <= 0.6 = Extruded 3D side-thickness shell (COLOR.g = slice 0..1)
	v_is_rim = step(COLOR.r, 0.6);
	v_rim_slice = COLOR.g;

	float u_centered = UV.x - 0.5;
	float h_from_boots = clamp(1.0 - UV.y, 0.0, 1.0);
	float boot_pin = smoothstep(0.04, 0.16, h_from_boots);

	// Subtle 3D martial breathing micro-yaw pinned at boots while keeping ink lines sharp
	float idle_yaw = sin(idle_time * 1.55) * 0.025 * idle_weight;
	float eff_turn = clamp(turn_angle + idle_yaw * boot_pin, -1.55, 1.55);
	v_eff_turn = eff_turn;

	float turn_mag = abs(sin(turn_angle));
	float breadth = mix(1.0, 0.86, turn_mag);

	// Slight bevel expansion on middle thickness slices so the 5.6cm side-rim catches 3D sunlight cleanly!
	float bevel_expand = v_is_rim * sin(v_rim_slice * 3.14159265) * 0.011;
	float vx = VERTEX.x * mesh_size.x * breadth + sign(u_centered) * bevel_expand;
	float vy = VERTEX.y * mesh_size.y;

	// Sample baked 3D harmonic dome height (or smooth analytical torso cushion fallback) for real Z relief!
	float dome_h = cos(clamp(u_centered * 2.1, -1.5, 1.5)) * sin(clamp(UV.y, 0.02, 0.98) * 3.14159265);
	if (has_normal_map) {
		dome_h = textureLod(normal_tex, map_atlas_uv(UV), 0.0).a;
	}

	// Foot-pinned skeletal lunge (boots at UV.y > 0.92 stay 100% locked on bluestone!)
	float skeletal_dx = pow(h_from_boots, 1.26) * body_lunge_shear * mesh_size.y * 0.38;
	float skeletal_dy = smoothstep(0.18, 0.88, h_from_boots) * breath_lift * mesh_size.y;

	// 4-Zone Articulated Martial Idle Poise (knee flex + chest Z-breath + phase-lagged weapon/sleeve Z-parallax!)
	float b_wave = sin(idle_time * 2.45);
	float b_lag = sin(idle_time * 2.45 - 0.95);
	float knee_sway_x = sin(idle_time * 1.225) * 0.011 * boot_pin * (1.0 - smoothstep(0.45, 0.85, h_from_boots)) * idle_weight;
	float chest_z = b_wave * 0.016 * smoothstep(0.28, 0.78, h_from_boots) * idle_weight;
	float limb_outer = smoothstep(0.15, 0.42, abs(u_centered)) * boot_pin;
	float poise_dy = b_lag * 0.014 * limb_outer * idle_weight;
	float poise_dz = b_lag * 0.026 * sign(u_centered) * limb_outer * idle_weight;

	// Synchronized mountain-wind sleeve, cloak & tassel 3D ripple
	vec3 inst_w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float cloth_mask = smoothstep(0.14, 0.78, UV.y) * boot_pin * smoothstep(0.12, 0.44, abs(u_centered));
	float w_wave = sin(wind_time * 3.8 + UV.y * 5.2 - inst_w.x * 0.8) * 0.65 + sin(wind_time * 6.4 - UV.x * 4.5) * 0.35;
	float cloth_dx = w_wave * (0.012 + 0.024 * wind_gust) * cloth_mask;
	float cloth_dz = cos(wind_time * 4.4 + UV.y * 6.0) * (0.012 + 0.022 * wind_gust) * cloth_mask;

	// Gentle 3D relief without parallax shear distortion or self-shadow acne; reveal extruded 3D thickness cleanly on turn.
	float barrel_z = cos(u_centered * 2.35) * cylinder_depth * 0.22;
	float sculpt_z = dome_h * relief_depth * 0.20 * (1.0 - v_is_rim * 0.65);
	float turn_reveal = smoothstep(0.06, 0.28, abs(eff_turn));
	float shell_z = -v_rim_slice * rim_thickness * v_is_rim * turn_reveal;
	float yaw_z = sin(u_centered * 2.2) * sin(eff_turn) * 0.135;
	float mp_z = 0.0;
	float whip_dx = 0.0;
	float whip_dz = 0.0;
	if (multiplane_depth > 0.001) {
		float u_lead = u_centered * (flip_h ? -1.0 : 1.0);
		float fore_plane = smoothstep(0.04, 0.34, u_lead) * smoothstep(0.18, 0.34, UV.y) * (1.0 - smoothstep(0.72, 0.88, UV.y)) * (0.054 + 0.028 * dome_h + sin(idle_time * 2.45 - 0.7) * 0.012 * idle_weight);
		float torso_boost = dome_h * 0.036;
		float rear_plane = -smoothstep(0.04, 0.36, -u_lead) * clamp(smoothstep(0.40, 0.10, UV.y) + smoothstep(0.50, 0.86, UV.y) * 0.85, 0.0, 1.0) * (0.056 + cos(wind_time * 4.2 + UV.y * 5.5) * 0.014);
		mp_z = (fore_plane + torso_boost + rear_plane) * multiplane_depth * boot_pin * (1.0 - v_is_rim * 0.55);
		float whip_mask = boot_pin * clamp(smoothstep(0.38, 0.06, UV.y) + smoothstep(0.52, 0.86, UV.y) * 0.85, 0.0, 1.1) * smoothstep(-0.05, 0.32, -u_lead);
		whip_dx = inertia_whip * 0.032 * whip_mask * multiplane_depth;
		whip_dz = -abs(inertia_whip) * 0.022 * whip_mask * multiplane_depth;
	}
	float total_z = barrel_z + sculpt_z + shell_z + yaw_z + chest_z + poise_dz + cloth_dz + mp_z + whip_dz;
	total_z += depth_clip_guard * smoothstep(0.10, 0.65, h_from_boots) * (1.0 - v_is_rim * 0.40);
	float parallax_x = (barrel_z + sculpt_z - 0.02) * sin(eff_turn * 0.90) * boot_pin * 0.25 + mp_z * sin(eff_turn * 0.95) * 0.42 + whip_dx;

	VERTEX = vec3(
		vx + skeletal_dx + knee_sway_x + cloth_dx + parallax_x,
		vy + skeletal_dy + poise_dy,
		total_z
	);

	float phi = u_centered * 1.25 + eff_turn * 0.85;
	v_cyl_phi = phi;
	NORMAL = normalize(vec3(sin(phi) * 0.68, 0.32, cos(phi) * 0.88));
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float sample_alpha(vec2 local_u) {
	return texture(sprite_tex, map_atlas_uv(local_u)).a;
}

vec4 sample_sprite_crisp(vec2 u) {
	vec2 dx = dFdx(u);
	vec2 dy = dFdy(u);
	vec2 tex_sz = vec2(textureSize(sprite_tex, 0));
	vec2 region_px = max(vec2(1.0), uv_rect.zw * tex_sz);
	float min_ratio = max(length(dx * region_px), length(dy * region_px));
	vec4 c0 = texture(sprite_tex, map_atlas_uv(u));
	if (min_ratio <= 1.25) {
		return c0;
	}
	vec2 o1 = dx * 0.25 + dy * 0.125;
	vec2 o2 = -dx * 0.125 + dy * 0.25;
	vec4 c1 = texture(sprite_tex, map_atlas_uv(u + o1));
	vec4 c2 = texture(sprite_tex, map_atlas_uv(u - o1));
	vec4 c3 = texture(sprite_tex, map_atlas_uv(u + o2));
	vec4 c4 = texture(sprite_tex, map_atlas_uv(u - o2));
	float w0 = c0.a * 1.4;
	float w1 = c1.a;
	float w2 = c2.a;
	float w3 = c3.a;
	float w4 = c4.a;
	float wsum = w0 + w1 + w2 + w3 + w4;
	float a_avg = (c0.a * 1.4 + c1.a + c2.a + c3.a + c4.a) / 5.4;
	vec3 rgb_avg = (wsum > 0.001) ? (c0.rgb * w0 + c1.rgb * w1 + c2.rgb * w2 + c3.rgb * w3 + c4.rgb * w4) / wsum : c0.rgb;
	vec3 crisp_rgb = clamp(rgb_avg + (c0.rgb - rgb_avg) * 0.22 * smoothstep(0.55, 0.90, c0.a), vec3(0.0), vec3(1.0));
	return vec4(crisp_rgb, a_avg);
}

float sample_clean_lum(vec2 local_u) {
	vec4 c = texture(sprite_tex, map_atlas_uv(local_u));
	float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	float ink_m = clamp((0.24 - l) / 0.16, 0.0, 1.0);
	return mix(l, 0.40, ink_m) * step(0.25, c.a);
}

void fragment() {
	vec2 u = UV;
	vec4 tex = sample_sprite_crisp(u);
	if (tex.a < 0.42) {
		discard;
	}

	vec2 eps1 = vec2(0.014, 0.011);
	float a_l = sample_alpha(u - vec2(eps1.x, 0.0));
	float a_r = sample_alpha(u + vec2(eps1.x, 0.0));
	float a_u = sample_alpha(u - vec2(0.0, eps1.y));
	float a_d = sample_alpha(u + vec2(0.0, eps1.y));
	float edge_rim_mask = clamp(1.0 - min(min(a_l, a_r), min(a_u, a_d)), 0.0, 1.0);
	if (v_is_rim > 0.5 && (abs(v_eff_turn) < 0.06 || tex.a < 0.72 || edge_rim_mask < 0.42)) {
		discard;
	}

	vec3 n_local;
	float dome_px = 0.55;
	float self_occ = 0.0;
	if (has_normal_map) {
		vec4 nm_samp = texture(normal_tex, map_atlas_uv(u));
		dome_px = nm_samp.a;
		vec3 nm = nm_samp.rgb * 2.0 - 1.0;
		if (flip_h) {
			nm.x = -nm.x;
		}
		float c_turn = cos(v_eff_turn * 0.82);
		float s_turn = sin(v_eff_turn * 0.82);
		n_local = normalize(vec3(
			nm.x * c_turn + nm.z * s_turn,
			nm.y * 0.94 + 0.12,
			max(0.20, -nm.x * s_turn + nm.z * c_turn)
		));

		// 2.5D Heightmap Overhang Self-Shadowing (hat brims -> brow, chin -> neck, tunic/sleeve -> waist):
		float sun_x_uv = sign(rim_dir_x) * (flip_h ? -1.0 : 1.0);
		vec2 sun_step = vec2(sun_x_uv * 0.012, -0.017);
		float h_s1 = texture(normal_tex, map_atlas_uv(u + sun_step)).a * step(0.25, sample_alpha(u + sun_step));
		float h_s2 = texture(normal_tex, map_atlas_uv(u + sun_step * 2.1)).a * step(0.25, sample_alpha(u + sun_step * 2.1));
		float dh_occ = max(h_s1 - dome_px - 0.018, (h_s2 - dome_px - 0.036) * 0.82);
		self_occ = clamp(dh_occ * 1.15, 0.0, 0.11);
	} else {
		vec2 eps2 = vec2(0.042, 0.034);
		vec2 eps3 = vec2(0.095, 0.075);
		float b_l = sample_alpha(u - vec2(eps2.x, 0.0));
		float b_r = sample_alpha(u + vec2(eps2.x, 0.0));
		float b_u = sample_alpha(u - vec2(0.0, eps2.y));
		float b_d = sample_alpha(u + vec2(0.0, eps2.y));
		float c_l = sample_alpha(u - vec2(eps3.x, 0.0));
		float c_r = sample_alpha(u + vec2(eps3.x, 0.0));
		float c_u = sample_alpha(u - vec2(0.0, eps3.y));
		float c_d = sample_alpha(u + vec2(0.0, eps3.y));
		dome_px = clamp((b_l + b_r + b_u + b_d + c_l + c_r + c_u + c_d) * 0.125, 0.15, 0.95);
		vec2 ef = eps1 * 0.55;
		float lum_l = sample_clean_lum(u - vec2(ef.x, 0.0));
		float lum_r = sample_clean_lum(u + vec2(ef.x, 0.0));
		float lum_u = sample_clean_lum(u - vec2(0.0, ef.y));
		float lum_d = sample_clean_lum(u + vec2(0.0, ef.y));
		float gx = (a_l - a_r) * 0.65 + (b_l - b_r) * 0.95 + (c_l - c_r) * 0.45 + (lum_l - lum_r) * 1.15 + sin(v_cyl_phi) * 0.52;
		float gy = (a_d - a_u) * 0.55 + (b_d - b_u) * 0.80 + (c_d - c_u) * 0.38 + (lum_d - lum_u) * 1.05 + (0.55 - u.y) * 0.35;
		n_local = normalize(vec3(gx, gy, 0.86));
	}

	float layer_shadow = 1.0 - self_occ * (1.0 - wet_sheen * 0.35);

	if (v_is_rim > 0.5) {
		vec2 rim_out = vec2(a_l - a_r, a_d - a_u);
		if (length(rim_out) > 0.02) {
			rim_out = normalize(rim_out);
			n_local = normalize(vec3(rim_out.x * 0.88, rim_out.y * 0.75, 0.36));
		}
	}
	// Harmonize painted ink contrast & saturation across all 4 cast styles!
	vec3 col_raw = tex.rgb;
	if (abs(ink_contrast - 1.0) > 0.01) {
		float lum_raw = dot(col_raw, vec3(0.299, 0.587, 0.114));
		vec3 sat_boosted = mix(vec3(lum_raw), col_raw, 1.0 + (ink_contrast - 1.0) * 0.65);
		col_raw = clamp((sat_boosted - vec3(0.46)) * ink_contrast + vec3(0.46), vec3(0.0), vec3(1.0));
	}

	float luma = dot(col_raw, vec3(0.299, 0.587, 0.114));
	float max_c = max(col_raw.r, max(col_raw.g, col_raw.b));
	float min_c = min(col_raw.r, min(col_raw.g, col_raw.b));
	float sat = (max_c - min_c) / max(0.02, max_c);
	float steel_ice = smoothstep(0.68, 0.92, luma) * (1.0 - smoothstep(0.12, 0.38, sat));
	float gold_brass = smoothstep(0.48, 0.80, luma) * smoothstep(0.35, 0.72, sat) * step(col_raw.b + 0.10, col_raw.r);
	float metal_mask = clamp(steel_ice + gold_brass * 0.85, 0.0, 1.0) * (1.0 - v_is_rim);

	// Clean spherical face normal & luminance protection across all battle stages
	float skin_mask = smoothstep(0.05, 0.18, col_raw.r - col_raw.b) * smoothstep(0.42, 0.68, luma) * (1.0 - metal_mask) * smoothstep(0.45, 0.22, u.y);
	if (skin_mask > 0.001) {
		n_local.xy *= mix(1.0, 0.38, skin_mask);
		n_local.y += skin_mask * 0.18;
		n_local = normalize(n_local);
	}
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(n_local, 0.0)).xyz);

	// Filmic Highlight Shoulder Roll-Off on Pale Skin & White Collars (keeps faces bright & crisp while preventing bloom blowout)
	float hi_excess = max(0.0, luma - 0.74);
	if (hi_excess > 0.001 && metal_mask < 0.35) {
		float compressed_luma = 0.74 + hi_excess / (1.0 + hi_excess * 0.95);
		col_raw *= compressed_luma / max(0.001, luma);
		luma = compressed_luma;
	}

	// Grounded Boot-Sole Contact AO + Bluestone Warm/Wet Bounce-Light
	float grounded = clamp(1.0 - air_lift * 1.8, 0.0, 1.0);
	float sole_crease = smoothstep(1.002, 0.928, u.y);
	float ankle_ao = smoothstep(1.004, 0.875, u.y);
	float boot_ao = mix(1.0, mix(0.42, 1.0, sole_crease * 0.64 + ankle_ao * 0.36), grounded);
	float stone_bounce = smoothstep(0.98, 0.70, u.y) * (1.0 - smoothstep(0.70, 0.42, u.y)) * grounded;

	// Darken recessed 3D side-thickness slices into carved-lacquer cloth bevels (ZERO flat white edge!)
	float rim_shade = mix(1.0, mix(0.48, 0.24, v_rim_slice), v_is_rim);

	float edge_factor = clamp(1.0 - min(min(a_l, a_r), min(a_u, a_d)), 0.0, 1.0);
	float fresnel_rim = clamp(1.0 - n_local.z, 0.0, 1.0);
	float dome_crown = clamp(0.42 + dome_px * 0.75, 0.25, 1.15);
	float side_bias = clamp(0.48 + 0.52 * n_local.x * sign(rim_dir_x), 0.10, 1.0);
	float back_bias = clamp(0.50 - 0.50 * n_local.x * sign(rim_dir_x), 0.12, 1.0);
	// Upper-shoulder & hair crown backlight mask so silhouettes lift cleanly off painted backdrops!
	float crown_mask = smoothstep(0.76, 0.16, u.y) * (1.0 - v_is_rim * 0.45);
	float ink_edge_keep = smoothstep(0.10, 0.34, luma);

	float d_lantern1 = length(v_world.xz - vec2(-5.1, -2.2));
	float d_lantern2 = length(v_world.xz - vec2(-5.1, 2.0));
	float d_lantern3 = length(v_world.xz - vec2(-2.66, -3.65));
	float lantern_near = clamp(1.0 - min(min(d_lantern1, d_lantern2), d_lantern3) / 4.2, 0.0, 1.0);

	float key_dot = clamp(n_local.x * sign(rim_dir_x) + n_local.y * 0.24, -1.0, 1.0);
	float sculpt_curve = smoothstep(-0.78, 0.86, key_dot);
	float body_chiaroscuro = mix(1.0 - sun_side_contrast * 0.34, 1.0 + sun_side_contrast * 0.16, sculpt_curve);
	body_chiaroscuro = mix(body_chiaroscuro, 1.0, skin_mask * 0.52);
	vec3 cool_away = mix(vec3(0.84, 0.90, 1.04), vec3(1.03, 1.01, 0.97), sculpt_curve);

	// Subsurface scatter warmth along soft drapery terminator between lit & shadow sides
	float terminator_sss = exp(-pow(key_dot * 2.4, 2.0)) * (1.0 - metal_mask) * (0.25 + 0.75 * dome_px) * smoothstep(0.18, 0.55, luma);
	vec3 sss_warm = mix(vec3(0.92, 0.58, 0.42), vec3(0.55, 0.82, 0.94), wet_sheen * 0.65) * (terminator_sss * 0.085);

	vec3 shadow_tint = mix(vec3(0.78, 0.86, 1.03), vec3(1.0), layer_shadow);
	float canopy_head = mix(1.0, eaves_shade, smoothstep(0.85, 0.15, u.y));
	float cloud_k = clamp((1.0 - cloud_shade) / 0.22, 0.0, 1.0);
	vec3 cloud_tint = mix(vec3(1.0), vec3(0.81, 0.87, 0.98), cloud_k * (1.0 - skin_mask * 0.28));
	float eff_cloud = mix(cloud_shade, 1.0, skin_mask * 0.24);
	// Deepen sumi-ink dark lines slightly to resist haze washout while keeping porcelain faces clear
	float ink_anchor = mix(0.88, 1.02, smoothstep(0.08, 0.36, luma));
	vec3 base = col_raw * tint.rgb * env_tint.rgb * ink_anchor * boot_ao * rim_shade * layer_shadow * shadow_tint * body_chiaroscuro * mix(cool_away, vec3(1.0), skin_mask * 0.55) * canopy_head * cloud_tint * eff_cloud;
	vec3 ground_gi = mix(vec3(0.088, 0.078, 0.062), vec3(0.055, 0.086, 0.135), wet_sheen);
	ground_gi = mix(ground_gi, ground_bounce_override.rgb * 0.16, ground_bounce_override.a);
	base += ground_gi * env_tint.rgb * stone_bounce * (0.45 + 0.55 * ink_edge_keep) + sss_warm * env_tint.rgb;

	// Subtle cool mountain-sky ambient cushion (scaled down slightly so daytime standees hold rich 3D volume!)
	vec3 sky_hemi = base * mix(vec3(0.045, 0.065, 0.105), vec3(0.095, 0.120, 0.162), n_local.y * 0.5 + 0.5) * (0.58 + 0.95 * wet_sheen);
	// Dual-edge grazing backlight: warm key-side rim + subtle cool opposite silhouette edge to eliminate paper-flatness!
	float key_grazing = (edge_factor * 0.46 + pow(fresnel_rim, 2.0) * 0.62) * side_bias * dome_crown;
	float back_grazing = (edge_factor * 0.52 + pow(fresnel_rim, 2.4) * 0.48) * back_bias * crown_mask;
	vec3 rim_emit = rim_color.rgb * (key_grazing * rim_color.a * (0.86 + 0.24 * crown_mask));
	vec3 cool_counter_rim = mix(vec3(0.56, 0.78, 0.96), vec3(0.95, 0.72, 0.44), wet_sheen * 0.35);
	rim_emit += cool_counter_rim * (back_grazing * (0.14 + 0.16 * wet_sheen + 0.10 * rim_color.a) * (0.35 + 0.65 * ink_edge_keep));
	vec3 local_rim_col = mix(vec3(1.0, 0.58, 0.26), zone_light_rim.rgb, zone_light_override);
	float local_rim_amt = mix(lantern_near * (0.32 + 0.52 * wet_sheen), zone_light_rim.a, zone_light_override);
	rim_emit += local_rim_col * ((edge_factor * 0.48 + pow(fresnel_rim, 1.8) * 0.52) * local_rim_amt);
	base += local_rim_col * (local_rim_amt * 0.092 * (0.30 + 0.70 * side_bias));

	// Subtle cold-steel blade & gold-ornament specular glint driven by dome normal
	float glint_n = max(0.0, dot(n_local, normalize(vec3(sign(rim_dir_x) * 0.55, 0.58, 0.60))));
	float metal_sheen = pow(glint_n, 14.0) * metal_mask * (0.28 + 0.32 * wet_sheen);
	rim_emit += mix(vec3(0.86, 0.95, 1.0), vec3(1.0, 0.90, 0.62), gold_brass) * metal_sheen;

	// Volumetric Rim & Relief-Ridge Cast/Hit Flash (NEVER washes character into a flat white paper silhouette!)
	float ink_keep = smoothstep(0.14, 0.50, luma);
	float flash_3d_mask = clamp(0.14 * ink_keep + 0.42 * pow(fresnel_rim, 1.6) + 0.28 * edge_factor + 0.18 * dome_px * ink_keep, 0.0, 1.0);
	vec3 flash_emit = flash_color.rgb * (flash_amount * (0.05 * ink_keep + 0.22 * (pow(fresnel_rim, 1.7) + edge_factor * 0.55)));

	ALBEDO = mix(base, flash_color.rgb * (0.45 + 0.55 * ink_keep), flash_amount * 0.18 * flash_3d_mask);
	EMISSION = sky_hemi + base * (paper_lift + skin_mask * 0.055) + rim_emit + flash_emit;
	METALLIC = metal_mask * 0.64;
	ROUGHNESS = mix(mix(0.74, 0.22, metal_mask), 0.22, wet_sheen * 0.72);
	SPECULAR = mix(mix(0.28, 0.82, metal_mask), 0.68, wet_sheen);
}

void light() {
	// Custom HD-2D Sculpted Miniature Chiaroscuro:
	// Crisp 2.8x warm-sunlit vs cool-indigo-shadow 3D separation that removes paper-card flatness!
	float spec_amt = clamp((0.84 - ROUGHNESS) * 1.18, 0.22, 0.84);
	if (LIGHT_IS_DIRECTIONAL) {
		vec3 key_L = normalize(vec3(LIGHT.x * 1.32, max(0.32, LIGHT.y * 1.08), abs(LIGHT.z) * 0.68 + 0.30));
		float ndl = dot(NORMAL, key_L) * 0.5 + 0.5;
		float sculpt_shade = smoothstep(0.14, 0.82, ndl);
		// Dappled pine/eave shadow reception (0.84..1.0)
		float canopy_shadow = mix(0.84, 1.0, ATTENUATION);
		float rim_grazing = pow(clamp(1.0 - max(0.0, dot(NORMAL, VIEW)), 0.0, 1.0), 2.0);
		float sun_rim = rim_grazing * clamp(0.45 + 0.55 * dot(NORMAL.xy, normalize(LIGHT.xy + vec2(0.001))), 0.0, 1.0);

		vec3 H = normalize(key_L + VIEW);
		float spec_pow = mix(18.0, 56.0, 1.0 - ROUGHNESS);
		float spec = pow(max(0.0, dot(NORMAL, H)), spec_pow) * spec_amt;

		// Cool mountain-indigo shadow side (0.12..0.28) -> warm sunlit 3D crown (0.94)
		vec3 shade_ramp = mix(vec3(0.12, 0.17, 0.28), vec3(0.94, 0.90, 0.82), sculpt_shade);
		DIFFUSE_LIGHT += LIGHT_COLOR * (shade_ramp * canopy_shadow) / 3.14159265;
		DIFFUSE_LIGHT += LIGHT_COLOR * (sun_rim * 0.44 * canopy_shadow) / 3.14159265;
		SPECULAR_LIGHT += LIGHT_COLOR * (spec * 0.64 * canopy_shadow);
	} else {
		// OmniLight3D (Palace Lanterns, Fountain Fill & Martial Qi Sparks): true directional side-sculpting
		vec3 omni_L = normalize(vec3(LIGHT.x, LIGHT.y, abs(LIGHT.z) * 0.62 + 0.26));
		float o_ndl = smoothstep(-0.06, 0.84, dot(NORMAL, omni_L));
		vec3 o_H = normalize(omni_L + VIEW);
		float o_pow = mix(20.0, 52.0, METALLIC);
		float o_spec = pow(max(0.0, dot(NORMAL, o_H)), o_pow) * (spec_amt + METALLIC * 0.48);
		DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * (o_ndl * 1.05) / 3.14159265;
		SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * (o_spec * 0.62);
	}
	// Soft multi-light ceiling (prevents skin/ink washout during multi-light combat clashes)
	vec3 diff_cap = mix(vec3(0.98), vec3(0.89), clamp(multiplane_depth, 0.0, 1.0));
	DIFFUSE_LIGHT = min(DIFFUSE_LIGHT, diff_cap);
	SPECULAR_LIGHT = min(SPECULAR_LIGHT, vec3(0.36));
}
