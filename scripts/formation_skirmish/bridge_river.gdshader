shader_type canvas_item;

uniform float river_time = 0.0;
varying vec4 ink_tint;

void vertex() {
	ink_tint = COLOR;
}

float grain(vec2 block) {
	vec3 p = fract(vec3(block.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float wash(vec2 point) {
	vec2 block = floor(point);
	vec2 edge = smoothstep(vec2(0.0), vec2(1.0), fract(point));
	return mix(mix(grain(block), grain(block + vec2(1.0, 0.0)), edge.x),
		mix(grain(block + vec2(0.0, 1.0)), grain(block + vec2(1.0, 1.0)), edge.x), edge.y);
}

void fragment() {
	vec3 landscape = texture(TEXTURE, UV).rgb;
	// Keep the partner painting's distant shore and tree canopy.
	float boundary = 0.244 + UV.x * 0.244;
	float lower = max(0.0, UV.y - boundary);
	float blend = smoothstep(boundary - 0.021, boundary + 0.039, UV.y);
	vec2 source = vec2(0.663 + UV.x * 0.235, 0.277 + lower * 0.164);
	float cross_current = sin(UV.x * 19.0 + lower * 25.0 - river_time * 0.54);
	source.y += cross_current * 0.0019 * blend;
	vec3 water = texture(TEXTURE, source).rgb;
	water *= mix(vec3(0.995, 0.99, 0.981), vec3(0.71, 0.79, 0.79), smoothstep(0.03, 0.54, lower));
	float bend = wash(vec2(UV.x * 10.0, lower * 26.0));
	float density = wash(vec2(UV.x * 23.0 + river_time * 0.12, lower * 31.0));
	float band = 0.5 + 0.5 * sin(lower * 191.0 + bend * 5.9 + cross_current * 0.6 - river_time * 0.69);
	float glint = pow(band, 4.0) * smoothstep(0.48, 0.89, density) * smoothstep(0.05, 0.25, lower);
	water += glint * vec3(0.053, 0.071, 0.060);
	water *= 0.965 + 0.072 * density;
	COLOR = vec4(mix(landscape, water, blend), 1.0) * ink_tint;
}
