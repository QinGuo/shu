shader_type canvas_item;
render_mode unshaded;

uniform float brightness = 1.0;
uniform vec4 world_tint : source_color = vec4(1.0);
uniform vec4 sky_tint : source_color = vec4(1.0);
uniform float sky_strength = 0.0;

void fragment() {
	vec4 painting = texture(TEXTURE, UV);
	vec3 world = painting.rgb * world_tint.rgb * brightness;

	// The open ground at the left end of this painting catches the sky.
	vec2 open_street = (UV - vec2(0.24, 0.26)) * vec2(1.0, 1.32);
	float sky_fill = 1.0 - smoothstep(0.13, 0.72, length(open_street));
	vec3 sky_wash = painting.rgb * sky_tint.rgb * min(1.0, brightness + 0.18);
	world = mix(world, sky_wash, sky_strength * sky_fill);

	// Follow the slope of the near bank and tint only the blue-green water.
	float bank = 0.72 + UV.x * 0.24;
	float river = smoothstep(bank, bank + 0.065, UV.y);
	river *= smoothstep(0.0, 0.16, painting.g - painting.r);
	vec3 river_wash = painting.rgb * vec3(0.68, 0.88, 1.08) * min(1.0, brightness + 0.11);
	world = mix(world, river_wash, river * (1.0 - brightness) * 1.25);
	COLOR = vec4(clamp(world, 0.0, 1.0), painting.a);
}
