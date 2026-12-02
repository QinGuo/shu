shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, world_vertex_coords;

uniform vec2 shade_axis = vec2(1.0, 0.0);
uniform vec2 diameter = vec2(0.90, 0.70);

void vertex() {
	vec2 center = MODEL_MATRIX[3].xz + shade_axis * 0.062;
	vec2 transverse = vec2(-shade_axis.y, shade_axis.x);
	vec2 local = (UV - vec2(0.5)) * diameter;
	vec2 point = center + shade_axis * local.x + transverse * local.y;
	// The bamboo fighting area stays on the level portion of the path.
	VERTEX = vec3(point.x, 0.014, point.y);
}

void fragment() {
	vec2 point = UV * 2.0 - 1.0;
	float radius = dot(point, point);
	float soft_edge = 1.0 - smoothstep(0.12, 0.93, radius);
	float contact = 1.0 - smoothstep(0.02, 0.29, radius);
	ALBEDO = vec3(0.080, 0.064, 0.041);
	ALPHA = 0.23 * soft_edge + 0.20 * contact;
}
