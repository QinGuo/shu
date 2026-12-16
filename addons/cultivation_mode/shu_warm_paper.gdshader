shader_type canvas_item;

uniform float portrait : hint_range(0.0, 1.0) = 0.0;
uniform float dusk : hint_range(0.0, 1.0) = 0.0;

// Broad pigment pools over fine fiber. The screen pixel spacing avoids a
// coarse repeating pattern when the underlying art is zoomed or cropped.
float grain(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453) - 0.5;
}

void fragment() {
	vec4 paint = COLOR;
	float lightness = dot(paint.rgb, vec3(0.25, 0.60, 0.15));
	vec3 pigment = mix(paint.rgb, vec3(lightness), mix(0.07, 0.13, portrait));
	pigment = mix(pigment, pigment * vec3(1.00, 0.95, 0.89) + vec3(0.108, 0.085, 0.066), 0.85);
	float paper = grain(floor(FRAGCOORD.xy * vec2(0.53, 0.83))) * 0.020;
	paper += sin(UV.x * 54.0 + sin(UV.y * 37.0) * 1.3) * sin(UV.y * 41.0) * 0.008;
	pigment += paper * smoothstep(0.12, 0.85, lightness);
	pigment = mix(pigment, pigment * vec3(0.61, 0.66, 0.73) + vec3(0.035, 0.026, 0.019), dusk);
	// Let the most transparent brush fringe pick up a little paper tone.
	float fringe = (1.0 - smoothstep(0.15, 0.82, paint.a)) * smoothstep(0.0, 0.10, paint.a);
	pigment = mix(pigment, vec3(0.65, 0.52, 0.37), fringe * portrait * 0.22);
	COLOR = vec4(pigment, paint.a);
}
