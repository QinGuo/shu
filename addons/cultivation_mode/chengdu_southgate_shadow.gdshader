shader_type canvas_item;
render_mode unshaded;
uniform sampler2D ground_mask : repeat_disable, filter_linear;
uniform vec2 origin;
uniform vec2 extent;
uniform vec4 segments[16];
uniform float radii[16];
uniform int count = 0;
void fragment() {
	vec2 p = origin+UV*extent;
	float coverage = 0.0;
	for (int i=0;i<16;i++) {
		if (i>=count) { break; }
		vec2 a = segments[i].xy;
		vec2 ab = segments[i].zw-a;
		float t = clamp(dot(p-a,ab)/max(dot(ab,ab),0.001),0.0,1.0);
		coverage = max(coverage,1.0-smoothstep(max(radii[i]-1.6,0.0),radii[i]+1.6,distance(p,a+ab*t)));
	}
	float land = texture(ground_mask,p/vec2(1536.0,1024.0)).r;
	COLOR = vec4(0.19,0.21,0.18,coverage*land*0.20);
}
