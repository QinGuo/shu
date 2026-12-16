shader_type canvas_item;
render_mode unshaded;

#include "res://addons/cultivation_mode/shu_silk_pigment.gdshaderinc"

uniform bool north_plate = false;
uniform float join_y[192];
uniform sampler2D detail_mask : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform float rain = 0.0;
uniform vec4 world_tint = vec4(1.0);
uniform vec2 lamps = vec2(0.0);
const vec2 PLATE = vec2(1536.0, 1024.0);

float band(float p, float a, float b, float c, float d) {
	return smoothstep(a, b, p) * (1.0 - smoothstep(c, d, p));
}

float rain_ring(vec2 p, vec2 center, float phase) {
	vec2 oval = (p - center) * vec2(1.0, 2.65);
	float edge = abs(length(oval) - mix(4.0, 29.0, phase));
	return (1.0 - smoothstep(0.45, 1.55, edge)) * sin(phase * 3.14159);
}

void fragment() {
	vec2 p = UV * PLATE;
	vec4 source = texture(TEXTURE, UV);
	vec3 mask = texture(detail_mask, UV).rgb;
	float gust = sin(elapsed * 0.68) + 0.36 * sin(elapsed * 1.37 - p.x * 0.009);
	float warm_leaf = smoothstep(0.048, 0.19, source.g - source.b)
		* (1.0 - smoothstep(0.035, 0.23, source.r - source.g));
	float blossom = smoothstep(0.05, 0.17, source.r - source.g)
		* smoothstep(-0.035, 0.08, source.b - source.g);
	float growth = mask.r * max(warm_leaf, blossom);
	vec2 drift = vec2(gust * 2.35, sin(elapsed * 0.82 + p.x * 0.019) * 0.85)
		* growth * mix(1.0, 1.24, rain);
	float water = 0.0;
	if (north_plate) {
		float curtain = band(p.x, 367.0, 377.0, 602.0, 612.0) * band(p.y, 258.0, 269.0, 284.0, 293.0);
		float laundry = band(p.x, 313.0, 320.0, 377.0, 383.0) * band(p.y, 728.0, 741.0, 795.0, 806.0);
		drift += vec2(gust * 0.55, sin(elapsed * 0.56 + p.x * 0.045) * 0.85) * (curtain + laundry);
	} else if (p.y > 673.0) {
		// Pin the river bank and bridge silhouette to the source plate.
		float left_edge = mix(502.0, 322.0, smoothstep(685.0, 1024.0, p.y));
		float right_edge = mix(874.0, 730.0, smoothstep(700.0, 980.0, p.y));
		float reach = max(1.0 - smoothstep(left_edge - 34.0, left_edge, p.x),
			smoothstep(right_edge, right_edge + 36.0, p.x));
		water = reach * smoothstep(677.0, 709.0, p.y);
		water *= smoothstep(0.018, 0.092, source.g - source.r) * smoothstep(-0.003, 0.054, source.b - source.r);
		float reel = sin(p.y * 0.12 + elapsed * 0.92 + p.x * 0.016);
		drift += vec2(reel * 1.3, sin(p.x * 0.053 - elapsed * 0.51) * 0.48) * water;
	}
	vec4 paint = texture(TEXTURE, UV + drift / PLATE);
	float value = dot(paint.rgb, vec3(.24, .63, .13));
	paint.rgb = silk_ground(paint.rgb);
	paint.rgb = mix(paint.rgb, value * vec3(.87, 1.02, 1.01), water * .66);
	paint.rgb = mix(paint.rgb, vec3(.20, .255, .265), water * .15);
	paint.rgb = mix(paint.rgb, value * vec3(1.06, .965, 1.0) + .022, mask.r * blossom * .59);
	paint.rgb = mix(paint.rgb, value * vec3(.93, 1.0, .90), mask.r * warm_leaf * .46);
	if (north_plate) {
		// The two straw awnings on the north plate, excluding the lamps and shelves.
		float awning = max(band(p.x, 806., 826., 985., 1004.) * band(p.y, 202., 216., 246., 264.),
			band(p.x, 1090., 1115., 1390., 1410.) * band(p.y, 878., 895., 949., 967.));
		float straw = smoothstep(.05, .17, source.r-source.b);
		paint.rgb = mix(paint.rgb, value * vec3(.96, .91, .79), awning * straw * .74);
	} else {
		// Two broad drifting banks of mist over the water. The bridge is cut out by the river mask.
		float bank = .5 + .5 * sin(p.y * .024 + .72 * sin(p.x * .007 - elapsed * .095));
		float far_bank = exp(-pow(abs(p.y - 746.) / 110., 2.));
		float veil = (.12 + .12 * rain + .12 * lamps.x) * far_bank * (.38 + .62 * bank);
		float walls = band(p.y, 394., 470., 584., 654.) * smoothstep(155., 375., abs(p.x - 746.));
		float haze = walls * (.04 + .065 * rain + .05 * lamps.x) * (.58 + .42 * bank);
		paint.rgb = mix(paint.rgb, vec3(.80, .84, .80), veil * water + haze);
	}
	paint.rgb *= world_tint.rgb;
	if (water > 0.005) {
		// Offset bands break into short reflections over the ink texture.
		float width = mix(0.14, 0.080, smoothstep(690.0, 1015.0, p.y));
		float bars = sin(p.y * width + 0.63 * sin(p.x * 0.036 - elapsed * 1.05) + elapsed * 0.64);
		float breaks = smoothstep(-0.34, 0.72, sin(p.x * 0.039 - p.y * 0.027 + elapsed * 0.74));
		float grain = 0.37 + source.g * 0.63;
		paint.rgb += vec3(0.158, 0.172, 0.163) * world_tint.rgb * water * grain
			* ((smoothstep(0.67, 1.0, bars) * breaks - 0.12) * mix(1.0, 0.44, rain));
		if (rain > 0.01) {
			float rings = rain_ring(p, vec2(233.0, 762.0), fract(elapsed * 0.42))
				+ rain_ring(p, vec2(946.0, 823.0), fract(elapsed * 0.38 + 0.35))
				+ rain_ring(p, vec2(1260.0, 787.0), fract(elapsed * 0.48 + 0.64))
				+ rain_ring(p, vec2(1058.0, 912.0), fract(elapsed * 0.39 + 0.81));
			paint.rgb += vec3(0.13, 0.18, 0.17) * rings * water * rain;
		}
	}
	// Let the painted lattice and lantern ribs come through the warm ink.
	float window = mask.g * lamps.x * mix(0.30, 1.0, smoothstep(0.44, 0.80, source.g));
	float lantern = mask.b * lamps.y * mix(0.58, 1.0, source.r);
	paint.rgb += (vec3(0.47, 0.25, 0.062) * window + vec3(0.68, 0.39, 0.12) * lantern)
		* (1.0 - 0.45 * paint.rgb);
	if (north_plate) {
		float sample_x = clamp((p.x - 4.0) / 8.0, 0.0, 190.999);
		int index = int(floor(sample_x));
		float boundary = mix(join_y[index], join_y[index + 1], fract(sample_x));
		paint.a *= 1.0 - smoothstep(boundary - 1.0, boundary + 1.0, p.y);
	}
	COLOR = paint;
}
