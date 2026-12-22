shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float clock;
varying vec4 step_data;
void vertex(){
	step_data = INSTANCE_CUSTOM;
}
float edge(vec2 p){
	// Rounded toe, narrower arch on the inside, broad heel.
	float toe = length((p-vec2(.0,.43))*vec2(1.19,1.98))-.95;
	float heel = length((p-vec2(-.026,-.52))*vec2(1.31,2.22))-.85;
	float neck = max(abs(p.y+.024)-.42,abs(p.x+.10)-.48);
	return min(min(toe,heel),neck);
}
void fragment(){
	vec2 p = UV*2.-1.;
	p.x *= step_data.y;
	float age = clock-step_data.x;
	float fade = (1.-smoothstep(15.,23.,age))*(1.-smoothstep(15.,32.,length(VERTEX)));
	// Break the outline with small clods, stable in the sole coordinate frame.
	vec2 cell = floor(p*vec2(15.,32.));
	vec3 seed = fract(vec3(cell.xyx)*vec3(.1031,.1030,.0973));
	seed += dot(seed,seed.yzx+33.33);
	float grit = fract((seed.x+seed.y)*seed.z);
	float d = edge(p)+.098*(grit-.5);
	float ridge = 1.-smoothstep(.0,.11,abs(d-.028));
	float groove = abs(fract(5.85*p.y-.39*abs(p.x))-.5);
	float bars = (1.-smoothstep(.13,.22,groove))*(1.-smoothstep(.53,.64,abs(p.x)));
	float rim = 1.-smoothstep(.0,.11,abs(d+.15));
	float nail = smoothstep(.61,.73,abs(p.x))*smoothstep(.0,.65,sin(p.y*45.));
	float body = 1.-smoothstep(-.13,.03,d);
	float press = body*(.53+.20*rim-.23*bars-.17*nail)*(.83+.29*grit);
	float glint = ridge*max(0.,(.37+p.x*.61-.18*p.y))*step_data.z;
	ALBEDO = mix(mix(vec3(.034,.021,.012),vec3(.032,.061,.10),step_data.z),vec3(.73,.83,.94),glint);
	ALPHA = fade*step_data.w*clamp(press+glint,.0,.96);
}
