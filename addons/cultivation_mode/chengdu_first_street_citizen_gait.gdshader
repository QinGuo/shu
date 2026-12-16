shader_type spatial;
render_mode unshaded, cull_disabled, depth_prepass_alpha;
#include "res://addons/cultivation_mode/town_painted_stride.gdshaderinc"
uniform sampler2D art_texture : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 region = vec4(0.0, 0.0, 1.0, 1.0);
uniform int motion_mode = 0;
uniform float phase = 0.0;
uniform float amount = 1.0;
uniform float gait = 0.0;
uniform float stride_phase = 0.0;
uniform float side_view = 0.0;
uniform bool pose_mirror_x = false;
vec2 motion_uv(vec2 uv) {
    vec2 p = (uv - region.xy) / region.zw;
    float torso = smoothstep(0.44, 0.53, p.y) * (1.0 - smoothstep(0.68, 0.89, p.y));
    if (motion_mode == 1) {
        p.x = 0.5 + (p.x - 0.5) / (1.0 + 0.024 * sin(phase) * amount * torso);
        p.y += 0.008 * sin(phase) * amount * torso;
    } else if (motion_mode == 2) {
        p.x -= 0.018 * sin(phase) * amount * (1.0 - smoothstep(0.60, 0.90, p.y));
        p.y += 0.003 * (1.0 - cos(2.0 * phase)) * amount * torso;
    }
    p = painted_stride(p, gait, stride_phase, side_view);
    if (pose_mirror_x) { p.x = 1.0 - p.x; }
    return region.xy + clamp(p, vec2(0.001), vec2(0.999)) * region.zw;
}
void vertex() {
    mat4 facing = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
    facing[0].xyz *= length(MODEL_MATRIX[0].xyz);
    facing[1].xyz *= length(MODEL_MATRIX[1].xyz);
    facing[2].xyz *= length(MODEL_MATRIX[2].xyz);
    MODELVIEW_MATRIX = facing;
}
void fragment() {
    vec4 ink = texture(art_texture, motion_uv(UV));
    ALBEDO = ink.rgb;
    ALPHA = ink.a;
}
