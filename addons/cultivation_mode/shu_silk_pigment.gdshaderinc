// Keep the paper whites warm and the dark contours cool on both halves of the scroll.
vec3 silk_ground(vec3 color) {
	float value = dot(color, vec3(0.24, 0.63, 0.13));
	vec3 silk = mix(vec3(0.019, 0.032, 0.030), vec3(0.981, 0.970, 0.925), value);
	return mix(color, silk, 0.32);
}
