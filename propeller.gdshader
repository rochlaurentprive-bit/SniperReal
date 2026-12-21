shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled;
uniform float spin=0.;
void fragment(){
	vec2 point=UV*2.-1.;
	float r=length(point);
	float phase=atan(point.y,point.x)+spin+r*.19;
	float blade=pow(max(0.,.5+.5*cos(phase*3.)),3.);
	float rim=smoothstep(.876,.903,r);
	float end=1.-smoothstep(.979,1.,r);
	ALBEDO=mix(vec3(.07,.075,.09),vec3(.84,.67,.34),rim);
	ALPHA=(.035+blade*.205+rim*.08)*end*smoothstep(.18,.27,r);
}
