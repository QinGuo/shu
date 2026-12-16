shader_type canvas_item;
render_mode unshaded;

#include "res://addons/cultivation_mode/town_painted_stride.gdshaderinc"

uniform sampler2D occluders : filter_linear, repeat_disable;
uniform vec4 region = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec2 foot;
uniform float art_scale = 1.0;
uniform float gait = 0.0;
uniform float stride_phase = 0.0;
uniform float side_view = 0.0;
uniform bool mirrored = false;
uniform bool gate_occlusion = true;
varying vec2 painting_point;
varying vec4 tint;

void vertex() {
	painting_point = foot + VERTEX * art_scale;
	tint = COLOR;
}

void fragment() {
	vec2 p = (UV - region.xy) / region.zw;
	p = painted_stride(p, gait, stride_phase, side_view);
	if (mirrored) { p.x = 1.0 - p.x; }
	vec4 ink = texture(TEXTURE, region.xy + clamp(p, vec2(0.002), vec2(0.998)) * region.zw);
	vec3 layers = texture(occluders, painting_point / vec2(1536.0, 1024.0)).rgb;
	float furniture_depth = painting_point.x > 1000.0 ? 765.0 : (painting_point.x < 797.0 ? 737.0 : 787.0);
	float posts = max(layers.r * step(foot.y, 707.0), layers.g * step(foot.y, 669.0));
	float cover = gate_occlusion ? max(posts, layers.b * step(foot.y, furniture_depth)) : 0.0;
	COLOR = vec4(ink.rgb * tint.rgb, ink.a * tint.a * (1.0 - cover));
}
