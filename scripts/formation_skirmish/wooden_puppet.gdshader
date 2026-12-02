shader_type spatial;

uniform vec4 wood : source_color = vec4(0.45, 0.27, 0.15, 1.0);
varying vec3 local_point;

void vertex() {
	local_point = VERTEX;
}

void fragment() {
	vec3 p = local_point;
	float grain = sin(55.0 * (p.x + 0.72 * p.z) + sin(p.y * 5.3 + p.z * 8.0) * 1.7);
	float dark_lines = smoothstep(0.65, 0.98, grain);
	float shade = 0.94 + 0.12 * sin(p.x * 9.0 + p.z * 8.0) - 0.14 * dark_lines;
	ALBEDO = wood.rgb * shade;
	ROUGHNESS = 0.86;
}
