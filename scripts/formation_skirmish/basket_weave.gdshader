shader_type spatial;
render_mode cull_disabled;

uniform vec4 straw : source_color = vec4(0.73, 0.51, 0.25, 1.0);

void fragment() {
	vec2 weave = UV * vec2(24.0, 13.0);
	float seam = abs(fract(weave.y) - 0.5);
	float edge = max(fwidth(weave.y), 0.025);
	float strand = 1.0 - smoothstep(0.33 - edge, 0.42 + edge, seam);
	float stake_phase = weave.x + mod(floor(weave.y), 2.0) * 0.5;
	float stake = 1.0 - smoothstep(0.055, 0.18, abs(fract(stake_phase) - 0.5));
	float fiber = 0.90 + 0.08 * sin(UV.x * 150.7964 + floor(weave.y) * 2.173);
	float relief = mix(0.52, 1.08 + stake * 0.19, strand) * fiber;
	ALBEDO = straw.rgb * relief;
	ROUGHNESS = 0.94;
}
