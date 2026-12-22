// World space metres, north is -Z. One period wraps without a phase jump.
global uniform vec4 front_motion; // horizontal drift and eye x,z
uniform sampler2D cloud_map : filter_linear_mipmap, repeat_enable;
uniform vec3 solar;
uniform vec4 deck; // height, inverse period, condensation point, shadow contrast

vec2 intercept(vec3 origin, vec3 ray) {
	return (origin.xz + ray.xz * ((deck.x-origin.y) / max(.04,ray.y))) * deck.y - front_motion.xy;
}

float coverage(float density) {
	return smoothstep(deck.z-.13, deck.z+.19, density);
}
