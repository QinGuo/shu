// Painting pixels. The drawn oar tip, bowl and paper stacks are outside the motion mask.
uniform bool painted_people_enabled = false;
uniform sampler2D painted_people_mask : filter_linear, repeat_disable;
uniform bool qiantang_people_enabled = false;
uniform sampler2D qiantang_people_motion : filter_linear, repeat_disable;

vec3 qiantang_people_sample(vec2 uv, vec2 pixel, vec2 pixel_size, float seconds) {
	if (pixel.x < 203.0 || pixel.x > 1024.0 || pixel.y < 599.0 || pixel.y > 742.0) {
		return vec3(uv, 0.0);
	}
	vec3 field = texture(qiantang_people_motion, uv).rgb;
	// Red and green encode signed displacement around 128, with 12 steps per pixel.
	vec2 movement = (field.rg * 255.0 - 128.0) / 12.0;
	if (dot(movement, movement) < 0.002) {
		return vec3(uv, 0.0);
	}
	float phase = field.b * TAU;
	float time = seconds * (1.55 + 0.40 * cos(phase)) + phase;
	float gesture = sin(time) + 0.16 * sin(2.0 * time - 0.35);
	return vec3(uv - gesture * movement * pixel_size, 1.0);
}

vec3 painted_people_sample(vec2 uv, vec2 pixel, vec2 pixel_size, float seconds) {
	vec3 people = texture(painted_people_mask, uv).rgb;
	vec2 motion = vec2(0.0);
	float area = 0.0;

	if (people.r > 0.006) {
		float pull = sin(seconds * 1.19) + 0.19 * sin(seconds * 2.38);
		float above_waist = 1.0 - smoothstep(717.0, 765.0, pixel.y);
		motion = vec2(3.4, -2.15) * pull * mix(0.24, 1.0, above_waist);
		area = people.r;
	} else if (people.g > 0.006) {
		float beat = pow(max(0.0, sin(seconds * 1.81 + 0.7)), 2.6);
		float near_wrist = smoothstep(1137.0, 1179.0, pixel.x);
		motion = vec2(-3.5, 2.1) * beat * mix(0.15, 1.0, near_wrist);
		area = people.g;
	} else if (people.b > 0.006) {
		float nod = pow(max(0.0, sin(seconds * 1.04 + 0.3)), 1.9);
		float above_counter = 1.0 - smoothstep(697.0, 721.0, pixel.y);
		motion = vec2(-1.7, -3.6) * nod * mix(0.18, 1.0, above_counter);
		area = people.b;
	}

	if (area > 0.0) {
		vec2 source = uv + motion * area * pixel_size;
		return vec3(source, smoothstep(0.006, 0.65, area));
	}
	return vec3(uv, 0.0);
}
