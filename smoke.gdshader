shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

uniform float age;
uniform bool simple;
uniform sampler2D field : filter_linear_mipmap, repeat_enable;
varying float layer;
varying float opacity;

// The cards share one draw. Their centres stay in world space at the
// original muzzle, while their visible faces turn towards the camera.
void vertex() {
	layer=VERTEX.z;
	float t=max(0.,age-.026*layer);
	vec3 direction=-MODEL_MATRIX[2].xyz;
	vec3 centre=MODEL_MATRIX[3].xyz;
	float size=.175;
	opacity=1.-smoothstep(.014,.062,age);
	if(layer>.5) {
		centre+=direction*(.085+(.165+.043*layer)*(1.-exp(-t*7.)));
		centre+=t*vec3(.19+.048*layer,.235+.023*layer,.0);
		centre.x+=.053*sin(4.41*layer+3.52*t);
		centre.y+=.034*cos(3.16*layer+2.43*t);
		size=.072+.154*sqrt(t)+.011*layer;
		opacity=.22*smoothstep(.0,.065,t)*(1.-smoothstep(.11,.86,t));
		if(simple && layer>2.5) size=0.;
	}
	vec4 eye=VIEW_MATRIX*vec4(centre,1.);
	eye.xy+=VERTEX.xy*size;
	POSITION=PROJECTION_MATRIX*eye;
}

void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	float alpha=opacity;
	vec3 tint;
	if(layer<.5){
		float theta=atan(p.y,p.x);
		float ray=.7+.27*cos(theta*5.+.3)+.19*sin(theta*11.+1.7);
		float flame=max(0.,1.-r*.98/max(.28,ray));
		alpha*=clamp(1.52*flame*flame+.22*exp(-r*3.),0.,1.);
		tint=mix(vec3(1.,.34,.075),vec3(1.,.96,.69),smoothstep(.16,.83,flame));
	} else {
		vec2 q=p*.43+vec2(.137*layer,.29*layer-age*.16);
		float a=texture(field,q).b;
		float b=texture(field,q*.161-age*.094).b;
		float dust=smoothstep(.18,.81,.53*a+.47*b);
		alpha*=dust*(1.-smoothstep(.05,.82,r+.14*(b-.5)));
		tint=mix(vec3(.41,.423,.417),vec3(.825,.808,.756),.6*a+.4*b);
	}
	ALBEDO=tint;
	ALPHA=alpha;
}
