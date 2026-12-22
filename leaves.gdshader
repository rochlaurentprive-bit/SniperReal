shader_type spatial;
render_mode cull_disabled, world_vertex_coords;
global uniform vec4 front_wind; // direction x,z, phase in radians, gust strength
global uniform vec4 front_motion;
uniform sampler2D leaves : source_color,filter_linear_mipmap,repeat_disable;
uniform vec4 tint : source_color;
uniform float root;
uniform float cutout;
uniform float drift;
uniform float frost;
uniform bool fixed_plane;
uniform bool tree;
varying vec3 lighting;

void vertex(){
	vec3 p = MODEL_MATRIX[3].xyz;
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz));
	float seed = fract(dot(p.xz,vec2(.1371,.2537)));
	float top = 1.-UV.y;
	// Use the ray to each stem instead of rotating the whole forest on camera yaw.
	vec2 face = front_motion.zw-p.xz;
	face = length(face)>.001 ? normalize(face) : vec2(0.,1.);
	vec2 right = vec2(face.y,-face.x);
	// Crop transparent margins without narrowing the stems.
	// Mirror texture coordinates before rebuilding the quad so winding and
	// directional light stay consistent on both versions of a plant.
	if(seed<.5){ UV.x = 1.-UV.x; }
	if(tree){ UV.x = .5+(UV.x-.5)*(root<.48 ? .76 : .40); }
	float u = UV.x-root;
	if(seed<.5){ u = -u; }
	if(!fixed_plane){
		VERTEX = p+vec3(right.x*u*size.x,(top-.5)*size.y,right.y*u*size.x);
	}
	float wave = dot(p.xz,front_wind.xy)*.69;
	float t = front_wind.z;
	float gust = (.53*sin(t*2.-wave)+.31*sin(t*3.-wave*1.42+seed)+.16*sin(t*7.+wave*2.6));
	VERTEX.xz += front_wind.xy*size.y*top*drift*front_wind.w*gust;
	// Curved normals across each crown and light transmitted from the sky.
	vec2 horizon = face*.36 + right*(u*(tree ? 2.8 : 1.55));
	NORMAL = normalize(vec3(horizon.x,.12+.76*top,horizon.y));
	float value = mix(.84,1.13,seed);
	lighting = vec3(value+.075*seed,value,value-.06*seed)*mix(tree?.65:.49,1.16,top);
}
void fragment(){
	if(fixed_plane && !FRONT_FACING){ NORMAL = -NORMAL; }
	vec2 uv = UV;
	if(tree && root<.48){ uv.x += .04*smoothstep(.02,.32,1.-UV.y); }
	vec4 foliage = texture(leaves,uv);
	vec3 rgb = foliage.rgb*tint.rgb*lighting;
	float snow = frost*smoothstep(.12,.46,foliage.g)*smoothstep(.86,1.08,lighting.y);
	ALBEDO = mix(rgb,vec3(.69,.74,.79),snow);
	ROUGHNESS = 1.;
	SPECULAR = .12;
	ALPHA = foliage.a;
	ALPHA_SCISSOR_THRESHOLD = cutout;
}
