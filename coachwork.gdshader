shader_type spatial;

// Baked vertex exposure and material IDs allow all finishes in one draw.
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform sampler2D sky_map : source_color, filter_linear_mipmap, repeat_enable;
uniform float sky_angle;
uniform vec3 paint;
uniform vec3 dust;
uniform float snow;
uniform float rain;
uniform bool simple;
varying vec3 local_pos;
varying vec3 local_n;
varying vec3 eye;

void vertex() {
	local_pos = VERTEX;
	local_n = NORMAL;
	eye = transpose(mat3(MODEL_MATRIX)) * (CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz);
}

void fragment() {
	float part = UV2.x;
	vec3 base = COLOR.rgb;
	float light = UV2.y;
	vec3 n = normalize(local_n);
	vec2 uv = vec2(local_pos.x + local_pos.z * .73, -local_pos.y + local_pos.z * .32);
	vec3 wear = texture(grain,uv*.67).rgb;
	vec3 fine = vec3(.5);
	if (!simple) {
		fine = texture(grain,uv*3.21).rgb;
	}
	float chips = smoothstep(.72,.86,wear.r*.64+fine.r*.38+.26*(wear.g-.5));
	float grime = clamp((1.04-local_pos.y)*.46 + (wear.r-.5)*.72 + (wear.b-.5)*.21,0.,.72);
	float cover = smoothstep(.45,.88,n.y + (wear.r-.53)*.66) * snow * smoothstep(.81,1.28,local_pos.y);
	float metal = .0;
	float rough = .86;
	vec3 glow = vec3(0.);
	if (part>.5 && part<1.5) {
		base = mix(base*paint,vec3(.48,.282,.137),chips*.82);
		metal = .23;
		rough = .55;
	} else if (part>1.5 && part<2.5) {
		base *= 1.+.45*(wear.b-.5) + .17*(fine.g-.5);
		rough = .97;
	} else if ((part>2.5 && part<3.5) || part>8.5) {
		// The windscreen reflects the panorama of this map. Opaque glass
		// avoids a second transparency pass and shows no empty cabin.
		vec3 r = mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
		vec2 sphere = vec2(.5+(atan(r.x,-r.z)-sky_angle)/6.283185,acos(clamp(r.y,-1.,1.))/3.141593);
		vec3 sky = textureLod(sky_map,sphere,2.2).rgb;
		float grazing = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
		float edge = smoothstep(1.94,2.29,local_pos.y);
		float wiped = 0.;
		if (n.z>.75 && !simple) {
			vec2 arc = vec2(abs(local_pos.x)-.18,local_pos.y-1.89);
			float reach = length(arc);
			wiped = (1.-smoothstep(.56,.567,reach))*smoothstep(.066,.071,reach)
				*smoothstep(-.026,-.02,arc.x+.31*arc.y);
			wiped += sin(330.*reach)*.065*wiped;
		}
		float dirt = (.44+.41*wear.b+.45*(fine.r-.5))*(1.-.76*wiped);
		glow = (sky*vec3(.87,.95,1.)+.09)*(.115+.25*edge+.34*grazing)*(1.-grime);
		// Intersect the view with the opposite side of the cab to let a
		// strip of daylight move behind the glass without alpha sorting.
		vec3 dir = normalize(local_pos-eye);
		float exit_x = (1.0-sign(dir.x)*local_pos.x)/max(.001,abs(dir.x));
		vec3 exit_pos = local_pos+exit_x*dir;
		vec2 gap = min(exit_pos.yz-vec2(1.94,.39),vec2(2.43,1.24)-exit_pos.yz);
		float sky_strip = smoothstep(-.014,.014,min(gap.x,gap.y));
		glow += vec3(.145,.163,.189)*sky_strip + vec3(.094,.081,.058)*dirt;
		base *= .35+dirt*.66;
		rough = .22;
	} else if (part>3.5 && part<4.5) {
		glow = vec3(.81,.54,.24)*(.62+.31*cos(local_pos.x*480.));
		rough = .22;
	} else if (part>5.5 && part<6.5) {
		metal = .52;
		rough = .41;
	} else if (part>6.5 && part<7.5) {
		base *= .72+.55*texture(grain,uv*vec2(.45,7.)).r;
	} else if (part>7.5) {
		glow = vec3(.25,.02,.0);
	}
	base *= .77+.33*wear.r+.14*fine.g;
	base = mix(base,dust,grime*.61);
	base = mix(base,vec3(.897,.923,.962),cover);
	ALBEDO = base*light;
	EMISSION = glow + base*light*.071;
	METALLIC = metal*(1.-cover);
	ROUGHNESS = mix(rough-.16*rain+.13*(wear.r-.5),.86,cover);
	SPECULAR = .34;
}
