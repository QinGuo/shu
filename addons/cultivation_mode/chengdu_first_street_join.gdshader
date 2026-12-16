shader_type canvas_item;
render_mode unshaded;
#include "res://addons/cultivation_mode/shu_silk_pigment.gdshaderinc"
uniform vec2 patch_origin;
uniform vec2 patch_size;
uniform vec4 bounds;
uniform vec4 keep_original_tea;
uniform float feather = 24.0;
uniform vec4 world_tint = vec4(1.0);
void fragment() {
	vec2 p = patch_origin + UV * patch_size;
	float alpha = smoothstep(bounds.x, bounds.x + feather, p.x);
	alpha *= 1.0 - smoothstep(bounds.z - feather, bounds.z, p.x);
	alpha *= smoothstep(bounds.y, bounds.y + feather, p.y);
	alpha *= 1.0 - smoothstep(bounds.w - feather, bounds.w, p.y);
	// Existing tea furniture retains its original pixels and depth silhouettes.
	alpha *= 1.0 - smoothstep(keep_original_tea.x, keep_original_tea.y, p.x)
		* smoothstep(keep_original_tea.z, keep_original_tea.w, p.y);
	vec4 repair = texture(TEXTURE, UV);
	COLOR = vec4(silk_ground(repair.rgb) * world_tint.rgb, repair.a * alpha);
}
