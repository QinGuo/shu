shader_type canvas_item;
render_mode unshaded;

#include "res://addons/cultivation_mode/shu_hangzhou_people_motion.gdshaderinc"

uniform sampler2D water_mask : filter_linear, repeat_disable;
uniform bool painted_willow_enabled = false;
uniform sampler2D painted_willow_mask : filter_linear, repeat_disable;
uniform bool valley_mist_enabled = false;
uniform float lakeside_weather = 0.0;
uniform float elapsed = 0.0;

float hash_cell(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 t = fract(p);
	t = t * t * (3.0 - 2.0 * t);
	return mix(
		mix(hash_cell(cell), hash_cell(cell + vec2(1.0, 0.0)), t.x),
		mix(hash_cell(cell + vec2(0.0, 1.0)), hash_cell(cell + vec2(1.0)), t.x),
		t.y
	);
}

void fragment() {
	vec2 uv = UV;
	vec2 pixel = uv / TEXTURE_PIXEL_SIZE;
	vec2 mask = texture(water_mask, uv).rg;
	vec3 paint = texture(TEXTURE, uv).rgb;
	vec3 water = paint;
	if (mask.r > 0.005) {
		// Advect narrow uneven bands across the original painted strands.
		float sweep = pixel.y - elapsed * (165.0 + 14.0 * sin(pixel.x * 0.19));
		float streak = noise(vec2(pixel.x * 0.28, sweep * 0.043));
		float stream = noise(vec2(pixel.x * 0.085, (pixel.y - elapsed * 107.0) * 0.021));
		vec2 flow = vec2((streak - 0.5) * 3.2, (stream - 0.5) * 12.0);
		vec3 running = texture(TEXTURE, uv + flow * TEXTURE_PIXEL_SIZE * mask.r).rgb;
		float value = dot(paint, vec3(0.299, 0.587, 0.114));
		float wet = smoothstep(0.22, 0.51, value);
		running *= 0.86 + 0.34 * stream;
		running += wet * (streak - 0.36) * vec3(0.28, 0.32, 0.34);
		water = mix(water, running, mask.r);
	}

	if (mask.g > 0.005) {
		// Short waves shift the reflected red foliage and the falling water in place.
		float depth = clamp((pixel.y - 703.0) / 156.0, 0.0, 1.0);
		float near_wave = sin(pixel.y * 0.39 + pixel.x * 0.022 - elapsed * 3.8);
		float cross_wave = sin(pixel.y * 0.19 - pixel.x * 0.031 - elapsed * 2.1);
		vec2 shift = vec2(3.9 * near_wave + 2.4 * cross_wave, 1.45 * cross_wave);
		shift *= mix(0.47, 1.0, depth) * mask.g;
		vec3 reflected = texture(TEXTURE, uv + shift * TEXTURE_PIXEL_SIZE).rgb;
		float glint = smoothstep(0.43, 1.0, near_wave * 0.64 + cross_wave * 0.36);
		reflected += (glint - 0.20) * vec3(0.054, 0.063, 0.057) * mix(0.60, 1.0, depth);
		water = mix(water, reflected, mask.g);
	}

	if (valley_mist_enabled) {
		float mist_mask = texture(water_mask, uv).b;
		if (mist_mask > 0.005) {
			vec2 clouds = vec2(pixel.x * 0.006 - elapsed * 0.13, pixel.y * 0.028);
			float billow = smoothstep(0.28, 0.79, noise(clouds) * 0.72 + noise(clouds * 2.3) * 0.28);
			water = mix(water, vec3(0.92, 0.84, 0.74), mist_mask * billow * 0.22);
		}
	}

	if (lakeside_weather > 1.5) {
		float opening = smoothstep(670.0, 1480.0, pixel.x) * (1.0 - smoothstep(290.0, 830.0, pixel.y));
		water = mix(water, water * vec3(1.04, 1.025, 0.97) + vec3(0.034, 0.029, 0.012), opening);
	} else if (lakeside_weather > 0.5) {
		vec2 fall = vec2(pixel.x + pixel.y * 0.22, pixel.y - elapsed * 377.0);
		vec2 cell = floor(fall / vec2(25.0, 87.0));
		vec2 within = fract(fall / vec2(25.0, 87.0));
		float drop = hash_cell(cell);
		float thin = 1.0 - smoothstep(0.019, 0.052, abs(within.x - drop));
		float streak = thin * smoothstep(0.43, 0.60, within.y) * (1.0 - smoothstep(0.69, 0.91, within.y));
		float sky = smoothstep(145.0, 440.0, pixel.x);
		water *= vec3(0.91, 0.94, 0.97);
		water = mix(water, vec3(0.71, 0.78, 0.80), streak * sky * 0.26 * step(0.43, drop));
	}

	if (painted_willow_enabled && pixel.x < 315.0 && pixel.y < 725.0) {
		float leaves = texture(painted_willow_mask, uv).r;
		if (leaves > 0.005) {
			float bend = smoothstep(246.0, 680.0, pixel.y);
			float wind = sin(elapsed * 0.83 - pixel.x * 0.017);
			float flutter = sin(elapsed * 1.67 - pixel.y * 0.027) * 0.26;
			vec2 lean = vec2((wind + flutter) * 6.4, wind * 1.25) * bend * leaves;
			water = mix(water, texture(TEXTURE, uv + lean * TEXTURE_PIXEL_SIZE).rgb, leaves);
		}
	}

	if (painted_people_enabled) {
		vec3 ps = painted_people_sample(uv, pixel, TEXTURE_PIXEL_SIZE, elapsed);
		if (ps.z > 0.0) {
			water = mix(water, texture(TEXTURE, ps.xy).rgb, ps.z);
		}
	}
	if (qiantang_people_enabled) {
		vec3 qs = qiantang_people_sample(uv, pixel, TEXTURE_PIXEL_SIZE, elapsed);
		if (qs.z > 0.0) {
			water = texture(TEXTURE, qs.xy).rgb;
		}
	}
	COLOR = vec4(water, 1.0);
}
