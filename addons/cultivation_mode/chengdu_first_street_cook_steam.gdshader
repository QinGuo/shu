shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float elapsed = 0.0;
void vertex() {
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
    float rise = 1.0-UV.y;
    float center = 0.5+0.10*sin(rise*7.0-elapsed*1.2);
    float width = 0.055+rise*0.10;
    float strand = exp(-pow((UV.x-center)/width,2.0));
    float taper = smoothstep(0.0,0.15,UV.y)*(1.0-smoothstep(0.80,1.0,UV.y));
    float pulse = 0.65+0.35*sin(UV.y*11.0+elapsed*1.8);
    ALBEDO = vec3(0.97,0.94,0.86);
    ALPHA = strand*taper*pulse*0.24;
}
