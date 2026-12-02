shader_type spatial;
render_mode cull_disabled;

uniform float breeze = 0.0;

void vertex() {
	float reach = smoothstep(1.7, 4.6, VERTEX.y);
	float swing = sin(breeze * 1.17 + VERTEX.x * 0.42 + VERTEX.z * 0.27);
	float eddy = sin(breeze * 2.31 + VERTEX.z * 0.86);
	VERTEX.x += reach * (0.081 * swing + 0.022 * eddy);
	VERTEX.z += reach * 0.038 * swing;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.91;
}
