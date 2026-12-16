shader_type canvas_item;
render_mode unshaded;
uniform float elapsed = 0.0;
uniform bool effects_enabled = true;

float ring(vec2 p, vec2 center, float shift) {
	float phase = fract(elapsed/6.8+shift);
	vec2 q = (p-center)*vec2(1.0,2.8);
	float d = (length(q)-mix(5.0,27.0,phase))/1.8;
	return exp(-d*d)*pow(sin(phase*3.14159265),2.0);
}
void fragment() {
	vec2 p = UV*vec2(1536.0,1024.0);
	vec4 original = texture(TEXTURE,UV);
	float water_color = smoothstep(0.02,0.09,original.g-original.r)*smoothstep(-0.025,0.065,original.b-original.r);
	float river = smoothstep(700.0,740.0,p.y);
	river *= max(1.0-smoothstep(320.0,400.0,p.x),smoothstep(850.0,920.0,p.x));
	float wind = sin(elapsed*0.38);
	float leaves = (1.0-smoothstep(170.0,260.0,p.x))*smoothstep(440.0,490.0,p.y)*(1.0-smoothstep(740.0,835.0,p.y));
	leaves *= smoothstep(0.04,0.13,original.r-original.b);
	float cloth = smoothstep(1110.0,1130.0,p.x)*(1.0-smoothstep(1255.0,1278.0,p.x));
	cloth *= smoothstep(124.0,144.0,p.y)*(1.0-smoothstep(154.0,166.0,p.y));
	vec2 offset = vec2(sin(p.y*0.095+elapsed*0.60)*0.60,sin(p.x*0.07-elapsed*0.35)*0.25)*river*water_color;
	offset += vec2(wind*1.8,sin(elapsed*0.31)*0.35)*leaves;
	offset.y += wind*0.8*cloth;
	vec4 color = texture(TEXTURE,UV+(effects_enabled ? offset/vec2(1536.0,1024.0) : vec2(0.0)));
	float ripples = ring(p,vec2(1165.0,739.0),0.0)+ring(p,vec2(1165.0,739.0),0.5);
	ripples += ring(p,vec2(1415.0,711.0),0.2)+ring(p,vec2(1415.0,711.0),0.7);
	if (effects_enabled) { color.rgb += vec3(0.10,0.11,0.08)*ripples*water_color; }
	COLOR = color;
}
