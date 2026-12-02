shader_type spatial;

uniform vec4 stone : source_color;
uniform float ground_shade : hint_range(0.0, 1.0) = 0.0;
uniform bool weathered_paving = false;
uniform bool quarried_paving = false;
uniform vec2 south_apron;
varying vec3 site;
varying vec3 stone_face;

void vertex() {
	site = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	stone_face = VERTEX;
}

float grain(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

float cloud(vec2 point) {
	vec2 cell = floor(point);
	vec2 offset = smoothstep(vec2(0.0), vec2(1.0), fract(point));
	float low = mix(grain(cell), grain(cell + vec2(1.0, 0.0)), offset.x);
	float high = mix(grain(cell + vec2(0.0, 1.0)), grain(cell + vec2(1.0)), offset.x);
	return mix(low, high, offset.y);
}

void fragment() {
	vec2 point = site.xz + vec2(site.y * 0.18, site.y * 0.35);
	float weather = 0.70 + 0.39 * cloud(point * 4.2) + 0.15 * cloud(point * 27.0);
	float moss = smoothstep(0.62, 0.82, cloud(point * 1.34));
	if (quarried_paving) {
		weather = 0.88 + 0.18 * cloud(point * 5.8) + 0.07 * cloud(point * 36.0);
		moss *= 0.43;
	}
	ALBEDO = mix(stone.rgb * weather, vec3(0.19, 0.24, 0.13), moss * 0.31);
	if (weathered_paving) {
		float edge = min(0.5 - abs(stone_face.x), 0.5 - abs(stone_face.z));
		float bevel = smoothstep(0.006, 0.068, edge);
		float pores = cloud(point * vec2(45.0, 36.0));
		float grain_tone = cloud(point * vec2(13.0, 19.0));
		float wear = 1.0 - smoothstep(0.22, 0.89, abs(site.z - south_apron.y) + grain_tone * 0.24);
		wear *= 1.0 - smoothstep(1.29, 3.44, abs(site.x - south_apron.x));
		ALBEDO = mix(ALBEDO, vec3(0.51, 0.40, 0.29) * weather, wear * 0.54);
		ALBEDO *= (0.80 + bevel * 0.20) * (0.94 + 0.18 * pores);
		ALBEDO += vec3(0.06, 0.051, 0.039) * smoothstep(0.72, 0.92, grain_tone);
	}
	if (ground_shade > 0.0) {
		float sheltered = smoothstep(0.0, 4.0, -site.z) * 0.42;
		float foliage = smoothstep(0.38, 0.69, cloud(point * 0.81) * 0.76 + cloud(point * 2.1) * 0.24);
		ALBEDO *= 1.05 - ground_shade * (sheltered + foliage * 0.33);
	}
	ROUGHNESS = 0.94;
}
