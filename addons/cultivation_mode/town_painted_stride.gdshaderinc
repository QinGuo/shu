// Shared painted stride for Chengdu and Qiantang, driven by walked distance.
vec2 painted_stride(vec2 p, float gait, float stride_phase, float side_view) {
	float limb = smoothstep(0.68, 0.83, p.y);
	float leg_side = mix(-1.0, 1.0, smoothstep(0.47, 0.53, p.x));
	float step_phase = sin(stride_phase) * leg_side;
	p.x -= gait * limb * step_phase * mix(0.025, 0.060, side_view);
	p.y += gait * limb * max(0.0, step_phase) * 0.040;
	float upper = 1.0 - smoothstep(0.64, 0.79, p.y);
	p.y += gait * upper * (1.0 - cos(2.0 * stride_phase)) * 0.009;
	return p;
}
