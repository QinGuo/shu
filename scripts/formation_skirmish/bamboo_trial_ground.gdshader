shader_type spatial;
render_mode cull_disabled;

uniform bool joined_paths = false;
uniform bool weathered_soil = false;
uniform bool forest_floor = false;

varying vec2 trail_position;

void vertex() {
	trail_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float grain(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 at) {
	vec2 cell = floor(at);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(at));
	return mix(mix(grain(cell), grain(cell + vec2(1.0, 0.0)), f.x),
		mix(grain(cell + vec2(0.0, 1.0)), grain(cell + vec2(1.0, 1.0)), f.x), f.y);
}

vec3 weathered_ground(vec2 p, vec3 soil, float moss) {
	float grain_tone = noise(p * vec2(8.4, 6.6)) - 0.5;
	vec2 gravel = p * 14.0;
	vec2 cell = floor(gravel);
	float pebble = grain(cell + vec2(19.0, 3.0));
	vec2 offset = fract(gravel) - vec2(0.34 + 0.32 * grain(cell + vec2(7.0)), 0.47);
	float stone = 1.0 - smoothstep(0.14, 0.27, length(offset * vec2(1.0, 1.7)));
	float grit = stone * smoothstep(0.34, 0.93, pebble) * (1.0 - moss * 0.73);
	float route = p.y - 0.49 * p.x + 0.23 + 0.08 * sin(p.x * 1.6);
	float track = 1.0 - smoothstep(0.05, 0.19, abs(abs(route) - 0.28));
	track *= smoothstep(2.8, 4.3, p.x) * (1.0 - moss);
	vec3 fine_ground = soil * (1.0 + 0.24 * grain_tone - 0.14 * track);
	vec3 gravel_ink = mix(vec3(0.175, 0.151, 0.109), vec3(0.56, 0.46, 0.30),
		smoothstep(-0.10, 0.14, -offset.y + (pebble - 0.68) * 0.21));
	return mix(fine_ground, gravel_ink, grit * 0.73);
}

void fragment() {
	vec2 p = trail_position;
	float patch = noise(p * 1.6);
	float edge = max(abs(p.y - 0.26 * sin(p.x * 0.66)) / 2.9, abs(p.x) / 5.3);
	if (joined_paths) {
		// Join the worn ground under the western stairs and the lower trail to the clearing.
		float stairs = max(abs(p.x + 5.53 + 0.12 * sin(p.y)) / 0.91,
			max((p.y + 0.12) / 0.64, (-p.y - 5.20) / 0.81));
		float lower_trail = max(abs(p.y - 0.49 * p.x + 0.23) / 1.08,
			max((2.3 - p.x) / 1.41, (p.x - 7.7) / 2.2));
		edge = min(edge, min(stairs, lower_trail));
	}
	float moss = smoothstep(0.73, 1.06, edge + (patch - 0.5) * 0.34);
	vec3 track = mix(vec3(0.27, 0.186, 0.105), vec3(0.48, 0.349, 0.211), patch);
	vec3 bank = mix(vec3(0.136, 0.174, 0.077), vec3(0.26, 0.286, 0.133), patch);
	float grit = noise(p * 39.0);
	float flecks = smoothstep(0.80, 0.94, grain(floor(p * 29.0)));
	vec3 soil = mix(track, bank, moss) * (0.89 + 0.22 * grit) + flecks * vec3(0.026, 0.020, 0.010);
	if (forest_floor) {
		float damp = noise(p * 0.62 + vec2(3.0, 8.0)) * moss;
		float needles = smoothstep(0.67, 0.90, noise(p * vec2(27.0, 15.0))) * moss;
		soil *= mix(vec3(1.0), vec3(0.72, 0.92, 0.93), damp);
		soil = mix(soil, vec3(0.31, 0.234, 0.116), needles * 0.33);
	}
	ALBEDO = weathered_soil ? weathered_ground(p, soil, moss) : soil;
	ROUGHNESS = 0.96;
}
