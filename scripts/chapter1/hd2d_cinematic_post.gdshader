shader_type canvas_item;

// HD-2D Wuxia Silk-Bloom, Sunlit Halation, Micro-Tilt-Shift DoF & Split-Tone Filmic Grading
// Applied exclusively to the 3D SubViewport TextureRect so all 2D UI/HUD text remains razor-sharp!

uniform float bloom_strength : hint_range(0.0, 1.0) = 0.10;
uniform float bloom_threshold : hint_range(0.3, 1.0) = 0.88;
uniform float dof_strength : hint_range(0.0, 2.5) = 1.15;
uniform vec3 shadow_grade = vec3(0.95, 0.99, 1.04);
uniform vec3 highlight_grade = vec3(1.05, 1.01, 0.95);
uniform float saturation_boost : hint_range(0.8, 1.4) = 1.08;
uniform float contrast_boost : hint_range(0.9, 1.25) = 1.04;
uniform float skill_vignette : hint_range(0.0, 0.8) = 0.0;
uniform float transparent_plate_clarity : hint_range(0.0, 1.0) = 0.0;

vec3 extract_bright(vec4 s, float thresh) {
	float lum = dot(s.rgb, vec3(0.2126, 0.7152, 0.0722));
	float w = smoothstep(thresh, thresh + 0.36, lum) * s.a;
	return s.rgb * w;
}

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 base = texture(TEXTURE, UV);
	if (transparent_plate_clarity > 0.01 && base.a > 0.006 && base.a < 0.985) {
		vec3 unpremul = clamp(base.rgb / max(0.035, base.a), vec3(0.0), vec3(1.15));
		base.rgb = mix(base.rgb, unpremul, transparent_plate_clarity);
	}

	// 1. Subtle HD-2D Tilt-Shift Depth-of-Field ONLY at extreme top 6.5% & bottom 5.5% margins!
	float top_dof = 1.0 - smoothstep(0.008, 0.068, UV.y);
	float bot_dof = smoothstep(0.942, 0.995, UV.y);
	float dof_mask = clamp(max(top_dof, bot_dof), 0.0, 1.0) * dof_strength;

	vec3 scene_rgb = base.rgb;
	float scene_a = base.a;
	if (dof_mask > 0.01) {
		vec2 r_dof = px * (1.8 * dof_mask);
		vec4 d0 = texture(TEXTURE, UV + vec2(r_dof.x, 0.0));
		vec4 d1 = texture(TEXTURE, UV - vec2(r_dof.x, 0.0));
		vec4 d2 = texture(TEXTURE, UV + vec2(0.0, r_dof.y));
		vec4 d3 = texture(TEXTURE, UV - vec2(0.0, r_dof.y));
		vec4 d4 = texture(TEXTURE, UV + r_dof * 0.72);
		vec4 d5 = texture(TEXTURE, UV - r_dof * 0.72);
		float a_sum = base.a * 2.0 + d0.a + d1.a + d2.a + d3.a + d4.a + d5.a;
		if (a_sum > 0.001) {
			vec3 blurred = (base.rgb * base.a * 2.0 + d0.rgb * d0.a + d1.rgb * d1.a + d2.rgb * d2.a + d3.rgb * d3.a + d4.rgb * d4.a + d5.rgb * d5.a) / a_sum;
			scene_rgb = mix(scene_rgb, blurred, clamp(dof_mask * 0.72, 0.0, 0.85));
		}
	}

	// 2. Compact 12-Tap Dual-Ring Kawase Silk-Bloom (tight radii avoid discrete ghost offsets)
	vec2 r1 = px * 1.4;
	vec2 r2 = px * 3.0;
	vec3 bloom = vec3(0.0);
	bloom += extract_bright(texture(TEXTURE, UV + vec2(r1.x, 0.0)), bloom_threshold) * 0.12;
	bloom += extract_bright(texture(TEXTURE, UV - vec2(r1.x, 0.0)), bloom_threshold) * 0.12;
	bloom += extract_bright(texture(TEXTURE, UV + vec2(0.0, r1.y)), bloom_threshold) * 0.12;
	bloom += extract_bright(texture(TEXTURE, UV - vec2(0.0, r1.y)), bloom_threshold) * 0.12;
	bloom += extract_bright(texture(TEXTURE, UV + vec2(r1.x, r1.y) * 0.707), bloom_threshold) * 0.09;
	bloom += extract_bright(texture(TEXTURE, UV + vec2(-r1.x, r1.y) * 0.707), bloom_threshold) * 0.09;
	bloom += extract_bright(texture(TEXTURE, UV + vec2(r1.x, -r1.y) * 0.707), bloom_threshold) * 0.09;
	bloom += extract_bright(texture(TEXTURE, UV + vec2(-r1.x, -r1.y) * 0.707), bloom_threshold) * 0.09;
	// Wide outer silk halation ring
	bloom += extract_bright(texture(TEXTURE, UV + vec2(r2.x, r2.y) * 0.707), bloom_threshold) * 0.04;
	bloom += extract_bright(texture(TEXTURE, UV + vec2(-r2.x, r2.y) * 0.707), bloom_threshold) * 0.04;
	bloom += extract_bright(texture(TEXTURE, UV + vec2(r2.x, -r2.y) * 0.707), bloom_threshold) * 0.04;
	bloom += extract_bright(texture(TEXTURE, UV + vec2(-r2.x, -r2.y) * 0.707), bloom_threshold) * 0.04;

	// Normalized straight-alpha bloom prevents dark grey smudges over transparent painted plates!
	vec3 bloom_add = bloom * bloom_strength;
	float bloom_max = max(bloom_add.r, max(bloom_add.g, bloom_add.b));
	float halo_a = smoothstep(0.04, 0.28, bloom_max) * 0.42;
	vec3 halo_rgb = (bloom_max > 0.001) ? (bloom_add / bloom_max) : vec3(0.0);
	vec3 opaque_rgb = scene_rgb + bloom_add * (vec3(1.08) - clamp(scene_rgb, vec3(0.0), vec3(0.85)));
	scene_rgb = mix(halo_rgb, opaque_rgb, smoothstep(0.02, 0.25, scene_a));

	// 3. Weather-Adaptive Filmic Split-Tone Color Grading & Subtle S-Curve Contrast (only on opaque 3D geometry so transparent sky plates stay pristine!)
	float lum = clamp(dot(scene_rgb, vec3(0.2126, 0.7152, 0.0722)), 0.0, 1.0);
	vec3 split_tint = mix(shadow_grade, highlight_grade, smoothstep(0.16, 0.84, lum));
	vec3 graded_rgb = scene_rgb * split_tint;

	float gray = dot(graded_rgb, vec3(0.2126, 0.7152, 0.0722));
	graded_rgb = mix(vec3(gray), graded_rgb, saturation_boost);
	graded_rgb = clamp((graded_rgb - vec3(0.46)) * contrast_boost + vec3(0.46), vec3(0.0), vec3(1.35));
	scene_rgb = mix(scene_rgb, graded_rgb, smoothstep(0.02, 0.16, scene_a));

	// 4. Gentle Atmospheric Edge Framing + Dynamic Ultimate-Skill Cinematic Vignette (masked by alpha when background plate is underneath)
	vec2 vc = (UV - vec2(0.5)) * vec2(1.12, 1.04);
	float vig_dist = dot(vc, vc);
	float base_vig = smoothstep(0.24, 0.78, vig_dist) * (0.14 + skill_vignette * 0.55);
	float out_a = clamp(max(scene_a, halo_a), 0.0, 1.0);
	scene_rgb *= mix(1.0, 0.68, clamp(base_vig, 0.0, 0.52) * smoothstep(0.01, 0.25, out_a));

	COLOR = (out_a < 0.004) ? vec4(0.0) : vec4(clamp(scene_rgb, vec3(0.0), vec3(1.0)), out_a);
}
