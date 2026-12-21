shader_type spatial;
uniform sampler2D wear : repeat_enable, filter_linear_mipmap;
varying vec3 local_pos;
varying vec3 local_n;
void vertex(){
	local_pos = VERTEX;
	local_n = NORMAL;
}
float seam(float x) {
	float w = max(.0001, fwidth(x));
	return 1.0-smoothstep(.002,.006+w,abs(x));
}
vec3 roundel(vec3 base, float r){
	float e = max(.002, fwidth(r));
	vec3 ink = vec3(.15,.23,.32);
	ink = mix(ink, vec3(.90,.87,.73), smoothstep(.15-e,.15+e,r));
	ink = mix(ink, vec3(.70,.19,.12), smoothstep(.29-e,.29+e,r));
	return mix(ink,base,smoothstep(.445-e,.445+e,r));
}
void fragment(){
	vec3 p = local_pos;
	vec3 n = normalize(local_n);
	vec3 tint = COLOR.rgb;
	float id = UV2.x;
	vec2 plate = p.xz + p.y*vec2(.83,-.51);
	float grain = texture(wear,plate*.64).r-.5;
	float dye = sin(2.1*p.x+sin(p.z*3.))+sin(p.z*2.+p.x*.73)+grain*.42;
	float polished = 0.;
	if(id < 2.5 || id>4.5){
		tint = mix(tint,vec3(.275,.284,.248),smoothstep(.12,.22,dye));
		if(n.y<-.25 && abs(id-2.)>.2){tint=vec3(.49,.54,.55);}
		float span = abs(p.x);
		float s = p.z;
		float line = 0.;
		if (id<.5){
			line = max(seam(fract(p.z/.67+.5)-.5),seam(p.y-.28));
			if(p.z>1.15 && p.z<2.4) tint = mod(floor((s-1.15)/.25),2.)<1. ? vec3(.84,.83,.70):vec3(.097,.105,.11);
			if(p.z< -3.86) tint=vec3(.82,.60,.22);
			tint=roundel(tint,length(vec2(s-2.97,p.y-.16)));
			if(abs(n.x)>.5 && p.z> -2.53 && p.z< -.7 && p.y>-.1 && p.y<.25){
				tint*=1.-.32*exp(-abs(p.y-.13)*9.)*(1.-smoothstep(-2.53,-.7,s));
			}
		}else if (id<1.5){
			if(span>2.2 && span<3.95) tint=mod(floor((span-2.2)/.35),2.)<1. ? vec3(.86,.84,.72):vec3(.085,.093,.095);
			if(span>4.) tint=roundel(tint,length(vec2(span-4.94,s+.77)));
			line=max(seam(fract(span/.79+.5)-.5),max(seam(s+.16*span-.36),.76*seam(s-(-2.21+.18*span))));
			if(span>5.88) tint=vec3(.86,.59,.18);
		}else if(id<2.5){
			if(s>4.52) tint = s<4.71 ? vec3(.13,.21,.35) : (s<4.9 ? vec3(.85,.84,.75) : vec3(.72,.23,.15));
			line=seam(s-4.52);
		}else{
			line=seam(s-4.57);
		}
		tint*=1.-line*.24;
		polished=.25;
	}
	bool glass=id>3.5 && id<4.5;
	if(glass){
		float rim=pow(1.-max(0.,dot(NORMAL,VIEW)),2.);
		vec3 reflection = (INV_VIEW_MATRIX * vec4(reflect(-VIEW,NORMAL),0.)).xyz;
		float horizon = smoothstep(-.15,.32,reflection.y);
		float sheen = 1.-smoothstep(.0,.095,abs(reflection.y-.57));
		tint=mix(vec3(.063,.081,.085),vec3(.30,.404,.485),horizon*(.66+rim*.34));
		tint+=vec3(.38,.39,.385)*(sheen*.54+rim*.38);
		tint*=.70+.3*smoothstep(.72,1.25,p.y);
		polished=.93;
	}
	ALBEDO=tint*(1.+grain*(glass?.06:.36));
	METALLIC=glass?.51:.16;
	ROUGHNESS=clamp(.77-polished*.70+grain*.21,.08,.91);
	SPECULAR=.36;
	EMISSION=tint*(glass?.33:.105);
}
