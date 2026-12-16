shader_type canvas_item;

uniform float stage_time = 0.0;
uniform float lamp : hint_range(0.0, 1.0) = 0.0;

float grain(vec2 p) {
	return fract(sin(dot(p, vec2(91.7, 231.4))) * 23451.3453);
}

float bloom(vec2 p, vec2 origin, vec2 falloff) {
	vec2 d = (p - origin) * falloff;
	return exp(-dot(d, d));
}

void fragment() {
	vec2 p = UV;
	float sway = sin(stage_time * 1.4) * 0.004;
	float hem = 0.976 - 0.011 * cos((p.x - 0.5) * 6.283) + sway * sin(p.x * 12.0);
	float edge = min(min(p.x, 1.0 - p.x), min(p.y - 0.014, hem - p.y));
	float alpha = smoothstep(-0.002, 0.007, edge);
	float fold = sin(p.x * 36.0 + sin(p.y * 4.1) * 0.27 + sway * 23.0);
	float weave = (grain(floor(FRAGCOORD.xy * vec2(0.59, 1.0))) - 0.5) * 0.053;
	weave += sin(p.x * 129.0 + p.y * 5.0) * sin(p.y * 203.0) * 0.012;
	float left = bloom(p, vec2(0.31 + sway * 2.5, 0.75), vec2(2.8, 2.3));
	float right = bloom(p, vec2(0.71 - sway, 0.76), vec2(3.1, 2.2));
	float flicker = 0.96 + 0.024 * sin(stage_time * 9.6) + 0.016 * sin(stage_time * 15.3);
	float light = lamp * flicker * (0.24 + 0.55 * left + 0.46 * right);
	vec3 unlit = vec3(0.70, 0.60, 0.45) + vec3(weave + fold * 0.022);
	vec3 lit = vec3(0.99, 0.84, 0.56) + vec3(weave + fold * 0.029);
	vec3 fabric = mix(unlit, lit, clamp(light, 0.0, 1.0));
	float seam = smoothstep(0.003, 0.008, edge) * (1.0 - smoothstep(0.011, 0.018, edge));
	fabric -= seam * vec3(0.090, 0.070, 0.048);
	COLOR = vec4(fabric, alpha);
}
