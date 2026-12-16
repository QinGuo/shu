shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D painting : source_color, repeat_disable, filter_linear;
void fragment() {
	ALBEDO = texture(painting,UV).rgb;
}
