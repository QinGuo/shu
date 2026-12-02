shader_type canvas_item;

void fragment() {
	float head = 1.0 - smoothstep(0.08, 0.23, UV.y);
	float rail = smoothstep(0.66, 0.82, UV.x);
	float foot = smoothstep(0.86, 1.0, UV.y);
	float ink = max(max(head * 0.81, rail * 0.84), foot * 0.82);
	COLOR = vec4(0.075, 0.155, 0.134, max(0.10, ink));
}
