// Share the calibrated panorama between sky, rifle, buildings and vehicles.
uniform vec2 alignment;

vec2 panorama_uv(vec3 ray) {
	float elevation = asin(clamp(ray.y,-1.,1.));
	float lifted = elevation + alignment.y * (1.-smoothstep(.9,1.57,abs(elevation)));
	return vec2(.5+(atan(ray.x,-ray.z)-alignment.x)/TAU, .5-lifted/PI);
}
