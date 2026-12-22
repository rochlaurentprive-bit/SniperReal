shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;

uniform sampler3D irradiance : repeat_disable, filter_linear;
uniform vec3 colour : source_color;
uniform vec3 flow;
uniform float seconds;
uniform float size_m;
uniform float focus;
uniform int kind;
varying vec4 tint;
varying float detail;

void vertex() {
	// One repeating world-space cell. Integral turns and cell counts keep
	// trajectories continuous across the 256 s clock wrap and at the seams.
	vec4 seed = INSTANCE_CUSTOM;
	float t = seconds/256.;
	vec3 span = vec3(28.,16.,28.);
	vec3 speed = round(flow*(.66+.68*seed.w)*256./span);
	float angle = 6.283185*(t*floor(45.+seed.z*61.)+seed.x);
	float swing = 6.283185*(t*floor(12.+seed.y*44.)+seed.w);
	vec3 wander = vec3(sin(swing),.26*cos(angle),cos(swing))*.44;
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 offset = (fract(seed.xyz+speed*t+(wander-eye)/span)-.5)*span;
	vec3 p = eye+offset;
	float dist = length(offset);
	float sun = textureLod(irradiance,(p.xzy+vec3(240.,240.,4.))/vec3(480.,480.,30.),0.).r;
	float fade = (1.-smoothstep(10.,14.,dist))*smoothstep(.85,2.2,dist);
	fade *= (1.-smoothstep(5.4,7.9,abs(offset.y)))*(1.-smoothstep(.12,.89,focus));
	float side = cos(angle);
	float pulse = smoothstep(.64,1.,sin(angle+swing));
	float width = size_m*(.48+.72*seed.w);
	vec3 rgb = colour*(.44+sun*.98);
	float opacity = .33+sun*.55;
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	if(kind==2){
		// Beech leaves twist about a tilting stem and show a pale underside.
		right = vec3(cos(angle),0.,sin(angle));
		up = vec3(-sin(angle)*sin(swing),cos(swing),cos(angle)*sin(swing));
		rgb *= mix(vec3(.46,.31,.23),vec3(1.18,1.,.62),seed.w);
		rgb *= .77+.27*side;
		opacity = .92;
	} else {
		if(kind==4 && seed.w>.75) {
			rgb = vec3(2.05,.76,.23)*(.75+.57*pulse);
			opacity = .86;
		} else {
			rgb += vec3(.44,.41,.33)*pulse;
		}
		if(kind==3){ opacity *= .65; }
	}
	vec3 at = p + (right*VERTEX.x + up*VERTEX.y)*width;
	POSITION = PROJECTION_MATRIX*VIEW_MATRIX*vec4(at,1.);
	tint = vec4(rgb,opacity*fade);
	detail = seed.w;
}
void fragment(){
	vec2 q = UV*2.-1.;
	float alpha = 1.-smoothstep(.075,1.,dot(q,q));
	vec3 rgb = tint.rgb;
	if(kind==2){
		float w = (1.-q.y*q.y)*(.55-.14*q.y);
		w *= .96+.04*sin(q.y*43.);
		alpha = 1.-smoothstep(w*.89,w+.02,abs(q.x));
		float vein = smoothstep(.94,1.,cos((q.y+.55*abs(q.x))*21.));
		rgb *= .79+.12*vein+.27*(1.-smoothstep(.01,.05,abs(q.x)));
	} else if(kind==4 && detail<.75){
		alpha = 1.-smoothstep(.1,.79,abs(q.x)+abs(q.y)*.62);
	}
	ALBEDO = rgb;
	ALPHA = tint.a*alpha;
}
