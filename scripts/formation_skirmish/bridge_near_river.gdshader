shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D river_painting : source_color, filter_linear, repeat_disable;
uniform float river_time = 0.0;
varying vec2 river;

void vertex() {
	river = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 point = river;
	float flow = sin(point.y * 7.2 + sin(point.x * 1.86 + point.y * 0.90) * 1.95 - river_time * 0.87);
	vec2 sample_at = vec2(0.764 + point.x * 0.013, 0.351 + point.y * 0.009 + flow * 0.003);
	vec3 water = texture(river_painting, sample_at).rgb;
	float arch_shadow = (1.0 - smoothstep(3.4, 5.8, point.y)) * (1.0 - smoothstep(4.75, 5.55, abs(point.x)));
	float glint = pow(max(0.0, flow), 6.0) * (0.64 + 0.36 * sin(point.x * 4.4 - point.y * 1.7));
	water = water * (0.79 - 0.26 * arch_shadow) + glint * vec3(0.022, 0.034, 0.025);
	float banks = 1.0 - smoothstep(5.0, 6.67, abs(point.x));
	float extent = smoothstep(2.08, 3.07, point.y) * (1.0 - smoothstep(4.0, 7.43, point.y));
	ALBEDO = water;
	ALPHA = banks * extent;
}
