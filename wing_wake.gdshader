shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never, shadows_disabled;
uniform vec3 knots[68];
uniform float clock_s;
uniform float density;
varying float phase;

void vertex(){
	int id = int(VERTEX.x + .5);
	int j = id % 17;
	vec3 p = knots[id];
	vec3 tangent = knots[id + (j == 16 ? 0 : 1)] - knots[id - (j == 0 ? 0 : 1)];
	vec3 view = transpose(mat3(MODEL_MATRIX)) * (INV_VIEW_MATRIX[3].xyz - MODEL_MATRIX[3].xyz) - p;
	vec3 axis = cross(view, tangent);
	axis *= inversesqrt(max(dot(axis, axis), .00001));
	phase = float(id / 17) * 1.77;
	float width = .19 + .82 * UV.y;
	VERTEX = p + axis * (UV.x * width);
}

void fragment(){
	float age = UV.y;
	float t = age * 13. - clock_s * 11. + phase;
	float warp = age * (.12 * sin(t) + .065 * cos(1.9*t));
	float radius = abs(UV.x - warp);
	float core = 1. - smoothstep(.03,.38,radius);
	float mantle = 1. - smoothstep(.04,1.,radius);
	float plume = mix(.35,1.,smoothstep(0.,.12,age)) * (1.-smoothstep(.1,1.,age));
	float eddies = .83 + .12*sin(t) + .05*cos(t*2.6);
	ALBEDO = vec3(.86,.89,.88);
	ALPHA = density * eddies * plume * (.39*core + .42*mantle);
}
