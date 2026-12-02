shader_type spatial;
render_mode cull_disabled;

varying vec3 soil_color;
varying vec3 ground;

void vertex() {
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	soil_color = COLOR.rgb;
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
	vec2 site = ground.xz;
	float patch = wash(site * 2.65);
	float gravel = wash(site * 32.0);
	float verge = smoothstep(1.6, 2.5, abs(site.y) + patch * 0.91);
	float moss = verge * smoothstep(0.31, 0.68, wash(site * 1.31 + vec2(4.0, 8.0)));
	vec3 earth = soil_color * (0.70 + patch * 0.32 + gravel * 0.27);
	ALBEDO = mix(earth, earth * vec3(0.66, 0.84, 0.56), moss);
	ALBEDO *= mix(0.73, 1.0, smoothstep(-0.95, -0.50, ground.y));
	ROUGHNESS = 0.98;
}
