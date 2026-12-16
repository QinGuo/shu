shader_type canvas_item;
render_mode unshaded;

uniform sampler2D ground_mask : repeat_disable, filter_linear;
varying vec2 street_point;

void vertex() {
	street_point = VERTEX + vec2(0.0, 800.0);
}

void fragment() {
	float land = texture(ground_mask, street_point / vec2(1536.0, 1824.0)).r;
	COLOR.a *= land;
}
