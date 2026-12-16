shader_type canvas_item;
render_mode unshaded;

uniform sampler2D snow_mask : filter_linear, repeat_disable;
uniform float thaw : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec3 ink = texture(TEXTURE, UV).rgb;
	vec2 traces = texture(snow_mask, UV).rg;
	float grain = fract(sin(dot(floor(UV / TEXTURE_PIXEL_SIZE), vec2(12.9898, 78.233))) * 43758.5453);
	float clear = smoothstep(0.06, 0.94, thaw);
	float sunlit = traces.r * (1.0 - clear);
	float shaded = traces.g * mix(1.0, 0.87, clear);
	float cover = max(sunlit, shaded) * mix(0.90, 1.0, grain);
	float value = dot(ink, vec3(0.299, 0.587, 0.114));
	vec3 snow = mix(vec3(0.64, 0.71, 0.76), vec3(0.97, 0.96, 0.89), value);
	COLOR = vec4(mix(ink, snow, cover), 1.0);
}
