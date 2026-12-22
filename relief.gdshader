shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;

uniform sampler2D ridges : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D vapour : filter_linear_mipmap, repeat_enable;
uniform vec3 air : source_color;
uniform vec3 sunlight : source_color;
uniform vec3 sun_dir;
uniform float scatter;
uniform float veil;
uniform float travel;
uniform float focus;
uniform bool economy;
varying vec3 local_pos;

void vertex(){
	local_pos = VERTEX;
}

void fragment(){
	vec4 terrain = texture(ridges, UV);
	if (terrain.a < .45) { discard; }
	vec3 ray = normalize(local_pos-CAMERA_POSITION_WORLD);
	float forward = max(0.,dot(ray,sun_dir));
	float glow = scatter * (1.4*pow(forward, 8.) + 1.8*pow(forward, 45.));
	vec3 mist = air + sunlight*glow;
	float level = max(0., UV2.y);
	float cloud = .5;
	if (!economy){
		vec2 drift = vec2(travel*.004,travel*.0007);
		vec2 q = vec2(UV.x*7.,level*4.+UV2.x*.34);
		cloud = texture(vapour, q-drift).r*.73 + texture(vapour, q*vec2(3.,2.)-drift*1.6).r*.27;
	}
	float pool = 1.-smoothstep(.002,.104,level+.037*(cloud-.5));
	float haze = veil * (.10+.08*UV2.x + pool*(.29+.41*cloud));
	vec3 land = terrain.rgb + glow*sunlight*.76;
	ALBEDO = mix(land,mist,clamp(haze*(1.-.43*focus),0.,.94));
}
