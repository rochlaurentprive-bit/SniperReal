shader_type spatial;
render_mode cull_disabled;
global uniform vec4 front_motion;
uniform sampler2D grain : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform float frost;
uniform float reach;
varying vec3 view_n;
varying float height;
varying float variation;
void vertex(){
	vec2 root = MODEL_MATRIX[3].xz;
	float dist = length(root-front_motion.zw);
	// New trees enter the pool at zero radius. The distant silhouette stays put.
	VERTEX.xz *= 1.-smoothstep(reach*.64,reach,dist);
	// MultiMesh scales radius and height independently. Apply inverse transpose
	// for the orthogonal instance axes and keep bark at a consistent world scale.
	mat3 axes = mat3(MODEL_MATRIX);
	vec3 ls = vec3(dot(axes[0],axes[0]),dot(axes[1],axes[1]),dot(axes[2],axes[2]));
	view_n = mat3(VIEW_MATRIX)*normalize(axes*(NORMAL/max(ls,vec3(.0001))));
	UV.y *= sqrt(ls.y)*.16;
	height = VERTEX.y;
	variation = fract(dot(root,vec2(.238,.367)));
}
void fragment(){
	NORMAL = normalize(view_n);
	vec3 colour = texture(grain,vec2(UV.x,UV.y+variation)).rgb;
	float shade = smoothstep(.0,.095,height);
	float green = (1.-smoothstep(.0,.16,height))*smoothstep(.14,.45,colour.g);
	colour *= mix(vec3(1.04,.96,.86),vec3(.62,.84,.42),green);
	colour = mix(colour,vec3(.64,.69,.76),frost*(1.-smoothstep(.005,.058,height)));
	ALBEDO = colour*(.58+.42*shade)*(.89+.22*variation);
	ROUGHNESS = .94;
	SPECULAR = .13;
}
