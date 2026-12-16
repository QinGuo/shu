shader_type canvas_item;
render_mode unshaded;
uniform sampler2D raw_mask : filter_nearest, repeat_disable;

void fragment() {
	float raw = texture(raw_mask, UV).r;
	float foot = texture(TEXTURE, UV).r;
	// Green = authoritative collision permits a foot point, not a reachability claim.
	COLOR = foot > 0.5 ? vec4(0.10,0.90,0.44,0.38)
		: (raw > 0.5 ? vec4(1.0,0.68,0.08,0.55) : vec4(0.80,0.12,0.18,0.16));
}
