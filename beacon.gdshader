shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D field : filter_linear_mipmap, repeat_enable;
uniform float seconds;
uniform vec3 wind;
uniform vec3 trail[24];
varying float kind;
varying float opacity;
varying float phase;
varying float lifetime;

// One surface, with separate clocks for the drifting smoke and the embers.
// Trail positions are previous positions of the actual animated hand.
void vertex(){
	int layer=int(VERTEX.z+.5);
	phase=float(layer)*2.39996;
	float width=.85;
	vec3 centre=MODEL_MATRIX[3].xyz;
	float t=max(0.,seconds);
	float age=0.;
	opacity=1.;
	kind=0.;
	vec2 v=VERTEX.xy;
	if(layer<24){
		kind=1.;
		int id=23-layer;
		age=float(id)*.055;
		centre=trail[id]+wind*(age*age*.77)+vec3(.12*sin(phase+age),.84+.13*cos(phase),.17*cos(phase))*age;
		width=.16+1.22*age;
		opacity=.7*smoothstep(0.,.09,t-age)*(1.-smoothstep(.68,1.3,age));
	}else if(layer<72){
		kind=2.;
		float span=.26+.33*fract(phase*4.815);
		age=mod(t+span*fract(phase*.561),span);
		vec3 velocity=vec3(1.03*cos(phase),1.25+1.12*fract(phase*9.45),sin(phase));
		centre+=velocity*age+vec3(.28,-4.9,.0)*age*age;
		opacity=step(age,t)*(1.-smoothstep(.08,span,age));
		width=.019;
		vec2 along=(VIEW_MATRIX*vec4(velocity+vec3(.56,-9.8,0.)*age,0.)).xy;
		v+=along*v.y*1.4;
	}else if(layer==72){
		width=1.55+.12*sin(t*47.);
		opacity=.66;
	}else{
		kind=3.;
		width=.25+.039*sin(t*64.);
		v.y=v.y*1.4+.3;
	}
	lifetime=age;
	vec4 eye=VIEW_MATRIX*vec4(centre,1.);
	eye.xy+=v*width;
	POSITION=PROJECTION_MATRIX*eye;
}

void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	vec3 tint=vec3(1.,.18,.025);
	float a=opacity;
	if(kind<.5){
		a*=pow(max(0.,1.-r),3.6);
	}else if(kind<1.5){
		vec2 q=p*.23+vec2(.56*phase,.192*phase-seconds*.19);
		float n=.58*texture(field,q).b+.42*texture(field,q*.22+.077*seconds).b;
		a*=smoothstep(.14,.68,n)*(1.-smoothstep(.26,.96,r+.35*(n-.5)));
		tint=mix(vec3(.44,.061,.039),vec3(.96,.46,.26),smoothstep(.18,.82,n));
		tint=mix(tint,vec3(.63,.52,.48),smoothstep(.13,1.56,lifetime)*.84);
	}else if(kind<2.5){
		tint=vec3(1.,.77,.33);
		a*=1.-smoothstep(.06,1.,r);
	}else{
		float fire=texture(field,p*.27+vec2(seconds*.47,seconds*1.39)).b;
		p.x+=.19*sin(23.*seconds+p.y*5.)*(.7-p.y*.6);
		float d=length(vec2(p.x*(1.34-.47*p.y),p.y))+.66*(fire-.5);
		tint=mix(vec3(1.,.22,.024),vec3(1.,1.,.91),1.-smoothstep(.29,.63,d));
		a*=1.-smoothstep(.49,.99,d);
	}
	ALBEDO=tint;
	ALPHA=clamp(a,0.,1.);
}
