shader_type spatial;
uniform sampler2D boards : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D iron : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D stencil : source_color, filter_linear_mipmap, repeat_disable;
uniform float wet;
varying vec3 local_p;
varying vec3 local_n;
varying float variant;

void vertex() {
	local_p = VERTEX;
	local_n = NORMAL;
	variant = fract(float(INSTANCE_ID)*.38197 + MODEL_MATRIX[3].x*.125);
}

void fragment() {
	vec3 p = local_p;
	vec3 n = normalize(local_n);
	bool lid = abs(n.y) > .7;
	bool face = abs(n.z) > .7;
	float u = face ? p.x*sign(n.z) : p.z;
	vec2 plane = vec2(u, lid ? p.x : p.y);
	float plank = (plane.y + (lid ? .65 : .05))/(lid ? .26 : .203);
	float joint = min(fract(plank),1.-fract(plank));
	float fw = max(fwidth(plank),.001);
	float seam = 1.-smoothstep(.012,.03+fw,joint);
	seam *= 1.-smoothstep(.045,.4,fw);
	vec2 uv = plane*vec2(.64,.96)+vec2(variant,.191*floor(plank));
	vec3 grain = texture(boards,uv).rgb;
	vec3 steel = texture(iron,plane*.9+variant).rgb;
	vec2 stamp = vec2(u,-p.y+.66)/vec2(.64,.16)+.5;
	vec4 ink = texture(stencil,stamp);
	float worn = smoothstep(.29,.74,grain.r+.09*steel.g);
	float grit = 1.-smoothstep(-.12,.39,p.y+grain.r*.15);
	float edging = min(.657-abs(p.x),.683-abs(p.z));
	if (!lid) { edging = face ? .657-abs(p.x) : .683-abs(p.z); }
	float bevel = 1.-smoothstep(.0,.009+fwidth(edging),max(0.,edging));
	vec3 wood = grain * vec3(1.12,.84,.58) * (.9+.16*variant);
	wood *= 1.-.43*seam;
	wood += vec3(.16,.125,.07)*bevel*worn;
	if (face && abs(p.z)>.68 && abs(stamp.x-.5)<.5 && abs(stamp.y-.5)<.5) {
		wood = mix(wood,ink.rgb,ink.a*clamp(.42+grain.r,0.,.95));
	}
	float occlusion = (1.-smoothstep(.046,.078,abs(abs(p.x)-.45)))*float(face||lid);
	wood *= 1.-occlusion*.32;
	float rust = smoothstep(.42,.72,steel.r+steel.b*.29+grit*.35);
	vec3 band = mix(steel*vec3(.56,.61,.57),vec3(.30,.155,.07),rust);
	float metal = step(.5,UV2.x);
	ALBEDO = mix(wood,band,metal) * UV2.y * (1.-.48*grit);
	METALLIC = metal*(.63-.5*rust);
	ROUGHNESS = mix(.91,.47+.28*rust,metal)-wet*.15;
}
